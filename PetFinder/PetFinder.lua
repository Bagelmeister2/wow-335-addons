-- PetFinder: every beast a hunter can tame, and where it is, for 3.3.5a.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local GREEN, GRAY, GOLD, BLUE = "40ff40", "9d9d9d", "ffd100", "60c0ff"
local KINDS = { "All", "Ferocity", "Tenacity", "Cunning" }

local db
local window, search, familyList, beastList, model, titleText, infoText, placeList, buttons, marks = nil, nil, nil, nil, nil, nil, nil, nil, {}, nil
local families, beasts = {}, {}
local family, beast, kind = nil, nil, 1
local core = CreateFrame("Frame")

local function Load()
    for i, line in ipairs(UI.families) do
        local id, name, talents, food, abilities, icon = UI.Split(line)
        families[i] = { id = tonumber(id), name = name, talents = talents, food = food, abilities = abilities, icon = "Interface\\Icons\\" .. icon, count = 0 }
        families[families[i].id .. ""] = families[i]
    end
    for i, line in ipairs(UI.beasts) do
        local id, name, low, high, group, flags, places = UI.Split(line)
        beasts[i] = { id = tonumber(id), name = name, low = tonumber(low), high = tonumber(high), family = families[group], exotic = string.find(flags, "x", 1, true), elite = string.find(flags, "e", 1, true),
            rare = string.find(flags, "r", 1, true), packed = places }
        families[group].count = families[group].count + 1
        families[group].exotic = families[group].exotic or beasts[i].exotic
    end
    UI.beasts = nil
end

-- { file, how many, { { x, y }, ... } } for each zone, or { dungeon = name }
local function Places(entry)
    if not entry.places then
        entry.places = {}
        for part in string.gmatch(entry.packed, "[^;]+") do
            local file, count, spots = string.match(part, "^(%w+)=(%d+)=(.+)$")
            local place = file and { file = file, count = tonumber(count), spots = {} } or { dungeon = string.sub(part, 2) }
            for x, y in string.gmatch(spots or "", "(%d+):(%d+)") do table.insert(place.spots, { tonumber(x) / 1000, tonumber(y) / 1000 }) end
            table.insert(entry.places, place)
        end
    end
    return entry.places
end

local function Where(place) return place.dungeon or UI.ZoneName(place.file) end

local function LevelText(entry) return entry.low == entry.high and tostring(entry.low) or entry.low .. "-" .. entry.high end

local function Fits(entry, words)
    if family and entry.family ~= family then return false end
    if kind > 1 and entry.family.talents ~= KINDS[kind] then return false end
    if db.mine and entry.low > UnitLevel("player") then return false end
    if db.here then
        local here, found = GetRealZoneText(), false
        for _, place in ipairs(Places(entry)) do found = found or Where(place) == here end
        if not found then return false end
    end
    if #words == 0 then return true end
    local text = string.lower(entry.name .. " " .. entry.family.name .. (entry.exotic and " exotic" or "") .. (entry.rare and " rare" or "") .. (entry.elite and " elite" or ""))
    for _, place in ipairs(Places(entry)) do text = text .. " " .. string.lower(Where(place)) end
    for _, word in ipairs(words) do
        if not string.find(text, word, 1, true) then return false end
    end
    return true
end

local function MarkMap()
    local list = {}
    for _, place in ipairs(beast and Places(beast) or {}) do
        for _, spot in ipairs(place.spots or {}) do
            list[#list + 1] = { place.file, spot[1], spot[2], beast.name, beast.family.name .. ", level " .. LevelText(beast) }
        end
    end
    marks.Set(db.pins and list or {})
end

local function Refresh(keep)
    if not window:IsShown() then return end
    local words, shown, groups = search.Words(), {}, { { name = "All families" } }
    for _, entry in ipairs(beasts) do
        if Fits(entry, words) then shown[#shown + 1] = entry end
    end
    for _, entry in ipairs(families) do
        if kind == 1 or entry.talents == KINDS[kind] then groups[#groups + 1] = entry end
    end
    buttons.kind.label:SetText("Talents: " .. KINDS[kind])
    buttons.mine.label:SetText(db.mine and "Up to my level" or "Any level")
    buttons.here.label:SetText(db.here and "In this zone" or "In any zone")
    familyList.Set(groups, true)
    beastList.empty = "No beasts like that"
    beastList.Set(shown, keep)
    SetShown(buttons.map, beast and Places(beast)[1].file)
    if beast then
        model.Look(beast.id)
        titleText:SetText(beast.name)
        local lines = { "Level " .. LevelText(beast) .. " " .. beast.family.name .. ", " .. beast.family.talents,
            (beast.exotic and Color("ff8000", "Exotic: needs Beast Mastery with 51 points") or "") .. (beast.rare and Color(BLUE, beast.exotic and "  Rare spawn" or "Rare spawn") or "") .. (beast.elite and Color(GOLD, "  Elite") or ""),
            Color(GOLD, "Eats: ") .. string.lower(beast.family.food), Color(GOLD, "Learns: ") .. beast.family.abilities }
        if beast.low > UnitLevel("player") then table.insert(lines, 2, Color("ff6060", "Too high for you. A pet cannot be above your level.")) end
        infoText:SetText(string.gsub(table.concat(lines, "\n"), "\n\n", "\n"))
        placeList.Set(Places(beast), true)
    else
        titleText:SetText("")
        infoText:SetText("Pick a beast from the list.")
        placeList.Set({})
    end
end

local function Pick(entry)
    beast = entry
    MarkMap()
    Refresh(true)
end

local function CreateWindow()
    window = UI.Window(820, 520, db)
    search = UI.Search(window, "Search", 170, function() Refresh() end)
    buttons.kind = UI.PutButton(window, "", 12, -32, 150)
    UI.Drop(buttons.kind, function()
        return KINDS, kind, function(number)
            kind, family = number, nil
            Refresh()
        end
    end)
    buttons.mine = UI.PutButton(window, "", 166, -32, 130, function()
        db.mine = not db.mine
        Refresh()
    end)
    buttons.here = UI.PutButton(window, "", 300, -32, 130, function()
        db.here = not db.here
        Refresh()
    end)
    familyList = UI.List(window, { left = 12, top = -60, width = 170, rows = 23, height = 18, icon = true, rightWidth = 34,
        selected = function(entry) return entry == family or not entry.id and not family end,
        draw = function(row, entry)
            row.icon:SetTexture(entry.icon or "Interface\\Icons\\Ability_Hunter_BeastTaming")
            row.name:SetText(entry.exotic and Color("ff8000", entry.name) or entry.name)
            row.right:SetText(entry.count and Color(GRAY, entry.count) or "")
        end,
        click = function(entry)
            family = entry.id and entry or nil
            Refresh()
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name)
            if entry.id then
                GameTooltip:AddLine(entry.talents .. (entry.exotic and ", exotic" or ""), 1, 1, 1)
                GameTooltip:AddLine("Eats " .. string.lower(entry.food), 1, 1, 1, true)
                GameTooltip:AddLine(entry.abilities, 0.4, 0.75, 1, true)
            end
        end })
    beastList = UI.List(window, { left = 190, top = -60, width = 290, rows = 14, height = 28, icon = true, pager = true, aged = true, rightWidth = 50,
        selected = function(entry) return entry == beast end,
        draw = function(row, entry)
            row.icon:SetTexture(entry.family.icon)
            row.name:SetText(entry.exotic and Color("ff8000", entry.name) or entry.rare and Color(BLUE, entry.name) or entry.name)
            local names = {}
            for i, place in ipairs(Places(entry)) do names[i] = Where(place) end
            row.text:SetText(entry.family.name .. (entry.rare and ", rare" or "") .. (entry.elite and ", elite" or "") .. ", " .. table.concat(names, ", "))
            row.right:SetText(entry.low > UnitLevel("player") and Color("ff6060", LevelText(entry)) or LevelText(entry))
        end,
        click = Pick })
    UI.Panel(window, 490, -60, 318, 200)
    model = UI.Creature(window, 494, -64, 310, 192)
    titleText = UI.Text(window, "GameFontNormalLarge", 492, -266, 316)
    titleText:SetHeight(18)
    infoText = UI.Lines(window, nil, 492, -288, 316, 76)
    placeList = UI.List(window, { left = 490, top = -368, width = 318, rows = 5, height = 18, rightWidth = 80,
        draw = function(row, entry)
            row.name:SetText(Where(entry))
            row.right:SetText(entry.dungeon and Color(GRAY, "dungeon") or entry.count .. (entry.count == 1 and " spawn" or " spawns"))
        end,
        click = function(entry)
            if entry.file then marks.Open(entry.file) end
        end })
    buttons.map = UI.PutButton(window, "Show on map", 490, -466, 130, function()
        db.pins = true
        MarkMap()
        marks.Open(Places(beast)[1].file)
    end)
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -14, 14)
    hint:SetText("Orange beasts are exotic, blue ones are rare spawns.")
    window:SetScript("OnShow", function() Refresh() end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(PetFinderDB) ~= "table" then PetFinderDB = {} end
        db = PetFinderDB
        if db.pins == nil then db.pins = true end
        if db.mine == nil then db.mine = true end
        db.here = db.here or false
    elseif event == "PLAYER_LOGIN" then
        Load()
        UI.ReadZones()
        CreateWindow()
        marks = UI.MapMarks("Interface\\Icons\\Ability_Hunter_BeastTaming")
        UI.Options(ADDON, "Every beast a hunter can tame, and where it is.", "/pets", db, { { "Show the chosen beast on the world map", "pins", "pins" }, { "Only list beasts up to my level", "mine", "mine" } })
    end
end)

SLASH_PETFINDER1 = "/pets"
SLASH_PETFINDER2 = "/petfinder"
SlashCmdList["PETFINDER"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "pins" or msg == "mine" then
        db[msg] = not db[msg]
        Print(msg == "pins" and "marks on the world map " .. (db.pins and "on." or "off.") or db.mine and "only beasts up to your level." or "beasts of any level.")
        MarkMap()
        Refresh()
    elseif msg == "center" then
        window.Center()
    elseif msg == "" then
        SetShown(window, not window:IsShown())
    else
        window:Show()
        family, kind = nil, 1
        search:SetText(msg)
        Refresh()
    end
end
