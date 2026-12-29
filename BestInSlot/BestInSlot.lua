-- BestInSlot: the best whole set of gear for your class, role and level, for 3.3.5a.
--
-- A set's score is each stat times a weight for your spec, added up over all slots. Hit,
-- expertise and armor penetration stop counting at their caps, and tanks reach the defense
-- they need first. Solver.lua finds the set; tools/bis/make_addon_data.py wrote Items.lua.

local ADDON, UI = ...
local WIDTH, HEIGHT = 820, 584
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

-- Each spec: name, talent tab, role, ways to use weapons (see Forms). hit = kind, percent from
-- talents, and how much hit is still worth above the cap. expertise is what talents give.
local SPECS = {
    WARRIOR = {
        { "Arms", 1, "damage", "2H", hit = { "melee", 0 }, expertise = 4,
            S = 100, H = 90, X = 85, C = 80, Z = 65, A = 65, F = 50, K = 45, J = 1, G = 350 },
        { "Fury", 2, "damage", "TG DW", hit = { "melee", 3, 0.5 },
            X = 100, S = 82, C = 66, A = 53, Z = 52, H = 48, F = 36, K = 31, J = 5, G = 350 },
        { "Protection", 3, "tank", "SH", hit = { "melee", 0 }, expertise = 6,
            T = 100, O = 90, D = 86, V = 81, A = 67, Y = 67, B = 48, S = 48, X = 19, H = 10, Z = 10, C = 7, J = 6, F = 1, K = 1, G = 60 } },
    PALADIN = {
        { "Holy", 1, "healing", "SH HE",
            I = 100, M = 88, W = 58, C = 46, F = 35 },
        { "Protection", 2, "tank", "SH", hit = { "melee", 0 }, expertise = 6,
            T = 100, A = 60, X = 59, O = 55, D = 45, Y = 30, S = 16, J = 8, B = 7, V = 6, G = 40 },
        { "Retribution", 3, "damage", "2H", hit = { "melee", 0 },
            H = 100, S = 80, X = 66, C = 40, K = 34, A = 32, F = 30, Z = 22, W = 9, G = 470 } },
    HUNTER = {
        { "Beast Mastery", 1, "damage", "2H DW", hit = { "melee", 3 },
            H = 100, A = 58, C = 40, I = 37, K = 30, R = 30, Z = 28, F = 21, G = 213 },
        { "Marksmanship", 2, "damage", "2H DW", hit = { "melee", 3 },
            H = 100, A = 74, C = 57, Z = 40, I = 39, K = 32, R = 32, F = 24, G = 379 },
        { "Survival", 3, "damage", "2H DW", hit = { "melee", 3 },
            H = 100, A = 76, C = 42, I = 35, F = 31, K = 29, R = 29, Z = 26, G = 181 } },
    ROGUE = {
        { "Assassination", 1, "damage", "DD", hit = { "spell", 5, 0.4 },
            A = 100, X = 87, H = 83, C = 81, K = 65, Z = 65, F = 64, S = 55, G = 170 },
        { "Combat", 2, "damage", "DW", hit = { "spell", 5, 0.4 }, expertise = 10,
            Z = 100, A = 100, X = 82, H = 80, C = 75, F = 73, S = 55, K = 50, G = 220 },
        { "Subtlety", 3, "damage", "DW", hit = { "spell", 5, 0.4 },
            X = 100, A = 100, H = 80, Z = 75, C = 75, F = 75, S = 55, K = 50, G = 228 } },
    PRIEST = {
        { "Discipline", 1, "healing", "2H HE",
            W = 100, M = 67, I = 65, F = 59, C = 48, P = 22 },
        { "Holy", 2, "healing", "2H HE",
            M = 100, I = 69, W = 60, P = 52, C = 38, F = 31 },
        { "Shadow", 3, "damage", "2H HE", hit = { "spell", 6 },
            H = 100, W = 76, C = 54, F = 50, P = 16, I = 16 } },
    DEATHKNIGHT = {
        { "Blood (tank)", 1, "tank", "2H", hit = { "melee", 0 }, expertise = 6, defense = 25,
            T = 100, D = 90, A = 69, O = 50, Y = 43, X = 38, S = 31, Z = 26, C = 22, J = 18, H = 16, F = 16, K = 8, G = 200 },
        { "Blood (damage)", 1, "damage", "2H", hit = { "melee", 0 }, expertise = 6,
            Z = 100, S = 99, H = 91, X = 90, C = 57, F = 55, K = 36, J = 1, G = 360 },
        { "Frost", 2, "damage", "DW", hit = { "melee", 3, 0.4 }, expertise = 5,
            H = 100, S = 97, X = 81, Z = 61, C = 45, K = 35, F = 28, J = 1, G = 337 },
        { "Unholy", 3, "damage", "2H", hit = { "melee", 0, 0.2 }, expertise = 5,
            S = 100, H = 66, X = 51, F = 48, C = 45, K = 34, Z = 32, J = 1, G = 209 } },
    SHAMAN = {
        { "Elemental", 1, "damage", "SH 2H HE", hit = { "spell", 3 },
            H = 100, W = 60, F = 56, C = 40, I = 11 },
        { "Enhancement", 2, "damage", "DW", hit = { "spell", 3, 0.4 }, expertise = 9,
            H = 100, X = 84, A = 55, I = 55, C = 55, F = 42, S = 35, K = 32, W = 29, Z = 26, G = 135 },
        { "Restoration", 3, "healing", "SH 2H HE",
            M = 100, I = 85, W = 77, C = 62, F = 35 } },
    MAGE = {
        { "Arcane", 1, "damage", "2H HE", hit = { "spell", 3 },
            H = 100, F = 54, W = 49, C = 37, I = 34, P = 14 },
        { "Fire", 2, "damage", "2H HE", hit = { "spell", 3 },
            H = 100, F = 53, W = 46, C = 43, I = 13 },
        { "Frost", 3, "damage", "2H HE", hit = { "spell", 3 },
            H = 100, F = 42, W = 39, C = 19, I = 6 } },
    WARLOCK = {
        { "Affliction", 1, "damage", "2H HE", hit = { "spell", 3 },
            H = 100, W = 72, F = 61, C = 38, P = 34, I = 15 },
        { "Demonology", 2, "damage", "2H HE", hit = { "spell", 0 },
            H = 100, F = 50, W = 45, C = 31, P = 29, I = 13 },
        { "Destruction", 3, "damage", "2H HE", hit = { "spell", 0 },
            H = 100, W = 47, F = 46, P = 26, C = 16, I = 13 } },
    DRUID = {
        { "Balance", 1, "damage", "2H HE", hit = { "spell", 7 },
            H = 100, W = 66, F = 54, C = 43, I = 22, P = 22 },
        { "Feral (cat)", 2, "damage", "2H", hit = { "melee", 0 }, expertise = 10, feral = true,
            A = 100, Z = 90, S = 80, C = 55, X = 50, H = 50, K = 40, F = 35 },
        { "Feral (bear)", 2, "tank", "2H", hit = { "melee", 0 }, expertise = 10, feral = true, uncrittable = true,
            A = 100, T = 75, O = 65, D = 60, X = 16, S = 10, J = 10, H = 8, F = 5, K = 4, C = 3 },
        { "Restoration", 3, "healing", "2H HE",
            W = 100, M = 73, F = 57, I = 51, P = 32, C = 11 } },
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
local ROLES = { "damage", "healing", "tank" }
local ROLE_NAMES = { damage = "Damage", healing = "Healing", tank = "Tank" }
local SOCKET_STATS = { S = 1, A = 1, I = 1, T = 1.5, W = 1.17, K = 2, M = 0.5 }    -- a gem holds this much against 1 strength
local ARMOR_RANK = { Cloth = 1, Leather = 2, Mail = 3, Plate = 4 }
local CLASS_BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local SKILLS = { [129] = "First Aid", [164] = "Blacksmithing", [165] = "Leatherworking", [171] = "Alchemy", [182] = "Herbalism", [185] = "Cooking", [186] = "Mining",
    [197] = "Tailoring", [202] = "Engineering", [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning", [755] = "Jewelcrafting", [773] = "Inscription" }

-- Raids of each level cap, easiest first, with the average item level people usually bring.
local STEPS = {
    [60] = { { "Molten Core, Zul'Gurub", 60 }, { "Blackwing Lair", 66 }, { "Ahn'Qiraj", 71 } },
    [70] = { { "Karazhan, Gruul, Magtheridon", 105 }, { "Serpentshrine, Tempest Keep, Zul'Aman", 115 }, { "Hyjal, Black Temple", 128 }, { "Sunwell Plateau", 141 } },
    [80] = { { "Naxxramas", 187 }, { "Ulduar", 200 }, { "Trial of the Crusader", 219 }, { "Icecrown Citadel", 232 }, { "Ruby Sanctum", 251 } },
}
local SIZES = { { "10-player", "1" }, { "10-player and heroic", "12" }, { "10 and 25-player", "13" }, { "10 and 25, and heroic", "1234" } }
local TIER_SLOTS = { 1, 3, 5, 7, 10 }
local SLOTS = { { 1, "Head", "Head" }, { 2, "Neck", "Neck" }, { 3, "Shoulders", "Shoulder" }, { 15, "Back", "Back" }, { 5, "Chest", "Chest" }, { 9, "Wrists", "Wrist" },
    { 10, "Hands", "Hands" }, { 6, "Waist", "Waist" }, { 7, "Legs", "Legs" }, { 8, "Feet", "Feet" }, { 11, "Ring", "Finger" }, { 12, "Ring", "Finger" },
    { 13, "Trinket", "Trinket" }, { 14, "Trinket", "Trinket" }, { 16, "Main hand" }, { 17, "Off hand" }, { 18, "Ranged" } }
local GREEN = "40ff40"
local CAP_NAMES = { H = "Hit", X = "Expertise", D = "Defense", Z = "Armor penetration" }

local db, chardb, class, side
local window, setList, sideList, buttons, summary, sideTitle, viewButton = nil, nil, nil, {}, nil, nil, nil
local weights, caps, capCodes
local byID
local best                                          -- the set on screen
local solved = {}                                   -- finished sets by settings
local slot, view = 1, "items"
local work, status
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------

local function Spec() return SPECS[class][chardb.spec] end
local function Level() return chardb.level > UnitLevel("player") and chardb.level or UnitLevel("player") end
local function Steps() return STEPS[Level()] end
local function Step() return Steps() and math.min(chardb.step[Level()] or 0, #Steps()) or 0 end

-- How much rating is worth less at your level than at level 60.
local function Scale(level)
    if level <= 60 then return math.max(level - 8, 2) / 52 end
    if level <= 70 then return 82 / (262 - 3 * level) end
    return 82 / 52 * (131 / 63) ^ ((level - 70) / 10)
end

-- What is needed against a raid boss, 3 levels above you. While leveling, against enemies of your level.
local function BuildWeights()
    local spec, level = Spec(), Level()
    local raid, scale = Steps() ~= nil, Scale(level)
    local own = chardb.weights[spec[1]] or {}
    weights, caps, capCodes = {}, {}, {}
    for code in pairs(STATS) do weights[code] = own[code] or spec[code] or 0 end
    local gem = 0
    for code, amount in pairs(SOCKET_STATS) do gem = math.max(gem, weights[code] * amount) end
    local size = level < 70 and 8 or level == 70 and 10 or level < 80 and 12 or Step() < 3 and 16 or 20
    weights.Q, weights.U = gem * size, gem * size * 1.6
    weights["="] = math.max(weights.S, weights.A)
    weights["^"] = math.max(weights.S, weights.A, weights.I, weights.P)
    local function Cap(code, amount, before, after)
        if before <= 0 then return end
        caps[#caps + 1] = { amount = math.ceil(math.max(amount, 0)), before = before, after = math.min(after, before) }
        capCodes[#capCodes + 1] = code
    end
    if spec.hit then
        local talent = chardb.hit[spec[1]] or spec.hit[2]
        local spell = spec.hit[1] == "spell"
        local need = (spell and (raid and 17 or 4) or raid and 8 or 5) - talent
        Cap("H", need * (spell and 8 or 10) * scale, weights.H, weights.H * (spec.hit[3] or 0))
    end
    if weights.X > 0 then
        -- Tanks also gain from fewer parries above the cap.
        Cap("X", ((raid and 26 or 20) - (spec.expertise or 0)) * 2.5 * scale, weights.X, spec[3] == "tank" and weights.X * 0.5 or 0)
    end
    if weights.Z > 0 then Cap("Z", 100 * 4.26923 * scale, weights.Z, 0) end
    if spec[3] == "tank" and not spec.uncrittable then
        -- Below this, a boss can land critical hits. The death knight's gargoyle rune gives 25 of it.
        Cap("D", ((raid and 140 or 125) - (level >= 72 and spec.defense or 0)) * 1.5 * scale, weights.D * 4, weights.D)
    end
end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------

-- Value without the capped stats, and the amounts of those. hand: 1 main, 2 off, 3 ranged.
local function Rate(stats, moving, hand)
    local value, amounts = 0, {}
    for k = 1, #caps do amounts[k] = 0 end
    local role = Spec()[3]
    local who, average = string.match(moving, "^(%u*):(.*)$")
    if average and (who == "" or string.find(who, role == "healing" and "H" or "D", 1, true) or role == "tank" and string.find(who, "T", 1, true)) then
        stats = stats .. average
    end
    for code, number in string.gmatch(stats, "([%a=^])(%-?[%d.]+)") do
        number = tonumber(number)
        local capped
        for k = 1, #caps do
            if capCodes[k] == code then
                amounts[k] = amounts[k] + number
                capped = true
            end
        end
        if code == "G" then
            local ranged = class == "HUNTER"
            if Spec().feral then
                value = value + (hand == 1 and math.max(number - 54.8, 0) * 14 * weights.K or 0)     -- feral attack power
            elseif ranged and hand == 3 or not ranged and (hand == 1 or hand == 2) then
                value = value + number * weights.G * (hand == 2 and 0.5 or 1)
            end
        elseif not capped then
            value = value + number * (weights[code] or 0)
        end
    end
    return value, amounts
end

local function CanUse(kind, place)
    local can, level = CAN[class], Level()
    if place == "Shield" then return can[6] end
    if place == "Relic" then
        return kind == "Libram" and class == "PALADIN" or kind == "Idol" and class == "DRUID" or kind == "Totem" and class == "SHAMAN" or kind == "Sigil" and class == "DEATHKNIGHT"
    end
    local rank = ARMOR_RANK[kind]
    if rank then return place == "Back" or rank <= ARMOR_RANK[level >= 40 and can[1] or can[2]] end
    if place == "Two-Hand" and can[4] then return string.find(can[4], kind, 1, true) ~= nil end
    return kind == "Other" or string.find(can[3], kind, 1, true) ~= nil
end

-- "R343,T340": R raid D dungeon Q quest C crafted T token V gold W world, then expansion, step and size.
local function Obtainable(from, era)
    local level, step = Level(), Step()
    local mine = level <= 60 and 1 or level <= 70 and 2 or 3
    if Steps() and db.era and era > mine then return false end
    for source, itsEra, itsStep, size in string.gmatch(from, "(%u)(%d)(%d)(%d)") do
        itsEra, itsStep = tonumber(itsEra), tonumber(itsStep)
        local fits = not (source == "C" and not db.crafted or source == "T" and not db.tokens or source == "W" and not db.world)
        if itsEra == mine and Steps() then
            fits = fits and itsStep <= step and (size == "0" or string.find(SIZES[chardb.size][2], size, 1, true))
        elseif source == "R" then
            fits = fits and step > 0 and itsEra < mine      -- raids of an older expansion
        elseif itsEra > mine then
            fits = fits and itsStep == 0
        end
        if fits then return true end
    end
    return false
end

local function Professions()
    local own = {}
    for i = 1, GetNumSkillLines() do
        local name, header, _, rank = GetSkillLineInfo(i)
        if name and not header then own[name] = rank end
    end
    return own
end

local function LinkID(link) return link and tonumber(string.match(link, "item:(%d+)")) end

-- Reads the items of one kind that you could wear and get.
local function Read(place, hand, own, pause, into, only)
    local bit_, level = CLASS_BIT[class], Level()
    for i, line in ipairs(UI.items[place] or {}) do
        if i % 250 == 0 and pause then pause() end
        local id, name, quality, kind, itemLevel, need, classes, team, stats, moving, from, era, set, limit, single, heroic, skill, where = UI.Split(line)
        id = tonumber(id)
        if (need == "" or tonumber(need) <= level) and not chardb.skip[id] and (team == "" or tonumber(team) == side)
            and (classes == "" or bit.band(tonumber(classes), bit_) ~= 0) and CanUse(kind, place) and (not only or string.find(only, kind, 1, true))
            and Obtainable(from, tonumber(era)) then
            local fits = true
            if skill ~= "" then
                local line_, rank = string.match(skill, "(%d+):(%d+)")
                fits = (own[SKILLS[tonumber(line_)] or ""] or -1) >= tonumber(rank)
            end
            if fits then
                local value, amounts = Rate(stats, moving, hand)
                into[#into + 1] = { id = id, name = name, quality = tonumber(quality), level = tonumber(itemLevel), b = value, c = amounts, key = limit ~= "" and limit or name,
                    only = single ~= "" or place == "Finger" or place == "Trinket", set = classes ~= "" and quality == "4" and tonumber(set), heroic = heroic ~= "", where = tonumber(where) }
            end
        end
    end
    return into
end

-- 2H two-hander, TG two two-handers, DW two weapons, DD two daggers, SH shield, HE held in the off hand
local function Forms(own, pause)
    local level, forms, cache = Level(), {}, {}
    local dual = class == "ROGUE" and 10 or class == "SHAMAN" and 40 or class == "DEATHKNIGHT" and 1 or 20
    local function List(name)
        if cache[name] then return cache[name] end
        local list = {}
        if name == "main" or name == "dagger" then
            Read("One-Hand", 1, own, pause, list, name == "dagger" and "Dagger")
            Read("Main Hand", 1, own, pause, list, name == "dagger" and "Dagger")
        elseif name == "off" or name == "offdagger" then
            Read("One-Hand", 2, own, pause, list, name == "offdagger" and "Dagger")
            Read("Off Hand", 2, own, pause, list, name == "offdagger" and "Dagger")
        elseif name == "two" then Read("Two-Hand", 1, own, pause, list)
        elseif name == "grip" then Read("Two-Hand", 1, own, pause, list, "Axe Mace Sword")
        elseif name == "offgrip" then Read("Two-Hand", 2, own, pause, list, "Axe Mace Sword")
        elseif name == "shield" then Read("Shield", 2, own, pause, list)
        elseif name == "held" then Read("Held", 2, own, pause, list) end
        cache[name] = list
        return list
    end
    for form in string.gmatch(Spec()[4], "%S+") do
        if form == "DW" and level >= dual then forms[#forms + 1] = { List("main"), List("off") }
        elseif form == "DD" then forms[#forms + 1] = { List("dagger"), level >= dual and List("offdagger") or {} }
        elseif form == "TG" and level >= 60 then forms[#forms + 1] = { List("grip"), List("offgrip") }
        elseif form == "SH" then forms[#forms + 1] = { List("main"), List("shield") }
        elseif form == "HE" then forms[#forms + 1] = { List("main"), List("held") }
        elseif form == "2H" then forms[#forms + 1] = { List("two"), {} } end
    end
    -- Before dual wielding, or for a warrior before Titan's Grip.
    if #forms == 0 or string.find(Spec()[4], "TG") and level < 60 then forms[#forms + 1] = { List(class == "ROGUE" and "main" or "two"), {} } end
    return forms
end

local function BuildProblem(pause)
    local own, groups, lists = Professions(), {}, {}
    for _, entry in ipairs(SLOTS) do
        local number, place = entry[1], entry[3]
        if number == 12 or number == 14 then
            lists[number] = lists[number - 1]
        elseif place then
            lists[number] = Read(place, 0, own, pause, {})
            groups[#groups + 1] = { slots = { number, (number == 11 or number == 13) and number + 1 or nil }, items = UI.Solver.Prune(lists[number], caps, number > 10 and number < 15 and 2 or 1) }
            if pause then pause() end
        end
    end
    lists[18] = Read("Relic", 0, own, pause, Read("Ranged", 3, own, pause, {}))
    groups[#groups + 1] = { slots = { 18 }, items = UI.Solver.Prune(lists[18], caps, 1) }
    local forms, pruned = Forms(own, pause), {}
    for i, form in ipairs(forms) do
        pruned[i] = { UI.Solver.Prune(form[1], caps, 2), UI.Solver.Prune(form[2], caps, 2), whole = form }
        if pause then pause() end
    end
    groups[#groups + 1] = { slots = { 16, 17 }, forms = pruned }
    return { groups = groups, caps = caps }, lists
end

-- Which slots should hold a tier set, so that it costs the least. Returns up to three ways.
local function TierWays(lists, prices, pieces)
    local function Value(item)
        local v = item.b
        for k = 1, #prices do v = v + prices[k] * item.c[k] end
        return v
    end
    local sets, top = {}, {}
    for _, number in ipairs(TIER_SLOTS) do
        top[number] = 0
        for _, item in ipairs(lists[number]) do
            local v = Value(item)
            top[number] = math.max(top[number], v)
            if item.set then
                sets[item.set] = sets[item.set] or {}
                sets[item.set][number] = math.max(sets[item.set][number] or 0, v)
            end
        end
    end
    local ways = {}
    for set, values in pairs(sets) do
        local loss = {}
        for number, v in pairs(values) do loss[#loss + 1] = { number, top[number] - v } end
        table.sort(loss, function(a, b) return a[2] < b[2] or a[2] == b[2] and a[1] < b[1] end)
        for other = pieces, math.min(#loss, pieces + 1) do      -- the cheapest slots, or the next one in place of the last
            local way = { set = set, cost = 0, slots = {} }
            for i = 1, pieces do
                local pick = loss[i == pieces and other or i]
                way.slots[pick[1]], way.cost = true, way.cost + pick[2]
            end
            ways[#ways + 1] = way
        end
    end
    table.sort(ways, function(a, b) return a.cost < b.cost or a.cost == b.cost and a.set < b.set end)
    return ways
end

local function SolveAll(pause)
    BuildWeights()
    local problem, lists = BuildProblem(pause)
    local state, worth, limit, prices = UI.Solver.Solve(problem, pause)
    local tier
    if Steps() and chardb.pieces > 0 and Step() > 0 then
        local ways, bestTier = TierWays(lists, prices, chardb.pieces), -1
        for i = 1, math.min(3, #ways) do
            local way, groups = ways[i], {}
            for g, group in ipairs(problem.groups) do
                groups[g] = group
                if way.slots[group.slots[1]] then
                    local only = {}
                    for _, item in ipairs(lists[group.slots[1]]) do
                        if item.set == way.set then only[#only + 1] = item end
                    end
                    groups[g] = { slots = group.slots, items = UI.Solver.Prune(only, caps, 1) }
                end
            end
            local s, w = UI.Solver.Solve({ groups = groups, caps = caps }, pause)
            if w > bestTier then bestTier, state, tier = w, s, way.set end
        end
        if tier then worth = bestTier end
    end
    local result = { set = {}, lists = lists, worth = worth, limit = limit, tier = tier, caps = caps, codes = capCodes, state = state }
    for _, place in ipairs(state) do result.set[place.slot] = place.item end
    for _, group in ipairs(problem.groups) do
        for _, form in ipairs(group.forms or {}) do
            for _, place in ipairs(state) do
                if place.slot == 16 and place.items == form[1] and place.mate.items == form[2] then lists[16], lists[17] = form.whole[1], form.whole[2] end
            end
        end
    end
    result.totals = select(2, UI.Solver.Worth(state, caps))
    return result
end
UI.SolveAll = SolveAll

---------------------------------------------------------------------------
-- What you wear
---------------------------------------------------------------------------

local function Load()
    if byID then return end
    byID = {}
    for _, lines in pairs(UI.items) do
        for _, line in ipairs(lines) do byID[tonumber(string.match(line, "^%d+"))] = line end
    end
end

local function RateLink(link, number)
    local hand = number == 16 and 1 or number == 17 and 2 or number == 18 and 3 or 0
    local id = LinkID(link)
    if byID[id] then
        local _, _, _, _, _, _, _, _, stats, moving = UI.Split(byID[id])
        return Rate(stats, moving, hand)
    end
    local parts, found = {}, GetItemStats(link)     -- PvP gear, or random stats: ask the client
    for code, names in pairs(STATS) do
        if found and found[names[2]] then parts[#parts + 1] = code .. found[names[2]] end
    end
    return Rate(table.concat(parts), "", hand)
end

local function Worn()
    Load()
    local state, levels, count = {}, 0, 0
    for _, entry in ipairs(SLOTS) do
        local link = GetInventoryItemLink("player", entry[1])
        if link then
            local value, amounts = RateLink(link, entry[1])
            state[#state + 1] = { item = { b = value, c = amounts } }
            local _, _, _, level, _, _, _, _, place = GetItemInfo(link)
            if level then
                levels = levels + level * (place == "INVTYPE_2HWEAPON" and entry[1] == 16 and not GetInventoryItemLink("player", 17) and 2 or 1)
            end
        end
    end
    local worth, totals = UI.Solver.Worth(state, caps)
    return worth, totals, levels / 17
end

local function Have(id)
    for _, entry in ipairs(SLOTS) do
        if LinkID(GetInventoryItemLink("player", entry[1])) == id then return "worn" end
    end
    return GetItemCount(id, true) > 0 and "bag" or nil
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function Key()
    local parts = { chardb.spec, Level(), Step(), chardb.size, chardb.pieces }
    for _, name in ipairs({ "crafted", "tokens", "world", "era" }) do parts[#parts + 1] = db[name] and 1 or 0 end
    return table.concat(parts, ":")
end

-- Where to go: "Boss (Dungeon, Heroic)" is the dungeon, everything else is itself.
local function Destination(where)
    local first = string.match(UI.places[where], "^[^;]+")
    return string.match(first, "%(([^()]*)%)[^()]*$") or first
end

local function SideEntries()
    local entries = {}
    if view == "places" then
        local found = {}
        for _, entry in ipairs(SLOTS) do
            local item = best.set[entry[1]]
            if item and not Have(item.id) then
                local name = Destination(item.where)
                if not found[name] then
                    found[name] = { place = name, items = {} }
                    entries[#entries + 1] = found[name]
                end
                table.insert(found[name].items, item)
            end
        end
        table.sort(entries, function(a, b)
            if #a.items ~= #b.items then return #a.items > #b.items end
            return a.place < b.place
        end)
        return entries
    end
    -- Everything for this slot, by what the whole set would be worth with it.
    local place
    for _, p in ipairs(best.state) do
        if p.slot == slot then place = p end
    end
    if not place then return entries end
    local kept = place.item
    for _, item in ipairs(best.lists[slot] or {}) do
        local mate = place.mate and place.mate.item
        if not (mate and mate.key == item.key and (mate.only or item.only)) then
            place.item = item
            entries[#entries + 1] = { item = item, worth = (UI.Solver.Worth(best.state, best.caps)) }
        end
    end
    place.item = kept
    table.sort(entries, function(a, b)
        if a.worth ~= b.worth then return a.worth > b.worth end
        if a.item.level ~= b.item.level then return a.item.level > b.item.level end
        return a.item.id < b.item.id
    end)
    for i = #entries, 101, -1 do entries[i] = nil end
    return entries
end

local function ItemText(item) return Color(UI.QUALITY[item.quality], item.name) .. (item.heroic and Color(GREEN, " H") or "") end
local function Mark(id)
    local have = Have(id)
    return have == "worn" and Color(GREEN, "worn") or have and Color("ffd100", "in bags") or nil
end

local function Summary()
    if not best then
        summary:SetText(status or "")
        return
    end
    local worth, totals, level = Worn()
    local lines = {}
    lines[1] = string.format("Best set scores %d. Yours scores %d, which is %s.", best.worth / 100, worth / 100, Color("ffd100", string.format("%.0f%%", best.worth > 0 and worth / best.worth * 100 or 0)))
    local parts = {}
    for k, cap in ipairs(best.caps) do
        local function Show(value) return Color(value >= cap.amount and GREEN or "ff6060", string.format("%d", value)) end
        if cap.amount > 0 then parts[#parts + 1] = string.format("%s %s / %d (you %s)", CAP_NAMES[best.codes[k]], Show(best.totals[k]), cap.amount, Show(totals[k])) end
    end
    for i = 1, #parts, 2 do lines[#lines + 1] = parts[i] .. (parts[i + 1] and "    " .. parts[i + 1] or "") end
    if Steps() then
        local all, sum = Steps(), 0
        for _, entry in ipairs(SLOTS) do
            local item = best.set[entry[1]]
            sum = sum + (item and item.level * (entry[1] == 16 and not best.set[17] and 2 or 1) or 0)
        end
        local ready
        for _, step in ipairs(all) do
            if level >= step[2] then ready = step[1] end
        end
        lines[#lines + 1] = string.format("Item level %d (you %d). %s", sum / 17, level, ready and "Yours is usual for " .. ready .. "." or "Raids usually start at " .. all[1][2] .. ".")
    end
    summary:SetText(table.concat(lines, "\n"))
end

local function Draw(keep)
    local spec = Spec()
    buttons.role.label:SetText("Role: " .. ROLE_NAMES[spec[3]])
    buttons.spec.label:SetText("Spec: " .. spec[1])
    buttons.level.label:SetText(chardb.level > UnitLevel("player") and "Plan for level " .. chardb.level or "Level " .. UnitLevel("player") .. " (yours)")
    local steps = Steps()
    buttons.step.label:SetText(not steps and "Raids: from level 60, 70 or 80" or Step() == 0 and "Raids: none yet" or "Up to: " .. steps[Step()][1])
    buttons.size.label:SetText(Level() == 80 and SIZES[chardb.size][1] or "Any raid size")
    buttons.pieces.label:SetText(chardb.pieces == 0 and "Tier set: any" or "Tier set: " .. chardb.pieces .. " pieces")
    viewButton.label:SetText(view == "items" and "Where to go" or "Items for a slot")
    Summary()
    setList.empty = status or "Nothing found"
    setList.Set(best and SLOTS or {}, true)
    if not best then
        sideTitle:SetText("")
        sideList.empty = status
        sideList.Set({})
        return
    end
    local name
    for _, entry in ipairs(SLOTS) do
        if entry[1] == slot then name = entry[2] end
    end
    sideTitle:SetText(view == "items" and name .. ", best first" or "Where the pieces you miss come from")
    sideList.empty = view == "items" and "Nothing for this slot" or "You have the whole set"
    sideList.Set(SideEntries(), keep)
end

-- Works in small steps, so the game keeps running smoothly.
local function Start()
    local key = Key()
    best, work = solved[key], nil
    status = "Working..."
    if best then
        BuildWeights()
    else
        work = coroutine.create(function()
            local result = SolveAll(coroutine.yield)
            solved[key], best = result, result
        end)
        core:Show()
    end
    Draw()
end

core:Hide()
core:SetScript("OnUpdate", function(self)
    if not work then
        self:Hide()
        return
    end
    local good, problem = coroutine.resume(work)
    if not good then
        work, status = nil, "Something went wrong."
        Print("could not finish: " .. tostring(problem))
        Draw()
    elseif coroutine.status(work) == "dead" then
        work = nil
        Draw()
    end
end)

local function Forget()
    wipe(solved)
    if window:IsShown() then Start() end
end

local function Skip(item)
    chardb.skip[item.id] = true
    Print(item.name .. " is left out from now on. /bis unskip brings everything back.")
    Forget()
end

local function Click(item, mouse)
    if UI.ItemClick(item.id, item.name, item.quality) then return end
    if mouse == "RightButton" then Skip(item) end
end

local function Tip(item)
    UI.ItemTip(item.id)
    GameTooltip:AddLine(UI.places[item.where], 1, 0.82, 0, true)
    GameTooltip:AddLine("Shift-click to link it, right-click to leave it out", 0.6, 0.6, 0.6)
end

local function DetectSpec()
    local tab, most = 1, 0
    for i = 1, 3 do
        local _, _, points = GetTalentTabInfo(i, false, false, GetActiveTalentGroup())
        if points and points > most then tab, most = i, points end
    end
    for i, spec in ipairs(SPECS[class]) do
        if spec[2] == tab then return i end
    end
    return 1
end

local function NextRole()
    local now, first = Spec()[3], nil
    for i, role in ipairs(ROLES) do
        if role == now then first = i end
    end
    for n = 1, 3 do
        local role = ROLES[(first + n - 1) % 3 + 1]
        for i, spec in ipairs(SPECS[class]) do
            if spec[3] == role and role ~= now then
                chardb.spec = i
                return
            end
        end
    end
end

local function NextSpec()
    local role = Spec()[3]
    for n = 1, #SPECS[class] do
        local i = (chardb.spec + n - 1) % #SPECS[class] + 1
        if SPECS[class][i][3] == role then
            chardb.spec = i
            return
        end
    end
end

local function NextLevel()
    local now = Level()
    for _, level in ipairs({ 60, 70, 80 }) do
        if level > now then
            chardb.level = level
            return
        end
    end
    chardb.level = 0        -- back to your own
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    local function Button(name, x, y, width, change)
        buttons[name] = UI.PutButton(window, "", x, y, width, function()
            change()
            Start()
        end)
    end
    Button("role", 12, -32, 120, NextRole)
    Button("spec", 136, -32, 180, NextSpec)
    Button("level", 320, -32, 140, NextLevel)
    Button("step", 12, -56, 304, function()
        if Steps() then chardb.step[Level()] = (Step() + 1) % (#Steps() + 1) end
    end)
    Button("size", 320, -56, 140, function() chardb.size = chardb.size % #SIZES + 1 end)
    Button("pieces", 464, -56, 130, function() chardb.pieces = chardb.pieces == 0 and 2 or chardb.pieces == 2 and 4 or 0 end)
    setList = UI.List(window, { left = 12, top = -84, width = 400, rows = #SLOTS, height = 27, icon = true, aged = true, rightWidth = 60,
        selected = function(entry) return entry[1] == slot and view == "items" end,
        draw = function(row, entry)
            local item = best.set[entry[1]]
            local name = entry[2]
            if entry[1] == 16 and not best.set[17] and best.lists[17] and #best.lists[17] == 0 then name = "Two-hander" end
            row.icon:SetTexture(item and (GetItemIcon(item.id) or UI.UNKNOWN_ICON) or "Interface\\PaperDoll\\UI-Backpack-EmptySlot")
            row.name:SetText(item and ItemText(item) or Color("9d9d9d", name))
            row.text:SetText(item and name .. ", " .. UI.places[item.where] or entry[1] == 18 and #best.lists[18] > 0 and "No score for these. Click to see them." or entry[1] == 17 and best.set[16] and "" or "Nothing found")
            row.right:SetText(item and (Mark(item.id) or Color("9d9d9d", item.level)) or "")
        end,
        click = function(entry, mouse)
            local item = best.set[entry[1]]
            if item and (mouse == "RightButton" or IsShiftKeyDown() or IsControlKeyDown()) then return Click(item, mouse) end
            slot, view = entry[1], "items"
            Draw()
        end,
        tip = function(entry)
            local item = best.set[entry[1]]
            if item then Tip(item) else GameTooltip:SetText(entry[2]) end
        end })
    summary = UI.Lines(window, nil, 424, -88, 384, 66)
    sideTitle = UI.Text(window, "GameFontNormal", 424, -160, 250)
    viewButton = UI.PutButton(window, "", 678, -156, 130, function()
        view = view == "items" and "places" or "items"
        Draw()
    end)
    sideList = UI.List(window, { left = 424, top = -180, width = 384, rows = 12, height = 29, icon = true, pager = true, rightWidth = 80,
        draw = function(row, entry)
            if entry.place then
                local names = {}
                for i, item in ipairs(entry.items) do names[i] = item.name end
                row.icon:SetTexture(GetItemIcon(entry.items[1].id) or UI.UNKNOWN_ICON)
                row.name:SetText(entry.place)
                row.text:SetText(table.concat(names, ", "))
                row.right:SetText(#entry.items .. (#entry.items == 1 and " piece" or " pieces"))
                return
            end
            local item = entry.item
            local change = best.worth > 0 and (entry.worth / best.worth - 1) * 100 or 0
            row.icon:SetTexture(GetItemIcon(item.id) or UI.UNKNOWN_ICON)
            row.name:SetText(ItemText(item))
            row.text:SetText(item.level .. ", " .. UI.places[item.where])
            row.right:SetText(best.set[slot] == item and Color("ffd100", "best") or Mark(item.id) or string.format("%+.1f%%", change))
        end,
        click = function(entry, mouse)
            if entry.item then Click(entry.item, mouse) end
        end,
        tip = function(entry)
            if entry.item then return Tip(entry.item) end
            GameTooltip:SetText(entry.place, 1, 0.82, 0, 1, true)
            for _, item in ipairs(entry.items) do GameTooltip:AddLine(ItemText(item) .. "  " .. UI.places[item.where], 1, 1, 1, true) end
        end })
    local note = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    note:SetPoint("BOTTOMRIGHT", -14, 12)
    note:SetText("Enchants and set bonuses are not counted. Sockets count as an average gem.")
    window:SetScript("OnShow", Start)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local TOGGLES = { crafted = "crafted gear ", tokens = "gear for emblems and tokens ", world = "rare world drops ", era = "only gear of the expansion that ends at level 60 or 70 " }

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(BestInSlotDB) ~= "table" then BestInSlotDB = {} end
        if type(BestInSlotCharDB) ~= "table" then BestInSlotCharDB = {} end
        db, chardb = BestInSlotDB, BestInSlotCharDB
        for option, on in pairs({ crafted = true, tokens = true, world = false, era = true }) do
            if db[option] == nil then db[option] = on end
        end
        for _, part in ipairs({ "step", "skip", "weights", "hit" }) do chardb[part] = chardb[part] or {} end
        chardb.level, chardb.size, chardb.pieces = chardb.level or 0, chardb.size or 1, chardb.pieces or 0
    elseif event == "PLAYER_LOGIN" then
        local _
        _, class = UnitClass("player")
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        chardb.spec = SPECS[class][chardb.spec or 0] and chardb.spec or DetectSpec()
        CreateWindow()
        UI.Options(ADDON, "The best whole set of gear for your class, role and level.", "/bis", db,
            { { "Use crafted gear", "crafted", "crafted" }, { "Use gear bought with emblems and tokens", "tokens", "tokens" }, { "Use rare world drops", "world", "world" },
                { "At level 60 and 70, only gear of that expansion", "era", "era" } })
        core:RegisterEvent("UNIT_INVENTORY_CHANGED")
        core:RegisterEvent("PLAYER_LEVEL_UP")
    elseif event == "PLAYER_LEVEL_UP" then
        Forget()
    elseif event == "UNIT_INVENTORY_CHANGED" and name == "player" and window:IsShown() and best then
        Draw(true)
    end
end)

local function ListWeights()
    BuildWeights()
    local parts = {}
    for code, names in pairs(STATS) do
        if weights[code] > 0 then parts[#parts + 1] = { names[1], weights[code] } end
    end
    table.sort(parts, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1] < b[1] end)
    for i, part in ipairs(parts) do parts[i] = part[1] .. " " .. part[2] end
    Print(Spec()[1] .. ": " .. table.concat(parts, ", "))
end

SLASH_BESTINSLOT1 = "/bis"
SLASH_BESTINSLOT2 = "/bestinslot"
SlashCmdList["BESTINSLOT"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    local stat, value = string.match(msg, "^weight%s+(%a+%d?)%s+(%d+%.?%d*)$")
    local talent = string.match(msg, "^hit%s+(%d+)$")
    if stat then
        for code, names in pairs(STATS) do
            if names[1] == stat then
                chardb.weights[Spec()[1]] = chardb.weights[Spec()[1]] or {}
                chardb.weights[Spec()[1]][code] = tonumber(value)
                Print(stat .. " = " .. value .. " for " .. Spec()[1] .. ".")
                Forget()
                return
            end
        end
        Print("no stat called " .. stat .. ". Type /bis weights to see the names.")
    elseif talent then
        chardb.hit[Spec()[1]] = math.min(tonumber(talent), 17)
        Print("counting " .. talent .. "% hit from talents and group for " .. Spec()[1] .. ".")
        Forget()
    elseif TOGGLES[msg] then
        db[msg] = not db[msg]
        Print(TOGGLES[msg] .. (db[msg] and "on." or "off."))
        Forget()
    elseif msg == "weights" then
        ListWeights()
    elseif msg == "weights reset" then
        chardb.weights[Spec()[1]], chardb.hit[Spec()[1]] = nil, nil
        Print("weights for " .. Spec()[1] .. " are back to the originals.")
        Forget()
    elseif msg == "unskip" then
        wipe(chardb.skip)
        Print("nothing is left out any more.")
        Forget()
    elseif msg == "center" then
        window.Center()
    elseif msg == "" then
        UI.SetShown(window, not window:IsShown())
    else
        Print("/bis | crafted | tokens | world | era | unskip | weights | weight STAT NUMBER | hit PERCENT | weights reset | center")
    end
end
