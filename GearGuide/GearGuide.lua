-- GearGuide: better gear for every slot and where to get it, for 3.3.5a.
--
-- An item's score is each stat times a weight for your spec, added up. The
-- weights are approximate; /gear weight changes them.

local ADDON, UI = ...
local WIDTH, HEIGHT = 790, 512
local Color, Print = UI.Color, UI.Print

local STATS = {     -- code in Gear.lua -> name for /gear weight, the game's name in GetItemStats
    S = { "strength", "ITEM_MOD_STRENGTH_SHORT" }, A = { "agility", "ITEM_MOD_AGILITY_SHORT" }, T = { "stamina", "ITEM_MOD_STAMINA_SHORT" },
    I = { "intellect", "ITEM_MOD_INTELLECT_SHORT" }, P = { "spirit", "ITEM_MOD_SPIRIT_SHORT" }, H = { "hit", "ITEM_MOD_HIT_RATING_SHORT" },
    C = { "crit", "ITEM_MOD_CRIT_RATING_SHORT" }, F = { "haste", "ITEM_MOD_HASTE_RATING_SHORT" }, X = { "expertise", "ITEM_MOD_EXPERTISE_RATING_SHORT" },
    K = { "attackpower", "ITEM_MOD_ATTACK_POWER_SHORT" }, R = { "rangedpower", "ITEM_MOD_RANGED_ATTACK_POWER_SHORT" },
    W = { "spellpower", "ITEM_MOD_SPELL_POWER_SHORT" }, N = { "spellpen", "ITEM_MOD_SPELL_PENETRATION_SHORT" },
    Z = { "armorpen", "ITEM_MOD_ARMOR_PENETRATION_RATING_SHORT" }, M = { "mp5", "ITEM_MOD_MANA_REGENERATION_SHORT" },
    D = { "defense", "ITEM_MOD_DEFENSE_SKILL_RATING_SHORT" }, O = { "dodge", "ITEM_MOD_DODGE_RATING_SHORT" }, Y = { "parry", "ITEM_MOD_PARRY_RATING_SHORT" },
    B = { "block", "ITEM_MOD_BLOCK_RATING_SHORT" }, V = { "blockvalue", "ITEM_MOD_BLOCK_VALUE_SHORT" }, L = { "resilience", "ITEM_MOD_RESILIENCE_RATING_SHORT" },
    J = { "armor", "RESISTANCE0_NAME" }, G = { "dps", "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" },
}
local SOCKET_STATS = { S = 1, A = 1, I = 1, T = 1.5, W = 1.17, K = 2, M = 0.5 }    -- a gem holds this much against 1 strength
local GEM, META = 12, 20    -- strength in a typical gem, and what a meta socket is worth in the same terms

-- Weights are out of 100, after the guides of the time.
local SPECS = {
    WARRIOR = {
        { "Arms", 1, S = 100, H = 90, X = 85, C = 80, Z = 65, A = 65, F = 50, K = 45, J = 1, G = 350 },
        { "Fury", 2, X = 100, S = 82, C = 66, A = 53, Z = 52, H = 48, F = 36, K = 31, J = 5, G = 350 },
        { "Protection", 3, T = 100, O = 90, D = 86, V = 81, A = 67, Y = 67, B = 48, S = 48, X = 19, H = 10, Z = 10, C = 7, J = 6, F = 1, K = 1, G = 60 } },
    PALADIN = {
        { "Holy", 1, I = 100, M = 88, W = 58, C = 46, F = 35 },
        { "Protection", 2, T = 100, A = 60, X = 59, O = 55, D = 45, Y = 30, S = 16, J = 8, B = 7, V = 6, G = 40 },
        { "Retribution", 3, H = 100, S = 80, X = 66, C = 40, K = 34, A = 32, F = 30, Z = 22, W = 9, G = 470 } },
    HUNTER = {
        { "Beast Mastery", 1, H = 100, A = 58, C = 40, I = 37, K = 30, R = 30, Z = 28, F = 21, G = 213 },
        { "Marksmanship", 2, H = 100, A = 74, C = 57, Z = 40, I = 39, K = 32, R = 32, F = 24, G = 379 },
        { "Survival", 3, H = 100, A = 76, C = 42, I = 35, F = 31, K = 29, R = 29, Z = 26, G = 181 } },
    ROGUE = {
        { "Assassination", 1, A = 100, X = 87, H = 83, C = 81, K = 65, Z = 65, F = 64, S = 55, G = 170 },
        { "Combat", 2, Z = 100, A = 100, X = 82, H = 80, C = 75, F = 73, S = 55, K = 50, G = 220 },
        { "Subtlety", 3, X = 100, A = 100, H = 80, Z = 75, C = 75, F = 75, S = 55, K = 50, G = 228 } },
    PRIEST = {
        { "Discipline", 1, W = 100, M = 67, I = 65, F = 59, C = 48, P = 22 },
        { "Holy", 2, M = 100, I = 69, W = 60, P = 52, C = 38, F = 31 },
        { "Shadow", 3, H = 100, W = 76, C = 54, F = 50, P = 16, I = 16 } },
    DEATHKNIGHT = {
        { "Blood (tank)", 1, T = 100, D = 90, A = 69, O = 50, Y = 43, X = 38, S = 31, Z = 26, C = 22, J = 18, H = 16, F = 16, K = 8, G = 200 },
        { "Blood (damage)", 1, Z = 100, S = 99, H = 91, X = 90, C = 57, F = 55, K = 36, J = 1, G = 360 },
        { "Frost", 2, H = 100, S = 97, X = 81, Z = 61, C = 45, K = 35, F = 28, J = 1, G = 337 },
        { "Unholy", 3, S = 100, H = 66, X = 51, F = 48, C = 45, K = 34, Z = 32, J = 1, G = 209 } },
    SHAMAN = {
        { "Elemental", 1, H = 100, W = 60, F = 56, C = 40, I = 11 },
        { "Enhancement", 2, H = 100, X = 84, A = 55, I = 55, C = 55, F = 42, S = 35, K = 32, W = 29, Z = 26, G = 135 },
        { "Restoration", 3, M = 100, I = 85, W = 77, C = 62, F = 35 } },
    MAGE = {
        { "Arcane", 1, H = 100, F = 54, W = 49, C = 37, I = 34, P = 14 },
        { "Fire", 2, H = 100, F = 53, W = 46, C = 43, I = 13 },
        { "Frost", 3, H = 100, F = 42, W = 39, C = 19, I = 6 } },
    WARLOCK = {
        { "Affliction", 1, H = 100, W = 72, F = 61, C = 38, P = 34, I = 15 },
        { "Demonology", 2, H = 100, F = 50, W = 45, C = 31, P = 29, I = 13 },
        { "Destruction", 3, H = 100, W = 47, F = 46, P = 26, C = 16, I = 13 } },
    DRUID = {
        { "Balance", 1, H = 100, W = 66, F = 54, C = 43, I = 22, P = 22 },
        { "Feral (cat)", 2, A = 100, Z = 90, S = 80, C = 55, X = 50, H = 50, K = 40, F = 35 },
        { "Feral (bear)", 2, A = 100, T = 75, O = 65, D = 60, X = 16, S = 10, J = 10, H = 8, F = 5, K = 4, C = 3 },
        { "Restoration", 3, W = 100, M = 73, F = 57, I = 51, P = 32, C = 11 } },
}
-- Armor type (and the lighter one worn before level 40), weapons, two-handed weapons, and whether a one-hand weapon fits the off hand.
local CAN = {
    WARRIOR = { "Plate", "Mail", "Axe Bow Gun Mace Polearm Sword Staff Fist Dagger Thrown Crossbow", nil, true, true },
    PALADIN = { "Plate", "Mail", "Axe Mace Polearm Sword", nil, false, true },
    HUNTER = { "Mail", "Leather", "Axe Bow Gun Polearm Sword Staff Fist Dagger Crossbow Thrown", nil, true },
    ROGUE = { "Leather", "Leather", "Axe Bow Gun Mace Sword Fist Dagger Thrown Crossbow", "", true },
    PRIEST = { "Cloth", "Cloth", "Mace Staff Dagger Wand", "Staff" },
    DEATHKNIGHT = { "Plate", "Plate", "Axe Mace Polearm Sword", nil, true },
    SHAMAN = { "Mail", "Leather", "Axe Mace Staff Fist Dagger", nil, true, true },
    MAGE = { "Cloth", "Cloth", "Sword Staff Dagger Wand", "Staff" },
    WARLOCK = { "Cloth", "Cloth", "Sword Staff Dagger Wand", "Staff" },
    DRUID = { "Leather", "Leather", "Mace Polearm Staff Fist Dagger", nil },
}
local ARMOR_RANK = { Cloth = 1, Leather = 2, Mail = 3, Plate = 4 }
local CLASS_BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }

-- What is listed, the item kinds that go there, and the character's slots.
local SLOTS = {
    { "Head", { "Head" }, { 1 } }, { "Neck", { "Neck" }, { 2 } }, { "Shoulders", { "Shoulder" }, { 3 } }, { "Back", { "Back" }, { 15 } },
    { "Chest", { "Chest" }, { 5 } }, { "Wrists", { "Wrist" }, { 9 } }, { "Hands", { "Hands" }, { 10 } }, { "Waist", { "Waist" }, { 6 } },
    { "Legs", { "Legs" }, { 7 } }, { "Feet", { "Feet" }, { 8 } }, { "Rings", { "Finger" }, { 11, 12 } }, { "Trinkets", { "Trinket" }, { 13, 14 } },
    { "Two-hand weapon", { "Two-Hand" }, { 16 } }, { "Main hand", { "One-Hand", "Main Hand" }, { 16 } },
    { "Off hand", { "Off Hand", "Held", "Shield", "One-Hand" }, { 17 } }, { "Ranged", { "Ranged" }, { 18 } },
}
local FILTERS = { { "Small group", { 1, 3, 5, 6, 7 } }, { "Everything", { 1, 2, 3, 4, 5, 6, 7 } }, { "Dungeons", { 1 } }, { "Quests", { 6 } },
    { "Vendors, for gold", { 3 } }, { "Vendors, for tokens", { 4 } }, { "Crafted", { 5 } }, { "Raids", { 2 } } }
local function AheadText(ahead) return ahead == 0 and "Usable now" or ahead == 80 and "Any level" or "Up to " .. ahead .. " levels ahead" end
local AHEAD = { 0, 5, 10, 80 }

local db, chardb, class, side
local window, slotList, itemList, specButton, filterButton, levelButton, nowText
local slot = SLOTS[1]
local byID, results = nil, {}       -- results: slot name -> list, filled one slot at a time
local pending = {}
local labelled = {}
local weights
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Scores
---------------------------------------------------------------------------

local function Spec() return SPECS[class][chardb.spec] end

local function BuildWeights()
    weights = {}
    local own = chardb.weights and chardb.weights[Spec()[1]] or {}
    for code in pairs(STATS) do weights[code] = own[code] or Spec()[code] or 0 end
    local gem = 0
    for code, amount in pairs(SOCKET_STATS) do gem = math.max(gem, weights[code] * amount) end
    weights.Q, weights.U = gem * GEM, gem * META
end

-- offhand: a weapon there does half its damage.
local function ScoreText(stats, offhand)
    local score = 0
    for code, value in string.gmatch(stats, "(%a)(%-?[%d.]+)") do
        score = score + (weights[code] or 0) * tonumber(value) * (offhand and code == "G" and 0.5 or 1)
    end
    return score / 100
end

local function Load()
    if byID then return end
    byID = {}
    for _, lines in pairs(UI.gear) do
        for _, line in ipairs(lines) do byID[tonumber(string.match(line, "^%d+"))] = line end
    end
end

local function LinkID(link) return link and tonumber(string.match(link, "item:(%d+)")) end

local function ScoreLink(link, offhand)
    Load()
    local id = LinkID(link)
    if not id then return 0 end
    if byID[id] then
        local _, _, _, _, _, _, _, _, stats = UI.Split(byID[id])
        return ScoreText(stats, offhand), true
    end
    -- Not in the data, such as an item with random stats: ask the client.
    local found, score = GetItemStats(link), 0
    if found then
        for code, names in pairs(STATS) do
            score = score + weights[code] * (found[names[2]] or 0) * (offhand and code == "G" and 0.5 or 1)
        end
    end
    return score / 100
end

local function WearsTwoHander()
    local link = GetInventoryItemLink("player", 16)
    if not link then return false end
    local _, _, _, _, _, _, _, _, place = GetItemInfo(link)
    return place == "INVTYPE_2HWEAPON"
end

-- The score to beat in a slot, the link that has it, and a reason if they cannot be compared.
local function Current(entry)
    local name = entry[1]
    if name == "Two-hand weapon" then
        local main, off = GetInventoryItemLink("player", 16), GetInventoryItemLink("player", 17)
        return ScoreLink(main) + ScoreLink(off, true), main
    end
    if (name == "Main hand" or name == "Off hand") and WearsTwoHander() then
        return nil, nil, "You wear a two-hander, so compare the scores of both hands together."
    end
    local lowest, worn
    for _, number in ipairs(entry[3]) do
        local link = GetInventoryItemLink("player", number)
        local score = ScoreLink(link, name == "Off hand")
        if not lowest or score < lowest then lowest, worn = score, link end
    end
    return lowest, worn
end

local function CanUse(kind, place)
    local can, level = CAN[class], UnitLevel("player")
    if place == "Shield" then return can[6] end
    local rank = ARMOR_RANK[kind]
    if rank then
        if place == "Back" then return true end
        return rank <= ARMOR_RANK[level >= 40 and can[1] or can[2]]
    end
    if place == "Two-Hand" and can[4] then return string.find(can[4], kind, 1, true) ~= nil end
    if kind == "Other" then return true end
    return string.find(can[3], kind, 1, true) ~= nil
end

local function Find(entry)
    Load()
    local found, current = {}, Current(entry) or 0
    local level, allowed = UnitLevel("player") + AHEAD[chardb.ahead], {}
    for _, source in ipairs(FILTERS[chardb.filter][2]) do allowed[source] = true end
    local worn = {}
    for _, number in ipairs(entry[3]) do worn[LinkID(GetInventoryItemLink("player", number)) or 0] = true end
    local offhand = entry[1] == "Off hand"
    for _, place in ipairs(entry[2]) do
        if not (offhand and (place == "One-Hand" or place == "Off Hand") and not CAN[class][5]) then
            for _, line in ipairs(UI.gear[place] or {}) do
                local id, name, quality, kind, itemLevel, need, classes, team, stats, source, where = UI.Split(line)
                id = tonumber(id)
                if (need == "" or tonumber(need) <= level) and allowed[tonumber(source)] and not worn[id]
                    and (team == "" or tonumber(team) == side) and CanUse(kind, place)
                    and (classes == "" or bit.band(tonumber(classes), CLASS_BIT[class]) ~= 0) then
                    local score = ScoreText(stats, offhand)
                    if score > current then
                        found[#found + 1] = { id = id, name = name, quality = tonumber(quality), level = itemLevel, need = need, score = score, where = tonumber(where) }
                    end
                end
            end
        end
    end
    table.sort(found, function(a, b)
        if a.score ~= b.score then return a.score > b.score end
        return a.id < b.id
    end)
    for i = #found, 101, -1 do found[i] = nil end
    return found
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function Gain(score, current)
    if not current then return string.format("score %d", score) end
    if current <= 0 then return "new" end
    return string.format("%+.0f%%", (score / current - 1) * 100)
end

local function DrawWindow(keep)
    slotList.Set(SLOTS, true)
    local list, current, worn, why = results[slot[1]], Current(slot)
    itemList.empty = list and "Nothing better found" or "Working..."
    itemList.Set(list or {}, keep)
    if why then
        nowText:SetText(why)
    else
        nowText:SetText("Now: " .. (worn or "empty") .. string.format("  score %d", current))
    end
    specButton.label:SetText("Spec: " .. Spec()[1])
    filterButton.label:SetText("From: " .. FILTERS[chardb.filter][1])
    local ahead = AHEAD[chardb.ahead]
    levelButton.label:SetText(AheadText(ahead))
end

-- Works through the slots one per frame, starting with the one on screen.
local function Recalculate()
    wipe(results)
    wipe(pending)
    for _, entry in ipairs(SLOTS) do
        if entry ~= slot then pending[#pending + 1] = entry end
    end
    pending[#pending + 1] = slot
    BuildWeights()
    core:Show()
    DrawWindow()
end

core:Hide()
core:SetScript("OnUpdate", function(self)
    local entry = table.remove(pending)
    if not entry then
        self:Hide()
        return
    end
    results[entry[1]] = Find(entry)
    DrawWindow(true)
end)

local function DetectSpec()
    local best, most = 1, 0
    for tab = 1, 3 do
        local _, _, points = GetTalentTabInfo(tab, false, false, GetActiveTalentGroup())
        if points and points > most then best, most = tab, points end
    end
    for i, spec in ipairs(SPECS[class]) do
        if spec[2] == best then return i end
    end
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    slotList = UI.List(window, { left = 8, top = -56, width = 210, rows = #SLOTS, height = 27, icon = true, rightWidth = 55,
        selected = function(entry) return entry == slot end,
        draw = function(row, entry)
            local current, worn = Current(entry)
            row.icon:SetTexture(worn and GetItemIcon(LinkID(worn)) or "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
            row.name:SetText(entry[1])
            local best = results[entry[1]] and results[entry[1]][1]
            row.text:SetText(best and best.name or results[entry[1]] and "nothing better" or "")
            row.right:SetText(best and Color("40ff40", Gain(best.score, current)) or "")
        end,
        click = function(entry)
            slot = entry
            DrawWindow()
        end })
    itemList = UI.List(window, { left = 228, top = -78, width = 554, rows = 13, height = 30, icon = true, pager = true, aged = true,
        draw = function(row, entry)
            row.icon:SetTexture(GetItemIcon(entry.id) or UI.UNKNOWN_ICON)
            row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name))
            row.right:SetText(Color("40ff40", Gain(entry.score, (Current(slot)))))
            row.text:SetText("Item level " .. entry.level .. (entry.need ~= "" and ", needs " .. entry.need or "") .. ".  " .. UI.places[entry.where])
        end,
        click = function(entry) UI.ItemClick(entry.id, entry.name, entry.quality) end,
        tip = function(entry)
            UI.ItemTip(entry.id)
            GameTooltip:AddLine(UI.places[entry.where], 1, 0.82, 0, true)
        end })
    nowText = UI.Text(window, nil, 228, -58, 554)
    specButton = UI.PutButton(window, "", 8, -30, 210)
    UI.Drop(specButton, function()
        return SPECS[class], chardb.spec, function(number)
            chardb.spec = number
            Recalculate()
        end
    end)
    filterButton = UI.PutButton(window, "", 228, -30, 190)
    UI.Drop(filterButton, function()
        return FILTERS, chardb.filter, function(number)
            chardb.filter = number
            Recalculate()
        end
    end)
    levelButton = UI.PutButton(window, "", 424, -30, 170)
    UI.Drop(levelButton, function()
        local texts = {}
        for i, ahead in ipairs(AHEAD) do texts[i] = AheadText(ahead) end
        return texts, chardb.ahead, function(number)
            chardb.ahead = number
            Recalculate()
        end
    end)
    local note = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    note:SetPoint("BOTTOMRIGHT", -10, 14)
    note:SetText("Set bonuses, procs, gems and enchants are not counted.")
    window:SetScript("OnShow", Recalculate)
end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------

local function OnItem(tooltip)
    if not db.tips or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = LinkID(link)
    if not id then return end
    Load()
    if not byID[id] then return end
    local _, _, _, kind, _, _, classes, _, stats = UI.Split(byID[id])
    if classes ~= "" and bit.band(tonumber(classes), CLASS_BIT[class]) == 0 then return end
    for _, entry in ipairs(SLOTS) do
        for _, place in ipairs(entry[2]) do
            local _, _, _, _, _, _, _, _, where = GetItemInfo(link)
            if UI.PLACE_OF[where] == place and CanUse(kind, place) then
                labelled[tooltip] = true
                local current = Current(entry)
                for _, number in ipairs(entry[3]) do
                    if LinkID(GetInventoryItemLink("player", number)) == id then return end     -- you wear it
                end
                local score = ScoreText(stats)
                if current and current > 0 then
                    local better = score > current
                    tooltip:AddDoubleLine("GearGuide, " .. Spec()[1], Gain(score, current), 0.29, 0.64, 1, better and 0.25 or 1, better and 1 or 0.4, better and 0.25 or 0.4)
                else
                    tooltip:AddDoubleLine("GearGuide, " .. Spec()[1], string.format("score %d", score), 0.29, 0.64, 1, 1, 1, 1)
                end
                tooltip:Show()
                return
            end
        end
    end
end

UI.PLACE_OF = { INVTYPE_HEAD = "Head", INVTYPE_NECK = "Neck", INVTYPE_SHOULDER = "Shoulder", INVTYPE_CLOAK = "Back", INVTYPE_CHEST = "Chest",
    INVTYPE_ROBE = "Chest", INVTYPE_WRIST = "Wrist", INVTYPE_HAND = "Hands", INVTYPE_WAIST = "Waist", INVTYPE_LEGS = "Legs", INVTYPE_FEET = "Feet",
    INVTYPE_FINGER = "Finger", INVTYPE_TRINKET = "Trinket", INVTYPE_2HWEAPON = "Two-Hand", INVTYPE_WEAPON = "One-Hand", INVTYPE_WEAPONMAINHAND = "Main Hand",
    INVTYPE_WEAPONOFFHAND = "Off Hand", INVTYPE_HOLDABLE = "Held", INVTYPE_SHIELD = "Shield", INVTYPE_RANGED = "Ranged", INVTYPE_RANGEDRIGHT = "Ranged",
    INVTYPE_THROWN = "Ranged" }

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(GearGuideDB) ~= "table" then GearGuideDB = {} end
        if type(GearGuideCharDB) ~= "table" then GearGuideCharDB = {} end
        db, chardb = GearGuideDB, GearGuideCharDB
        if db.tips == nil then db.tips = true end
    elseif event == "PLAYER_LOGIN" then
        local _
        _, class = UnitClass("player")
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        chardb.spec = SPECS[class][chardb.spec or 0] and chardb.spec or DetectSpec() or 1
        chardb.filter, chardb.ahead = chardb.filter or 1, chardb.ahead or 1
        BuildWeights()
        CreateWindow()
        UI.Options(ADDON, "Better gear for every slot, and where to get it.", "/gear", db, { { "Add a score line to item tooltips", "tips", "tips" } })
        core:RegisterEvent("UNIT_INVENTORY_CHANGED")
        for _, tooltipName in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
    elseif event == "UNIT_INVENTORY_CHANGED" and name == "player" and window:IsShown() then
        Recalculate()
    end
end)

local function ListWeights()
    local parts = {}
    for code, names in pairs(STATS) do
        if weights[code] > 0 then parts[#parts + 1] = { names[1], weights[code] } end
    end
    table.sort(parts, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1] < b[1] end)
    for i, part in ipairs(parts) do parts[i] = part[1] .. " " .. part[2] end
    Print(Spec()[1] .. ": " .. table.concat(parts, ", "))
end

local function SetWeight(name, value)
    for code, names in pairs(STATS) do
        if names[1] == name then
            chardb.weights = chardb.weights or {}
            chardb.weights[Spec()[1]] = chardb.weights[Spec()[1]] or {}
            chardb.weights[Spec()[1]][code] = value
            BuildWeights()
            Print(name .. " = " .. value .. " for " .. Spec()[1] .. ".")
            if window:IsShown() then Recalculate() end
            return
        end
    end
    Print("no stat called " .. name .. ". Type /gear weights to see the names.")
end

SLASH_GEARGUIDE1 = "/gear"
SLASH_GEARGUIDE2 = "/gearguide"
SlashCmdList["GEARGUIDE"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    local stat, value = string.match(msg, "^weight%s+(%a+%d?)%s+(%d+%.?%d*)$")
    if stat then
        SetWeight(stat, tonumber(value))
    elseif msg == "weights" then
        ListWeights()
    elseif msg == "weights reset" then
        if chardb.weights then chardb.weights[Spec()[1]] = nil end
        BuildWeights()
        Print("weights for " .. Spec()[1] .. " are back to the originals.")
        if window:IsShown() then Recalculate() end
    elseif msg == "tips" then
        db.tips = not db.tips
        Print("item tooltip line " .. (db.tips and "on." or "off."))
    elseif msg == "center" then
        window.Center()
    elseif msg ~= "" then
        Print("/gear | weights | weight <stat> <number> | weights reset | tips | center")
    else
        UI.SetShown(window, not window:IsShown())
    end
end
