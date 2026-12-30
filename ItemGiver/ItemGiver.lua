-- ItemGiver: find any item and give it to a player, for 3.3.5a and AzerothCore.
--
-- The window types .additem and .send items for you. The server still decides
-- whether your account may use them.

local ADDON, UI = ...
local WIDTH, HEIGHT = 800, 480
local Color, Print = UI.Color, UI.Print
local QUALITIES = { poor = 0, gray = 0, common = 1, white = 1, uncommon = 2, green = 2, rare = 3, blue = 3, epic = 4, purple = 4, legendary = 5, orange = 5, heirloom = 7 }
local MIN_QUALITY = { { "Any quality", 0 }, { "Green and better", 2 }, { "Blue and better", 3 }, { "Purple and better", 4 }, { "Orange", 5 } }
local MOST_FOUND = 2000
local MAIL_STACKS = 12      -- the most a letter can hold
local RECENT = 40

local db
local window, kindList, itemList, search, countBox, nameBox, titleText, infoText, icon, qualityButton, favoriteButton, undoButton
local kinds = { "Favorites", "Recent" }
local kind = 3
local selected
local small = {}            -- lower-case copies for searching, made when first needed
local lastGiven

-- Every line then has a line break on both sides, which keeps the searches below simple.
for i, text in ipairs(UI.items) do UI.items[i] = "\n" .. text end

---------------------------------------------------------------------------
-- Finding items
---------------------------------------------------------------------------

local function Entry(line)
    local id, name, quality, sort, slot, level, need, stack = UI.Split(line)
    return { id = tonumber(id), name = name, quality = tonumber(quality), sort = sort, slot = slot, level = level, need = need, stack = tonumber(stack) }
end

local function FindID(id)
    for _, text in ipairs(UI.items) do
        local line = string.match(text, "\n(" .. id .. "~[^\n]*)")
        if line then return Entry(line) end
    end
end

-- Adds items of one kind that match every word. A word can be part of the name, type or slot, or a quality.
local function Collect(found, number, words, quality, low)
    local text = UI.items[number]
    if #words == 0 then
        for line in string.gmatch(text, "[^\n]+") do
            if tonumber(string.match(line, "^%d+~[^~]*~(%d)")) >= low then found[#found + 1] = Entry(line) end
            if #found >= MOST_FOUND then return end
        end
        return
    end
    small[number] = small[number] or string.lower(text)
    local lower, at = small[number], 1
    while true do
        local hit = string.find(lower, words[1], at, true)
        if not hit then return end
        local from = hit
        while string.byte(lower, from - 1) ~= 10 do from = from - 1 end
        local to = string.find(lower, "\n", hit, true)
        local line = string.sub(lower, from, to - 1)
        local fits = true
        for i = 2, #words do fits = fits and string.find(line, words[i], 1, true) end
        if fits then
            local own = tonumber(string.match(line, "^%d+~[^~]*~(%d)"))
            if own >= low and (not quality or own == quality) then found[#found + 1] = Entry(string.sub(text, from, to - 1)) end
            if #found >= MOST_FOUND then return end
        end
        at = to
    end
end

local function Refresh()
    local words, quality, id = {}, nil, nil
    for _, word in ipairs(search.Words()) do
        if QUALITIES[word] then quality = QUALITIES[word] else words[#words + 1] = word end
    end
    if #words == 1 and tonumber(words[1]) then id = tonumber(words[1]) end
    local found, searching = {}, #words > 0 or quality ~= nil
    local low = MIN_QUALITY[db.quality][2]
    if id then
        found[1] = FindID(id)
    elseif kind <= 2 and not searching then
        for _, line in ipairs(kind == 1 and db.favorites or db.recent) do found[#found + 1] = Entry(line) end
    else
        for number = 1, #UI.items do
            if searching or number == kind - 2 then Collect(found, number, words, quality, low) end
        end
        if searching then
            local first = words[1] or ""
            for _, entry in ipairs(found) do    -- names that start with the first word come first
                entry.rank = string.sub(string.lower(entry.name), 1, #first) == first and 0 or 1
            end
            table.sort(found, function(a, b)
                if a.rank ~= b.rank then return a.rank < b.rank end
                if a.name ~= b.name then return a.name < b.name end
                return a.id < b.id
            end)
        end
    end
    itemList.empty = searching and "Nothing found" or kind == 1 and "No favorites yet" or "Nothing here"
    kindList.Draw()
    itemList.Set(found)
    qualityButton.label:SetText(MIN_QUALITY[db.quality][1])
end

---------------------------------------------------------------------------
-- Giving
---------------------------------------------------------------------------

local function Line(entry)
    return table.concat({ entry.id, entry.name, entry.quality, entry.sort, entry.slot, entry.level, entry.need, entry.stack }, "~")
end

local function Position(list, id)
    for i, line in ipairs(list) do
        if string.match(line, "^%d+") == tostring(id) then return i end
    end
end

local function ShowItem()
    UI.SetShown(icon, selected)
    if not selected then
        titleText:SetText("Pick an item")
        infoText:SetText("")
        favoriteButton.label:SetText("Add favorite")
        return
    end
    icon:SetTexture(GetItemIcon(selected.id) or UI.UNKNOWN_ICON)
    titleText:SetText(Color(UI.QUALITY[selected.quality], selected.name))
    local lines = { "ID " .. selected.id }
    if selected.sort ~= "" or selected.slot ~= "" then lines[#lines + 1] = UI.Trim(selected.sort .. " " .. selected.slot) end
    lines[#lines + 1] = "Item level " .. selected.level .. (selected.need ~= "" and ", needs level " .. selected.need or "")
    lines[#lines + 1] = selected.stack > 1 and "Stacks to " .. selected.stack or "Does not stack"
    infoText:SetText(table.concat(lines, "\n"))
    favoriteButton.label:SetText(Position(db.favorites, selected.id) and "Remove favorite" or "Add favorite")
end

local function Select(entry)
    selected = entry
    ShowItem()
    itemList.Draw()
end

local function Count()
    local count = tonumber(countBox.Get())
    if not count or count < 1 or count > 10000 or count % 1 ~= 0 then
        Print("the number must be from 1 to 10000.")
        return nil
    end
    return count
end

local function Remember()
    local at = Position(db.recent, selected.id)
    if at then table.remove(db.recent, at) end
    table.insert(db.recent, 1, Line(selected))
    db.recent[RECENT + 1] = nil
    if kind == 2 and #search.Words() == 0 then Refresh() end
end

local function Give(names)
    if not selected then
        Print("pick an item first.")
        return
    end
    local count = Count()
    if not count or #names == 0 then return end
    local lines = {}
    for i, name in ipairs(names) do lines[i] = "additem " .. name .. " " .. selected.id .. " " .. count end
    if UI.Command(unpack(lines)) then
        lastGiven = { id = selected.id, name = selected.name, count = count, names = names }
        undoButton:Enable()
        Remember()
        Print("giving " .. count .. " x " .. selected.name .. " to " .. table.concat(names, ", ") .. ".")
    end
end

local function TargetName()
    if UnitExists("target") and UnitIsPlayer("target") then return (UnitName("target")) end
    Print("select a player first.")
end

local function GroupNames()
    local names = { (UnitName("player")) }
    local raid = GetNumRaidMembers()
    if raid > 0 then names = {} end
    for i = 1, raid > 0 and raid or GetNumPartyMembers() do
        local unit = (raid > 0 and "raid" or "party") .. i
        if UnitIsConnected(unit) then names[#names + 1] = (UnitName(unit)) end
    end
    return names
end

local function GiveGroup()
    local names = GroupNames()
    if selected and Count() and UI.Confirm("give " .. countBox.Get() .. " x " .. selected.name .. " to all " .. #names .. " in your group") then Give(names) end
end

local function PlainName(name)
    if string.find(name, "^[^%s%d%p]+$") then return name end
    Print("type one character name.")
end

local function Mail()
    if not selected then
        Print("pick an item first.")
        return
    end
    local count, name = Count(), PlainName(nameBox.Get())
    if not count or not name then return end
    if count > selected.stack * MAIL_STACKS then
        Print("a letter holds " .. MAIL_STACKS .. " stacks, so at most " .. selected.stack * MAIL_STACKS .. " of these.")
        return
    end
    if UI.Command("send items " .. name .. ' "A gift" "Enjoy!" ' .. selected.id .. ":" .. count) then
        Remember()
        Print("mailing " .. count .. " x " .. selected.name .. " to " .. name .. ".")
    end
end

local function TakeBack()
    if not lastGiven then return end
    local last = lastGiven
    if not UI.Confirm("take " .. last.count .. " x " .. last.name .. " back from " .. table.concat(last.names, ", ")) then return end
    local lines = {}
    for i, name in ipairs(last.names) do lines[i] = "additem " .. name .. " " .. last.id .. " -" .. last.count end
    UI.Command(unpack(lines))
    lastGiven = nil
    undoButton:Disable()
end

local function ToggleFavorite()
    if not selected then return end
    local at = Position(db.favorites, selected.id)
    if at then table.remove(db.favorites, at) else db.favorites[#db.favorites + 1] = Line(selected) end
    ShowItem()
    if kind == 1 and #search.Words() == 0 then Refresh() end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    for _, name in ipairs(UI.kinds) do kinds[#kinds + 1] = name end
    search = UI.Search(window, "Name, type, slot, quality or ID", 230, Refresh)
    kindList = UI.List(window, { left = 8, top = -56, width = 130, rows = #kinds, height = 24, rightWidth = 5,
        selected = function(entry) return kinds[kind] == entry and #search.Words() == 0 end,
        draw = function(row, entry) row.name:SetText(entry) end,
        click = function(entry)
            for i, name in ipairs(kinds) do
                if name == entry then kind = i end
            end
            search.Clear()
            Refresh()
        end })
    kindList.Set(kinds)
    itemList = UI.List(window, { left = 148, top = -56, width = 390, rows = 13, height = 29, icon = true, pager = true,
        selected = function(entry) return selected and entry.id == selected.id end,
        draw = function(row, entry)
            row.icon:SetTexture(GetItemIcon(entry.id) or UI.UNKNOWN_ICON)
            row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name))
            row.right:SetText(entry.id)
            local parts = UI.Trim(entry.sort .. " " .. entry.slot)
            row.text:SetText((parts ~= "" and parts .. ", " or "") .. "item level " .. entry.level .. (entry.need ~= "" and ", needs " .. entry.need or ""))
        end,
        click = function(entry)
            if not UI.ItemClick(entry.id, entry.name, entry.quality) then Select(entry) end
        end,
        tip = function(entry) UI.ItemTip(entry.id) end })
    qualityButton = UI.PutButton(window, "", 148, -30, 150)
    UI.Drop(qualityButton, function()
        return MIN_QUALITY, db.quality, function(number)
            db.quality = number
            Refresh()
        end
    end)

    local left, wide = 554, 236
    UI.Panel(window, left - 4, -56, wide + 4, HEIGHT - 72, true)
    icon = window:CreateTexture(nil, "ARTWORK")
    icon:SetWidth(36)
    icon:SetHeight(36)
    icon:SetPoint("TOPLEFT", left, -60)
    titleText = UI.Lines(window, "GameFontNormal", left + 42, -62, wide - 44, 28)
    infoText = UI.Lines(window, nil, left, -104, wide, 60)
    UI.Text(window, "GameFontNormalSmall", left, -172):SetText("How many")
    countBox = UI.Box(window, "Count", left + 70, -168, 60)
    countBox:SetText("1")
    UI.PutButton(window, "1 stack", left + 140, -168, 80, function() countBox:SetText(tostring(selected and selected.stack or 1)) end)
    UI.PutButton(window, "Give to me", left, -198, wide - 8, function() Give({ (UnitName("player")) }) end, 24)
    UI.PutButton(window, "Give to target", left, -226, 112, function()
        local name = TargetName()
        if name then Give({ name }) end
    end, 22)
    UI.PutButton(window, "Give to group", left + 116, -226, 112, GiveGroup, 22)
    undoButton = UI.PutButton(window, "Take the last gift back", left, -252, wide - 8, TakeBack, 22)
    undoButton:Disable()
    UI.Text(window, "GameFontNormalSmall", left, -290):SetText("Mail to, even offline")
    nameBox = UI.Box(window, "Name", left, -306, 140, Mail)
    UI.PutButton(window, "Mail", left + 148, -306, 80, Mail)
    favoriteButton = UI.PutButton(window, "", left, -344, 112, ToggleFavorite, 22)
    UI.PutButton(window, "Link in chat", left + 116, -344, 112, function()
        if selected and not ChatEdit_InsertLink(UI.ItemLink(selected.id, selected.name, selected.quality)) then Print("open a chat line first.") end
    end, 22)
    local note = UI.Lines(window, "GameFontDisableSmall", left, -376, wide - 8, 50)
    note:SetText("Shift-click an item to link it, Ctrl-click to try it on. Needs a GM account.")
    ShowItem()
    window:SetScript("OnShow", Refresh)
end

local core = CreateFrame("Frame")
core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(ItemGiverDB) ~= "table" then ItemGiverDB = {} end
        db = ItemGiverDB
        db.favorites, db.recent, db.quality = db.favorites or {}, db.recent or {}, db.quality or 1
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        UI.Options(ADDON, "Find any item and give it to a player. Needs a GM account.", "/give", db, {})
    end
end)

SLASH_ITEMGIVER1 = "/give"
SLASH_ITEMGIVER2 = "/itemgiver"
SlashCmdList["ITEMGIVER"] = function(msg)
    msg = UI.Trim(msg)
    local id = string.match(msg, "item:(%d+)")
    if string.lower(msg) == "center" then
        window.Center()
    elseif msg ~= "" then
        window:Show()
        search:SetText(id or msg)
        Refresh()
        if itemList.entries[1] and (id or #itemList.entries == 1) then Select(itemList.entries[1]) end
    else
        UI.SetShown(window, not window:IsShown())
    end
end
