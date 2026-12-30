-- The page of a boss: a turning picture, its health, and what it casts and when.

local _, UI = ...
local Color = UI.Color
local TAGS = { I = { "40ff40", "Can be interrupted" }, M = { "60a0ff", "Magic" }, C = { "b060ff", "Curse" }, P = { "30c050", "Poison" }, D = { "c09040", "Disease" },
    E = { "ff6060", "Enrage" }, B = { "ff6060", "Bleed" } }
local PICTURE = 192             -- width of the picture

local function Capital(text) return (string.gsub(text, "^%l", string.upper)) end

local function Commas(number)
    local text = tostring(number)
    while true do
        local more, count = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
        if count == 0 then return more end
        text = more
    end
end

-- The number for a difficulty from "1,2,3,4". Without one of its own, the first counts.
local function Pick(list, mode)
    local first
    local n = 0
    for value in string.gmatch(list, "%d+") do
        n = n + 1
        first = first or value
        if n == mode then return tonumber(value) end
    end
    return tonumber(first)
end

-- "25-player Heroic" -> 4. The order is that of the game: normal and heroic, or 10, 25, 10 heroic, 25 heroic.
local function Number(difficulty, raid)
    difficulty = difficulty or ""
    local heroic = string.find(difficulty, "Heroic", 1, true)
    if not raid then return heroic and 2 or 1 end
    return (string.find(difficulty, "^25") and 2 or 1) + (heroic and 2 or 0)
end

-- What the page shows, from the top: headings { creature, name, ... } and spells { spell, name, ... }.
function UI.ReadBoss(key, difficulty, raid)
    local mode, list = Number(difficulty, raid), {}
    local heroic = raid and mode > 2 or not raid and mode == 2
    for line in string.gmatch(UI.journal[key] or "", "[^\n]+") do
        local kind = string.sub(line, 1, 1)
        if kind == "=" or kind == "+" then
            local id, name, level, family, health = UI.Split(string.sub(line, 2))
            list[#list + 1] = { creature = tonumber(id), name = name, add = kind == "+", level = level, family = family, health = Pick(health, mode) }
        else
            local ids, when, who, only = UI.Split(line)
            if only == "" or (only == "H") == (heroic and true or false) then
                local id = Pick(ids, mode)
                local flags, cast, text = UI.Split(UI.spells[id])
                local name, _, icon = GetSpellInfo(id)
                list[#list + 1] = { spell = id, name = name or "Spell " .. id, icon = icon, when = when, who = who, only = only, flags = flags, cast = cast, text = text }
            end
        end
    end
    return list
end

function UI.BossPage(window, left, top, width, height)
    local page = {}
    local frame = CreateFrame("Frame", nil, window)
    frame:SetPoint("TOPLEFT", left, top)
    frame:SetWidth(width)
    frame:SetHeight(height)
    frame:EnableMouseWheel(true)
    page.frame = frame

    -- The picture
    UI.Panel(frame, 0, 0, PICTURE, height - 92, true)
    local model = UI.Creature(frame, 5, -5, PICTURE - 10, height - 102)
    local zoom = 1
    model:EnableMouseWheel(true)
    model:SetScript("OnMouseWheel", function(self, delta)
        zoom = math.max(0.3, math.min(3, zoom * (delta > 0 and 1.15 or 1 / 1.15)))
        self:SetModelScale(zoom)
    end)
    local title = UI.Text(frame, "GameFontNormal", 2, -(height - 84), PICTURE - 4, "CENTER")
    local facts = UI.Lines(frame, nil, 2, -(height - 68), PICTURE - 4, 42)
    facts:SetJustifyH("CENTER")
    UI.Text(frame, "GameFontDisableSmall", 2, -(height - 16), PICTURE - 4, "CENTER"):SetText("Drag to turn, wheel to zoom")

    local function Look(entry)
        zoom = 1
        model:SetModelScale(1)
        model.Look(entry.creature)
        title:SetText(entry.name)
        facts:SetText("Level " .. entry.level .. (entry.family ~= "" and " " .. entry.family or "") .. "\n" .. Commas(entry.health) .. " health")
    end

    -- The abilities
    local x, wide, room = PICTURE + 14, width - PICTURE - 14, height - 32
    UI.Panel(frame, x, 0, wide, room, true)
    local blocks, list, starts, at = {}, {}, { 1 }, 1        -- starts = the first entry of each page
    local position = UI.Label(frame)
    local closed = {}

    local function Block(i)
        local block = blocks[i]
        if block then return block end
        block = CreateFrame("Button", nil, frame)
        block:SetWidth(wide - 12)
        UI.Row(block)
        block.icon = block:CreateTexture(nil, "ARTWORK")
        block.icon:SetWidth(28)
        block.icon:SetHeight(28)
        block.icon:SetPoint("TOPLEFT", 3, -3)
        block.name = UI.Label(block, "GameFontNormal")
        block.name:SetPoint("TOPLEFT", 37, -3)
        block.tags = UI.Label(block, nil, "RIGHT")
        block.tags:SetPoint("TOPRIGHT", -4, -4)
        block.when = UI.Label(block)
        block.when:SetPoint("TOPLEFT", 37, -18)
        block.text = UI.Label(block)
        block.text:SetPoint("TOPLEFT", 37, -32)
        block.text:SetWidth(wide - 56)
        block.text:SetJustifyV("TOP")
        block.line = block:CreateTexture(nil, "BACKGROUND")
        block.line:SetTexture(0.45, 0.32, 0.12, 0.75)
        block.line:SetAllPoints(block)
        block:SetScript("OnClick", function(self)
            local entry = self.entry
            PlaySound("igMainMenuOptionCheckBoxOn")
            if entry.creature then
                Look(entry)
            elseif IsShiftKeyDown() then
                ChatEdit_InsertLink(GetSpellLink(entry.spell) or entry.name)
            else
                closed[entry.name] = not closed[entry.name]
                page.Draw()
            end
        end)
        block:SetScript("OnEnter", function(self)
            local entry = self.entry
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if entry.creature then
                GameTooltip:SetText(entry.name, 1, 0.82, 0)
                GameTooltip:AddLine("Click to see it.", 0.6, 0.6, 0.6)
            else
                GameTooltip:SetHyperlink("spell:" .. entry.spell)
                GameTooltip:AddLine("Click to fold it up, Shift-click to link it.", 0.6, 0.6, 0.6)
            end
            GameTooltip:Show()
        end)
        block:SetScript("OnLeave", function() GameTooltip:Hide() end)
        blocks[i] = block
        return block
    end

    -- Fills a block and returns its height.
    local function Fill(block, entry)
        block.entry = entry
        UI.SetShown(block.line, entry.creature)
        UI.SetShown(block.icon, entry.spell)
        block.name:ClearAllPoints()
        block.name:SetPoint("TOPLEFT", entry.spell and 37 or 5, -3)
        block.name:SetText(entry.name)
        if entry.creature then
            block.name:SetTextColor(1, 1, 1)
            block.tags:SetText(entry.add and Color("d8c8a0", "add") or "")
            block.when:SetText("")
            block.text:SetText("")
            return 18
        end
        block.name:SetTextColor(1, 0.82, 0)
        block.icon:SetTexture(entry.icon or UI.UNKNOWN_ICON)
        local tags = {}
        if entry.only == "H" then tags[1] = Color("ff9040", "Heroic") end
        for letter in string.gmatch(entry.flags, "%u") do tags[#tags + 1] = Color(TAGS[letter][1], TAGS[letter][2]) end
        if entry.cast ~= "" then tags[#tags + 1] = Color("b0b0b0", entry.cast) end
        block.tags:SetText(table.concat(tags, "  "))
        local when = entry.when ~= "" and Color("60c0ff", Capital(entry.when)) or Color("9d9d9d", "No fixed time")
        block.when:SetText(when .. (entry.who ~= "" and Color("d8c8a0", "   On " .. entry.who) or ""))
        local open = not closed[entry.name] and entry.text ~= ""
        block.text:SetText(open and entry.text or "")
        return 34 + (open and math.max(block.text:GetStringHeight(), 10) + 4 or 0)
    end

    function page.Draw()
        local used, down, i = 0, 5, starts[at]
        while list[i] do
            local block = Block(used + 1)
            local tall = Fill(block, list[i])
            -- A heading never stands alone at the end of a page.
            local after = list[i].creature and list[i + 1] and list[i + 1].spell and 50 or 0
            if used > 0 and down + tall + after > room - 4 then break end
            block:SetHeight(tall)
            block:ClearAllPoints()
            block:SetPoint("TOPLEFT", x + 6, -down)
            block:Show()
            used, down, i = used + 1, down + tall + 3, i + 1
        end
        for n = used + 1, #blocks do blocks[n]:Hide() end
        starts[at + 1] = list[i] and i or nil
        position:SetText(#list == 0 and "This fight has no boss to show" or page.spells == 0 and "It only uses normal attacks" or at == 1 and not starts[2] and "" or "Page " .. at .. (starts[at + 1] and ", more below" or ", the last"))
    end

    function page.Turn(way)
        if way > 0 and starts[at + 1] or way < 0 and at > 1 then
            at = at + way
            page.Draw()
        end
    end
    frame:SetScript("OnMouseWheel", function(_, delta) page.Turn(-delta) end)
    local previous = UI.PageButton(frame, "Prev", function() page.Turn(-1) end)
    previous:SetPoint("TOPLEFT", x, -room - 6)
    local following = UI.PageButton(frame, "Next", function() page.Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    position:SetPoint("LEFT", following, "RIGHT", 8, 0)

    local shown
    function page.Set(key, difficulty, raid)
        local new = key .. "~" .. (difficulty or "")
        if new == shown then return end
        shown, starts, at = new, { 1 }, 1
        wipe(closed)
        list = UI.ReadBoss(key, difficulty, raid)
        page.spells = 0
        local creatures = {}
        for _, entry in ipairs(list) do creatures[#creatures + 1] = entry.creature end
        UI.FetchCreatures(creatures)
        for _, entry in ipairs(list) do if entry.spell then page.spells = page.spells + 1 end end
        if list[1] then
            Look(list[1])
        else
            model.Look(nil)
            title:SetText("")
            facts:SetText("")
        end
        page.Draw()
    end
    return page
end
