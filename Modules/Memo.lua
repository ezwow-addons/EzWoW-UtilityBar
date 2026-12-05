--===========================================================================
-- EzWoW - Utility Bar
-- Modules/Memo.lua : memos (kept for the whole account in EzWoW_UtilityBarDB)
-- and the rule for which EzWoW text box takes a Shift+clicked link
--===========================================================================
-- A memo is plain text with item and quest links in it. The bar shows one
-- button per memo in the "memo" category (the icon of its first item link,
-- else a note); the editor is UI/MemoEditor.lua.
--
-- Shift+clicked links: the chat box first (when it is open and no EzWoW box is
-- being typed in), then the EzWoW box being typed in, then the open one typed
-- in last. EzWoW addons with such a box list it in _G.EzWoW_LinkBoxes (api 1):
--   boxes[addon name] = { Open = fn, Focused = fn, TypedAt = fn }
--   seq: a number that grows each time any of the boxes is typed in; TypedAt
--        gives the box's last one (so "last" never ties)
-- and each takes a link only when the rule picks its own box, so two boxes
-- never both take one.
local _, ns = ...
local Kit = ns.Kit
local type, pairs, ipairs, pcall = type, pairs, ipairs, pcall

local M = {}
ns.Memo = M

M.MAX_BYTES = 4000
M.TITLE_BYTES = 60          -- a memo's own name (about 20 Korean letters)
M.NOTE_ICON = "Interface\\Icons\\INV_Misc_Note_01"
M.LINK_NAME = "EzWoW-UtilityBar"

local function store()
    local db = ns.db
    if not db then return nil end
    if type(db.memos) ~= "table" then db.memos = { list = {}, nextId = 1 } end
    if type(db.memos.list) ~= "table" then db.memos.list = {} end
    return db.memos
end

function M.List()
    local s = store()
    return s and s.list or {}
end

function M.Get(id)
    for _, m in ipairs(M.List()) do
        if m.id == id then return m end
    end
    return nil
end

function M.IndexOf(id)
    for i, m in ipairs(M.List()) do
        if m.id == id then return i end
    end
    return nil
end

local function changed(structural)
    if structural and ns.RequestLayout then ns.RequestLayout() end
    -- (the memo buttons only: their icon follows the first item link)
    if ns.Painter then
        for _, b in ipairs(ns.memoButtons or {}) do ns.Painter.Mark(b) end
    end
end

function M.Add(text)
    local s = store()
    if not s then return nil end
    local id = Kit.Num(s.nextId) or 1
    s.nextId = id + 1
    local memo = { id = id, text = Kit.Cut(Kit.Str(text) or "", M.MAX_BYTES) or "" }
    s.list[#s.list + 1] = memo
    changed(true)
    return memo
end

function M.Set(id, text)
    local memo = M.Get(id)
    if not memo then return false end
    text = Kit.Cut(Kit.Str(text) or "", M.MAX_BYTES) or ""
    if memo.text ~= text then
        memo.text = text
        changed(false)
    end
    return true
end

-- the name the player gave the memo, or nil
function M.Title(memo)
    local t = memo and Kit.Str(memo.title)
    if t and t:find("%S") then return t end
    return nil
end

-- names the memo ("" or nil: back to "Memo N"); control letters go, spaces at the ends go
function M.SetTitle(id, title)
    local memo = M.Get(id)
    if not memo then return false end
    title = Kit.Str(title) or ""
    title = title:gsub("[\1-\31\127]", ""):match("^%s*(.-)%s*$") or ""
    title = Kit.Cut(title, M.TITLE_BYTES) or ""
    local new = title ~= "" and title or nil
    if memo.title ~= new then
        memo.title = new
        changed(false)
    end
    return true
end

-- what the window and the bar call a memo: its own name, else "Memo N"
function M.Name(id)
    return M.Title(M.Get(id)) or string.format(ns:L("memoTitle"), M.IndexOf(id) or 0)
end

function M.Remove(id)
    local i = M.IndexOf(id)
    if not i then return false end
    table.remove(M.List(), i)
    changed(true)
    return true
end

-----------------------------------------------------------------------------
-- Text
-----------------------------------------------------------------------------
-- the first item in the text (an item link, or "item:123")
function M.FirstItemID(text)
    text = Kit.Str(text)
    if not text then return nil end
    return Kit.Num(text:match("|Hitem:(%d+)"))
end

function M.Icon(memo)
    local id = memo and M.FirstItemID(memo.text)
    if id then
        local info = Kit.Items.Get(id)
        if info and info.icon then return info.icon end
    end
    return M.NOTE_ICON
end

-- what the player reads: link codes become their [names], colours and textures go
function M.Plain(text)
    text = Kit.Str(text) or ""
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("|H.-|h(.-)|h", "%1"):gsub("|T.-|t", ""):gsub("|A.-|a", "")
    return text
end

-- tooltip lines: the text as written (links in their colours), at most 14 lines of 200 bytes
function M.TooltipLines(memo)
    local out = {}
    local text = Kit.Str(memo and memo.text) or ""
    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        if #out >= 14 then
            out[#out + 1] = "..."
            break
        end
        if line:find("%S") then
            if #line > 200 then line = (Kit.Cut(M.Plain(line), 200, "...") or "") end
            out[#out + 1] = line
        end
    end
    return out
end

-----------------------------------------------------------------------------
-- Which EzWoW box takes a link
-----------------------------------------------------------------------------
function M.LinkBoxes()
    local reg = _G.EzWoW_LinkBoxes
    if type(reg) ~= "table" or Kit.IsSecret(reg) then
        reg = { api = 1, boxes = {} }
        _G.EzWoW_LinkBoxes = reg
    end
    if type(reg.boxes) ~= "table" then reg.boxes = {} end
    return reg
end

-- a new "typed in" mark (the shared counter)
function M.Stamp()
    local reg = M.LinkBoxes()
    reg.seq = (Kit.Num(reg.seq) or 0) + 1
    return reg.seq
end

local function ask(box, fn)
    if type(box) ~= "table" or type(box[fn]) ~= "function" then return nil end
    local ok, v = pcall(box[fn])
    if not ok then return nil end
    return v
end

function M.ChatBoxOpen()
    local fn = (ChatFrameUtil and ChatFrameUtil.GetActiveWindow) or _G.ChatEdit_GetActiveWindow
    if type(fn) ~= "function" then return false end
    local ok, box = pcall(fn)
    return ok and box ~= nil and not Kit.IsSecret(box)
end

-- true when the box of `name` takes a link now (same rule in every EzWoW addon with such a box)
function M.LinkGoesTo(name)
    local boxes = M.LinkBoxes().boxes
    local mine = boxes[name]
    if ask(mine, "Open") ~= true then return false end
    if ask(mine, "Focused") == true then return true end
    for other, box in pairs(boxes) do
        if other ~= name and ask(box, "Focused") == true then return false end
    end
    if M.ChatBoxOpen() then return false end
    local myAt = Kit.Num(ask(mine, "TypedAt")) or 0
    for other, box in pairs(boxes) do
        if other ~= name and ask(box, "Open") == true then
            local at = Kit.Num(ask(box, "TypedAt")) or 0
            if at > myAt or (at == myAt and other < name) then return false end
        end
    end
    return true
end

-- the link of a quest
function M.QuestLink(questID)
    local fns = {}
    if C_QuestLog and type(C_QuestLog.GetQuestLink) == "function" then fns[#fns + 1] = C_QuestLog.GetQuestLink end
    if type(_G.GetQuestLink) == "function" then fns[#fns + 1] = _G.GetQuestLink end
    for _, fn in ipairs(fns) do
        local ok, link = pcall(fn, questID)
        link = ok and Kit.Str(link) or nil
        if link and link:find("|H", 1, true) then return link end
    end
    return nil
end

