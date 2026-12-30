-- SetTracker: every armor set, its bonuses, what you have of it and where to get the rest, for 3.3.5a.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local GREEN, GRAY, GOLD = "40ff40", "9d9d9d", "ffd100"
local BITS = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local FILTERS, ORDERS = { "My class", "Started", "All sets" }, { "Highest first", "Lowest first", "By name", "Most complete" }

local db, class, side
local window, search, setList, pieceList, titleText, bonusText, buttons, scan = nil, nil, nil, nil, nil, nil, {}, nil
local sets, selected, filter, order = {}, nil, 1, 1
local readAt, tries                     -- when to read a set's bonuses again, and how often it was tried
local core = CreateFrame("Frame")

local function Load()
    local byID = {}
    for i, line in ipairs(UI.sets) do
        local id, name, slots, mask, level, itemLevel, quality, bonuses, skill, team = UI.Split(line)
        local set = { id = tonumber(id), name = name, slots = tonumber(slots), mask = tonumber(mask), level = tonumber(level), itemLevel = tonumber(itemLevel), quality = tonumber(quality), skill = skill, team = tonumber(team), bonuses = {}, pieces = {} }
        for count, spell in string.gmatch(bonuses, "(%d+):(%d+)") do set.bonuses[#set.bonuses + 1] = { tonumber(count), tonumber(spell) } end
        sets[i], byID[id] = set, set
    end
    for _, line in ipairs(UI.pieces) do
        local set, id, name, place, level, quality, team, heroic, where = UI.Split(line)
        if team == "" or tonumber(team) == side then
            table.insert(byID[set].pieces, { id = tonumber(id), name = name, place = place, level = tonumber(level), quality = tonumber(quality), heroic = heroic ~= "", where = tonumber(where) })
        end
    end
    UI.sets, UI.pieces = nil, nil
end

local function Have(id)
    for slot = 1, 18 do
        local link = GetInventoryItemLink("player", slot)
        if link and tonumber(string.match(link, "item:(%d+)")) == id then return "worn" end
    end
    return GetItemCount(id, true) > 0 and "yours" or nil
end

-- How many different slots you have, and wear.
local function Count(set)
    local have, worn = {}, {}
    for _, piece in ipairs(set.pieces) do
        local state = Have(piece.id)
        if state then have[piece.place] = true end
        if state == "worn" then worn[piece.place] = true end
    end
    local n, w = 0, 0
    for _ in pairs(have) do n = n + 1 end
    for _ in pairs(worn) do w = w + 1 end
    return n, w
end

-- The words of a bonus are in the item's tooltip only. The game has them once it knows the item.
local function ReadBonuses(set)
    if set.words then return end
    scan:SetOwner(UIParent, "ANCHOR_NONE")
    scan:SetHyperlink("item:" .. set.pieces[1].id)
    local found, n = {}, 0
    for i = 1, scan:NumLines() do
        local line = _G["SetTrackerScanTextLeft" .. i]
        local text = line and line:GetText()
        local count, words = string.match(text or "", "^%((%d+)%) [^:]+: (.+)$")
        if count then
            n = n + 1
            found[n] = { tonumber(count), words }
        end
    end
    if n >= #set.bonuses and n > 0 then set.words = found end
end

local function Refresh(keep)
    if not window:IsShown() then return end
    local words, shown = search.Words(), {}
    for _, set in ipairs(sets) do
        local fits = #set.pieces > 0 and (not set.team or set.team == side)
        if filter == 1 then fits = fits and (set.mask and bit.band(set.mask, BITS[class]) > 0) end
        local text = string.lower(set.name)
        for _, word in ipairs(words) do fits = fits and string.find(text, word, 1, true) end
        if fits then
            set.have, set.worn = Count(set)
            if filter ~= 2 or set.have > 0 then shown[#shown + 1] = set end
        end
    end
    table.sort(shown, function(a, b)
        if order == 4 and a.have / a.slots ~= b.have / b.slots then return a.have / a.slots > b.have / b.slots end
        if order ~= 3 and a.itemLevel ~= b.itemLevel then
            if order == 2 then return a.itemLevel < b.itemLevel end
            return a.itemLevel > b.itemLevel
        end
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    buttons.filter.label:SetText("Show: " .. FILTERS[filter])
    buttons.order.label:SetText("Order: " .. ORDERS[order])
    if not selected then selected = shown[1] end
    setList.empty = filter == 2 and "You have no set pieces yet" or "No sets like that"
    setList.Set(shown, keep)
    if not selected then
        titleText:SetText("")
        bonusText:SetText("")
        pieceList.Set({})
        return
    end
    local set = selected
    set.have, set.worn = Count(set)
    titleText:SetText(Color(UI.QUALITY[set.quality], set.name) .. "  " .. Color(set.have >= set.slots and GREEN or "ffffff", set.have .. " of " .. set.slots))
    ReadBonuses(set)
    local lines = {}
    if set.words then
        for _, bonus in ipairs(set.words) do lines[#lines + 1] = Color(set.worn >= bonus[1] and GREEN or GRAY, bonus[1] .. " pieces: ") .. bonus[2] end
    else
        for _, bonus in ipairs(set.bonuses) do lines[#lines + 1] = Color(set.worn >= bonus[1] and GREEN or GRAY, bonus[1] .. " pieces: ") .. (GetSpellInfo(bonus[2]) or "...") end
        if tries < 6 then readAt = GetTime() + 0.7 end
    end
    if set.skill ~= "" then lines[#lines + 1] = Color(GOLD, "Bonuses need " .. set.skill) end
    bonusText:SetText(table.concat(lines, "\n"))
    pieceList.Set(set.pieces, keep)
end

local function CreateWindow()
    window = UI.Window(800, 520, db)
    search = UI.Search(window, "Search", 170, function() Refresh() end)
    buttons.filter = UI.PutButton(window, "", 12, -32, 150)
    UI.Drop(buttons.filter, function()
        return FILTERS, filter, function(number)
            filter, selected, tries = number, nil, 0
            Refresh()
        end
    end)
    buttons.order = UI.PutButton(window, "", 166, -32, 170)
    UI.Drop(buttons.order, function()
        return ORDERS, order, function(number)
            order = number
            Refresh()
        end
    end)
    setList = UI.List(window, { left = 12, top = -60, width = 324, rows = 14, height = 28, icon = true, pager = true, rightWidth = 60,
        selected = function(entry) return entry == selected end,
        draw = function(row, entry)
            row.icon:SetTexture(GetItemIcon(entry.pieces[1].id) or UI.UNKNOWN_ICON)
            row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name))
            row.text:SetText("Item level " .. entry.itemLevel .. (entry.level > 0 and ", level " .. entry.level or ""))
            row.right:SetText(entry.have > 0 and Color(entry.have >= entry.slots and GREEN or GOLD, entry.have .. "/" .. entry.slots) or Color(GRAY, "0/" .. entry.slots))
        end,
        click = function(entry)
            selected, tries = entry, 0
            Refresh(true)
            pieceList.Set(entry.pieces)
        end })
    titleText = UI.Text(window, "GameFontNormalLarge", 350, -60, 436)
    titleText:SetHeight(18)
    bonusText = UI.Lines(window, nil, 350, -82, 436, 124)
    pieceList = UI.List(window, { left = 348, top = -212, width = 440, rows = 9, height = 28, icon = true, pager = true, aged = true, rightWidth = 70,
        draw = function(row, entry)
            local state = Have(entry.id)
            row.icon:SetTexture(GetItemIcon(entry.id) or UI.UNKNOWN_ICON)
            row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name) .. (entry.heroic and Color(GREEN, " H") or ""))
            row.text:SetText(entry.place .. ", " .. UI.places[entry.where])
            row.right:SetText(state and Color(GREEN, state) or Color(GRAY, entry.level))
        end,
        click = function(entry) UI.ItemClick(entry.id, entry.name, entry.quality) end,
        tip = function(entry)
            UI.ItemTip(entry.id)
            GameTooltip:AddLine(UI.places[entry.where], 1, 0.82, 0, true)
            GameTooltip:AddLine("Shift-click to link it, Ctrl-click to try it on", 0.6, 0.6, 0.6)
        end })
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -14, 14)
    hint:SetText("Green bonuses are active. The bank counts once you have opened it.")
    window:SetScript("OnShow", function() Refresh() end)
    scan = CreateFrame("GameTooltip", "SetTrackerScan", nil, "GameTooltipTemplate")
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(SetTrackerDB) ~= "table" then SetTrackerDB = {} end
        db = SetTrackerDB
    elseif event == "PLAYER_LOGIN" then
        class = select(2, UnitClass("player"))
        side, tries = UnitFactionGroup("player") == "Horde" and 2 or 1, 0
        Load()
        CreateWindow()
        UI.Options(ADDON, "Every armor set, its bonuses, and what you have of it.", "/sets", db, {})
        core:RegisterEvent("UNIT_INVENTORY_CHANGED")
        core:RegisterEvent("BAG_UPDATE")
        core:SetScript("OnUpdate", function()
            if readAt and GetTime() >= readAt then
                readAt, tries = nil, tries + 1
                Refresh(true)
            end
        end)
    elseif event == "BAG_UPDATE" or name == "player" then
        readAt = readAt or window:IsShown() and GetTime() + 0.3 or nil
    end
end)

SLASH_SETTRACKER1 = "/sets"
SLASH_SETTRACKER2 = "/settracker"
SlashCmdList["SETTRACKER"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "" then
        SetShown(window, not window:IsShown())
    elseif msg == "center" then
        window.Center()
    else
        window:Show()
        filter, selected, tries = 3, nil, 0
        search:SetText(msg)
        Refresh()
    end
end
