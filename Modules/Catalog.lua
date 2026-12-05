--===========================================================================
-- EzWoW - Utility Bar
-- Modules/Catalog.lua : what gets a button
--===========================================================================
-- * Bags 0-4 and the reagent bag (5): a bag is read again only after the game
--   said it changed (BAG_UPDATE). An item ID is judged once, from the game's
--   item facts (ID tables, item class, its use spell, "has loot"); the item's
--   tooltip data (C_TooltipInfo, no tooltip frame) only for the word rules.
--   An item whose data is still loading waits for it (Kit.Items.OnReady) and
--   is never judged "no use" meanwhile.
-- * Equipped gear: a slot is read again when it changes.
-- * Spellbook: spells known by ID (Data/Spells.lua); other ranks of a family by
--   the client's own name of the family; the earlier name lists last.
-- * Plan(): the entries of the bar, in order, from what is kept above. Each
--   entry has a key that stays the same while the item or spell is on the bar
--   (the button it gets never changes to another item).
local _, ns = ...
local Kit = ns.Kit
local D = ns.Data
local NR = ns.NameRules
local F = ns.Facts
local type, pairs, ipairs, next, pcall = type, pairs, ipairs, next, pcall

local C = {}
ns.Catalog = C

C.BAGS = { 0, 1, 2, 3, 4, 5 }
C.EQUIP_SLOTS = { 13, 14, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 15, 16, 17, 18 }

local bagSlots = {}       -- bag -> { [slot] = itemID }
local dirtyBags = {}
local present = {}        -- itemID -> plain number of items (all stacks)
local where = {}          -- itemID -> bag, slot (first stack): for "has loot" and the tooltip data
local itemClass = {}      -- itemID -> false (no button) | result table; nil while unknown
local equipped = {}       -- slot -> { id, link } of on-use gear
local equipUse = {}       -- item link -> true / false
local dirtySlots = {}
local spells = {}         -- the actionable spells of the spellbook
local spellsDirty = true
local spellClass = {}     -- spellID -> category | false

C._present, C._itemClass, C._equipped, C._spells = present, itemClass, equipped, spells

local function playerClass()
    local ok, _, token = pcall(_G.UnitClass, "player")
    return ok and Kit.Str(token) or nil
end
C.PlayerClass = playerClass

local function call(fn, ...)
    if type(fn) ~= "function" then return false end
    return pcall(fn, ...)
end

-----------------------------------------------------------------------------
-- Changes coming in
-----------------------------------------------------------------------------
local function schedule()
    Kit.Defer("EzWoW-UtilityBar.catalog", function() C.Process() end)
end

function C.MarkBag(bag)
    bag = Kit.Num(bag)
    if bag and bag >= 0 and bag <= 5 then
        dirtyBags[bag] = true
        schedule()
    end
end
function C.MarkAllBags()
    for _, bag in ipairs(C.BAGS) do dirtyBags[bag] = true end
    schedule()
end
function C.MarkSlot(slot)
    slot = Kit.Num(slot)
    if slot then
        dirtySlots[slot] = true
    else
        for _, s in ipairs(C.EQUIP_SLOTS) do dirtySlots[s] = true end
    end
    schedule()
end
function C.MarkSpells()
    spellsDirty = true
    schedule()
end
function C.MarkAll()
    C.MarkAllBags()
    C.MarkSlot(nil)
    C.MarkSpells()
end

-- (an item's data arrived: judge it now)
local function itemReady(_, itemID)
    if present[itemID] then
        if itemClass[itemID] == nil then C.Classify(itemID) end
        -- (judged now, or its name for the order came)
        if itemClass[itemID] ~= nil and ns.RequestLayout then ns.RequestLayout() end
    end
    for slot, wanted in pairs(C._slotWaits or {}) do
        if wanted == itemID then
            dirtySlots[slot] = true
            schedule()
        end
    end
end

-- An item the client forgot (Kit still has its info, so Kit.Items.OnReady would answer on the next frame,
-- and again, every frame): asked for again, judged when the answer comes or 5 s later.
local reloadWait = {}
local function waitReload(itemID)
    F.Reload(itemID)
    if reloadWait[itemID] then return end
    local after = C_Timer and C_Timer.After
    if type(after) ~= "function" then
        Kit.Items.OnReady(itemID, C, itemReady)
        return
    end
    reloadWait[itemID] = true
    pcall(after, 5, function()
        if reloadWait[itemID] then
            reloadWait[itemID] = nil
            itemReady(nil, itemID)
        end
    end)
end
function C.ItemReloaded(itemID)
    if reloadWait[itemID] then
        reloadWait[itemID] = nil
        itemReady(nil, itemID)
    end
end

-----------------------------------------------------------------------------
-- Bags
-----------------------------------------------------------------------------
local function containerInfo(bag, slot)
    local ok, info = call(C_Container and C_Container.GetContainerItemInfo, bag, slot)
    if not ok or type(info) ~= "table" or Kit.IsSecret(info) then return nil end
    return info
end

local function readBag(bag)
    local ok, n = call(C_Container and C_Container.GetContainerNumSlots, bag)
    n = ok and Kit.Num(n) or 0
    local list = {}
    for slot = 1, n do
        local info = containerInfo(bag, slot)
        local id = info and Kit.Num(info.itemID)
        if id then list[slot] = { id, Kit.Num(info.stackCount) or 1 } end
    end
    return list
end

-- -> true when the set of item IDs changed
local function scanBags()
    for bag in pairs(dirtyBags) do
        bagSlots[bag] = readBag(bag)
    end
    dirtyBags = {}
    local now, loc = {}, {}
    for _, bag in ipairs(C.BAGS) do
        local list = bagSlots[bag]
        if list then
            for slot, it in pairs(list) do
                local id = it[1]
                now[id] = (now[id] or 0) + it[2]
                local l = loc[id]
                if not l or bag < l[1] or (bag == l[1] and slot < l[2]) then loc[id] = { bag, slot } end
            end
        end
    end
    local changed = false
    for id in pairs(present) do
        if not now[id] then
            present[id] = nil
            where[id] = nil
            -- (a "no button" answer is asked again when the item comes back)
            if itemClass[id] == false then itemClass[id] = nil end
            changed = true
        end
    end
    for id, count in pairs(now) do
        if not present[id] then changed = true end
        present[id] = count
        where[id] = loc[id]
    end
    for id in pairs(present) do
        if itemClass[id] == nil then
            C.Classify(id)
            if itemClass[id] ~= nil then changed = true end
        end
    end
    return changed
end

-- the item's tooltip text (C_TooltipInfo: no tooltip frame, no other addon's lines); "" when not readable
local function tooltipLines(data)
    if type(data) ~= "table" or Kit.IsSecret(data) or type(data.lines) ~= "table" then return nil end
    local out = {}
    for _, line in ipairs(data.lines) do
        local text = type(line) == "table" and Kit.Str(line.leftText) or nil
        if not text and type(line) == "table" and type(line.args) == "table" then
            for _, arg in ipairs(line.args) do
                if type(arg) == "table" and arg.field == "leftText" then text = Kit.Str(arg.stringVal) end
            end
        end
        if text and text ~= "" then out[#out + 1] = text end
    end
    return out
end

function C.TooltipLinesOf(itemID, bag, slot)
    local T = _G.C_TooltipInfo
    if type(T) ~= "table" then return nil end
    local ok, data
    if bag and slot then ok, data = call(T.GetBagItem, bag, slot) end
    if not ok or not data then ok, data = call(T.GetItemByID, itemID) end
    if not ok then return nil end
    return tooltipLines(data)
end

local function startsWithGlobal(text, globalName)
    local g = Kit.Str(_G[globalName])
    if not g or g == "" then return false end
    g = g:gsub("%%s", ""):gsub("%s+$", "")
    return g ~= "" and text:sub(1, #g) == g
end

local function linesHaveUse(lines)
    for _, text in ipairs(lines or {}) do
        if startsWithGlobal(text, "ITEM_SPELL_TRIGGER_ONUSE") or startsWithGlobal(text, "ITEM_OPENABLE") then
            return true
        end
    end
    return false
end

local function isEquippable(info)
    local ok, v = call(C_Item and C_Item.IsEquippableItem, info.id)
    if ok then
        local eq = Kit.Bool(v)
        if eq ~= nil then return eq end
    end
    local loc = info.equipLoc
    return type(loc) == "string" and loc ~= "" and loc ~= "INVTYPE_NON_EQUIP_IGNORE"
end

local function itemLevels(itemID)
    local ok, _, _, _, ilvl, minLevel = call(C_Item and C_Item.GetItemInfo or _G.GetItemInfo, itemID)
    if not ok then return 0, 0 end
    return Kit.Num(minLevel) or 0, Kit.Num(ilvl) or 0
end

-- Judges an item once. -> the result, false (no button) or nil (its data is loading)
function C.Classify(itemID)
    local known = itemClass[itemID]
    if known ~= nil then return known end
    local info, state = Kit.Items.Get(itemID)
    if state == "missing" or not info then
        itemClass[itemID] = false
        return false
    end
    local class = playerClass()
    local reagents = class and D.CLASS_REAGENTS[class] or {}
    local low = reagents[itemID]
    -- class reagents and tools: by ID, no data needed
    if low ~= nil then
        local r = { cat = "reagent", low = low or nil }
        itemClass[itemID] = r
        return r
    end
    -- ammo of the classes that shoot
    if class and D.AMMO_CLASSES[class] and info.classID == D.CLASS_PROJECTILE then
        local r = { cat = "reagent", low = D.AMMO_LOW }
        itemClass[itemID] = r
        return r
    end
    local knownCat = D.ITEM_CATEGORY[itemID]
    if state ~= "ok" then
        -- (judged only with the data; the ID tables need none)
        Kit.Items.OnReady(itemID, C, itemReady)
        if knownCat then
            local r = { cat = knownCat, low = D.LOW_STOCK_CATEGORIES[knownCat] }
            itemClass[itemID] = r
            return r
        end
        return nil
    end
    -- the client forgot the item just now: its answers are not to be trusted; asked again
    if not F.ItemDataReady({ type = "item", id = itemID }) and not knownCat then
        waitReload(itemID)
        return nil
    end
    if info.classID == D.CLASS_RECIPE and not knownCat then
        itemClass[itemID] = false
        return false
    end
    if isEquippable(info) then
        itemClass[itemID] = false
        return false
    end
    local loc = where[itemID]
    local useSpell = F.ItemUseSpell(itemID)
    local hasLoot = false
    if loc then
        local ci = containerInfo(loc[1], loc[2])
        hasLoot = ci and Kit.Bool(ci.hasLoot) == true or false
    end
    local lines
    local function tip()
        if lines == nil then lines = C.TooltipLinesOf(itemID, loc and loc[1], loc and loc[2]) or false end
        return lines or {}
    end
    local hasUse = knownCat ~= nil or (useSpell and true or false) or hasLoot
    if not hasUse then hasUse = linesHaveUse(tip()) end
    if not hasUse then
        itemClass[itemID] = false
        return false
    end
    local cat = knownCat
    if not cat and (info.classID == D.CLASS_QUEST or info.bindType == D.BIND_QUEST) then cat = "quest" end
    if not cat and useSpell then cat = D.USE_SPELL_CATEGORY[useSpell] end
    if not cat and info.classID == D.CLASS_CONSUMABLE then cat = D.CONSUMABLE_SUBCLASS[info.subClassID] end
    local text
    if not cat then
        text = table.concat(tip(), "\n")
        cat = NR.ItemCategoryByName(info.name, text, info.classID, info.subClassID)
    end
    local effect
    if cat == "food" or cat == "potion" or cat == "bandage" then
        text = text or table.concat(tip(), "\n")
        effect = NR.EffectKind(text)
    end
    local minLevel, ilvl = itemLevels(itemID)
    local r = { cat = cat, low = D.LOW_STOCK_CATEGORIES[cat], effect = effect, minLevel = minLevel, ilvl = ilvl }
    itemClass[itemID] = r
    return r
end

-----------------------------------------------------------------------------
-- Equipped on-use gear
-----------------------------------------------------------------------------
C._slotWaits = {}
C._slotTries = {}           -- slot -> times read again without a sure answer
C._slotSeen = {}            -- slot -> the link read last
local SLOT_RETRY, SLOT_TRIES = 2, 6

-- a "Use:" line (also in colour, or after spaces)
local function isUseLine(text)
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^%s+", "")
    return startsWithGlobal(text, "ITEM_SPELL_TRIGGER_ONUSE")
end

-- the slot is read again a little later (its answers were not sure);
-- false once it was read often enough
local function retrySlot(slot)
    local n = (C._slotTries[slot] or 0) + 1
    if n > SLOT_TRIES then return false end
    C._slotTries[slot] = n
    local after = C_Timer and C_Timer.After
    if type(after) ~= "function" then return end
    pcall(after, SLOT_RETRY, function()
        dirtySlots[slot] = true
        schedule()
    end)
    return true
end

-- Worn gear with a use: the game names its use spell, or its tooltip has the
-- "Use:" line. Right after login both can still be missing (they wait for the
-- use spell's data, and the game says nothing for gear without a use either),
-- so a "no" is kept only after the slot was read again a few times.
local function slotHasUse(slot, itemID, link)
    local cached = link and equipUse[link]
    if cached ~= nil then return cached end
    local useSpell = F.ItemUseSpell(itemID)   -- spell ID, false (none) or nil (loading)
    local use = useSpell and true or false
    local complete = useSpell ~= nil
    if not use then
        local lines
        local T = _G.C_TooltipInfo
        if type(T) == "table" and type(T.GetInventoryItem) == "function" then
            local ok, data = pcall(T.GetInventoryItem, "player", slot)
            lines = ok and tooltipLines(data) or nil
        end
        local loading = Kit.Str(_G.RETRIEVING_ITEM_INFO)
        if not lines or #lines < 2 then complete = false end
        for i = 1, lines and #lines or 0 do
            local text = lines[i]
            if loading and text == loading then complete = false end
            if i >= 2 and isUseLine(text) then use = true end
        end
    end
    if use then
        C._slotTries[slot] = nil
        if link then equipUse[link] = true end
    elseif complete or not retrySlot(slot) then
        if link then equipUse[link] = false end
    end
    return use
end

local function scanSlots()
    local changed = false
    for slot in pairs(dirtySlots) do
        local okID, id = call(_G.GetInventoryItemID, "player", slot)
        id = okID and Kit.Num(id) or nil
        local okL, link = call(_G.GetInventoryItemLink, "player", slot)
        link = okL and Kit.Str(link) or nil
        local before = equipped[slot]
        local now
        C._slotWaits[slot] = nil
        -- (other gear in the slot: its own tries)
        if C._slotSeen[slot] ~= link then
            C._slotSeen[slot] = link
            C._slotTries[slot] = nil
        end
        if id then
            local _, state = Kit.Items.Get(id)
            if state == "loading" then
                C._slotWaits[slot] = id
                Kit.Items.OnReady(id, C, itemReady)
            elseif state == "ok" and slotHasUse(slot, id, link) then
                now = { id = id, link = link }
            end
        end
        if (before and before.id) ~= (now and now.id) then changed = true end
        equipped[slot] = now
    end
    dirtySlots = {}
    return changed
end

-----------------------------------------------------------------------------
-- Spellbook
-----------------------------------------------------------------------------
local function bookItem(index, bank)
    local ok, si = call(C_SpellBook and C_SpellBook.GetSpellBookItemInfo, index, bank)
    if not ok or type(si) ~= "table" or Kit.IsSecret(si) then return nil end
    return si
end

local function actionable(si, spellID)
    local kind = Kit.Num(si.itemType)
    local spellKind = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
    if kind and spellKind and kind ~= spellKind then return false end
    if Kit.Bool(si.isPassive) == true then return false end
    local okP, passive = call(C_Spell and C_Spell.IsSpellPassive or _G.IsPassiveSpell, spellID)
    if okP and Kit.Bool(passive) == true then return false end
    local okK, known = call(C_SpellBook and C_SpellBook.IsSpellKnown or _G.IsSpellKnown, spellID)
    if okK and Kit.Bool(known) == false then return false end
    return true
end

-- -> true when the bar's spells changed
local function scanSpells()
    spellsDirty = false
    local SB = _G.C_SpellBook
    if type(SB) ~= "table" or type(SB.GetNumSpellBookSkillLines) ~= "function" then return false end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local okN, lines = pcall(SB.GetNumSpellBookSkillLines)
    lines = okN and Kit.Num(lines) or 0
    local class = playerClass()
    local found, seen = {}, {}
    for tab = 1, lines do
        local okL, line = pcall(SB.GetSpellBookSkillLineInfo, tab)
        if okL and type(line) == "table" and not Kit.IsSecret(line) then
            local first = Kit.Num(line.itemIndexOffset) or 0
            local count = Kit.Num(line.numSpellBookItems) or 0
            for idx = first + 1, first + count do
                local si = bookItem(idx, bank)
                local id = si and Kit.Num(si.spellID)
                if id and not seen[id] and actionable(si, id) then
                    seen[id] = true
                    local name = Kit.Str(si.name) or F.SpellName(id)
                    if name then
                        local lowRank
                        if type(SB.IsSpellBookItemLowRank) == "function" then
                            local okR, v = pcall(SB.IsSpellBookItemLowRank, idx, bank)
                            if okR then lowRank = Kit.Bool(v) end
                        end
                        found[#found + 1] = { id = id, name = name, lowerName = ns.LowerText(name), index = idx,
                            lowRank = lowRank }
                    end
                end
            end
        end
    end
    -- families: a spell known by ID names its family; the other ranks of that name follow it
    local family = {}
    for _, s in ipairs(found) do
        local cat = D.SPELL_CATEGORY[s.id]
        if cat then family[s.lowerName] = cat end
    end
    local list = {}
    for _, s in ipairs(found) do
        local cat = spellClass[s.id]
        if cat == nil then
            cat = D.SPELL_CATEGORY[s.id] or family[s.lowerName] or NR.SpellCategoryByName(s.name, class) or false
            spellClass[s.id] = cat
        end
        if cat then
            s.category = cat
            local okT, tex = call(C_Spell and C_Spell.GetSpellTexture or _G.GetSpellTexture, s.id)
            s.icon = okT and (Kit.Num(tex) or Kit.Str(tex)) or nil
            list[#list + 1] = s
        end
    end
    local sig = {}
    for i, s in ipairs(list) do sig[i] = s.id end
    local before = C._spellSig
    C._spellSig = table.concat(sig, ",")
    for i = #spells, 1, -1 do spells[i] = nil end
    for i, s in ipairs(list) do spells[i] = s end
    return before ~= C._spellSig
end

-----------------------------------------------------------------------------
-- Work on the next frame, once for all the changes of a moment
-----------------------------------------------------------------------------
function C.Process()
    local changed = false
    if next(dirtyBags) then changed = scanBags() or changed end
    if next(dirtySlots) then changed = scanSlots() or changed end
    if spellsDirty then changed = scanSpells() or changed end
    if (changed or ns.db and ns.db.bestOnly) and ns.RequestLayout then ns.RequestLayout() end
    if ns.Painter then ns.Painter.MarkAll("counts") end
    return changed
end

-- the first full read (PLAYER_LOGIN): synchronous, so the skeleton gets its layout in the login window
function C.ReadAll()
    for _, bag in ipairs(C.BAGS) do dirtyBags[bag] = true end
    for _, s in ipairs(C.EQUIP_SLOTS) do dirtySlots[s] = true end
    spellsDirty = true
    scanBags()
    scanSlots()
    scanSpells()
end

-----------------------------------------------------------------------------
-- The entries of the bar
-----------------------------------------------------------------------------
local function itemName(id)
    local info = Kit.Items.Get(id)
    return info and info.name or nil
end

local function itemIcon(id)
    local info = Kit.Items.Get(id)
    return info and info.icon or nil
end

local function byName(a, b)
    local an, bn = a.name or "", b.name or ""
    if an ~= bn then return an < bn end
    return a.key < b.key
end

-- -> { cats = { key, ... } (shown, in order), byCat = { [key] = { entries } }, entries = { all, in order } }
function C.Plan()
    local db = ns.db or {}
    local cats, hidden = db.categories or {}, db.hidden or {}
    local byCat = {}
    local function add(e)
        local list = byCat[e.category]
        if not list then
            list = {}
            byCat[e.category] = list
        end
        list[#list + 1] = e
    end
    local items = {}
    for id, count in pairs(present) do
        local r = itemClass[id]
        if r and cats[r.cat] and not hidden["item:" .. id] then
            items[#items + 1] = { type = "item", id = id, key = "item:" .. id, hideKey = "item:" .. id, category = r.cat,
                name = itemName(id), icon = itemIcon(id), plainCount = count, lowThreshold = r.low, effect = r.effect,
                minLevel = r.minLevel, ilvl = r.ilvl }
        end
    end
    if cats.trinket then
        for _, slot in ipairs(C.EQUIP_SLOTS) do
            local e = equipped[slot]
            if e and not hidden["item:" .. e.id] then
                local okT, tex = call(_G.GetInventoryItemTexture, "player", slot)
                items[#items + 1] = { type = "item", id = e.id, key = "slot:" .. slot, hideKey = "item:" .. e.id,
                    inventorySlot = slot, category = "trinket", name = itemName(e.id),
                    icon = okT and (Kit.Num(tex) or Kit.Str(tex)) or itemIcon(e.id) }
            end
        end
    end
    if db.bestOnly then
        local okL, lvl = call(_G.UnitLevel, "player")
        items = NR.FilterBest(items, okL and Kit.Num(lvl) or 999)
    end
    for _, e in ipairs(items) do add(e) end
    -- spells: one button per family (the highest rank) or one per rank
    local all = db.spellRanks == "all"
    local fam = {}
    for _, s in ipairs(spells) do
        local hideKey = "spell:" .. s.lowerName
        if cats[s.category] and not hidden[hideKey] then
            local key = all and (hideKey .. ":" .. s.id) or hideKey
            local e = { type = "spell", id = s.id, key = key, hideKey = hideKey, category = s.category, name = s.name,
                lowerName = s.lowerName, icon = s.icon, lowRank = s.lowRank }
            if all then
                add(e)
            else
                local prev = fam[key]
                -- the highest rank: not a low rank when the client says so, else the later one in the book
                if not prev or not (s.lowRank == true and prev.lowRank ~= true) then fam[key] = e end
            end
        end
    end
    if not all then
        for _, e in pairs(fam) do add(e) end
    end
    for _, list in pairs(byCat) do table.sort(list, byName) end
    if cats.memo and ns.Memo then
        local list = {}
        for _, m in ipairs(ns.Memo.List()) do
            list[#list + 1] = { type = "memo", key = "memo:" .. m.id, memoId = m.id, category = "memo" }
        end
        list[#list + 1] = { type = "memoadd", key = "memo:+", category = "memo" }
        byCat.memo = list
    end
    local order, entries = {}, {}
    for _, cat in ipairs(ns.order) do
        local list = byCat[cat]
        if list and #list > 0 and cats[cat] then
            order[#order + 1] = cat
            for _, e in ipairs(list) do entries[#entries + 1] = e end
        end
    end
    return { cats = order, byCat = byCat, entries = entries }
end

-- forms of the bar that are a buff (hunter aspects, paladin auras): for the gold edges
function C.AuraFormEntries()
    local class = playerClass()
    if not (class and D.AURA_FORM_CLASSES[class]) then return {} end
    local out = {}
    for _, s in ipairs(spells) do
        if s.category == "forms" then out[#out + 1] = s end
    end
    return out
end

-- (for the tests and the developer check)
function C.ItemClass(itemID) return itemClass[itemID] end
function C.SpellClass(spellID) return spellClass[spellID] end
function C.Forget(itemID) itemClass[itemID] = nil end
-- (/ezub refresh: every item and spell is judged again)
function C.Reset()
    for id in pairs(itemClass) do itemClass[id] = nil end
    for id in pairs(spellClass) do spellClass[id] = nil end
    for link in pairs(equipUse) do equipUse[link] = nil end
    for slot in pairs(C._slotTries) do C._slotTries[slot] = nil end
    C.MarkAll()
end
