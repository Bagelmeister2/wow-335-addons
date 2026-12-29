-- The world map part shared by LodeMap (ore) and BloomMap (herbs).
-- The original is tools/ui/NodeMap.lua. Run tools/ui/copy_style.sh after changing it.
--
-- Spots come from Nodes.lua, which holds every spawn in AzerothCore's database,
-- and from what you gather yourself.

local ADDON, UI = ...

local MERGE_DISTANCE = 0.006   -- fraction of map width; closer spots are the same one
local HOVER_PIXELS = 9

-- what: { word, noun, action, spell, skill, db, slash, side, colors, icons, size, example }
function UI.NodeMap(what)
    local db
    local kinds, byName = {}, {}
    for i, entry in ipairs(UI.kinds) do
        local kind = { name = entry[1], skill = entry[2], item = entry[3], order = i, lower = string.lower(entry[1]), color = what.colors and what.colors[entry[1]] or { 1, 0.82, 0 } }
        kinds[i], byName[kind.name] = kind, kind
    end
    local other = { name = "Other", skill = 0, order = #kinds + 1, color = { 0.80, 0.40, 0.95 } }
    kinds[#kinds + 1], byName.Other = other, other
    local longest = {}          -- "Truesilver" is tried before "Silver"
    for i, kind in ipairs(kinds) do longest[i] = kind end
    table.sort(longest, function(a, b) return #a.name > #b.name end)

    local overlay, legend, hover
    local dots, rows, nodes, visible, unpacked = {}, {}, {}, {}, {}
    local dirty, drawnWidth, pending = true, nil, nil
    local core = CreateFrame("Frame")

    local function Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ff" .. ADDON .. "|r: " .. msg) end

    -- The kind of an object from its name. The item's name helps in other languages.
    local function KindOf(name)
        local lower = string.lower(name)
        for _, kind in ipairs(longest) do
            if kind ~= other and (string.find(lower, kind.lower, 1, true) or GetItemInfo(kind.item) == name) then return kind end
        end
        return other
    end

    -- Your skill, or nil if you do not have the profession.
    local function Skill()
        local wanted = GetSpellInfo(what.skill)
        for i = 1, GetNumSkillLines() do
            local name, header, _, rank, _, bonus = GetSkillLineInfo(i)
            if not header and name == wanted then return rank + (bonus or 0) end
        end
    end

    -----------------------------------------------------------------------
    -- The map
    -----------------------------------------------------------------------

    local function ShownZoneName()
        local continent, zone = GetCurrentMapContinent(), GetCurrentMapZone()
        if not continent or continent < 1 or not zone or zone < 1 then return nil end
        return (select(zone, GetMapZones(continent)))
    end

    -- Your own spots are kept by map file, which is the same in every language.
    local function ShownMap()
        local file = GetMapInfo()
        if not file or not ShownZoneName() then return nil end
        return file, file .. ":" .. (GetCurrentMapDungeonLevel() or 0)
    end

    -- Map art is 3:2, so vertical distances are scaled to match horizontal ones.
    local function Near(ax, ay, bx, by)
        local dx, dy = ax - bx, (ay - by) * 2 / 3
        return dx * dx + dy * dy < MERGE_DISTANCE ^ 2
    end

    -- The database spots of a map: { x, y, kind }.
    local function Spots(file)
        local list = unpacked[file]
        if not list then
            list = {}
            local zone = UI.zones[file]
            for name, text in pairs(zone and zone[2] or {}) do
                for x, y in string.gmatch(text, "(%d%d%d)(%d%d%d)") do list[#list + 1] = { x = x / 1000, y = y / 1000, kind = byName[name] } end
            end
            unpacked[file] = list
        end
        return list
    end

    local function Record(name)
        if not WorldMapFrame:IsShown() then SetMapToCurrentZone() end
        local zone, _, key = ShownZoneName(), ShownMap()
        -- While another zone is on display the position would be wrong.
        if not key or zone ~= GetRealZoneText() then return end
        local x, y = GetPlayerMapPosition("player")
        if not x or (x == 0 and y == 0) then return end
        local kind, map = KindOf(name), db.maps[key]
        if not map then
            map = { zone = zone, nodes = {} }
            db.maps[key] = map
        end
        dirty = true
        for _, node in ipairs(map.nodes) do
            if node.ore == kind.name and Near(node.x, node.y, x, y) then
                node.count, node.name = node.count + 1, name
                return
            end
        end
        table.insert(map.nodes, { x = x, y = y, ore = kind.name, name = name, count = 1 })
    end

    local function CollectNodes()
        wipe(nodes)
        local file, key = ShownMap()
        if not file then return end
        for _, n in ipairs(db.maps[key] and db.maps[key].nodes or {}) do
            nodes[#nodes + 1] = { x = n.x, y = n.y, kind = byName[n.ore] or other, name = n.name, count = n.count }
        end
        local own = #nodes
        for _, n in ipairs(Spots(file)) do
            local known = false
            for i = 1, own do known = known or nodes[i].kind == n.kind and Near(nodes[i].x, nodes[i].y, n.x, n.y) end
            if not known then nodes[#nodes + 1] = n end
        end
        -- Many spots grow one of several kinds. The one that needs the least skill is drawn last, on top.
        table.sort(nodes, function(a, b)
            if a.kind ~= b.kind then return a.kind.order > b.kind.order end
            if a.x ~= b.x then return a.x < b.x end
            return a.y < b.y
        end)
    end

    -----------------------------------------------------------------------
    -- Drawing
    -----------------------------------------------------------------------

    local function Paint(texture, kind, alpha)
        local icon = db.icons and kind.item and GetItemIcon(kind.item)
        if icon then
            texture:SetTexture(icon)
            texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        else
            texture:SetTexture(kind.color[1], kind.color[2], kind.color[3], 1)
        end
        texture:SetAlpha(alpha or 1)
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
        row:SetPoint("TOPLEFT", legend, "TOPLEFT", 5, -5 - (i - 1) * 14)
        row:SetPoint("RIGHT", legend, "RIGHT", -5, 0)
        row.swatch = row:CreateTexture(nil, "ARTWORK")
        row.swatch:SetPoint("CENTER", row, "LEFT", 7, 0)
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 16, 0)
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        row:SetScript("OnClick", function(self)
            if self.kind then
                db.hidden[self.kind.name] = not db.hidden[self.kind.name] or nil
            else
                db.shown = not db.shown
            end
            dirty = true
        end)
        rows[i] = row
        return row
    end

    local function MapWidth() return WorldMapDetailFrame:GetWidth() * WorldMapDetailFrame:GetEffectiveScale() / overlay:GetEffectiveScale() end

    local function Redraw()
        dirty = false
        CollectNodes()
        drawnWidth = MapWidth()
        local width = drawnWidth
        local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()
        local skill, counts = Skill(), {}
        local function TooHard(kind) return kind.skill > (skill or 0) end

        wipe(visible)
        for _, node in ipairs(nodes) do
            counts[node.kind.name] = (counts[node.kind.name] or 0) + 1
            if db.shown and not db.hidden[node.kind.name] and not (db.mine and TooHard(node.kind)) then
                visible[#visible + 1] = node
                local dot = GetDot(#visible)
                dot.edge:SetWidth(db.size + 2)
                dot.edge:SetHeight(db.size + 2)
                dot.fill:SetWidth(db.size)
                dot.fill:SetHeight(db.size)
                Paint(dot.fill, node.kind)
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

        -- With MapLayers, its menu turns this back on, so the list can go too.
        if not ShownMap() or not db.shown and rawget(_G, "MapLayersMenu") then
            legend:Hide()
            return
        end
        local used = 1
        local header = GetRow(1)
        header.kind = nil
        header.swatch:Hide()
        header.text:SetText(#nodes == 0 and "No " .. what.noun .. " known here" or string.format("%s %s (%d)", db.shown and "Hide" or "Show", what.noun, #nodes))
        if db.shown then
            for _, kind in ipairs(kinds) do
                if counts[kind.name] then
                    used = used + 1
                    local row = GetRow(used)
                    local off = db.hidden[kind.name] or db.mine and TooHard(kind)
                    row.kind = kind
                    row.swatch:SetWidth(db.icons and 12 or 8)
                    row.swatch:SetHeight(db.icons and 12 or 8)
                    Paint(row.swatch, kind, off and 0.25 or 1)
                    row.swatch:Show()
                    row.text:SetText((off and "|cff808080" or skill and TooHard(kind) and "|cffff6060" or "|cffffffff") .. kind.name .. " (" .. counts[kind.name] .. ")|r"
                        .. (skill and TooHard(kind) and "|cff9d9d9d " .. kind.skill .. "|r" or ""))
                    row:Show()
                end
            end
        end
        header:Show()
        for i = used + 1, #rows do rows[i]:Hide() end
        legend:SetHeight(10 + used * 14)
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
        local best, bestDistance = nil, math.max(HOVER_PIXELS, db.size * 0.7) ^ 2
        for _, node in ipairs(visible) do
            local dx, dy = node.x * width - px, node.y * height - py
            local d = dx * dx + dy * dy
            if d <= bestDistance then best, bestDistance = node, d end      -- at a shared spot, the one on top
        end
        if not best then
            hover:Hide()
            return
        end
        local name, seen = best.name or best.kind.name, { [best.kind] = true }
        for i = #visible, 1, -1 do
            local node = visible[i]
            if not seen[node.kind] and math.abs(node.x - best.x) < 0.0015 and math.abs(node.y - best.y) < 0.0015 then
                seen[node.kind] = true
                name = name .. " or " .. node.kind.name
            end
        end
        hover.text:SetText(string.format("%s  %.1f, %.1f%s%s", name, best.x * 100, best.y * 100,
            best.kind.skill > 1 and "  skill " .. best.kind.skill or "", best.count and "  (" .. what.action .. " " .. best.count .. "x)" or ""))
        hover:SetWidth(hover.text:GetStringWidth() + 14)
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
        overlay = CreateFrame("Frame", ADDON .. "Overlay", WorldMapFrame)
        overlay:SetPoint("TOPLEFT", WorldMapDetailFrame, "TOPLEFT")
        overlay:SetPoint("BOTTOMRIGHT", WorldMapDetailFrame, "BOTTOMRIGHT")

        -- LodeMap's list is on the left and BloomMap's on the right, so both fit.
        legend = CreateFrame("Frame", ADDON .. "Legend", overlay)
        legend:SetWidth(158)
        legend:SetPoint("TOP" .. what.side, overlay, "TOP" .. what.side, what.side == "LEFT" and 6 or -6, -6)
        hover = CreateFrame("Frame", nil, overlay)
        hover:SetHeight(22)
        for _, frame in ipairs({ legend, hover }) do
            frame:SetBackdrop(UI.INSET)
            frame:SetBackdropColor(0.03, 0.03, 0.03, 0.8)
            frame:SetBackdropBorderColor(0.6, 0.55, 0.48)
        end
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

    -----------------------------------------------------------------------
    -- Events and commands
    -----------------------------------------------------------------------

    core:RegisterEvent("ADDON_LOADED")
    core:RegisterEvent("PLAYER_LOGIN")
    core:SetScript("OnEvent", function(_, event, arg1, spell, _, target)
        if event == "ADDON_LOADED" then
            if arg1 ~= ADDON then return end
            if type(_G[what.db]) ~= "table" then _G[what.db] = {} end
            db = _G[what.db]
            db.maps, db.hidden = db.maps or {}, db.hidden or {}
            if db.shown == nil then db.shown = true end
            if db.icons == nil then db.icons = what.icons end
            db.size = db.size or what.size
        elseif event == "PLAYER_LOGIN" then
            CreateOverlay()
            UI.Options(ADDON, what.about, what.slash, db, { { "Show " .. what.noun .. " on the world map", "shown", "toggle" },
                { "Only what my skill is high enough for", "mine", "skill" }, { "Use item icons instead of colored dots", "icons", "icons" } })
            for _, name in ipairs({ "WORLD_MAP_UPDATE", "UNIT_SPELLCAST_SENT", "UNIT_SPELLCAST_SUCCEEDED", "SKILL_LINES_CHANGED" }) do core:RegisterEvent(name) end
        elseif event == "WORLD_MAP_UPDATE" or event == "SKILL_LINES_CHANGED" then
            dirty = true
        elseif arg1 == "player" and spell == GetSpellInfo(what.spell) then
            if event == "UNIT_SPELLCAST_SENT" then
                pending = target
            elseif pending then
                if pending ~= "" then Record(pending) end
                pending = nil
            end
        end
    end)

    local function ListZones(query)
        local kind
        for _, candidate in ipairs(kinds) do
            if candidate ~= other and (candidate.lower == query or not kind and string.find(candidate.lower, query, 1, true)) then kind = candidate end
        end
        if not kind then
            Print("unknown " .. what.word .. ". Try " .. what.example .. ".")
            return
        end
        local best = {}
        for _, zone in pairs(UI.zones) do
            local text = zone[2][kind.name]
            if text then best[zone[1]] = #text / 6 end
        end
        for _, map in pairs(db.maps) do
            local own = 0
            for _, n in ipairs(map.nodes) do
                if n.ore == kind.name then own = own + 1 end
            end
            -- Your own spots mostly repeat the database's, so the larger count is taken.
            if own > (best[map.zone] or 0) then best[map.zone] = own end
        end
        local list = {}
        for zone, count in pairs(best) do list[#list + 1] = { zone, count } end
        table.sort(list, function(a, b)
            if a[2] == b[2] then return a[1] < b[1] end
            return a[2] > b[2]
        end)
        Print(kind.name .. (kind.skill > 1 and ", skill " .. kind.skill or "") .. (#list == 0 and ": no places known." or ":"))
        for i = 1, math.min(#list, 8) do Print(string.format("%s (%d)", list[i][1], list[i][2])) end
    end

    SlashCmdList[string.upper(ADDON)] = function(msg)
        local cmd, rest = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
        dirty = true
        if cmd == "toggle" then
            db.shown = not db.shown
            Print(what.noun .. " " .. (db.shown and "on." or "off."))
        elseif cmd == "skill" then
            db.mine = not db.mine
            Print(db.mine and "showing only what your skill is high enough for." or "showing everything.")
        elseif cmd == "icons" then
            db.icons = not db.icons
            Print(db.icons and "item icons." or "colored dots.")
        elseif cmd == "find" and rest ~= "" then
            ListZones(rest)
        elseif cmd == "size" then
            local n = tonumber(rest)
            if n and n >= 3 and n <= 24 then
                db.size = math.floor(n)
                Print("size = " .. db.size)
            else
                Print("size must be between 3 and 24.")
            end
        elseif cmd == "stats" then
            local own, all = 0, 0
            for _, map in pairs(db.maps) do own = own + #map.nodes end
            for _, zone in pairs(UI.zones) do
                for _, text in pairs(zone[2]) do all = all + #text / 6 end
            end
            Print(own .. " places recorded by you, " .. all .. " from the database.")
        else
            Print(what.slash .. " find <" .. what.word .. "> | toggle | skill | icons | size <3-24> | stats")
        end
    end
end
