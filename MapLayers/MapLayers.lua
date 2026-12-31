-- MapLayers: services, trainers, dungeon doors, fishing pools, forges and chests on the
-- world map, and one menu that also switches the other map addons, for 3.3.5a.

local ADDON, UI = ...
local Color, Print = UI.Color, UI.Print
local TRACKING, ICONS = "Interface\\Minimap\\Tracking\\", "Interface\\Icons\\"
local HOVER, TIP_LINES = 9, 10          -- pixels around the mouse, and the most names shown
local OPEN_DISTANCE = 0.025             -- how close to a chest's place you must be when you open it

-- key, name in the menu, icon, shown at first
local LAYERS = {
    { "flight", "Flight masters", TRACKING .. "FlightMaster", true }, { "inn", "Innkeepers", TRACKING .. "Innkeeper", true },
    { "mail", "Mailboxes", TRACKING .. "Mailbox", true }, { "repair", "Repair", TRACKING .. "Repair", false },
    { "bank", "Banks", TRACKING .. "Banker", false }, { "auction", "Auctioneers", TRACKING .. "Auctioneer", false },
    { "stable", "Stables", TRACKING .. "StableMaster", false }, { "class", "Class trainers", TRACKING .. "Class", true },
    { "profession", "Profession trainers", TRACKING .. "Profession", false }, { "door", "Dungeon entrances", ICONS .. "INV_Misc_Key_10", true },
    { "fish", "Fishing pools", ICONS .. "Trade_Fishing", false }, { "craft", "Forges and anvils", ICONS .. "Trade_BlackSmithing", false },
    { "chest", "Chests", ICONS .. "INV_Box_01", false },
}
-- The other map addons: name in the menu, its saved settings, the setting, its slash command, and what switches it.
-- A name at the end means an older version of that addon can lack it.
local OTHERS = {
    { "Ore", "LodeMapDB", "shown", "LODEMAP", "toggle" }, { "Herbs", "BloomMapDB", "shown", "BLOOMMAP", "toggle" },
    { "Rares", "RareFinderDB", "pins", "RAREFINDER", "pins" }, { "Quests", "QuestFinderDB", "pins", "QUESTFINDER", "pins" },
    { "Quest areas", "QuestFinderDB", "areas", "QUESTFINDER", "areas", "QUESTAREAS" },
   
    { "Group notes", "PartyPinsDB", "shown", "PARTYPINS", "shown" },
    { "Teleports (GM)", "PortFinderDB", "pins", "PORTFINDER", "pins" }, { "Coordinates", "MapReadoutDB", "worldmap", "MAPREADOUT", "worldmap" },
}
local CLASS_NAMES = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest", DEATHKNIGHT = "Death Knight",
    SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" }
local PRIMARY = { Alchemy = true, Blacksmithing = true, Enchanting = true, Engineering = true, Herbalism = true, Inscription = true, Jewelcrafting = true,
    Leatherworking = true, Mining = true, Skinning = true, Tailoring = true }

local db, side, class
local overlay, menu, menuButton, tip
local rows, pins, doors = {}, {}, {}
local visible = {}              -- what is drawn: { x, y, layer, name, more, side }
local unpacked = {}             -- map file -> layer -> its spots
local chestNames = {}
local dirty, drawnWidth, pending = true, nil, nil
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- What belongs on a map
---------------------------------------------------------------------------

local function ShownFile()
    local continent, zone = GetCurrentMapContinent(), GetCurrentMapZone()
    if not continent or continent < 1 or not zone or zone < 1 then return nil end
    return (GetMapInfo())
end

local function Spots(file, layer)
    unpacked[file] = unpacked[file] or {}
    local list = unpacked[file][layer]
    if not list then
        list = {}
        for line in string.gmatch(UI.layers[layer][file] or "", "[^\n]+") do
            local x, y, team, name, more = UI.Split(line)
            list[#list + 1] = { x = tonumber(x) / 1000, y = tonumber(y) / 1000, at = x .. "," .. y, side = tonumber(team) or 0, layer = layer, name = name, more = more }
        end
        unpacked[file][layer] = list
    end
    return list
end

-- Your professions by name, and how many of the two main ones you have.
local function Skills()
    local own, main = {}, 0
    for i = 1, GetNumSkillLines() do
        local name, header = GetSkillLineInfo(i)
        if not header and name then
            own[name] = true
            if PRIMARY[name] then main = main + 1 end
        end
    end
    return own, main
end

local function Fits(spot, own, main)
    if db.mySide and spot.side ~= 0 and spot.side ~= side then return false end
    if not db.mine then return true end
    if spot.layer == "class" then return spot.more == class or spot.more == "Weapon Master" end
    -- With a free place for a profession, every trainer is of use.
    if spot.layer == "profession" then return own[spot.more] or main < 2 or not PRIMARY[spot.more] end
    return true
end

local function Opened(file, spot) return db.opened[file] and db.opened[file][spot.at] end

-- Spots of a layer that fit you, and how many of its chests you have opened.
local function Listed(file, layer, own, main)
    local list, done = {}, 0
    for _, spot in ipairs(Spots(file, layer)) do
        if Fits(spot, own, main) then
            list[#list + 1] = spot
            if layer == "chest" and Opened(file, spot) then done = done + 1 end
        end
    end
    return list, done
end

---------------------------------------------------------------------------
-- The menu
---------------------------------------------------------------------------

local function Installed(other)
    local settings = rawget(_G, other[2])
    return settings and SlashCmdList[other[4]] and (not other[6] or settings[other[3]] ~= nil)
end
local function IsOn(other) return _G[other[2]][other[3]] and true or false end
local function Switch(other) SlashCmdList[other[4]](other[5]) end

-- Turns everything off, and remembers what was on so that it can be brought back.
local function ClearMap()
    local saved = { layers = {}, others = {} }
    for _, layer in ipairs(LAYERS) do
        saved.layers[layer[1]] = db.on[layer[1]]
        db.on[layer[1]] = false
    end
    for _, other in ipairs(OTHERS) do
        if Installed(other) and IsOn(other) then
            saved.others[other[6] or other[4]] = true
            Switch(other)
        end
    end
    db.cleared = saved
end

local function BringBack()
    for key, on in pairs(db.cleared.layers) do db.on[key] = on end
    for _, other in ipairs(OTHERS) do
        if Installed(other) and db.cleared.others[other[6] or other[4]] and not IsOn(other) then Switch(other) end
    end
    db.cleared = nil
end

local function MenuRow(i)
    local row = rows[i]
    if row then return row end
    row = CreateFrame("Button", nil, menu)
    row:SetHeight(16)
    row:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 16)
    row:SetPoint("RIGHT", menu, "RIGHT", -6, 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    row.check:SetWidth(18)
    row.check:SetHeight(18)
    row.check:SetPoint("LEFT", -2, 0)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetWidth(14)
    row.icon:SetHeight(14)
    row.icon:SetPoint("LEFT", 17, 0)
    row.text = UI.Label(row)
    row.text:SetPoint("LEFT", 35, 0)
    row.count = UI.Label(row, "GameFontDisableSmall", "RIGHT")
    row.count:SetPoint("RIGHT", -3, 0)
    row:SetScript("OnClick", function(self)
        if self.onClick then
            PlaySound("igMainMenuOptionCheckBoxOn")
            self.onClick()
            dirty = true
        end
    end)
    row:SetFrameLevel(menu:GetFrameLevel() + 1)
    rows[i] = row
    return row
end

local function DrawMenu(file)
    if not menu:IsShown() then return end
    local own, main = Skills()
    local used = 0
    local function Row(text, on, icon, count, onClick)
        used = used + 1
        local row = MenuRow(used)
        row.text:SetText(text)
        row.count:SetText(count or "")
        UI.SetShown(row.check, on)
        UI.SetShown(row.icon, icon)
        if icon then row.icon:SetTexture(icon) end
        row.onClick = onClick
        row:Show()
    end
    for _, layer in ipairs(LAYERS) do
        local key = layer[1]
        local list, done = Listed(file, key, own, main)
        local count = #list > 0 and (key == "chest" and done > 0 and done .. " of " .. #list or tostring(#list)) or nil
        Row(#list > 0 and layer[2] or Color("808080", layer[2]), db.on[key], layer[3], count, function()
            db.on[key] = not db.on[key]
            db.cleared = nil
        end)
    end
    local heading = true
    for _, other in ipairs(OTHERS) do
        if Installed(other) then
            if heading then Row(Color("ffd100", "Other map addons")) end
            heading = false
            Row(other[1], IsOn(other), nil, nil, function()
                Switch(other)
                db.cleared = nil
            end)
        end
    end
    Row(Color("ffd100", db.cleared and "Bring everything back" or "Clear the map"), false, nil, nil, function()
        if db.cleared then BringBack() else ClearMap() end
    end)
    for i = used + 1, #rows do rows[i]:Hide() end
    menu:SetHeight(12 + used * 16)
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function MapWidth() return WorldMapDetailFrame:GetWidth() * WorldMapDetailFrame:GetEffectiveScale() / overlay:GetEffectiveScale() end

local function GetPin(i)
    local pin = pins[i]
    if not pin then
        pin = { edge = overlay:CreateTexture(nil, "BORDER"), icon = overlay:CreateTexture(nil, "ARTWORK"), tick = overlay:CreateTexture(nil, "OVERLAY") }
        pin.edge:SetTexture(0, 0, 0, 0.8)
        pin.icon:SetPoint("CENTER", pin.edge, "CENTER")
        pin.tick:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        pin.tick:SetPoint("CENTER", pin.edge, "CENTER")
        pins[i] = pin
    end
    return pin
end

-- Entrances can be clicked when DungeonGuide is there, so they get a button.
local function GetDoor(i)
    local door = doors[i]
    if not door then
        door = CreateFrame("Button", nil, overlay)
        door:SetScript("OnClick", function(self)
            HideUIPanel(WorldMapFrame)
            SlashCmdList.DUNGEONGUIDE(self.name)
        end)
        doors[i] = door
    end
    return door
end

local function Redraw()
    dirty = false
    drawnWidth = MapWidth()
    local width = drawnWidth
    local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()
    local file = ShownFile()
    wipe(visible)
    local entrances = 0
    UI.SetShown(menuButton, file)
    if not file then menu:Hide() end
    if file then
        local own, main = Skills()
        -- The last layers are drawn first, so services lie on top of chests and pools.
        for n = #LAYERS, 1, -1 do
            local key, icon = LAYERS[n][1], LAYERS[n][3]
            for _, spot in ipairs(db.on[key] and Listed(file, key, own, main) or {}) do
                visible[#visible + 1] = spot
                local pin, framed = GetPin(#visible), string.find(icon, ICONS, 1, true)
                local done = key == "chest" and Opened(file, spot)
                pin.icon:SetTexture(icon)
                if framed then pin.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else pin.icon:SetTexCoord(0, 1, 0, 1) end
                pin.edge:SetWidth(db.size + 2)
                pin.edge:SetHeight(db.size + 2)
                pin.icon:SetWidth(framed and db.size or db.size + 3)       -- the tracking icons have an empty margin
                pin.icon:SetHeight(framed and db.size or db.size + 3)
                pin.tick:SetWidth(db.size)
                pin.tick:SetHeight(db.size)
                pin.icon:SetAlpha(done and 0.45 or 1)
                pin.edge:ClearAllPoints()
                pin.edge:SetPoint("CENTER", overlay, "TOPLEFT", spot.x * width, -spot.y * height)
                UI.SetShown(pin.edge, framed)
                UI.SetShown(pin.tick, done)
                pin.icon:Show()
                if key == "door" and rawget(_G, "DungeonGuideWindow") then
                    entrances = entrances + 1
                    local door = GetDoor(entrances)
                    door.name = spot.name
                    door:SetWidth(db.size + 4)
                    door:SetHeight(db.size + 4)
                    door:ClearAllPoints()
                    door:SetPoint("CENTER", overlay, "TOPLEFT", spot.x * width, -spot.y * height)
                    door:Show()
                end
            end
        end
        DrawMenu(file)
    end
    for i = #visible + 1, #pins do
        pins[i].edge:Hide()
        pins[i].icon:Hide()
        pins[i].tick:Hide()
    end
    for i = entrances + 1, #doors do doors[i]:Hide() end
end

local function Describe(spot, file)
    local text = spot.name
    if spot.layer == "class" then
        text = text .. Color("9d9d9d", "  " .. (CLASS_NAMES[spot.more] and CLASS_NAMES[spot.more] .. " trainer" or "Weapon master"))
    elseif spot.layer == "profession" then
        text = text .. Color("9d9d9d", "  " .. spot.more .. " trainer")
    elseif spot.more ~= "" and not string.find(spot.name, spot.more, 1, true) then
        text = text .. Color("9d9d9d", "  " .. spot.more)
    end
    if spot.side ~= 0 and spot.side ~= side then text = Color("ff6060", spot.side == 1 and "Alliance: " or "Horde: ") .. text end
    local when = spot.layer == "chest" and Opened(file, spot)
    if when then text = text .. Color("40ff40", "  opened " .. date("%d %b", when)) end
    return text
end

local function UpdateHover()
    local left, top = WorldMapDetailFrame:GetLeft(), WorldMapDetailFrame:GetTop()
    if not left or #visible == 0 or menu:IsShown() and menu:IsMouseOver() then
        tip:Hide()
        return
    end
    local scale, mapScale = overlay:GetEffectiveScale(), WorldMapDetailFrame:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    local px, py = (cx - left * mapScale) / scale, (top * mapScale - cy) / scale
    local width = drawnWidth
    local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()
    local found, reach = {}, math.max(HOVER, db.size * 0.6) ^ 2
    for i = #visible, 1, -1 do          -- from the top down
        local spot = visible[i]
        local dx, dy = spot.x * width - px, spot.y * height - py
        local d = dx * dx + dy * dy
        if d < reach then found[#found + 1] = { spot = spot, d = d } end
    end
    if #found == 0 then
        tip:Hide()
        return
    end
    table.sort(found, function(a, b)
        if a.d ~= b.d then return a.d < b.d end
        return a.spot.name < b.spot.name
    end)
    local file, lines, seen, hasDoor = ShownFile(), {}, {}, false
    for _, entry in ipairs(found) do
        local text = Describe(entry.spot, file)
        hasDoor = hasDoor or entry.spot.layer == "door"
        if not seen[text] then
            seen[text] = true
            lines[#lines + 1] = text
        end
    end
    local more = #lines - TIP_LINES
    for i = #lines, TIP_LINES + 1, -1 do lines[i] = nil end
    if more > 0 then lines[#lines + 1] = Color("9d9d9d", "and " .. more .. " more") end
    if hasDoor and rawget(_G, "DungeonGuideWindow") then lines[#lines + 1] = Color("9d9d9d", "Click for DungeonGuide") end
    local wide = 0
    for i = 1, math.max(#lines, #tip.lines) do
        if not tip.lines[i] then
            tip.lines[i] = UI.Label(tip)
            tip.lines[i]:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 13)
        end
        tip.lines[i]:SetText(lines[i] or "")
        if lines[i] then wide = math.max(wide, tip.lines[i]:GetStringWidth()) end
    end
    tip:SetWidth(wide + 16)
    tip:SetHeight(14 + #lines * 13)
    tip:ClearAllPoints()
    -- On the side of the mouse that has room.
    local low, right = py > height * 0.6, px > width * 0.6
    tip:SetPoint((low and "BOTTOM" or "TOP") .. (right and "RIGHT" or "LEFT"), overlay, "TOPLEFT", px + (right and -10 or 14), -py + (low and 8 or -8))
    tip:Show()
end

local function CreateOverlay()
    overlay = CreateFrame("Frame", "MapLayersOverlay", WorldMapFrame)
    overlay:SetPoint("TOPLEFT", WorldMapDetailFrame, "TOPLEFT")
    overlay:SetPoint("BOTTOMRIGHT", WorldMapDetailFrame, "BOTTOMRIGHT")
    -- LodeMap, BloomMap and RareFinder look for this name, and leave their own switches out if it exists.
    menuButton = UI.Button(overlay, 100, 20, "Map layers", function()
        UI.SetShown(menu, not menu:IsShown())
        dirty = true
    end)
    menuButton:SetPoint("BOTTOMLEFT", overlay, "BOTTOMLEFT", 6, 26)
    menu = CreateFrame("Frame", "MapLayersMenu", overlay)
    menu:SetWidth(196)
    menu:SetPoint("BOTTOMLEFT", menuButton, "TOPLEFT", 0, 2)
    menu:EnableMouse(true)
    menu:Hide()
    tip = CreateFrame("Frame", nil, overlay)
    tip.lines = {}
    tip:Hide()
    for _, frame in ipairs({ menu, tip }) do
        frame:SetBackdrop(UI.INSET)
        frame:SetBackdropColor(0.03, 0.03, 0.03, frame == menu and 0.95 or 0.88)
        frame:SetBackdropBorderColor(0.6, 0.55, 0.48)
    end
    local since = 1
    overlay:SetScript("OnShow", function() dirty = true end)
    overlay:SetScript("OnUpdate", function(self, elapsed)
        since = since + elapsed
        if since < 0.05 then return end
        since = 0
        local level = WorldMapPOIFrame:GetFrameLevel() + 3
        if self:GetFrameLevel() ~= level then
            self:SetFrameLevel(level)
            menuButton:SetFrameLevel(level + 8)
            menu:SetFrameLevel(level + 8)
            for _, row in ipairs(rows) do row:SetFrameLevel(level + 9) end
            for _, door in ipairs(doors) do door:SetFrameLevel(level + 1) end
            tip:SetFrameLevel(level + 12)
        end
        if dirty or math.abs(MapWidth() - drawnWidth) > 0.5 then Redraw() end
        UpdateHover()
    end)
end

---------------------------------------------------------------------------
-- Chests you open
---------------------------------------------------------------------------

local function Open(name)
    if not WorldMapFrame:IsShown() then SetMapToCurrentZone() end
    local file, x, y = ShownFile(), GetPlayerMapPosition("player")
    if not file or not x or x == 0 and y == 0 then return end
    local best, least = nil, OPEN_DISTANCE ^ 2
    for _, spot in ipairs(Spots(file, "chest")) do
        local dx, dy = spot.x - x, (spot.y - y) * 2 / 3
        local d = dx * dx + dy * dy
        if d < least then best, least = spot, d end
    end
    if not best then return end
    db.opened[file] = db.opened[file] or {}
    if not db.opened[file][best.at] then
        local done, all = 1, #Spots(file, "chest")
        for _ in pairs(db.opened[file]) do done = done + 1 end
        Print(string.format("%s: %d of %d chest places in this zone.", name, done, all))
    end
    db.opened[file][best.at] = time()
    dirty = true
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, _, _, target)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(MapLayersDB) ~= "table" then MapLayersDB = {} end
        db = MapLayersDB
        db.on, db.opened, db.size = db.on or {}, db.opened or {}, db.size or 14
        for _, layer in ipairs(LAYERS) do
            if db.on[layer[1]] == nil then db.on[layer[1]] = layer[4] end
        end
        if db.mySide == nil then db.mySide = true end
        if db.mine == nil then db.mine = true end
    elseif event == "PLAYER_LOGIN" then
        local _
        _, class = UnitClass("player")
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        for file in pairs(UI.layers.chest) do
            for _, spot in ipairs(Spots(file, "chest")) do chestNames[spot.name] = true end
        end
        CreateOverlay()
        local page = UI.Options(ADDON, "Services, trainers, entrances and more on the world map.", "/layers", db,
            { { "Leave out the other side's services", "mySide", "side" }, { "Only trainers that are of use to me", "mine", "mine" } })
        page.AddButton("Open the map", 130, 16, -66, function()
            HideUIPanel(InterfaceOptionsFrame)
            HideUIPanel(GameMenuFrame)
            ShowUIPanel(WorldMapFrame)
            menu:Show()
        end)
        UI.Slider(page, "MapLayersSize", "Icon size", 20, -178, { 8, 24 }, function() return db.size end, function(value)
            db.size, dirty = value, true
        end)
        for _, name in ipairs({ "WORLD_MAP_UPDATE", "SKILL_LINES_CHANGED", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED" }) do core:RegisterEvent(name) end
    elseif event == "UNIT_SPELLCAST_SENT" then
        if arg1 == "player" then pending = target and chestNames[target] and target or nil end      -- opening, or picking the lock
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if arg1 == "player" and pending then
            Open(pending)
            pending = nil
        end
    else
        dirty = true
    end
end)

SLASH_MAPLAYERS1 = "/layers"
SLASH_MAPLAYERS2 = "/maplayers"
SlashCmdList["MAPLAYERS"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    dirty = true
    if msg == "side" then
        db.mySide = not db.mySide
        Print(db.mySide and "leaving out the other side's services." or "showing both sides.")
    elseif msg == "mine" then
        db.mine = not db.mine
        Print(db.mine and "only trainers that are of use to you." or "all trainers.")
    elseif msg == "forget" then
        if UI.Confirm("forget the chests you have opened", true) then
            wipe(db.opened)
            Print("all chests are unopened again.")
        end
    elseif msg == "" then
        if WorldMapFrame:IsShown() and menu:IsShown() then
            menu:Hide()
        else
            ShowUIPanel(WorldMapFrame)
            menu:Show()
        end
    else
        for _, layer in ipairs(LAYERS) do
            if layer[1] == msg then
                db.on[msg] = not db.on[msg]
                Print(layer[2] .. " " .. (db.on[msg] and "on." or "off."))
                return
            end
        end
        Print("/layers  (opens the map menu) | side | mine | forget")
        Print("/layers flight | inn | mail | repair | bank | auction | stable | class | profession | door | fish | craft | chest")
    end
end
