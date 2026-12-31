-- Shared parts of the newer addon windows, on top of Style.lua.
-- The original is tools/ui/Window.lua. Run tools/ui/copy_style.sh after changing it.

local ADDON, UI = ...

function UI.Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ff" .. ADDON .. "|r: " .. msg) end
function UI.Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
function UI.Color(color, text) return "|cff" .. color .. text .. "|r" end
function UI.SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end
UI.QUALITY = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80", "e6cc80" }
UI.UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

-- Splits "a~b~~c" into its parts. Empty parts become "".
function UI.Split(line)
    local parts, n, from = {}, 0, 1
    while true do
        local at = string.find(line, "~", from, true)
        n = n + 1
        parts[n] = string.sub(line, from, (at or 0) - 1)
        if not at then return unpack(parts, 1, n) end
        from = at + 1
    end
end

function UI.Money(copper)
    copper = math.floor(copper or 0)
    local gold, silver = math.floor(copper / 10000), math.floor(copper / 100) % 100
    if gold > 0 then return gold .. UI.Color("ffd700", "g") .. " " .. silver .. UI.Color("c7c7cf", "s") end
    return silver .. UI.Color("c7c7cf", "s") .. " " .. copper % 100 .. UI.Color("eda55f", "c")
end

---------------------------------------------------------------------------
-- Sending GM commands
---------------------------------------------------------------------------

local queue, sender, sendAt = {}, nil, 0
local GAP = 0.35            -- seconds between commands, so the server's chat limit is not hit

-- Sends lines such as "gm on", one after another. Returns false if one is too long.
function UI.Command(...)
    for i = 1, select("#", ...) do
        if #(select(i, ...)) > 254 then
            UI.Print("that command is too long to send.")
            return false
        end
    end
    for i = 1, select("#", ...) do queue[#queue + 1] = "." .. select(i, ...) end
    if not sender then
        sender = CreateFrame("Frame")
        sender:SetScript("OnUpdate", function(self)
            local now = GetTime()
            if now < sendAt then return end
            if #queue == 0 then
                self:Hide()
                return
            end
            sendAt = now + GAP
            SendChatMessage(table.remove(queue, 1), "SAY")
        end)
    end
    sender:Show()
    return true
end

function UI.StopCommands()
    local left = #queue
    wipe(queue)
    return left
end

-- Asks for a second click. Returns true once the same thing was asked for twice within 5 seconds.
-- typed is true for a command, which has to be typed again.
local asked, askedUntil
function UI.Confirm(what, typed)
    if asked == what and GetTime() < askedUntil then
        asked = nil
        return true
    end
    asked, askedUntil = what, GetTime() + 5
    UI.Print(UI.Color("ff6060", "check this first: ") .. what .. (typed and ". Type the command again within 5 seconds." or ". Click again within 5 seconds."))
    return false
end

---------------------------------------------------------------------------
-- Window parts
---------------------------------------------------------------------------

function UI.Text(parent, template, x, y, width, justify)
    local label = UI.Label(parent, template, justify)
    label:SetPoint("TOPLEFT", x, y)
    if width then
        label:SetWidth(width)
        label:SetHeight(12)
    end
    return label
end

-- Several lines of text, starting at the top.
function UI.Lines(parent, template, x, y, width, height)
    local label = UI.Text(parent, template, x, y, width)
    label:SetHeight(height)
    label:SetJustifyV("TOP")
    return label
end

function UI.PutButton(parent, text, x, y, width, onClick, height)
    local button = UI.Button(parent, width, height or 20, text, onClick)
    button:SetPoint("TOPLEFT", x, y)
    return button
end

-- db.x and db.y remember where the window is.
function UI.Window(width, height, db)
    local name = ADDON .. "Window"
    local window = CreateFrame("Frame", name, UIParent)
    db.x, db.y = db.x or 0, db.y or 0
    window:SetWidth(width)
    window:SetHeight(height)
    window:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    window:SetFrameStrata("HIGH")
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function() window:StartMoving() end)
    window:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        local wx, wy = window:GetCenter()
        local ux, uy = UIParent:GetCenter()
        db.x, db.y = wx - ux, wy - uy
    end)
    UI.Dress(window, ADDON)
    tinsert(UISpecialFrames, name)      -- Escape closes it
    window:Hide()
    function window.Center()
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    return window
end

function UI.Box(parent, name, x, y, width, onEnter)
    local box = UI.EditBox(parent, ADDON .. name)
    box:SetPoint("TOPLEFT", x + 6, y)       -- the frame's left cap reaches outside the box
    box:SetWidth(width - 6)
    box:SetHeight(20)
    box:SetAutoFocus(false)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        if onEnter then onEnter(UI.Trim(self:GetText())) end
    end)
    function box.Get() return UI.Trim(box:GetText()) end
    return box
end

-- The search box at the top right. onChange runs once typing pauses.
function UI.Search(window, label, width, onChange)
    local box = UI.Box(window, "Search", 0, 0, width)
    box:ClearAllPoints()
    box:SetPoint("TOPRIGHT", -34, -6)
    local wait = CreateFrame("Frame")
    wait:Hide()
    box:SetScript("OnTextChanged", function()
        wait.at = GetTime() + 0.25
        wait:Show()
    end)
    wait:SetScript("OnUpdate", function(self)
        if GetTime() < self.at then return end
        self:Hide()
        onChange()
    end)
    local text = UI.Label(window, nil, "RIGHT")
    text:SetPoint("RIGHT", box, "LEFT", -10, 0)
    text:SetText(label)
    function box.Words()
        local words = {}
        for word in string.gmatch(string.lower(box:GetText() or ""), "%S+") do words[#words + 1] = word end
        return words
    end
    function box.Clear()
        box:SetText("")
        box:ClearFocus()
        wait:Hide()
    end
    return box
end

-- A list with pages. what.draw(row, entry) fills a row: row.name, row.right, and with
-- what.height of 27 or more also row.text below it. what.icon adds row.icon.
-- what.click(entry, mouseButton) and what.tip(entry) are optional. what.pager adds page buttons below.
function UI.List(window, what)
    local list = { rows = {}, entries = {}, offset = 0 }
    UI.Panel(window, what.left, what.top, what.width, what.rows * what.height, what.aged)
    local holder = CreateFrame("Frame", nil, window)
    holder:SetPoint("TOPLEFT", what.left, what.top)
    holder:SetWidth(what.width)
    holder:SetHeight(what.rows * what.height)
    holder:EnableMouseWheel(true)
    list.holder = holder
    local tall, indent = what.height >= 27, what.icon and what.height + 4 or 5

    for i = 1, what.rows do
        local row = CreateFrame("Button", nil, holder)
        row:SetWidth(what.width)
        row:SetHeight(what.height - 1)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * what.height)
        UI.Row(row)
        if what.icon then
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetWidth(what.height - 3)
            row.icon:SetHeight(what.height - 3)
            row.icon:SetPoint("LEFT", 1, 0)
        end
        row.right = UI.Label(row, nil, "RIGHT")
        row.right:SetPoint(tall and "TOPRIGHT" or "RIGHT", -5, tall and -2 or 0)
        row.name = UI.Label(row)
        row.name:SetPoint(tall and "TOPLEFT" or "LEFT", indent, tall and -2 or 0)
        row.name:SetWidth(what.width - indent - (what.rightWidth or 60))
        row.name:SetHeight(12)
        row.label = row.name                -- UI.Mark colors this
        if tall then
            row.text = UI.Label(row, "GameFontDisableSmall")
            row.text:SetPoint("BOTTOMLEFT", indent, 2)
            row.text:SetWidth(what.width - indent - 5)
            row.text:SetHeight(12)
        end
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        row:SetScript("OnClick", function(self, mouse)
            if self.entry and what.click then
                PlaySound("igMainMenuOptionCheckBoxOn")
                what.click(self.entry, mouse)
            end
        end)
        row:SetScript("OnEnter", function(self)
            if self.entry and what.tip then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                what.tip(self.entry)
                GameTooltip:Show()
            end
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        list.rows[i] = row
    end

    function list.Draw()
        local total = #list.entries
        for i, row in ipairs(list.rows) do
            local entry = list.entries[list.offset + i]
            row.entry = entry
            if entry then
                row.right:SetText("")
                if row.text then row.text:SetText("") end
                UI.Mark(row, what.selected and what.selected(entry))
                row.name:SetTextColor(1, 1, 1)
                what.draw(row, entry)
            end
            UI.SetShown(row, entry)
        end
        if list.page then
            list.page:SetText(total == 0 and (list.empty or "Nothing to show")
                or string.format("%d-%d of %d", list.offset + 1, math.min(list.offset + what.rows, total), total))
        end
    end
    -- keep leaves the list on the same page.
    function list.Set(entries, keep)
        list.entries = entries
        if not keep or list.offset >= #entries then list.offset = 0 end
        list.Draw()
    end
    function list.Turn(pages)
        local new = list.offset + pages * (what.pager and what.rows or 3)
        new = what.pager and new or math.max(0, math.min(new, #list.entries - what.rows))
        if new >= 0 and new < #list.entries and new ~= list.offset then
            list.offset = new
            list.Draw()
        end
    end
    holder:SetScript("OnMouseWheel", function(_, delta) list.Turn(-delta) end)
    if what.pager then
        local y = what.top - what.rows * what.height - 7
        local previous = UI.PageButton(window, "Prev", function() list.Turn(-1) end)
        previous:SetPoint("TOPLEFT", what.left, y)
        local following = UI.PageButton(window, "Next", function() list.Turn(1) end)
        following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
        list.page = UI.Label(window)
        list.page:SetPoint("LEFT", following, "RIGHT", 8, 0)
    end
    return list
end

-- An item tooltip for a list row. It works for items this client has not seen yet.
function UI.ItemTip(id) GameTooltip:SetHyperlink("item:" .. id) end

function UI.ItemLink(id, name, quality)
    local _, link = GetItemInfo(id)
    return link or UI.Color(UI.QUALITY[quality], "|Hitem:" .. id .. ":0:0:0:0:0:0:0:" .. UnitLevel("player") .. "|h[" .. name .. "]|h")
end

-- Shift-click links an item in chat, Ctrl-click tries it on. Returns true if it did either.
function UI.ItemClick(id, name, quality)
    if IsShiftKeyDown() then
        ChatEdit_InsertLink(UI.ItemLink(id, name, quality))
        return true
    elseif IsControlKeyDown() then
        DressUpItemLink(UI.ItemLink(id, name, quality))
        return true
    end
end
