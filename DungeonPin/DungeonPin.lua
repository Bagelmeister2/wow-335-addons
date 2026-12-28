-- DungeonPin: a movable instance map with your position, for 3.3.5a.
--
-- Exact mode:     the client has a map for the instance and reports positions.
-- Estimated mode: the client has neither, so the path you walk is integrated
--                 from speed and facing and drawn as a trail from the entrance.

local ADDON = "DungeonPin"
local MAP_W, MAP_H = 1002, 668        -- visible part of the 1024x768 map art
local TILE, COLUMNS, ROWS = 256, 4, 3
local CELL = 4                        -- trail cell size, yards
local ARROW = "Interface\\Minimap\\MinimapArrow"

local DEFAULTS = { width = 420, alpha = 0.9, auto = true, range = 80, x = 300, y = 60 }

local db
local window, canvas, title, status, pin, entrance
local tiles, crumbs, mates = {}, {}, {}
local inside = false
local instanceName
local mapped = false                  -- the client has a map for this instance
local home                            -- identifies the player's own map and floor
local drawnMap
local pos = { x = 0, y = 0 }          -- yards from the entrance: x east, y north
local cells, cellList = {}, {}
local held = {}                       -- movement keys currently down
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
    local key = cx .. ":" .. cy
    if not cells[key] then
        cells[key] = true
        cellList[#cellList + 1] = { cx * CELL, cy * CELL }
    end
end

local function ResetTrail()
    wipe(cells)
    wipe(cellList)
    pos.x, pos.y = 0, 0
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

local function Size() return db.width, db.width * MAP_H / MAP_W end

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

local function DrawMates(width, height)
    local used = 0
    local prefix, count = "party", GetNumPartyMembers()
    if GetNumRaidMembers() > 0 then prefix, count = "raid", GetNumRaidMembers() end
    for i = 1, count do
        local unit = prefix .. i
        local x, y = GetPlayerMapPosition(unit)
        if x and (x ~= 0 or y ~= 0) and not UnitIsUnit(unit, "player") then
            used = used + 1
            local dot = mates[used]
            if not dot then
                dot = canvas:CreateTexture(nil, "ARTWORK")
                dot:SetWidth(7)
                dot:SetHeight(7)
                mates[used] = dot
            end
            local _, class = UnitClass(unit)
            local color = class and RAID_CLASS_COLORS[class]
            if color then dot:SetTexture(color.r, color.g, color.b, 1) else dot:SetTexture(1, 1, 1, 1) end
            Place(dot, x * width, y * height)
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
    HideFrom(mates, 1)
    drawnMap = nil
    local scale = width / (2 * db.range)      -- pixels per yard, player centred
    local halfW, halfH = width / 2, height / 2
    local size = CELL * scale
    local limitX, limitY = halfW - size / 2, halfH - size / 2
    local used = 0
    for _, cell in ipairs(cellList) do
        local dx, dy = (cell[1] - pos.x) * scale, (cell[2] - pos.y) * scale
        if math.abs(dx) < limitX and math.abs(dy) < limitY then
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

    local ex, ey = -pos.x * scale, -pos.y * scale
    if math.abs(ex) < halfW - 5 and math.abs(ey) < halfH - 5 then
        Place(entrance, halfW + ex, halfH - ey)
    else
        entrance:Hide()
    end
    pin:SetAlpha(1)
    Place(pin, halfW, halfH)
    status:SetText(string.format("Estimated: %d yd from entrance",
        math.sqrt(pos.x * pos.x + pos.y * pos.y)))
end

local function Draw()
    local width, height = Size()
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

local function CheckInstance()
    local _, kind = IsInInstance()
    inside = kind == "party" or kind == "raid"
    if not inside then
        window:Hide()
        return
    end
    local name = GetInstanceInfo()
    if name ~= instanceName then
        instanceName = name
        ResetTrail()
    end
    -- Every arrival through a loading screen is at the entrance.
    pos.x, pos.y = 0, 0
    mapped, drawnMap = false, nil
    title:SetText(name)
    SyncMap()
    if db.auto then window:Show() end
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(DungeonPinDB) ~= "table" then DungeonPinDB = {} end
        db = DungeonPinDB
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then db[k] = v end
        end
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        ApplySettings()
        HookMovement()
        ResetTrail()
        core:RegisterEvent("PLAYER_ENTERING_WORLD")
        core:RegisterEvent("ZONE_CHANGED")
        core:RegisterEvent("ZONE_CHANGED_INDOORS")
        local sinceSync, sinceDraw = 0, 0
        core:SetScript("OnUpdate", function(_, elapsed)
            if not inside then return end
            if not mapped then Integrate(elapsed) end
            sinceSync, sinceDraw = sinceSync + elapsed, sinceDraw + elapsed
            if sinceSync >= 1 then    -- follows floor changes, which may have no event
                sinceSync = 0
                SyncMap()
            end
            if sinceDraw >= 0.1 and window:IsShown() then
                sinceDraw = 0
                Draw()
            end
        end)
    elseif event == "PLAYER_ENTERING_WORLD" then
        CheckInstance()
    elseif inside then
        SyncMap()
    end
end)

local NUMBERS = { width = { 200, 1000 }, alpha = { 0.2, 1 }, range = { 30, 400 } }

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
    elseif cmd == "reset" then
        ResetTrail()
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
        Print("/dpin  (show or hide) | auto | reset")
        Print("/dpin width <200-1000> | alpha <0.2-1> | range <30-400 yards>")
    end
end
