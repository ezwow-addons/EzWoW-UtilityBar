--===========================================================================
-- EzWoW - Utility Bar
-- UI/MemoEditor.lua : the memo window (EzWoWUtilityBarMemoEditor) and the
-- Shift+click link capture
--===========================================================================
-- * While the memo window is open, Shift+click on an item (bags, chat links,
--   tooltips) or a quest (quest log, quest trackers) puts its link at the
--   cursor of the memo - unless the chat box is open, or another EzWoW box
--   (the Group Finder post) is being typed in or was typed in last
--   (ns.Memo.LinkGoesTo). The memo keeps the keyboard so typing goes on.
-- * Out of the edit box the memo is shown with live links: the mouse on a
--   link shows its tooltip, Shift+click puts it into the open chat box (the
--   chat box is never opened from here).
-- * An empty memo (no text, no name of its own) is removed when the window closes.
-- * The title is a box: a click on it names the memo (Enter or a click elsewhere keeps the name, Esc goes back,
--   an empty name is "Memo N" again).
-- * The text box draws its own cursor: the game showed none in it (2026-12-04 user: "글씨 쓸때 커서가 안나와").
local _, ns = ...
local Kit = ns.Kit
local M = ns.Memo
local type, pcall, math, ipairs = type, pcall, math, ipairs

local E = {}
ns.MemoEditor = E

local W, H = 380, 330
-- the widest the title box gets: from the icon to the close button
local TITLE_MAX_W = W - (12 + 24 + 6) - (10 + 22 + 8)

local function makeFrame(kind, name, parent, template)
    local pad = ns.GamePad
    if pad and type(pad.MakeFrame) == "function" then return pad.MakeFrame(kind, name, parent, template) end
    return CreateFrame(kind, name, parent, template)
end

local function flatButton(parent, w, h, text)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    ns.UIKit:ApplyBackdrop(b)
    b:SetBackdropColor(0.114, 0.157, 0.192, 0.96)
    b:SetBackdropBorderColor(0.204, 0.298, 0.357, 1)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.label:SetPoint("CENTER")
    b.label:SetText(text or "")
    b.label:SetTextColor(0.929, 0.957, 0.969)
    b:SetScript("OnEnter", function(s)
        s:SetBackdropColor(0.16, 0.21, 0.26, 1)
        s:SetBackdropBorderColor(0.788, 0.643, 0.937, 1)
    end)
    b:SetScript("OnLeave", function(s)
        s:SetBackdropColor(0.114, 0.157, 0.192, 0.96)
        s:SetBackdropBorderColor(0.204, 0.298, 0.357, 1)
    end)
    return b
end

local function setStatus(key)
    if not E.status then return end
    E.status:SetText(key and ns:L(key) or "")
end

-----------------------------------------------------------------------------
-- The window
-----------------------------------------------------------------------------
local function build()
    if E.frame then return E.frame end
    local f = makeFrame("Frame", "EzWoWUtilityBarMemoEditor", UIParent, "BackdropTemplate")
    f:SetSize(W, H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    ns.UIKit:ApplyBackdrop(f, 1, 1)
    f:SetBackdropColor(0.071, 0.094, 0.122, 0.97)
    f:SetBackdropBorderColor(0.204, 0.298, 0.357, 1)
    f:Hide()
    E.frame = f
    if UISpecialFrames then table.insert(UISpecialFrames, "EzWoWUtilityBarMemoEditor") end

    -- header band
    local top = CreateFrame("Frame", nil, f, "BackdropTemplate")
    top:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    top:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    top:SetHeight(44)
    top:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    top:SetBackdropColor(0.114, 0.157, 0.192, 0.98)
    top:EnableMouse(true)
    top:RegisterForDrag("LeftButton")
    top:SetScript("OnDragStart", function() f:StartMoving() end)
    top:SetScript("OnDragStop", function() f:StopMovingOrSizing() end)
    local accent = top:CreateTexture(nil, "ARTWORK")
    accent:SetColorTexture(0.788, 0.643, 0.937, 1)
    accent:SetPoint("BOTTOMLEFT", top, "BOTTOMLEFT", 0, 0)
    accent:SetPoint("BOTTOMRIGHT", top, "BOTTOMRIGHT", 0, 0)
    accent:SetHeight(2)
    local icon = top:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("LEFT", 12, 0)
    icon:SetTexture(ns.MEDIA_PATH .. "Icon")
    E.titleIcon = icon
    -- the title: a box the memo is named in
    local title = CreateFrame("EditBox", nil, top)
    title:SetAutoFocus(false)
    title:SetFontObject(GameFontNormalLarge)
    title:SetTextColor(0.788, 0.643, 0.937)
    title:SetHeight(26)
    title:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    title:SetTextInsets(2, 2, 0, 0)
    title:SetWidth(TITLE_MAX_W)
    if title.SetMaxBytes then title:SetMaxBytes(M.TITLE_BYTES + 1) end
    local titleLine = title:CreateTexture(nil, "ARTWORK")
    titleLine:SetColorTexture(0.788, 0.643, 0.937, 0.6)
    titleLine:SetHeight(1)
    titleLine:SetPoint("BOTTOMLEFT", title, "BOTTOMLEFT", 0, 2)
    titleLine:SetPoint("BOTTOMRIGHT", title, "BOTTOMRIGHT", 0, 2)
    titleLine:Hide()
    local measure = top:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    measure:Hide()
    E.titleEdit, E.titleLine, E.titleMeasure = title, titleLine, measure
    local close = CreateFrame("Button", nil, top, "BackdropTemplate")
    close:SetSize(22, 22)
    close:SetPoint("RIGHT", top, "RIGHT", -10, 0)
    ns.UIKit:ApplyBackdrop(close)
    close:SetBackdropColor(0.114, 0.157, 0.192, 0.96)
    close:SetBackdropBorderColor(0.204, 0.298, 0.357, 1)
    local cx = close:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    cx:SetPoint("CENTER")
    cx:SetText("X")
    close:SetScript("OnEnter", function(s) s:SetBackdropBorderColor(0.788, 0.643, 0.937, 1) end)
    close:SetScript("OnLeave", function(s) s:SetBackdropBorderColor(0.204, 0.298, 0.357, 1) end)
    close:SetScript("OnClick", function() f:Hide() end)

    -- text area
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    box:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -54)
    box:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 74)
    ns.UIKit:ApplyBackdrop(box)
    box:SetBackdropColor(0.047, 0.067, 0.086, 0.96)
    box:SetBackdropBorderColor(0.204, 0.298, 0.357, 1)
    E.box = box
    local scroll = CreateFrame("ScrollFrame", nil, box)
    scroll:SetPoint("TOPLEFT", 8, -6)
    scroll:SetPoint("BOTTOMRIGHT", -8, 6)
    scroll:EnableMouseWheel(true)
    E.scroll = scroll
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(ChatFontNormal)
    edit:SetTextColor(0.929, 0.957, 0.969)
    edit:SetWidth(W - 40)
    edit:SetHeight(200)
    if edit.SetMaxBytes then edit:SetMaxBytes(M.MAX_BYTES) end
    scroll:SetScrollChild(edit)
    E.edit = edit
    -- the text cursor, drawn here: at the place OnCursorChanged gives, blinking while the box is typed in
    local caret = edit:CreateTexture(nil, "OVERLAY")
    caret:SetColorTexture(0.929, 0.957, 0.969, 1)
    caret:SetWidth(2)
    caret:SetPoint("TOPLEFT", edit, "TOPLEFT", 0, 0)
    caret:SetHeight(14)
    caret:Hide()
    E.caret = caret
    -- two unseen copies of the box's font: the rows and widths of its text (E.RowOf, E.RowMove)
    local rowMeasure = edit:CreateFontString(nil, "BACKGROUND")
    rowMeasure:SetFontObject(ChatFontNormal)
    rowMeasure:SetPoint("TOPLEFT", edit, "TOPLEFT", 0, 0)
    rowMeasure:SetWidth(W - 40)
    rowMeasure:SetJustifyH("LEFT")
    rowMeasure:SetJustifyV("TOP")
    if rowMeasure.SetWordWrap then rowMeasure:SetWordWrap(true) end
    rowMeasure:SetAlpha(0)
    local widthMeasure = edit:CreateFontString(nil, "BACKGROUND")
    widthMeasure:SetFontObject(ChatFontNormal)
    widthMeasure:SetPoint("TOPLEFT", edit, "TOPLEFT", 0, 0)
    widthMeasure:SetAlpha(0)
    E.rowMeasure, E.widthMeasure = rowMeasure, widthMeasure

    -- the memo with live links (shown while the edit box is not being typed in)
    local view = CreateFrame("Frame", nil, edit)
    view:SetAllPoints(edit)
    view:EnableMouse(true)
    if view.SetHyperlinksEnabled then view:SetHyperlinksEnabled(true) end
    local viewText = view:CreateFontString(nil, "OVERLAY")
    viewText:SetFontObject(ChatFontNormal)
    viewText:SetPoint("TOPLEFT", 0, 0)
    viewText:SetPoint("TOPRIGHT", 0, 0)
    viewText:SetJustifyH("LEFT")
    viewText:SetJustifyV("TOP")
    viewText:SetTextColor(0.929, 0.957, 0.969)
    if viewText.SetWordWrap then viewText:SetWordWrap(true) end
    E.view, E.viewText = view, viewText

    -- footer
    local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 2, -6)
    hint:SetWidth(W - 28)
    hint:SetJustifyH("LEFT")
    hint:SetJustifyV("TOP")
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    E.hint = hint
    local status = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("BOTTOM", f, "BOTTOM", 0, 44)
    status:SetTextColor(0.906, 0.486, 0.439)
    E.status = status
    local del = flatButton(f, 120, 26, "")
    del:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 12)
    del:SetScript("OnClick", function() E.AskDelete() end)
    E.deleteBtn = del
    local done = flatButton(f, 120, 26, "")
    done:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 12)
    done:SetScript("OnClick", function() f:Hide() end)
    E.closeBtn = done

    -- scripts
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, (edit:GetHeight() or 0) - (self:GetHeight() or 0))
        local v = math.max(0, math.min(maxScroll, (self:GetVerticalScroll() or 0) - delta * 20))
        self:SetVerticalScroll(v)
    end)
    edit:SetScript("OnTextChanged", function(self, userInput)
        E.FitHeight()
        if E.loading or not E.memoId then return end
        if userInput then E.typedAt = M.Stamp() end
        M.Set(E.memoId, self:GetText() or "")
        setStatus(nil)
    end)
    edit:SetScript("OnCursorChanged", function(self, x, y, _, h)
        -- y is the line's distance below the box's top (given negative, or positive): when it is 0 past the
        -- first row, the row is worked out from the text (2026-12-04 user: the cursor only went sideways)
        x = Kit.Num(x) or 0
        local top, height = math.abs(Kit.Num(y) or 0), Kit.Num(h) or 0
        local at = Kit.Num(self:GetCursorPosition())
        if top == 0 and at and at > 0 then
            local row, step = E.RowOf(self:GetText() or "", at)
            if row and row > 0 then top = row * step end
        end
        if at ~= E.lastCursor then
            E.lastCursor = at
            E.cursorMovedAt = GetTime()
            if E.arrowPress then E.arrowPress.moved = true end
        end
        -- the x Up/Down aims at: kept while Up/Down moves the cursor here
        if at == nil or at ~= E.rowMovedTo then E.goalX = x end
        E.rowMovedTo = nil
        E.PlaceCaret(x, -top, height)
        local cur, viewH = scroll:GetVerticalScroll() or 0, scroll:GetHeight() or 0
        if top < cur then
            scroll:SetVerticalScroll(top)
        elseif top + height > cur + viewH then
            scroll:SetVerticalScroll(top + height - viewH)
        end
    end)
    -- the cursor blinks only while the box is typed in: a 0.5 s timer step, no OnUpdate (the addon keeps
    -- one driver). A newer start or the end of typing raises E.blinkGen, which stops the older chain.
    local function blinkStep(gen)
        if gen ~= E.blinkGen then return end
        if not (E.caretPlaced and edit:HasFocus()) then
            caret:Hide()
            return
        end
        caret:SetShown(not caret:IsShown())
        C_Timer.After(0.5, function() blinkStep(gen) end)
    end
    function E.StartBlink()
        E.blinkGen = (E.blinkGen or 0) + 1
        if not (E.caretPlaced and edit:HasFocus()) then
            caret:Hide()
            return
        end
        caret:Show()
        if C_Timer and type(C_Timer.After) == "function" then
            local gen = E.blinkGen
            C_Timer.After(0.5, function() blinkStep(gen) end)
        end
    end
    edit:SetScript("OnEditFocusGained", function(self)
        E.typedAt = M.Stamp()
        view:Hide()
        E.StartBlink()
    end)
    edit:SetScript("OnEditFocusLost", function(self)
        E.cursor = self:GetCursorPosition()
        E.blinkGen = (E.blinkGen or 0) + 1
        caret:Hide()
        E.ShowView()
    end)
    edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    -- Up/Down: the game's own move is waited for one frame; when the cursor has not moved, it goes to the row
    -- above/below here, nearest the x it had (2026-12-04 user: "커서가 위아래로는 안 가네, 옆으로만 이동되고")
    edit:SetScript("OnArrowPressed", function(self, key)
        if key ~= "UP" and key ~= "DOWN" then return end
        local press = { at = Kit.Num(self:GetCursorPosition()), text = self:GetText() or "",
                        moved = E.cursorMovedAt == GetTime() }
        if not press.at then return end
        E.arrowPress = press
        C_Timer.After(0, function()
            if E.arrowPress ~= press then return end
            E.arrowPress = nil
            if press.moved or not self:HasFocus() or (self:GetText() or "") ~= press.text
                or Kit.Num(self:GetCursorPosition()) ~= press.at then
                return
            end
            local to = E.RowMove(press.text, press.at, key == "UP" and -1 or 1, E.goalX or 0)
            if to and to ~= press.at then
                E.rowMovedTo = to
                self:SetCursorPosition(to)
            end
        end)
    end)
    -- a click on the text (not on a link) starts typing; a link's own click comes with the same mouse up,
    -- so the choice is made on the next frame
    view:SetScript("OnMouseUp", function()
        E.linkClicked = nil
        Kit.Defer("EzWoW-UtilityBar.memoFocus", function()
            if E.linkClicked then
                E.linkClicked = nil
                return
            end
            E.FocusEdit()
        end)
    end)
    view:SetScript("OnHyperlinkEnter", function(self, link)
        if type(link) ~= "string" or Kit.IsSecret(link) then return end
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        pcall(GameTooltip.SetHyperlink, GameTooltip, link)
        GameTooltip:Show()
    end)
    view:SetScript("OnHyperlinkLeave", function()
        if not GameTooltip.IsOwned or GameTooltip:IsOwned(f) then GameTooltip:Hide() end
    end)
    view:SetScript("OnHyperlinkClick", function(_, _, text)
        if type(IsModifiedClick) == "function" and IsModifiedClick("CHATLINK") then
            E.linkClicked = true
            E.SendToChat(text)
        end
    end)
    -- naming the memo
    title:SetScript("OnEnter", function(self)
        titleLine:Show()
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(ns:L("memoRenameTip"), 0.929, 0.957, 0.969)
        GameTooltip:Show()
    end)
    title:SetScript("OnLeave", function(self)
        if not self:HasFocus() then titleLine:Hide() end
        if not GameTooltip.IsOwned or GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    title:SetScript("OnEditFocusGained", function(self)
        E.titleBefore = self:GetText() or ""
        titleLine:Show()
        self:SetWidth(TITLE_MAX_W)
        if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        local memo = E.memoId and M.Get(E.memoId)
        if not M.Title(memo) then
            -- "Memo N": start a new name
            self:SetText("")
        else
            -- the name selected (after the click that gave the focus has placed the cursor)
            self:HighlightText()
            C_Timer.After(0, function() if self:HasFocus() then self:HighlightText() end end)
        end
    end)
    title:SetScript("OnEditFocusLost", function(self)
        self:HighlightText(0, 0)
        titleLine:Hide()
        E.SaveTitle(self:GetText())
    end)
    title:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    title:SetScript("OnEscapePressed", function(self)
        self:SetText(E.titleBefore or "")
        self:ClearFocus()
    end)
    title:SetScript("OnTabPressed", function(self)
        self:ClearFocus()
        E.FocusEdit()
    end)

    f:SetScript("OnShow", function()
        E.UpdateTexts()
        if ns.Painter then ns.Painter.MarkAll("all") end
    end)
    f:SetScript("OnHide", function()
        edit:ClearFocus()
        title:ClearFocus()
        setStatus(nil)
        local id = E.memoId
        local memo = id and M.Get(id)
        if memo and not (memo.text or ""):find("%S") and not M.Title(memo) then M.Remove(id) end
        E.memoId = nil
    end)
    local pad = ns.GamePad
    if pad then
        if type(pad.KeepOnScreen) == "function" then pad.KeepOnScreen(f) end
        if type(pad.RegisterWindow) == "function" then pad.RegisterWindow(f) end
    end
    return f
end
E.Build = build

function E.UpdateTexts()
    if not E.frame then return end
    E.UpdateTitle()
    E.hint:SetText(ns:L("memoHint"))
    ns.UIKit:FitFontString(E.hint, W - 28, 2)
    E.deleteBtn.label:SetText(ns:L("memoDelete"))
    E.closeBtn.label:SetText(ns:L("memoClose"))
    E.ShowView()
end

-- the title box shows the memo's name (left alone while it is typed in) and is as wide as the name
function E.UpdateTitle()
    local title = E.titleEdit
    if not title or title:HasFocus() then return end
    title:SetText(E.memoId and M.Name(E.memoId) or "")
    title:SetCursorPosition(0)
    E.titleMeasure:SetText(title:GetText() or "")
    local w = (Kit.Num(E.titleMeasure:GetStringWidth()) or 0) + 12
    title:SetWidth(math.max(60, math.min(TITLE_MAX_W, w)))
end

-- keeps what was typed in the title: the "Memo N" name or nothing means no name of its own
function E.SaveTitle(text)
    local id = E.memoId
    if not id then return end
    text = Kit.Str(text) or ""
    local plain = text:match("^%s*(.-)%s*$") or ""
    if plain == string.format(ns:L("memoTitle"), M.IndexOf(id) or 0) then plain = "" end
    M.SetTitle(id, plain)
    E.UpdateTitle()
end

-- the cursor at the place the text box gives (x right, y down from its top, negative)
function E.PlaceCaret(x, y, h)
    local caret = E.caret
    if not caret then return end
    caret:ClearAllPoints()
    caret:SetPoint("TOPLEFT", E.edit, "TOPLEFT", math.max(0, x), math.min(0, y))
    caret:SetHeight(math.max(8, h > 0 and h or 14))
    E.caretPlaced = true
    if E.StartBlink then E.StartBlink() end
end

-- the text box's rows, measured with an unseen copy of its font: one row's height and the step between rows
local function rowMetrics()
    local m = E.rowMeasure
    if not m then return nil end
    m:SetWidth(Kit.Num(E.edit:GetWidth()) or (W - 40))
    m:SetText("i")
    local one = Kit.Num(m:GetStringHeight()) or 0
    m:SetText("i\ni")
    local two = Kit.Num(m:GetStringHeight()) or 0
    if one <= 0 or two - one < 4 then return nil end
    return one, two - one
end

-- the row (0 = the first) of the place after `pos` bytes; the word the place is in is measured whole, since a
-- word that does not fit on a row goes to the next row whole
local function rowAt(text, pos, one, step)
    local s = text:sub(1, pos) .. (text:sub(pos + 1):match("^[^%s]*") or "")
    if s == "" or s:sub(-1) == "\n" then s = s .. "i" end
    local m = E.rowMeasure
    m:SetText(s)
    local h = Kit.Num(m:GetStringHeight()) or one
    return math.max(0, math.floor((h - one) / step + 0.5))
end

function E.RowOf(text, pos)
    local one, step = rowMetrics()
    if not one then return nil end
    return rowAt(text, math.max(0, math.min(pos, #text)), one, step), step
end

-- the last byte of the character (a link is one) that starts at byte p
local function charEnd(text, p)
    local b = text:byte(p)
    if not b then return p end
    if b == 124 then
        local _, e = text:find("^|c%x%x%x%x%x%x%x%x|H.-|h.-|h|r", p)
        if not e then _, e = text:find("^|H.-|h.-|h", p) end
        if e then return e end
        if text:byte(p + 1) == 124 then return p + 1 end
        return p
    end
    local n = (b >= 0xF0 and 4) or (b >= 0xE0 and 3) or (b >= 0xC0 and 2) or 1
    return math.min(#text, p + n - 1)
end

local function widthOf(s)
    local m = E.widthMeasure
    m:SetText(s)
    local w = m.GetUnboundedStringWidth and m:GetUnboundedStringWidth() or m:GetStringWidth()
    return Kit.Num(w) or 0
end

-- the place on the row above (dir -1) or below (1) of the place after `pos` bytes, nearest to x pixels from the
-- left; nil when there is no such row
function E.RowMove(text, pos, dir, x)
    local one, step = rowMetrics()
    if not one then return nil end
    local n = #text
    pos = math.max(0, math.min(pos, n))
    local rows = rowAt(text, n, one, step)
    local target = rowAt(text, pos, one, step) + dir
    if target < 0 or target > rows then return nil end
    -- the first place on a row (the rows only grow with the place)
    local function first(row)
        if row > rows then return nil end
        local lo, hi = 0, n
        while lo < hi do
            local mid = math.floor((lo + hi) / 2)
            if rowAt(text, mid, one, step) >= row then hi = mid else lo = mid + 1 end
        end
        while lo < n do
            local b = text:byte(lo + 1)
            if b < 0x80 or b >= 0xC0 then break end
            lo = lo + 1
        end
        return lo
    end
    local s = first(target)
    if not s then return nil end
    local nextRow = first(target + 1)
    local last = nextRow and (nextRow - 1) or n
    x = math.max(0, Kit.Num(x) or 0)
    local best, gap = s, x
    local p = s + 1
    while p <= last do
        local q = charEnd(text, p)
        if q > last then break end
        local w = widthOf(text:sub(s + 1, q))
        local d = math.abs(w - x)
        if d < gap then best, gap = q, d end
        if w >= x then break end
        p = q + 1
    end
    return best
end

function E.FitHeight()
    local edit = E.edit
    local text = E.viewText
    local h = math.max((E.scroll:GetHeight() or 0), ((text and text:GetStringHeight()) or 0) + 20, 40)
    edit:SetHeight(h)
end

-- the memo with live links, while the edit box is not typed in
function E.ShowView()
    if not E.frame or not E.memoId then return end
    local memo = M.Get(E.memoId)
    local text = memo and memo.text or ""
    if text:find("%S") then
        E.viewText:SetText(text)
        E.viewText:SetTextColor(0.929, 0.957, 0.969)
    else
        E.viewText:SetText(ns:L("memoPlaceholder"))
        E.viewText:SetTextColor(0.655, 0.725, 0.773)
    end
    E.FitHeight()
    if E.edit:HasFocus() then E.view:Hide() else E.view:Show() end
end

function E.FocusEdit()
    local edit = E.edit
    if not edit then return end
    edit:SetFocus()
    local len = #(edit:GetText() or "")
    if not E.caretPlaced then
        if len == 0 then
            -- an empty memo: the cursor at the top left, as tall as a line
            local _, size = edit:GetFont()
            E.PlaceCaret(0, 0, Kit.Num(size) or 14)
        else
            -- moving the cursor makes the box tell where it is
            pcall(edit.SetCursorPosition, edit, 0)
        end
    end
    pcall(edit.SetCursorPosition, edit, math.min(Kit.Num(E.cursor) or len, len))
end

-- opens a memo (focus: the cursor goes into it)
function E.Open(id, focus)
    local memo = M.Get(id)
    if not memo then return false end
    build()
    -- (a title being typed is kept for the memo it belongs to, before the window turns to this one)
    if E.titleEdit:HasFocus() then E.titleEdit:ClearFocus() end
    E.memoId = id
    E.cursor = nil
    E.caretPlaced = false
    E.lastCursor, E.goalX, E.arrowPress, E.rowMovedTo = nil, nil, nil, nil
    E.loading = true
    E.edit:SetText(memo.text or "")
    E.loading = false
    E.frame:Show()
    E.UpdateTexts()
    if focus then E.FocusEdit() end
    return true
end

function E.Toggle(id)
    if E.frame and E.frame:IsShown() and E.memoId == id then
        E.frame:Hide()
        return
    end
    if E.frame and E.frame:IsShown() then E.frame:Hide() end
    E.Open(id, false)
end

function E.NewMemo()
    if E.frame and E.frame:IsShown() then E.frame:Hide() end
    local memo = M.Add("")
    if memo then E.Open(memo.id, true) end
    return memo
end

function E.AskDelete()
    local id = E.memoId
    if not id then return end
    local function remove()
        if E.memoId == id and E.frame then E.frame:Hide() end
        M.Remove(id)
    end
    local memo = M.Get(id)
    if memo and not (memo.text or ""):find("%S") and not M.Title(memo) then
        remove()
        return
    end
    local pad = ns.GamePad
    if pad and type(pad.Confirm) == "function" then
        pad.Confirm(ns:L("memoDeleteAsk"), remove)
    else
        remove()
    end
end

-- a link of the memo into the open chat box (never opens it)
function E.SendToChat(link)
    if type(link) ~= "string" or Kit.IsSecret(link) or link == "" then return false end
    if not M.ChatBoxOpen() then
        setStatus("memoChatClosed")
        return false
    end
    local insert = (ChatFrameUtil and ChatFrameUtil.InsertLink) or _G.ChatEdit_InsertLink
    if type(insert) ~= "function" then return false end
    E.sending = true
    local ok = pcall(insert, link)
    E.sending = false
    return ok
end

-- puts a link at the memo's cursor (where it was when the box was left, else at the end)
function E.InsertLink(link)
    if type(link) ~= "string" or link == "" or not (E.frame and E.frame:IsShown() and E.memoId) then return false end
    local edit = E.edit
    local text = edit:GetText() or ""
    if #text + #link > M.MAX_BYTES then
        setStatus("memoFull")
        return true
    end
    if not edit:HasFocus() then
        local pos = Kit.Num(E.cursor) or #text
        edit:SetFocus()
        pcall(edit.SetCursorPosition, edit, math.max(0, math.min(pos, #text)))
    end
    edit:Insert(link)
    E.typedAt = M.Stamp()
    M.Set(E.memoId, edit:GetText() or "")
    return true
end

-----------------------------------------------------------------------------
-- Link capture
-----------------------------------------------------------------------------
M.LinkBoxes().boxes[M.LINK_NAME] = {
    Open = function() return E.frame ~= nil and E.frame:IsShown() and E.memoId ~= nil end,
    Focused = function() return E.edit ~= nil and E.edit:HasFocus() and true or false end,
    TypedAt = function() return E.typedAt or 0 end,
}

local function shiftClick()
    return type(IsModifiedClick) == "function" and IsModifiedClick("CHATLINK") and true or false
end

-- another edit box (a game box, or another addon's box outside the list) has the keyboard now: it took
-- the link already (its hook runs before ours), so the memo leaves it
local function otherBoxTyping()
    local fn = _G.GetCurrentKeyBoardFocus
    if type(fn) ~= "function" then return false end
    local ok, f = pcall(fn)
    if not ok or f == nil or Kit.IsSecret(f) then return false end
    return f ~= E.edit
end

function E.WantsLink()
    if E.sending or not E.edit then return false end
    if not M.LinkGoesTo(M.LINK_NAME) then return false end
    if E.edit:HasFocus() then return true end
    return not otherBoxTyping()
end

local lastLink, lastAt = nil, 0
local function take(link)
    -- one click can reach two of the hooks
    local t = GetTime()
    if lastLink == link and t - lastAt < 0.3 then return true end
    lastLink, lastAt = link, t
    return E.InsertLink(link)
end
E.Take = take

local function onInsertLink(link)
    if type(link) ~= "string" or Kit.IsSecret(link) or not link:find("|H", 1, true) then return end
    if not E.WantsLink() then return end
    -- with the memo not being typed in, only a real Shift+click (not some other window passing a link)
    if not E.edit:HasFocus() and not shiftClick() then return end
    take(link)
end

-- the quest log turns tracking on or off on the same Shift+click when no chat box is open: put it back
local function watched(questID)
    if type(_G.QuestUtils_IsQuestWatched) == "function" then
        local ok, v = pcall(_G.QuestUtils_IsQuestWatched, questID)
        if ok and not Kit.IsSecret(v) then return v and true or false end
    end
    if C_QuestLog and type(C_QuestLog.GetQuestWatchType) == "function" then
        local ok, v = pcall(C_QuestLog.GetQuestWatchType, questID)
        if ok and not Kit.IsSecret(v) then return v ~= nil end
    end
    return nil
end
local function keepTracking(questID)
    local before = watched(questID)
    if before == nil or not (C_Timer and C_Timer.After and C_QuestLog) then return end
    C_Timer.After(0, function()
        local cur = watched(questID)
        if cur == nil or cur == before then return end
        local fn = before and C_QuestLog.AddQuestWatch or C_QuestLog.RemoveQuestWatch
        if type(fn) == "function" then pcall(fn, questID) end
    end)
end

local function onQuestClick(questID)
    questID = Kit.Num(questID)
    if not questID or not shiftClick() or not E.WantsLink() then return end
    local open = M.ChatBoxOpen()
    local link = M.QuestLink(questID)
    if link and take(link) and not open then keepTracking(questID) end
end

for _, h in ipairs({
    { _G, "ChatEdit_InsertLink", onInsertLink },
    { ChatFrameUtil, "InsertLink", onInsertLink },
    { _G, "ChatEdit_TryInsertQuestLinkForQuestID", onQuestClick },
    { ChatFrameUtil, "TryInsertQuestLinkForQuestID", onQuestClick },
}) do
    local owner, name, fn = h[1], h[2], h[3]
    if type(owner) == "table" and type(owner[name]) == "function" then
        hooksecurefunc(owner, name, function(arg) pcall(fn, arg) end)
    end
end

-- The EzWoW quest trackers hand a Shift+clicked quest to _G.EzWoW_GroupFinderTakeLink when no chat box is
-- open. The memo takes it when the rule picks the memo, else the Group Finder post as before.
function E.Login()
    local cur = _G.EzWoW_GroupFinderTakeLink
    if cur ~= nil and cur == E.handOff then return end
    E.prevTakeLink = type(cur) == "function" and cur or nil
    E.handOff = function(link)
        if type(link) ~= "string" or Kit.IsSecret(link) or link == "" then return false end
        if E.WantsLink() then return take(link) and true or false end
        if E.prevTakeLink then return E.prevTakeLink(link) end
        return false
    end
    _G.EzWoW_GroupFinderTakeLink = E.handOff
end
