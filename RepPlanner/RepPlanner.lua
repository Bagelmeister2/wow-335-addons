-- RepPlanner: what gives reputation with each faction, and how much is left, for 3.3.5a.

local ADDON, UI = ...
local WIDTH, HEIGHT = 780, 470
local Color, Print = UI.Color, UI.Print
local RANKS = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
local STARTS = { -42000, -6000, -3000, 0, 3000, 9000, 21000, 42000, 43000 }   -- where each rank begins
local RANK_COLORS = { "cc2222", "ff3300", "ee6622", "ffd100", "40c040", "40d0a0", "40b0ff", "c080ff" }
local REPEATS = { "", "daily", "weekly", "monthly", "repeatable" }
local TABARDS = { "Wear its tabard in level 80 dungeons: every kill there counts for it.", "Wear its tabard in level 80 dungeons: every kill there counts for it. Cloth quests help too." }

local db, side, human
local window, factionList, sourceList, search, titleText, infoText, goalButton, bar
local standing = {}         -- faction name -> { rank, value }
local done                  -- quest ID -> true, once the server has said
local selected
local reading
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Your standing
---------------------------------------------------------------------------

-- Folded headers hide their factions, so they are opened for a moment and folded again.
local function ReadStanding()
    if reading then return end
    reading = true
    local folded, i = {}, 1
    while i <= GetNumFactions() do
        local name, _, rank, _, _, value, _, _, header, collapsed, hasRep = GetFactionInfo(i)
        if header and collapsed then
            folded[name] = true
            ExpandFactionHeader(i)
        end
        if name and (not header or hasRep) then standing[name] = { rank = rank, value = value } end
        i = i + 1
    end
    for n = GetNumFactions(), 1, -1 do
        local name, _, _, _, _, _, _, _, header = GetFactionInfo(n)
        if header and folded[name] then CollapseFactionHeader(n) end
    end
    reading = false
end

---------------------------------------------------------------------------
-- What helps
---------------------------------------------------------------------------

-- Reputation after your server's rate and the human bonus.
local function Real(amount) return amount * db.rate * (human and 1.1 or 1) end

local function Fits(team) return team == "" or tonumber(team) == side end

local function Sources(faction)
    local own = standing[faction[1]] or { rank = 4, value = 0 }
    local goal = STARTS[db.goal]
    local left, found = goal - own.value, {}
    for line in string.gmatch(faction[4], "[^\n]+") do
        local names, place, amount, cap, team, level = UI.Split(line)
        cap, amount = tonumber(cap), Real(tonumber(amount))
        if Fits(team) and own.rank <= cap then
            local need = math.min(goal, STARTS[cap + 1]) - own.value     -- kills stop helping after that rank
            found[#found + 1] = { group = 1, name = names, place = place, amount = amount, level = tonumber(level),
                times = need > 0 and math.ceil(need / amount) or 0, stops = STARTS[cap + 1] < goal and RANKS[cap] }
        end
    end
    local once, open = 0, 0
    for line in string.gmatch(faction[5], "[^\n]+") do
        local id, name, level, team, amount, repeats, zone = UI.Split(line)
        id, repeats, amount = tonumber(id), tonumber(repeats), Real(tonumber(amount))
        if Fits(team) and not (repeats == 1 and done and done[id]) then
            if repeats == 1 then once, open = once + amount, open + 1 end
            found[#found + 1] = { group = repeats == 1 and 3 or 2, quest = id, name = name, place = zone, amount = amount, level = tonumber(level), repeats = repeats,
                times = left > 0 and math.ceil(left / amount) or 0 }
        end
    end
    table.sort(found, function(a, b)
        if a.group ~= b.group then return a.group < b.group end
        if a.amount ~= b.amount then return a.amount > b.amount end
        return a.name < b.name
    end)
    return found, left, once, open
end

local function Refresh(keep)
    local words, shown = search.Words(), {}
    for _, faction in ipairs(UI.factions) do
        local text, fits = string.lower(faction[1]), faction[2] == 0 or faction[2] == side
        for _, word in ipairs(words) do fits = fits and string.find(text, word, 1, true) end
        if fits and (standing[faction[1]] or not db.known) then shown[#shown + 1] = faction end
    end
    table.sort(shown, function(a, b)
        local x, y = standing[a[1]], standing[b[1]]
        if (x ~= nil) ~= (y ~= nil) then return x ~= nil end
        return a[1] < b[1]
    end)
    factionList.Set(shown, true)
    goalButton.label:SetText("Goal: " .. RANKS[db.goal])
    if not selected then selected = shown[1] end
    if not selected then return end
    local own = standing[selected[1]]
    local found, left, once, open = Sources(selected)
    titleText:SetText(selected[1])
    if own then
        local from, to = STARTS[own.rank], STARTS[own.rank + 1]
        bar:SetMinMaxValues(from, to)
        bar:SetValue(own.value)
        bar.text:SetText(RANKS[own.rank] .. "  " .. own.value - from .. " / " .. to - from)
    else
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        bar.text:SetText("Not met yet")
    end
    local lines = { left <= 0 and Color("40ff40", "You have reached " .. RANKS[db.goal] .. ".") or string.format("%d left to %s.", left, RANKS[db.goal]) }
    if open > 0 then lines[1] = lines[1] .. string.format("  %d one-time quests%s give %d.", open, done and " you have not done" or "", once) end
    lines[2] = TABARDS[selected[3]]
    infoText:SetText(table.concat(lines, "\n"))
    sourceList.empty = "Nothing found"
    sourceList.Set(found, keep)
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    search = UI.Search(window, "Faction", 160, function() Refresh(true) end)
    factionList = UI.List(window, { left = 12, top = -56, width = 250, rows = 22, height = 17, pager = false, rightWidth = 80,
        selected = function(entry) return entry == selected end,
        draw = function(row, entry)
            local own = standing[entry[1]]
            row.name:SetText(own and entry[1] or Color("9d9d9d", entry[1]))
            row.right:SetText(own and Color(RANK_COLORS[own.rank], RANKS[own.rank]) or "")
        end,
        click = function(entry)
            selected = entry
            Refresh()
        end })
    titleText = UI.Text(window, "GameFontNormalLarge", 280, -34, 260)
    titleText:SetHeight(18)
    bar = CreateFrame("StatusBar", nil, window)
    bar:SetPoint("TOPLEFT", 280, -58)
    bar:SetWidth(300)
    bar:SetHeight(16)
    bar:SetStatusBarTexture("Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar")
    bar:SetStatusBarColor(0.2, 0.6, 0.25)
    UI.Fill(bar, 0, 0, 0, 0.6)
    bar.text = UI.Label(bar, "GameFontHighlightSmall", "CENTER")
    bar.text:SetPoint("CENTER")
    goalButton = UI.PutButton(window, "", 592, -56, 170, function()
        db.goal = db.goal < 8 and db.goal + 1 or 5
        Refresh()
    end)
    infoText = UI.Lines(window, nil, 280, -80, 484, 28)
    sourceList = UI.List(window, { left = 280, top = -112, width = 484, rows = 11, height = 28, pager = true, aged = true, rightWidth = 130,
        draw = function(row, entry)
            local color = entry.group == 1 and "ffffff" or entry.group == 2 and "60c0ff" or "ffd100"
            row.name:SetText(Color(color, entry.name))
            row.right:SetText(string.format("+%.4g", entry.amount) .. (entry.group < 3 and entry.times > 0 and Color("9d9d9d", "  x " .. entry.times) or ""))
            local parts = { entry.group == 1 and "Kill" or entry.group == 2 and "Quest, " .. REPEATS[entry.repeats] or "Quest", entry.place }
            if entry.quest then parts[#parts + 1] = "level " .. entry.level end
            if entry.stops then parts[#parts + 1] = "stops at the end of " .. entry.stops end
            row.text:SetText(table.concat(parts, ", "))
        end,
        click = function(entry)
            if entry.quest and rawget(_G, "QuestFinderWindow") then SlashCmdList.QUESTFINDER("quest:" .. entry.quest) end
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name, 1, 0.82, 0, 1, true)
            GameTooltip:AddLine(entry.place, 1, 1, 1, true)
            if entry.quest then GameTooltip:AddLine(rawget(_G, "QuestFinderWindow") and "Click to open it in QuestFinder" or "Quest ID " .. entry.quest, 0.6, 0.6, 0.6) end
        end })
    local note = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    note:SetPoint("BOTTOMRIGHT", -16, 8)
    note:SetText("Low-level enemies and quests give less than shown.")
    window:SetScript("OnShow", function()
        ReadStanding()
        QueryQuestsCompleted()
        Refresh()
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(RepPlannerDB) ~= "table" then RepPlannerDB = {} end
        db = RepPlannerDB
        db.goal, db.rate = db.goal or 8, db.rate or 1
        if db.known == nil then db.known = false end
    elseif event == "PLAYER_LOGIN" then
        local _, race = UnitRace("player")
        side, human = UnitFactionGroup("player") == "Horde" and 2 or 1, race == "Human"
        CreateWindow()
        local page = UI.Options(ADDON, "What gives reputation with each faction, and how much is left.", "/rep", db,
            { { "Only list factions I have met", "known", "known" } })
        UI.Slider(page, "RepPlannerRate", "My server's reputation rate", 20, -154, { 1, 10 }, function() return db.rate end, function(value)
            db.rate = value
            if window:IsShown() then Refresh() end
        end)
        core:RegisterEvent("UPDATE_FACTION")
        core:RegisterEvent("QUEST_QUERY_COMPLETE")
    elseif event == "QUEST_QUERY_COMPLETE" then
        local list = {}
        done = GetQuestsCompleted(list) or list     -- some versions fill the table they are given
        if window:IsShown() then Refresh(true) end
    elseif event == "UPDATE_FACTION" and window:IsShown() and not reading then
        ReadStanding()
        Refresh(true)
    end
end)

SLASH_REPPLANNER1 = "/rep"
SLASH_REPPLANNER2 = "/repplanner"
SlashCmdList["REPPLANNER"] = function(msg)
    msg = UI.Trim(msg)
    local rate = tonumber(string.match(string.lower(msg), "^rate%s+(%d+%.?%d*)$"))
    if rate then
        if rate > 0 and rate <= 100 then
            db.rate = rate
            Print("reputation rate = " .. rate)
            if window:IsShown() then Refresh() end
        else
            Print("the rate must be above 0 and at most 100.")
        end
    elseif string.lower(msg) == "known" then
        db.known = not db.known
        Print("listing " .. (db.known and "factions you have met." or "all factions."))
        if window:IsShown() then Refresh() end
    elseif string.lower(msg) == "center" then
        window.Center()
    elseif msg ~= "" then
        window:Show()
        search:SetText(msg)
        selected = nil
        Refresh()
    else
        UI.SetShown(window, not window:IsShown())
    end
end
