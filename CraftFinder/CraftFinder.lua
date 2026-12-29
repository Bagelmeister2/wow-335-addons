-- CraftFinder: every crafting recipe, with materials and where to learn it, for 3.3.5a.
--
-- The recipe list is built in. What you know is read from your own profession
-- windows, so open each profession once per character.

local ADDON = "CraftFinder"
local WIDTH, HEIGHT = 790, 480
local SIDE, LIST, DETAIL = 112, 345, 297
local ROWS, ROW_HEIGHT = 19, 21
local MATERIALS = 8
local FILTERS = { "All", "Can make now", "Known", "Not known" }
-- A spell named after each profession gives its name in the client's language.
local PROFESSION_SPELLS = {
    Alchemy = 2259, Blacksmithing = 2018, Cooking = 2550, Enchanting = 7411, Engineering = 4036, ["First Aid"] = 3273,
    Inscription = 45357, Jewelcrafting = 25229, Leatherworking = 2108, Mining = 2575, Runeforging = 53428, Tailoring = 3908,
}
local TOOLTIPS = { "GameTooltip", "ItemRefTooltip" }
local QUALITY = { Gray = "9d9d9d", White = "ffffff", Green = "1eff00", Blue = "0070dd", Purple = "a335ee", Orange = "ff8000" }
local ORANGE, YELLOW, GREEN, GRAY, RED, WHITE = "ff8040", "ffff00", "40bf40", "909090", "ff4040", "ffffff"

local db, chardb
local recipes, bySpell, makers, users   -- filled the first time they are needed
local ranks = {}                        -- profession number -> skill
local labelled = {}
local window, searchBox, titleText, pageText, filterButton
local nameText, makesText, infoText
local sideButtons, rows, materialRows = {}, {}, {}
local results = {}
local profession = 0                    -- 0 is every profession
local filter, offset = 1, 0
local selected
local item, itemMode                    -- set while listing the recipes for one item
local scanAt, refreshAt
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffCraftFinder|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

---------------------------------------------------------------------------
-- Recipes
---------------------------------------------------------------------------

local function Add(index, id, recipe)
    local list = index[id]
    if not list then
        list = {}
        index[id] = list
    end
    list[#list + 1] = recipe
end

local function Load()
    if recipes then return end
    recipes, bySpell, makers, users = {}, {}, {}, {}
    for number, line in ipairs(CraftFinderRecipes) do
        local f, n = {}, 0
        for field in string.gmatch(line .. "~", "([^~]*)~") do
            n = n + 1
            if field ~= "" then f[n] = field end
        end
        local recipe = {
            spell = tonumber(f[1]), profession = tonumber(f[2]), skill = tonumber(f[3]), name = f[4], makes = f[5] or f[4],
            item = tonumber(f[6]), amount = f[7], quality = f[8], how = f[10], place = CraftFinderPlaces[tonumber(f[11])],
            cost = tonumber(f[12]), yellow = tonumber(f[13]), green = tonumber(f[14]), gray = tonumber(f[15]),
            stand = f[16], tool = f[17], cooldown = f[18], needs = f[19], materials = {},
        }
        local text = recipe.name .. " " .. recipe.makes
        for id, count in string.gmatch(f[9] or "", "(%d+):(%d+)") do
            id = tonumber(id)
            recipe.materials[#recipe.materials + 1] = { id = id, count = tonumber(count) }
            text = text .. " " .. CraftFinderMaterials[id]
            Add(users, id, recipe)
        end
        recipe.text = string.lower(text)
        if recipe.item then Add(makers, recipe.item, recipe) end
        bySpell[recipe.spell] = recipe
        recipes[number] = recipe
    end
    CraftFinderRecipes = nil    -- the packed copy is no longer needed
end

-- How many times the materials in your bags are enough for.
local function CanMake(recipe)
    local most
    for _, material in ipairs(recipe.materials) do
        local times = math.floor((GetItemCount(material.id) or 0) / material.count)
        if not most or times < most then most = times end
    end
    return most or 0
end

local function SkillColor(recipe)
    local rank = ranks[recipe.profession]
    if not rank or not recipe.gray then return WHITE end
    if recipe.skill and rank < recipe.skill then return RED end
    if rank >= recipe.gray then return GRAY end
    if rank >= recipe.green then return GREEN end
    if recipe.yellow and rank >= recipe.yellow then return YELLOW end
    return ORANGE
end

local function Icon(recipe)
    return recipe.item and GetItemIcon(recipe.item) or select(3, GetSpellInfo(recipe.spell))
        or "Interface\\Icons\\INV_Misc_QuestionMark"
end

---------------------------------------------------------------------------
-- What this character knows
---------------------------------------------------------------------------

local function ReadRanks()
    local numbers = {}
    for number, name in ipairs(CraftFinderProfessions) do
        numbers[GetSpellInfo(PROFESSION_SPELLS[name]) or name] = number
    end
    wipe(ranks)
    for i = 1, GetNumSkillLines() do
        local name, header, _, rank = GetSkillLineInfo(i)
        if not header and numbers[name] then ranks[numbers[name]] = rank end
    end
end

-- Reads the open profession window. Another player's linked window is skipped.
local function ScanWindow()
    if IsTradeSkillLinked() then return end
    local new = 0
    for i = 1, GetNumTradeSkills() do
        local link = GetTradeSkillRecipeLink(i)     -- nil for headers
        local spell = link and tonumber(string.match(link, "enchant:(%d+)"))
        if spell and not chardb.known[spell] then
            chardb.known[spell] = true
            new = new + 1
        end
    end
    if new > 0 then
        Print(new .. (new == 1 and " known recipe added." or " known recipes added."))
        refreshAt = GetTime()
    end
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

local function MakeButton(parent, width, height, text, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    button.bg = Fill(button, 0.16, 0.24, 0.33, 1)
    button.label = Label(button, nil, "CENTER")
    button.label:SetPoint("LEFT", 4, 0)
    button.label:SetPoint("RIGHT", -4, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self) self.bg:SetTexture(0.25, 0.38, 0.52, 1) end)
    button:SetScript("OnLeave", function(self) self.bg:SetTexture(0.16, 0.24, 0.33, 1) end)
    return button
end

local function IconRow(parent, width, onClick)
    local row = CreateFrame("Button", nil, parent)
    row:SetWidth(width)
    row:SetHeight(ROW_HEIGHT - 1)
    row.bg = Fill(row, 0.12, 0.15, 0.19, 1)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetWidth(18)
    row.icon:SetHeight(18)
    row.icon:SetPoint("LEFT", 1, 0)
    row.name = Label(row)
    row.name:SetPoint("LEFT", 24, 0)
    row.name:SetHeight(12)
    row.right = Label(row, nil, "RIGHT")
    row.right:SetPoint("RIGHT", -5, 0)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnClick", onClick)
    row:SetScript("OnEnter", function(self)
        if not self.link then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetHyperlink(self.link)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return row
end

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function Passes(recipe, words)
    if profession ~= 0 and recipe.profession ~= profession then return false end
    for _, word in ipairs(words) do
        if not string.find(recipe.text, word, 1, true) then return false end
    end
    if filter == 2 then return CanMake(recipe) > 0 end
    if filter == 3 then return chardb.known[recipe.spell] == true end
    if filter == 4 then return not chardb.known[recipe.spell] end
    return true
end

local function Collect()
    wipe(results)
    local words = {}
    for word in string.gmatch(string.lower(searchBox:GetText() or ""), "%S+") do words[#words + 1] = word end
    if not item then
        for _, recipe in ipairs(recipes) do
            if Passes(recipe, words) then results[#results + 1] = recipe end
        end
        return #words > 0 and "Search results" or profession == 0 and "All professions" or CraftFinderProfessions[profession]
    end
    if itemMode ~= "uses" then
        for _, recipe in ipairs(makers[item] or {}) do
            if Passes(recipe, words) then results[#results + 1] = recipe end
        end
    end
    if itemMode ~= "makes" then
        for _, recipe in ipairs(users[item] or {}) do
            if Passes(recipe, words) then results[#results + 1] = recipe end
        end
    end
    local name = CraftFinderMaterials[item] or makers[item] and makers[item][1].makes or GetItemInfo(item) or "item " .. item
    return (itemMode == "uses" and "Uses " or itemMode == "makes" and "Makes " or "Makes or uses ") .. name
end

local function Line(title, text)
    return text and Color("ffd100", title .. ": ") .. text .. "\n" or ""
end

local function ShowDetails()
    local recipe = selected
    for i, row in ipairs(materialRows) do
        local material = recipe and recipe.materials[i]
        row.material = material
        row.link = material and "item:" .. material.id
        if material then
            local have = GetItemCount(material.id) or 0
            row.icon:SetTexture(GetItemIcon(material.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
            row.name:SetText(CraftFinderMaterials[material.id])
            row.right:SetText(Color(have >= material.count and GREEN or RED, have .. "/" .. material.count))
        end
        SetShown(row, material)
    end
    if not recipe then
        nameText:SetText("Pick a recipe")
        makesText:SetText("")
        infoText:SetText("Hover over an icon for its tooltip.\nShift-click a recipe to link it in chat.\n\n"
            .. "On a material, left-click shows how to make it and right-click shows what uses it.\n\n"
            .. "Open each of your profession windows once so CraftFinder can mark the recipes you know.")
        infoText:ClearAllPoints()
        infoText:SetPoint("TOPLEFT", makesText, "BOTTOMLEFT", 0, -6)
        return
    end
    nameText:SetText(Color(QUALITY[recipe.quality] or WHITE, recipe.name))
    makesText:SetText("Makes " .. (recipe.amount and recipe.amount .. " x " or "") .. recipe.makes)
    infoText:ClearAllPoints()
    local last = materialRows[#recipe.materials]
    infoText:SetPoint("TOPLEFT", last or makesText, "BOTTOMLEFT", 0, -8)

    local rank = ranks[recipe.profession]
    local colors = recipe.gray and string.format("%s  %s  %s", Color(YELLOW, recipe.yellow or "-"),
        Color(GREEN, recipe.green), Color(GRAY, recipe.gray))
    infoText:SetText(Line("Profession", CraftFinderProfessions[recipe.profession] .. (rank and " (yours: " .. rank .. ")" or ""))
        .. Line("Skill needed", recipe.skill and Color(SkillColor(recipe), recipe.skill))
        .. Line("Yellow, green, gray at", colors)
        .. Line("Stand at", recipe.stand) .. Line("Tool", recipe.tool) .. Line("Cooldown", recipe.cooldown)
        .. Line("Also needs", recipe.needs)
        .. Line("Trainer cost", recipe.cost and string.format("%g gold", recipe.cost))
        .. Line("You know it", chardb.known[recipe.spell] and Color(GREEN, "Yes") or "Not seen in your profession windows")
        .. "\n" .. Color("ffd100", "Where to learn it") .. "\n" .. recipe.place)
end

local function Refresh()
    Load()
    titleText:SetText(Collect())
    local total = #results
    if offset >= total then offset = 0 end
    for i, button in ipairs(sideButtons) do
        local active = i - 1 == profession and not item
        button.label:SetTextColor(1, active and 0.82 or 1, active and 0 or 1)
    end
    for i, row in ipairs(rows) do
        local recipe = results[offset + i]
        row.recipe = recipe
        if recipe then
            row.link = "enchant:" .. recipe.spell
            row.icon:SetTexture(Icon(recipe))
            local times = CanMake(recipe)
            row.name:SetText((chardb.known[recipe.spell] and Color(GREEN, "+ ") or "") .. recipe.name
                .. (times > 0 and Color("80c0ff", "  x" .. times) or ""))
            row.right:SetText(Color(SkillColor(recipe), recipe.skill or "-"))
            if recipe == selected then row.bg:SetTexture(0.25, 0.38, 0.52, 1)
            else row.bg:SetTexture(0.12, 0.15, 0.19, 1) end
        end
        SetShown(row, recipe)
    end
    pageText:SetText(total == 0 and (filter > 2 and "Nothing found. Have you opened your profession windows?" or "Nothing found")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, total), total))
    filterButton.label:SetText("Show: " .. FILTERS[filter])
    ShowDetails()
end

local function Turn(pages)
    local new = offset + pages * ROWS
    if new >= 0 and new < #results then
        offset = new
        Refresh()
    end
end

local function OpenProfession(number)
    profession, item, offset = number, nil, 0
    Refresh()
end

-- Lists the recipes that make an item, use it, or both.
local function OpenItem(id, mode)
    profession, filter, offset = 0, 1, 0
    searchBox:SetText("")
    item, itemMode = id, mode
    Refresh()
end

local function ClickRow(self)
    local recipe = self.recipe
    if not recipe then return end
    if IsShiftKeyDown() then
        local link = GetSpellLink(recipe.spell)
        if link then ChatEdit_InsertLink(link) end
        return
    end
    selected = recipe
    Refresh()
end

local function ClickMaterial(self, mouse)
    local id = self.material and self.material.id
    if not id then return end
    if IsShiftKeyDown() then
        local _, link = GetItemInfo(id)
        if link then ChatEdit_InsertLink(link) end
    elseif mouse == "RightButton" then
        OpenItem(id, "uses")
    elseif makers[id] then
        selected = makers[id][1]
        OpenItem(id, "makes")
    else
        Print(CraftFinderMaterials[id] .. " is not made with a profession.")
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = CreateFrame("Frame", "CraftFinderWindow", UIParent)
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
    window:SetScript("OnShow", function() Refresh() end)
    Fill(window, 0.05, 0.06, 0.08, 0.95)
    tinsert(UISpecialFrames, "CraftFinderWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("CraftFinder")
    local close = MakeButton(window, 20, 18, "X", function() window:Hide() end)
    close:SetPoint("TOPRIGHT", -8, -7)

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
    searchBox:SetScript("OnTextChanged", function(self)
        -- Typing leaves a one-item list. Clearing the box to open one does not.
        if self:GetText() ~= "" then item = nil end
        offset, refreshAt = 0, GetTime() + 0.2
        core:Show()
    end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Recipe or material")

    local left = SIDE + 18
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -36)
    titleText:SetWidth(LIST - 136)
    titleText:SetHeight(12)
    filterButton = MakeButton(window, 130, 16, "", function()
        filter, offset = filter % #FILTERS + 1, 0
        Refresh()
    end)
    filterButton:SetPoint("TOPLEFT", left + LIST - 130, -33)

    for number = 0, #CraftFinderProfessions do
        local button = MakeButton(window, SIDE, 22, number == 0 and "All" or CraftFinderProfessions[number],
            function() OpenProfession(number) end)
        button.label:SetJustifyH("LEFT")
        button:SetPoint("TOPLEFT", 8, -54 - number * 24)
        sideButtons[number + 1] = button
    end
    for i = 1, ROWS do
        local row = IconRow(window, LIST, ClickRow)
        row.name:SetWidth(LIST - 70)
        row:SetPoint("TOPLEFT", left, -54 - (i - 1) * ROW_HEIGHT)
        rows[i] = row
    end
    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 7)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)

    left = left + LIST + 10
    nameText = Label(window, "GameFontNormalSmall")
    nameText:SetPoint("TOPLEFT", left, -36)
    nameText:SetWidth(DETAIL)
    nameText:SetHeight(12)
    makesText = Label(window)
    makesText:SetPoint("TOPLEFT", left, -54)
    makesText:SetWidth(DETAIL)
    makesText:SetHeight(12)
    for i = 1, MATERIALS do
        local row = IconRow(window, DETAIL, ClickMaterial)
        row.name:SetWidth(DETAIL - 85)
        row:SetPoint("TOPLEFT", left, -72 - (i - 1) * ROW_HEIGHT)
        materialRows[i] = row
    end
    infoText = Label(window)
    infoText:SetJustifyV("TOP")
    infoText:SetWidth(DETAIL)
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
    local made, used = makers[id], users[id]
    if made then
        local text = CraftFinderProfessions[made[1].profession] .. (made[1].skill and " " .. made[1].skill or "")
        if #made > 1 then text = text .. " (+" .. #made - 1 .. ")" end
        tooltip:AddDoubleLine("Crafted with", text, 0.29, 0.64, 1, 1, 1, 1)
    end
    if used then
        tooltip:AddDoubleLine("Used in", #used .. (#used == 1 and " recipe" or " recipes"), 0.29, 0.64, 1, 1, 1, 1)
    end
    if made or used then tooltip:Show() end  -- resizes the tooltip
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

for _, event in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "SKILL_LINES_CHANGED", "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE", "BAG_UPDATE" }) do
    core:RegisterEvent(event)
end
core:Hide()
core:SetScript("OnUpdate", function()
    local now = GetTime()
    if scanAt and now >= scanAt then
        scanAt = nil
        ScanWindow()
    end
    if refreshAt and now >= refreshAt then
        refreshAt = nil
        if window:IsShown() then Refresh() end
    end
    if not scanAt and not refreshAt then core:Hide() end
end)
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(CraftFinderDB) ~= "table" then CraftFinderDB = {} end
        if type(CraftFinderCharDB) ~= "table" then CraftFinderCharDB = {} end
        db, chardb = CraftFinderDB, CraftFinderCharDB
        if db.tips == nil then db.tips = true end
        db.x, db.y = db.x or 0, db.y or 0
        chardb.known = chardb.known or {}
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        ReadRanks()
        for _, tooltipName in ipairs(TOOLTIPS) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
    elseif not window then
        return
    elseif event == "SKILL_LINES_CHANGED" then
        ReadRanks()
        refreshAt = GetTime() + 0.3
        core:Show()
    elseif event == "BAG_UPDATE" then
        if window:IsShown() then
            refreshAt = GetTime() + 0.3
            core:Show()
        end
    else  -- a profession window opened or changed; wait for it to settle
        scanAt = GetTime() + 0.3
        core:Show()
    end
end)

SLASH_CRAFTFINDER1 = "/craft"
SlashCmdList["CRAFTFINDER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    local id = tonumber(string.match(msg, "item:(%d+)"))
    if command == "tips" then
        db.tips = not db.tips
        Print("item tooltip lines " .. (db.tips and "on." or "off."))
    elseif command == "forget" then
        wipe(chardb.known)
        Print("known recipes cleared for this character. Open your profession windows to add them again.")
        if window:IsShown() then Refresh() end
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif id then
        window:Show()
        OpenItem(id)
    elseif msg ~= "" then
        profession, filter, item = 0, 1, nil
        searchBox:SetText(msg)
        window:Show()
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        window:Show()
    end
end
