--===========================================================================
-- EzWoW - Utility Bar
-- Core/Init.lua : namespace, style, settings (defaults, normalising, numbered
-- migrations) and small text helpers
--===========================================================================
-- The addon has three layers:
--   * the secure skeleton (UI/Skeleton.lua): secure buttons and headers made at
--     PLAYER_LOGIN; attributes, positions and show / hide change only out of
--     combat (Kit.AfterCombat), except the folding of a category, which a
--     header click does in combat too through a restricted snippet;
--   * the painter (UI/Painter.lua): counts, cooldowns, the gray look, borders,
--     header labels; it never stops in combat and hands secret values straight
--     to the game's display functions;
--   * the data (Data/*, Modules/Facts.lua, Modules/Catalog.lua): what gets a
--     button, read from the game's item and spell facts, changed per bag, slot
--     or spell.
local ADDON_NAME, ns = ...
local Kit = ns.Kit
local type, pairs, ipairs, tonumber, tostring, pcall = type, pairs, ipairs, tonumber, tostring, pcall

_G.EzWoW_UtilityBar = ns

ns.ADDON_NAME = ADDON_NAME or "EzWoW-UtilityBar"
ns.TITLE = "EzWoW - Utility Bar"
ns.MEDIA_PATH = "Interface\\AddOns\\EzWoW-UtilityBar\\Media\\"
ns.DONATE_URL = "https://buymeacoffee.com/qqhrqqhr2"

-----------------------------------------------------------------------------
-- EzWoW style (brand accent: purple #C9A4EF)
-----------------------------------------------------------------------------
ns.Style = {
    bgPrimary   = { 0.071, 0.094, 0.122, 0.93 },
    bgSecondary = { 0.114, 0.157, 0.192, 0.96 },
    bgInput     = { 0.047, 0.067, 0.086, 0.96 },
    border      = { 0.204, 0.298, 0.357, 1.00 },
    textBody    = { 0.929, 0.957, 0.969, 1.00 },
    textMuted   = { 0.655, 0.725, 0.773, 1.00 },
    accent      = { 0.788, 0.643, 0.937, 1.00 },
    accentHex   = "C9A4EF",
    gold        = { 0.950, 0.760, 0.330, 1.00 },
    warning     = { 0.906, 0.486, 0.439, 1.00 },
    disabled    = { 0.388, 0.447, 0.482, 1.00 },
}

-----------------------------------------------------------------------------
-- Categories and settings
-----------------------------------------------------------------------------
ns.DEFAULT_ORDER = {
    "potion", "trinket", "elixir", "weaponbuff", "food", "bandage", "camping", "quest", "travel",
    "engineering", "other", "profession", "forms", "classskill", "reagent", "memo",
}

ns.DEFAULTS = {
    size          = 36,
    columns       = 8,
    locked        = false,
    visible       = true,
    opacity       = 1,
    fade          = false,
    categories    = {},
    collapsed     = {},
    hidden        = {},
    language      = "auto",
    unified       = false,
    spellRanks    = "highest",
    bestOnly      = false,
    growUp        = false,
    lowStockWarn  = true,
    autoSummonPet = false,
}

ns.LANG_CODES = { auto = true, koKR = true, enUS = true, deDE = true, frFR = true, esES = true, ruRU = true,
    zhCN = true, zhTW = true }

ns.order = {}
for i, k in ipairs(ns.DEFAULT_ORDER) do ns.order[i] = k end

-----------------------------------------------------------------------------
-- Helpers
-----------------------------------------------------------------------------
function ns.IsSecret(value) return Kit.IsSecret(value) end

-- lower case for ASCII and Cyrillic (UTF-8 byte arithmetic); secret or non-text -> ""
function ns.LowerText(str)
    str = Kit.Str(str) or ""
    local s = str:lower()
    s = s:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    s = s:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    s = s:gsub("\208\129", "\209\145")
    return s
end

function ns.GetVersion()
    local getter = (C_AddOns and C_AddOns.GetAddOnMetadata) or _G.GetAddOnMetadata
    if type(getter) == "function" then
        local ok, ver = pcall(getter, ns.ADDON_NAME, "Version")
        ver = ok and Kit.Str(ver) or nil
        if ver and ver ~= "" and not ver:find("^@") then return ver end
    end
    return ""
end

function ns.Print(msg)
    print("|cffC9A4EF" .. ns.TITLE .. ":|r " .. tostring(msg or ""))
end

-- Fits a label: shrinks the text (SetTextScale keeps the font object, so a font
-- addon still applies) and then cuts whole UTF-8 characters with "...".
function ns.FitText(fs, text, maxWidth, baseSize, minSize)
    if not fs then return end
    text = Kit.Str(text) or ""
    if fs.SetWordWrap then fs:SetWordWrap(false) end
    if fs.SetTextScale then fs:SetTextScale(1) end
    local font, rawSize, flags = fs:GetFont()
    if not font then
        fs:SetText(text)
        return
    end
    local function applySize(size)
        if fs.SetTextScale and rawSize and rawSize > 0 then
            fs:SetTextScale(size / rawSize)
        else
            fs:SetFont(font, size, flags)
        end
    end
    applySize(baseSize)
    fs:SetText(text)
    local size = baseSize
    while (fs:GetStringWidth() or 0) > maxWidth and size > minSize do
        size = size - 0.5
        applySize(size)
    end
    local guard = #text
    while #text > 0 and (fs:GetStringWidth() or 0) > maxWidth and guard > 0 do
        guard = guard - 1
        local cut = Kit.Cut(text, #text - 1) or ""
        if cut == text then break end
        text = cut
        fs:SetText(text .. "...")
    end
end

-----------------------------------------------------------------------------
-- Saved settings: numbered steps (each runs once, marked in db.kitSteps) and
-- a normalising pass at every login (a bad value never reaches the layout).
-- Key names stay as they were: the player's settings carry over.
-----------------------------------------------------------------------------
ns.MIGRATIONS = {
    -- 1. the developer's flicker records move to the developer check (Kit.Dev.Note)
    [1] = function(db)
        db.devFlicker = nil
    end,
    -- 2. the memo group (new): shown, open, last in the order
    [2] = function(db)
        if type(db.order) == "table" then
            local have = false
            for _, k in ipairs(db.order) do if k == "memo" then have = true end end
            if not have then db.order[#db.order + 1] = "memo" end
        end
        if type(db.categories) == "table" and db.categories.memo == nil then db.categories.memo = true end
        if type(db.collapsed) == "table" and db.collapsed.memo == nil then db.collapsed.memo = false end
    end,
    -- 3. memos (account-wide): { list = { { id, text } }, nextId }
    [3] = function(db)
        if type(db.memos) ~= "table" then db.memos = { list = {}, nextId = 1 } end
    end,
}

local function clampNumber(v, lo, hi, default)
    v = Kit.Num(v)
    if not v then return default end
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function boolOr(v, default)
    if type(v) == "boolean" then return v end
    return default
end

function ns.NormalizeDB(db)
    for k, v in pairs(ns.DEFAULTS) do
        if db[k] == nil then
            if type(v) == "table" then db[k] = {} else db[k] = v end
        end
    end
    db.size = math.floor(clampNumber(db.size, 24, 64, 36) + 0.5)
    db.columns = math.floor(clampNumber(db.columns, 1, 16, 8) + 0.5)
    db.opacity = clampNumber(db.opacity, 0.3, 1, 1)
    if db.manualWidth ~= nil then db.manualWidth = clampNumber(db.manualWidth, 190, 900, nil) end
    if db.manualHeight ~= nil then db.manualHeight = clampNumber(db.manualHeight, 48, 900, nil) end
    for _, key in ipairs({ "locked", "visible", "fade", "unified", "bestOnly", "growUp", "lowStockWarn",
        "autoSummonPet" }) do
        db[key] = boolOr(db[key], ns.DEFAULTS[key])
    end
    if db.spellRanks ~= "all" then db.spellRanks = "highest" end
    if not ns.LANG_CODES[db.language] then db.language = "auto" end
    local p = db.position
    if p ~= nil then
        if type(p) ~= "table" or type(p[1]) ~= "string" or type(p[2]) ~= "string"
            or not Kit.Num(p[3]) or not Kit.Num(p[4]) then
            db.position = nil
        end
    end

    if type(db.categories) ~= "table" then db.categories = {} end
    db.categories.bomb = nil
    if type(db.collapsed) ~= "table" then db.collapsed = {} end
    if type(db.hidden) ~= "table" then db.hidden = {} end

    local valid = {}
    for _, key in ipairs(ns.DEFAULT_ORDER) do valid[key] = true end
    local order, seen = {}, {}
    if type(db.order) == "table" then
        for _, key in ipairs(db.order) do
            if valid[key] and not seen[key] then
                order[#order + 1] = key
                seen[key] = true
            end
        end
    end
    for _, key in ipairs(ns.DEFAULT_ORDER) do
        if not seen[key] then
            order[#order + 1] = key
            seen[key] = true
        end
    end
    db.order = order
    for _, key in ipairs(order) do
        if db.categories[key] == nil then db.categories[key] = true end
        if db.collapsed[key] == nil then db.collapsed[key] = false end
    end

    local memos = db.memos
    if type(memos) ~= "table" then
        memos = {}
        db.memos = memos
    end
    if type(memos.list) ~= "table" then memos.list = {} end
    local kept, maxId = {}, 0
    for _, m in ipairs(memos.list) do
        local id = Kit.Num(type(m) == "table" and m.id or nil)
        if id and type(m.text) == "string" then
            kept[#kept + 1] = m
            if id > maxId then maxId = id end
        end
    end
    memos.list = kept
    memos.nextId = math.max(Kit.Num(memos.nextId) or 1, maxId + 1)
    return db
end

function ns:InitDB()
    if type(_G.EzWoW_UtilityBarDB) ~= "table" then _G.EzWoW_UtilityBarDB = {} end
    local db = _G.EzWoW_UtilityBarDB
    -- the steps need the tables they touch: defaults first
    for k, v in pairs(ns.DEFAULTS) do
        if db[k] == nil then
            if type(v) == "table" then db[k] = {} else db[k] = v end
        end
    end
    Kit.Migrate(db, ns.MIGRATIONS)
    ns.NormalizeDB(db)
    self.db = db
    self.order = db.order
    return db
end
