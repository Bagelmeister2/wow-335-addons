-- StaffPanel: buttons for every AzerothCore GM command, for 3.3.5a.
--
-- The panel only types commands for you. The server still decides whether your
-- account may use them.

local ADDON = "StaffPanel"
local WIDTH, HEIGHT = 700, 470
local SIDE = 202                    -- width of the category list
local ROWS, ROW_HEIGHT = 12, 25
local GRID_COLUMNS, GRID_ROWS = 4, 9
local CONFIRM_SECONDS = 4
local MAX_LENGTH = 255              -- longest chat message the client sends
local LEVELS = { [0] = "Player", "Mod", "GM", "Admin" }
local LEVEL_COLORS = { [0] = "55bb66", "55aadd", "e0a030", "e06060" }

-- %t becomes the name of the selected player.
local DEFAULT_BUTTONS = {
    { "GM mode on", "gm on" },        { "GM mode off", "gm off" },
    { "Fly on", "gm fly on" },        { "Fly off", "gm fly off" },
    { "Hide me", "gm visible off" },  { "Show me", "gm visible on" },
    { "God on", "cheat god on" },     { "God off", "cheat god off" },
    { "Speed x3", "modify speed 3" }, { "Speed normal", "modify speed 1" },
    { "Go to target", "appear %t" },  { "Bring target", "summon %t" },
    { "Send target back", "recall %t" }, { "Revive target", "revive %t" },
    { "Repair target", "gear repair %t" }, { "Target's info", "pinfo %t" },
    { "Freeze target", "freeze %t" }, { "Unfreeze target", "unfreeze %t" },
    { "NPC info", "npc info" },       { "Respawn NPC", "respawn" },
    { "Nearby NPCs", "npc near 10" }, { "Nearby objects", "gobject near 10" },
    { "Open tickets", "ticket list" }, { "Online GMs", "gm ingame" },
    { "My position", "gps" },         { "Clear cooldowns", "cooldown" },
    { "Server info", "server info" }, { "Save", "save" },
}

local db
local window, searchBox, valueBox, titleText, detailText, helpText, pageText, runButton, levelButton
local onButton, offButton, targetButton, saveButton
local sideButtons, rows, grid = {}, {}, {}
local category = 0                  -- 0 is "My buttons"
local results = {}
local offset = 0
local selected
local confirmLine, confirmUntil
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffStaffPanel|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end

---------------------------------------------------------------------------
-- Running commands
---------------------------------------------------------------------------

-- Finds the command a typed line belongs to: the longest name it starts with.
local function FindCommand(line)
    local best
    for _, section in ipairs(StaffPanelCommands) do
        for i = 2, #section do
            local name = section[i][1]
            if (line == name or string.sub(line, 1, #name + 1) == name .. " ")
                and (not best or #name > #best[1]) then
                best = section[i]
            end
        end
    end
    return best
end

local function FillTarget(line)
    if not string.find(line, "%t", 1, true) then return line end
    if not UnitExists("target") or not UnitIsPlayer("target") then return nil end
    local name = UnitName("target")
    return (string.gsub(line, "%%t", function() return name end))
end

-- Returns true once the command has been sent.
local function Run(line)
    line = FillTarget(Trim(line))
    if not line then
        Print("select a player first.")
        return false
    end
    if #line + 1 > MAX_LENGTH then
        Print("that command is too long to send.")
        return false
    end
    local command = FindCommand(line)
    -- "server restart cancel" is its own entry, so cancelling never asks.
    if command and command[5] and not (confirmLine == line and GetTime() < confirmUntil) then
        confirmLine, confirmUntil = line, GetTime() + CONFIRM_SECONDS
        Print("|cffff6060check this first:|r ." .. line .. "  Click again within "
            .. CONFIRM_SECONDS .. " seconds to run it.")
        return false
    end
    confirmLine = nil
    SendChatMessage("." .. line, "SAY")
    return true
end

-- Values are optional when everything outside [brackets] is empty.
local function NeedsValues(command)
    local values = command[2]
    local count
    repeat values, count = string.gsub(values, "%[[^%[%]]*%]", "") until count == 0
    return Trim(values) ~= ""
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints(frame)
    texture:SetTexture(r, g, b, a)
    return texture
end

local function Label(parent, template, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    label:SetJustifyH(justify or "LEFT")
    return label
end

local function MakeButton(parent, width, height, text, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    button.bg = Fill(button, 0.16, 0.24, 0.33, 1)
    button.label = Label(button, nil, "CENTER")
    button.label:SetPoint("LEFT", 4, 0)
    button.label:SetPoint("RIGHT", -4, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self) self.bg:SetTexture(0.25, 0.38, 0.52, 1) end)
    button:SetScript("OnLeave", function(self) self.bg:SetTexture(0.16, 0.24, 0.33, 1) end)
    return button
end

local function MakeBox(parent, width)
    local box = CreateFrame("EditBox", nil, parent)
    box:SetWidth(width)
    box:SetHeight(20)
    box:SetFontObject(GameFontHighlightSmall)
    box:SetAutoFocus(false)
    box:SetTextInsets(6, 6, 0, 0)
    box:SetMaxLetters(MAX_LENGTH)
    Fill(box, 0, 0, 0, 0.7)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return box
end

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

local function Matches(command, words)
    local text = string.lower(command[1] .. " " .. command[3])
    for _, word in ipairs(words) do
        if not string.find(text, word, 1, true) then return false end
    end
    return true
end

local function Collect()
    wipe(results)
    local words = {}
    for word in string.gmatch(string.lower(searchBox:GetText() or ""), "%S+") do
        words[#words + 1] = string.gsub(word, "^%.", "")
    end
    local searching = #words > 0
    for index, section in ipairs(StaffPanelCommands) do
        if searching or index == category then
            for i = 2, #section do
                local command = section[i]
                if command[4] <= db.level and (not searching or Matches(command, words)) then
                    results[#results + 1] = command
                end
            end
        end
    end
    return searching
end

local function ShowDetails()
    if not selected then
        detailText:SetText("")
        helpText:SetText(category == 0 and "Left-click runs a button. Right-click removes it."
            or "Pick a command.")
    else
        detailText:SetText("|cffffd100." .. selected[1] .. "|r " .. selected[2])
        helpText:SetText(selected[3] .. (selected[5] and "  |cffff6060Asks for a second click.|r" or ""))
    end
    local values = selected and selected[2] or ""
    local toggle = values == "on/off"
    SetShown(onButton, toggle)
    SetShown(offButton, toggle)
    SetShown(valueBox, selected ~= nil and values ~= "" and not toggle)
    SetShown(targetButton, selected ~= nil and values ~= "" and not toggle)
    SetShown(runButton, selected ~= nil and not toggle)
    SetShown(saveButton, selected ~= nil and not toggle)
end

local function Refresh()
    local searching = Collect()
    local showGrid = category == 0 and not searching
    local total = showGrid and #db.buttons or #results
    local perPage = showGrid and GRID_COLUMNS * GRID_ROWS or ROWS
    if offset >= total then offset = 0 end

    for i, button in ipairs(sideButtons) do
        local active = not searching and button.index == category
        button.label:SetTextColor(1, active and 0.82 or 1, active and 0 or 1)
    end
    for i, row in ipairs(rows) do
        local command = not showGrid and results[offset + i]
        row.command = command
        if command then
            row.name:SetText("." .. command[1] .. " |cff9aa5b0" .. command[2] .. "|r")
            row.text:SetText(command[3])
            row.access:SetText("|cff" .. LEVEL_COLORS[command[4]] .. LEVELS[command[4]] .. "|r")
            if command == selected then row.bg:SetTexture(0.25, 0.38, 0.52, 1)
            else row.bg:SetTexture(0.12, 0.15, 0.19, 1) end
        end
        SetShown(row, command)
    end
    for i, button in ipairs(grid) do
        local entry = showGrid and db.buttons[offset + i]
        button.entry = entry
        if entry then button.label:SetText(entry[1]) end
        SetShown(button, entry)
    end

    titleText:SetText(searching and "Search results" or category == 0 and "My buttons"
        or StaffPanelCommands[category][1])
    pageText:SetText(total == 0 and (searching and "Nothing found" or "Empty")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + perPage, total), total))
    levelButton.label:SetText("Show up to: " .. LEVELS[db.level])
    window.perPage, window.total = perPage, total
    ShowDetails()
end

local function Turn(pages)
    local new = offset + pages * window.perPage
    if new >= 0 and new < window.total then
        offset = new
        Refresh()
    end
end

local function OpenCategory(index)
    category, offset, selected = index, 0, nil
    searchBox:SetText("")
    searchBox:ClearFocus()
    Refresh()
end

local function CurrentLine(extra)
    return Trim(selected[1] .. " " .. (extra or (selected[2] ~= "" and Trim(valueBox:GetText())) or ""))
end

local function RunSelected(extra)
    if not selected then return end
    if not extra and NeedsValues(selected) and Trim(valueBox:GetText()) == "" then
        Print("fill in: " .. selected[2])
        valueBox:SetFocus()
        return
    end
    Run(CurrentLine(extra))
end

local function ClickRow(self)
    local command = self.command
    if not command then return end
    if selected ~= command then
        selected = command
        valueBox:SetText("")
    end
    Refresh()
    if command[2] == "" then
        RunSelected()
    elseif command[2] ~= "on/off" then
        valueBox:SetFocus()
    end
end

local function SaveButton()
    if not selected then return end
    if NeedsValues(selected) and Trim(valueBox:GetText()) == "" then
        Print("fill in the values first. Type %t where the selected player's name should go.")
        return
    end
    local line = CurrentLine()
    for _, entry in ipairs(db.buttons) do
        if entry[2] == line then
            Print("that is already in My buttons.")
            return
        end
    end
    db.buttons[#db.buttons + 1] = { line, line }
    Print("added to My buttons: ." .. line)
end

local function ClickGrid(self, mouse)
    if not self.entry then return end
    if mouse == "RightButton" then
        for i, entry in ipairs(db.buttons) do
            if entry == self.entry then
                table.remove(db.buttons, i)
                Print("removed " .. entry[1] .. ". /staff reset restores the original buttons.")
                break
            end
        end
        Refresh()
    else
        Run(self.entry[2])
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateSide()
    for index = 0, #StaffPanelCommands do
        local title = index == 0 and "My buttons" or StaffPanelCommands[index][1]
        local button = MakeButton(window, SIDE, 16, title, function() OpenCategory(index) end)
        button.index = index
        button.label:SetJustifyH("LEFT")
        button:SetPoint("TOPLEFT", 8, -30 - index * 17)
        sideButtons[#sideButtons + 1] = button
    end
end

local function CreateRows(left, width)
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, window)
        row:SetWidth(width)
        row:SetHeight(ROW_HEIGHT - 1)
        row:SetPoint("TOPLEFT", left, -54 - (i - 1) * ROW_HEIGHT)
        row.bg = Fill(row, 0.12, 0.15, 0.19, 1)
        row.name = Label(row)
        row.name:SetPoint("TOPLEFT", 6, -1)
        row.name:SetWidth(width - 60)
        row.name:SetHeight(12)
        row.text = Label(row, "GameFontDisableSmall")
        row.text:SetPoint("BOTTOMLEFT", 6, 0)
        row.text:SetWidth(width - 12)
        row.text:SetHeight(12)
        row.access = Label(row, nil, "RIGHT")
        row.access:SetPoint("TOPRIGHT", -6, -1)
        row:SetScript("OnClick", ClickRow)
        rows[i] = row
    end
    local cell = math.floor(width / GRID_COLUMNS)
    for i = 1, GRID_COLUMNS * GRID_ROWS do
        local button = MakeButton(window, cell - 4, 28, "", ClickGrid)
        local column, line = (i - 1) % GRID_COLUMNS, math.floor((i - 1) / GRID_COLUMNS)
        button:SetPoint("TOPLEFT", left + column * cell, -54 - line * 33)
        grid[i] = button
    end
end

local function CreateWindow()
    window = CreateFrame("Frame", "StaffPanelWindow", UIParent)
    window:SetWidth(WIDTH)
    window:SetHeight(HEIGHT)
    window:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    window:SetFrameStrata("HIGH")
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:EnableMouseWheel(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function() window:StartMoving() end)
    window:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        local wx, wy = window:GetCenter()
        local ux, uy = UIParent:GetCenter()
        db.x, db.y = wx - ux, wy - uy
    end)
    window:SetScript("OnMouseWheel", function(_, delta) Turn(-delta) end)
    Fill(window, 0.05, 0.06, 0.08, 0.95)
    tinsert(UISpecialFrames, "StaffPanelWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("StaffPanel")
    local close = MakeButton(window, 20, 18, "X", function() window:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -7)

    local left = SIDE + 18
    local width = WIDTH - left - 10
    searchBox = MakeBox(window, 200)
    searchBox:SetPoint("TOPRIGHT", -36, -6)
    searchBox:SetScript("OnTextChanged", function()
        offset, selected = 0, nil
        Refresh()
    end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Search")

    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -36)
    levelButton = MakeButton(window, 130, 16, "", function()
        db.level = (db.level + 1) % 4
        offset, selected = 0, nil
        Refresh()
    end)
    levelButton:SetPoint("TOPRIGHT", -10, -33)

    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("TOPLEFT", left, -360)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)

    CreateSide()
    CreateRows(left, width)

    detailText = Label(window)
    detailText:SetPoint("TOPLEFT", left, -384)
    detailText:SetWidth(width)
    detailText:SetHeight(12)
    helpText = Label(window, "GameFontDisableSmall")
    helpText:SetPoint("TOPLEFT", left, -400)
    helpText:SetWidth(width)
    helpText:SetHeight(12)

    runButton = MakeButton(window, 60, 22, "Run", function() RunSelected() end)
    runButton:SetPoint("BOTTOMRIGHT", -10, 12)
    saveButton = MakeButton(window, 90, 22, "Save button", SaveButton)
    saveButton:SetPoint("RIGHT", runButton, "LEFT", -5, 0)
    targetButton = MakeButton(window, 90, 22, "Target name", function()
        if UnitExists("target") then
            valueBox:Insert(UnitName("target") .. " ")
            valueBox:SetFocus()
        else
            Print("select someone first.")
        end
    end)
    targetButton:SetPoint("RIGHT", saveButton, "LEFT", -5, 0)
    valueBox = MakeBox(window, width - 60 - 90 - 90 - 15)
    valueBox:SetPoint("BOTTOMLEFT", left, 13)
    valueBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        RunSelected()
    end)
    onButton = MakeButton(window, 80, 22, "On", function() RunSelected("on") end)
    onButton:SetPoint("BOTTOMLEFT", left, 12)
    offButton = MakeButton(window, 80, 22, "Off", function() RunSelected("off") end)
    offButton:SetPoint("LEFT", onButton, "RIGHT", 6, 0)
    window:Hide()
end

-- Shift-clicking an item, spell or quest while typing values inserts its ID.
local function OnInsertLink(link)
    if not link or not valueBox:IsVisible() or not valueBox:HasFocus() then return end
    local id = string.match(link, "|H%a+:(%d+)")
    if id then valueBox:Insert(id .. " ") end
end

local function CopyButtons()
    db.buttons = {}
    for i, entry in ipairs(DEFAULT_BUTTONS) do db.buttons[i] = { entry[1], entry[2] } end
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(StaffPanelDB) ~= "table" then StaffPanelDB = {} end
        db = StaffPanelDB
        if type(db.buttons) ~= "table" then CopyButtons() end
        db.level = db.level or 3
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        Refresh()
        hooksecurefunc("ChatEdit_InsertLink", OnInsertLink)
    end
end)

SLASH_STAFFPANEL1 = "/staff"
SlashCmdList["STAFFPANEL"] = function(msg)
    msg = Trim(msg)
    if string.lower(msg) == "reset" then
        CopyButtons()
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        Refresh()
        Print("My buttons and the window position are back to the originals.")
    elseif msg ~= "" then
        window:Show()
        searchBox:SetText(msg)
        offset, selected = 0, nil
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        window:Show()
    end
end
