-- DungeonPin: a movable instance map with your position, for 3.3.5a.
--
-- Exact mode:     the client has a map for the instance and reports positions.
-- Estimated mode: the client has neither, so the path you walk is integrated
--                 from speed and facing and drawn as a trail from the entrance.
-- Atlas mode:     estimated mode drawn on a map from the Atlas addon, if that is
--                 installed. Atlas maps have no coordinates, so the player lines
--                 the pin up by right-clicking their position at two spots.
--
-- With the mod-dungeon-pin module on an AzerothCore server, estimated and Atlas
-- modes use exact coordinates from the server instead.

local ADDON = "DungeonPin"
local MAP_W, MAP_H = 1002, 668        -- visible part of the 1024x768 map art
local TILE, COLUMNS, ROWS = 256, 4, 3
local CELL = 4                        -- trail cell size, yards
local ARROW = "Interface\\Minimap\\MinimapArrow"

local DEFAULTS = { width = 420, alpha = 0.9, auto = true, atlas = true, range = 80, x = 300, y = 60 }

local db
local window, canvas, title, status, pin, entrance
local tiles, crumbs, mates = {}, {}, {}
local inside = false
local instanceName
local mapped = false                  -- the client has a map for this instance
local home                            -- identifies the player's own map and floor
local drawnMap
local pos = { x = 0, y = 0, z = 0 }   -- yards: x east, y north, z up
local cells, cellList = {}, {}
local held = {}                       -- movement keys currently down
local MIN_CALIBRATION = 20            -- yards to walk between the two clicks
local atlasImage
local atlasKey                        -- Atlas map on display, nil when not in use
local atlasChoices = {}
local fit                             -- pin placement: { ax, ay, bx, by }
local firstClick
local PREFIX = "DPIN"
local SERVER_TIMEOUT = 3              -- seconds without data before estimating again
local HELLO_INTERVAL = 30             -- how often to ask a silent server
local FLOOR_HEIGHT = 6                -- yards; separates overlapping floors
local MAX_SAVED = 20000               -- trail cells kept per instance
local world = false                   -- pos holds real world coordinates
local serverTime                      -- when the server last sent a position
local start = { x = 0, y = 0 }        -- where the player came in
local walked                          -- saved trail of this instance, if known
local walkedCount = 0
local friends = {}                    -- group members reported by the server
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffDungeonPin|r: " .. msg)
end

---------------------------------------------------------------------------
-- Estimated position
---------------------------------------------------------------------------

local function Hold(key, value) return function() held[key] = value end end

local function HookMovement()
    local pairsToHook = {
        MoveForward = "forward", MoveBackward = "back",
        StrafeLeft = "left", StrafeRight = "right",
        TurnLeft = "turnLeft", TurnRight = "turnRight",
        MoveAndSteer = "steer", CameraOrSelectOrMove = "mouse1", TurnOrAction = "mouse2",
    }
    for name, key in pairs(pairsToHook) do
        hooksecurefunc(name .. "Start", Hold(key, true))
        hooksecurefunc(name .. "Stop", Hold(key, nil))
    end
    hooksecurefunc("ToggleAutoRun", function() held.auto = not held.auto or nil end)
    hooksecurefunc("MoveForwardStart", Hold("auto", nil))
    hooksecurefunc("MoveBackwardStart", Hold("auto", nil))
end

-- Direction of travel in radians, counter-clockwise from north.
local function Heading()
    local ahead, side = 0, 0
    if held.forward or held.steer or held.auto or (held.mouse1 and held.mouse2) then ahead = 1 end
    if held.back then ahead = ahead - 1 end
    -- Turn keys strafe while the right mouse button steers.
    if held.right or (held.mouse2 and held.turnRight) then side = side + 1 end
    if held.left or (held.mouse2 and held.turnLeft) then side = side - 1 end
    if ahead == 0 and side == 0 then ahead = 1 end
    return GetPlayerFacing() - math.atan2(side, ahead)
end

local function VisitCell()
    local cx, cy = math.floor(pos.x / CELL + 0.5), math.floor(pos.y / CELL + 0.5)
    local cz = math.floor(pos.z / FLOOR_HEIGHT + 0.5)
    local key = cx .. ":" .. cy .. ":" .. cz
    if not cells[key] then
        cells[key] = true
        cellList[#cellList + 1] = { cx * CELL, cy * CELL, cz * FLOOR_HEIGHT }
        if walked and walkedCount < MAX_SAVED then
            walked[key] = true
            walkedCount = walkedCount + 1
        end
    end
end

local function ResetTrail()
    wipe(cells)
    wipe(cellList)
    walked, walkedCount = nil, 0
    world, serverTime = false, nil
    pos.x, pos.y, pos.z = 0, 0, 0
    start.x, start.y = 0, 0
    VisitCell()
end

local function Integrate(elapsed)
    local speed = GetUnitSpeed("player")
    if not speed or speed <= 0 then return end
    -- A long frame is a loading hitch; do not leap across the map.
    local distance = speed * math.min(elapsed, 0.25)
    local heading = Heading()
    pos.x = pos.x - math.sin(heading) * distance
    pos.y = pos.y + math.cos(heading) * distance
    VisitCell()
end

---------------------------------------------------------------------------
-- Server position (mod-dungeon-pin)
---------------------------------------------------------------------------

local function ServerLive()
    return serverTime ~= nil and GetTime() - serverTime < SERVER_TIMEOUT
end

-- The message goes to the player's own name; the module intercepts it. Without
-- the module it simply comes back and is ignored.
local function Ask(command)
    SendAddonMessage(PREFIX, command, "WHISPER", UnitName("player"))
end

-- Switches from "yards from the entrance" to world coordinates.
local function EnterWorldFrame(mapID)
    ResetTrail()
    world = true
    db.walked[mapID] = db.walked[mapID] or {}
    walked = db.walked[mapID]
    for key in pairs(walked) do
        local cx, cy, cz = string.match(key, "^(%-?%d+):(%-?%d+):(%-?%d+)$")
        if cx then
            cells[key] = true
            cellList[#cellList + 1] = { cx * CELL, cy * CELL, cz * FLOOR_HEIGHT }
            walkedCount = walkedCount + 1
        end
    end
end

---------------------------------------------------------------------------
-- Exact position
---------------------------------------------------------------------------

local function ShownMap()
    return (GetMapInfo() or "?") .. ":" .. (GetCurrentMapDungeonLevel() or 0)
end

local function SyncMap()
    if WorldMapFrame:IsShown() then return end  -- never change a map being browsed
    SetMapToCurrentZone()
    home = ShownMap()
    if not mapped and GetMapInfo() then
        local x, y = GetPlayerMapPosition("player")
        if x and (x ~= 0 or y ~= 0) then mapped = true end
    end
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function UsingAtlas() return not mapped and db.atlas and atlasKey ~= nil end

local function Size()
    if UsingAtlas() then return db.width, db.width end  -- Atlas images are square
    return db.width, db.width * MAP_H / MAP_W
end

local function DrawTiles()
    local file = GetMapInfo()
    if not file then return end
    local level = GetCurrentMapDungeonLevel() or 0
    if DungeonUsesTerrainMap() then level = level - 1 end
    local prefix = "Interface\\WorldMap\\" .. file .. "\\" .. file
    if level > 0 then prefix = prefix .. level .. "_" end
    for i, tile in ipairs(tiles) do
        tile:SetTexture(prefix .. i)
        tile:Show()
    end
    drawnMap = home
end

local function LayoutTiles()
    local scale = db.width / MAP_W
    for i, tile in ipairs(tiles) do
        local column, row = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
        -- The last column and row extend past the visible map; crop them.
        local w = math.min(TILE, MAP_W - column * TILE)
        local h = math.min(TILE, MAP_H - row * TILE)
        tile:SetTexCoord(0, w / TILE, 0, h / TILE)
        tile:SetWidth(w * scale)
        tile:SetHeight(h * scale)
        tile:ClearAllPoints()
        tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", column * TILE * scale, -row * TILE * scale)
    end
end

local function Place(texture, x, y)
    texture:ClearAllPoints()
    texture:SetPoint("CENTER", canvas, "TOPLEFT", x, -y)
    texture:Show()
end

local function HideFrom(list, first)
    for i = first, #list do list[i]:Hide() end
end

local function GetMate(i)
    local dot = mates[i]
    if not dot then
        dot = canvas:CreateTexture(nil, "ARTWORK")
        dot:SetWidth(7)
        dot:SetHeight(7)
        mates[i] = dot
    end
    return dot
end

local function DrawMates(width, height)
    local used = 0
    local prefix, count = "party", GetNumPartyMembers()
    if GetNumRaidMembers() > 0 then prefix, count = "raid", GetNumRaidMembers() end
    for i = 1, count do
        local unit = prefix .. i
        local x, y = GetPlayerMapPosition(unit)
        if x and (x ~= 0 or y ~= 0) and not UnitIsUnit(unit, "player") then
            used = used + 1
            local dot = GetMate(used)
            local _, class = UnitClass(unit)
            local color = class and RAID_CLASS_COLORS[class]
            if color then dot:SetTexture(color.r, color.g, color.b, 1) else dot:SetTexture(1, 1, 1, 1) end
            Place(dot, x * width, y * height)
        end
    end
    HideFrom(mates, used + 1)
end

-- Draws group members sent by the server. Project turns yards into canvas pixels.
local function DrawFriends(Project)
    local used, now = 0, GetTime()
    for name, friend in pairs(friends) do
        if now - friend.time > SERVER_TIMEOUT then
            friends[name] = nil
        else
            local x, y = Project(friend.x, friend.y)
            if x then
                used = used + 1
                local _, class = UnitClass(name)
                local color = class and RAID_CLASS_COLORS[class]
                local dot = GetMate(used)
                if color then dot:SetTexture(color.r, color.g, color.b, 1) else dot:SetTexture(1, 1, 1, 1) end
                Place(dot, x, y)
            end
        end
    end
    HideFrom(mates, used + 1)
end

local function DrawExact(width, height)
    HideFrom(crumbs, 1)
    entrance:Hide()
    if ShownMap() ~= home then      -- another map is being browsed
        status:SetText("Paused while you browse the world map")
        pin:SetAlpha(0.4)
        return
    end
    if drawnMap ~= home then DrawTiles() end
    pin:SetAlpha(1)
    local x, y = GetPlayerMapPosition("player")
    if x and (x ~= 0 or y ~= 0) then
        Place(pin, x * width, y * height)
        status:SetText(string.format("%.1f, %.1f", x * 100, y * 100))
    else
        pin:Hide()
        status:SetText("No position here")
    end
    DrawMates(width, height)
end

local function DrawEstimated(width, height)
    HideFrom(tiles, 1)
    drawnMap = nil
    local scale = width / (2 * db.range)      -- pixels per yard, player centred
    local halfW, halfH = width / 2, height / 2
    local size = CELL * scale
    local limitX, limitY = halfW - size / 2, halfH - size / 2
    local used = 0
    for _, cell in ipairs(cellList) do
        local dx, dy = (cell[1] - pos.x) * scale, (cell[2] - pos.y) * scale
        if math.abs(dx) < limitX and math.abs(dy) < limitY
            and math.abs(cell[3] - pos.z) <= FLOOR_HEIGHT then
            used = used + 1
            local crumb = crumbs[used]
            if not crumb then
                crumb = canvas:CreateTexture(nil, "BORDER")
                crumb:SetTexture(0.45, 0.55, 0.7, 0.8)
                crumbs[used] = crumb
            end
            crumb:SetWidth(size)
            crumb:SetHeight(size)
            Place(crumb, halfW + dx, halfH - dy)
        end
    end
    HideFrom(crumbs, used + 1)

    local ex, ey = (start.x - pos.x) * scale, (start.y - pos.y) * scale
    if math.abs(ex) < halfW - 5 and math.abs(ey) < halfH - 5 then
        Place(entrance, halfW + ex, halfH - ey)
    else
        entrance:Hide()
    end
    pin:SetAlpha(1)
    Place(pin, halfW, halfH)
    status:SetText(string.format("%s: %d yd from entrance", ServerLive() and "Exact" or "Estimated",
        math.sqrt((pos.x - start.x) ^ 2 + (pos.y - start.y) ^ 2)))
    DrawFriends(function(x, y)
        local dx, dy = (x - pos.x) * scale, (y - pos.y) * scale
        if math.abs(dx) < halfW - 4 and math.abs(dy) < halfH - 4 then return halfW + dx, halfH - dy end
    end)
end

-- The fit maps yards to the image as z = a * w + b in complex numbers, which
-- covers scale, rotation and offset. Image positions are (u, -v): y points up.
local function DrawAtlas(width, height)
    HideFrom(tiles, 1)
    HideFrom(crumbs, 1)
    entrance:Hide()
    drawnMap = nil
    atlasImage:Show()
    if not fit then
        HideFrom(mates, 1)
        pin:Hide()
        status:SetText(firstClick and "Walk 20+ yd, then right-click your spot again"
            or "Right-click your spot on the map")
        return
    end
    local function Project(wx, wy)
        local u = fit.ax * wx - fit.ay * wy + fit.bx
        local v = -(fit.ax * wy + fit.ay * wx + fit.by)
        if u >= 0 and u <= 1 and v >= 0 and v <= 1 then return u * width, v * height end
    end
    DrawFriends(Project)
    local px, py = Project(pos.x, pos.y)
    if not px then
        pin:Hide()
        status:SetText("Off the map: right-click your spot")
        return
    end
    pin:SetRotation(GetPlayerFacing() + math.atan2(fit.ay, fit.ax))
    pin:SetAlpha(1)
    Place(pin, px, py)
    status:SetText(ServerLive() and "Exact position" or "Estimated position")
end

local function Draw()
    local width, height = Size()
    if UsingAtlas() then
        DrawAtlas(width, height)
        return
    end
    atlasImage:Hide()
    pin:SetRotation(GetPlayerFacing())
    if mapped then DrawExact(width, height) else DrawEstimated(width, height) end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function ApplySettings()
    local width, height = Size()
    window:SetWidth(width + 8)
    window:SetHeight(height + 26)
    window:SetAlpha(db.alpha)
    window:ClearAllPoints()
    window:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    canvas:SetWidth(width)
    canvas:SetHeight(height)
    LayoutTiles()
end

---------------------------------------------------------------------------
-- Atlas addon (optional). Its images are read from its own folder.
---------------------------------------------------------------------------

-- World placements are kept apart: they never depend on where you came in.
local function Fits() return world and db.worldFits or db.fits end

local function SaveFit()
    Fits()[atlasKey] = { ax = fit.ax, ay = fit.ay, bx = fit.bx, by = fit.by }
end

local function LoadSavedFit()
    firstClick = nil
    local saved = atlasKey and Fits()[atlasKey]
    fit = saved and { ax = saved.ax, ay = saved.ay, bx = saved.bx, by = saved.by } or nil
end

local function ShowAtlasMap(key)
    atlasKey = nil
    if key then
        local found = atlasImage:SetTexture("Interface\\AddOns\\Atlas\\Images\\Maps\\" .. key)
        for _, plugin in pairs(rawget(_G, "ATLAS_PLUGINS") or {}) do
            if found then break end
            found = atlasImage:SetTexture("Interface\\AddOns\\" .. plugin .. "\\Images\\" .. key)
        end
        if found then atlasKey = key end
    end
    LoadSavedFit()
    ApplySettings()
end

local function AtlasTitle(key)
    local map = AtlasMaps[key]
    return type(map) == "table" and type(map.ZoneName) == "table" and map.ZoneName[1] or nil
end

-- "Group: Place (Part)" and "Place [A] (Part)" both reduce to "Place".
local function Strip(title)
    title = string.gsub(title, "%s*%[.*$", "")
    return (string.gsub(title, "%s*%([^()]*%)$", ""))
end

-- Finds maps titled with one of the names; broader group names come last.
local function FindAtlasMaps(names)
    wipe(atlasChoices)
    if type(rawget(_G, "AtlasMaps")) ~= "table" then return end
    for pass = 1, 2 do
        for _, name in ipairs(names) do
            for key in pairs(AtlasMaps) do
                local title = type(key) == "string" and not string.find(key, "Ent$") and AtlasTitle(key)
                if title and name and name ~= "" then
                    local group, place = string.match(title, "^(.-): (.+)$")
                    local match
                    if pass == 1 then
                        match = title == name or Strip(title) == name or place and Strip(place) == name
                    else
                        match = group == name
                    end
                    if match then atlasChoices[#atlasChoices + 1] = key end
                end
            end
            if #atlasChoices > 0 then
                table.sort(atlasChoices)
                return
            end
        end
    end
end

local function PickAtlasMap()
    FindAtlasMaps({ GetRealZoneText(), instanceName })
    local saved = db.picked[instanceName]
    ShowAtlasMap(saved and rawget(_G, "AtlasMaps") and AtlasTitle(saved) and saved or atlasChoices[1])
end

-- Right-click: "I am here". Two clicks set scale and rotation; once those are
-- known, a single click moves the pin to correct drift.
local function OnMapClick()
    if not inside or not UsingAtlas() then return end
    local scale = canvas:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    local x = (cx / scale - canvas:GetLeft()) / canvas:GetWidth()
    local y = (cy / scale - canvas:GetTop()) / canvas:GetHeight()
    if x < 0 or x > 1 or y > 0 or y < -1 then return end

    if fit then
        fit.bx = x - (fit.ax * pos.x - fit.ay * pos.y)
        fit.by = y - (fit.ax * pos.y + fit.ay * pos.x)
        if world then SaveFit() end
        return
    end
    if not firstClick then
        firstClick = { x = x, y = y, px = pos.x, py = pos.y }
        return
    end
    local wx, wy = pos.x - firstClick.px, pos.y - firstClick.py
    local zx, zy = x - firstClick.x, y - firstClick.y
    local d = wx * wx + wy * wy
    if d < MIN_CALIBRATION ^ 2 or (zx == 0 and zy == 0) then
        firstClick = { x = x, y = y, px = pos.x, py = pos.y }
        Print("too close to the first spot. Walk at least 20 yards, then right-click again.")
        return
    end
    fit = { ax = (zx * wx + zy * wy) / d, ay = (zy * wx - zx * wy) / d }
    fit.bx = x - (fit.ax * pos.x - fit.ay * pos.y)
    fit.by = y - (fit.ax * pos.y + fit.ay * pos.x)
    firstClick = nil
    SaveFit()
    Print("map lined up and saved. Right-click your spot any time to correct the pin.")
end

local function CreateWindow()
    window = CreateFrame("Frame", "DungeonPinWindow", UIParent)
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
        ApplySettings()
    end)
    window:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then OnMapClick() end
    end)
    local bg = window:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(window)
    bg:SetTexture(0.04, 0.05, 0.07, 0.9)

    title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 6, -5)
    status = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOPRIGHT", -26, -5)
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetWidth(24)
    close:SetHeight(24)
    close:SetPoint("TOPRIGHT", 2, 2)

    canvas = CreateFrame("Frame", nil, window)
    canvas:SetPoint("BOTTOMLEFT", 4, 4)
    for i = 1, COLUMNS * ROWS do tiles[i] = canvas:CreateTexture(nil, "BACKGROUND") end
    atlasImage = canvas:CreateTexture(nil, "BORDER")
    atlasImage:SetAllPoints(canvas)
    atlasImage:Hide()
    entrance = canvas:CreateTexture(nil, "ARTWORK")
    entrance:SetWidth(8)
    entrance:SetHeight(8)
    entrance:SetTexture(0.3, 0.9, 0.35, 1)
    pin = canvas:CreateTexture(nil, "OVERLAY")
    pin:SetTexture(ARROW)
    pin:SetWidth(28)
    pin:SetHeight(28)
    window:Hide()
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local function OnServerMessage(message)
    if not inside then return end
    local mapID, wx, wy, wz = string.match(message, "^P;(%d+);(%-?[%d%.]+);(%-?[%d%.]+);(%-?[%d%.]+)$")
    if mapID then
        -- The server's x axis points north and its y axis points west.
        local x, y, z = -tonumber(wy), tonumber(wx), tonumber(wz)
        local first = not world
        if first then
            EnterWorldFrame(tonumber(mapID))
            start.x, start.y = x, y
        end
        serverTime = GetTime()
        pos.x, pos.y, pos.z = x, y, z
        VisitCell()
        if first then LoadSavedFit() end
    elseif world and string.sub(message, 1, 2) == "G;" then
        for name, fx, fy in string.gmatch(message, ";([^,;]+),(%-?[%d%.]+),(%-?[%d%.]+),%-?[%d%.]+") do
            friends[name] = { x = -tonumber(fy), y = tonumber(fx), time = GetTime() }
        end
    end
end

local function CheckInstance()
    local _, kind = IsInInstance()
    local wasInside = inside
    inside = kind == "party" or kind == "raid"
    wipe(friends)
    if not inside then
        if wasInside then Ask("BYE") end
        window:Hide()
        return
    end
    local name = GetInstanceInfo()
    if name ~= instanceName or world then
        instanceName = name
        ResetTrail()
    end
    -- Every arrival through a loading screen is at the entrance.
    pos.x, pos.y, pos.z = 0, 0, 0
    mapped, drawnMap = false, nil
    title:SetText(name)
    SyncMap()
    PickAtlasMap()
    Ask("HELLO")
    if db.auto then window:Show() end
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, arg2, _, sender)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(DungeonPinDB) ~= "table" then DungeonPinDB = {} end
        db = DungeonPinDB
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then db[k] = v end
        end
        if type(db.fits) ~= "table" then db.fits = {} end      -- Atlas map -> pin placement
        if type(db.picked) ~= "table" then db.picked = {} end  -- instance -> Atlas map
        if type(db.worldFits) ~= "table" then db.worldFits = {} end
        if type(db.walked) ~= "table" then db.walked = {} end  -- map ID -> walked cells
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        ApplySettings()
        HookMovement()
        ResetTrail()
        core:RegisterEvent("PLAYER_ENTERING_WORLD")
        core:RegisterEvent("ZONE_CHANGED")
        core:RegisterEvent("ZONE_CHANGED_INDOORS")
        core:RegisterEvent("CHAT_MSG_ADDON")
        local sinceSync, sinceDraw, sinceAsk, wasSquare = 0, 0, 0, false
        core:SetScript("OnUpdate", function(_, elapsed)
            if not inside then return end
            if ServerLive() then
                sinceAsk = 0
            else
                if not mapped then Integrate(elapsed) end
                sinceAsk = sinceAsk + elapsed
                if sinceAsk >= HELLO_INTERVAL then
                    sinceAsk = 0
                    Ask("HELLO")
                end
            end
            sinceSync, sinceDraw = sinceSync + elapsed, sinceDraw + elapsed
            if sinceSync >= 1 then    -- follows floor changes, which may have no event
                sinceSync = 0
                SyncMap()
            end
            if sinceDraw >= 0.1 and window:IsShown() then
                sinceDraw = 0
                if UsingAtlas() ~= wasSquare then  -- the client's map can arrive late
                    wasSquare = UsingAtlas()
                    ApplySettings()
                end
                Draw()
            end
        end)
    elseif event == "PLAYER_ENTERING_WORLD" then
        CheckInstance()
    elseif event == "CHAT_MSG_ADDON" then
        -- The module sends as the player, so nobody else can fake a position.
        if arg1 == PREFIX and sender == UnitName("player") then OnServerMessage(arg2) end
    elseif inside then
        SyncMap()
    end
end)

local NUMBERS = { width = { 200, 1000 }, alpha = { 0.2, 1 }, range = { 30, 400 } }

local function MapCommand(arg)
    if arg == "off" or arg == "on" then
        db.atlas = arg == "on"
        ApplySettings()
        Print("Atlas maps " .. arg .. ".")
    elseif not inside then
        Print("use this inside a dungeon or raid.")
    elseif type(rawget(_G, "AtlasMaps")) ~= "table" then
        Print("the Atlas addon is not installed or not enabled.")
    elseif arg == "clear" then
        if atlasKey then Fits()[atlasKey] = nil end
        LoadSavedFit()
        Print("pin placement cleared. Right-click your spot to start again.")
    elseif arg == "next" then
        local nextIndex = 1
        for i, key in ipairs(atlasChoices) do
            if key == atlasKey then nextIndex = i % #atlasChoices + 1 end
        end
        local key = atlasChoices[nextIndex]
        if key then
            db.picked[instanceName] = key
            ShowAtlasMap(key)
            Print("map: " .. AtlasTitle(key))
        else
            Print("no Atlas map matches this instance. Try /dpin map <part of its name>.")
        end
    elseif arg ~= "" then
        wipe(atlasChoices)
        for key in pairs(AtlasMaps) do
            local name = type(key) == "string" and AtlasTitle(key)
            if name and string.find(string.lower(name), arg, 1, true) then
                atlasChoices[#atlasChoices + 1] = key
            end
        end
        table.sort(atlasChoices)
        if atlasChoices[1] then
            db.picked[instanceName] = atlasChoices[1]
            ShowAtlasMap(atlasChoices[1])
            Print("map: " .. AtlasTitle(atlasChoices[1])
                .. (#atlasChoices > 1 and ". /dpin map next shows " .. (#atlasChoices - 1) .. " more." or ""))
        else
            Print("no Atlas map is named like that.")
        end
    else
        Print("/dpin map next | <part of a name> | clear | on | off")
    end
end

SLASH_DUNGEONPIN1 = "/dpin"
SlashCmdList["DUNGEONPIN"] = function(msg)
    local cmd, arg = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "" then
        if not inside then
            Print("works inside dungeons and raids. /dpin help lists options.")
        elseif window:IsShown() then
            window:Hide()
        else
            window:Show()
        end
    elseif cmd == "auto" then
        db.auto = not db.auto
        Print("open automatically " .. (db.auto and "on." or "off."))
    elseif cmd == "map" then
        MapCommand(arg)
    elseif cmd == "reset" and world then
        for key in pairs(walked) do walked[key] = nil end
        wipe(cells)
        wipe(cellList)
        walkedCount = 0
        start.x, start.y = pos.x, pos.y
        VisitCell()
        Print("saved trail for this instance cleared.")
    elseif cmd == "reset" then
        ResetTrail()
        if fit then  -- the saved placement assumes a start at the entrance
            fit = nil
            firstClick = nil
        end
        Print("trail cleared. Your current spot is the new starting point.")
    elseif NUMBERS[cmd] then
        local low, high = unpack(NUMBERS[cmd])
        local value = tonumber(arg)
        if value and value >= low and value <= high then
            db[cmd] = value
            ApplySettings()
            Print(cmd .. " = " .. value)
        else
            Print(string.format("%s must be between %s and %s (now %s).", cmd, low, high, db[cmd]))
        end
    else
        Print("/dpin  (show or hide) | auto | reset | map")
        Print("/dpin width <200-1000> | alpha <0.2-1> | range <30-400 yards>")
    end
end
