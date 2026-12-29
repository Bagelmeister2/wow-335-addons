-- PortFinder: every AzerothCore teleport place, for 3.3.5a. Needs a GM account.
--
-- The addon only types commands for you. The server still decides whether your
-- account may use them.

local ADDON = "PortFinder"
local WIDTH, HEIGHT = 800, 490
local ZONES, LIST, DETAIL = 172, 340, 256       -- column widths
local TOP = -56
local LIST_ROWS, LIST_HEIGHT = 24, 14.8
local ROWS, ROW_HEIGHT = 20, 19
local PIN_SIZE = 12
local DOUBLE_CLICK = 0.4
local MOST_RECENT = 40
local REGIONS = { "Cities", "East", "Kalimdor", "Outland", "Northrend", "Dungeons" }
local LISTS = { "Favorites", "Recent", "Mine" }
local KINDS = { p = "Place", d = "Doorway", g = "Graveyard", m = "Yours" }
local KIND_COLORS = { p = "ffffff", d = "60c0ff", g = "b0a090", m = "80ff80" }
local FILTERS = { { "Places", "p" }, { "Doorways", "d" }, { "Graveyards", "g" }, { "Everything" } }
local GOLD, GRAY = "ffd100", "9d9d9d"

local db
local ports, byZone, byCommand              -- filled the first time they are needed
local window, searchBox, nameBox, titleText, pageText, zoneText, filterButton, detailTitle, detailText
local goButton, sendButton, groupButton, favoriteButton, deleteButton
local regionButtons, listButtons, zoneRows, rows = {}, {}, {}, {}
local region, zone, list = 1, nil, nil      -- list: "Favorites", "Recent" or "Mine" instead of a zone
local zoneList, results = {}, {}
local zoneOffset, offset, filter = 0, 0, 1
local selected, lastClick
local lastZone
local refreshAt
local pins, pinLayer = {}, nil
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffPortFinder|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

local function AddMine(entry)
    local port = { kind = "m", name = entry.name, saved = entry.name, where = entry.where, mine = entry, command = ".teleport " .. entry.name }
    port.text = string.lower(entry.name .. " " .. (entry.where or ""))
    byCommand[port.command] = port
    return port
end

local function Load()
    if ports then return end
    ports, byZone, byCommand = {}, {}, {}
    for i = 1, #PortFinderZones do byZone[i] = {} end
    for number, line in ipairs(PortFinderPorts) do
        local kind, zoneNumber, name, saved, x, y, z, map, spot = string.match(line .. "~",
            "^(%a)~(%d+)~([^~]*)~([^~]*)~([^,]+),([^,]+),([^,]+),(%d+)~(%d*)")
        local port = { kind = kind, zone = tonumber(zoneNumber), name = name, x = tonumber(x), y = tonumber(y), z = tonumber(z), map = tonumber(map),
            spot = PortFinderSpots[tonumber(spot)] }
        if saved ~= "" then port.saved = saved == "=" and string.gsub(name, " ", "") or saved end
        port.command = port.saved and ".teleport " .. port.saved or string.format(".go xyz %s %s %s %s", x, y, z, map)
        port.text = string.lower(name .. " " .. (port.saved or "") .. " " .. PortFinderZones[port.zone][1] .. " " .. (port.spot or ""))
        ports[number] = port
        table.insert(byZone[port.zone], port)
        byCommand[port.command] = port
    end
    PortFinderPorts = nil       -- the packed copy is no longer needed
    for _, entry in ipairs(db.mine) do AddMine(entry) end
end

---------------------------------------------------------------------------
-- Teleporting
---------------------------------------------------------------------------

local function Send(command) SendChatMessage(command, "SAY") end

local function Remember(port)
    for i = #db.recent, 1, -1 do
        if db.recent[i] == port.command then table.remove(db.recent, i) end
    end
    table.insert(db.recent, 1, port.command)
    db.recent[MOST_RECENT + 1] = nil
end

local function Go(port)
    if not port then return end
    Send(port.command)
    Remember(port)
    refreshAt = GetTime() + 0.1
end

-- Sends the selected player, or their whole group, instead of you.
local function SendPlayer(group)
    if not selected or not selected.saved then return end
    if not UnitExists("target") or not UnitIsPlayer("target") then
        Print("select a player first.")
        return
    end
    local name = UnitName("target")
    Send(group and ".teleport group " .. selected.saved or ".teleport name " .. name .. " " .. selected.saved)
    Print("sending " .. name .. (group and " and their group" or "") .. " to " .. selected.name .. ".")
end

local function SaveHere()
    local name = string.gsub(Trim(nameBox:GetText()), "[^%w]", "")     -- one word, so it can be typed
    if name == "" then
        Print("type a name for this spot first. Letters and numbers only.")
        nameBox:SetFocus()
        return
    end
    Load()
    for _, port in ipairs(ports) do
        if port.saved and string.lower(port.saved) == string.lower(name) then
            Print("the server already has a place called " .. port.saved .. ".")
            return
        end
    end
    for _, entry in ipairs(db.mine) do
        if string.lower(entry.name) == string.lower(name) then
            Print("you already have a place called " .. entry.name .. ".")
            return
        end
    end
    Send(".teleport add " .. name)
    local where = GetSubZoneText()
    local entry = { name = name, where = GetRealZoneText() .. (where and where ~= "" and ", " .. where or "") }
    db.mine[#db.mine + 1] = entry
    selected = AddMine(entry)
    list, offset = "Mine", 0
    searchBox:SetText("")
    nameBox:SetText("")
    nameBox:ClearFocus()
    refreshAt = GetTime()
end

-- Only for places you saved yourself, and only on the second click.
local function DeleteMine(button)
    local port = selected
    if not port or not port.mine then return end
    if button.sure ~= port or GetTime() > button.untilTime then
        button.sure, button.untilTime = port, GetTime() + 4
        Print("click Delete again within 4 seconds to remove " .. port.name .. " from the server.")
        return
    end
    button.sure = nil
    Send(".teleport del " .. port.name)
    for i, entry in ipairs(db.mine) do
        if entry == port.mine then
            table.remove(db.mine, i)
            break
        end
    end
    db.favorites[port.command] = nil
    for i = #db.recent, 1, -1 do
        if db.recent[i] == port.command then table.remove(db.recent, i) end
    end
    byCommand[port.command] = nil
    selected = nil
    refreshAt = GetTime()
end

local function Favorite(port)
    if not port then return end
    db.favorites[port.command] = not db.favorites[port.command] or nil
    refreshAt = GetTime()
end

---------------------------------------------------------------------------
-- Map pins, where QuestFinder or RareFinder knows the edges of a map
---------------------------------------------------------------------------

local function Edges(file)
    if not file then return nil end
    local quest, rare, learned = rawget(_G, "QuestFinderMaps"), rawget(_G, "RareFinderMaps"), rawget(_G, "QuestFinderDB")
    return quest and quest[file] or rare and rare[file] or learned and learned.maps and learned.maps[file]
end

local function GetPin(i)
    local pin = pins[i]
    if not pin then
        pin = CreateFrame("Button", nil, pinLayer)
        pin:SetWidth(PIN_SIZE)
        pin:SetHeight(PIN_SIZE)
        pin.edge = pin:CreateTexture(nil, "ARTWORK")
        pin.edge:SetAllPoints(pin)
        pin.edge:SetTexture(0, 0, 0, 1)
        pin.dot = pin:CreateTexture(nil, "OVERLAY")
        pin.dot:SetPoint("TOPLEFT", 2, -2)
        pin.dot:SetPoint("BOTTOMRIGHT", -2, 2)
        pin:SetScript("OnEnter", function(self)
            WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT")
            WorldMapTooltip:SetText(self.port.name, 1, 0.82, 0)
            WorldMapTooltip:AddLine("Click to teleport", 1, 1, 1)
            WorldMapTooltip:Show()
        end)
        pin:SetScript("OnLeave", function() WorldMapTooltip:Hide() end)
        pin:SetScript("OnClick", function(self) Go(self.port) end)
        pins[i] = pin
    end
    return pin
end

local function DrawPins()
    local count = 0
    local edges = db.pins and GetCurrentMapZone() > 0 and Edges(GetMapInfo())
    if edges then
        Load()
        for _, port in ipairs(ports) do
            if port.kind == "p" and port.map == edges[1] then
                local x = (edges[2] - port.y) / (edges[2] - edges[3])
                local y = (edges[4] - port.x) / (edges[4] - edges[5])
                if x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                    count = count + 1
                    local pin = GetPin(count)
                    pin.port = port
                    if db.favorites[port.command] then pin.dot:SetTexture(1, 0.82, 0, 1) else pin.dot:SetTexture(0.45, 0.75, 1, 1) end
                    pin:ClearAllPoints()
                    pin:SetPoint("CENTER", pinLayer, "TOPLEFT", x * WorldMapDetailFrame:GetWidth(), -y * WorldMapDetailFrame:GetHeight())
                    pin:Show()
                end
            end
        end
    end
    for i = count + 1, #pins do pins[i]:Hide() end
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

local function MakeButton(parent, width, height, text, onClick, justify)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    button.bg = Fill(button, 0.16, 0.24, 0.33, 1)
    button.label = Label(button, nil, justify or "CENTER")
    button.label:SetPoint("LEFT", 4, 0)
    button.label:SetPoint("RIGHT", -4, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self) self.label:SetAlpha(0.7) end)
    button:SetScript("OnLeave", function(self) self.label:SetAlpha(1) end)
    return button
end

local function MakeBox(parent, width)
    local box = CreateFrame("EditBox", nil, parent)
    box:SetWidth(width)
    box:SetHeight(20)
    box:SetFontObject(GameFontHighlightSmall)
    box:SetAutoFocus(false)
    box:SetTextInsets(6, 6, 0, 0)
    Fill(box, 0, 0, 0, 0.7)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    return box
end

local function Mark(button, active)
    if active then button.bg:SetTexture(0.25, 0.38, 0.52, 1) else button.bg:SetTexture(0.12, 0.15, 0.19, 1) end
end

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function Where(port)
    if port.kind == "m" then return port.where or "" end
    return PortFinderZones[port.zone][1] .. (port.spot and ", near " .. port.spot or "")
end

local function ByName(a, b)
    local x, y = string.lower(a.name), string.lower(b.name)
    if x ~= y then return x < y end
    return a.command < b.command
end

local function Collect()
    wipe(results)
    local words = {}
    for word in string.gmatch(string.lower(searchBox:GetText() or ""), "%S+") do words[#words + 1] = word end
    local kind = FILTERS[filter][2]
    if #words > 0 then
        local function Try(port)
            local match = not kind or port.kind == kind or port.kind == "m"
            for _, word in ipairs(words) do match = match and string.find(port.text, word, 1, true) end
            if match then results[#results + 1] = port end
        end
        for _, port in ipairs(ports) do Try(port) end
        for _, entry in ipairs(db.mine) do Try(byCommand[".teleport " .. entry.name]) end
        table.sort(results, ByName)
        return "Search results"
    elseif list == "Recent" then
        for _, command in ipairs(db.recent) do results[#results + 1] = byCommand[command] end
        return list
    elseif list then
        for command, port in pairs(byCommand) do
            if list == "Mine" and port.mine or list == "Favorites" and db.favorites[command] then results[#results + 1] = port end
        end
        table.sort(results, ByName)
        return list
    end
    for _, port in ipairs(byZone[zone]) do
        if not kind or port.kind == kind then results[#results + 1] = port end
    end
    return PortFinderZones[zone][1]
end

local function ShowDetails()
    local port = selected
    if port then
        detailTitle:SetText(port.name)
        detailText:SetText(Color(GOLD, KINDS[port.kind]) .. "\n" .. Where(port) .. "\n\n" .. Color(GRAY, port.command)
            .. (port.saved and "" or "\n\n" .. Color(GRAY, "Only you can be sent here. Players can be sent to saved places.")))
        favoriteButton.label:SetText(db.favorites[port.command] and "Remove favorite" or "Add favorite")
    else
        detailTitle:SetText("Pick a place")
        detailText:SetText("Double-click a place to go there at once.\nRight-click it to add or remove a favorite.\n\n"
            .. "These commands need a GM account. Without one, they may be said aloud in chat.")
    end
    SetShown(goButton, port)
    SetShown(favoriteButton, port)
    SetShown(sendButton, port and port.saved)
    SetShown(groupButton, port and port.saved)
    SetShown(deleteButton, port and port.mine)
end

local function Refresh()
    Load()
    if not zone then zone, region = 1, PortFinderZones[1][2] end
    local title = Collect()
    titleText:SetText(title)
    if offset >= #results then offset = 0 end
    for i, button in ipairs(regionButtons) do Mark(button, not list and i == region) end
    for i, button in ipairs(listButtons) do Mark(button, list == LISTS[i]) end
    wipe(zoneList)
    for number, entry in ipairs(PortFinderZones) do
        if entry[2] == region then zoneList[#zoneList + 1] = number end
    end
    for i, row in ipairs(zoneRows) do
        local number = zoneList[zoneOffset + i]
        row.zone = number
        if number then
            row.label:SetText(PortFinderZones[number][1])
            Mark(row, not list and number == zone)
        end
        SetShown(row, number)
    end
    zoneText:SetText(#zoneList > LIST_ROWS and string.format("%d-%d of %d  (scroll)", zoneOffset + 1,
        math.min(zoneOffset + LIST_ROWS, #zoneList), #zoneList) or "")
    for i, row in ipairs(rows) do
        local port = results[offset + i]
        row.port = port
        if port then
            row.label:SetText((db.favorites[port.command] and Color(GOLD, "* ") or "") .. Color(KIND_COLORS[port.kind], port.name)
                .. Color(GRAY, "  " .. ((list or title == "Search results") and Where(port) or port.spot or "")))
            Mark(row, port == selected)
        end
        SetShown(row, port)
    end
    pageText:SetText(#results == 0 and "Nothing to show"
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    filterButton.label:SetText("Show: " .. FILTERS[filter][1])
    ShowDetails()
end

local function Turn(pages)
    local new = offset + pages * ROWS
    if new >= 0 and new < #results then
        offset = new
        Refresh()
    end
end

local function OpenZone(number)
    searchBox:SetText("")
    searchBox:ClearFocus()
    zone, region, list, offset = number, PortFinderZones[number][2], nil, 0
    Refresh()
end

local function ClickRow(self, mouse)
    local port = self.port
    if mouse == "RightButton" then
        Favorite(port)
        return
    end
    local now = GetTime()
    if lastClick and lastClick.port == port and now - lastClick.time < DOUBLE_CLICK then
        lastClick = nil
        Go(port)
    else
        lastClick = { port = port, time = now }
    end
    selected = port
    Refresh()
end

local function Follow()
    local name = GetRealZoneText()
    if name == lastZone then return end
    lastZone = name
    for number, entry in ipairs(PortFinderZones) do
        if entry[1] == name then
            zone, region, list, offset, zoneOffset = number, entry[2], nil, 0, 0
            searchBox:SetText("")
        end
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateDetails(left)
    detailTitle = Label(window, "GameFontNormalSmall")
    detailTitle:SetPoint("TOPLEFT", left, -37)
    detailTitle:SetWidth(DETAIL)
    detailTitle:SetHeight(12)
    detailText = Label(window)
    detailText:SetPoint("TOPLEFT", left, TOP)
    detailText:SetWidth(DETAIL)
    detailText:SetJustifyV("TOP")

    goButton = MakeButton(window, DETAIL, 26, "Go there", function() Go(selected) end)
    goButton:SetPoint("TOPLEFT", left, -200)
    sendButton = MakeButton(window, 125, 20, "Send target", function() SendPlayer(false) end)
    sendButton:SetPoint("TOPLEFT", left, -232)
    groupButton = MakeButton(window, 125, 20, "Send target's group", function() SendPlayer(true) end)
    groupButton:SetPoint("TOPLEFT", left + 131, -232)
    favoriteButton = MakeButton(window, 125, 20, "Add favorite", function() Favorite(selected) end)
    favoriteButton:SetPoint("TOPLEFT", left, -258)
    deleteButton = MakeButton(window, 125, 20, "Delete", DeleteMine)
    deleteButton:SetPoint("TOPLEFT", left + 131, -258)

    local back = MakeButton(window, DETAIL, 22, "Go back to where I was", function() Send(".recall " .. UnitName("player")) end)
    back:SetPoint("BOTTOMLEFT", left, 74)
    local saveLabel = Label(window, "GameFontNormalSmall")
    saveLabel:SetPoint("BOTTOMLEFT", left, 46)
    saveLabel:SetText("Save where I stand as")
    nameBox = MakeBox(window, DETAIL - 66)
    nameBox:SetPoint("BOTTOMLEFT", left, 18)
    nameBox:SetMaxLetters(40)
    nameBox:SetScript("OnEnterPressed", SaveHere)
    local save = MakeButton(window, 60, 20, "Save", SaveHere)
    save:SetPoint("LEFT", nameBox, "RIGHT", 6, 0)
end

local function CreateWindow()
    window = CreateFrame("Frame", "PortFinderWindow", UIParent)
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
    tinsert(UISpecialFrames, "PortFinderWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("PortFinder")
    MakeButton(window, 20, 18, "X", function() window:Hide() end):SetPoint("TOPRIGHT", -8, -7)
    searchBox = MakeBox(window, 200)
    searchBox:SetPoint("TOPRIGHT", -36, -6)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function() offset, refreshAt = 0, GetTime() + 0.2 end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Search")

    for i, name in ipairs(REGIONS) do
        local button = MakeButton(window, 56, 16, name, function()
            for number, entry in ipairs(PortFinderZones) do
                if entry[2] == i then
                    zoneOffset = 0
                    OpenZone(number)
                    break
                end
            end
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) % 3 * 58, -35 - math.floor((i - 1) / 3) * 18)
        regionButtons[i] = button
    end
    for i, name in ipairs(LISTS) do
        local button = MakeButton(window, 56, 16, name, function()
            searchBox:SetText("")
            list, offset = name, 0
            Refresh()
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) * 58, -71)
        listButtons[i] = button
    end
    for i = 1, LIST_ROWS do
        local row = MakeButton(window, ZONES, LIST_HEIGHT - 1, "", function(self) OpenZone(self.zone) end, "LEFT")
        row:SetPoint("TOPLEFT", 8, -92 - (i - 1) * LIST_HEIGHT)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            zoneOffset = math.max(0, math.min(zoneOffset - delta * 5, #zoneList - LIST_ROWS))
            Refresh()
        end)
        zoneRows[i] = row
    end
    zoneText = Label(window, "GameFontDisableSmall")
    zoneText:SetPoint("BOTTOMLEFT", 12, 16)

    local left = 8 + ZONES + 8
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -37)
    titleText:SetWidth(LIST - 136)
    titleText:SetHeight(12)
    filterButton = MakeButton(window, 130, 16, "", function()
        filter, offset = filter % #FILTERS + 1, 0
        Refresh()
    end)
    filterButton:SetPoint("TOPLEFT", left + LIST - 130, -35)
    for i = 1, ROWS do
        local row = MakeButton(window, LIST, ROW_HEIGHT - 1, "", ClickRow, "LEFT")
        row:SetPoint("TOPLEFT", left, TOP - (i - 1) * ROW_HEIGHT)
        rows[i] = row
    end
    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 14)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)
    CreateDetails(left + LIST + 10)
    window:Hide()
end

local function CreatePinLayer()
    pinLayer = CreateFrame("Frame", "PortFinderPins", WorldMapDetailFrame)
    pinLayer:SetAllPoints(WorldMapDetailFrame)
    pinLayer:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 2)
    WorldMapFrame:HookScript("OnShow", DrawPins)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(PortFinderDB) ~= "table" then PortFinderDB = {} end
        db = PortFinderDB
        db.favorites, db.recent, db.mine = db.favorites or {}, db.recent or {}, db.mine or {}
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        CreatePinLayer()
        core:RegisterEvent("WORLD_MAP_UPDATE")
        core:SetScript("OnUpdate", function()
            if refreshAt and GetTime() >= refreshAt then
                refreshAt = nil
                if window:IsShown() then Refresh() end
                if WorldMapFrame:IsShown() then DrawPins() end
            end
        end)
    elseif WorldMapFrame:IsShown() then
        DrawPins()
    end
end)

SLASH_PORTFINDER1 = "/ports"
SlashCmdList["PORTFINDER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    local x, y = string.match(msg, "^(%d+%.?%d*)[%s,]+(%d+%.?%d*)$")
    if x then       -- map coordinates in the zone you are in
        if tonumber(x) > 100 or tonumber(y) > 100 then
            Print("map coordinates go from 0 to 100.")
        else
            Send(".go zonexy " .. x .. " " .. y)
        end
    elseif command == "back" then
        Send(".recall " .. UnitName("player"))
    elseif command == "pins" then
        db.pins = not db.pins
        Print("map pins " .. (db.pins and "on. They show where QuestFinder or RareFinder knows the map." or "off."))
        if WorldMapFrame:IsShown() then DrawPins() end
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        filter, offset = #FILTERS, 0
        searchBox:SetText(msg)
        window:Show()
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        Load()
        Follow()
        window:Show()
        Refresh()
    end
end
