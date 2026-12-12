--===========================================================================
-- EzWoW - Utility Bar
-- UI/Painter.lua : everything the player sees on the bar that is not a
-- secure change - counts, cooldowns, the gray look, active-form edges,
-- borders, header labels, the lock look. It runs in combat as out of it.
--===========================================================================
-- * Events only mark what changed (a button, or a kind for all buttons); one
--   pass runs on the next frame, at most every MIN_GAP seconds (2026-11-22:
--   events redrew every icon several times a frame, 2.3 ms per frame).
-- * Nothing runs per frame while nothing changes: the end of a hold or of an
--   item cooldown wakes the painter with a timer or the cooldown's own end.
-- * Secret values (combat) go straight to the game: a spell cooldown as a
--   DurationObject, a reagent count as the game's own count text.
local _, ns = ...
local Kit = ns.Kit
local F = ns.Facts
local type, pairs, ipairs, pcall, tostring, next, math = type, pairs, ipairs, pcall, tostring, next, math

local P = {}
ns.Painter = P

P.MIN_GAP = 0.05
P.passes = 0

local flags = {}          -- kind -> true for every button ("all", "cooldown", "usable", "counts", "forms")
local marked = {}         -- button -> true
local queued, lastAt = false, -10
local cooldownEvent = false

local function now()
    local ok, t = pcall(GetTime)
    return ok and Kit.Num(t) or 0
end

local function run()
    queued = false
    lastAt = now()
    P.Run()
end

function P.Request()
    if queued then return end
    queued = true
    local wait = P.MIN_GAP - (now() - lastAt)
    if wait > 0.001 and C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(wait, run)
    else
        Kit.Defer("EzWoW-UtilityBar.paint", run)
    end
end

function P.MarkAll(kind)
    flags[kind or "all"] = true
    P.Request()
end

function P.Mark(b)
    if b then
        marked[b] = true
        P.Request()
    end
end

-- the game said cooldowns changed: secret (combat) spell cooldowns are drawn again only then
function P.CooldownEvent()
    cooldownEvent = true
    flags.cooldown = true
    P.Request()
end

-- a timer for the end of a hold (the look is looked at again then)
local wakeAt
function P.WakeAt(t)
    if type(t) ~= "number" then return end
    local cur = now()
    if wakeAt and wakeAt <= t and wakeAt > cur then return end
    wakeAt = t
    if C_Timer and type(C_Timer.After) == "function" then
        C_Timer.After(math.max(0.01, t - cur + 0.01), function()
            if wakeAt == t then wakeAt = nil end
            P.MarkAll("usable")
        end)
    end
end

-----------------------------------------------------------------------------
-- Colours
-----------------------------------------------------------------------------
local QUALITY_FALLBACK = { [2] = { 0.12, 0.85, 0.00 }, [3] = { 0.00, 0.44, 0.87 }, [4] = { 0.64, 0.21, 0.93 },
    [5] = { 1.00, 0.50, 0.00 } }

function P.BorderColor(quality)
    local q = Kit.Num(quality)
    if q and q >= 2 then
        local c = _G.ITEM_QUALITY_COLORS and _G.ITEM_QUALITY_COLORS[q]
        if type(c) == "table" and Kit.Num(c.r) then return c.r * 0.85, c.g * 0.85, c.b * 0.85, 0.95 end
        local f = QUALITY_FALLBACK[q]
        if f then return f[1], f[2], f[3], 0.95 end
    end
    return 0.17, 0.22, 0.26, 0.90
end

-----------------------------------------------------------------------------
-- Cooldowns
-----------------------------------------------------------------------------
-- In combat the game gives spell cooldowns as secret values. The game's DurationObject draws them without
-- reading (C_Spell.GetSpellCooldownDuration + SetCooldownFromDurationObject); otherwise the secret values go
-- to SetCooldown. No finish flash on these draws (2026-11-20: it kept going off in combat).
-- -> "duration" / "secret" / nil
function P.DrawSecretCooldown(b, start, duration)
    local entry, cd = b.entry, b.cooldown
    if not cd then return nil end
    if cd.SetDrawBling then pcall(cd.SetDrawBling, cd, false) end
    local api = C_Spell and C_Spell.GetSpellCooldownDuration
    if entry and entry.type == "spell" and type(api) == "function"
        and type(cd.SetCooldownFromDurationObject) == "function" then
        local ok, durationObject = pcall(api, entry.id)
        if ok and durationObject and pcall(cd.SetCooldownFromDurationObject, cd, durationObject) then
            return "duration"
        end
    end
    if cd.SetCooldown and pcall(cd.SetCooldown, cd, start, duration) then return "secret" end
    return nil
end

local function faded()
    local f = ns.MainFrame
    local ok, a = pcall(f.GetAlpha, f)
    a = ok and Kit.Num(a) or 1
    return a < 0.5
end

-- -> on cooldown now (true / false), drawn from a secret value, only the global cooldown (true: the swipe
--    is drawn but a spell the game calls unusable stays grey under it - else it lights up for each cast)
local function paintCooldown(b, e, st, dataReady, t)
    local start, duration, _, secret, active, gcd = F.GetCooldownInfo(e)
    local cd = b.cooldown
    if secret then
        if cooldownEvent or not st.secretDrawn then
            P.DrawSecretCooldown(b, start, duration)
            st.secretDrawn = true
        end
        cd:Show()
        st.lastStart, st.lastDuration, st.lastGCD = nil, nil, nil
        -- (flag unknown in combat: keep the grey)
        return active == true, true, gcd ~= false
    end
    st.secretDrawn = nil
    start, duration, gcd = F.KeptCooldown(st, start, duration, dataReady, t, gcd)
    local onCD = start > 0 and duration > 0 and (start + duration) > (t + 0.05)
    if onCD then
        if st.lastStart ~= start or st.lastDuration ~= duration or not st.cdShown then
            -- (no finish flash while the bar is faded out)
            if cd.SetDrawBling then cd:SetDrawBling(not faded()) end
            if type(_G.CooldownFrame_Set) == "function" then
                _G.CooldownFrame_Set(cd, start, duration, 1)
            elseif cd.SetCooldown then
                cd:SetCooldown(start, duration)
            end
            st.lastStart, st.lastDuration = start, duration
        end
        cd:Show()
        st.cdShown, st.lastGCD = true, gcd
    else
        if st.cdShown or st.lastStart then
            if cd.Clear then pcall(cd.Clear, cd) end
            cd:Hide()
        end
        st.lastStart, st.lastDuration, st.lastGCD, st.cdShown = nil, nil, nil, nil
    end
    return onCD, false, onCD and gcd == true
end

-----------------------------------------------------------------------------
-- Counts
-----------------------------------------------------------------------------
local function showCount(b, st, text, low)
    if st.countText ~= text or st.countLow ~= low then
        st.countText, st.countLow = text, low
        if low then b.count:SetTextColor(1, 0.32, 0.32) else b.count:SetTextColor(1, 1, 1) end
        b.count:SetText(text)
    end
end

local function waived(e)
    local D = ns.Data
    if not D.VENDOR_REAGENTS[e.id] then return false end
    local ok, v = pcall(_G.IsPlayerSpell, D.REAGENT_ECONOMY_SPELL)
    return ok and Kit.Bool(v) == true
end

-- -> empty (count 0, plain), the plain number shown (or nil), byReagents, kept ("data" while a count is kept)
local function paintCount(b, e, st, db, usable)
    if e.type == "item" and not e.inventorySlot then
        local n, byReagents, secret = F.ItemUses(e, st)
        if n == nil and secret then
            -- in combat the reagent number is a secret value: the game's own count text, live
            local sid = F.ItemUseSpell(e.id)
            local disp = sid and F.SpellDisplayCount(sid)
            if Kit.IsSecret(disp) or disp ~= nil then
                b.count:SetText(disp)
                st.countText = nil
            end
            return st.plainN == 0, st.plainN, true
        end
        if n == nil then return false, nil, byReagents end
        st.plainN = n
        local low = db.lowStockWarn and e.lowThreshold and n > 0 and n <= e.lowThreshold and not waived(e) or false
        if low then
            b.border:SetVertexColor(0.90, 0.26, 0.22, 0.98)
            st.borderLow = true
            showCount(b, st, tostring(n), true)
        else
            if st.borderLow then st.borderLow, st.borderQ = nil, nil end
            showCount(b, st, F.CountText(e, n, byReagents), false)
        end
        return n == 0, n, byReagents
    elseif e.type == "spell" then
        local n, byReagents, secret = F.SpellUses(e)
        -- With Reagent Economy, the game can allow a cast while its reagent count still reads zero.
        if n and byReagents and (n ~= 0 or usable ~= true) then
            st.plainN = n
            showCount(b, st, F.CountText(e, n, true), false)
            return n == 0, n, true
        end
        if secret and (byReagents or st.plainN ~= nil) then
            local disp = F.SpellDisplayCount(e.id)
            local text = Kit.Str(disp)
            if text ~= "" and (text ~= "0" or usable ~= true) then
                if Kit.IsSecret(disp) or disp ~= nil then
                    b.count:SetText(disp)
                    st.countText = nil
                end
                return usable ~= true and st.plainN == 0, st.plainN, true
            end
        end
        st.plainN = nil
        showCount(b, st, "", false)
        return false, nil, false
    end
    showCount(b, st, "", false)
    return false, nil, false
end

-----------------------------------------------------------------------------
-- One action button
-----------------------------------------------------------------------------
local ctx = {}

function P.PaintButton(b, t)
    local e = b.entry
    if not e then return end
    local db = ns.db or {}
    local st = F.State(e.key)
    st.button = b
    local dataReady = F.ItemDataReady(e)

    -- icon and quality border (the item's data fills in when it comes; a value once seen stays)
    local icon, quality
    if e.type == "item" then
        local info, state = Kit.Items.Get(e.id)
        if e.inventorySlot then
            local ok, tex = pcall(_G.GetInventoryItemTexture, "player", e.inventorySlot)
            icon = ok and (Kit.Num(tex) or Kit.Str(tex)) or nil
            local okQ, q = pcall(_G.GetInventoryItemQuality, "player", e.inventorySlot)
            quality = okQ and Kit.Num(q) or nil
        end
        icon = icon or (info and info.icon) or e.icon
        quality = quality or (info and info.quality)
        st.loading = state == "loading" or nil
        if state == "loading" then Kit.Items.OnReady(e.id, b, P.ItemArrived) end
    else
        icon = e.icon
    end
    if icon and st.icon ~= icon then
        b.icon:SetTexture(icon)
        st.icon = icon
    end

    local usable, noResource = F.IsEntryUsable(e)
    local empty, shownN, byReagents = paintCount(b, e, st, db, usable)
    if not st.borderLow and st.borderQ ~= (quality or 0) then
        b.border:SetVertexColor(P.BorderColor(quality))
        st.borderQ = quality or 0
    end

    local onCD, _, gcdOnly = paintCooldown(b, e, st, dataReady, t)

    local shown, held = F.ShownUsable(e, st, usable, noResource, ctx.casting, t, dataReady)
    local active = F.IsActiveForm(e, ctx.formIDs, ctx.formNames)
    -- An item reported unusable stays gray independently of the cooldown that
    -- happens to be readable. Its cooldown swipe is rendered separately.
    local shortage = noResource
    if e.type == "spell" then shortage = st.resourceShort == true end
    local spellCooldown = e.type == "spell" and onCD and not gcdOnly and not shortage
    local dim = (shown == false and not spellCooldown and not active) or empty
    if st.dim ~= dim or st.dimResource ~= shortage then
        b.shade:SetAlpha(shortage and 0.75 or 0.52)
        b.shade:SetShown(dim)
        b.icon:SetDesaturated(dim)
        -- A restriction can end without a second usability event.
        -- Recheck once on the transition, never poll an idle button.
        if dim and not st.dim and e.type == "spell" and C_Timer and C_Timer.After then
            C_Timer.After(1, function()
                if b.entry == e and st.dim and b:IsShown() and F.IsEntryUsable(e) == true then
                    P.Mark(b)
                end
            end)
        end
        st.dim, st.dimResource = dim, shortage
    end
    st.noResource = noResource
    if st.active ~= active then
        for _, edge in ipairs(b.activeEdges) do edge:SetShown(active) end
        st.active = active
    end
    if not held and (st.cdKept or st.usesKept) then held = "data" end
    st.held = held
    st.usable, st.gameUsable, st.onCD, st.empty, st.shownN, st.byReagents = shown, usable, onCD, empty, shownN, byReagents
    if held then
        -- (a hold with no end ahead - uses kept while the item's data stays away - looks again in a second,
        --  not on every frame)
        local at = F.HoldEndsAt(st, held, t)
        if not at or at <= t then at = t + 1 end
        P.WakeAt(at)
    end
    if P.onLook then P.onLook(b, e, st, t) end
end

-- a memo button: the icon of its first item link, else a note
function P.PaintMemo(b)
    if b.isAdd then return end
    local e = b.entry
    local memo = e and ns.Memo and ns.Memo.Get(e.memoId)
    local icon = memo and ns.Memo.Icon(memo) or ns.Memo.NOTE_ICON
    if b.memoIcon ~= icon then
        b.icon:SetTexture(icon)
        b.memoIcon = icon
    end
    b.count:SetText("")
end

function P.ItemArrived(b)
    P.Mark(b)
end

-- the whole pass (once per moment)
function P.Run()
    P.passes = P.passes + 1
    local t = now()
    ctx.casting = F.PlayerCasting(t)
    ctx.formIDs, ctx.formNames = F.ActiveForms()
    local all = flags.all or flags.cooldown or flags.usable or flags.counts or flags.forms
    flags = {}
    local only = marked
    marked = {}
    for _, b in ipairs(ns.buttons) do
        if b.entry and b:IsShown() and (all or only[b]) then P.PaintButton(b, t) end
    end
    for _, b in ipairs(ns.memoButtons) do
        if b.entry and b:IsShown() and (all or only[b]) then P.PaintMemo(b) end
    end
    cooldownEvent = false
    if next(only) ~= nil or all then P.HeaderCounts() end
end

-- a button shown again (its category opened, also by a header click in combat): drawn again
function P.SetupButton(b)
    b:HookScript("OnShow", function(self) P.Mark(self) end)
    if b.cooldown and b.cooldown.HookScript then
        -- (the natural end of a cooldown fires no event; the look follows it)
        b.cooldown:HookScript("OnCooldownDone", function() P.Mark(b) end)
    end
end

-----------------------------------------------------------------------------
-- Decor: header labels, the lock look, the hover look (no secure change)
-----------------------------------------------------------------------------
function P.HeaderLabel(h, slot)
    local S = ns.Skeleton
    local cat = h.cat
    local folded = S.IsFolded(slot)
    local n = S.applied.count[cat] or 0
    local text = (folded and ">  " or "v  ") .. ns:GetGroupLabel(cat) .. "  |  " .. n
    if h.labelText ~= text or h.labelWidth ~= S.applied.width then
        h.labelText, h.labelWidth = text, S.applied.width
        h.label:SetText(text)
        -- (keep clear of the drag grip)
        ns.UIKit:FitFontString(h.label, (S.applied.width or 200) - 50, 1)
    end
end

function P.HeaderCounts()
    local S = ns.Skeleton
    for slot, cat in pairs(S.slotCats or {}) do
        local h = S.headers[cat]
        if h then P.HeaderLabel(h, slot) end
    end
end

function P.Decor()
    local db = ns.db
    if not db then return end
    local S = ns.Skeleton
    local frame = ns.MainFrame
    local hover = ns.hoverUIActive
    local locked = db.locked
    if hover then
        frame:SetBackdropColor(0.071, 0.094, 0.122, 0.88)
        frame:SetBackdropBorderColor(0.788, 0.643, 0.937, 0.9)
    else
        frame:SetBackdropColor(0.071, 0.094, 0.122, locked and 0 or 0.93)
        frame:SetBackdropBorderColor(0.204, 0.298, 0.357, locked and 0 or 0.90)
    end
    for cat, h in pairs(S.headers) do
        local dragging = ns.draggingCategory == cat
        if dragging then
            h.bg:SetColorTexture(0.24, 0.19, 0.32, 0.98)
        elseif not h.hovered then
            h.bg:SetColorTexture(0.114, 0.157, 0.192, 0.92)
        end
        h.bg:SetAlpha(locked and 0 or 1)
        h.accent:SetAlpha(locked and 0 or 1)
        h.grip:SetShown(not locked)
        h.labelText = nil
    end
    P.HeaderCounts()
    if ns.Bar and ns.Bar.DecorControls then ns.Bar.DecorControls() end
end
