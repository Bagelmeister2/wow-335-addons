-- TrainerPlan: what your trainers can teach you now and later, and what it costs, for 3.3.5a.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local GREEN, GRAY, GOLD, RED = "40ff40", "9d9d9d", "ffd100", "ff6060"
local PROFESSIONS = { "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Herbalism", "Inscription", "Jewelcrafting", "Leatherworking", "Mining", "Skinning", "Tailoring", "Cooking", "First Aid", "Fishing" }
local VIEWS = { "Now", "Next 10 levels", "Everything left", "All" }

local db, chardb, class, side
local window, search, list, trainerList, sumText, buttons, marks = nil, nil, nil, nil, nil, {}, nil
local lessons = {}                      -- lessons[what] = list, filled when first looked at
local known, best = {}, {}              -- known[spell] = true, best[name] = highest rank in your spellbook
local skills = {}                       -- skills[profession] = your rank
local what, view = nil, 1
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- What you know
---------------------------------------------------------------------------

local function ReadKnown()
    wipe(known)
    wipe(best)
    wipe(skills)
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, count = GetSpellTabInfo(tab)
        for i = offset + 1, offset + count do
            local link = GetSpellLink(i, "spell")
            local id = link and tonumber(string.match(link, "spell:(%d+)"))
            if id then known[id] = true end
        end
    end
    for id in pairs(chardb.recipes) do known[id] = true end
    for i = 1, GetNumSkillLines() do
        local name, header, _, rank = GetSkillLineInfo(i)
        if name and not header then skills[name] = rank end
    end
end

-- Recipes are not in the spellbook. The game lists them only while a profession window is open.
local function ReadRecipes()
    for i = 1, GetNumTradeSkills() do
        local link = GetTradeSkillRecipeLink(i)
        local id = link and tonumber(string.match(link, "enchant:(%d+)"))
        if id then chardb.recipes[id] = true end
    end
    local name = GetTradeSkillLine()
    if name then chardb.read[name] = true end
end

local function Lessons(key)
    if not lessons[key] then
        lessons[key] = {}
        for i, line in ipairs(UI.lessons[key] or {}) do
            local id, name, rank, level, skill, cost, needs, team = UI.Split(line)
            local lesson = { id = tonumber(id), name = name, rank = tonumber(rank), level = tonumber(level) or 1, skill = tonumber(skill) or 0, cost = tonumber(cost) or 0, team = tonumber(team), needs = {}, key = key }
            for need in string.gmatch(needs, "%d+") do lesson.needs[#lesson.needs + 1] = tonumber(need) end
            lessons[key][i] = lesson
        end
    end
    -- A higher rank takes the place of the lower ones.
    wipe(best)
    for _, lesson in ipairs(lessons[key]) do
        if known[lesson.id] and lesson.rank then best[lesson.name] = math.max(best[lesson.name] or 0, lesson.rank) end
    end
    return lessons[key]
end

local function Known(lesson) return known[lesson.id] or lesson.rank and (best[lesson.name] or 0) >= lesson.rank or false end

-- "known", "now", "later", or "talent" if it builds on something a trainer does not teach.
local function Status(lesson, byID)
    if Known(lesson) then return "known" end
    local waits = false
    for _, need in ipairs(lesson.needs) do
        local first = byID[need]
        if first and not Known(first) then
            if Status(first, byID) == "talent" then return "talent", first.name end
            waits = true
        elseif not first and not known[need] then
            return "talent", GetSpellInfo(need) or "a talent"
        end
    end
    if lesson.level > UnitLevel("player") then return "later" end
    if lesson.skill > 0 and lesson.key ~= class and lesson.skill > (skills[lesson.key] or 0) then return "later" end
    return waits and "after" or "now"
end

---------------------------------------------------------------------------
-- Trainers
---------------------------------------------------------------------------

local function World(edges, x, y) return edges[1], edges[4] - y * (edges[4] - edges[5]), edges[2] - x * (edges[2] - edges[3]) end

-- The trainers for something, nearest first. Those on another continent come last.
local function Trainers(key)
    local found, here = {}, nil
    if not WorldMapFrame:IsShown() then SetMapToCurrentZone() end
    local file = GetMapInfo()
    local px, py = GetPlayerMapPosition("player")
    local edges = file and (GetCurrentMapZone() or 0) > 0 and UI.edges[file]
    if edges and px and (px > 0 or py > 0) then here = { World(edges, px, py) } end
    for _, line in ipairs(UI.trainers) do
        local teaches, name, map, x, y, team = UI.Split(line)
        if teaches == key and (team == "" or tonumber(team) == side) and UI.edges[map] then
            local trainer = { name = name, file = map, x = tonumber(x) / 1000, y = tonumber(y) / 1000 }
            local continent, wx, wy = World(UI.edges[map], trainer.x, trainer.y)
            trainer.far = here and here[1] == continent and math.sqrt((wx - here[2]) ^ 2 + (wy - here[3]) ^ 2) or nil
            found[#found + 1] = trainer
        end
    end
    table.sort(found, function(a, b)
        if (a.far ~= nil) ~= (b.far ~= nil) then return a.far ~= nil end
        if a.far and a.far ~= b.far then return a.far < b.far end
        if a.file ~= b.file then return a.file < b.file end
        return a.name < b.name
    end)
    return found
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

-- Your class, riding, and the professions you have.
local function Subjects()
    local found = { class, "Riding" }
    for _, name in ipairs(PROFESSIONS) do
        if skills[name] then found[#found + 1] = name end
    end
    return found
end

local function Label(key) return key == class and (UnitClass("player")) or key end

local function Refresh(keep)
    if not window:IsShown() then return end
    ReadKnown()
    local all, byID, shown, words = Lessons(what), {}, {}, search.Words()
    for _, lesson in ipairs(all) do byID[lesson.id] = lesson end
    local own, now, nowCost, left, leftCost, levels = UnitLevel("player"), 0, 0, 0, 0, {}
    local order = {}
    for _, lesson in ipairs(all) do
        if not lesson.team or lesson.team == side then
            local status, why = Status(lesson, byID)
            lesson.status, lesson.why = status, why
            if status == "now" or status == "after" then now, nowCost = now + 1, nowCost + lesson.cost end
            if status ~= "known" and status ~= "talent" then
                left, leftCost = left + 1, leftCost + lesson.cost
                if lesson.level > own then
                    if not levels[lesson.level] then
                        levels[lesson.level] = { 0, 0 }
                        order[#order + 1] = lesson.level
                    end
                    levels[lesson.level][1], levels[lesson.level][2] = levels[lesson.level][1] + 1, levels[lesson.level][2] + lesson.cost
                end
            end
            local fits = view == 4 or status ~= "known" and (view == 3 or status == "now" or status == "after" or view == 2 and status == "later" and lesson.level <= own + 10
                and (lesson.skill == 0 or what == class or lesson.skill <= (skills[what] or 0) + 50))
            for _, word in ipairs(words) do fits = fits and string.find(string.lower(lesson.name), word, 1, true) end
            if fits and (status ~= "talent" or view == 4) then shown[#shown + 1] = lesson end
        end
    end
    buttons.what.label:SetText("Trainer: " .. Label(what))
    buttons.view.label:SetText("Show: " .. VIEWS[view])
    list.empty = view == 1 and "Nothing to learn right now" or "Nothing to show"
    list.Set(shown, keep)
    local lines = { Color(GOLD, "Now: ") .. now .. (now == 1 and " spell, " or " spells, ") .. UI.Money(nowCost), Color(GOLD, "You have: ") .. UI.Money(GetMoney()) .. (GetMoney() < nowCost and Color(RED, "  not enough for all") or ""),
        Color(GOLD, "All that is left: ") .. left .. ", " .. UI.Money(leftCost) }
    table.sort(order)
    for i = 1, math.min(#order, 6) do lines[#lines + 1] = Color(GRAY, "Level " .. order[i] .. ": ") .. levels[order[i]][1] .. ", " .. UI.Money(levels[order[i]][2]) end
    if what ~= class and what ~= "Riding" and not chardb.read[what] then lines[#lines + 1] = Color(RED, "Open your " .. what .. " window once, so that I know your recipes.") end
    sumText:SetText(table.concat(lines, "\n"))
    trainerList.empty = "None known"
    trainerList.Set(Trainers(what))
end

local STATUS = { now = Color(GREEN, "now"), after = Color(GREEN, "now, after another"), known = Color(GRAY, "known") }

local function CreateWindow()
    window = UI.Window(760, 522, db)
    search = UI.Search(window, "Search", 150, function() Refresh() end)
    buttons.what = UI.PutButton(window, "", 12, -32, 190)
    UI.Drop(buttons.what, function()
        local subjects, texts, current = Subjects(), {}, nil
        for i, key in ipairs(subjects) do
            texts[i] = Label(key)
            if key == what then current = i end
        end
        return texts, current, function(number)
            what = subjects[number]
            Refresh()
        end
    end)
    buttons.view = UI.PutButton(window, "", 206, -32, 180)
    UI.Drop(buttons.view, function()
        return VIEWS, view, function(number)
            view = number
            Refresh()
        end
    end)
    list = UI.List(window, { left = 12, top = -60, width = 420, rows = 14, height = 28, icon = true, pager = true, aged = true, rightWidth = 110,
        draw = function(row, entry)
            row.icon:SetTexture((select(3, GetSpellInfo(entry.id))) or UI.UNKNOWN_ICON)
            row.name:SetText((entry.status == "known" and Color(GRAY, entry.name) or entry.name) .. (entry.rank and Color(GRAY, "  Rank " .. entry.rank) or ""))
            row.right:SetText(entry.cost > 0 and UI.Money(entry.cost) or Color(GRAY, "free"))
            local need = "level " .. entry.level .. (entry.skill > 0 and entry.key ~= class and ", skill " .. entry.skill or "")
            row.text:SetText((STATUS[entry.status] or entry.status == "talent" and Color(RED, "needs " .. entry.why) or need) .. (STATUS[entry.status] and ", " .. need or ""))
        end,
        click = function(entry)
            if IsShiftKeyDown() then ChatEdit_InsertLink(GetSpellLink(entry.id) or entry.name) end
        end,
        tip = function(entry) GameTooltip:SetHyperlink("spell:" .. entry.id) end })
    sumText = UI.Lines(window, nil, 446, -62, 302, 140)
    UI.Text(window, "GameFontNormal", 446, -212, 300):SetText("Trainers, nearest first")
    trainerList = UI.List(window, { left = 444, top = -230, width = 304, rows = 8, height = 28, pager = true, rightWidth = 90,
        draw = function(row, entry)
            row.name:SetText(entry.name)
            row.text:SetText(string.format("%s %.0f, %.0f", UI.ZoneName(entry.file), entry.x * 100, entry.y * 100))
            row.right:SetText(entry.far and string.format("%d yd", entry.far) or Color(GRAY, "far away"))
        end,
        click = function(entry)
            marks.Set({ { entry.file, entry.x, entry.y, entry.name, Label(what) .. " trainer" } })
            marks.Open(entry.file)
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name)
            GameTooltip:AddLine("Click to see it on the map", 0.6, 0.6, 0.6)
        end })
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -14, 12)
    hint:SetText("Prices are before the discount for a good reputation.")
    window:SetScript("OnShow", function() Refresh() end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(TrainerPlanDB) ~= "table" then TrainerPlanDB = {} end
        if type(TrainerPlanCharDB) ~= "table" then TrainerPlanCharDB = {} end
        db, chardb = TrainerPlanDB, TrainerPlanCharDB
        if db.tell == nil then db.tell = true end
        chardb.recipes, chardb.read = chardb.recipes or {}, chardb.read or {}
    elseif event == "PLAYER_LOGIN" then
        class = select(2, UnitClass("player"))
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        what = class
        UI.ReadZones()
        CreateWindow()
        marks = UI.MapMarks("Interface\\Icons\\INV_Misc_Book_11")
        UI.Options(ADDON, "What your trainers can teach you now and later, and what it costs.", "/train", db, { { "Tell me at a new level what I can learn", "tell", "tell" } })
        for _, other in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "LEARNED_SPELL_IN_TAB", "SKILL_LINES_CHANGED", "PLAYER_LEVEL_UP" }) do core:RegisterEvent(other) end
    elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_UPDATE" then
        if not (IsTradeSkillLinked and IsTradeSkillLinked()) then ReadRecipes() end
    elseif event == "PLAYER_LEVEL_UP" then
        local count, cost, level = 0, 0, tonumber(name) or UnitLevel("player")
        ReadKnown()
        local byID, all = {}, Lessons(class)
        for _, lesson in ipairs(all) do byID[lesson.id] = lesson end
        for _, lesson in ipairs(all) do
            if lesson.level == level and (not lesson.team or lesson.team == side) and not Known(lesson) and Status(lesson, byID) ~= "talent" then count, cost = count + 1, cost + lesson.cost end
        end
        if db.tell and count > 0 then Print("level " .. level .. ": your class trainer has " .. count .. " new " .. (count == 1 and "spell" or "spells") .. " for " .. UI.Money(cost) .. ".") end
        Refresh(true)
    else
        Refresh(true)
    end
end)

SLASH_TRAINERPLAN1 = "/train"
SLASH_TRAINERPLAN2 = "/trainerplan"
SlashCmdList["TRAINERPLAN"] = function(msg)
    msg = UI.Trim(msg)
    local low = string.lower(msg)
    if low == "" then
        SetShown(window, not window:IsShown())
    elseif low == "center" then
        window.Center()
    elseif low == "tell" then
        db.tell = not db.tell
        Print("messages at a new level " .. (db.tell and "on." or "off."))
    else
        for _, key in ipairs({ class, "Riding", unpack(PROFESSIONS) }) do
            if string.lower(key) == low or string.lower(Label(key)) == low then
                what = key
                window:Show()
                Refresh()
                return
            end
        end
        Print("/train | riding | NAME OF A PROFESSION | tell | center")
    end
end
