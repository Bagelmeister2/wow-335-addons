-- LootLedger: what every boss drops, with chances, for 3.3.5a.

local ADDON = "LootLedger"
local WIDTH, HEIGHT = 850, 490
local PLACES, BOSSES, LOOT = 178, 178, 458      -- column widths
local TOP = -56
local LIST_ROWS, LIST_HEIGHT = 28, 14.8
local ROWS, ROW_HEIGHT = 12, 30
local ERAS = { "Classic", "TBC", "Wrath", "World" }
local COLORS = { Gray = "9d9d9d", White = "ffffff", Green = "1eff00", Blue = "0070dd", Purple = "a335ee", Orange = "ff8000", Heirloom = "e6cc80" }
local RANK = { Gray = 0, White = 1, Green = 2, Blue = 3, Purple = 4, Orange = 5, Heirloom = 6 }
local FILTERS = { { "Everything", 0 }, { "Green and better", 2 }, { "Blue and better", 3 }, { "Purple and better", 4 } }
local TIP_LINES = 3
local TOOLTIPS = { "GameTooltip", "ItemRefTooltip" }
-- The game's own names for places this list calls something else.
local ALIASES = {
    ["tempest keep"] = "Tempest Keep (The Eye)", ["ahn'qiraj temple"] = "Temple of Ahn'Qiraj", ["ahn'qiraj"] = "Temple of Ahn'Qiraj",
    ["hellfire citadel: ramparts"] = "Hellfire Ramparts", ["opening of the dark portal"] = "The Black Morass",
    ["the escape from durnholde"] = "Old Hillsbrad Foothills", ["the battle for mount hyjal"] = "Hyjal Summit",
    ["the temple of atal'hakkar"] = "Sunken Temple",
}

local db
local bosses, byPlace, byNPC, drops         -- filled the first time they are needed
local items = {}                            -- item ID -> unpacked details
local labelled = {}
local window, searchBox, titleText, pageText, goldText, filterButton
local eraButtons, difficultyButtons, placeRows, bossRows, rows = {}, {}, {}, {}, {}
local era, place, boss, difficulty = 1, nil, nil, nil
local placeList, results = {}, {}
local offset = 0
local wanted = "25-player"                  -- the difficulty last chosen
local lastInstance
local refreshAt
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffLootLedger|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

local function Item(id)
    local item = items[id]
    if not item then
        local name, quality, kind, slot, level, required = string.match(LootLedgerItems[id],
            "^(.-)~(.-)~(.-)~(.-)~(.-)~(.*)$")
        item = { id = id, name = name, quality = quality, level = level }
        item.text = kind .. (slot ~= "" and ", " .. slot or "") .. ", item level " .. level
            .. (required ~= "" and ", needs level " .. required or "")
        items[id] = item
    end
    return item
end

local function Load()
    if bosses then return end
    bosses, byPlace, byNPC, drops = {}, {}, {}, {}
    for number, line in ipairs(LootLedgerBosses) do
        local entry = { number = number, place = line[1], name = line[2], sets = {} }
        for id in string.gmatch(line[3], "%d+") do byNPC[tonumber(id)] = entry end
        for i = 4, #line, 3 do
            local set = { boss = entry, name = line[i], gold = line[i + 1] ~= "" and line[i + 1] or nil }
            for text in string.gmatch(line[i + 2], "[^;]+") do
                local id, chance, average, when, needs = string.match(text .. ",,,", "^(%d+),([^,]*),([^,]*),([^,]*),([^,]*)")
                local drop = { id = tonumber(id), chance = tonumber(chance), average = tonumber(average), set = set,
                    when = LootLedgerNotes[tonumber(when)], needs = LootLedgerNotes[tonumber(needs)] }
                set[#set + 1] = drop
                local list = drops[drop.id]
                if not list then
                    list = {}
                    drops[drop.id] = list
                end
                list[#list + 1] = drop
            end
            entry.sets[#entry.sets + 1] = set
        end
        bosses[number] = entry
        byPlace[entry.place] = byPlace[entry.place] or {}
        table.insert(byPlace[entry.place], entry)
    end
    LootLedgerBosses = nil      -- the packed copy is no longer needed
end

local function Percent(chance)
    local value = chance * 100
    if value >= 99.95 then return "100%" end
    if value >= 10 then return string.format("%.0f%%", value) end
    if value >= 0.1 then return string.format("%.1f%%", value) end
    return "under 0.1%"
end

local function ShortDifficulty(name)
    return (string.gsub(string.gsub(name, "%-player", ""), " and ", " + "))
end

local function NPCID(unit)      -- see IDLens for the GUID layout
    local guid = UnitGUID(unit)
    if not guid or #guid ~= 18 then return nil end
    local kind = string.sub(guid, 5, 5)
    if kind ~= "3" and kind ~= "5" then return nil end
    return tonumber(string.sub(guid, 7, 12), 16)
end

---------------------------------------------------------------------------
-- Choosing what to show
---------------------------------------------------------------------------

local function FindSet(name)
    for _, set in ipairs(boss.sets) do
        if set.name == name then return set end
    end
    for _, set in ipairs(boss.sets) do      -- one list shared by two difficulties
        if string.find(" and " .. set.name .. " and ", " and " .. name .. " and ", 1, true) then return set end
    end
end

-- Keeps the chosen difficulty where the boss has it. 25 Heroic becomes 25 in a
-- raid without a heroic mode.
local function PickSet()
    if not boss then return end
    difficulty = FindSet(wanted) or FindSet((string.gsub(wanted, " Heroic$", ""))) or boss.sets[1]
end

local function ChooseBoss(entry)
    boss, offset = entry, 0
    PickSet()
end

local function ChoosePlace(number)
    place = number
    era = LootLedgerPlaces[number][2]
    ChooseBoss(byPlace[number][1])
end

local function FindPlace(name)
    name = string.lower(name or "")
    if name == "" then return nil end
    name = string.lower(ALIASES[name] or name)
    for number, entry in ipairs(LootLedgerPlaces) do
        if string.lower(entry[1]) == name then return number end
    end
    for number, entry in ipairs(LootLedgerPlaces) do    -- "Coilfang: The Slave Pens"
        if entry[2] ~= 4 and string.find(name, string.lower(entry[1]), 1, true) then return number end
    end
end

-- Jumps to the boss you have targeted, or to the dungeon you have just entered.
local function Follow()
    local id = UnitExists("target") and NPCID("target")
    local target = id and byNPC[id]
    local _, kind, setting = GetInstanceInfo()
    local inside = kind == "party" or kind == "raid"
    if inside then
        wanted = kind == "raid" and ({ "10-player", "25-player", "10-player Heroic", "25-player Heroic" })[setting]
            or setting == 2 and "Heroic" or "Normal"
    end
    local here = inside and (FindPlace((GetInstanceInfo())) or FindPlace(GetRealZoneText()))
    if not target and here and id then      -- some bosses leave a chest, so only the name matches
        for _, entry in ipairs(byPlace[here]) do
            if entry.name == UnitName("target") then target = entry end
        end
    end
    if target then
        ChoosePlace(target.place)
        ChooseBoss(target)
    elseif here and here ~= lastInstance then
        ChoosePlace(here)
    elseif inside then
        PickSet()
    end
    lastInstance = here or nil
    return target ~= nil
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints(frame)
    texture:SetTexture(r, g, b, a)
    return texture
end

local function Label(parent, template, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    label:SetJustifyH(justify or "LEFT")
    return label
end

local function MakeButton(parent, width, height, text, onClick, justify)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    button.bg = Fill(button, 0.16, 0.24, 0.33, 1)
    button.label = Label(button, nil, justify or "CENTER")
    button.label:SetPoint("LEFT", 4, 0)
    button.label:SetPoint("RIGHT", -4, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self) self.label:SetAlpha(0.7) end)
    button:SetScript("OnLeave", function(self) self.label:SetAlpha(1) end)
    return button
end

local function Mark(button, active)
    if active then button.bg:SetTexture(0.25, 0.38, 0.52, 1) else button.bg:SetTexture(0.12, 0.15, 0.19, 1) end
end

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function Words()
    local words = {}
    for word in string.gmatch(string.lower(searchBox:GetText() or ""), "%S+") do words[#words + 1] = word end
    return words
end

local function Collect()
    wipe(results)
    local words, low = Words(), FILTERS[db.filter][2]
    if #words == 0 then
        for _, drop in ipairs(difficulty or {}) do
            if RANK[Item(drop.id).quality] >= low then results[#results + 1] = drop end
        end
        return false
    end
    for _, entry in ipairs(bosses) do
        local bossText = string.lower(entry.name .. " " .. LootLedgerPlaces[entry.place][1])
        for _, set in ipairs(entry.sets) do
            for _, drop in ipairs(set) do
                local item = Item(drop.id)
                if RANK[item.quality] >= low then
                    local text, all = string.lower(item.name) .. " " .. bossText, true
                    for _, word in ipairs(words) do all = all and string.find(text, word, 1, true) end
                    if all then results[#results + 1] = drop end
                end
            end
        end
    end
    return true
end

local function BuildPlaceList()
    wipe(placeList)
    local raid
    for number, entry in ipairs(LootLedgerPlaces) do
        if entry[2] == era then
            if era ~= 4 and entry[3] ~= raid then
                raid = entry[3]
                placeList[#placeList + 1] = { heading = raid and "Raids" or "Dungeons" }
            end
            placeList[#placeList + 1] = { number = number, text = entry[1] }
        end
    end
end

local function DrawLists(searching)
    for i, button in ipairs(eraButtons) do Mark(button, i == era) end
    BuildPlaceList()
    for i, row in ipairs(placeRows) do
        local entry = placeList[i]
        row.entry = entry
        if entry then
            row.label:SetText(entry.heading and Color("ffd100", entry.heading) or entry.text)
            Mark(row, not searching and entry.number and entry.number == place)
        end
        SetShown(row, entry)
    end
    local bossList = place and byPlace[place] or {}
    for i, row in ipairs(bossRows) do
        local entry = bossList[i]
        row.boss = entry
        if entry then
            row.label:SetText(entry.name)
            Mark(row, not searching and entry == boss)
        end
        SetShown(row, entry)
    end
end

local function DrawDrop(row, drop, searching)
    local item = Item(drop.id)
    row.icon:SetTexture(GetItemIcon(drop.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    row.name:SetText(Color(COLORS[item.quality], item.name)
        .. (drop.average and drop.average >= 1.5 and string.format("  x%.2g", drop.average) or ""))
    row.chance:SetText(Percent(drop.chance))
    local notes = {}
    if searching then
        local set = drop.set
        notes[1] = Color("ffd100", set.boss.name) .. ", " .. LootLedgerPlaces[set.boss.place][1]
            .. (#set.boss.sets > 1 and " (" .. ShortDifficulty(set.name) .. ")" or "")
    else
        notes[1] = item.text
    end
    if drop.when then notes[#notes + 1] = Color("ff9040", drop.when) end
    if drop.needs then notes[#notes + 1] = Color("60c0ff", drop.needs) end
    row.text:SetText(table.concat(notes, "  "))
end

local function Refresh()
    Load()
    if not place then ChoosePlace(FindPlace("Molten Core")) end
    local searching = Collect()
    if offset >= #results then offset = 0 end
    DrawLists(searching)

    for i, button in ipairs(difficultyButtons) do
        local set = not searching and boss and boss.sets[i]
        button.set = set
        if set then
            button.label:SetText(ShortDifficulty(set.name))
            Mark(button, set == difficulty)
        end
        SetShown(button, set)
    end
    for i, row in ipairs(rows) do
        local drop = results[offset + i]
        row.drop = drop
        if drop then DrawDrop(row, drop, searching) end
        SetShown(row, drop)
    end
    titleText:SetText(searching and "Search results" or boss.name)
    goldText:SetText(not searching and difficulty and difficulty.gold and "Gold: " .. string.gsub(difficulty.gold, "%-", " to ") or "")
    pageText:SetText(#results == 0 and "Nothing to show" .. (db.filter > 1 and " at this quality" or "")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    filterButton.label:SetText("Show: " .. FILTERS[db.filter][1])
end

local function Turn(pages)
    local new = offset + pages * ROWS
    if new >= 0 and new < #results then
        offset = new
        Refresh()
    end
end

local function ClearSearch()
    searchBox:SetText("")
    searchBox:ClearFocus()
end

local function ItemLink(id)
    local _, link = GetItemInfo(id)
    if link then return link end
    local item = Item(id)       -- not seen by this client yet, so build the link
    return Color(COLORS[item.quality], "|Hitem:" .. id .. ":0:0:0:0:0:0:0:" .. UnitLevel("player") .. "|h[" .. item.name .. "]|h")
end

local function ClickDrop(self)
    local drop = self.drop
    if not drop then return end
    if IsShiftKeyDown() then
        ChatEdit_InsertLink(ItemLink(drop.id))
    elseif IsControlKeyDown() then
        DressUpItemLink(ItemLink(drop.id))
    elseif #Words() > 0 then                -- from a search, open the boss
        local set = drop.set
        ClearSearch()
        ChoosePlace(set.boss.place)
        ChooseBoss(set.boss)
        difficulty, wanted = set, set.name
        Refresh()
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateRows(left)
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, window)
        row:SetWidth(LOOT)
        row:SetHeight(ROW_HEIGHT - 1)
        row:SetPoint("TOPLEFT", left, TOP - 22 - (i - 1) * ROW_HEIGHT)
        Fill(row, 0.12, 0.15, 0.19, 1)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetWidth(27)
        row.icon:SetHeight(27)
        row.icon:SetPoint("LEFT", 1, 0)
        row.name = Label(row)
        row.name:SetPoint("TOPLEFT", 34, -2)
        row.name:SetWidth(LOOT - 110)
        row.name:SetHeight(12)
        row.text = Label(row, "GameFontDisableSmall")
        row.text:SetPoint("BOTTOMLEFT", 34, 2)
        row.text:SetWidth(LOOT - 40)
        row.text:SetHeight(12)
        row.chance = Label(row, nil, "RIGHT")
        row.chance:SetPoint("TOPRIGHT", -6, -2)
        row:SetScript("OnClick", ClickDrop)
        row:SetScript("OnEnter", function(self)
            if not self.drop then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. self.drop.id)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[i] = row
    end
end

local function CreateWindow()
    window = CreateFrame("Frame", "LootLedgerWindow", UIParent)
    window:SetWidth(WIDTH)
    window:SetHeight(HEIGHT)
    window:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    window:SetFrameStrata("HIGH")
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:EnableMouseWheel(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function() window:StartMoving() end)
    window:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        local wx, wy = window:GetCenter()
        local ux, uy = UIParent:GetCenter()
        db.x, db.y = wx - ux, wy - uy
    end)
    window:SetScript("OnMouseWheel", function(_, delta) Turn(-delta) end)
    Fill(window, 0.05, 0.06, 0.08, 0.95)
    tinsert(UISpecialFrames, "LootLedgerWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("LootLedger")
    MakeButton(window, 20, 18, "X", function() window:Hide() end):SetPoint("TOPRIGHT", -8, -7)

    searchBox = CreateFrame("EditBox", nil, window)
    searchBox:SetWidth(220)
    searchBox:SetHeight(20)
    searchBox:SetFontObject(GameFontHighlightSmall)
    searchBox:SetAutoFocus(false)
    searchBox:SetTextInsets(6, 6, 0, 0)
    Fill(searchBox, 0, 0, 0, 0.7)
    searchBox:SetPoint("TOPRIGHT", -36, -6)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function()
        offset, refreshAt = 0, GetTime() + 0.25     -- wait for a pause in typing
        core:Show()
    end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Item or boss")

    for i, name in ipairs(ERAS) do
        local button = MakeButton(window, 43, 16, name, function()
            ClearSearch()
            for number, entry in ipairs(LootLedgerPlaces) do
                if entry[2] == i then
                    ChoosePlace(number)
                    break
                end
            end
            Refresh()
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) * 45, -35)
        eraButtons[i] = button
    end
    for i = 1, LIST_ROWS do
        local y = TOP - (i - 1) * LIST_HEIGHT
        local row = MakeButton(window, PLACES, LIST_HEIGHT - 1, "", function(self)
            if not self.entry.number then return end
            ClearSearch()
            ChoosePlace(self.entry.number)
            Refresh()
        end, "LEFT")
        row:SetPoint("TOPLEFT", 8, y)
        placeRows[i] = row
        row = MakeButton(window, BOSSES, LIST_HEIGHT - 1, "", function(self)
            ClearSearch()
            ChooseBoss(self.boss)
            Refresh()
        end, "LEFT")
        row:SetPoint("TOPLEFT", 8 + PLACES + 8, y)
        bossRows[i] = row
    end

    local left = 8 + PLACES + 8 + BOSSES + 10
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -37)
    titleText:SetWidth(LOOT - 160)
    titleText:SetHeight(12)
    filterButton = MakeButton(window, 150, 16, "", function()
        db.filter, offset = db.filter % #FILTERS + 1, 0
        Refresh()
    end)
    filterButton:SetPoint("TOPLEFT", left + LOOT - 150, -35)
    for i = 1, 4 do
        local button = MakeButton(window, 112, 17, "", function(self)
            difficulty, wanted, offset = self.set, self.set.name, 0
            Refresh()
        end)
        button:SetPoint("TOPLEFT", left + (i - 1) * 115, TOP)
        difficultyButtons[i] = button
    end
    CreateRows(left)
    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 14)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)
    goldText = Label(window, nil, "RIGHT")
    goldText:SetPoint("BOTTOMRIGHT", -10, 16)
    window:Hide()
end

---------------------------------------------------------------------------
-- Item tooltips
---------------------------------------------------------------------------

local function OnItem(tooltip)
    if not db.tips or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = link and tonumber(string.match(link, "item:(%d+)"))
    if not id then return end
    labelled[tooltip] = true
    Load()
    local list = drops[id]
    if not list then return end
    local best = {}
    for i, drop in ipairs(list) do best[i] = drop end
    table.sort(best, function(a, b)
        if a.chance ~= b.chance then return a.chance > b.chance end
        return a.set.boss.number < b.set.boss.number
    end)
    for i = 1, math.min(#best, TIP_LINES) do
        local set = best[i].set
        tooltip:AddDoubleLine(set.boss.name .. (#set.boss.sets > 1 and " (" .. ShortDifficulty(set.name) .. ")" or "")
            .. (best[i].when and ", " .. best[i].when or ""), Percent(best[i].chance), 0.29, 0.64, 1, 1, 1, 1)
    end
    if #best > TIP_LINES then tooltip:AddLine("and " .. #best - TIP_LINES .. " more. See /bossloot", 0.6, 0.6, 0.6) end
    tooltip:Show()  -- resizes the tooltip
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:Hide()
core:SetScript("OnUpdate", function()
    if refreshAt and GetTime() >= refreshAt then
        refreshAt = nil
        core:Hide()
        if window:IsShown() then Refresh() end
    end
end)
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(LootLedgerDB) ~= "table" then LootLedgerDB = {} end
        db = LootLedgerDB
        if db.tips == nil then db.tips = true end
        db.filter = db.filter or 2
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        for _, tooltipName in ipairs(TOOLTIPS) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
    end
end)

SLASH_LOOTLEDGER1 = "/bossloot"
SlashCmdList["LOOTLEDGER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    local id = tonumber(string.match(msg, "item:(%d+)"))
    if command == "tips" then
        db.tips = not db.tips
        Print("item tooltip lines " .. (db.tips and "on." or "off."))
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        Load()
        if id and not drops[id] then
            Print("no boss on the list drops that item.")
            return
        end
        if id then db.filter = 1 end
        searchBox:SetText(id and Item(id).name or msg)
        offset = 0
        window:Show()
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        Load()
        if Follow() then ClearSearch() end
        window:Show()
        Refresh()
    end
end
