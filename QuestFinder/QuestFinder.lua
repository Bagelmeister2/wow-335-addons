-- QuestFinder: where every quest starts, what it needs and where it ends, for 3.3.5a.

local ADDON = "QuestFinder"
local _, UI = ...               -- Style.lua fills this
local WIDTH, HEIGHT = 830, 490
local ZONES, LIST, DETAIL = 172, 292, 336       -- column widths
local TOP = -56
local LIST_ROWS, LIST_HEIGHT = 26, 14.8
local ROWS, ROW_HEIGHT = 20, 19
local LINES, LINE_HEIGHT = 25, 15
local PIN_SIZE = 16
local REGIONS = { "Cities", "East", "Kalimdor", "Outland", "Northrend", "Other" }
local FILTERS = { "All quests", "Can do now", "Not done yet" }
local GOLD, GREEN, GRAY, BLUE = "ffd100", "40ff40", "9d9d9d", "60c0ff"
local AVAILABLE, TURN_IN = "Interface\\GossipFrame\\AvailableQuestIcon", "Interface\\GossipFrame\\ActiveQuestIcon"
local STAR = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"
local RACES = { Human = 1, Orc = 2, Dwarf = 4, NightElf = 8, Scourge = 16, Tauren = 32, Gnome = 64, Troll = 128, BloodElf = 512, Draenei = 1024 }
local CLASSES = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local ALLIANCE, HORDE = 1101, 690
-- Zone maps are half as wide again as they are tall.
local ASPECT = 1.5
local MIN_SPREAD, MAX_ERROR, MAX_SAMPLES = 0.12, 25, 20

-- Quest areas on the map: one color for each quest.
local AREA_COLORS = { { 0.25, 0.65, 1 }, { 1, 0.55, 0.1 }, { 0.75, 0.4, 1 }, { 0.2, 0.9, 0.75 }, { 1, 0.35, 0.55 }, { 1, 0.9, 0.2 }, { 0.5, 0.95, 0.3 }, { 0.95, 0.75, 0.6 } }
local FAINT, STRONG = 0.28, 0.5         -- how solid an area is, and when you point at it
local PLACE_RADIUS = 8                  -- circle for an objective that is one place
local MAX_STRIPS = 500

local db
local givers, byZone, byNPC, groups, after      -- filled the first time they are needed
local quests = {}
local done, log = {}, {}                        -- done[quest] = true, log[quest] = "active" or "ready"
local window, searchBox, titleText, pageText, zoneText, lineText, filterButton
local regionButtons, zoneRows, rows, lineRows = {}, {}, {}, {}
local region, zone, selected = 1, nil, nil
local zoneList, results, lines = {}, {}, {}
local zoneOffset, offset, lineOffset, filter = 0, 0, 0, 1
local lastZone
local refreshAt, queryAt
local pins, pinLayer = {}, nil
local areaLayer, areaTip, DrawAreas
local progress = {}                             -- progress[quest] = its objectives: { text, kind, finished }
local shapes, strips, drawnAreas = {}, {}, nil  -- what is shaded, the textures for it, and what it was drawn for
local onMap = {}                                -- map file -> the quest givers on it
local race, class = 0, 0
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffQuestFinder|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end
local function Has(mask, bit) return mask % (bit * 2) >= bit end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

local function Numbers(text)
    local list = {}
    for number in string.gmatch(text or "", "%-?%d+") do list[#list + 1] = tonumber(number) end
    return list
end

-- "zone, landmark, map, x, y, z"
local function Spot(text)
    local zoneNumber, spot, map, x, y, z = string.match(text .. ",", "^(%d+),(%d*),(%d+),(%-?%d+),(%-?%d+),(%-?%d*)")
    return { zone = tonumber(zoneNumber), spot = QuestFinderSpots[tonumber(spot)], map = tonumber(map), x = tonumber(x), y = tonumber(y), z = tonumber(z) }
end

local function Quest(id)
    local quest = quests[id]
    if quest or not QuestFinderQuests[id] then return quest end
    local f, n = {}, 0
    for field in string.gmatch(QuestFinderQuests[id] .. "~", "([^~]*)~") do
        n = n + 1
        if field ~= "" then f[n] = field end
    end
    quest = { id = id, name = f[1], level = tonumber(f[2]), low = tonumber(f[3]) or 0, races = tonumber(f[4]), classes = tonumber(f[5]), kind = f[6],
        repeats = f[7], before = Numbers(f[8]), group = tonumber(f[9]), starts = Numbers(f[10]), ends = Numbers(f[11]), packed = f[12],
        needs = f[13], event = f[14] }
    quests[id] = quest
    return quest
end

-- Objectives are unpacked only for quests you open, to save memory.
local function Goals(quest)
    if quest.goals then return quest.goals end
    quest.goals = {}
    for text in string.gmatch(quest.packed or "", "[^%^]+") do
        local goal
        for part in string.gmatch(text, "[^`]+") do
            if goal then goal[#goal + 1] = Spot(part) else goal = { text = part } end
        end
        table.insert(quest.goals, goal)
    end
    return quest.goals
end

-- By level, with quests that match your own level last.
local function Order(a, b)
    local x, y = a.level > 0 and a.level or 999, b.level > 0 and b.level or 999
    if x ~= y then return x < y end
    if a.name ~= b.name then return a.name < b.name end
    return a.id < b.id
end

local function Load()
    if givers then return end
    givers, byZone, byNPC, groups, after = {}, {}, {}, {}, {}
    for number, line in ipairs(QuestFinderGivers) do
        local kind, id, name, fixed, places = string.match(line .. "~", "^(%a)~(%d+)~([^~]*)~(%a?)~(.-)~?$")
        local giver = { kind = kind, id = tonumber(id), name = name, fixed = fixed == "f", spots = {}, starts = {}, ends = {} }
        for text in string.gmatch(places, "[^;]+") do giver.spots[#giver.spots + 1] = Spot(text) end
        givers[number] = giver
        if kind == "n" then byNPC[giver.id] = giver end
    end
    QuestFinderGivers = nil     -- the packed copy is no longer needed
    for i = 1, #QuestFinderZones do byZone[i] = {} end
    for id in pairs(QuestFinderQuests) do
        local quest, listed = Quest(id), {}
        for _, number in ipairs(quest.starts) do
            table.insert(givers[number].starts, quest)
            for _, spot in ipairs(givers[number].spots) do
                if not listed[spot.zone] then
                    listed[spot.zone] = true
                    table.insert(byZone[spot.zone], quest)
                end
            end
        end
        for _, number in ipairs(quest.ends) do table.insert(givers[number].ends, quest) end
        if quest.group and quest.group > 0 then
            groups[quest.group] = groups[quest.group] or {}
            table.insert(groups[quest.group], quest)
        end
        for _, number in ipairs(quest.before) do
            number = math.abs(number)
            after[number] = after[number] or {}
            table.insert(after[number], id)
        end
    end
    QuestFinderQuests = {}      -- everything is unpacked now
    for _, list in ipairs(byZone) do table.sort(list, Order) end
    for _, list in pairs(after) do table.sort(list) end
end

local function NPCID(unit)      -- see IDLens for the GUID layout
    local guid = UnitGUID(unit)
    if not guid or #guid ~= 18 then return nil end
    local kind = string.sub(guid, 5, 5)
    if kind ~= "3" and kind ~= "5" then return nil end
    return tonumber(string.sub(guid, 7, 12), 16)
end

---------------------------------------------------------------------------
-- What this character has done and can do
---------------------------------------------------------------------------

local function ReadLog()
    local old, lost = log, false
    log, progress = {}, {}
    for i = 1, GetNumQuestLogEntries() do
        local _, _, _, _, header, _, complete, _, id = GetQuestLogTitle(i)
        if not header and id then
            log[id] = complete == 1 and "ready" or "active"
            progress[id] = {}
            for j = 1, GetNumQuestLeaderBoards(i) do
                local text, kind, finished = GetQuestLogLeaderBoard(j, i)
                progress[id][j] = { text = text, kind = kind == "object" and "monster" or kind, finished = finished }
            end
        end
    end
    for id in pairs(old) do lost = lost or not log[id] end
    if lost then queryAt = GetTime() + 2 end    -- turned in or abandoned: ask the server which
end

-- True if one of the quests before this one is finished (or, when negative, in your log).
local function Unlocked(quest)
    if #quest.before == 0 then return true end
    for _, number in ipairs(quest.before) do
        if number > 0 and done[number] or number < 0 and log[-number] then return true end
    end
    return false
end

-- Whether your race and class can ever do it.
local function ForYou(quest)
    return (not quest.races or Has(quest.races, race)) and (not quest.classes or Has(quest.classes, class))
end

-- "done", "ready", "active", "available" or "later"
local function Status(quest)
    if log[quest.id] then return log[quest.id] end
    if done[quest.id] and not quest.repeats then return "done" end
    if not ForYou(quest) or UnitLevel("player") < quest.low or quest.event or not Unlocked(quest) then return "later" end
    for _, other in ipairs(quest.group and groups[quest.group] or {}) do
        if other ~= quest and (log[other.id] or done[other.id] and not other.repeats) then return "later" end
    end
    return "available"
end

local function TooEasy(quest)
    return quest.level > 0 and quest.level < UnitLevel("player") - GetQuestGreenRange()
end

---------------------------------------------------------------------------
-- Map edges: from a file, or learned from quest givers you talk to
---------------------------------------------------------------------------

local function Edges(file)
    if not file then return nil end
    local rare = rawget(_G, "RareFinderMaps")
    return QuestFinderMaps[file] or rare and rare[file] or db.maps[file]
end

-- A spot's position on a zone map, from 0 to 1, or nil if it is not on it.
local function OnMap(edges, spot)
    if not edges or edges[1] ~= spot.map then return nil end
    local x = (edges[2] - spot.y) / (edges[2] - edges[3])
    local y = (edges[4] - spot.x) / (edges[4] - edges[5])
    if x >= 0 and x <= 1 and y >= 0 and y <= 1 then return x, y end
end

-- Least-squares fit of a map's width and corner to the places in samples:
--   world y = left - width * map x,   world x = top - width / 1.5 * map y
local function Fit(samples)
    local n, mx, my, wx, wy, spread = 0, 0, 0, 0, 0, 0
    for _, s in pairs(samples) do
        n, mx, my, wx, wy = n + 1, mx + s[1], my + s[2], wx + s[3], wy + s[4]
        for _, t in pairs(samples) do spread = math.max(spread, math.abs(s[1] - t[1]), math.abs(s[2] - t[2])) end
    end
    if n < 2 or spread < MIN_SPREAD then return nil end
    mx, my, wx, wy = mx / n, my / n, wx / n, wy / n
    local top, bottom, map = 0, 0, nil
    for _, s in pairs(samples) do
        local dx, dy = s[1] - mx, s[2] - my
        top = top - dx * (s[4] - wy) - dy / ASPECT * (s[3] - wx)
        bottom = bottom + dx * dx + dy * dy / (ASPECT * ASPECT)
        map = s[5]
    end
    local width = top / bottom
    local left, up = wy + width * mx, wx + width / ASPECT * my
    if width <= 0 then return nil end
    for _, s in pairs(samples) do
        if s[5] ~= map or math.abs(left - width * s[1] - s[4]) > MAX_ERROR or math.abs(up - width / ASPECT * s[2] - s[3]) > MAX_ERROR then return nil end
    end
    return { map, left, left - width, up, up - width / ASPECT }
end

-- You stand next to a quest giver whose world position is known: remember both.
local function Learn()
    local id = NPCID("npc")
    if not id or WorldMapFrame:IsShown() then return end
    Load()
    local giver = byNPC[id]
    if not giver or not giver.fixed then return end
    SetMapToCurrentZone()
    local file = GetMapInfo()
    local x, y = GetPlayerMapPosition("player")
    if not file or not x or (x == 0 and y == 0) or GetCurrentMapZone() == 0 or GetCurrentMapDungeonLevel() > 0 then return end
    if QuestFinderMaps[file] then return end
    local samples = db.samples[file] or {}
    db.samples[file] = samples
    local count, spot = 0, giver.spots[1]
    for _ in pairs(samples) do count = count + 1 end
    if not samples[id] and count >= MAX_SAMPLES then return end
    samples[id] = { x, y, spot.x, spot.y, spot.map }
    local edges = Fit(samples)
    if edges then
        if not db.maps[file] then Print("learned this zone's map. Quest marks now show on your world map here.") end
        db.maps[file] = edges
        onMap[file] = nil
    end
end

---------------------------------------------------------------------------
-- Map pins
---------------------------------------------------------------------------

local function Title(quest)
    return "[" .. (quest.level > 0 and quest.level or "any") .. "] " .. quest.name
end

local function GetPin(i)
    local pin = pins[i]
    if not pin then
        pin = CreateFrame("Button", nil, pinLayer)
        pin:SetWidth(PIN_SIZE)
        pin:SetHeight(PIN_SIZE)
        pin.icon = pin:CreateTexture(nil, "OVERLAY")
        pin.icon:SetAllPoints(pin)
        pin:SetScript("OnEnter", function(self)
            WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT")
            WorldMapTooltip:SetText(self.title, 1, 0.82, 0)
            for _, text in ipairs(self.lines) do WorldMapTooltip:AddLine(text, 1, 1, 1) end
            WorldMapTooltip:Show()
        end)
        pin:SetScript("OnLeave", function() WorldMapTooltip:Hide() end)
        pins[i] = pin
    end
    return pin
end

local function DrawPins()
    local count = 0
    local file = GetMapInfo()
    local edges = db.pins and GetCurrentMapZone() > 0 and Edges(file)
    local function Add(x, y, texture, title, text)
        count = count + 1
        local pin = GetPin(count)
        pin.title, pin.lines = title, text
        pin.icon:SetTexture(texture)
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", pinLayer, "TOPLEFT", x * WorldMapDetailFrame:GetWidth(), -y * WorldMapDetailFrame:GetHeight())
        pin:SetFrameLevel(pinLayer:GetFrameLevel() + (texture == AVAILABLE and 1 or 2))
        pin:Show()
    end
    if edges then
        Load()
        local here = onMap[file]
        if not here then
            here = {}
            for _, giver in ipairs(givers) do
                for _, spot in ipairs(giver.spots) do
                    local x, y = OnMap(edges, spot)
                    if x then here[#here + 1] = { giver, x, y } end
                end
            end
            onMap[file] = here
        end
        for _, entry in ipairs(here) do
            local giver, open, ready = entry[1], {}, {}
            for _, quest in ipairs(giver.starts) do
                if quest == selected or Status(quest) == "available" and (db.low or not TooEasy(quest)) then open[#open + 1] = Title(quest) end
            end
            for _, quest in ipairs(giver.ends) do
                if quest == selected or log[quest.id] == "ready" then ready[#ready + 1] = "Turn in: " .. Title(quest) end
            end
            if #ready > 0 then
                for _, text in ipairs(open) do ready[#ready + 1] = text end
                Add(entry[2], entry[3], TURN_IN, giver.name, ready)
            elseif #open > 0 then
                Add(entry[2], entry[3], AVAILABLE, giver.name, open)
            end
        end
        for _, goal in ipairs(selected and Goals(selected) or {}) do
            for _, spot in ipairs(goal) do
                local x, y = OnMap(edges, spot)
                if x then Add(x, y, STAR, goal.text, { selected.name }) end
            end
        end
    end
    for i = count + 1, #pins do pins[i]:Hide() end
    DrawAreas()
end

---------------------------------------------------------------------------
-- Quest areas
---------------------------------------------------------------------------

-- The line of your quest log that an area belongs to. "m2" is the second thing to kill
-- or use, "i1" the first item to collect and "e" an event. Others belong to no line.
local function Objective(id, code)
    local kind, number = string.match(code, "^(%a)(%d*)$")
    kind, number = kind == "m" and "monster" or kind == "i" and "item" or kind == "e" and "event", tonumber(number) or 1
    for _, line in ipairs(progress[id] or {}) do
        if line.kind == kind then
            number = number - 1
            if number == 0 then return line end
        end
    end
end

-- Adds a quest's unfinished areas on this map to the list.
local function AddAreas(list, id, file)
    if not UI.areas[id] or log[id] == "ready" then return end
    local seen = {}
    for name, code, corners in string.gmatch(UI.areas[id], "(%w+);(%w+);([%d:,]+)") do
        local line = name == file and Objective(id, code)
        if name == file and not (line and line.finished) then
            local shape = seen[corners]
            if not shape then       -- two objectives in the same place are one area
                shape = { id = id, lines = {} }
                for x, y in string.gmatch(corners, "(%d+):(%d+)") do shape[#shape + 1] = { tonumber(x) / 1000, tonumber(y) / 1000 } end
                seen[corners] = shape
                list[#list + 1] = shape
            end
            if line then shape.lines[#shape.lines + 1] = line end
        end
    end
end

-- Left and right end of a shape at a height.
local function Across(shape, y)
    local low, high
    for i = 1, #shape do
        local a, b = shape[i], shape[i % #shape + 1]
        if a[2] ~= b[2] and y >= math.min(a[2], b[2]) and y <= math.max(a[2], b[2]) then
            local x = a[1] + (b[1] - a[1]) * (y - a[2]) / (b[2] - a[2])
            low, high = math.min(low or x, x), math.max(high or x, x)
        end
    end
    return low, high
end

local function Paint()
    local width, height = WorldMapDetailFrame:GetWidth(), WorldMapDetailFrame:GetHeight()
    local total, used = 0, 0
    for _, shape in ipairs(shapes) do
        if #shape == 1 then         -- one place: a circle around it
            local x, y = shape[1][1] * width, shape[1][2] * height
            for i = 1, 16 do shape[i] = { x + PLACE_RADIUS * math.cos(i * math.pi / 8), y + PLACE_RADIUS * math.sin(i * math.pi / 8) } end
        else
            for _, corner in ipairs(shape) do corner[1], corner[2] = corner[1] * width, corner[2] * height end
        end
        shape.top, shape.bottom = height * 2, -height
        for _, corner in ipairs(shape) do shape.top, shape.bottom = math.min(shape.top, corner[2]), math.max(shape.bottom, corner[2]) end
        total = total + shape.bottom - shape.top
    end
    local function Bar(shape, left, top, wide, high, edge)
        used = used + 1
        local bar = strips[used]
        if not bar then
            bar = areaLayer:CreateTexture(nil, "ARTWORK")
            strips[used] = bar
        end
        local color = shape.color
        bar.id, bar.edge = shape.id, edge
        bar:SetTexture(color[1], color[2], color[3], 1)
        bar:SetAlpha(edge and 0.9 or FAINT)
        bar:SetWidth(math.max(wide, 0.5))
        bar:SetHeight(high)
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", areaLayer, "TOPLEFT", left, -top)
        bar:Show()
    end
    -- This client cannot fill a shape, so it is made of thin bars, with a short piece of outline at each end.
    local step = math.max(2, total / MAX_STRIPS)
    for _, shape in ipairs(shapes) do
        local count = math.max(1, math.ceil((shape.bottom - shape.top) / step))
        local high = (shape.bottom - shape.top) / count
        local left, right = Across(shape, shape.top)
        Bar(shape, left, shape.top - 0.75, right - left, 1.5, true)
        for i = 1, count do
            local top = shape.top + (i - 1) * high
            local middleLeft, middleRight = Across(shape, top + high / 2)
            local nextLeft, nextRight = Across(shape, math.min(top + high, shape.bottom))
            Bar(shape, middleLeft, top, middleRight - middleLeft, high)
            Bar(shape, math.min(left, nextLeft) - 0.75, top, math.abs(left - nextLeft) + 1.5, high, true)
            Bar(shape, math.min(right, nextRight) - 0.75, top, math.abs(right - nextRight) + 1.5, high, true)
            left, right = nextLeft, nextRight
        end
        Bar(shape, left, shape.bottom - 0.75, right - left, 1.5, true)
    end
    for i = used + 1, #strips do strips[i]:Hide() end
end

function DrawAreas()
    local file = db.areas and GetCurrentMapZone() > 0 and GetCurrentMapDungeonLevel() == 0 and GetMapInfo()
    local list, ids = {}, {}
    if file then
        for id in pairs(log) do ids[#ids + 1] = id end
        if selected and not log[selected.id] then ids[#ids + 1] = selected.id end
        table.sort(ids)
        for _, id in ipairs(ids) do AddAreas(list, id, file) end
    end
    -- The map tells about changes many times a second, so paint only if something is different.
    local key, colors = tostring(file), {}
    local number = 0
    for _, shape in ipairs(list) do
        if not colors[shape.id] then
            colors[shape.id] = AREA_COLORS[number % #AREA_COLORS + 1]
            number = number + 1
        end
        shape.color = colors[shape.id]
        key = key .. ";" .. shape.id .. ":" .. shape[1][1] .. ":" .. shape[1][2] .. ":" .. #shape
    end
    if key == drawnAreas then
        for i, shape in ipairs(shapes) do shape.lines = list[i].lines end      -- the numbers can have changed
        return
    end
    drawnAreas, shapes = key, list
    areaLayer.hovered = nil
    Paint()
end

local function PointAtArea()
    local left, top = WorldMapDetailFrame:GetLeft(), WorldMapDetailFrame:GetTop()
    local found, first = {}, nil
    if left and #shapes > 0 and not WorldMapTooltip:IsShown() then
        local scale, cx, cy = WorldMapDetailFrame:GetEffectiveScale(), GetCursorPosition()
        local x, y = cx / scale - left, top - cy / scale
        for _, shape in ipairs(shapes) do
            local low, high = Across(shape, y)
            if low and x >= low and x <= high then
                found[shape.id] = found[shape.id] or {}
                first = first or shape.id
                for _, line in ipairs(shape.lines) do found[shape.id][line] = true end
            end
        end
        if first then
            local rows = {}
            for _, shape in ipairs(shapes) do
                local lines = found[shape.id]
                if lines and not lines.named then
                    lines.named = true
                    local c = shape.color
                    rows[#rows + 1] = Color(string.format("%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255), Quest(shape.id) and Title(Quest(shape.id)) or "Quest " .. shape.id)
                    if not log[shape.id] then rows[#rows + 1] = Color(GRAY, "  not in your quest log") end
                    for _, line in ipairs(progress[shape.id] or {}) do
                        if lines[line] and line.text then rows[#rows + 1] = "  " .. line.text end
                    end
                end
            end
            local wide = 0
            for i = 1, math.max(#rows, #areaTip.lines) do
                if not areaTip.lines[i] then
                    areaTip.lines[i] = UI.Label(areaTip)
                    areaTip.lines[i]:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 13)
                end
                areaTip.lines[i]:SetText(rows[i] or "")
                if rows[i] then wide = math.max(wide, areaTip.lines[i]:GetStringWidth()) end
            end
            areaTip:SetWidth(wide + 16)
            areaTip:SetHeight(14 + #rows * 13)
            -- MapLayers puts its names on one side of the mouse, so these go on the other.
            local across, down = x / WorldMapDetailFrame:GetWidth(), y / WorldMapDetailFrame:GetHeight()
            local onRight = across > 0.6 or across < 0.25
            local below = down < 0.6
            if across < 0.25 then below = not below end
            areaTip:ClearAllPoints()
            areaTip:SetPoint((below and "TOP" or "BOTTOM") .. (onRight and "LEFT" or "RIGHT"), areaLayer, "TOPLEFT", x + (onRight and 14 or -10), -y + (below and -8 or 8))
        end
    end
    SetShown(areaTip, first)
    local key = ""
    for _, shape in ipairs(shapes) do
        if found[shape.id] then key = key .. shape.id .. "," end
    end
    if key ~= areaLayer.hovered then
        areaLayer.hovered = key
        for _, bar in ipairs(strips) do
            if bar:IsShown() and not bar.edge then bar:SetAlpha(found[bar.id] and STRONG or FAINT) end
        end
    end
end

local function ShowOnMap(spot)
    ShowUIPanel(WorldMapFrame)
    local name = QuestFinderZones[spot.zone][1]
    for continent = 1, select("#", GetMapContinents()) do
        for number = 1, select("#", GetMapZones(continent)) do
            if select(number, GetMapZones(continent)) == name then
                SetMapZoom(continent, number)
                DrawPins()
                if not Edges(GetMapInfo()) then
                    Print("marks for " .. name .. " appear after you have talked to a few quest givers there.")
                end
                return
            end
        end
    end
    Print("there is no world map for " .. name .. ".")
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local Label, MakeButton, Mark = UI.Label, UI.Button, UI.Mark

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function Passes(quest)
    if filter == 1 then return true end
    local status = Status(quest)
    if filter == 2 then return status ~= "done" and status ~= "later" end
    return status ~= "done" and ForYou(quest)
end

local function Collect()
    wipe(results)
    local text = string.lower(Trim(searchBox:GetText()))
    if text == "" then
        for _, quest in ipairs(byZone[zone]) do
            if Passes(quest) then results[#results + 1] = quest end
        end
        return QuestFinderZones[zone][1]
    end
    local id = tonumber(text)
    for number, quest in pairs(quests) do
        local match = number == id or string.find(string.lower(quest.name), text, 1, true)
        for _, giver in ipairs(match and {} or quest.starts) do
            match = match or string.find(string.lower(givers[giver].name), text, 1, true)
        end
        if match and Passes(quest) then results[#results + 1] = quest end
    end
    table.sort(results, Order)
    return "Search results"
end

local MARKS = { available = Color(GOLD, "! "), ready = Color(GOLD, "? "), active = Color(GRAY, "? "), done = "", later = "" }

local function QuestText(quest)
    local status = Status(quest)
    local color = status == "done" and GRAY or not ForYou(quest) and "806060"
    if not color then
        local c = GetQuestDifficultyColor(quest.level > 0 and quest.level or UnitLevel("player"))
        color = string.format("%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
    end
    return MARKS[status] .. Color(color, Title(quest)) .. (status == "done" and Color(GREEN, "  done") or "")
end

-- Zone maps overlap, so a position can be on two of them. The map file's name tells
-- which one belongs to the zone. A few files are misspelled by the game.
local FILE_NAMES = { Hilsbrad = "HillsbradFoothills", Aszhara = "Azshara", Ogrimmar = "Orgrimmar", Darnassis = "Darnassus", Sunwell = "IsleofQuelDanas" }
local function FileFits(file, zoneName)
    local short = string.lower((string.gsub(zoneName, "[^%a]", "")))
    file = string.lower(FILE_NAMES[file] or file)
    return string.find(short, file, 1, true) or string.find(file, short, 1, true)
end

local function PlaceText(spot)
    local x, y
    for _, source in ipairs({ QuestFinderMaps, rawget(_G, "RareFinderMaps") or {}, db.maps }) do
        for file, edges in pairs(source) do
            if not x and FileFits(file, QuestFinderZones[spot.zone][1]) then x, y = OnMap(edges, spot) end
        end
    end
    return QuestFinderZones[spot.zone][1] .. (spot.spot and ", near " .. spot.spot or "")
        .. (x and string.format("  %.0f, %.0f", x * 100, y * 100) or "")
end

local function Side(quest)
    if not quest.races then return "Both sides" end
    local alliance, horde = false, false
    for name, bit in pairs(RACES) do
        if Has(quest.races, bit) then
            if Has(ALLIANCE, bit) then alliance = true else horde = true end
        end
    end
    return alliance and horde and "Certain races" or alliance and "Alliance" or "Horde"
end

local function BuildLines()
    wipe(lines)
    local function Add(text, spot, quest) lines[#lines + 1] = { text = text, spot = spot, quest = quest } end
    local quest = selected
    if not quest then
        Add("Pick a quest.")
        Add(Color(GRAY, "Click a place to see it on the map."))
        Add(Color(GRAY, "Click a quest name on this side to open it."))
        Add("")
        Add(Color(GOLD, "!") .. "  you can start it now")
        Add(Color(GOLD, "?") .. "  ready to turn in")
        Add(Color(GRAY, "?") .. "  in your quest log")
        Add(Color("806060", "Dull red") .. "  not for your race or class")
        return
    end
    Add(QuestText(quest))
    Add("Needs level " .. quest.low .. ", " .. Side(quest) .. (quest.classes and ", certain classes" or "")
        .. (quest.kind and ", " .. quest.kind or "") .. (quest.repeats and ", " .. quest.repeats or ""))
    if quest.needs then Add(Color(BLUE, "Also needs " .. quest.needs)) end
    if quest.event then Add(Color(BLUE, "Only during " .. quest.event)) end
    local function Givers(title, list)
        Add(Color(GOLD, title))
        if #list == 0 then Add("  Not in the database") end
        for _, number in ipairs(list) do
            local giver = givers[number]
            Add("  " .. (giver.kind == "i" and "Item: " or "") .. giver.name)
            for _, spot in ipairs(giver.spots) do Add("      " .. Color(BLUE, PlaceText(spot)), spot) end
            if #giver.spots == 0 and giver.kind ~= "i" then Add("      " .. Color(GRAY, "no fixed place")) end
        end
    end
    Givers("Starts with", quest.starts)
    if #Goals(quest) > 0 then Add(Color(GOLD, "What to do")) end
    for _, goal in ipairs(Goals(quest)) do
        Add("  " .. goal.text)
        for _, spot in ipairs(goal) do Add("      " .. Color(BLUE, PlaceText(spot)), spot) end
    end
    Givers("Turn in to", quest.ends)
    if #quest.before > 0 then
        Add(Color(GOLD, #quest.before > 1 and "First do one of" or "First do"))
        for _, number in ipairs(quest.before) do
            local other = Quest(math.abs(number))
            if other then Add("  " .. QuestText(other), nil, other) end
        end
    end
    if after[quest.id] then
        Add(Color(GOLD, "Leads to"))
        for _, number in ipairs(after[quest.id]) do
            local other = Quest(number)
            if other then Add("  " .. QuestText(other), nil, other) end
        end
    end
end

local function DrawLines()
    if lineOffset > #lines - LINES then lineOffset = math.max(0, #lines - LINES) end
    for i, row in ipairs(lineRows) do
        local line = lines[lineOffset + i]
        row.line = line
        if line then
            row.label:SetText(line.text)
            row.bg:SetAlpha((line.spot or line.quest) and 1 or 0)
        end
        SetShown(row, line)
    end
    lineText:SetText(#lines > LINES and string.format("%d-%d of %d  (scroll)", lineOffset + 1, math.min(lineOffset + LINES, #lines), #lines) or "")
end

local function Refresh()
    Load()
    if not zone then
        zone = 1
        for i, entry in ipairs(QuestFinderZones) do
            if entry[1] == "Elwynn Forest" then zone = i end
        end
        region = QuestFinderZones[zone][2]
    end
    titleText:SetText(Collect())
    if offset >= #results then offset = 0 end
    for i, button in ipairs(regionButtons) do Mark(button, i == region) end
    wipe(zoneList)
    for number, entry in ipairs(QuestFinderZones) do
        if entry[2] == region and #byZone[number] > 0 then zoneList[#zoneList + 1] = number end
    end
    table.sort(zoneList, function(a, b) return QuestFinderZones[a][1] < QuestFinderZones[b][1] end)
    for i, row in ipairs(zoneRows) do
        local number = zoneList[zoneOffset + i]
        row.zone = number
        if number then
            row.label:SetText(QuestFinderZones[number][1] .. Color(GRAY, "  " .. #byZone[number]))
            Mark(row, number == zone)
        end
        SetShown(row, number)
    end
    zoneText:SetText(#zoneList > LIST_ROWS and "Scroll for more" or "")
    for i, row in ipairs(rows) do
        local quest = results[offset + i]
        row.quest = quest
        if quest then
            row.label:SetText(QuestText(quest))
            Mark(row, quest == selected)
        end
        SetShown(row, quest)
    end
    pageText:SetText(#results == 0 and "Nothing to show" .. (filter > 1 and " with this filter" or "")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    filterButton.label:SetText("Show: " .. FILTERS[filter])
    BuildLines()
    DrawLines()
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
    zone, region, offset, zoneOffset = number, QuestFinderZones[number][2], 0, 0
    Refresh()
end

local function Select(quest)
    selected, lineOffset = quest, 0
    Refresh()
    if WorldMapFrame:IsShown() then DrawPins() end
end

local function Follow()
    local frame = rawget(_G, "QuestLogFrame")      -- with the quest log open, show the quest picked there
    if frame and frame:IsShown() then
        local index = GetQuestLogSelection()
        local id = index and index > 0 and select(9, GetQuestLogTitle(index))
        if id and Quest(id) then selected, lineOffset = Quest(id), 0 end
    end
    local name = GetRealZoneText()
    if name == lastZone then return end
    lastZone = name
    for number, entry in ipairs(QuestFinderZones) do
        if entry[1] == name and #byZone[number] > 0 then
            zone, region, offset, zoneOffset = number, entry[2], 0, 0
            searchBox:SetText("")
        end
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = CreateFrame("Frame", "QuestFinderWindow", UIParent)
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
    UI.Panel(window, 16 + ZONES, TOP, LIST, ROWS * ROW_HEIGHT)
    UI.Panel(window, 26 + ZONES + LIST, -37, DETAIL, LINES * LINE_HEIGHT, true)
    tinsert(UISpecialFrames, "QuestFinderWindow")  -- Escape closes it

    searchBox = UI.EditBox(window, "QuestFinderSearch")
    searchBox:SetWidth(200)
    searchBox:SetHeight(20)
    searchBox:SetAutoFocus(false)
    searchBox:SetPoint("TOPRIGHT", -34, -6)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function() offset, refreshAt = 0, GetTime() + 0.25 end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -10, 0)
    searchLabel:SetText("Quest, giver or ID")

    for i, name in ipairs(REGIONS) do
        local button = MakeButton(window, 56, 16, name, function()
            for number, entry in ipairs(QuestFinderZones) do
                if entry[2] == i and #byZone[number] > 0 then
                    OpenZone(number)
                    break
                end
            end
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) % 3 * 58, -35 - math.floor((i - 1) / 3) * 18)
        regionButtons[i] = button
    end
    for i = 1, LIST_ROWS do
        local row = MakeButton(window, ZONES, LIST_HEIGHT - 1, "", function(self)
            local keep = zoneOffset
            OpenZone(self.zone)
            zoneOffset = keep
            Refresh()
        end, "LEFT")
        row:SetPoint("TOPLEFT", 8, TOP - 18 - (i - 1) * LIST_HEIGHT)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            zoneOffset = math.max(0, math.min(zoneOffset - delta * 5, #zoneList - LIST_ROWS))
            Refresh()
        end)
        zoneRows[i] = row
    end
    zoneText = Label(window, "GameFontDisableSmall")
    zoneText:SetPoint("BOTTOMLEFT", 12, 14)

    local left = 8 + ZONES + 8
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
        local row = MakeButton(window, LIST, ROW_HEIGHT - 1, "", function(self) Select(self.quest) end, "LEFT")
        row:SetPoint("TOPLEFT", left, TOP - (i - 1) * ROW_HEIGHT)
        rows[i] = row
    end
    local previous = UI.PageButton(window, "Prev", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 10)
    local following = UI.PageButton(window, "Next", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)

    left = left + LIST + 10
    for i = 1, LINES do
        local row = MakeButton(window, DETAIL, LINE_HEIGHT - 1, "", function(self, mouse)
            local line = self.line
            if line.quest then
                Select(line.quest)
            elseif line.spot and mouse == "RightButton" and line.spot.z then
                -- Only typed into the chat box; nothing is sent until you press Enter.
                ChatFrame_OpenChat(string.format(".go xyz %d %d %d %d", line.spot.x, line.spot.y, line.spot.z + 1, line.spot.map))
            elseif line.spot then
                ShowOnMap(line.spot)
            end
        end, "LEFT")
        row:SetPoint("TOPLEFT", left, -37 - (i - 1) * LINE_HEIGHT)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            lineOffset = math.max(0, math.min(lineOffset - delta * 5, #lines - LINES))
            DrawLines()
        end)
        lineRows[i] = row
    end
    lineText = Label(window, "GameFontDisableSmall")
    lineText:SetPoint("BOTTOMLEFT", left, 16)
    window:Hide()
end

local function CreatePinLayer()
    pinLayer = CreateFrame("Frame", "QuestFinderPins", WorldMapDetailFrame)
    pinLayer:SetAllPoints(WorldMapDetailFrame)
    pinLayer:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 1)
    -- Areas lie on the map art, under everybody's marks.
    areaLayer = CreateFrame("Frame", "QuestFinderAreaLayer", WorldMapDetailFrame)
    areaLayer:SetAllPoints(WorldMapDetailFrame)
    areaLayer:SetFrameLevel(WorldMapDetailFrame:GetFrameLevel() + 1)
    areaTip = CreateFrame("Frame", nil, areaLayer)
    areaTip.lines = {}
    areaTip:SetFrameLevel(pinLayer:GetFrameLevel() + 20)
    areaTip:SetBackdrop(UI.INSET)
    areaTip:SetBackdropColor(0.03, 0.03, 0.03, 0.88)
    areaTip:SetBackdropBorderColor(0.6, 0.55, 0.48)
    areaTip:Hide()
    local since = 0
    areaLayer:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since < 0.05 then return end
        since = 0
        PointAtArea()
    end)
    WorldMapFrame:HookScript("OnShow", DrawPins)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local TALKING = { GOSSIP_SHOW = true, QUEST_GREETING = true, QUEST_DETAIL = true, QUEST_PROGRESS = true, QUEST_COMPLETE = true }

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(QuestFinderDB) ~= "table" then QuestFinderDB = {} end
        db = QuestFinderDB
        if db.pins == nil then db.pins = true end
        if db.areas == nil then db.areas = true end
        db.samples, db.maps = db.samples or {}, db.maps or {}
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        local _, raceName = UnitRace("player")
        local _, className = UnitClass("player")
        race, class = RACES[raceName] or 1, CLASSES[className] or 1
        CreateWindow()
        UI.Options(ADDON, "Where every quest starts, what it needs and where it ends.", "/quests", db, { { "Show quest marks on the world map", "pins", "pins" }, { "Also mark low-level quests", "low", "low" }, { "Shade where to do the quests in your log", "areas", "areas" } })
        CreatePinLayer()
        ReadLog()
        queryAt = GetTime() + 3
        for other in pairs(TALKING) do core:RegisterEvent(other) end
        for _, other in ipairs({ "QUEST_LOG_UPDATE", "QUEST_QUERY_COMPLETE", "WORLD_MAP_UPDATE", "PLAYER_LEVEL_UP" }) do core:RegisterEvent(other) end
        core:SetScript("OnUpdate", function()
            local now = GetTime()
            if queryAt and now >= queryAt then
                queryAt = nil
                QueryQuestsCompleted()
            end
            if refreshAt and now >= refreshAt then
                refreshAt = nil
                if window:IsShown() then Refresh() end
                if WorldMapFrame:IsShown() then DrawPins() end
            end
        end)
    elseif TALKING[event] then
        Learn()
    elseif event == "WORLD_MAP_UPDATE" then
        if WorldMapFrame:IsShown() then DrawPins() end
    elseif event == "QUEST_QUERY_COMPLETE" then
        local list = {}
        done = GetQuestsCompleted(list) or list
        refreshAt = GetTime()
    else
        if event == "QUEST_LOG_UPDATE" then ReadLog() end
        refreshAt = refreshAt or GetTime() + 0.3
    end
end)

SLASH_QUESTFINDER1 = "/quests"
SlashCmdList["QUESTFINDER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    local id = tonumber(string.match(msg, "quest:(%d+)"))
    if command == "pins" or command == "low" or command == "areas" then
        db[command] = not db[command]
        Print((command == "pins" and "map marks " or command == "areas" and "quest areas " or "marks for low-level quests ") .. (db[command] and "on." or "off."))
        if WorldMapFrame:IsShown() then DrawPins() end
    elseif command == "forget" then
        wipe(db.samples)
        wipe(db.maps)
        wipe(onMap)
        Print("learned maps cleared.")
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        Load()
        if id and not Quest(id) then
            Print("that quest is not in the list.")
            return
        end
        filter, offset = 1, 0
        if id then selected, lineOffset = Quest(id), 0 end
        searchBox:SetText(id and Quest(id).name or msg)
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
