--===========================================================================
-- EzWoW - Utility Bar
-- Modules/Dev.lua : the read-only developer API (EzWoW-DevCheck reads it) and
-- the developer's flicker check. Users never see anything of it.
--===========================================================================
-- Kit.Dev.Register publishes, as _G.EzWoW_DevAPI.addons["EzWoW-UtilityBar"]:
--   api 1
--   Buttons() -> { { key, label, kind = "item"|"spell", id, slot, isForm, countText (the shown text),
--                    shownRemain (seconds left on the shown cooldown, "secret" in combat), desaturated,
--                    dataPending (the item's data is away, or the bar keeps a look on purpose now) } }
--   Expect()  -> { { key, kind, id, dim, held ("cast"|"settle"|"data"), usable, gameUsable, onCD, empty,
--                    active, count, byReagents } }: the bar's own reasons for each look
--   Windows() -> the window names; Slash() -> the slash command key; Memos() -> number of memos
-- Flicker: an icon that turns into the same look (gray / bright) twice within 1 s is noted once through
-- Kit.Dev.Note (kind "display"), with the game's answers at each change; only while the developer check
-- listens. The last ones stay for this session (/ezub flicker).
local ADDON_NAME, ns = ...
local Kit = ns.Kit
local type, pairs, ipairs, pcall, tostring, string, table, math = type, pairs, ipairs, pcall, tostring, string, table, math

local Dev = {}
ns.Dev = Dev

local function shownRemain(b)
    local cd = b.cooldown
    if not cd or not cd:IsShown() then return 0 end
    local ok, s, d = pcall(cd.GetCooldownTimes, cd)
    if not ok then return nil end
    if Kit.IsSecret(s) or Kit.IsSecret(d) then return "secret" end
    s, d = Kit.Num(s), Kit.Num(d)
    if not s or not d or d <= 0 then return 0 end
    local r = (s + d) / 1000 - GetTime()
    return r > 0 and r or 0
end

local function textOf(fs)
    if not fs then return nil end
    local ok, t = pcall(fs.GetText, fs)
    if not ok then return nil end
    if Kit.IsSecret(t) then return t end
    return t or ""
end

function Dev.Buttons()
    local out = {}
    for i, b in ipairs(ns.buttons or {}) do
        local e = b.entry
        if e and (e.type == "item" or e.type == "spell") and b:IsVisible() then
            local st = ns.Facts.State(e.key)
            local okD, desat = pcall(b.icon.IsDesaturated, b.icon)
            local desaturated
            if okD then desaturated = Kit.Bool(desat) end
            out[#out + 1] = {
                key = "UtilityBar" .. i, label = "UtilityBar " .. i, kind = e.type, id = e.id, slot = e.inventorySlot,
                isForm = e.category == "forms", countText = textOf(b.count), shownRemain = shownRemain(b),
                desaturated = desaturated,
                dataPending = (not ns.Facts.ItemDataReady(e)) or st.held ~= nil or st.loading == true,
            }
        end
    end
    return out
end

function Dev.Expect()
    local out = {}
    for i, b in ipairs(ns.buttons or {}) do
        local e = b.entry
        if e and b:IsVisible() then
            local st = ns.Facts.State(e.key)
            out[#out + 1] = { key = "UtilityBar" .. i, kind = e.type, id = e.id, dim = st.dim, held = st.held,
                usable = st.usable, gameUsable = st.gameUsable, onCD = st.onCD, empty = st.empty, active = st.active,
                count = st.shownN, byReagents = st.byReagents }
        end
    end
    return out
end

function Dev.Windows()
    return { "EzWoWUtilityBarFrame", "EzWoWUtilityBarConfig", "EzWoWUtilityBarDonate", "EzWoWUtilityBarMemoEditor" }
end

function Dev.Slash() return { "EZWOWUTILITYBAR" } end

function Dev.Memos() return #(ns.Memo and ns.Memo.List() or {}) end

Dev.provider = { api = 1, Buttons = Dev.Buttons, Expect = Dev.Expect, Windows = Dev.Windows, Slash = Dev.Slash,
    Memos = Dev.Memos }
Kit.Dev.Register(ADDON_NAME or "EzWoW-UtilityBar", Dev.provider)

-----------------------------------------------------------------------------
-- Flicker check (2026-11-26, user: "the bar sometimes flickers gray")
-----------------------------------------------------------------------------
local WINDOW, QUIET, KEEP = 1, 3, 20
Dev.flicker = {}
Dev.on = false

-- on only while the developer check listens (asked once, after every addon loaded)
function Dev.Login()
    local reg = _G.EzWoW_DevAPI
    Dev.on = type(reg) == "table" and type(reg.Note) == "function"
    if Dev.on then ns.Painter.onLook = Dev.Track end
end

local function why(st, dim)
    local parts = { dim and "회색" or "밝음", "쓸 수 있음 " .. tostring(st.gameUsable) }
    if st.held then parts[#parts + 1] = "모습 유지 " .. st.held end
    if st.noResource then parts[#parts + 1] = "자원 부족" end
    if st.shownN ~= nil then parts[#parts + 1] = "개수 " .. tostring(st.shownN) .. (st.byReagents and "(재료)" or "") end
    if st.onCD then parts[#parts + 1] = "재사용 대기" end
    if st.active then parts[#parts + 1] = "변신 중" end
    if Kit.InCombat() then parts[#parts + 1] = "전투" end
    return table.concat(parts, " · ")
end

-- one icon's look in a pass; a record when it turned into the same look twice within WINDOW
function Dev.Track(b, e, st, t)
    local dim = st.dim and true or false
    local tr = b.flickerTrack
    if not tr or tr.key ~= e.key then
        b.flickerTrack = { key = e.key, dim = dim, marks = {} }
        return nil
    end
    if tr.dim == dim then return nil end
    tr.dim = dim
    local marks = tr.marks
    marks[#marks + 1] = { t = t, why = why(st, dim) }
    while #marks > 3 do table.remove(marks, 1) end
    if #marks < 3 or t - marks[1].t > WINDOW or t < (tr.quietUntil or 0) then return nil end
    tr.quietUntil = t + QUIET
    tr.marks = {}
    local rec = { name = tostring(e.name or e.id), id = e.id, kind = e.type, look = dim and "회색" or "밝음",
        first = string.format("%.2f", marks[2].t - marks[1].t), gap = string.format("%.2f", marks[3].t - marks[2].t),
        m1 = marks[1].why, m2 = marks[2].why, m3 = marks[3].why }
    Dev.flicker[#Dev.flicker + 1] = rec
    while #Dev.flicker > KEEP do table.remove(Dev.flicker, 1) end
    -- (the three looks in the message: the developer check keeps only the text)
    Kit.Dev.Note(ADDON_NAME or "EzWoW-UtilityBar", "display", "flicker:" .. e.type .. ":" .. tostring(e.id),
        string.format("UtilityBar %s: 1초 안에 %s 2번 (처음 %s초, 사이 %s초) · %s > %s > %s", rec.name, rec.look, rec.first,
            rec.gap, rec.m1, rec.m2, rec.m3), rec)
    return rec
end

function Dev.ShowFlicker(count)
    local list = Dev.flicker
    if #list == 0 then
        ns.Print("깜박임 기록 없음" .. (Dev.on and "" or " (개발 점검이 켜진 PC에서만 기록)"))
        return
    end
    for i = math.max(1, #list - (count or 5) + 1), #list do
        local r = list[i]
        ns.Print(string.format("%s: %s 2번 (처음 %s초, 사이 %s초)", r.name, r.look, r.first, r.gap))
        ns.Print("  1) " .. tostring(r.m1))
        ns.Print("  2) " .. tostring(r.m2))
        ns.Print("  3) " .. tostring(r.m3))
    end
end

function Dev.ClearFlicker() Dev.flicker = {} end
