-- MapReadout: player and cursor coordinates for 3.3.5a.

local ADDON = "MapReadout"
local DEFAULTS = { minimap = true, worldmap = true, decimals = 1 }
local db
local mini, overlay
local lastX, lastY          -- last known position in the player's own zone
local homeContinent, homeZone, homeLevel
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffMapReadout|r: " .. msg)
end

local function FormatCoords(x, y)
    if not x then return "--, --" end
    local d = db.decimals
    return string.format("%." .. d .. "f, %." .. d .. "f", x * 100, y * 100)
end

-- The client returns 0,0 where it has no position (most instances).
local function PlayerPosition()
    local x, y = GetPlayerMapPosition("player")
    if not x or (x == 0 and y == 0) then return nil end
    return x, y
end

-- Positions are relative to the displayed map, so the map must show the
-- player's zone. Never change it while the player is browsing the map.
local function SyncMap()
    if WorldMapFrame:IsShown() then return end
    SetMapToCurrentZone()
    homeContinent, homeZone = GetCurrentMapContinent(), GetCurrentMapZone()
    homeLevel = GetCurrentMapDungeonLevel()
end

local function ShowingHomeZone()
    return GetCurrentMapContinent() == homeContinent and GetCurrentMapZone() == homeZone
        and GetCurrentMapDungeonLevel() == homeLevel
end

local function CursorPosition()
    local scale = WorldMapDetailFrame:GetEffectiveScale()
    local left, top = WorldMapDetailFrame:GetLeft(), WorldMapDetailFrame:GetTop()
    local width, height = WorldMapDetailFrame:GetWidth(), WorldMapDetailFrame:GetHeight()
    if not left or width == 0 or height == 0 then return nil end
    local cx, cy = GetCursorPosition()
    local x, y = (cx / scale - left) / width, (top - cy / scale) / height
    if x < 0 or x > 1 or y < 0 or y > 1 then return nil end
    return x, y
end

local function CreateMinimapReadout()
    mini = CreateFrame("Frame", "MapReadoutMinimap", Minimap)
    mini:SetWidth(90)
    mini:SetHeight(16)
    mini:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, 4)
    mini:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    local bg = mini:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(mini)
    bg:SetTexture(0, 0, 0, 0.55)
    mini.text = mini:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mini.text:SetPoint("CENTER")

    local since = 1
    mini:SetScript("OnUpdate", function(self, elapsed)
        since = since + elapsed
        if since < 0.1 then return end
        since = 0
        if ShowingHomeZone() then
            lastX, lastY = PlayerPosition()
            self.text:SetTextColor(1, 1, 1)
        else
            self.text:SetTextColor(0.6, 0.6, 0.6)  -- browsing: value is held
        end
        self.text:SetText(FormatCoords(lastX, lastY))
    end)
end

local function CreateMapOverlay()
    -- Anchored to the map art, so it follows full-screen, quest and windowed modes.
    overlay = CreateFrame("Frame", "MapReadoutOverlay", WorldMapFrame)
    overlay:SetHeight(18)
    overlay:SetPoint("BOTTOMLEFT", WorldMapDetailFrame, "BOTTOMLEFT", 0, 0)
    overlay:SetPoint("BOTTOMRIGHT", WorldMapDetailFrame, "BOTTOMRIGHT", 0, 0)
    local bg = overlay:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(overlay)
    bg:SetTexture(0, 0, 0, 0.55)
    overlay.player = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    overlay.player:SetPoint("LEFT", 8, 0)
    overlay.cursor = overlay:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    overlay.cursor:SetPoint("RIGHT", -8, 0)

    local since = 1
    overlay:SetScript("OnUpdate", function(self, elapsed)
        since = since + elapsed
        if since < 0.05 then return end
        since = 0
        -- The default UI changes these levels when it switches map size.
        self:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 5)
        self.player:SetText("Player: |cffffffff" .. FormatCoords(PlayerPosition()) .. "|r")
        self.cursor:SetText("Cursor: |cffffffff" .. FormatCoords(CursorPosition()) .. "|r")
    end)
end

local function ApplySettings()
    if db.minimap then mini:Show() else mini:Hide() end
    if db.worldmap then overlay:Show() else overlay:Hide() end
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(MapReadoutDB) ~= "table" then MapReadoutDB = {} end
        db = MapReadoutDB
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then db[k] = v end
        end
    elseif event == "PLAYER_LOGIN" then
        SyncMap()
        CreateMinimapReadout()
        CreateMapOverlay()
        ApplySettings()
        WorldMapFrame:HookScript("OnHide", SyncMap)
        core:RegisterEvent("PLAYER_ENTERING_WORLD")
        core:RegisterEvent("ZONE_CHANGED_NEW_AREA")
        core:RegisterEvent("ZONE_CHANGED")
        core:RegisterEvent("ZONE_CHANGED_INDOORS")
    else
        SyncMap()
    end
end)

SLASH_MAPREADOUT1 = "/coords"
SlashCmdList["MAPREADOUT"] = function(msg)
    local cmd, arg = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "minimap" or cmd == "worldmap" then
        db[cmd] = not db[cmd]
        ApplySettings()
        Print(cmd .. " readout " .. (db[cmd] and "on." or "off."))
    elseif cmd == "decimals" then
        local n = tonumber(arg)
        if n == 0 or n == 1 or n == 2 then
            db.decimals = n
            Print("decimals = " .. n)
        else
            Print("decimals must be 0, 1 or 2.")
        end
    elseif cmd == "share" then
        SyncMap()
        local x, y = lastX, lastY
        if ShowingHomeZone() then x, y = PlayerPosition() end
        if x then
            -- Opens the chat box with the text; nothing is sent until you press Enter.
            ChatFrame_OpenChat(GetRealZoneText() .. " " .. FormatCoords(x, y))
        else
            Print("no coordinates are available here.")
        end
    else
        Print("/coords minimap | worldmap | decimals <0-2> | share")
    end
end
