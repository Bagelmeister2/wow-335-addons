-- LodeMap: ore locations on the world map for 3.3.5a.
-- Sources: nodes you mine yourself, plus pfQuest's database if it is installed.

local ADDON = "LodeMap"
local MINING_SPELL = 2575
local MERGE_DISTANCE = 0.006   -- fraction of map width; closer nodes are the same one
local HOVER_PIXELS = 9

-- key, English name fragments, dot colour, object ids. Order is legend order;
-- fragments are tested in order, so "Truesilver" must come before "Silver".
local ORES = {
    { "Copper",     { "copper" },              { 0.90, 0.50, 0.20 }, { 1731, 2055, 3763, 103713, 181248 } },
    { "Tin",        { "tin vein" },            { 0.75, 0.75, 0.65 }, { 1732, 2054, 3764, 103711, 181249 } },
    { "Truesilver", { "truesilver" },          { 0.45, 0.75, 1.00 }, { 2047, 123309, 150081, 181108 } },
    { "Silver",     { "silver" },              { 0.95, 0.95, 1.00 }, { 1733, 73940, 105569 } },
    { "Dark Iron",  { "dark iron" },           { 0.65, 0.25, 0.20 }, { 165658 } },
    { "Fel Iron",   { "fel iron" },            { 0.45, 0.80, 0.35 }, { 181555 } },
    { "Iron",       { "iron" },                { 0.60, 0.55, 0.50 }, { 1735, 73939 } },
    { "Gold",       { "gold" },                { 1.00, 0.85, 0.10 }, { 1734, 73941, 150080, 181109 } },
    { "Mithril",    { "mithril" },             { 0.35, 0.60, 0.75 }, { 2040, 123310, 150079, 176645 } },
    { "Thorium",    { "thorium" },             { 0.25, 0.85, 0.75 }, { 324, 123848, 150082, 175404, 176643, 177388, 180215 } },
    { "Adamantite", { "adamantite" },          { 0.55, 0.65, 0.95 }, { 181556, 181569, 181570 } },
    { "Khorium",    { "khorium" },             { 0.95, 0.55, 0.85 }, { 181557 } },
    { "Cobalt",     { "cobalt" },              { 0.20, 0.45, 1.00 }, { 189978, 189979 } },
    { "Saronite",   { "saronite" },            { 0.30, 0.90, 0.30 }, { 189980, 189981, 195036 } },
    { "Titanium",   { "titanium" },            { 1.00, 0.40, 0.40 }, { 191133 } },
    { "Other",      {},                        { 0.80, 0.40, 0.95 }, {} },
}

local oreByKey, oreByObject = {}, {}
for i, def in ipairs(ORES) do
    local ore = { key = def[1], fragments = def[2], color = def[3], order = i }
    oreByKey[ore.key] = ore
    ORES[i] = ore
    for _, id in ipairs(def[4]) do oreByObject[id] = ore end
end

local db
local overlay, legend, hover
local dots, rows = {}, {}
local nodes, visible = {}, {}
local dirty = true
local drawnWidth
local pending                   -- name of the node being mined
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffLodeMap|r: " .. msg)
end

---------------------------------------------------------------------------
-- pfQuest (optional): zone name -> list of { x, y, ore, name }
---------------------------------------------------------------------------

local external       -- built on first use
local externalCount = 0
local oreByLocalName = {}

local function LoadExternal()
    if external then return end
    external = {}
    local pf = rawget(_G, "pfDB")
    if type(pf) ~= "table" then return end
    local objects = pf.objects and pf.objects.data
    local names = pf.objects and pf.objects.loc or {}
    local zones = pf.zones and pf.zones.loc
    if type(objects) ~= "table" or type(zones) ~= "table" then return end

    local ids = {}
    for _, metaKey in ipairs({ "meta", "meta-tbc", "meta-wotlk" }) do
        local mines = pf[metaKey] and pf[metaKey].mines
        if type(mines) == "table" then
            for id in pairs(mines) do ids[math.abs(id)] = true end
        end
    end
    for id in pairs(oreByObject) do ids[id] = true end

    for id in pairs(ids) do
        local ore = oreByObject[id] or oreByKey.Other
        local name = type(names[id]) == "string" and names[id] or ore.key
        oreByLocalName[name] = ore
        local entry = objects[id]
        if type(entry) == "table" and type(entry.coords) == "table" then
            for _, c in pairs(entry.coords) do
                local zone = zones[c[3]]
                if zone and c[1] and c[2] then
                    external[zone] = external[zone] or {}
                    table.insert(external[zone], { x = c[1] / 100, y = c[2] / 100, ore = ore, name = name })
                    externalCount = externalCount + 1
                end
            end
        end
    end
end

local function OreFromName(name)
    if oreByLocalName[name] then return oreByLocalName[name] end
    local lower = string.lower(name)
    for _, ore in ipairs(ORES) do
        for _, fragment in ipairs(ore.fragments) do
            if string.find(lower, fragment, 1, true) then return ore end
        end
    end
    return oreByKey.Other
end

---------------------------------------------------------------------------
-- Map helpers
---------------------------------------------------------------------------

local function ShownZoneName()
    local continent, zone = GetCurrentMapContinent(), GetCurrentMapZone()
    if not continent or continent < 1 or not zone or zone < 1 then return nil end
    return (select(zone, GetMapZones(continent)))
end

-- Recorded nodes are keyed by map file, which is the same in every language.
local function ShownMapKey()
    local file = GetMapInfo()
    if not file or not ShownZoneName() then return nil end
    return file .. ":" .. (GetCurrentMapDungeonLevel() or 0)
end

-- Map art is 3:2, so vertical distances are scaled to match horizontal ones.
local function DistanceSquared(ax, ay, bx, by)
    local dx, dy = ax - bx, (ay - by) * 2 / 3
    return dx * dx + dy * dy
end

local function FindNear(list, x, y, ore)
    for _, node in ipairs(list) do
        if node.ore == ore and DistanceSquared(node.x, node.y, x, y) < MERGE_DISTANCE ^ 2 then
            return node
        end
    end
end

---------------------------------------------------------------------------
-- Recording
---------------------------------------------------------------------------

local function RecordNode(name)
    if not WorldMapFrame:IsShown() then SetMapToCurrentZone() end
    local zone, key = ShownZoneName(), ShownMapKey()
    -- While another zone is on display the position would be wrong.
    if not key or zone ~= GetRealZoneText() then return end
    local x, y = GetPlayerMapPosition("player")
    if not x or (x == 0 and y == 0) then return end

    LoadExternal()
    local ore = OreFromName(name)
    local map = db.maps[key]
    if not map then
        map = { zone = zone, nodes = {} }
        db.maps[key] = map
    end
    local known = FindNear(map.nodes, x, y, ore.key)
    if known then
        known.count = known.count + 1
        known.name = name
    else
        table.insert(map.nodes, { x = x, y = y, ore = ore.key, name = name, count = 1 })
    end
    dirty = true
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local function CollectNodes()
    wipe(nodes)
    LoadExternal()
    local key, zone = ShownMapKey(), ShownZoneName()
    if not key then return end
    local map = db.maps[key]
    if map then
        for _, n in ipairs(map.nodes) do
            nodes[#nodes + 1] = { x = n.x, y = n.y, ore = oreByKey[n.ore] or oreByKey.Other,
                                  name = n.name, count = n.count }
        end
    end
    local own = #nodes
    for _, n in ipairs(external[zone] or {}) do
        local duplicate = false
        for i = 1, own do
            if nodes[i].ore == n.ore
                and DistanceSquared(nodes[i].x, nodes[i].y, n.x, n.y) < MERGE_DISTANCE ^ 2 then
                duplicate = true
                break
            end
        end
        if not duplicate then nodes[#nodes + 1] = n end
    end
end

local function GetDot(i)
    local dot = dots[i]
    if not dot then
        dot = { edge = overlay:CreateTexture(nil, "ARTWORK"), fill = overlay:CreateTexture(nil, "OVERLAY") }
        dot.edge:SetTexture(0, 0, 0, 0.9)
        dot.fill:SetPoint("CENTER", dot.edge, "CENTER")
        dots[i] = dot
    end
    return dot
end

local function GetRow(i)
    local row = rows[i]
    if row then return row end
    row = CreateFrame("Button", nil, legend)
    row:SetHeight(14)
    row:SetPoint("TOPLEFT", legend, "TOPLEFT", 4, -4 - (i - 1) * 14)
    row:SetPoint("RIGHT", legend, "RIGHT", -4, 0)
    row.swatch = row:CreateTexture(nil, "ARTWORK")
    row.swatch:SetWidth(8)
    row.swatch:SetHeight(8)
    row.swatch:SetPoint("LEFT", 2, 0)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 15, 0)
    row:SetScript("OnClick", function(self)
        if self.ore then
            db.hidden[self.ore.key] = not db.hidden[self.ore.key] or nil
        else
            db.shown = not db.shown
        end
        dirty = true
    end)
    rows[i] = row
    return row
end

local function MapWidth()
    return WorldMapDetailFrame:GetWidth() * WorldMapDetailFrame:GetEffectiveScale()
        / overlay:GetEffectiveScale()
end

local function Redraw()
    dirty = false
    CollectNodes()
    drawnWidth = MapWidth()
    local width = drawnWidth
    local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()

    wipe(visible)
    local counts = {}
    for _, node in ipairs(nodes) do
        counts[node.ore.key] = (counts[node.ore.key] or 0) + 1
        if db.shown and not db.hidden[node.ore.key] then
            visible[#visible + 1] = node
            local dot = GetDot(#visible)
            dot.edge:SetWidth(db.size + 2)
            dot.edge:SetHeight(db.size + 2)
            dot.fill:SetWidth(db.size)
            dot.fill:SetHeight(db.size)
            dot.fill:SetTexture(node.ore.color[1], node.ore.color[2], node.ore.color[3], 1)
            dot.edge:ClearAllPoints()
            dot.edge:SetPoint("CENTER", overlay, "TOPLEFT", node.x * width, -node.y * height)
            dot.edge:Show()
            dot.fill:Show()
        end
    end
    for i = #visible + 1, #dots do
        dots[i].edge:Hide()
        dots[i].fill:Hide()
    end

    if not ShownMapKey() then
        legend:Hide()
        return
    end
    local used = 1
    local header = GetRow(1)
    header.ore = nil
    header.swatch:SetTexture(0, 0, 0, 0)
    header.text:SetText(#nodes == 0 and "No ore known here yet"
        or string.format("%s ore (%d)", db.shown and "Hide" or "Show", #nodes))
    if db.shown then
        for _, ore in ipairs(ORES) do
            if counts[ore.key] then
                used = used + 1
                local row = GetRow(used)
                local off = db.hidden[ore.key]
                row.ore = ore
                row.swatch:SetTexture(ore.color[1], ore.color[2], ore.color[3], off and 0.25 or 1)
                row.text:SetText((off and "|cff808080" or "|cffffffff")
                    .. ore.key .. " (" .. counts[ore.key] .. ")|r")
                row:Show()
            end
        end
    end
    header:Show()
    for i = used + 1, #rows do rows[i]:Hide() end
    legend:SetHeight(8 + used * 14)
    legend:Show()
end

local function UpdateHover()
    local scale = overlay:GetEffectiveScale()
    local left, top = WorldMapDetailFrame:GetLeft(), WorldMapDetailFrame:GetTop()
    if not left or #visible == 0 then
        hover:Hide()
        return
    end
    local mapScale = WorldMapDetailFrame:GetEffectiveScale()
    local cx, cy = GetCursorPosition()
    local px, py = (cx - left * mapScale) / scale, (top * mapScale - cy) / scale
    local width = drawnWidth
    local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()
    local best, bestDistance = nil, HOVER_PIXELS ^ 2
    for _, node in ipairs(visible) do
        local dx, dy = node.x * width - px, node.y * height - py
        local d = dx * dx + dy * dy
        if d < bestDistance then best, bestDistance = node, d end
    end
    if not best then
        hover:Hide()
        return
    end
    hover.text:SetText(string.format("%s  %.1f, %.1f%s", best.name, best.x * 100, best.y * 100,
        best.count and ("  (mined " .. best.count .. "x)") or ""))
    hover:SetWidth(hover.text:GetStringWidth() + 12)
    hover:ClearAllPoints()
    -- Flip sides near the right edge so the label stays on the map.
    if px > width * 0.6 then
        hover:SetPoint("BOTTOMRIGHT", overlay, "TOPLEFT", px - 8, -py + 8)
    else
        hover:SetPoint("BOTTOMLEFT", overlay, "TOPLEFT", px + 12, -py + 8)
    end
    hover:Show()
end

local function CreateOverlay()
    overlay = CreateFrame("Frame", "LodeMapOverlay", WorldMapFrame)
    overlay:SetPoint("TOPLEFT", WorldMapDetailFrame, "TOPLEFT")
    overlay:SetPoint("BOTTOMRIGHT", WorldMapDetailFrame, "BOTTOMRIGHT")

    legend = CreateFrame("Frame", "LodeMapLegend", overlay)
    legend:SetWidth(140)
    legend:SetPoint("TOPLEFT", overlay, "TOPLEFT", 6, -6)
    local bg = legend:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(legend)
    bg:SetTexture(0, 0, 0, 0.6)

    hover = CreateFrame("Frame", nil, overlay)
    hover:SetHeight(18)
    local hoverBg = hover:CreateTexture(nil, "BACKGROUND")
    hoverBg:SetAllPoints(hover)
    hoverBg:SetTexture(0, 0, 0, 0.85)
    hover.text = hover:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hover.text:SetPoint("CENTER")
    hover:Hide()

    local since = 1
    overlay:SetScript("OnShow", function() dirty = true end)
    overlay:SetScript("OnUpdate", function(self, elapsed)
        since = since + elapsed
        if since < 0.05 then return end
        since = 0
        local level = WorldMapPOIFrame:GetFrameLevel() + 2
        if self:GetFrameLevel() ~= level then
            self:SetFrameLevel(level)
            legend:SetFrameLevel(level + 1)
            for _, row in ipairs(rows) do row:SetFrameLevel(level + 2) end
            hover:SetFrameLevel(level + 4)
        end
        if dirty or math.abs(MapWidth() - drawnWidth) > 0.5 then Redraw() end
        UpdateHover()
    end)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, spell, _, target)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(LodeMapDB) ~= "table" then LodeMapDB = {} end
        db = LodeMapDB
        if type(db.maps) ~= "table" then db.maps = {} end
        if type(db.hidden) ~= "table" then db.hidden = {} end
        if db.shown == nil then db.shown = true end
        db.size = db.size or 6
    elseif event == "PLAYER_LOGIN" then
        CreateOverlay()
        core:RegisterEvent("WORLD_MAP_UPDATE")
        core:RegisterEvent("UNIT_SPELLCAST_SENT")
        core:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    elseif event == "WORLD_MAP_UPDATE" then
        dirty = true
    elseif arg1 == "player" and spell == GetSpellInfo(MINING_SPELL) then
        if event == "UNIT_SPELLCAST_SENT" then
            pending = target
        elseif pending then
            if pending ~= "" then RecordNode(pending) end
            pending = nil
        end
    end
end)

local function ListZones(query)
    LoadExternal()
    local ore
    for _, candidate in ipairs(ORES) do
        if string.lower(candidate.key) == query then ore = candidate end
    end
    if not ore then
        Print("unknown ore. Try copper, tin, iron, mithril, thorium, cobalt, saronite, titanium...")
        return
    end
    local best = {}
    for zone, list in pairs(external) do
        for _, n in ipairs(list) do
            if n.ore == ore then best[zone] = (best[zone] or 0) + 1 end
        end
    end
    for _, map in pairs(db.maps) do
        local own = 0
        for _, n in ipairs(map.nodes) do
            if n.ore == ore.key then own = own + 1 end
        end
        -- Your own nodes mostly repeat pfQuest's, so take the larger count.
        if own > (best[map.zone] or 0) then best[map.zone] = own end
    end
    local list = {}
    for zone, count in pairs(best) do list[#list + 1] = { zone, count } end
    table.sort(list, function(a, b)
        if a[2] == b[2] then return a[1] < b[1] end
        return a[2] > b[2]
    end)
    if #list == 0 then Print("no " .. ore.key .. " locations are known yet.") end
    for i = 1, math.min(#list, 8) do
        Print(string.format("%s: %s (%d)", ore.key, list[i][1], list[i][2]))
    end
end

SLASH_LODEMAP1 = "/lode"
SlashCmdList["LODEMAP"] = function(msg)
    local cmd, arg = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "toggle" then
        db.shown = not db.shown
        dirty = true
        Print("ore dots " .. (db.shown and "on." or "off."))
    elseif cmd == "find" and arg ~= "" then
        ListZones(arg)
    elseif cmd == "size" then
        local n = tonumber(arg)
        if n and n >= 3 and n <= 16 then
            db.size = math.floor(n)
            dirty = true
            Print("dot size = " .. db.size)
        else
            Print("size must be between 3 and 16.")
        end
    elseif cmd == "stats" then
        LoadExternal()
        local own = 0
        for _, map in pairs(db.maps) do own = own + #map.nodes end
        Print(own .. " nodes recorded by you, " .. externalCount .. " read from pfQuest.")
    else
        Print("/lode find <ore> | toggle | size <3-16> | stats")
    end
end
