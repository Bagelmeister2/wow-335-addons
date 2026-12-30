-- MatFinder: what every material is used for, for 3.3.5a.
--
-- The recipes are CraftFinder's, copied by tools/recipes/make_addon_data.py. What you know is
-- read from your own profession windows, so open each profession once per character.

local ADDON, UI = ...
local WIDTH, HEIGHT = 866, 520
local SIDE, LEFT = 256, 280             -- width of the material list, and where the right half begins
local Color, Print = UI.Color, UI.Print
local QUALITY = { Gray = "9d9d9d", White = "ffffff", Green = "1eff00", Blue = "0070dd", Purple = "a335ee", Orange = "ff8000" }
local GREEN, YELLOW, ORANGE, GRAY, RED, BLUE = "40ff40", "ffff00", "ff8040", "9d9d9d", "ff6060", "80c0ff"
-- A spell named after each profession gives its name in the client's language.
local PROFESSION_SPELLS = {
    Alchemy = 2259, Blacksmithing = 2018, Cooking = 2550, Enchanting = 7411, Engineering = 4036, ["First Aid"] = 3273,
    Inscription = 45357, Jewelcrafting = 25229, Leatherworking = 2108, Mining = 2575, Runeforging = 53428, Tailoring = 3908,
}
local TOOLTIPS = { "GameTooltip", "ItemRefTooltip" }
local SHOW = { "All recipes", "My professions", "Recipes I know", "I can make it now" }
local LINES = { 1, 15 }                 -- recipes on a tooltip

local db, chardb
local materials, byID, bySpell          -- filled the first time they are needed
local ranks = {}                        -- profession number -> your skill
local labelled = {}
local window, search, slot, titleText, infoText, detailName, detailText, backButton, professionButton, showButton
local materialList, recipeList
local tabs = {}
local view = "bags"                     -- or "all"
local profession, show = 0, 1           -- profession 0 is every one of them
local item, recipe                      -- the selected ones
local history = {}
local scanAt, refreshAt
local core = CreateFrame("Frame")
local Open

---------------------------------------------------------------------------
-- Recipes
---------------------------------------------------------------------------

local function Load()
    if materials then return end
    materials, byID, bySpell = {}, {}, {}
    for id, name in pairs(UI.materials) do
        local material = { id = id, name = name, text = string.lower(name), recipes = {} }
        materials[#materials + 1], byID[id] = material, material
    end
    table.sort(materials, function(a, b)
        if a.name ~= b.name then return a.name < b.name end
        return a.id < b.id
    end)
    for _, line in ipairs(UI.recipes) do
        local spell, number, skill, name, makes, made, amount, quality, needs, _, place, _, yellow, green, gray, stand, tool, cooldown, also = UI.Split(line)
        local entry = {
            spell = tonumber(spell), profession = tonumber(number), skill = tonumber(skill), name = name, makes = makes ~= "" and makes or name, made = tonumber(made),
            amount = amount ~= "" and amount or nil, quality = quality, place = UI.places[tonumber(place)], yellow = tonumber(yellow), green = tonumber(green), gray = tonumber(gray),
            stand = stand, tool = tool, cooldown = cooldown, also = also, needs = {},
        }
        for id, count in string.gmatch(needs, "(%d+):(%d+)") do
            id, count = tonumber(id), tonumber(count)
            entry.needs[#entry.needs + 1] = { id = id, count = count }
            table.insert(byID[id].recipes, entry)
        end
        bySpell[entry.spell] = entry
    end
    UI.recipes = nil                    -- the packed copy is no longer needed
end

local function Needs(entry, id)
    for _, need in ipairs(entry.needs) do if need.id == id then return need.count end end
end

-- How many times the materials in your bags are enough for.
local function Times(entry)
    local most
    for _, need in ipairs(entry.needs) do
        local times = math.floor((GetItemCount(need.id) or 0) / need.count)
        if not most or times < most then most = times end
    end
    return most or 0
end

-- The color of the skill number: what the recipe would be for you.
local function SkillColor(entry)
    local rank = ranks[entry.profession]
    if not rank or not entry.gray then return "ffffff" end
    if entry.skill and rank < entry.skill then return RED end
    if rank >= entry.gray then return GRAY end
    if rank >= entry.green then return GREEN end
    if entry.yellow and rank >= entry.yellow then return YELLOW end
    return ORANGE
end

-- What you know comes first, then what your professions could learn, then everything else.
local function Rank(entry) return chardb.known[entry.spell] and 1 or ranks[entry.profession] and 2 or 3 end
local function Before(a, b)
    if Rank(a) ~= Rank(b) then return Rank(a) < Rank(b) end
    if a.profession ~= b.profession then return a.profession < b.profession end
    if (a.skill or 0) ~= (b.skill or 0) then return (a.skill or 0) < (b.skill or 0) end
    if a.name ~= b.name then return a.name < b.name end
    return a.spell < b.spell
end

local function Uses(material)
    local list = {}
    for _, entry in ipairs(material.recipes) do
        if (profession == 0 or entry.profession == profession)
            and (show == 1 or show == 2 and ranks[entry.profession] or show == 3 and chardb.known[entry.spell]
                or show == 4 and chardb.known[entry.spell] and Times(entry) > 0) then list[#list + 1] = entry end
    end
    table.sort(list, Before)
    return list
end

local function Professions(material)
    local seen, list = {}, {}
    for _, entry in ipairs(material.recipes) do
        if not seen[entry.profession] then
            seen[entry.profession] = true
            list[#list + 1] = entry.profession
        end
    end
    table.sort(list)
    return list
end

local function Level(entry) return UI.professions[entry.profession] .. (entry.skill and " " .. Color(SkillColor(entry), entry.skill) or "") end
local function Icon(entry) return entry.made and GetItemIcon(entry.made) or select(3, GetSpellInfo(entry.spell)) or UI.UNKNOWN_ICON end

---------------------------------------------------------------------------
-- What this character knows
---------------------------------------------------------------------------

local function ReadRanks()
    local numbers = {}
    for number, name in ipairs(UI.professions) do numbers[GetSpellInfo(PROFESSION_SPELLS[name]) or name] = number end
    wipe(ranks)
    for i = 1, GetNumSkillLines() do
        local name, header, _, rank = GetSkillLineInfo(i)
        if not header and numbers[name] then ranks[numbers[name]] = rank end
    end
end

-- Reads the open profession window. Another player's linked window is skipped.
local function ScanWindow()
    if IsTradeSkillLinked() then return end
    for i = 1, GetNumTradeSkills() do
        local link = GetTradeSkillRecipeLink(i)     -- nil for headers
        local spell = link and tonumber(string.match(link, "enchant:(%d+)"))
        if spell and not chardb.known[spell] then
            chardb.known[spell] = true
            refreshAt = GetTime()
        end
    end
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------

local function Materials()
    local list, words = {}, search.Words()
    for _, material in ipairs(materials) do
        local fits = #words > 0 or view == "all" or (GetItemCount(material.id) or 0) > 0      -- a search looks everywhere
        for _, word in ipairs(words) do fits = fits and string.find(material.text, word, 1, true) end
        if fits then list[#list + 1] = material end
    end
    return list
end

local function ItemName(id, name)
    local _, _, quality = GetItemInfo(id)
    return Color(UI.QUALITY[quality or 1], name)
end

local function DrawDetail()
    if not recipe then
        detailName:SetText("")
        detailText:SetText(item and Color(GRAY, "Click a recipe for its materials and where to learn it. Right-click one to see what its result is used for.") or "")
        return
    end
    local parts = {}
    for _, need in ipairs(recipe.needs) do
        local have = GetItemCount(need.id) or 0
        parts[#parts + 1] = Color(have >= need.count and GREEN or RED, have .. "/" .. need.count) .. " " .. byID[need.id].name
    end
    local lines = { Color("ffd100", "Materials: ") .. table.concat(parts, ", ") }
    local extra = {}
    for _, text in ipairs({ recipe.stand ~= "" and "at " .. recipe.stand or "", recipe.tool ~= "" and "with " .. recipe.tool or "", recipe.also, recipe.cooldown ~= "" and "cooldown " .. recipe.cooldown or "" }) do
        if text and text ~= "" then extra[#extra + 1] = text end
    end
    if #extra > 0 then lines[#lines + 1] = Color("ffd100", "Also: ") .. table.concat(extra, ", ") end
    lines[#lines + 1] = Color("ffd100", "Learn it: ") .. (chardb.known[recipe.spell] and Color(GREEN, "you know it. ") or "") .. string.gsub(recipe.place, "\n", "; ")
    detailName:SetText(Color(QUALITY[recipe.quality] or "ffffff", recipe.name) .. (recipe.amount and Color(GRAY, "  makes " .. recipe.amount) or ""))
    detailText:SetText(table.concat(lines, "\n"))
end

local EMPTY = { "Not used in any recipe", "Not used by your professions", "You know no recipe with it. Open your profession windows once.", "Nothing you can make right now" }

local function Refresh(keep)
    if not window:IsShown() then return end
    Load()
    for name, tab in pairs(tabs) do UI.Mark(tab, name == view and #search.Words() == 0) end
    materialList.empty = view == "bags" and #search.Words() == 0 and "No materials in your bags" or "No material with that name"
    materialList.Set(Materials(), keep)
    local material = item and byID[item]
    slot.icon:SetTexture(material and (GetItemIcon(item) or UI.UNKNOWN_ICON) or "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
    professionButton.label:SetText(profession == 0 and "All professions" or UI.professions[profession])
    showButton.label:SetText("Show: " .. SHOW[show])
    UI.SetShown(backButton, #history > 0)
    if material then
        titleText:SetText(ItemName(item, material.name))
        infoText:SetText(string.format("You have %d. Used in %d %s.", GetItemCount(item) or 0, #material.recipes, #material.recipes == 1 and "recipe" or "recipes"))
    else
        titleText:SetText("Pick a material")
        infoText:SetText("Or drop an item from your bags on the square.")
    end
    recipeList.empty = not material and "" or EMPTY[show]
    recipeList.Set(material and Uses(material) or {}, keep)
    DrawDetail()
end

-- Shows what an item is used for. Returns false for an item that no recipe needs.
function Open(id, back)
    Load()
    if not byID[id] then return false end
    if item and item ~= id and not back then history[#history + 1] = item end
    item, recipe, profession = id, nil, 0
    if not window:IsShown() then window:Show() else Refresh(true) end
    return true
end

local function NotUsed(id, name)
    Print((name or GetItemInfo(id) or "item " .. id) .. " is not used in any recipe.")
end

local function Drop()
    local kind, id = GetCursorInfo()
    if kind ~= "item" then return end
    ClearCursor()
    if not Open(id) then NotUsed(id) end
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    search = UI.Search(window, "Material", 170, function() Refresh() end)
    for i, tab in ipairs({ { "bags", "In my bags" }, { "all", "All materials" } }) do
        tabs[tab[1]] = UI.PutButton(window, tab[2], 12 + (i - 1) * 128, -32, 124, function()
            view = tab[1]
            search.Clear()
            Refresh()
        end)
    end
    materialList = UI.List(window, { left = 12, top = -58, width = SIDE, rows = 14, height = 29, icon = true, pager = true, rightWidth = 44,
        selected = function(entry) return entry.id == item end,
        draw = function(row, entry)
            local have = GetItemCount(entry.id) or 0
            row.icon:SetTexture(GetItemIcon(entry.id) or UI.UNKNOWN_ICON)
            row.name:SetText(ItemName(entry.id, entry.name))
            row.right:SetText(have > 0 and Color(BLUE, have) or "")
            local names = {}
            for i, number in ipairs(Professions(entry)) do names[i] = UI.professions[number] end
            row.text:SetText(#entry.recipes .. (#entry.recipes == 1 and " recipe, " or " recipes, ") .. table.concat(names, ", "))
        end,
        click = function(entry)
            if not UI.ItemClick(entry.id, entry.name, select(3, GetItemInfo(entry.id)) or 1) then Open(entry.id) end
        end,
        tip = function(entry) UI.ItemTip(entry.id) end })

    slot = CreateFrame("Button", nil, window)       -- takes an item from your bags
    slot:SetWidth(36)
    slot:SetHeight(36)
    slot:SetPoint("TOPLEFT", LEFT, -32)
    slot.icon = slot:CreateTexture(nil, "ARTWORK")
    slot.icon:SetAllPoints(slot)
    slot:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    slot:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    slot:SetScript("OnReceiveDrag", Drop)
    slot:SetScript("OnClick", Drop)
    slot:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if item then UI.ItemTip(item) else GameTooltip:SetText("Drop an item here") end
        GameTooltip:Show()
    end)
    slot:SetScript("OnLeave", function() GameTooltip:Hide() end)
    titleText = UI.Text(window, "GameFontNormalLarge", LEFT + 44, -34, 330)
    titleText:SetHeight(16)
    infoText = UI.Text(window, "GameFontHighlightSmall", LEFT + 44, -54, 330)
    backButton = UI.PutButton(window, "Back", WIDTH - 12 - 70, -32, 70, function() Open(table.remove(history), true) end)
    professionButton = UI.Drop(UI.PutButton(window, "", LEFT, -76, 170), function()
        local texts, numbers, current = { "All professions" }, { 0 }, 1
        for _, number in ipairs(item and Professions(byID[item]) or {}) do
            texts[#texts + 1], numbers[#numbers + 1] = UI.professions[number] .. (ranks[number] and Color(GRAY, "  yours: " .. ranks[number]) or ""), number
            if number == profession then current = #texts end
        end
        return texts, current, function(number)
            profession, recipe = numbers[number], nil
            Refresh()
        end
    end)
    showButton = UI.Drop(UI.PutButton(window, "", LEFT + 176, -76, 190), function()
        return SHOW, show, function(number)
            show, recipe = number, nil
            Refresh()
        end
    end)
    recipeList = UI.List(window, { left = LEFT, top = -102, width = WIDTH - LEFT - 12, rows = 9, height = 29, icon = true, pager = true, aged = true, rightWidth = 110,
        selected = function(entry) return entry == recipe end,
        draw = function(row, entry)
            local times, known = Times(entry), chardb.known[entry.spell]
            row.icon:SetTexture(Icon(entry))
            row.name:SetText(Color(QUALITY[entry.quality] or "ffffff", entry.name))
            row.text:SetText(Level(entry) .. ", needs " .. Needs(entry, item) .. (entry.made and byID[entry.made] and Color(GRAY, ", used further") or ""))
            row.right:SetText((known and Color(GREEN, "known") or "") .. (times > 0 and Color(BLUE, (known and "  " or "") .. "x" .. times) or ""))
        end,
        click = function(entry, mouse)
            if IsShiftKeyDown() then
                ChatEdit_InsertLink(GetSpellLink(entry.spell) or entry.name)
            elseif mouse == "RightButton" then
                if not entry.made or not Open(entry.made) then NotUsed(entry.made, entry.makes) end
            else
                recipe = entry
                Refresh(true)
            end
        end,
        tip = function(entry)
            GameTooltip:SetHyperlink(entry.made and "item:" .. entry.made or "enchant:" .. entry.spell)
            GameTooltip:AddLine("Right-click: what this is used for", 0.6, 0.6, 0.6)
        end })
    UI.Panel(window, LEFT, -402, WIDTH - LEFT - 12, 100)
    detailName = UI.Text(window, "GameFontNormal", LEFT + 10, -409, WIDTH - LEFT - 34)
    detailText = UI.Lines(window, "GameFontHighlightSmall", LEFT + 10, -426, WIDTH - LEFT - 34, 72)
    window:SetScript("OnShow", function() Refresh() end)
end

---------------------------------------------------------------------------
-- Item tooltips: the recipes by name, yours first
---------------------------------------------------------------------------

local function OnItem(tooltip)
    if not db.tips or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = link and tonumber(string.match(link, "item:(%d+)"))
    if not id then return end
    Load()
    local material = byID[id]
    if not material then return end
    labelled[tooltip] = true            -- recipes set their item twice
    local list = {}
    for _, entry in ipairs(material.recipes) do
        if not db.mine or ranks[entry.profession] then list[#list + 1] = entry end
    end
    if #list == 0 then return end
    table.sort(list, Before)
    tooltip:AddDoubleLine("Used for", #list .. (#list == 1 and " recipe" or " recipes"), 0.29, 0.64, 1, 0.6, 0.6, 0.6)
    for i = 1, math.min(db.lines, #list) do
        local entry = list[i]
        tooltip:AddDoubleLine("  " .. (chardb.known[entry.spell] and Color(GREEN, "+ ") or "") .. Color(QUALITY[entry.quality] or "ffffff", entry.name), Level(entry), 1, 1, 1, 0.8, 0.8, 0.8)
    end
    if #list > db.lines then tooltip:AddLine("  and " .. #list - db.lines .. " more, see /mats", 0.6, 0.6, 0.6) end
    tooltip:Show()                      -- resizes the tooltip
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:Hide()
core:SetScript("OnUpdate", function()
    local now = GetTime()
    if scanAt and now >= scanAt then
        scanAt = nil
        ScanWindow()
    end
    if refreshAt and now >= refreshAt then
        refreshAt = nil
        Refresh(true)
    end
    if not scanAt and not refreshAt then core:Hide() end
end)
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(MatFinderDB) ~= "table" then MatFinderDB = {} end
        if type(MatFinderCharDB) ~= "table" then MatFinderCharDB = {} end
        db, chardb = MatFinderDB, MatFinderCharDB
        for key, value in pairs({ tips = true, mine = false, lines = 5 }) do if db[key] == nil then db[key] = value end end
        chardb.known = chardb.known or {}
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        local page = UI.Options(ADDON, "What every material is used for.", "/mats", db, {
            { "Show the recipes on item tooltips", "tips", "tips" }, { "On tooltips, only recipes of my professions", "mine", "mine" } })
        UI.Slider(page, "MatFinderLines", "Recipes on a tooltip", 20, -178, LINES, function() return db.lines end, function(value) db.lines = value end)
        ReadRanks()
        for _, tooltipName in ipairs(TOOLTIPS) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
        -- Shift-click an item while the cursor is in the search box.
        hooksecurefunc("ChatEdit_InsertLink", function(link)
            local id = window:IsShown() and search:HasFocus() and link and tonumber(string.match(link, "item:(%d+)"))
            if not id then return end
            search.Clear()
            if not Open(id) then NotUsed(id) end
        end)
        for _, other in ipairs({ "SKILL_LINES_CHANGED", "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "BAG_UPDATE" }) do core:RegisterEvent(other) end
    elseif event == "SKILL_LINES_CHANGED" then
        ReadRanks()
        refreshAt = GetTime() + 0.3
        core:Show()
    elseif event == "BAG_UPDATE" then
        if window:IsShown() then
            refreshAt = GetTime() + 0.3
            core:Show()
        end
    else                                -- a profession window opened or changed; wait for it to settle
        scanAt = GetTime() + 0.3
        core:Show()
    end
end)

SLASH_MATFINDER1 = "/mats"
SLASH_MATFINDER2 = "/matfinder"
SlashCmdList["MATFINDER"] = function(msg)
    msg = UI.Trim(msg)
    local command, id = string.lower(msg), tonumber(string.match(msg, "item:(%d+)") or string.match(msg, "^%d+$"))
    if command == "tips" or command == "mine" then
        db[command] = not db[command]
        Print((command == "tips" and "recipes on item tooltips " or "only your professions on tooltips ") .. (db[command] and "on." or "off."))
    elseif command == "center" then
        window.Center()
    elseif command == "forget" then
        wipe(chardb.known)
        Print("known recipes cleared for this character. Open your profession windows to add them again.")
        Refresh(true)
    elseif id then
        if not Open(id) then NotUsed(id) end
    elseif command == "help" then
        Print("/mats | NAME | [item link] | tips | mine | forget | center")
    elseif msg ~= "" then
        search:SetText(msg)
        window:Show()
        Refresh()
        local found = materialList.entries
        local only = #found == 1 and found[1]
        for _, material in ipairs(found) do if material.text == command then only = material end end      -- "thorium bar", not the enchanted one
        if only then Open(only.id) end
    elseif window:IsShown() then
        window:Hide()
    else
        window:Show()
    end
end
