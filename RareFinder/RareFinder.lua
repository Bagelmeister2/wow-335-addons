-- RareFinder: rare spawns by zone, with alerts, respawn timers and map pins, for 3.3.5a.

local ADDON = "RareFinder"
local _, UI = ...               -- Style.lua fills this
local WIDTH, HEIGHT = 794, 474
local ZONES, LIST, DETAIL = 178, 300, 276       -- column widths
local TOP = -56
local LIST_ROWS, LIST_HEIGHT = 26, 14.8
local ROWS, ROW_HEIGHT = 18, 21
local POINTS = 10
local REGIONS = { "East", "Kalimdor", "Outland", "Northrend", "Dungeons", "Other" }
local FILTERS = { "All", "Near my level", "Not on a timer" }
local LEVEL_RANGE = 5
local ALERT_AGAIN = 300             -- seconds before the same rare alerts again
local PIN_SIZE = 14
local MEOW = "Interface\\AddOns\\RareFinder\\Meow.wav"
local SKULL = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local GOLD, GREEN, RED, GRAY, BLUE = "ffd100", "40ff40", "ff5050", "9d9d9d", "60c0ff"

local db
local rares, byZone, byNPC, byName          -- filled at login
local window, searchBox, titleText, pageText, filterButton, detailTitle, detailText, mapButton
local regionButtons, zoneRows, rows, pointRows = {}, {}, {}, {}
local region, zone, selected = 1, nil, nil
local zoneList, results = {}, {}
local offset, filter = 0, 1
local lastZone
local refreshAt, plateAt = nil, 0
local pins, pinLayer, pinButton = {}, nil, nil
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffRareFinder|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

local function Duration(seconds)
    if seconds >= 86400 then return string.format("%.1f days", seconds / 86400) end
    if seconds >= 3600 then return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60)) end
    return math.max(1, math.ceil(seconds / 60)) .. "m"
end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

-- Turns world coordinates into a position on a zone map, from 0 to 1.
local function OnMap(map, point)
    if not map or map[1] ~= point[1] then return nil end
    local x = (map[2] - point[3]) / (map[2] - map[3])
    local y = (map[4] - point[2]) / (map[4] - map[5])
    if x >= 0 and x <= 1 and y >= 0 and y <= 1 then return x, y end
end

local function Load()
    rares, byZone, byNPC, byName = {}, {}, {}, {}
    for number, line in ipairs(RareFinderRares) do
        local rare = { npc = line[1], name = line[2], low = line[3], high = line[4], elite = line[5],
            shortest = line[6], longest = line[7], places = {} }
        for text in string.gmatch(line[8], "[^|]+") do
            local index, spot, points = string.match(text, "^(%d+);([^;]*);?(.*)$")
            local place = { zone = tonumber(index), spot = spot }
            for map, x, y, z in string.gmatch(points, "(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)") do
                place[#place + 1] = { tonumber(map), tonumber(x), tonumber(y), tonumber(z) }
            end
            rare.places[#rare.places + 1] = place
            byZone[place.zone] = byZone[place.zone] or {}
            table.insert(byZone[place.zone], { rare = rare, place = place })
        end
        -- Pins.lua says which zone's map each spawn point belongs to, and where on it.
        local spots = rawget(_G, "RareFinderPins") and RareFinderPins[rare.npc]
        if spots then
            local nextSpot = string.gmatch(spots, "[^;]+")
            for _, place in ipairs(rare.places) do
                for _, point in ipairs(place) do
                    local file, x, y = string.match(nextSpot() or "", "^(%w+):(%d+):(%d+)$")
                    if file then point.file, point.x, point.y = file, x / 1000, y / 1000 end
                    point.sorted = true
                end
            end
        end
        rares[number] = rare
        byNPC[rare.npc] = rare
        byName[rare.name] = rare
    end
    RareFinderRares, RareFinderPins = nil, nil      -- the packed copies are no longer needed
end

-- A spawn point's position on a zone's map, or nil if it is not in that zone.
local function Position(file, point)
    if point.sorted then
        if point.file == file then return point.x, point.y end
        return nil
    end
    return OnMap(RareFinderMaps[file], point)
end

local function Level(rare)
    return (rare.low == rare.high and rare.low or rare.low .. "-" .. rare.high) .. (rare.elite and "+" or "")
end

local function Respawn(rare)
    if rare.longest == 0 then return "unknown" end
    if rare.shortest == rare.longest then return Duration(rare.shortest) end
    return Duration(rare.shortest) .. " to " .. Duration(rare.longest)
end

-- Seconds until a rare you killed can be back, or nil.
local function TimeLeft(rare)
    local killed = db.killed[rare.npc]
    local left = killed and killed + rare.shortest - time()
    return left and left > 0 and left or nil
end

local function NPCID(guid)      -- see IDLens for the GUID layout
    if not guid or #guid ~= 18 then return nil end
    local kind = string.sub(guid, 5, 5)
    if kind ~= "3" and kind ~= "5" then return nil end
    return tonumber(string.sub(guid, 7, 12), 16)
end

---------------------------------------------------------------------------
-- Alerts and sightings
---------------------------------------------------------------------------

local function AlertSound()
    if not db.sound then return end
    if db.meow then PlaySoundFile(MEOW) else PlaySound("RaidWarning") end
end

local function Sighted(rare)
    local now = time()
    local old = db.seen[rare.npc]
    local last = old and old.time
    if not WorldMapFrame:IsShown() then SetMapToCurrentZone() end
    local x, y = GetPlayerMapPosition("player")
    local file = GetMapInfo()
    if file and x and (x > 0 or y > 0) and not WorldMapFrame:IsShown() then
        db.seen[rare.npc] = { time = now, file = file, x = x, y = y }
    elseif old then
        old.time = now
    else
        db.seen[rare.npc] = { time = now }
    end
    if last and now - last < ALERT_AGAIN then return end
    refreshAt = GetTime() + 0.2
    if not db.alert then return end
    local text = rare.name .. " is nearby!"
    Print(Color(GOLD, rare.name) .. " (level " .. Level(rare) .. ") is nearby.")
    RaidNotice_AddMessage(RaidWarningFrame, text, ChatTypeInfo["RAID_WARNING"])
    AlertSound()
end

local function CheckUnit(unit)
    if not UnitExists(unit) or UnitIsDead(unit) then return end
    local rare = byNPC[NPCID(UnitGUID(unit)) or 0]
    if rare then Sighted(rare) end
end

-- Nameplates have no names of their own in this client. They are the unnamed
-- children of the world frame that have this border, and their seventh part is the name.
local function CheckNameplates(...)
    for i = 1, select("#", ...) do
        local frame = select(i, ...)
        if frame:IsShown() and not frame:GetName() then
            local _, border, _, _, _, _, name = frame:GetRegions()
            if border and name and name.GetText and border.GetTexture
                and border:GetTexture() == "Interface\\Tooltips\\Nameplate-Border" then
                local rare = byName[name:GetText() or ""]
                if rare then Sighted(rare) end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Map pins
---------------------------------------------------------------------------

local function GetPin(i)
    local pin = pins[i]
    if not pin then
        pin = CreateFrame("Button", nil, pinLayer)
        pin:SetWidth(PIN_SIZE)
        pin:SetHeight(PIN_SIZE)
        pin.icon = pin:CreateTexture(nil, "OVERLAY")
        pin.icon:SetAllPoints(pin)
        pin.icon:SetTexture(SKULL)
        pin:SetScript("OnEnter", function(self)
            WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT")
            WorldMapTooltip:SetText(self.rare.name, 1, 0.82, 0)
            WorldMapTooltip:AddLine("Level " .. Level(self.rare) .. ", back after " .. Respawn(self.rare), 1, 1, 1)
            if self.seen then WorldMapTooltip:AddLine("You saw it here " .. Duration(time() - self.seen) .. " ago", 0.25, 1, 0.25) end
            local left = TimeLeft(self.rare)
            if left then WorldMapTooltip:AddLine("You killed it. Back in " .. Duration(left), 1, 0.3, 0.3) end
            if self.places > 1 then WorldMapTooltip:AddLine("One of " .. self.places .. " places on this map", 0.6, 0.6, 0.6) end
            WorldMapTooltip:Show()
            for _, other in ipairs(pins) do     -- the same rare's other places stand out
                if other.rare ~= self.rare then other:SetAlpha(0.2) end
            end
        end)
        pin:SetScript("OnLeave", function()
            WorldMapTooltip:Hide()
            for _, other in ipairs(pins) do other:SetAlpha(other.alpha or 1) end
        end)
        pins[i] = pin
    end
    return pin
end

local function DrawPins()
    local count = 0
    local file = GetMapInfo()
    local function Add(rare, x, y, seen)
        count = count + 1
        local pin = GetPin(count)
        pin.rare, pin.seen = rare, seen
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", pinLayer, "TOPLEFT", x * WorldMapDetailFrame:GetWidth(), -y * WorldMapDetailFrame:GetHeight())
        local waiting = TimeLeft(rare)
        if rare == selected then pin.icon:SetVertexColor(1, 0.82, 0)
        elseif seen then pin.icon:SetVertexColor(0.3, 1, 0.3)
        else pin.icon:SetVertexColor(1, 1, 1) end
        pin.alpha, pin.places = waiting and 0.4 or 1, 1
        pin:SetAlpha(pin.alpha)
        pin:Show()
    end
    local here = 0          -- rares in this zone, also counted while the pins are off
    if file and GetCurrentMapZone() > 0 then
        for _, rare in ipairs(rares) do
            local first = count
            local found = 0
            for _, place in ipairs(rare.places) do
                for _, point in ipairs(place) do
                    local x, y = Position(file, point)
                    if x then
                        found = found + 1
                        if db.pins then Add(rare, x, y) end
                    end
                end
            end
            local seen = db.seen[rare.npc]
            if found > 0 or seen and seen.file == file then here = here + 1 end
            for i = first + 1, count do pins[i].places = found end
            if db.pins and seen and seen.file == file then Add(rare, seen.x, seen.y, seen.time) end
        end
    end
    for i = count + 1, #pins do pins[i]:Hide() end
    SetShown(pinButton, here > 0 and not rawget(_G, "MapLayersMenu"))       -- MapLayers has a switch in its menu
    pinButton.label:SetText((db.pins and "Hide rares (" or "Show rares (") .. here .. ")")
end

-- The map of a rare's zone: found by trying each zone until a spawn point fits.
local function ShowOnMap(rare)
    ShowUIPanel(WorldMapFrame)
    local wanted = db.seen[rare.npc] and db.seen[rare.npc].file
    for continent = 1, select("#", GetMapContinents()) do
        for number = 1, select("#", GetMapZones(continent)) do
            SetMapZoom(continent, number)
            local file = GetMapInfo()
            if file and file == wanted then return true end
            local name = select(number, GetMapZones(continent))
            for _, place in ipairs(rare.places) do
                for _, point in ipairs(place) do
                    if (point.sorted or name == RareFinderZones[place.zone][1]) and Position(file, point) then return true end
                end
            end
        end
    end
    SetMapToCurrentZone()
    Print("no map position for " .. rare.name .. " yet.")
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local Label, MakeButton, Mark = UI.Label, UI.Button, UI.Mark

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function Passes(rare)
    if filter == 2 then
        local level = UnitLevel("player")
        return rare.high >= level - LEVEL_RANGE and rare.low <= level + LEVEL_RANGE
    end
    return filter == 1 or not TimeLeft(rare)
end

local function Collect()
    wipe(results)
    local text = string.lower(Trim(searchBox:GetText()))
    if text == "" then
        for _, entry in ipairs(byZone[zone]) do
            if Passes(entry.rare) then results[#results + 1] = entry end
        end
        return RareFinderZones[zone][1]
    end
    for _, rare in ipairs(rares) do
        local match = string.find(string.lower(rare.name), text, 1, true)
        for _, place in ipairs(rare.places) do
            match = match or string.find(string.lower(RareFinderZones[place.zone][1] .. " " .. place.spot), text, 1, true)
        end
        if match and Passes(rare) then results[#results + 1] = { rare = rare, place = rare.places[1] } end
    end
    return "Search results"
end

local function Status(rare)
    local left = TimeLeft(rare)
    if left then return Color(RED, "back in " .. Duration(left)) end
    local seen = db.seen[rare.npc]
    if seen and time() - seen.time < 3600 and seen.time > (db.killed[rare.npc] or 0) then
        return Color(GREEN, "seen " .. Duration(time() - seen.time) .. " ago")
    end
    return db.killed[rare.npc] and Color(GREEN, "could be back") or ""
end

-- Zone maps overlap, so a position can be on two of them. The map file's name tells
-- which one belongs to the zone. A few files are misspelled by the game.
local FILE_NAMES = { Hilsbrad = "HillsbradFoothills", Aszhara = "Azshara", Ogrimmar = "Orgrimmar", Darnassis = "Darnassus", Sunwell = "IsleofQuelDanas" }
local function FileFits(file, zoneName)
    local short = string.lower((string.gsub(zoneName, "[^%a]", "")))
    file = string.lower(FILE_NAMES[file] or file)
    return string.find(short, file, 1, true) or string.find(file, short, 1, true)
end

local function ShowDetails()
    local rare = selected
    local points = {}
    if not rare then
        detailTitle:SetText("Pick a rare")
        detailText:SetText("RareFinder watches your target, your mouse and enemy nameplates, and tells you when a rare is nearby."
            .. "\n\nPress V to turn on enemy nameplates. That gives it the longest reach."
            .. (next(RareFinderMaps) and "" or "\n\nThe world map shows only where you have seen rares. To show every spawn point, see README.txt in the RareFinder folder."))
    else
        detailTitle:SetText(rare.name)
        local lines = { Color(GOLD, "Level: ") .. Level(rare) .. (rare.elite and "  (+ means elite)" or ""),
            Color(GOLD, "Comes back after: ") .. Respawn(rare) }
        for _, place in ipairs(rare.places) do
            lines[#lines + 1] = Color(GOLD, RareFinderZones[place.zone][1]) .. (place.spot ~= "" and ", near " .. place.spot or "")
                .. (#place > 1 and Color(GRAY, "  (" .. #place .. " spawn points)") or "")
            for _, point in ipairs(place) do
                points[#points + 1] = point
                point.zone = place.zone
            end
        end
        local seen, killed = db.seen[rare.npc], db.killed[rare.npc]
        if seen then lines[#lines + 1] = Color(GOLD, "You last saw it: ") .. Duration(time() - seen.time) .. " ago" end
        if killed then
            local left = TimeLeft(rare)
            lines[#lines + 1] = Color(GOLD, "Last killed: ") .. Duration(time() - killed) .. " ago, "
                .. (left and Color(RED, "back in " .. Duration(left) .. " or later") or Color(GREEN, "could be back"))
        end
        if #points > 1 then
            lines[#lines + 1] = Color(GRAY, "It usually appears at only one point at a time."
                .. (#points > POINTS and " The first " .. POINTS .. " are listed." or ""))
        end
        detailText:SetText(table.concat(lines, "\n"))
    end
    for i, row in ipairs(pointRows) do
        local point = points[i]
        row.point = point
        if point then
            local text
            if point.file then text = string.format("%.1f, %.1f", point.x * 100, point.y * 100) end
            for file, map in pairs(point.sorted and {} or RareFinderMaps) do
                local x, y = OnMap(map, point)
                if x and FileFits(file, RareFinderZones[point.zone][1]) then text = string.format("%.1f, %.1f", x * 100, y * 100) end
            end
            row.label:SetText("Point " .. i .. (text and ":  " .. text or "") .. Color(GRAY, "   GM: go there"))
        end
        SetShown(row, point)
    end
    SetShown(mapButton, rare)
end

local function Refresh()
    if not zone then zone, region = 1, RareFinderZones[1][2] end
    local title = Collect()
    if offset >= #results then offset = 0 end
    for i, button in ipairs(regionButtons) do Mark(button, i == region) end
    wipe(zoneList)
    for number, entry in ipairs(RareFinderZones) do
        if entry[2] == region then zoneList[#zoneList + 1] = number end
    end
    for i, row in ipairs(zoneRows) do
        local number = zoneList[i]
        row.zone = number
        if number then
            row.label:SetText(RareFinderZones[number][1] .. Color(GRAY, "  " .. #byZone[number]))
            Mark(row, number == zone)
        end
        SetShown(row, number)
    end
    for i, row in ipairs(rows) do
        local entry = results[offset + i]
        row.entry = entry
        if entry then
            local status = Status(entry.rare)
            row.label:SetText(Color(entry.rare.elite and GOLD or "ffffff", entry.rare.name) .. "  " .. status)
            row.right:SetText(Level(entry.rare))
            Mark(row, entry.rare == selected)
        end
        SetShown(row, entry)
    end
    titleText:SetText(title)
    pageText:SetText(#results == 0 and "Nothing to show" .. (filter > 1 and " with this filter" or "")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    filterButton.label:SetText("Show: " .. FILTERS[filter])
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
    zone, region, offset = number, RareFinderZones[number][2], 0
    Refresh()
end

local function Follow()
    local name = GetRealZoneText()
    if name == lastZone then return end
    lastZone = name
    for number, entry in ipairs(RareFinderZones) do
        if entry[1] == name then
            zone, region, offset = number, entry[2], 0
            searchBox:SetText("")
        end
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = CreateFrame("Frame", "RareFinderWindow", UIParent)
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
    UI.Dress(window, ADDON)
    UI.Panel(window, 8, TOP - 18, ZONES, LIST_ROWS * LIST_HEIGHT)
    UI.Panel(window, 18 + ZONES, TOP, LIST, ROWS * ROW_HEIGHT)
    UI.Panel(window, 28 + ZONES + LIST, -35, DETAIL + 4, HEIGHT - 70, true)
    tinsert(UISpecialFrames, "RareFinderWindow")  -- Escape closes it

    searchBox = UI.EditBox(window, "RareFinderSearch")
    searchBox:SetWidth(200)
    searchBox:SetHeight(20)
    searchBox:SetAutoFocus(false)
    searchBox:SetPoint("TOPRIGHT", -34, -6)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function() offset, refreshAt = 0, GetTime() + 0.2 end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -10, 0)
    searchLabel:SetText("Rare or zone")

    for i, name in ipairs(REGIONS) do
        local button = MakeButton(window, 58, 16, name, function()
            for number, entry in ipairs(RareFinderZones) do
                if entry[2] == i then
                    OpenZone(number)
                    break
                end
            end
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) % 3 * 60, -35 - math.floor((i - 1) / 3) * 18)
        regionButtons[i] = button
    end
    for i = 1, LIST_ROWS do
        local row = MakeButton(window, ZONES, LIST_HEIGHT - 1, "", function(self) OpenZone(self.zone) end, "LEFT")
        row:SetPoint("TOPLEFT", 8, TOP - 18 - (i - 1) * LIST_HEIGHT)
        zoneRows[i] = row
    end

    local left = 8 + ZONES + 10
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -37)
    titleText:SetWidth(LIST - 136)
    titleText:SetHeight(12)
    filterButton = UI.Drop(MakeButton(window, 130, 16, ""), function()
        return FILTERS, filter, function(number)
            filter, offset = number, 0
            Refresh()
        end
    end)
    filterButton:SetPoint("TOPLEFT", left + LIST - 130, -35)
    for i = 1, ROWS do
        local row = MakeButton(window, LIST, ROW_HEIGHT - 1, "", function(self)
            selected = self.entry.rare
            Refresh()
            if WorldMapFrame:IsShown() then DrawPins() end
        end, "LEFT")
        row:SetPoint("TOPLEFT", left, TOP - (i - 1) * ROW_HEIGHT)
        row.right = Label(row, nil, "RIGHT")
        row.right:SetPoint("RIGHT", -5, 0)
        rows[i] = row
    end
    local previous = UI.PageButton(window, "Prev", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 6)
    local following = UI.PageButton(window, "Next", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)

    left = left + LIST + 14
    detailTitle = Label(window, "GameFontNormalSmall")
    detailTitle:SetPoint("TOPLEFT", left, -37)
    detailTitle:SetWidth(DETAIL)
    detailTitle:SetHeight(12)
    detailText = Label(window)
    detailText:SetPoint("TOPLEFT", left, TOP)
    detailText:SetWidth(DETAIL)
    detailText:SetJustifyV("TOP")
    for i = 1, POINTS do
        local row = MakeButton(window, DETAIL, 15, "", function(self)
            -- Only typed into the chat box; nothing is sent until you press Enter.
            local p = self.point
            ChatFrame_OpenChat(string.format(".go xyz %.1f %.1f %.1f %d", p[2], p[3], p[4], p[1]))
        end, "LEFT")
        row:SetPoint("BOTTOMLEFT", left, 34 + (POINTS - i) * 17)
        pointRows[i] = row
    end
    mapButton = MakeButton(window, 110, 18, "Show on map", function() ShowOnMap(selected) end)
    mapButton:SetPoint("BOTTOMLEFT", left, 10)
    window:Hide()
end

local function CreatePinLayer()
    pinLayer = CreateFrame("Frame", "RareFinderPins", WorldMapDetailFrame)
    pinLayer:SetAllPoints(WorldMapDetailFrame)
    pinLayer:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 3)
    -- Above MapReadout's line, away from LodeMap's and BloomMap's lists.
    pinButton = MakeButton(WorldMapDetailFrame, 120, 20, "", function()
        db.pins = not db.pins
        DrawPins()
    end)
    pinButton:SetPoint("BOTTOMLEFT", WorldMapDetailFrame, "BOTTOMLEFT", 6, 26)
    pinButton:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 6)
    pinButton:Hide()
    WorldMapFrame:HookScript("OnShow", DrawPins)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, arg2, _, _, _, destGUID)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(RareFinderDB) ~= "table" then RareFinderDB = {} end
        db = RareFinderDB
        for _, key in ipairs({ "alert", "sound", "meow", "pins" }) do
            if db[key] == nil then db[key] = true end
        end
        db.seen, db.killed = db.seen or {}, db.killed or {}
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        Load()
        CreateWindow()
        UI.Options(ADDON, "Rare spawns, with alerts, timers and map pins.", "/rares", db, { { "Tell me when a rare is nearby", "alert", "alert" }, { "Play a sound with the alert", "sound", "sound" }, { "Make that sound a meow", "meow", "meow" }, { "Show rares on the world map", "pins", "pins" } })
        CreatePinLayer()
        for _, name in ipairs({ "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "UNIT_TARGET", "COMBAT_LOG_EVENT_UNFILTERED", "WORLD_MAP_UPDATE" }) do
            core:RegisterEvent(name)
        end
        core:SetScript("OnUpdate", function()
            local now = GetTime()
            if now >= plateAt then
                plateAt = now + 0.5
                CheckNameplates(WorldFrame:GetChildren())
            end
            if refreshAt and now >= refreshAt then
                refreshAt = nil
                if window:IsShown() then Refresh() end
            end
        end)
    elseif event == "PLAYER_TARGET_CHANGED" then
        CheckUnit("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        CheckUnit("mouseover")
    elseif event == "UNIT_TARGET" then
        if arg1 ~= "player" then CheckUnit(arg1 .. "target") end    -- someone in your group
    elseif event == "WORLD_MAP_UPDATE" then
        if WorldMapFrame:IsShown() then DrawPins() end
    elseif arg2 == "UNIT_DIED" then
        local rare = byNPC[NPCID(destGUID) or 0]
        if rare then
            db.killed[rare.npc] = time()
            refreshAt = GetTime() + 0.2
            if rare.shortest > 0 then Print(rare.name .. " died. It can be back in " .. Respawn(rare) .. ".") end
        end
    end
end)

SLASH_RAREFINDER1 = "/rares"
SlashCmdList["RAREFINDER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    if command == "test" then
        AlertSound()
        if not db.sound then Print("the sound is off. /rares sound turns it on.") end
    elseif command == "alert" or command == "sound" or command == "pins" or command == "meow" then
        db[command] = not db[command]
        Print((command == "pins" and "map pins" or command) .. " " .. (db[command] and "on." or "off."))
        if command == "meow" then AlertSound() end
        if WorldMapFrame:IsShown() then DrawPins() end
    elseif command == "forget" then
        wipe(db.seen)
        wipe(db.killed)
        Print("sightings and kill timers cleared.")
        if window:IsShown() then Refresh() end
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        filter, offset = 1, 0
        searchBox:SetText(msg)
        window:Show()
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        Follow()
        window:Show()
        Refresh()
    end
end
