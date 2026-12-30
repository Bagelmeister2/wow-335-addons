-- Shared parts for addons that mark places on the world map or show creatures.
-- The original is tools/ui/Extra.lua. Run tools/ui/copy_style.sh after changing it.

local ADDON, UI = ...

---------------------------------------------------------------------------
-- World map
---------------------------------------------------------------------------

local zones = {}            -- zones[map file] = { continent, number, name }

-- Learns which map belongs to which zone, in any language. Call it once, at login.
function UI.ReadZones()
    for continent = 1, select("#", GetMapContinents()) do
        for number = 1, select("#", GetMapZones(continent)) do
            SetMapZoom(continent, number)
            local file = GetMapInfo()
            if file then zones[file] = { continent, number, (select(number, GetMapZones(continent))) } end
        end
    end
    SetMapToCurrentZone()
end

function UI.ZoneName(file) return zones[file] and zones[file][3] or (string.gsub(file, "(%l)(%u)", "%1 %2")) end

-- Marks on the zone maps. marks.Set(list) takes { file, x, y, title, text }, with x and y from 0 to 1.
-- marks.Open(file) shows them on that map.
function UI.MapMarks(icon)
    local marks, pins, list = {}, {}, {}
    local layer = CreateFrame("Frame", ADDON .. "Marks", WorldMapDetailFrame)
    layer:SetAllPoints(WorldMapDetailFrame)
    marks.layer = layer
    local function Pin(i)
        local pin = pins[i]
        if not pin then
            pin = CreateFrame("Button", nil, layer)
            pin:SetWidth(18)
            pin:SetHeight(18)
            pin.edge = pin:CreateTexture(nil, "BORDER")
            pin.edge:SetAllPoints(pin)
            pin.edge:SetTexture(0, 0, 0, 0.9)
            pin.icon = pin:CreateTexture(nil, "OVERLAY")
            pin.icon:SetWidth(16)
            pin.icon:SetHeight(16)
            pin.icon:SetPoint("CENTER")
            pin.icon:SetTexture(icon)
            pin:SetScript("OnEnter", function(self)
                WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT")
                WorldMapTooltip:SetText(self.mark[4], 1, 0.82, 0)
                if self.mark[5] then WorldMapTooltip:AddLine(self.mark[5], 1, 1, 1) end
                WorldMapTooltip:Show()
            end)
            pin:SetScript("OnLeave", function() WorldMapTooltip:Hide() end)
            pins[i] = pin
        end
        return pin
    end
    function marks.Draw()
        if not WorldMapFrame:IsShown() then return end
        local used, file = 0, (GetCurrentMapZone() or 0) > 0 and GetMapInfo()
        layer:SetFrameLevel(WorldMapPOIFrame:GetFrameLevel() + 2)
        for _, mark in ipairs(list) do
            if mark[1] == file then
                used = used + 1
                local pin = Pin(used)
                pin.mark = mark
                pin:ClearAllPoints()
                pin:SetPoint("CENTER", layer, "TOPLEFT", mark[2] * WorldMapDetailFrame:GetWidth(), -mark[3] * WorldMapDetailFrame:GetHeight())
                pin:Show()
            end
        end
        for i = used + 1, #pins do pins[i]:Hide() end
    end
    function marks.Set(new)
        list = new
        marks.Draw()
    end
    function marks.Open(file)
        ShowUIPanel(WorldMapFrame)
        if zones[file] then SetMapZoom(zones[file][1], zones[file][2]) end
        marks.Draw()
    end
    layer:RegisterEvent("WORLD_MAP_UPDATE")
    layer:SetScript("OnEvent", function() marks.Draw() end)
    WorldMapFrame:HookScript("OnShow", function() marks.Draw() end)
    return marks
end

---------------------------------------------------------------------------
-- Creatures
---------------------------------------------------------------------------

-- The game can only draw creatures that are in its cache, and it does not ask the server for others. It has those it
-- met. With mod-creature-pictures the server sends the rest: the addon asks by whispering to itself.
local PREFIX = "CPIC"
local scan
local asked = {}            -- creatures already asked for, since login

local function Known(creature)
    if not scan then scan = CreateFrame("GameTooltip", ADDON .. "Scan", nil, "GameTooltipTemplate") end
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:SetHyperlink(string.format("unit:0xF130%06X000001", creature))
    return (scan:NumLines() or 0) > 0
end

-- Fetches the creatures of a list that are missing, many with one message.
function UI.FetchCreatures(list)
    local text = ""
    for _, creature in ipairs(list) do
        if not asked[creature] and not Known(creature) then
            asked[creature] = true
            if #text > 230 then
                SendAddonMessage(PREFIX, text, "WHISPER", UnitName("player"))
                text = ""
            end
            text = text .. (text ~= "" and "," or "") .. creature
        end
    end
    if text ~= "" then SendAddonMessage(PREFIX, text, "WHISPER", UnitName("player")) end
end

-- A turning picture of a creature. If the game does not know it, the picture follows once the server has answered.
function UI.Creature(parent, x, y, width, height)
    local model = CreateFrame("PlayerModel", ADDON .. "Model", parent)
    model:SetPoint("TOPLEFT", x, y)
    model:SetWidth(width)
    model:SetHeight(height)
    local note = UI.Label(model, "GameFontDisableSmall", "CENTER")
    note:SetPoint("CENTER")
    note:SetWidth(width - 16)
    model.note = note
    local wanted, nextTry, tries, drawn, facing, from = nil, nil, 0, 0, 0, nil
    function model.Look(creature)
        if creature == wanted then return end
        wanted, tries, drawn, nextTry = creature, 0, 0, creature and GetTime() or nil
        model:ClearModel()
        note:SetText("")
        if creature then UI.FetchCreatures({ creature }) end
    end
    model:EnableMouse(true)
    model:SetScript("OnMouseDown", function() from = GetCursorPosition() end)
    model:SetScript("OnMouseUp", function() from = nil end)
    model:SetScript("OnShow", function()        -- the game drops a picture that is hidden
        tries, drawn, nextTry = 0, 0, wanted and GetTime() or nil
    end)
    model:SetScript("OnUpdate", function(self)
        if from then
            local now = GetCursorPosition()
            facing, from = facing + (now - from) / 80, now
            self:SetRotation(facing)
        end
        if not nextTry or GetTime() < nextTry then return end
        tries = tries + 1
        local known = Known(wanted)
        self:SetCreature(wanted)
        self:SetRotation(facing)
        if known then
            note:SetText("")
            drawn = drawn + 1
            nextTry = drawn < 2 and GetTime() + 0.5 or nil      -- once more, when its files are loaded
        elseif tries < 12 then
            nextTry = GetTime() + 0.3
        else
            nextTry = nil
            note:SetText("No picture yet.\n\nYour game only knows creatures it has met.\n\nWith mod-creature-pictures on the server, it can show all of them.")
        end
    end)
    return model
end
