-- DungeonGuide: bosses, their spells, loot, quests, entry rules and your lockout for every dungeon and raid, for 3.3.5a.

local ADDON, UI = ...
local WIDTH, HEIGHT = 996, 536
local Color, Print = UI.Color, UI.Print
local ERAS = { "Classic", "TBC", "Wrath" }
-- What the game calls places this list names differently.
local ALIASES = {
    ["tempest keep"] = "Tempest Keep (The Eye)", ["ahn'qiraj temple"] = "Temple of Ahn'Qiraj", ["ahn'qiraj"] = "Temple of Ahn'Qiraj",
    ["hellfire citadel: ramparts"] = "Hellfire Ramparts", ["opening of the dark portal"] = "The Black Morass", ["the escape from durnholde"] = "Old Hillsbrad Foothills",
    ["the battle for mount hyjal"] = "Hyjal Summit", ["the temple of atal'hakkar"] = "Sunken Temple",
}

local db, side
local window, placeList, bossList, detail, detailList, search, titleText, infoText, modeButton, bossButton, lootButton, questButton, bossPage
local eraButtons = {}
local era, place, boss = 3, nil, nil
local mode = 1                  -- which difficulty of the boss
local view = "boss"             -- boss, loot or quests
local locks = {}                -- place -> list of { difficulty, ends, id }
local done
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

local function FindPlace(name)
    name = string.lower(name or "")
    if name == "" then return nil end
    name = string.lower(ALIASES[name] or name)
    for _, entry in ipairs(UI.places) do
        if string.lower(entry[1]) == name then return entry end
    end
    for _, entry in ipairs(UI.places) do        -- "Coilfang: The Slave Pens", "The Deadmines"
        if string.find(name, string.lower(entry[1]), 1, true) then return entry end
    end
end

local function ReadLocks()
    wipe(locks)
    for i = 1, GetNumSavedInstances() do
        local name, id, reset, _, locked, extended, _, _, _, difficulty = GetSavedInstanceInfo(i)
        local entry = (locked or extended) and reset and reset > 0 and FindPlace(name)
        if entry then
            locks[entry] = locks[entry] or {}
            table.insert(locks[entry], { difficulty = difficulty, ends = time() + reset, id = id })
        end
    end
end

local function Item(id)
    local name, quality, kind, slot, level = UI.Split(UI.items[id])
    return { id = id, name = name, quality = tonumber(quality), text = kind .. (slot ~= kind and ", " .. slot or "") .. ", item level " .. level }
end

local function Span(seconds)
    if seconds >= 86400 then return string.format("%dd %dh", math.floor(seconds / 86400), math.floor(seconds % 86400 / 3600)) end
    return string.format("%dh %dm", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60))
end

local function Loot()
    local found = {}
    if not boss then return found end
    for id, chance in string.gmatch(boss[mode * 2 + 1] or "", "(%d+),([%d.]+)") do
        local item = Item(tonumber(id))
        item.chance = tonumber(chance)
        found[#found + 1] = item
    end
    return found
end

local function InLog(id)
    for i = 1, GetNumQuestLogEntries() do
        local _, _, _, _, header, _, _, _, questID = GetQuestLogTitle(i)
        if not header and questID == id then return true end
    end
end

local function Quests()
    local found = {}
    for line in string.gmatch(place[7], "[^\n]+") do
        local id, name, level, need, team, giver, repeats, hub = UI.Split(line)
        if team == "" or tonumber(team) == side then
            id = tonumber(id)
            found[#found + 1] = { quest = id, name = name, level = level, need = tonumber(need), giver = giver, repeats = repeats, hub = hub,
                done = done and done[id] and repeats == "", now = InLog(id) }
        end
    end
    return found
end

-- Items and bosses anywhere, for the search box.
local function SearchAll(words)
    local found = {}
    for _, entry in ipairs(UI.places) do
        for _, other in ipairs(entry[6]) do
            for m = 1, (#other - 1) / 2 do
                for id, chance in string.gmatch(other[m * 2 + 1], "(%d+),([%d.]+)") do
                    local text, fits = string.lower(string.match(UI.items[tonumber(id)], "^[^~]*") .. " " .. other[1] .. " " .. entry[1]), true
                    for _, word in ipairs(words) do fits = fits and string.find(text, word, 1, true) end
                    if fits then
                        local item = Item(tonumber(id))
                        item.chance, item.place, item.boss, item.mode = tonumber(chance), entry, other, m
                        found[#found + 1] = item
                    end
                    if #found >= 500 then return found end
                end
            end
        end
    end
    return found
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function Access()
    local lines, level = { "Entrance: " .. place[4] }, UnitLevel("player")
    for line in string.gmatch(place[5], "[^\n]+") do
        local difficulty, need, itemLevel, also = UI.Split(line)
        need = tonumber(need)
        local text = Color("ffd100", difficulty) .. ": level " .. (level < need and Color("ff6060", need) or need)
        if itemLevel ~= "" then text = text .. ", item level " .. itemLevel end
        if also ~= "" then text = text .. ". " .. also end
        lines[#lines + 1] = text
    end
    for _, lock in ipairs(locks[place] or {}) do
        lines[#lines + 1] = Color("ff9040", "Locked: " .. (lock.difficulty or "") .. ", resets in " .. Span(lock.ends - time()))
    end
    return table.concat(lines, "\n")
end

local function Refresh(keep)
    local words = search.Words()
    local shown = {}
    for _, raid in ipairs({ false, true }) do
        shown[#shown + 1] = { heading = raid and "Raids" or "Dungeons" }
        for _, entry in ipairs(UI.places) do
            if entry[2] == era and entry[3] == raid then shown[#shown + 1] = entry end
        end
    end
    for i, button in ipairs(eraButtons) do UI.Mark(button, i == era) end
    placeList.Set(shown, true)
    if #words > 0 then
        titleText:SetText("Search results")
        infoText:SetText("Click an item to open its boss.")
        bossList.Set({})
        detailList.empty = "Nothing found"
        detailList.Set(SearchAll(words), keep)
        UI.SetShown(modeButton, false)
        bossPage.frame:Hide()
        detail:Show()
        return
    end
    titleText:SetText(place[1] .. (view == "boss" and Color("9d9d9d", "   Entrance: " .. place[4]) or ""))
    infoText:SetText(view == "boss" and "" or Access())
    bossList.Set(place[6], true)
    local modes = boss and (#boss - 1) / 2 or 0
    UI.SetShown(modeButton, view ~= "quests" and modes > 0)
    if modes > 0 then modeButton.label:SetText(boss[mode * 2]) end
    UI.SetShown(bossPage.frame, view == "boss")
    UI.SetShown(detail, view ~= "boss")
    UI.Mark(bossButton, view == "boss")
    UI.Mark(lootButton, view == "loot")
    UI.Mark(questButton, view == "quests")
    if view == "boss" then
        bossPage.Set(place[1] .. "~" .. (boss and boss[1] or ""), modes > 0 and boss[mode * 2], place[3])
        return
    end
    detailList.empty = view == "loot" and "No gear on this boss" or "No quests for this place"
    detailList.Set(view == "loot" and Loot() or Quests(), keep)
end

local function ChooseBoss(entry)
    local wanted = boss and boss[mode * 2]
    boss, mode = entry, 1
    for m = 1, boss and (#boss - 1) / 2 or 0 do
        if boss[m * 2] == wanted then mode = m end        -- stay on the same difficulty
    end
end

local function ChoosePlace(entry)
    place, era = entry, entry[2]
    ChooseBoss(entry[6][1])
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    search = UI.Search(window, "Item, boss or place", 200, function() Refresh() end)
    for i, name in ipairs(ERAS) do
        eraButtons[i] = UI.PutButton(window, name, 12 + (i - 1) * 62, -32, 60, function()
            search.Clear()
            for _, entry in ipairs(UI.places) do
                if entry[2] == i then
                    ChoosePlace(entry)
                    break
                end
            end
            Refresh()
        end, 18)
    end
    placeList = UI.List(window, { left = 12, top = -56, width = 186, rows = 30, height = 15.4, rightWidth = 14,
        selected = function(entry) return entry == place and #search.Words() == 0 end,
        draw = function(row, entry)
            row.name:SetText(entry.heading and Color("ffd100", entry.heading) or entry[1])
            row.right:SetText(locks[entry] and Color("ff9040", "*") or "")
        end,
        click = function(entry)
            if entry.heading then return end
            search.Clear()
            ChoosePlace(entry)
            Refresh()
        end })
    bossList = UI.List(window, { left = 210, top = -56, width = 180, rows = 30, height = 15.4, rightWidth = 5,
        selected = function(entry) return entry == boss and view ~= "quests" end,
        draw = function(row, entry) row.name:SetText(entry[1]) end,
        click = function(entry)
            ChooseBoss(entry)
            if view == "quests" then view = "boss" end
            Refresh()
        end })
    titleText = UI.Text(window, "GameFontNormal", 404, -36, 580)
    infoText = UI.Lines(window, nil, 404, -84, 580, 84)
    bossButton = UI.PutButton(window, "Boss", 404, -56, 80, function()
        view = "boss"
        search.Clear()
        Refresh()
    end)
    lootButton = UI.PutButton(window, "Loot", 488, -56, 80, function()
        view = "loot"
        search.Clear()
        Refresh()
    end)
    questButton = UI.PutButton(window, "Quests", 572, -56, 80, function()
        view = "quests"
        search.Clear()
        Refresh()
    end)
    modeButton = UI.Drop(UI.PutButton(window, "", 778, -56, 206), function()
        local texts = {}
        for m = 1, (#boss - 1) / 2 do texts[m] = boss[m * 2] end
        return texts, mode, function(number)
            mode = number
            Refresh()
        end
    end)
    bossPage = UI.BossPage(window, 404, -84, 580, 440)
    detail = CreateFrame("Frame", nil, window)
    detail:SetAllPoints(window)
    detailList = UI.List(detail, { left = 404, top = -174, width = 580, rows = 10, height = 30, icon = true, pager = true, aged = true, rightWidth = 70,
        draw = function(row, entry)
            if entry.quest then
                row.icon:SetTexture(entry.done and "Interface\\RaidFrame\\ReadyCheck-Ready" or entry.now and "Interface\\GossipFrame\\ActiveQuestIcon"
                    or "Interface\\GossipFrame\\AvailableQuestIcon")
                row.name:SetText(Color(entry.done and "9d9d9d" or "ffff00", "[" .. entry.level .. "] " .. entry.name))
                row.right:SetText(entry.done and Color("9d9d9d", "done") or entry.now and Color("40ff40", "in your log") or "")
                row.text:SetText("Needs level " .. entry.need .. (entry.repeats ~= "" and ", " .. string.lower(entry.repeats) or "")
                    .. (entry.hub ~= "" and ", for " .. entry.hub or "") .. (entry.giver ~= "" and ".  " .. entry.giver or ""))
            else
                row.icon:SetTexture(GetItemIcon(entry.id) or UI.UNKNOWN_ICON)
                row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name))
                row.right:SetText(string.format(entry.chance >= 0.1 and "%.0f%%" or "%.1f%%", entry.chance * 100))
                row.text:SetText(entry.place and entry.boss[1] .. ", " .. entry.place[1] .. " (" .. entry.boss[entry.mode * 2] .. ")" or entry.text)
            end
        end,
        click = function(entry)
            if entry.quest then
                if rawget(_G, "QuestFinderWindow") then SlashCmdList.QUESTFINDER("quest:" .. entry.quest) end
            elseif not UI.ItemClick(entry.id, entry.name, entry.quality) and entry.place then
                search.Clear()
                place, era, boss, mode, view = entry.place, entry.place[2], entry.boss, entry.mode, "loot"
                Refresh()
            end
        end,
        tip = function(entry)
            if entry.quest then
                GameTooltip:SetText(entry.name, 1, 0.82, 0, 1, true)
                GameTooltip:AddLine(entry.giver, 1, 1, 1, true)
            else
                UI.ItemTip(entry.id)
            end
        end })
    window:SetScript("OnShow", function()
        RequestRaidInfo()
        QueryQuestsCompleted()
        ReadLocks()
        local _, kind = IsInInstance()
        local here = (kind == "party" or kind == "raid") and (FindPlace((GetInstanceInfo())) or FindPlace(GetRealZoneText()))
        if here and here ~= place then ChoosePlace(here) end
        local target = here and UnitName("target")
        for _, entry in ipairs(target and here[6] or {}) do
            if entry[1] == target and entry ~= boss then ChooseBoss(entry) end
        end
        Refresh()
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(DungeonGuideDB) ~= "table" then DungeonGuideDB = {} end
        db = DungeonGuideDB
    elseif event == "PLAYER_LOGIN" then
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        -- Start with the hardest dungeon you can enter.
        local best, need = UI.places[1], 0
        for _, entry in ipairs(UI.places) do
            local _, level = UI.Split(string.match(entry[5], "[^\n]+"))
            if not entry[3] and tonumber(level) <= UnitLevel("player") and tonumber(level) >= need then best, need = entry, tonumber(level) end
        end
        ChoosePlace(best)
        CreateWindow()
        UI.Options(ADDON, "Bosses, loot, quests and lockouts for every dungeon and raid.", "/dungeon", db, {})
        core:RegisterEvent("UPDATE_INSTANCE_INFO")
        core:RegisterEvent("QUEST_QUERY_COMPLETE")
    else
        if event == "QUEST_QUERY_COMPLETE" then
            local list = {}
            done = GetQuestsCompleted(list) or list     -- some versions fill the table they are given
        else
            ReadLocks()
        end
        if window:IsShown() then Refresh(true) end
    end
end)

SLASH_DUNGEONGUIDE1 = "/dungeon"
SLASH_DUNGEONGUIDE2 = "/dungeonguide"
SlashCmdList["DUNGEONGUIDE"] = function(msg)
    msg = UI.Trim(msg)
    if string.lower(msg) == "center" then
        window.Center()
    elseif msg ~= "" then
        window:Show()
        local entry = FindPlace(msg)
        if entry then
            search.Clear()
            ChoosePlace(entry)
        else
            search:SetText(msg)
        end
        Refresh()
    else
        UI.SetShown(window, not window:IsShown())
    end
end
