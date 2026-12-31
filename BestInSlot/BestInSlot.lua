-- BestInSlot: the best whole set of gear for your class, role and level, for 3.3.5a.
--
-- A set's score is each stat times a weight for your spec, added up over all slots. Hit,
-- expertise and armor penetration stop counting at their caps. Below its cap, defense comes first,
-- then hit, then expertise. Past the limits of haste and crit a point counts for less. Gems and enchants are
-- chosen together with the gear. Talents.lua fits the caps, limits and weights to your talents, Solver.lua finds
-- the set; tools/bis/make_addon_data.py wrote Items.lua. Server.lua swaps in Original.lua on servers that have the
-- items of level 60 and 70 as they once were. Guide.lua has the priorities that the weights come from, unless they are
-- switched off. Upgrades.lua compares single pieces with yours, and Stats.lua has the page with the formulas.

local ADDON, UI = ...
local WIDTH, HEIGHT = 832, 620
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown

local STATS = {     -- code in Items.lua -> name for /bis weight, the game's name in GetItemStats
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

-- Each spec: name, talent tab, role, ways to use weapons (see Forms). hit = kind, and how much hit is
-- still worth above the cap. haste and crit = limits, see below. The weights are for a full level 80 build, whose
-- talents are in Talents.lua: they are the numbers of Wowhead's scales in the Pawn addon for 3.3.5.
--
-- haste = where casts of 1.5 seconds and the global cooldown reach 1 second, the shortest there is, each with what
-- a point of haste is still worth above it: the part of the time in longer casts. "proc" is while the faster casts
-- of Nature's Grace or Borrowed Time last, 1 is without them. Damage specs are from tools/bis/haste_model.c, healers are
-- estimates from the usual mix of their spells.
-- crit = where white hits, or Starfire under Lunar Eclipse, can crit no more often. keep = what a point is still worth
-- above it, base = crit without gear, talents and group, others = what the usual group adds, by = the stat that gives crit
-- too, and how much for 1%.
local SPECS = {
    WARRIOR = {
        { "Arms", 1, "damage", "2H", hit = { "melee" },
            S = 100, H = 90, X = 85, C = 80, Z = 65, A = 65, F = 50, K = 45, J = 1, G = 350 },
        { "Fury", 2, "damage", "TG DW", crit = { keep = 0.7, base = 8, others = 11.6, by = "A", per = 62.5 }, hit = { "melee", 0.5 },
            X = 100, S = 82, C = 66, A = 53, Z = 52, H = 48, F = 36, K = 31, J = 5, G = 350 },
        { "Protection", 3, "tank", "SH", hit = { "melee" },
            T = 100, O = 90, D = 86, V = 81, A = 67, Y = 67, B = 48, S = 48, X = 19, H = 10, Z = 10, C = 7, J = 6, F = 1, K = 1, G = 60 } },
    PALADIN = {
        { "Holy", 1, "healing", "SH HE", haste = { { 1, 0.8 } },
            I = 100, M = 88, W = 58, C = 46, F = 35 },
        { "Protection", 2, "tank", "SH", hit = { "melee" },
            T = 100, A = 60, X = 59, O = 55, D = 45, Y = 30, S = 16, J = 8, B = 7, V = 6, G = 40 },
        { "Retribution", 3, "damage", "2H", hit = { "melee" },
            H = 100, S = 80, X = 66, C = 40, K = 34, A = 32, F = 30, Z = 22, W = 9, G = 470 } },
    HUNTER = {
        { "Beast Mastery", 1, "damage", "2H DW", hit = { "melee" },
            H = 100, A = 58, C = 40, I = 37, K = 30, R = 30, Z = 28, F = 21, G = 213 },
        { "Marksmanship", 2, "damage", "2H DW", hit = { "melee" },
            H = 100, A = 74, C = 57, Z = 40, I = 39, K = 32, R = 32, F = 24, G = 379 },
        { "Survival", 3, "damage", "2H DW", hit = { "melee" },
            H = 100, A = 76, C = 42, I = 35, F = 31, K = 29, R = 29, Z = 26, G = 181 } },
    ROGUE = {
        { "Assassination", 1, "damage", "DD", crit = { keep = 0.55, base = 2, others = 10.7, by = "A", per = 83.3 }, hit = { "spell", 0.4 },
            A = 100, X = 87, H = 83, C = 81, K = 65, Z = 65, F = 64, S = 55, G = 170 },
        { "Combat", 2, "damage", "DW", crit = { keep = 0.45, base = 2, others = 10.7, by = "A", per = 83.3 }, hit = { "spell", 0.4 },
            Z = 100, A = 100, X = 82, H = 80, C = 75, F = 73, S = 55, K = 50, G = 220 },
        { "Subtlety", 3, "damage", "DW", crit = { keep = 0.5, base = 2, others = 10.7, by = "A", per = 83.3 }, hit = { "spell", 0.4 },
            X = 100, A = 100, H = 80, Z = 75, C = 75, F = 75, S = 55, K = 50, G = 228 } },
    PRIEST = {
        { "Discipline", 1, "healing", "2H HE", haste = { { "proc", 0.25 }, { 1, 0.1 } },
            W = 100, M = 67, I = 65, F = 59, C = 48, P = 22 },
        { "Holy", 2, "healing", "2H HE", haste = { { 1, 0.5 } },
            M = 100, I = 69, W = 60, P = 52, C = 38, F = 31 },
        { "Shadow", 3, "damage", "2H HE", haste = { { 1, 0.7 } }, hit = { "spell" },
            H = 100, W = 76, C = 54, F = 50, P = 16, I = 16 } },
    DEATHKNIGHT = {
        { "Blood (tank)", 1, "tank", "2H", hit = { "melee" }, defense = 25,
            T = 100, D = 90, A = 69, O = 50, Y = 43, X = 38, S = 31, Z = 26, C = 22, J = 18, H = 16, F = 16, K = 8, G = 200 },
        { "Blood (damage)", 1, "damage", "2H", hit = { "melee" },
            Z = 100, S = 99, H = 91, X = 90, C = 57, F = 55, K = 36, J = 1, G = 360 },
        { "Frost", 2, "damage", "DW", hit = { "melee", 0.4 },
            H = 100, S = 97, X = 81, Z = 61, C = 45, K = 35, F = 28, J = 1, G = 337 },
        { "Unholy", 3, "damage", "2H", hit = { "melee", 0.2 },
            S = 100, H = 66, X = 51, F = 48, C = 45, K = 34, Z = 32, J = 1, G = 209 } },
    SHAMAN = {
        { "Elemental", 1, "damage", "SH 2H HE", haste = { { 1, 0.85 } }, hit = { "spell" },
            H = 100, W = 60, F = 56, C = 40, I = 11 },
        { "Enhancement", 2, "damage", "DW", crit = { keep = 0.7, base = 3.8, others = 10.7, by = "A", per = 83.3 }, hit = { "spell", 0.4 },
            H = 100, X = 84, A = 55, I = 55, C = 55, F = 42, S = 35, K = 32, W = 29, Z = 26, G = 135 },
        { "Restoration", 3, "healing", "SH 2H HE", haste = { { 1, 0.7 } },
            M = 100, I = 85, W = 77, C = 62, F = 35 } },
    MAGE = {
        { "Arcane", 1, "damage", "2H HE", hit = { "spell" },
            H = 100, F = 54, W = 49, C = 37, I = 34, P = 14 },
        { "Fire", 2, "damage", "2H HE", haste = { { 1, 0.8 } }, hit = { "spell" },
            H = 100, F = 53, W = 46, C = 43, I = 13 },
        { "Frost", 3, "damage", "2H HE", haste = { { 1, 0.9 } }, hit = { "spell" },
            H = 100, F = 42, W = 39, C = 19, I = 6 } },
    WARLOCK = {
        { "Affliction", 1, "damage", "2H HE", haste = { { 1, 0.8 } }, hit = { "spell" },
            H = 100, W = 72, F = 61, C = 38, P = 34, I = 15 },
        { "Demonology", 2, "damage", "2H HE", haste = { { 1, 0.9 } }, hit = { "spell" },
            H = 100, F = 50, W = 45, C = 31, P = 29, I = 13 },
        { "Destruction", 3, "damage", "2H HE", haste = { { 1, 0.6 } }, hit = { "spell" },
            H = 100, W = 47, F = 46, P = 26, C = 16, I = 13 } },
    DRUID = {
        { "Balance", 1, "damage", "2H HE", haste = { { "proc", 0.55 }, { 1, 0.45 } },
            crit = { keep = 0.6, base = 47.8, others = 11.8, by = "I", per = 166.7, spell = true }, hit = { "spell" },
            H = 100, W = 66, F = 54, C = 43, I = 22, P = 22 },
        { "Feral (cat)", 2, "damage", "2H", hit = { "melee" }, feral = true,
            A = 100, Z = 90, S = 80, C = 55, X = 50, H = 50, K = 40, F = 35 },
        { "Feral (bear)", 2, "tank", "2H", hit = { "melee" }, feral = true,
            A = 100, T = 75, O = 65, D = 60, X = 16, S = 10, J = 10, H = 8, F = 5, K = 4, C = 3 },
        { "Restoration", 3, "healing", "2H HE", haste = { { 1, 0.1 } },
            W = 100, M = 73, F = 57, I = 51, P = 32, C = 11 } },
}
-- Armor type (and the lighter one worn before level 40), weapons, two-handed weapons, and whether a one-hand weapon fits the off hand.
local CAN = {
    WARRIOR = { "Plate", "Mail", "Axe Bow Gun Mace Polearm Sword Staff Fist Dagger Thrown Crossbow", nil, true, true },
    PALADIN = { "Plate", "Mail", "Axe Mace Polearm Sword", nil, false, true },
    HUNTER = { "Mail", "Leather", "Axe Bow Gun Polearm Sword Staff Fist Dagger Crossbow", nil, true },      -- their shots do not work with thrown weapons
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

-- Raids of each level cap in the order they were released: name, the average item level people
-- usually bring, and the phase of the release that they opened with.
local STEPS = {
    [60] = { { "Molten Core", 58, 1 }, { "Blackwing Lair", 64, 3 }, { "Zul'Gurub", 65, 4 }, { "Ahn'Qiraj", 70, 5 } },
    [70] = { { "Karazhan, Gruul, Magtheridon", 105, 1 }, { "Serpentshrine, Tempest Keep", 115, 2 }, { "Hyjal, Black Temple", 125, 3 }, { "Zul'Aman", 128, 4 }, { "Sunwell Plateau", 138, 5 } },
    [80] = { { "Naxxramas", 187, 1 }, { "Ulduar", 200, 2 }, { "Trial of the Crusader", 219, 3 }, { "Icecrown Citadel", 232, 4 }, { "Ruby Sanctum", 251, 5 } },
}
-- Only where the module Individual Progression brings it back.
local OLD_NAXXRAMAS = { "Naxxramas", 76, 6 }
-- Meta gems by expansion (2, 3): their other half, such as 3% more critical damage, has no number in the
-- score, so the usual one for each kind of character is used.
-- After each gem, the colors it asks for (SpellItemEnchantmentCondition.dbc).
local METAS = {
    tank = { { 25896, { B = 3 } }, { 41380, { R = 1, B = 2 } } }, healing = { { 25901, { R = 2, Y = 2, B = 2 } }, { 41401, { R = 1, Y = 1, B = 1 } } },
    magic = { { 34220, { B = 2 } }, { 41285, { B = 2 } } }, weapon = { { 32409, { R = 2, Y = 2, B = 2 } }, { 41398, { R = 1, Y = 1, B = 1 } } },
}
-- Death knights put runes on their weapons instead of enchants: spell, name and the level that teaches it.
local RUNES = { tank = { { 62158, "Rune of the Stoneskin Gargoyle", 72 }, { 53344, "Rune of the Fallen Crusader", 70 } },
    damage = { { 53344, "Rune of the Fallen Crusader", 70 }, { 53343, "Rune of Razorice", 55 } } }
local SIZES = { { "10-player", "1" }, { "10-player and heroic", "12" }, { "10 and 25-player", "13" }, { "10 and 25, and heroic", "1234" } }
local ENCHANTED = { 1, 3, 15, 5, 9, 10, 7, 8, 11 }
local TIER_SLOTS = { 1, 3, 5, 7, 10 }
local PAIRS = { [11] = 12, [13] = 14, [16] = 17 }     -- slots that can hold each other's pieces
local TOP = 3           -- with one of this many best pieces for a slot, a better one is optional
local ROWS = 14         -- of the list on the right
local SLOTS = { { 1, "Head", "Head" }, { 2, "Neck", "Neck" }, { 3, "Shoulders", "Shoulder" }, { 15, "Back", "Back" }, { 5, "Chest", "Chest" }, { 9, "Wrists", "Wrist" },
    { 10, "Hands", "Hands" }, { 6, "Waist", "Waist" }, { 7, "Legs", "Legs" }, { 8, "Feet", "Feet" }, { 11, "Ring", "Finger" }, { 12, "Ring", "Finger" },
    { 13, "Trinket", "Trinket" }, { 14, "Trinket", "Trinket" }, { 16, "Main hand" }, { 17, "Off hand" }, { 18, "Ranged" } }
local GREEN = "40ff40"
-- With "caps first", a stat below its cap counts this many times its weight. More than this hardly
-- gets any set closer to its caps, and costs much more of everything else.
local CAPS_FIRST = { H = 2, X = 1.2, D = 5 }
local CAP_NAMES = { H = "Hit", X = "Expertise", D = "Defense", Z = "Armor penetration", F = "Haste", C = "Crit", T = "Stamina", J = "Armor" }
-- The usual raid effects of others for the haste limits: Wrath of Air Totem, and Swift Retribution or Improved Moonkin Form.
local TOTEM, AURA = 5, 3
local CRIT_RATING = 45.906      -- for 1% at level 80
-- Dodge and parry of tanks at level 80: k, the most dodge that gear can come to, agility for 1%, and the most parry
-- (StatSystem.cpp of AzerothCore). x% before the game's diminishing returns are x * most / (x + k * most) after them.
local AVOID = { WARRIOR = { 0.956, 88.129, 84.6, 47.004 }, PALADIN = { 0.956, 88.129, 59.9, 47.004 },
    DEATHKNIGHT = { 0.956, 88.129, 84.6, 47.004 }, DRUID = { 0.972, 116.891, 47.9 } }

-- Dodge and parry without gear, talents and group, and what the usual group adds to agility (gift of the wild and the
-- totem), at level 80. In Icecrown Citadel bosses ignore 20% of the dodge.
local TABLE = { WARRIOR = { 5, 5 }, PALADIN = { 5, 5 } }
local GROUP_AGILITY, ICECROWN = 207, 4
-- What these give in armor penetration while their effect lasts. Their lines have the average.
local PULSES = { [21670] = 144, [28121] = 85, [30450] = 142, [32505] = 42, [37723] = 291, [40256] = 612, [45931] = 665, [50198] = 678, e3225 = 120 }

local db, chardb, class, side
local window, body, doll, model, sideList, sideTitle, statText, pieceText
local buttons, tabs, slotButtons = {}, {}, {}
local options                                       -- the page in the game's options
local weights, caps, capCodes
local apart                                       -- the weights without what counts towards a crit limit
local guide                                       -- the guide's list that the weights are from, or nil
local pacing                                      -- its first place is damage of slow weapons
local now                                         -- set while Upgrades.lua compares single pieces, see UI.Core.Now
local counted                                     -- the talents that the caps and weights are for
local byID, placeByID, gemByID, enchantByID
local best                                          -- the set on screen
local solved = {}                                   -- finished sets by settings
local slot, view = 1, "items"          -- view: items, set, totals, extras, places, upgrades or guide
local work, status
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------

local function Spec() return SPECS[class][chardb.spec] end
local function Level() return not now and chardb.level > UnitLevel("player") and chardb.level or UnitLevel("player") end
local function Steps() return STEPS[Level()] end
-- The raid you are getting ready for. One more than there are raids means that you have done them all.
local function Step() return Steps() and math.min(chardb.raid[Level()] or 1, #Steps() + 1) or 0 end
local function Phase() return Steps() and (Steps()[Step()] and Steps()[Step()][3] or 9) end

-- How much rating is worth less at your level than at level 60.
local function Scale(level)
    if level <= 60 then return math.max(level - 8, 2) / 52 end
    if level <= 70 then return 82 / (262 - 3 * level) end
    return 82 / 52 * (131 / 63) ^ ((level - 70) / 10)
end

-- Defense is shown as the character window has it: 5 for each level and the points from gear. This much rating gives one.
local function PointRating() return 1.5 * Scale(math.max(Level(), 34)) end
local function Points(rating) return Level() * 5 + math.floor(rating / PointRating() + 0.001) end
-- Two runes of the death knight give points and no rating: the Stoneskin Gargoyle and, on a one-hander, the Nerubian Carapace.
local RUNE_POINTS = { [3847] = 25, [3883] = 13 }

-- Your own talents count if you look at your own level and at a spec of the tree that has most of your points,
-- or as many as another. For everything else it is the usual build of the spec, as far as the points of that level reach.
local function CountTalents()
    local spec, level = Spec(), Level()
    local ranks, names, points = UI.Talents.Own()
    local most = math.max(points[1], points[2], points[3])
    local own = most > 0 and points[spec[2]] == most and level == UnitLevel("player")
    counted = UI.Talents.Sum(class, chardb.spec, level, own and ranks or nil)
    counted.own, counted.names, counted.whose = own, names, own and "your talents" or "the usual talents"
    return counted
end

-- "3% from your talents (Precision 3)", or nil for nothing.
local function FromTalents(code, unit)
    if counted[code] == 0 then return end
    if code == "Z" and counted.from.Z[1].place == "0.0.0" then return counted.Z .. unit .. " from Battle Stance" end
    local parts = {}
    for i, talent in ipairs(counted.from[code]) do parts[i] = (counted.names[talent.place] or "talent") .. " " .. talent.rank end
    return counted[code] .. unit .. " from " .. counted.whose .. " (" .. table.concat(parts, ", ") .. ")"
end

-- Haste and crit rating beyond which a point is worth less. Unlike a cap, a limit is nothing to reach.
-- Raid effects of others count here: without them the limits would be too high in most raids, and points far above
-- a limit cost more than points missing below it.
-- sums = the stats of the set without limits, for those that depend on the rest of the gear.
local function AddLimits(raid, scale, sums)
    local spec = Spec()
    local mine = chardb.group[spec[1]] or {}
    local function Limit(code, amounts, keeps, limit)
        local worth, first = weights[code], #caps + 1
        -- A goal of the guide comes before every limit: those below it do not count, and what is past it is worth less already.
        for k = 1, #caps do
            if capCodes[k] == code then
                local past, kept = {}, {}
                for i, amount in ipairs(amounts) do
                    if amount > caps[k].amount then past[#past + 1], kept[#kept + 1] = amount, keeps[i] end
                end
                if #past == 0 then return end
                amounts, keeps, worth = past, kept, caps[k].after
                caps[k].before, caps[k].after = caps[k].before - worth, 0
            end
        end
        local whole = worth
        for i, amount in ipairs(amounts) do
            local above = whole * keeps[i]
            -- Together these fall from one worth to the next at each limit.
            local last = i == #amounts
            caps[#caps + 1] = { amount = math.ceil(math.max(amount, 0)), before = last and worth or worth - above, after = last and above or 0 }
            capCodes[#capCodes + 1] = code
            worth = above
        end
        for key, value in pairs(limit) do caps[first][key] = value end
        caps[first].limits, caps[first].keeps = amounts, keeps
    end
    if spec.haste and weights.F > 0 then
        local aura, totem = math.max(counted.L, raid and not mine.haste and AURA or 0), math.max(counted.O, raid and not mine.haste and TOTEM or 0)
        local group = (1 + aura / 100) * (1 + totem / 100) * (1 + (mine.haste or 0) / 100)
        local amounts, keeps = {}, {}
        for _, part in ipairs(spec.haste) do
            local speed = part[1] == "proc" and 1 + counted.B / 100 or 1
            if part[1] ~= "proc" or counted.B > 0 then
                amounts[#amounts + 1] = (1.5 / (speed * (1 + counted.F / 100) * group) - 1) * 1000 * scale
                keeps[#keeps + 1] = part[2]
            end
        end
        local from = {}
        if counted.B > 0 and spec.haste[1][1] == "proc" then from[1] = FromTalents("B", "%") .. " while it lasts" end
        if counted.F > 0 then from[#from + 1] = FromTalents("F", "%") end
        if group > 1 then from[#from + 1] = string.format("%.1f%% from ", group * 100 - 100) .. (mine.haste and "your group, set with /bis haste" or raid and "raid effects" or "your own effects") end
        Limit("F", amounts, keeps, { why = "Here casts of 1.5 seconds and the global cooldown reach 1 second, the shortest there is"
            .. (#from > 0 and ", with " .. table.concat(from, ", ") or "") .. ". Longer casts still gain" })
    end
    local crit = spec.crit
    if crit and weights.C > 0 and raid and Level() == 80 then
        local most, miss = 100, 0
        if not crit.spell then
            -- 24% of white hits are glancing blows, and a boss takes 4.8% off your chance.
            miss = 27 - (caps[1] and capCodes[1] == "H" and caps[1].amount / (10 * scale) or 0) - counted.H - counted.E
            most = 100 - 24 + 4.8 - math.max(miss, 0)
        end
        local share = (counted.factor[crit.by] or 1) * 1.1          -- with Blessing of Kings
        local other = crit.base + counted.Q + (mine.crit or crit.others)
        local per = CRIT_RATING / crit.per * share
        local part = math.min(per * weights.C, weights[crit.by])        -- of its weight, for crit
        Limit("C", { (most - other) * CRIT_RATING }, { crit.keep }, { other = other, mix = { [crit.by] = part / weights.C },
            why = (crit.spell and "Here Starfire always crits under Lunar Eclipse" or string.format("Here every white hit that can crit does: 24%% are glancing blows, %.1f%% miss", math.max(miss, 0)))
                .. string.format(". Counted beside your gear: %.1f%% from level, talents, %s%s", other, crit.spell and "the eclipse and " or "stance and ", mine.crit and "your group, set with /bis crit" or "raid effects") })
        apart[crit.by] = weights[crit.by] - part
    end
    -- A boss has 14% to parry, 0.25% less for each expertise.
    for k = 1, #caps do
        if capCodes[k] == "X" and caps[k].after > 0 then
            local half, amount = caps[k].after, (56 - counted.X) * 2.5 * scale
            caps[k].before, caps[k].after = caps[k].before - half, 0
            caps[k].why = string.format("%s. Above it a point counts half, because a boss parries less, and from %d on nothing", caps[k].why, math.ceil(amount))
            caps[#caps + 1] = { amount = math.ceil(amount), before = half, after = 0, limits = { amount }, keeps = { 0 }, why = "Here a raid boss can't parry any more either, with 56 expertise" }
            capCodes[#capCodes + 1] = "X"
        end
    end
    -- Every attack of a boss is missed, dodged, parried or blocked from 102.4% on: 100 and 0.6 for each, because it is 3
    -- levels above. More block does nothing then, and more dodge or parry only takes the place of blocks.
    local bare = TABLE[class]
    if bare and spec[3] == "tank" and raid and weights.B > 0 and sums then
        local k, most, agility, parry = unpack(AVOID[class])
        local per = 5 * scale
        local skill = (sums.D or 0) / PointRating() * 0.04
        local factor = (counted.factor.A or 1) * 1.1 / (agility * scale / Scale(80))
        local dodge = (sums.O or 0) / (13.8 * scale) + skill + ((sums.A or 0) + GROUP_AGILITY * scale / Scale(80)) * factor
        local parried = (sums.Y or 0) / (13.8 * scale) + skill
        local function After(x, top) return x * top / (x + k * top), k * top * top / (x + k * top) ^ 2 end   -- and how much more for a bit more
        local dodged, dodgeMore = After(dodge, most)
        local parries, parryMore = After(parried, parry)
        local missed, missMore = After(skill, 16)
        local chill = Level() == 80 and Step() == ICECROWN and 20 or 0
        local mix = { O = dodgeMore / 13.8 * 5, Y = parryMore / 13.8 * 5, A = dodgeMore * factor * per, D = (dodgeMore + parryMore + missMore + 1) * 0.04 / PointRating() * per }
        local all = 5 + bare[1] + bare[2] + 5 + counted.G + dodged + parries + missed + skill - chill
        local other = all
        for code, part in pairs(mix) do other = other - (sums[code] or 0) * part / per end
        Limit("B", { (102.4 - other) * per }, { 0 }, { other = other, per = per, mix = mix, all = "Avoid or block",
            why = "Here every attack of a raid boss is missed, dodged, parried or blocked, so more block does nothing. More dodge and parry still help. Counted beside your gear: level, raid effects, "
                .. (FromTalents("G", "%") or "no talents") .. (chill > 0 and ", less 20% dodge in Icecrown Citadel" or "") })
        for code, part in pairs(mix) do
            local much = weights.B * part
            if code ~= "D" then apart[code] = math.max(weights[code] - much, 0) end
            for i = 1, #caps do
                if capCodes[i] == code then caps[i].before, caps[i].after = math.max(caps[i].before - much, 0), math.max(caps[i].after - much, 0) end
            end
        end
    end
end

-- What is needed against a raid boss, 3 levels above you. While leveling, against enemies of your level.
local function BuildWeights(withoutLimits, result)
    local spec, level = Spec(), Level()
    local raid, scale = Steps() ~= nil, Scale(level)
    local own = chardb.weights[spec[1]] or {}
    weights, caps, capCodes, apart = {}, {}, {}, {}
    CountTalents()
    for code in pairs(STATS) do weights[code] = spec[code] or 0 end
    weights = UI.Talents.Fit(weights, UI.Talents.Sum(class, chardb.spec, 80), counted)
    local goals = {}
    guide = db.guide and UI.Guide and UI.Guide.List(class, chardb.spec, level)
    if guide then
        local usual = {}
        for code in pairs(STATS) do usual[code] = spec[code] or 0 end
        weights, goals = UI.Guide.Weights(guide, usual, db.caps)
    end
    pacing = guide and guide[1].codes == "G"
    for code, weight in pairs(own) do weights[code], goals[code] = weight, nil end        -- set by hand
    if level <= 60 and not goals.X and not (guide and class == "DEATHKNIGHT") then weights.X = own.X or 0 end      -- hardly any gear of these levels has expertise
    local gem = 0
    for code, amount in pairs(SOCKET_STATS) do gem = math.max(gem, weights[code] * amount) end
    -- Damage of a single school is worth as much of spell power as you use that school.
    local schools = UI.original and UI.Server.Schools(class, chardb.spec) or {}
    for code in string.gmatch("hfnisc", "%l") do weights[code] = weights.W * (schools[code] or 0) end
    -- What the effect of a meta gem is worth, beside its stats.
    weights.meta = gem * (level < 70 and 8 or level == 70 and 10 or level < 80 and 12 or Step() < 3 and 16 or 20)
    weights["="] = math.max(weights.S, weights.A)
    weights["^"] = math.max(weights.S, weights.A, weights.I, weights.P)
    local enemy = raid and "a raid boss" or "an enemy of your level"
    -- The game's own cap. A goal of the guide comes before it, and from there on a point is worth less.
    local function Cap(code, amount, before, after, why, goal)
        local aim = goals[code]
        if before <= 0 then return end
        if aim then
            local keep = after / before
            goal = goal or amount
            local short = goal < amount
            if short then
                caps[#caps + 1] = { amount = math.ceil(math.max(goal, 0)), before = aim.before - aim.after, after = 0, why = aim.why .. ". Past it a point counts less, up to " .. math.ceil(amount) .. ": " .. why, goal = true }
                capCodes[#capCodes + 1] = code
            end
            caps[#caps + 1] = { amount = math.ceil(math.max(amount, 0)), before = short and aim.after or aim.before, after = aim.after * keep, why = why, behind = short }
            capCodes[#capCodes + 1] = code
            return
        end
        after = math.min(after, before)
        if db.caps and not guide then
            before = before * (CAPS_FIRST[code] or 1)
            if code == "H" and spec[3] == "damage" then before = math.max(before, gem * 1.25) end
        end
        caps[#caps + 1] = { amount = math.ceil(math.max(amount, 0)), before = before, after = after, why = why }
        capCodes[#capCodes + 1] = code
    end
    if spec.hit then
        local set, spell = chardb.hit[spec[1]], spec.hit[1] == "spell"
        local all = spell and (raid and 17 or 4) or raid and 8 or 5
        local less = set and set .. "% set with /bis hit" or FromTalents("H", "%")
        local aim, caster = goals.H, (spec.W or 0) > (spec.K or 0)
        if aim then aim.why = "The guide's goal is " .. aim.amount .. "% from gear" end
        Cap("H", (all - (set or counted.H)) * (spell and 8 or 10) * scale, weights.H, weights.H * (spec.hit[2] or 0),
            all .. "% for " .. enemy .. (less and ", less " .. less or ""), aim and aim.amount * (caster and 8 or 10) * scale)
    end
    if weights.X > 0 then
        -- Tanks also gain from fewer parries above the cap. Other enemies parry no more than they dodge.
        local all, less = raid and 26 or 20, FromTalents("X", "")
        local aim = goals.X
        local skill = aim and aim.entry.word == "skill"
        local points = aim and (skill and aim.amount - 300 or aim.amount)
        if aim then aim.why = skill and "The guide's goal is " .. aim.amount .. " weapon skill, which this client has as " .. points .. " expertise" or "The guide's goal is " .. points .. " expertise from gear" end
        Cap("X", (all - counted.X) * 2.5 * scale, weights.X, raid and spec[3] == "tank" and weights.X * 0.5 or 0,
            all .. " expertise for " .. enemy .. (less and ", less " .. less or ""), aim and points * 2.5 * scale)
    end
    if weights.Z > 0 then
        local less = FromTalents("Z", "%")
        Cap("Z", (100 - counted.Z) * 4.26923 * scale, weights.Z, 0, "100%" .. (less and ", less " .. less or ""))
        if not withoutLimits then caps.pulse = #caps end
    end
    if spec[3] == "tank" then
        -- Below this, a boss can land critical hits. A point of defense takes 0.04% from that chance. The death knight's
        -- gargoyle rune gives 25 points. Druids have a talent for it, and with all of it they need no defense.
        local all, rune, less = raid and 140 or 125, level >= 72 and spec.defense or 0, FromTalents("U", "%")
        local points = all - rune - counted.U / 0.04
        if points > 0 then
            Cap("D", points * PointRating(), weights.D * 8, weights.D, all .. " points on top of the " .. level * 5 .. " of your level, so that " .. enemy .. " lands no critical hits" ..
                (rune > 0 and ". " .. rune .. " of them come from the Rune of the Stoneskin Gargoyle" or "") .. (less and ", less " .. less or ""))
            if capCodes[#caps] == "D" then caps[#caps].rune = rune end
        end
    end
    -- Goals that are no cap of the game: haste, and for tanks health and armor.
    local function Goal(code, amount, more)
        local aim = goals[code]
        local cap = { amount = math.ceil(math.max(amount, 0)), before = aim.before, after = aim.after, goal = true }
        for key, value in pairs(more) do cap[key] = value end
        caps[#caps + 1], capCodes[#capCodes + 1] = cap, code
    end
    if goals.F and goals.F.before > 0 then
        Goal("F", goals.F.amount * scale / Scale(UI.Guide.Bracket(class, level)), { why = "The guide's goal is " .. goals.F.amount .. " haste rating at level " .. UI.Guide.Bracket(class, level) .. ". Past it a point counts less" })
    end
    for _, body in ipairs(raid and { { "T", "Health" }, { "J", "Armor" } } or {}) do
        local code, name = body[1], body[2]
        if goals[code] then
            local amount, turn = UI.Guide.Body(class, code, goals[code].amount, counted.factor)
            Goal(code, amount, { name = name, turn = turn, target = goals[code].amount, why = "The guide's goal is " .. goals[code].amount .. " " .. string.lower(name) .. " without buffs"
                .. (code == "T" and Spec().feral and ", in bear form" or "") .. (code == "J" and ". Agility from gear is not counted for it" or "") })
        end
    end
    if not withoutLimits then AddLimits(raid, scale, result and result.sums) end
end

---------------------------------------------------------------------------
-- Items
---------------------------------------------------------------------------

-- The average effects of an item, if the role of the spec can trigger them.
local function Average(moving)
    local role = Spec()[3]
    local who, average = string.match(moving, "^(%u*):(.*)$")
    return average and (who == "" or string.find(who, role == "healing" and "H" or "D", 1, true) or role == "tank" and string.find(who, "T", 1, true)) and average or ""
end

-- Value without the capped stats, and the amounts of those. hand: 1 main, 2 off, 3 ranged.
-- pace: how much more the damage of a slow weapon counts, where the guide asks for one.
local function Rate(stats, moving, hand, pace)
    local value, amounts = 0, {}
    for k = 1, #caps do amounts[k] = 0 end
    for code, number in string.gmatch(stats .. Average(moving), "([%a=^])(%-?[%d.]+)") do
        number = tonumber(number)
        local capped
        for k = 1, #caps do
            if capCodes[k] == code then
                amounts[k] = amounts[k] + number
                capped = true
            elseif caps[k].mix and caps[k].mix[code] then
                amounts[k] = amounts[k] + number * caps[k].mix[code]
            end
        end
        if code == "G" then
            local ranged = class == "HUNTER"
            if Spec().feral then
                value = value + (hand == 1 and math.max(number - 54.8, 0) * 14 * (guide and Spec().K or weights.K) or 0)     -- feral attack power
            elseif ranged and hand == 3 or not ranged and (hand == 1 or hand == 2) then
                value = value + number * weights.G * (hand == 2 and 0.5 or 1) * (pacing and pace or 1)
            end
        elseif code == "E" then         -- attack power in cat and bear form only
            value = value + (Spec().feral and number * (guide and Spec().K or weights.K) or 0)
        elseif not capped then
            value = value + number * (apart[code] or weights[code] or 0)
        end
    end
    return value, amounts
end

-- The armor penetration that an item or enchant gives for a moment, and for which share of the time.
local function Pulse(id, moving)
    local much, average = PULSES[id], string.match(moving, "Z(%d+)")
    return much and average and { much, average / much } or nil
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

-- "R3434,T3404": R raid D dungeon Q quest C crafted T token V gold W world P PvP rank, then expansion, the raid
-- step whose loot it needs, raid size and release phase. Getting ready for a raid means that you have
-- the loot of the raids before it, and everything else that was out when that raid opened.
local function Obtainable(from, era)
    if now then return now.allow(from) end
    local level, step = Level(), Step()
    local mine = level <= 60 and 1 or level <= 70 and 2 or 3
    if Steps() and db.era and era > mine then return false end
    for source, itsEra, needs, size, phase in string.gmatch(from, "(%u)(%d)(%d)(%d)(%d)") do
        itsEra, needs = tonumber(itsEra), tonumber(needs)
        local fits = not (source == "C" and not db.crafted or source == "T" and not db.tokens or source == "W" and not db.world or source == "P" and not db.ranks)
        if itsEra == mine and Steps() then
            fits = fits and needs < step and tonumber(phase) <= Phase() and (size == "0" or string.find(SIZES[chardb.size][2], size, 1, true))
        elseif needs > 0 then
            fits = fits and Steps() and step > 1 and itsEra < mine      -- raids of an older expansion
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

local function HasSkill(skill, own)
    if skill == "" then return true end
    local line, rank = string.match(skill, "(%d+):(%d+)")
    local mine = own[SKILLS[tonumber(line)] or ""]
    if not mine then return false end
    return mine >= tonumber(rank) or not now and Level() > UnitLevel("player")       -- a plan for later: the skill grows too
end

-- Weapons for casters: spell power, or damage of one school. Hunters never get them, even where their other stats would win.
-- Other gear with spell power is offered for what else it has.
local WEAPON_PLACES = { ["One-Hand"] = true, ["Main Hand"] = true, ["Off Hand"] = true, ["Two-Hand"] = true, Ranged = true }
local function ForCasters(place, stats, moving) return class == "HUNTER" and WEAPON_PLACES[place] and string.find(stats .. moving, "[Whfnisc]%d") ~= nil end

-- Reads the items of one kind that you could wear and get.
local function Read(place, hand, own, pause, into, only)
    local bit_, level = CLASS_BIT[class], Level() + (now and now.ahead or 0)
    local lines = now and now.line and (now.place == place and { now.line } or {}) or now and now.lines(place) or UI.items[place] or {}
    for i, line in ipairs(lines) do
        if i % 250 == 0 and pause then pause() end
        local id, name, quality, kind, itemLevel, need, classes, team, stats, moving, from, era, set, limit, single, heroic, skill, sockets, bonus, where = UI.Split(line)
        id = tonumber(id)
        if (need == "" or tonumber(need) <= level) and not chardb.skip[id] and (team == "" or tonumber(team) == side)
            and (classes == "" or bit.band(tonumber(classes), bit_) ~= 0) and CanUse(kind, place) and (not only or string.find(only, kind, 1, true))
            and Obtainable(from, tonumber(era)) and not ForCasters(place, stats, moving) then
            if HasSkill(skill, own) then
                local pace = hand > 0 and UI.Guide and UI.Guide.Pace(id) or 1
                local value, amounts = Rate(stats, moving, hand, pace)
                local g, part = string.gsub(sockets, "M", ""), nil
                if bonus ~= "" then
                    local b, c = Rate(bonus, "", 0)
                    part = { b = b, c = c, raw = { bonus, "", 0 } }
                end
                into[#into + 1] = { id = id, name = name, quality = tonumber(quality), level = tonumber(itemLevel), b = value, c = amounts, raw = { stats, moving, hand, pace }, need = need, pulse = Pulse(id, moving), key = limit ~= "" and limit or name,
                    choice = string.match(limit, "^q%d+$"),
                    only = single ~= "" or place == "Finger" or place == "Trinket", set = classes ~= "" and quality == "4" and tonumber(set), heroic = heroic ~= "", where = tonumber(where),
                    g = g, meta = string.find(sockets, "M", 1, true) and true, bonus = part, bonusKey = bonus, extra = place == "Waist" and level >= 70 and 1 or nil, kind = kind }
            end
        end
    end
    return into
end

-- Gems you could use: the list, those you can use once, those only a jeweler can wear, and the meta gem.
local function ReadGems(own)
    local mine, result, all = Level() <= 70 and 2 or 3, { list = {}, single = {}, own = {} }, {}
    local role = Spec()[3]
    local wanted = METAS[role == "damage" and ((Spec().W or 0) > (Spec().K or 0) and "magic" or "weapon") or role][mine - 1]
    for _, line in ipairs(UI.gems) do
        local id, name, quality, colors, stats, era, only, skill = UI.Split(line)
        id, era = tonumber(id), tonumber(era)
        -- Epic gems came with the third raid step of both expansions.
        local fits = era <= mine and (quality ~= "4" or skill ~= "" or only ~= "" or era < mine or Steps() and Step() >= 3)
        if fits and HasSkill(skill, own) and not chardb.skip[id] then
            local b, c = Rate(stats, "", 0)
            local gem = { id = id, name = name, quality = tonumber(quality), colors = colors, b = b, c = c, raw = { stats, "", 0 }, key = name, stats = stats }
            if colors == "M" then
                if id == wanted[1] then
                    gem.b = gem.b + weights.meta
                    result.meta, result.need = gem, wanted[2]
                end
            elseif skill ~= "" then
                gem.own = true
                table.insert(result.own, gem)
            elseif only ~= "" then
                gem.only = true
                table.insert(result.single, gem)
            else
                all[colors] = all[colors] or {}
                table.insert(all[colors], gem)
            end
        end
    end
    for _, gems in pairs(all) do
        for _, gem in ipairs(UI.Solver.Prune(gems, caps, 1)) do table.insert(result.list, gem) end
    end
    table.sort(result.list, function(a, b) return a.id < b.id end)
    return result
end

-- Enchants for a slot number, or for 1H, 2H, ST (staff), SH (shield) and RG (bow, gun, crossbow).
local function ReadEnchants(slotCode, own, hand)
    local level, found = Level(), {}
    local mine = level <= 60 and 1 or level <= 70 and 2 or 3
    for _, line in ipairs(UI.enchants) do
        local id, name, slots, stats, moving, need, base, era, team, skill, source, release, where = UI.Split(line)
        local phase, step = tonumber(string.sub(release, 1, 1)), tonumber(string.sub(release, 2, 2))
        if string.find("," .. slots .. ",", "," .. slotCode .. ",", 1, true) and (need == "" or tonumber(need) <= level) and (base == "" or tonumber(base) <= level)
            and (tonumber(era) <= mine or not (Steps() and db.era)) and (not Steps() or tonumber(era) ~= mine or phase <= Phase() and step < Step()) and (team == "" or tonumber(team) == side) and HasSkill(skill, own) and not chardb.skip["e" .. id] then
            local b, c = Rate(stats, moving, hand or 0)
            found[#found + 1] = { id = "e" .. id, enchant = tonumber(id), name = name, b = b, c = c, raw = { stats, moving, hand or 0 }, pulse = Pulse("e" .. id, moving), key = name, source = tonumber(source), place = where, stats = stats .. string.match(moving, "[^:]*$"), quality = 2 }
        end
    end
    return UI.Solver.Prune(found, caps, 1)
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
    local runes = class == "DEATHKNIGHT"
    local function Enchants(code, hand) return (runes or now) and {} or ReadEnchants(code, own, hand) end
    -- Staffs have enchants of their own, so they are a form of their own.
    local function AddTwoHanders(list)
        local staffs, others = {}, {}
        for _, item in ipairs(list) do table.insert(item.kind == "Staff" and staffs or others, item) end
        if #staffs > 0 then forms[#forms + 1] = { staffs, {}, Enchants("ST", 1), {} } end
        if #others > 0 or #staffs == 0 then forms[#forms + 1] = { others, {}, Enchants("2H", 1), {} } end
    end
    for form in string.gmatch(Spec()[4], "%S+") do
        if form == "DW" and level >= dual then forms[#forms + 1] = { List("main"), List("off"), Enchants("1H", 1), Enchants("1H", 2) }
        elseif form == "DD" then forms[#forms + 1] = { List("dagger"), level >= dual and List("offdagger") or {}, Enchants("1H", 1), Enchants("1H", 2) }
        elseif form == "TG" and level >= 60 then forms[#forms + 1] = { List("grip"), List("offgrip"), Enchants("2H", 1), Enchants("2H", 2) }
        elseif form == "SH" then forms[#forms + 1] = { List("main"), List("shield"), Enchants("1H", 1), Enchants("SH", 2) }
        elseif form == "HE" then forms[#forms + 1] = { List("main"), List("held"), Enchants("1H", 1), {} }
        elseif form == "2H" then AddTwoHanders(List("two")) end
    end
    -- Before dual wielding, or for a warrior before Titan's Grip.
    if #forms == 0 or string.find(Spec()[4], "TG") and level < 60 then
        if class == "ROGUE" then forms[#forms + 1] = { List("main"), {}, Enchants("1H", 1), {} } else AddTwoHanders(List("two")) end
    end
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
        pruned[i] = { UI.Solver.Prune(form[1], caps, 2), UI.Solver.Prune(form[2], caps, 2), form[3], form[4], whole = form }
        if pause then pause() end
    end
    groups[#groups + 1] = { slots = { 16, 17 }, forms = pruned }
    for _, number in ipairs(ENCHANTED) do
        local slots = { "e" .. number }
        if number == 11 then slots = { "e11" }; groups[#groups + 1] = { slots = { "e12" }, items = ReadEnchants("11", own) } end
        groups[#groups + 1] = { slots = slots, items = ReadEnchants(tostring(number), own) }
    end
    if class == "HUNTER" then groups[#groups + 1] = { slots = { "e18" }, items = ReadEnchants("RG", own, 3) } end
    return { groups = groups, caps = caps, gems = ReadGems(own), forms = forms }, lists
end

-- Which slots should hold a tier set, so that it costs the least. Returns up to three ways.
local function TierWays(lists, prices, pieces, gems)
    local fit = UI.Solver.Fitter(prices, gems, caps)
    local function Value(item)
        local filled = fit(item)
        local v = filled.b
        for k = 1, #prices do v = v + prices[k] * filled.c[k] end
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

local function SolveSet(pause)
    local problem, lists = BuildProblem(pause)
    local state, worth, limit, prices = UI.Solver.SolveChoices(problem, pause)
    local tier
    if Steps() and chardb.pieces > 0 and Step() > 1 then
        local ways, bestTier = TierWays(lists, prices, chardb.pieces, problem.gems), -1
        for i = 1, math.min(3, #ways) do
            local way, groups = ways[i], {}
            for g, group in ipairs(problem.groups) do
                groups[g] = group
                if way.slots[group.slots[1]] then
                    local only = {}
                    for _, item in ipairs(lists[group.slots[1]]) do
                        if item.set == way.set then only[#only + 1] = item end
                    end
                    groups[g] = { slots = group.slots, items = UI.Solver.Prune(only, caps, 1), must = true }
                end
            end
            local s, w = UI.Solver.SolveChoices({ groups = groups, caps = caps, gems = problem.gems }, pause)
            if w > bestTier then bestTier, state, tier = w, s, way.set end
        end
        if tier then worth = bestTier end
    end
    local free = worth
    worth = UI.Solver.Finish(state, problem, problem.gems.own, pause)
    if UI.Solver.Colors(state, problem.gems.need) > 0 then      -- too few sockets for the colors that the meta gem needs
        problem.gems = { list = problem.gems.list, single = problem.gems.single, own = problem.gems.own }
        for _, place in ipairs(state) do
            if place.item and place.item.meta then place.item = UI.Solver.Filled(place.item.base, place.item.gems, caps) end
        end
        worth = UI.Solver.Finish(state, problem, problem.gems.own, pause)
    end
    local result = { set = {}, lists = lists, worth = worth, free = free, prices = prices, gems = problem.gems, limit = limit, tier = tier, caps = caps, codes = capCodes, state = state, forms = problem.forms }
    result.enchants = {}
    for _, place in ipairs(state) do
        local number = type(place.slot) == "string" and tonumber(string.sub(place.slot, 2))
        if number then result.enchants[number] = place.item else result.set[place.slot] = place.item end
        result.meta = result.meta or place.item and place.item.meta and problem.gems.meta
    end
    if class == "DEATHKNIGHT" then
        -- The best rune that you can have at your level, and the next one in the other hand.
        local known = {}
        for _, rune in ipairs(RUNES[Spec()[3]]) do
            if rune[3] <= Level() then known[#known + 1] = rune end
        end
        for hand, number in ipairs({ 16, 17 }) do
            local rune = result.set[number] and (known[hand] or known[1])
            if rune then result.enchants[number] = { id = "r" .. rune[1], name = rune[2], source = -rune[1], place = "Runeforging", stats = "", quality = 1, rune = true } end
        end
    end
    for _, place in ipairs(state) do
        if place.form then lists[16], lists[17] = place.form.whole[1], place.form.whole[2] end
    end
    result.totals, result.wasted = select(2, UI.Solver.Worth(state, caps))
    return result
end

-- Every stat of a set together: gear, gems, socket bonuses and enchants. With average effects of items only if asked.
local function Sums(result, average)
    local sums = {}
    local function Add(stats)
        for code, number in string.gmatch(stats or "", "([%a=^])(%-?[%d.]+)") do sums[code] = (sums[code] or 0) + tonumber(number) end
    end
    for _, item in pairs(result.set) do
        local raw = (item.base or item).raw
        Add(raw[1] .. (average and Average(raw[2]) or ""))
        for _, gem in ipairs(item.gems or {}) do Add(gem.stats) end
        if item.fits then Add(item.bonusKey) end
        if item.meta and result.gems.meta then Add(result.gems.meta.stats) end
    end
    for _, enchant in pairs(result.enchants) do Add(enchant.stats) end
    sums.G = nil        -- damage per second of three weapons says nothing together
    return sums
end

-- Rates a finished set, and everything it was chosen from, with the weights and caps of now.
local function RateAgain(result)
    local done = {}
    local function Again(part)
        if not part or done[part] then return end
        done[part] = true
        part.b, part.c = Rate(unpack(part.raw))
        if part == result.gems.meta then part.b = part.b + weights.meta end
        Again(part.bonus)
    end
    for _, list in pairs(result.lists) do
        for _, item in ipairs(list) do Again(item) end
    end
    for _, form in ipairs(result.forms) do
        for part = 1, 4 do
            for _, item in ipairs(form[part]) do Again(item) end
        end
    end
    for _, list in ipairs({ result.gems.list, result.gems.single, result.gems.own, { result.gems.meta } }) do
        for _, gem in ipairs(list) do Again(gem) end
    end
    for _, place in ipairs(result.state) do
        local item = place.item
        if item then
            Again(item.base or item)
            if item.base then place.item = UI.Solver.Filled(item.base, item.gems, caps, result.gems.meta) end
            local number = type(place.slot) == "string" and tonumber(string.sub(place.slot, 2))
            if not number then result.set[place.slot] = place.item elseif not result.enchants[number].rune then result.enchants[number] = place.item end
        end
    end
    for k = #result.prices + 1, #caps do result.prices[k] = caps[k].before end
    result.caps, result.codes = caps, capCodes
    result.worth, result.totals, result.wasted = UI.Solver.Worth(result.state, caps)
end

-- A set that stays below every limit without them is the best one with them too, because limits only take away.
local function SolveAll(pause)
    BuildWeights(true)
    local result, known = SolveSet(pause), #caps
    result.sums = Sums(result, true)
    BuildWeights(false, result)
    if #caps == known and not caps.pulse then return result end
    RateAgain(result)
    local past = result.wasted > 0
    for k = known + 1, #caps do past = past or result.totals[k] > caps[k].amount end
    if not past then return result end
    local other = SolveSet(pause)
    other.sums = result.sums
    return other.worth > result.worth and other or result
end
UI.SolveAll = SolveAll

---------------------------------------------------------------------------
-- What you wear
---------------------------------------------------------------------------

local function Load()
    if byID then return end
    byID, placeByID = {}, {}
    for _, items in ipairs({ UI.pvp and UI.pvp.items or {}, UI.items }) do
        for place, lines in pairs(items) do
            for _, line in ipairs(lines) do
                local id = tonumber(string.match(line, "^%d+"))
                byID[id], placeByID[id] = line, place
            end
        end
    end
    for i, place in ipairs(UI.pvp and UI.pvp.places or {}) do UI.places[-i] = place end
    gemByID, enchantByID = {}, {}
    for _, line in ipairs(UI.gems) do gemByID[tonumber(string.match(line, "^%d+"))] = line end
    for _, line in ipairs(UI.enchants) do enchantByID[tonumber(string.match(line, "^%d+"))] = line end
end

local function RateLink(link, number)
    local hand = number == 16 and 1 or number == 17 and 2 or number == 18 and 3 or 0
    local id = LinkID(link)
    if byID[id] then
        local _, _, _, _, _, _, _, _, stats, moving = UI.Split(byID[id])
        return Rate(stats, moving, hand, UI.Guide and UI.Guide.Pace(id))
    end
    local parts, found = {}, GetItemStats(link)     -- PvP gear, or random stats: ask the client
    for code, names in pairs(STATS) do
        if found and found[names[2]] then parts[#parts + 1] = code .. found[names[2]] end
    end
    return Rate(table.concat(parts), "", hand, UI.Guide and UI.Guide.Pace(id))
end

local function EnchantOf(link) return link and tonumber(string.match(link, "item:%d+:(%d+)")) end

-- The gems and enchant that are really on an item you wear.
local function RateExtras(link, number, state)
    local function Add(b, c, pulse, enchant) state[#state + 1] = { item = { b = b, c = c, pulse = pulse }, enchant = enchant } end
    local enchant = enchantByID[EnchantOf(link) or 0]
    if enchant then
        local _, _, _, stats, moving = UI.Split(enchant)
        local b, c = Rate(stats, moving, number == 16 and 1 or number == 17 and 2 or number == 18 and 3 or 0)
        Add(b, c, Pulse("e" .. EnchantOf(link), moving), true)
    end
    local sockets, bonus = "", ""
    if byID[LinkID(link)] then sockets, bonus = select(18, UI.Split(byID[LinkID(link)])) end
    local match = #sockets > 0
    for i = 1, math.max(#sockets, 4) do
        local _, gemLink = GetItemGem(link, i)
        local gem = gemByID[LinkID(gemLink) or 0]
        local color = string.sub(sockets, i, i)
        if gem then
            local _, _, _, colors, stats = UI.Split(gem)
            local b, c = Rate(stats, "", 0)
            Add(b + (colors == "M" and weights.meta or 0), c)
            match = match and (color == "" or string.find(colors, color, 1, true))
        else
            match = match and color == ""
        end
    end
    if match and bonus ~= "" then Add(Rate(bonus, "", 0)) end
end

local function Worn()
    Load()
    local state, levels, count = {}, 0, 0
    for _, entry in ipairs(SLOTS) do
        local link = GetInventoryItemLink("player", entry[1])
        if link then
            local value, amounts = RateLink(link, entry[1])
            state[#state + 1] = { item = { b = value, c = amounts, pulse = byID[LinkID(link)] and Pulse(LinkID(link), (select(10, UI.Split(byID[LinkID(link)])))) } }
            RateExtras(link, entry[1], state)
            local _, _, _, level, _, _, _, _, place = GetItemInfo(link)
            if level then
                levels = levels + level * (place == "INVTYPE_2HWEAPON" and entry[1] == 16 and not GetInventoryItemLink("player", 17) and 2 or 1)
            end
        end
    end
    local worth, totals = UI.Solver.Worth(state, caps)
    return worth, totals, levels / 17
end

-- For Upgrades.lua. Now does something with the weights and caps for your own level, whatever the window plans for.
local function RateWorn(link, number)
    Load()
    local value, amounts = RateLink(link, number)
    local id = LinkID(link)
    local state = { { item = { b = value, c = amounts, pulse = byID[id] and Pulse(id, (select(10, UI.Split(byID[id])))) } } }
    RateExtras(link, number, state)
    return state
end

UI.Core = { Read = Read, ReadGems = ReadGems, Forms = Forms, Professions = Professions, LinkID = LinkID, RateWorn = RateWorn,
    Caps = function() return caps end, Ranks = function() return db.ranks end, SpecName = function() return Spec()[1] end,
    TwoInOneHand = function() return string.find(Spec()[4], "TG", 1, true) ~= nil and Level() >= 60 end,
    WearsTwoHander = function()
        local link = GetInventoryItemLink("player", 16)
        return link and select(9, GetItemInfo(link)) == "INVTYPE_2HWEAPON" or false
    end,
    Line = function(id)
        Load()
        return byID[id], placeByID[id]
    end,
    Now = function(how, action)
        local before = { weights, caps, capCodes, apart, counted, guide, pacing }
        Load()
        now = how
        local good, problem = pcall(function()
            BuildWeights()
            action()
        end)
        now = nil
        if before[1] then weights, caps, capCodes, apart, counted, guide, pacing = unpack(before, 1, 7) end
        if not good then error(problem, 0) end
    end }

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
    local parts = { chardb.spec, Level(), Step(), chardb.size, chardb.pieces, CountTalents().own and 1 or 0, counted.key, UI.isOriginal and 1 or 0 }
    for _, name in ipairs({ "crafted", "tokens", "world", "ranks", "era", "caps", "guide" }) do parts[#parts + 1] = db[name] and 1 or 0 end
    return table.concat(parts, ":")
end

local STAT_NAMES = { S = "Strength", A = "Agility", T = "Stamina", I = "Intellect", P = "Spirit", H = "hit", C = "crit", F = "haste", X = "expertise", K = "attack power", E = "attack power in druid forms",
    W = "spell power", N = "spell penetration", Z = "armor penetration", M = "mana per 5 sec", D = "defense", O = "dodge", Y = "parry", B = "block", V = "block value",
    J = "armor", G = "damage per second",
    h = "holy damage", f = "fire damage", n = "nature damage", i = "frost damage", s = "shadow damage", c = "arcane damage" }
local STAT_ORDER = "SAITPKEWhfniscHCFXZDOYBVMNJG"

local function StatName(code) return CAP_NAMES[code] or (string.gsub(STAT_NAMES[code], "^%l", string.upper)) end

-- "S20H10" as "+20 Strength, +10 hit"
local function Describe(stats)
    local parts, all = {}, nil
    for i = 1, #STAT_ORDER do
        local code = string.sub(STAT_ORDER, i, i)
        local value = string.match(stats, code .. "(%-?[%d.]+)")
        if value then parts[#parts + 1] = "+" .. value .. " " .. STAT_NAMES[code] end
    end
    all = string.match(stats, "A(%d+)I%1P%1S%1T%1$")
    return all and "+" .. all .. " all stats" or table.concat(parts, ", ")
end

-- Where to go: "Boss (Dungeon, Heroic)" is the dungeon, everything else is itself. A profession's
-- "(skill 300)", the "(levels 52-81)" of enemies and a bare "(Heroic)" are no places.
local function Destination(where)
    local first = string.match(UI.places[where], "^[^;]+")
    local name, inside = string.match(first, "^(.-)%s*%(([^()]*)%)[^()]*$")
    if not inside then return first end
    return (string.find(inside, "^skill %d") or string.find(inside, "^levels? %d") or inside == "Heroic") and name or inside
end

local function SlotName(number)
    for _, entry in ipairs(SLOTS) do
        if entry[1] == number then return number == 16 and best and not best.set[17] and "Two-hander" or entry[2] end
    end
end

-- The gems of an item in words: "2 x Bold Cardinal Ruby, 1 x Nightmare Tear"
local function GemCounts(gems)
    local counts, order = {}, {}
    for _, gem in ipairs(gems or {}) do
        if not counts[gem.id] then order[#order + 1] = gem end
        counts[gem.id] = (counts[gem.id] or 0) + 1
    end
    return order, counts
end

local function GemText(item)
    local parts = {}
    if item.meta and best.gems.meta then parts[1] = best.gems.meta.name end
    local order, counts = GemCounts(item.gems)
    for _, gem in ipairs(order) do parts[#parts + 1] = (counts[gem.id] > 1 and counts[gem.id] .. " x " or "") .. gem.name end
    return #parts > 0 and table.concat(parts, ", ") or nil
end

local function ExtraEntries()
    local entries, all = {}, {}
    if best.meta then entries[1] = { gem = best.gems.meta, count = 1, note = "Meta gem" } end
    for _, place in ipairs(best.state) do
        for _, gem in ipairs(place.item and place.item.gems or {}) do all[#all + 1] = gem end
    end
    local order, counts = GemCounts(all)
    table.sort(order, function(a, b) return counts[a.id] > counts[b.id] or counts[a.id] == counts[b.id] and a.id < b.id end)
    for _, gem in ipairs(order) do entries[#entries + 1] = { gem = gem, count = counts[gem.id] } end
    if best.set[6] and best.set[6].extra then entries[#entries + 1] = { buckle = true } end
    for _, entry in ipairs(SLOTS) do
        local enchant = best.enchants[entry[1]]
        if enchant then entries[#entries + 1] = { enchant = enchant, slot = entry[1] } end
    end
    return entries
end

-- Every stat of the whole set together: gear, gems, socket bonuses and enchants. Capped stats come first.
local function TotalEntries()
    local sums, entries, capped = Sums(best), {}, {}
    for k, cap in ipairs(best.caps) do
        local code, have = best.codes[k], best.totals[k]
        capped[code] = true
        if cap.limits and code == "X" and have <= cap.amount then
            -- Its first cap has a row, and this one only needs one if you are past it.
        elseif cap.limits then
            entries[#entries + 1] = { stat = code, amount = cap.other and sums[code] or cap.other and 0 or have, limit = cap, have = have }
        elseif cap.behind then
            -- The goal of the guide before it has the row.
        elseif cap.amount > 0 and cap.why then
            entries[#entries + 1] = { stat = code, amount = have, cap = cap.amount, why = cap.why, rune = cap.rune, goal = cap.goal, turn = cap.turn, target = cap.target, name = cap.name }
            for _, item in pairs(code == "Z" and best.set or {}) do
                if item.pulse then
                    entries[#entries].pulses = entries[#entries].pulses or {}
                    table.insert(entries[#entries].pulses, { item.name, item.pulse[1], item.pulse[2] * 100, math.max(cap.amount - item.pulse[1], 0) })
                end
            end
        end
    end
    for i = 1, #STAT_ORDER do
        local code = string.sub(STAT_ORDER, i, i)
        if sums[code] and not capped[code] then entries[#entries + 1] = { stat = code, amount = sums[code] } end
        if Spec()[3] == "tank" and Level() == 80 and sums[code] and (code == "O" or code == "Y") then
            -- Defense adds to both, agility to dodge.
            local k, most = AVOID[class][1], AVOID[class][code == "O" and 2 or 4]
            local before = sums[code] / 45.25 + (sums.D or 0) / 4.9185 * 0.04 + (code == "O" and (sums.A or 0) * (counted.factor.A or 1) / AVOID[class][3] or 0)
            local function After(x) return most and x * most / (x + k * most) or 0 end
            entries[#entries].curve = { before, After(before), After(before + 100 / 45.25) - After(before) }
        end
    end
    return entries
end

-- The best of a long list. For the hands so many of each kind, or a hundred daggers would leave no room for axes.
local function KeepBest(entries, number)
    local kept, count = {}, {}
    for _, entry in ipairs(entries) do
        local kind = entry.item.kind or ""
        count[kind] = (count[kind] or 0) + 1
        if (number == 16 or number == 17) and count[kind] <= 25 or number ~= 16 and number ~= 17 and #kept < 100 then kept[#kept + 1] = entry end
    end
    return kept
end
UI.Core.KeepBest = KeepBest

-- Weapons of the other ways to fill both hands: two-handers where the set has two weapons, staffs where it has an axe, and
-- so on. Each comes with the best piece for the other hand and the best enchants. seen = entries by item, for the better of two ways.
local function OtherWeapons(number, entries, seen, chosen, fit)
    local rest, prices, used = {}, best.prices, nil
    for _, place in ipairs(best.state) do
        if place.form then used = place.form.whole end
        if place.slot ~= 16 and place.slot ~= 17 and place.slot ~= "e16" and place.slot ~= "e17" then rest[#rest + 1] = place end
    end
    local function Value(item)
        local v = item.b
        for k, price in ipairs(prices) do v = v + price * item.c[k] end
        return v
    end
    local function Enchant(list)
        local top, most = nil, 0
        for _, enchant in ipairs(list) do
            if Value(enchant) > most then top, most = enchant, Value(enchant) end
        end
        return top
    end
    local mine, other = number - 15, 18 - number          -- 1 main hand, 2 off hand
    for _, form in ipairs(best.forms) do
        if form ~= used then
            local partners = {}
            for _, item in ipairs(form[other]) do
                if not chosen[item.choice or ""] then
                    local made = fit(item)
                    partners[#partners + 1] = { made, Value(made) }
                end
            end
            table.sort(partners, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1].id < b[1].id end)
            local enchant, theirs = Enchant(form[2 + mine]), Enchant(form[2 + other])
            for _, item in ipairs(form[mine]) do
                if not chosen[item.choice or ""] then
                    local partner
                    for _, one in ipairs(partners) do
                        local clash = one[1].key == item.key and (one[1].only or item.only) or item.choice and one[1].choice == item.choice
                        if not clash then partner = one[1] break end
                    end
                    local count = #rest
                    rest[count + 1] = { item = fit(item) }
                    if enchant then rest[#rest + 1] = { item = enchant } end
                    if partner then rest[#rest + 1] = { item = partner } end
                    if partner and theirs then rest[#rest + 1] = { item = theirs } end
                    local worth = UI.Solver.Worth(rest, best.caps)
                    for i = #rest, count + 1, -1 do rest[i] = nil end
                    local entry = seen[item.id]
                    if not entry then
                        entry = { item = item, worth = worth, other = true, partner = partner }
                        seen[item.id], entries[#entries + 1] = entry, entry
                    elseif entry.other and worth > entry.worth then
                        entry.worth, entry.partner = worth, partner
                    end
                end
            end
        end
    end
end

-- Everything for a slot, by what the whole set would be worth with it. It does not depend on what you
-- have, so it is worked out once for each set.
local function Ranked(number)
    best.ranked = best.ranked or {}
    if best.ranked[number] then return best.ranked[number] end
    local entries, place = {}, nil
    best.ranked[number] = entries
    local chosen = {}       -- quest choices that are taken in other slots
    for _, p in ipairs(best.state) do
        if p.slot == number then place = p elseif p.item and p.item.choice then chosen[p.item.choice] = true end
    end
    if not place then return entries end
    local kept, mate = place.item, place.mate and place.mate.item
    local fit = UI.Solver.Fitter(best.prices, best.gems, best.caps)
    place.item = nil
    local without = UI.Solver.Worth(best.state, best.caps)
    for _, item in ipairs(best.lists[number] or {}) do
        if kept and item.id == kept.id then
            entries[#entries + 1] = { item = kept, worth = best.worth }
        elseif not (mate and mate.key == item.key and (mate.only or item.only)) and not chosen[item.choice or ""] then
            place.item = fit(item)
            local worth = UI.Solver.Worth(best.state, best.caps)
            entries[#entries + 1] = { item = item, worth = worth, useless = worth <= without }
        end
    end
    place.item = kept
    if number == 16 or number == 17 then
        local seen = {}
        for _, entry in ipairs(entries) do seen[entry.item.id] = entry end
        OtherWeapons(number, entries, seen, chosen, fit)
    end
    table.sort(entries, function(a, b)
        if (a.item == kept) ~= (b.item == kept) then return a.item == kept end
        if a.worth ~= b.worth then return a.worth > b.worth end
        if a.item.level ~= b.item.level then return a.item.level > b.item.level end
        return a.item.id < b.item.id
    end)
    best.ranked[number] = KeepBest(entries, number)
    return best.ranked[number]
end

-- The slots where you miss the best piece but have another of the top 3. A piece fills one slot only, so
-- one good ring makes one of two missing rings optional: the one with less to gain.
local function OptionalSlots()
    local optional, spare = {}, {}
    local function Spare(id)
        if not spare[id] then
            local worn = 0
            for _, entry in ipairs(SLOTS) do
                if LinkID(GetInventoryItemLink("player", entry[1])) == id then worn = worn + 1 end
            end
            spare[id] = math.max(worn, GetItemCount(id, true))
            for _, item in pairs(best.set) do
                if item.id == id then spare[id] = spare[id] - 1 end
            end
        end
        return spare[id]
    end
    local function Owned(number)
        local owned, item = {}, best.set[number]
        if item and not Have(item.id) then
            local ranked = Ranked(number)
            local first = {}            -- only weapons of the kind that the plan uses
            for _, entry in ipairs(ranked) do
                if not entry.other and #first < TOP then first[#first + 1] = entry end
            end
            ranked = first
            for i = 1, #ranked do
                if not ranked[i].useless and Spare(ranked[i].item.id) > 0 then owned[#owned + 1] = ranked[i] end
            end
        end
        return owned
    end
    local function Together(a, b)
        if a.key == b.key and (a.only or b.only) then return false end
        return a.id ~= b.id or Spare(a.id) > 1
    end
    for _, entry in ipairs(SLOTS) do
        local number = entry[1]
        local other = PAIRS[number]
        local mine = Owned(number)
        if #mine > 0 then optional[number] = true end
        if other then
            local theirs, both = Owned(other), false
            if #theirs > 0 then optional[other] = true end
            for _, a in ipairs(mine) do
                for _, b in ipairs(theirs) do both = both or Together(a.item, b.item) end
            end
            if #mine > 0 and #theirs > 0 and not both then
                optional[mine[1].worth < theirs[1].worth and number or other] = nil
            end
        end
    end
    return optional
end

-- The places with the pieces you miss, most pieces first: those to go to, then the optional ones.
local function PlaceEntries()
    local optional, parts, entries = OptionalSlots(), { {}, {} }, {}
    local found = { {}, {} }
    for _, entry in ipairs(SLOTS) do
        local item = best.set[entry[1]]
        if item and not Have(item.id) then
            local part, name = optional[entry[1]] and 2 or 1, Destination(item.where)
            if not found[part][name] then
                found[part][name] = { place = name, items = {} }
                table.insert(parts[part], found[part][name])
            end
            table.insert(found[part][name].items, item)
        end
    end
    for part, places in ipairs(parts) do
        table.sort(places, function(a, b)
            if #a.items ~= #b.items then return #a.items > #b.items end
            return a.place < b.place
        end)
        for i, place in ipairs(places) do
            if part == 2 and i == 1 then entries[#entries + 1] = { heading = "Optional upgrades" } end
            -- Also at the top of the next page, so that it is clear there too.
            if part == 2 and #entries % ROWS == 0 then entries[#entries + 1] = { heading = "Optional upgrades, continued" } end
            entries[#entries + 1] = place
        end
    end
    return entries
end

-- The places of the guide's list, each with what the set and you have of it. Without a list, the weights by size.
local function GuideEntries()
    local entries, sums = {}, Sums(best)
    if not guide then
        for code in pairs(STATS) do
            if weights[code] > 0 and code ~= "R" and STAT_NAMES[code] then entries[#entries + 1] = { priority = true, codes = code, weight = weights[code], amount = sums[code] } end
        end
        table.sort(entries, function(a, b) return a.weight > b.weight or a.weight == b.weight and a.codes < b.codes end)
    else
        local _, worn = Worn()
        for place, part in ipairs(guide) do
            local entry = { priority = place, codes = part.codes, word = part.word, goal = part.goal, worth = part.worth, amount = 0, weight = weights[string.sub(part.codes, 1, 1)] }
            for code in string.gmatch(part.codes, "%u") do entry.amount = entry.amount + (sums[code] or 0) end
            for k, cap in ipairs(best.caps) do
                if part.goal and best.codes[k] == string.sub(part.codes, 1, 1) and not cap.behind and not cap.limits and not entry.cap then
                    entry.cap, entry.set, entry.you = cap, best.totals[k], worn[k]
                end
            end
            entries[#entries + 1] = entry
        end
    end
    for i, entry in ipairs(entries) do entry.number = i end
    return entries
end

local function SideEntries()
    if view == "guide" then return GuideEntries() end
    if view == "extras" then return ExtraEntries() end
    if view == "totals" then return TotalEntries() end
    if view == "places" then return PlaceEntries() end
    if view == "items" then return Ranked(slot) end
    local entries = {}
    for _, entry in ipairs(SLOTS) do
        if best.set[entry[1]] then entries[#entries + 1] = { item = best.set[entry[1]], slot = entry[1] } end
    end
    return entries
end

-- An amount at a limit: haste as rating, crit as the percent it comes to, with talents and raid effects.
local function LimitText(cap, amount) return cap.other and string.format("%.1f%%", cap.other + amount / (cap.per or CRIT_RATING)) or string.format("%d", amount) end

local function ItemText(item) return Color(UI.QUALITY[item.quality], item.name) .. (item.heroic and Color(GREEN, " H") or "") end
local function Mark(id)
    local have = Have(id)
    return have == "worn" and Color(GREEN, "worn") or have and Color("ffd100", "in bags") or nil
end

-- The points of the runes that are really on your weapons.
local function OwnRunes()
    local points = 0
    for number = 16, 17 do points = points + (RUNE_POINTS[EnchantOf(GetInventoryItemLink("player", number)) or 0] or 0) end
    return points
end

-- The lines under the character: score, caps and item level, the best set's first and yours after it.
local function PriorityName(entry)
    if entry.codes == "OYB" then return "Total avoidance: dodge, parry and block" end
    if entry.word == "skill" then return "Weapon skill" end
    local names = {}
    for code in string.gmatch(entry.codes, "%u") do
        if code ~= "R" and code ~= "V" then names[#names + 1] = StatName(code) end
    end
    return (string.gsub(table.concat(names, " and "), " and (%u)", function(first) return " and " .. string.lower(first) end))
end

local GOALS = { H = "%d%%", X = "%d expertise", F = "%d rating", D = "%d", T = "%d health", J = "%d armor" }
local function GoalText(entry)
    if entry.word == "skill" then return entry.goal .. ", as " .. entry.goal - 300 .. " expertise" end
    return string.format(GOALS[entry.codes], entry.codes == "D" and Level() * 5 + entry.goal or entry.goal)
end

-- An amount as the goal has it: defense with the points of the level, health and armor with those of your body.
local function AsShown(entry, amount)
    local cap = entry.cap
    return cap.turn and cap.turn(amount) + 0.001 or entry.codes == "D" and Points(amount) + (cap.rune or 0) or amount
end

local function DrawPriority(row, entry)
    row.icon:SetTexture("Interface\\Icons\\" .. (entry.goal and "Ability_Marksmanship" or "INV_Misc_Note_01"))
    row.name:SetText((guide and entry.number .. ". " or "") .. PriorityName(entry) .. (entry.goal and Color("ffd100", "  " .. GoalText(entry)) or ""))
    local cap = entry.cap
    if cap then
        local target = cap.target or entry.codes == "D" and Points(cap.amount) + (cap.rune or 0) or cap.amount
        row.text:SetText(string.format("Needs %d%s, you have %d", target, not cap.turn and entry.codes ~= "D" and " rating" or "", AsShown(entry, entry.you)))
        row.right:SetText(Color(entry.set >= cap.amount and GREEN or "ff6060", string.format("%d", AsShown(entry, entry.set))))
    else
        row.text:SetText(entry.goal and "Your talents already give all that counts" or entry.codes == "G" and "Slower weapons count more" or string.format("Each point counts %.0f", entry.weight))
        row.right:SetText(entry.codes ~= "G" and string.format("%d", entry.amount or 0) or "")
    end
end

local function PriorityTip(entry)
    GameTooltip:SetText(PriorityName(entry), 1, 0.82, 0)
    if not guide then
        GameTooltip:AddLine("Built-in weight for the spec. " .. (db.guide and "The guide has no list for it." or "The guide is switched off."), 1, 1, 1, true)
        return
    end
    GameTooltip:AddLine("Number " .. entry.number .. " of " .. #guide .. " in the guide's list for " .. Spec()[1] .. ", level " .. UI.Guide.Bracket(class, Level()) .. ".", 1, 1, 1, true)
    if entry.cap then GameTooltip:AddLine(entry.cap.why .. ".", 1, 1, 1, true) end
    if entry.codes == "OYB" then GameTooltip:AddLine("Up to 102.4% with the chance to be missed, then every attack is avoided or blocked. See Totals.", 1, 1, 1, true) end
    GameTooltip:AddLine("Each place counts 80% of the one before it, for the same share of an item. The number on the right is what the set has.", 0.6, 0.6, 0.6, true)
end

local function DrawStats()
    if not best then
        statText:SetText(status or "")
        return
    end
    local worth, totals, level = Worn()
    local lines = { string.format("Best set %d, yours %d: %s", best.worth / 100, worth / 100, Color("ffd100", string.format("%.0f%%", best.worth > 0 and worth / best.worth * 100 or 0))) }
    for k, cap in ipairs(best.caps) do
        local function Show(value, goal) return Color(value >= goal and GREEN or "ff6060", string.format("%d", value)) end
        if cap.all then     -- it depends on all the gear together, so it says nothing about yours
            if best.totals[k] > cap.amount then lines[#lines + 1] = string.format("%s %s, limit %s", cap.all, LimitText(cap, best.totals[k]), LimitText(cap, cap.limits[1])) end
        elseif cap.limits and math.max(best.totals[k], totals[k]) > cap.amount then
            lines[#lines + 1] = string.format("%s %s, limit %s, you %s", CAP_NAMES[best.codes[k]], LimitText(cap, best.totals[k]), LimitText(cap, cap.amount), LimitText(cap, totals[k]))
        elseif cap.amount > 0 and cap.why and best.codes[k] == "D" then
            -- As in the character window, so with the rune: the set always has it, you only if it is on your weapon.
            local goal = Points(cap.amount) + cap.rune
            lines[#lines + 1] = string.format("%s %s of %d (%d rating), you %s", CAP_NAMES.D, Show(Points(best.totals[k]) + cap.rune, goal), goal, cap.amount, Show(Points(totals[k]) + OwnRunes(), goal))
        elseif cap.behind or cap.turn and best.totals[k] >= cap.amount and totals[k] >= cap.amount then
            -- Nothing to say: its row is that of the goal before it, or both of you are there.
        elseif cap.turn then
            lines[#lines + 1] = string.format("%s %s of %d, you %s", cap.name, Show(cap.turn(best.totals[k]) + 0.001, cap.target), cap.target, Show(cap.turn(totals[k]) + 0.001, cap.target))
        elseif cap.amount > 0 and cap.why and not cap.limits then
            lines[#lines + 1] = string.format("%s %s of %d, you %s", CAP_NAMES[best.codes[k]], Show(best.totals[k], cap.amount), cap.amount, Show(totals[k], cap.amount))
        end
    end
    if Steps() then
        local sum, ready = 0, nil
        for _, entry in ipairs(SLOTS) do
            local item = best.set[entry[1]]
            sum = sum + (item and item.level * (entry[1] == 16 and not best.set[17] and 2 or 1) or 0)
        end
        for _, step in ipairs(Steps()) do
            if level >= step[2] then ready = step[1] end
        end
        lines[#lines + 1] = string.format("Item level %d, you %d", sum / 17, level)
        lines[#lines + 1] = Color("9d9d9d", ready and "Yours is usual for " .. ready or "Raids usually start at " .. Steps()[1][2])
    end
    local level80 = Level() < 80 and " of level " .. Level() or ""
    lines[#lines + 1] = Color("9d9d9d", counted.own and "Counted with your own talents" or "Counted with the usual talents" .. level80)
    statText:SetText(table.concat(lines, "\n"))
end

-- The chosen piece in full, under the slots.
local function DrawPiece()
    local item = best and best.set[slot]
    if not item then
        pieceText:SetText(best and Color("9d9d9d", slot == 18 and #best.lists[18] > 0 and "No score for these. Pick one from the list." or SlotName(slot) .. ": nothing found") or "")
        return
    end
    local lines = { SlotName(slot) .. ": " .. ItemText(item), Color("9d9d9d", UI.places[item.where]) }
    local gems, enchant = GemText(item), best.enchants[slot]
    if gems then lines[#lines + 1] = Color("60c0ff", "Gems: ") .. gems end
    if enchant then lines[#lines + 1] = Color("60c0ff", "Enchant: ") .. string.gsub(enchant.name, "^Enchant ", "") end
    pieceText:SetText(table.concat(lines, "\n"))
end

---------------------------------------------------------------------------
-- The character, wearing the set
---------------------------------------------------------------------------

local scan, dressAt, dressTries = nil, nil, 0
local itemNote          -- the line under the list

-- An item this client has never seen cannot be put on. Asking for its tooltip fetches it from the server.
local function Dress()
    dressAt = nil
    if not best then return end
    local unknown
    model:SetUnit("player")
    model:Undress()
    for _, entry in ipairs(SLOTS) do
        local item = best.set[entry[1]]
        if item and entry[1] ~= 2 and entry[1] < 19 and not (entry[1] > 10 and entry[1] < 15) then
            if GetItemInfo(item.id) then
                -- A hunter's bow and a melee weapon cannot be shown together, so the one that matters is.
                if not (entry[1] == 18 and class ~= "HUNTER" or class == "HUNTER" and (entry[1] == 16 or entry[1] == 17)) then model:TryOn("item:" .. item.id) end
            else
                unknown = true
                scan:SetOwner(UIParent, "ANCHOR_NONE")
                scan:SetHyperlink("item:" .. item.id)
            end
        end
    end
    if unknown and dressTries < 5 then
        dressTries = dressTries + 1
        dressAt = GetTime() + 1.5
    end
end

local function DrawDoll()
    for _, entry in ipairs(SLOTS) do
        local button = slotButtons[entry[1]]
        local item = best and best.set[entry[1]]
        button.item = item
        button.icon:SetTexture(item and (GetItemIcon(item.id) or UI.UNKNOWN_ICON) or button.empty)
        SetShown(button.glow, item)
        if item then
            local c = UI.QUALITY[item.quality]
            button.glow:SetVertexColor(tonumber(string.sub(c, 1, 2), 16) / 255, tonumber(string.sub(c, 3, 4), 16) / 255, tonumber(string.sub(c, 5, 6), 16) / 255)
        end
        button.itemLevel:SetText(item and item.level or "")
        SetShown(button.worn, item and Have(item.id) == "worn")
        SetShown(button.chosen, entry[1] == slot)
    end
end

local TABS = { { "items", "This slot", 84 }, { "set", "Whole set", 84 }, { "totals", "Totals", 68 }, { "extras", "Gems, enchants", 112 }, { "places", "Where to go", 94 },
    { "upgrades", "Upgrades", 84, 2 }, { "guide", "Priorities", 84, 2 } }
local everySlot = false         -- in Upgrades: the best of each slot, or all for one

local function Draw(keep)
    local spec = Spec()
    buttons.role.label:SetText("Role: " .. ROLE_NAMES[spec[3]])
    buttons.spec.label:SetText("Spec: " .. spec[1])
    buttons.level.label:SetText(chardb.level > UnitLevel("player") and "Plan for level " .. chardb.level or "Level " .. UnitLevel("player") .. " (yours)")
    local steps = Steps()
    buttons.step.label:SetText(not steps and "Leveling, without raids" or steps[Step()] and "Getting ready for: " .. steps[Step()][1] or "After every raid")
    buttons.caps.label:SetText(db.caps and "Caps first" or "Caps by value")
    buttons.world.label:SetText(db.world and "World drops: on" or "World drops: off")
    buttons.guide.label:SetText(db.guide and "Guide: on" or "Guide: off")
    buttons.size.label:SetText(Level() == 80 and SIZES[chardb.size][1] or "Any raid size")
    buttons.pieces.label:SetText(chardb.pieces == 0 and "Tier set: any" or "Tier set: " .. chardb.pieces .. " pieces")
    for _, tab in ipairs(tabs) do UI.Mark(tab, tab.view == view) end
    itemNote:SetText((UI.isOriginal and "Original level 60 and 70 items. " or "") .. "Set bonuses and damage effects are not counted.")
    DrawStats()
    DrawDoll()
    DrawPiece()
    local upgrades = view == "upgrades"
    for _, name in ipairs({ "from", "ahead", "every" }) do SetShown(buttons[name], upgrades) end
    if upgrades then
        local from, ahead = UI.Upgrades.Labels()
        buttons.from.label:SetText(from)
        buttons.ahead.label:SetText(ahead)
        buttons.every.label:SetText(everySlot and "Only this slot" or "Every slot")
        sideTitle:SetText(everySlot and "The best upgrade for every slot" or SlotName(slot) .. ", better than yours")
        sideList.empty = everySlot and UI.Upgrades.Next() and "Working..." or "Nothing better found"
        sideList.Set(everySlot and UI.Upgrades.Overview() or UI.Upgrades.List(slot), keep)
        if everySlot and UI.Upgrades.Next() then core:Show() end
        return
    end
    if not best then
        sideTitle:SetText("")
        sideList.empty = status
        sideList.Set({})
        return
    end
    sideTitle:SetText(view == "items" and SlotName(slot) .. ", best first" or view == "set" and "Every piece" or view == "totals" and "What the whole set gives" or view == "guide" and (guide and "What the guide puts first" or "Stat weights") or view == "extras" and "Gems and enchants for this set" or "Where the pieces you miss come from")
    sideList.empty = view == "items" and "Nothing for this slot" or view == "extras" and "None at this level" or "You have the whole set"
    sideList.Set(SideEntries(), keep)
end

-- Works in small steps, so the game keeps running smoothly.
local Start, shown
local function Forget()
    wipe(solved)
    if UI.Upgrades then UI.Upgrades.Forget() end
    if window:IsShown() then Start() end
end

function Start()
    local key = Key()
    best, work, shown = solved[key], nil, key
    status = "Working..."
    dressTries = 0
    if best then
        BuildWeights(false, best)
        dressAt = GetTime()
    else
        work = coroutine.create(function()
            local result = SolveAll(coroutine.yield)
            solved[key], best = result, result
            dressAt = GetTime()
        end)
        core:Show()
    end
    Draw()
end

core:Hide()
core:SetScript("OnUpdate", function(self)
    -- One slot of the upgrades in each frame, while they are on screen.
    local waiting = everySlot and view == "upgrades" and window:IsShown() and UI.Upgrades.Next()
    if waiting then
        UI.Upgrades.List(waiting)
        Draw(true)
    end
    if not work then
        if not waiting then self:Hide() end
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

-- What the drop-down lists offer: the texts, the number of the current one, and what a choice does.
local function RoleChoices()
    local texts, specs, current = {}, {}, nil
    for _, role in ipairs(ROLES) do
        for i, spec in ipairs(SPECS[class]) do
            if spec[3] == role then
                texts[#texts + 1], specs[#specs + 1] = ROLE_NAMES[role], i          -- the first spec of the role
                if role == Spec()[3] then current = #texts end
                break
            end
        end
    end
    return texts, current, function(number)
        if number ~= current then chardb.spec = specs[number] end
    end
end

local function SpecChoices()
    local texts, specs, current = {}, {}, nil
    for i, spec in ipairs(SPECS[class]) do
        if spec[3] == Spec()[3] then
            texts[#texts + 1], specs[#specs + 1] = spec[1], i
            if i == chardb.spec then current = #texts end
        end
    end
    return texts, current, function(number) chardb.spec = specs[number] end
end

local function LevelChoices()
    local mine = UnitLevel("player")
    local texts, levels, current = { "Level " .. mine .. " (yours)" }, { 0 }, 1
    for _, level in ipairs({ 60, 70, 80 }) do
        if level > mine then
            texts[#texts + 1], levels[#levels + 1] = "Plan for level " .. level, level
            if chardb.level == level then current = #texts end
        end
    end
    return texts, current, function(number) chardb.level = levels[number] end
end

local function StepChoices()
    local steps, texts = Steps(), {}
    if not steps then return { "Leveling, without raids" }, 1, function() end end
    for i, step in ipairs(steps) do texts[i] = "Getting ready for: " .. step[1] end
    texts[#texts + 1] = "After every raid"
    return texts, Step(), function(number) chardb.raid[Level()] = number end
end

local PIECES = { { "Any tier set", 0 }, { "2 pieces of a tier set", 2 }, { "4 pieces of a tier set", 4 } }
local function PieceChoices()
    local current
    for i, entry in ipairs(PIECES) do if entry[2] == chardb.pieces then current = i end end
    return PIECES, current, function(number) chardb.pieces = PIECES[number][2] end
end

local function ExtraTip(entry)
    local part = entry.gem or entry.enchant
    if entry.buckle then
        GameTooltip:SetText("Belt buckle", 1, 0.82, 0)
        GameTooltip:AddLine("Eternal Belt Buckle, from Blacksmithing. It adds a socket to any belt.", 1, 1, 1, true)
        return
    end
    if entry.gem then UI.ItemTip(part.id) elseif part.source > 0 then UI.ItemTip(part.source) else GameTooltip:SetHyperlink("spell:" .. -part.source) end
    if part.place then GameTooltip:AddLine(part.place, 1, 0.82, 0, true) end
    if part.stats ~= "" then GameTooltip:AddLine(Describe(part.stats), 1, 1, 1, true) end
    GameTooltip:AddLine("Right-click to leave it out", 0.6, 0.6, 0.6)
end

local function DrawRow(row, entry)
    if entry.priority then
        DrawPriority(row, entry)
    elseif entry.upgrade then
        local item = entry.item
        row.icon:SetTexture(GetItemIcon(item.id) or UI.UNKNOWN_ICON)
        row.name:SetText(ItemText(item))
        row.text:SetText((entry.slot and SlotName(entry.slot) .. ", " or "") .. item.level .. (tonumber(item.need) and tonumber(item.need) > UnitLevel("player") and ", needs level " .. item.need or "")
            .. (entry.partner and ", with " .. entry.partner.name or "") .. ", " .. UI.places[item.where])
        row.right:SetText(Color(GREEN, UI.Upgrades.GainText(entry)))
    elseif entry.limit then
        local limit = entry.limit
        local above, keep = entry.have > limit.amount, 1
        for i, amount in ipairs(limit.limits) do
            if entry.have > amount then keep = limit.keeps[i] end
        end
        row.icon:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
        row.name:SetText(StatName(entry.stat))
        row.text:SetText((limit.other and LimitText(limit, entry.have) .. (limit.all and " with miss, dodge, parry, " or " in a raid, ") or "") .. (above and "past the limit of " or "below the limit of ") .. LimitText(limit, limit.other and limit.limits[1] or limit.amount)
            .. (above and (keep > 0 and ": more counts " .. keep * 100 .. "%" or ": more counts nothing") or ""))
        row.right:SetText(string.format("%d", entry.amount))
    elseif entry.stat then
        local amount, cap, rating = entry.amount, entry.cap, ""
        if entry.stat == "D" then
            local rune = entry.rune or 0
            amount, cap, rating = Points(amount) + rune, cap and Points(cap) + rune, " (" .. string.format("%d", cap or amount) .. " rating)"
        end
        if entry.turn then amount, cap = entry.turn(amount) + 0.001, entry.target end
        row.icon:SetTexture("Interface\\Icons\\" .. (entry.cap and "Ability_Marksmanship" or "INV_Misc_Note_01"))
        row.name:SetText(entry.name or StatName(entry.stat))
        local word = entry.goal and "goal" or "cap"
        row.text:SetText((not cap and "" or entry.amount >= entry.cap and (entry.goal and "Goal of " or "Cap of ") .. cap .. " reached" or string.format("%d below the %s of %d", math.ceil(cap - amount), word, cap)) .. rating)
        row.right:SetText(Color(not cap and "ffffff" or entry.amount >= entry.cap and GREEN or "ff6060", string.format("%d", amount)))
    elseif entry.heading then
        row.icon:SetTexture(nil)
        row.name:SetText(Color("ffd100", entry.heading))
        row.text:SetText("You already have a top " .. TOP .. " piece for these slots")
    elseif entry.place then
        local names = {}
        for i, item in ipairs(entry.items) do names[i] = item.name end
        row.icon:SetTexture(GetItemIcon(entry.items[1].id) or UI.UNKNOWN_ICON)
        row.name:SetText(entry.place)
        row.text:SetText(table.concat(names, ", "))
        row.right:SetText(#entry.items .. (#entry.items == 1 and " piece" or " pieces"))
    elseif entry.gem then
        row.icon:SetTexture(GetItemIcon(entry.gem.id) or UI.UNKNOWN_ICON)
        row.name:SetText(Color(UI.QUALITY[entry.gem.quality], entry.gem.name))
        row.text:SetText((entry.note and entry.note .. ", " or "") .. Describe(entry.gem.stats))
        row.right:SetText(entry.count .. " x")
    elseif entry.buckle then
        row.icon:SetTexture(GetItemIcon(41611) or UI.UNKNOWN_ICON)
        row.name:SetText(Color(UI.QUALITY[2], "Belt buckle"))
        row.text:SetText("One more socket for your belt")
    elseif entry.enchant then
        local enchant = entry.enchant
        row.icon:SetTexture(enchant.source > 0 and GetItemIcon(enchant.source) or select(3, GetSpellInfo(math.abs(enchant.source))) or UI.UNKNOWN_ICON)
        row.name:SetText(Color(UI.QUALITY[enchant.quality], enchant.name))
        row.text:SetText(SlotName(entry.slot) .. ", " .. enchant.place .. (enchant.stats ~= "" and ", " .. Describe(enchant.stats) or ""))
        row.right:SetText(enchant.enchant and EnchantOf(GetInventoryItemLink("player", entry.slot)) == enchant.enchant and Color(GREEN, "done") or "")
    else
        local item = entry.item
        row.icon:SetTexture(GetItemIcon(item.id) or UI.UNKNOWN_ICON)
        row.name:SetText(ItemText(item))
        if entry.slot then
            row.text:SetText(SlotName(entry.slot) .. ", " .. UI.places[item.where])
            row.right:SetText(Mark(item.id) or Color("9d9d9d", item.level))
        else
            local change = best.worth > 0 and (entry.worth / best.worth - 1) * 100 or 0
            row.text:SetText(item.level .. (entry.partner and ", with " .. entry.partner.name or "") .. ", " .. UI.places[item.where])
            row.right:SetText(best.set[slot] and best.set[slot].id == item.id and Color("ffd100", "best") or Mark(item.id) or string.format("%+.1f%%", change))
        end
    end
end

-- One slot, drawn like those of the character window.
local function SlotButton(number, x, y)
    local names = { [1] = "HeadSlot", [2] = "NeckSlot", [3] = "ShoulderSlot", [5] = "ChestSlot", [6] = "WaistSlot", [7] = "LegsSlot", [8] = "FeetSlot", [9] = "WristSlot",
        [10] = "HandsSlot", [11] = "Finger0Slot", [12] = "Finger1Slot", [13] = "Trinket0Slot", [14] = "Trinket1Slot", [15] = "BackSlot", [16] = "MainHandSlot",
        [17] = "SecondaryHandSlot", [18] = "RangedSlot" }
    local button = CreateFrame("Button", nil, doll)
    button:SetWidth(37)
    button:SetHeight(37)
    button:SetPoint("TOPLEFT", x, y)
    button.empty = select(2, GetInventorySlotInfo(names[number]))
    button.icon = button:CreateTexture(nil, "BORDER")
    button.icon:SetAllPoints(button)
    button.glow = button:CreateTexture(nil, "OVERLAY")
    button.glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    button.glow:SetBlendMode("ADD")
    button.glow:SetWidth(68)
    button.glow:SetHeight(68)
    button.glow:SetPoint("CENTER")
    button.chosen = button:CreateTexture(nil, "OVERLAY")
    button.chosen:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    button.chosen:SetBlendMode("ADD")
    button.chosen:SetAllPoints(button)
    button.worn = button:CreateTexture(nil, "OVERLAY")
    button.worn:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    button.worn:SetWidth(16)
    button.worn:SetHeight(16)
    button.worn:SetPoint("TOPRIGHT", 3, 3)
    button.itemLevel = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    button.itemLevel:SetPoint("BOTTOMRIGHT", -1, 2)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button.slot = number
    button:SetScript("OnClick", function(self, mouse)
        if self.item and (mouse == "RightButton" or IsShiftKeyDown() or IsControlKeyDown()) then return Click(self.item, mouse) end
        PlaySound("igMainMenuOptionCheckBoxOn")
        slot = number
        if view == "upgrades" then everySlot = false elseif view ~= "set" then view = "items" end
        Draw(view == "set")
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.item then
            Tip(self.item)
            local gems, enchant = GemText(self.item), best.enchants[number]
            if gems then GameTooltip:AddLine("Gems: " .. gems, 0.4, 0.75, 1, true) end
            if enchant then GameTooltip:AddLine("Enchant: " .. string.gsub(enchant.name, "^Enchant ", ""), 0.4, 0.75, 1, true) end
        else
            GameTooltip:SetText(SlotName(number))
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    slotButtons[number] = button
end

local function CreateDoll()
    doll = CreateFrame("Frame", nil, body)
    doll:SetPoint("TOPLEFT", 12, -84)
    doll:SetWidth(336)
    doll:SetHeight(400)
    UI.Panel(body, 12, -84, 336, 400)
    for i, number in ipairs({ 1, 2, 3, 15, 5, 9 }) do SlotButton(number, 8, -8 - (i - 1) * 42) end
    for i, number in ipairs({ 10, 6, 7, 8, 11, 12, 13, 14 }) do SlotButton(number, 291, -8 - (i - 1) * 42) end
    for i, number in ipairs({ 16, 17, 18 }) do SlotButton(number, 105 + (i - 1) * 45, -354) end
    model = CreateFrame("DressUpModel", "BestInSlotModel", doll)
    model:SetPoint("TOPLEFT", 52, -8)
    model:SetWidth(232)
    model:SetHeight(228)
    -- The dressing room's own background for your race.
    local path = rawget(_G, "DressUpTexturePath") and DressUpTexturePath()
    if path then
        for i, part in ipairs({ { 0, 0, 187, 152 }, { 187, 0, 45, 152 }, { 0, 152, 187, 76 }, { 187, 152, 45, 76 } }) do
            local back = doll:CreateTexture(nil, "ARTWORK")
            back:SetTexture(path .. i)
            back:SetPoint("TOPLEFT", 52 + part[1], -8 - part[2])
            back:SetWidth(part[3])
            back:SetHeight(part[4])
            if i % 2 == 0 then back:SetTexCoord(0, 0.95, 0, 1) end
        end
    end
    -- Drag to turn, like the arrows of the character window.
    local facing, from = 0, nil
    model:EnableMouse(true)
    model:SetScript("OnMouseDown", function() from = GetCursorPosition() end)
    model:SetScript("OnMouseUp", function() from = nil end)
    model:SetScript("OnUpdate", function(self)
        if from then
            local x = GetCursorPosition()
            facing, from = facing + (x - from) / 80, x
            self:SetRotation(facing)
        end
        if dressAt and GetTime() >= dressAt then Dress() end
    end)
    scan = CreateFrame("GameTooltip", "BestInSlotScan", nil, "GameTooltipTemplate")
    statText = UI.Lines(doll, "GameFontHighlightSmall", 56, -242, 226, 106)
    pieceText = UI.Lines(body, "GameFontHighlightSmall", 16, -492, 330, 84)
end

-- "gear" or "stats".
local function ShowPage(page)
    SetShown(body, page ~= "stats")
    if UI.Stats then UI.Stats.Show(page == "stats") end
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    -- Everything about gear is on one page, and Stats.lua has the other.
    body = CreateFrame("Frame", nil, window)
    body:SetAllPoints(window)
    body:SetFrameLevel(6)
    local function Button(name, x, y, width, change)
        buttons[name] = UI.PutButton(body, "", x, y, width, function()
            change()
            options.Sync()
            Start()
        end)
    end
    local function Drop(name, x, y, width, read)
        buttons[name] = UI.Drop(UI.PutButton(body, "", x, y, width), function()
            local texts, current, pick = read()
            return texts, current, function(number)
                pick(number)
                options.Sync()
                Start()
            end
        end)
    end
    Drop("role", 12, -32, 120, RoleChoices)
    Drop("spec", 136, -32, 180, SpecChoices)
    Drop("level", 320, -32, 140, LevelChoices)
    Drop("step", 12, -56, 304, StepChoices)
    Button("caps", 464, -32, 130, function() db.caps = not db.caps end)
    Button("guide", 732, -32, 88, function() db.guide = not db.guide end)
    UI.PutButton(body, "Stats and formulas", 598, -56, 222, function() ShowPage("stats") end)
    Button("world", 598, -32, 130, function() db.world = not db.world end)
    Drop("size", 320, -56, 140, function() return SIZES, chardb.size, function(number) chardb.size = number end end)
    Drop("pieces", 464, -56, 130, PieceChoices)
    CreateDoll()
    local x, line = 360, 1
    for i, tab in ipairs(TABS) do
        if (tab[4] or 1) ~= line then x, line = 360, tab[4] end
        tabs[i] = UI.PutButton(body, tab[2], x, -84 - (line - 1) * 24, tab[3], function()
            view = tab[1]
            Draw()
        end)
        tabs[i].view = tab[1]
        x = x + tab[3] + 4
    end
    local function Choose(name, left, width, read)
        buttons[name] = UI.Drop(UI.PutButton(body, "", left, -108, width), function()
            local texts, current, pick = read()
            return texts, current, function(number)
                pick(number)
                Draw()
            end
        end)
    end
    Choose("from", 540, 146, function() return UI.Upgrades.Filters() end)
    Choose("ahead", 690, 130, function() return UI.Upgrades.Aheads() end)
    buttons.every = UI.PutButton(body, "", 722, -132, 98, function()
        everySlot = not everySlot
        Draw()
    end, 18)
    sideTitle = UI.Text(body, "GameFontNormal", 362, -136, 350)
    sideList = UI.List(body, { left = 360, top = -156, width = 458, rows = ROWS, height = 29, icon = true, pager = true, aged = true, rightWidth = 80, draw = DrawRow,
        click = function(entry, mouse)
            local part = entry.gem or entry.enchant
            if part and mouse == "RightButton" and not part.rune then
                Skip(part)
            elseif entry.upgrade and entry.slot and mouse ~= "RightButton" and not IsShiftKeyDown() and not IsControlKeyDown() then
                slot, everySlot = entry.slot, false
                Draw()
            elseif entry.item then
                Click(entry.item, mouse)
                if entry.slot and mouse ~= "RightButton" then
                    slot = entry.slot
                    DrawDoll()
                    DrawPiece()
                end
            end
        end,
        tip = function(entry)
            if entry.priority then return PriorityTip(entry) end
            if entry.stat then
                local code = entry.stat
                GameTooltip:SetText(entry.name or StatName(code), 1, 0.82, 0)
                if entry.why then GameTooltip:AddLine((entry.goal and "" or "Cap: ") .. entry.why .. ".", 1, 1, 1, true) end
                if entry.limit then
                    local limit = entry.limit
                    for i, amount in ipairs(limit.limits) do
                        GameTooltip:AddLine("Past " .. LimitText(limit, math.max(math.ceil(amount), 0)) .. " a point counts " .. (limit.keeps[i] > 0 and limit.keeps[i] * 100 .. "%." or "nothing."), 1, 1, 1, true)
                    end
                    GameTooltip:AddLine(limit.why .. ".", 1, 1, 1, true)
                end
                for _, pulse in ipairs(entry.pulses or {}) do
                    GameTooltip:AddLine(string.format("%s gives %d more while its effect lasts, %.0f%% of the time. Then all past %d from the rest is wasted.", unpack(pulse)), 1, 1, 1, true)
                end
                if code == "J" and Spec()[3] == "tank" and Steps() then
                    GameTooltip:AddLine(string.format("Armor stops at 75%% less damage. Against a raid boss that takes %d, with form, talents and raid effects. The best sets stay below that, so it is no limit in the score.", 3 * (467.5 * (Level() + 3) - 22167.5)), 1, 1, 1, true)
                end
                if entry.curve then
                    GameTooltip:AddLine(string.format("With defense%s from gear: %.1f%% before the game's diminishing returns, %.1f%% after. 100 more rating add %.1f%%.",
                        code == "O" and " and agility" or "", unpack(entry.curve)) .. (code == "O" and " In Icecrown Citadel bosses ignore 20% of all your dodge." or ""), 1, 1, 1, true)
                    GameTooltip:AddLine("No limit in the score: each point avoids less, but the more you avoid already, the more it helps.", 1, 1, 1, true)
                end
                if code == "D" then
                    GameTooltip:AddLine("As in the character window. At this level a point takes " .. string.format("%.1f", PointRating()) .. " defense rating.", 1, 1, 1, true)
                end
                local usual = guide and weights[code] or Spec()[code] or 0
                local set = chardb.weights[Spec()[1]] and chardb.weights[Spec()[1]][code]
                GameTooltip:AddLine("Weight " .. string.format("%.4g", weights[code]) .. (set and ", set with /bis weight" or weights[code] ~= usual and ", " .. usual .. " with a full level 80 build" or ""), 0.6, 0.6, 0.6, true)
                return
            end
            if entry.item then return Tip(entry.item) end
            if entry.heading then
                GameTooltip:SetText("Optional upgrades", 1, 0.82, 0)
                GameTooltip:AddLine("For these slots you wear, carry or have in the bank one of the first " .. TOP .. " pieces of \"This slot\", so these can wait.", 1, 1, 1, true)
                return
            end
            if not entry.place then return ExtraTip(entry) end
            GameTooltip:SetText(entry.place, 1, 0.82, 0, 1, true)
            for _, item in ipairs(entry.items) do GameTooltip:AddLine(ItemText(item) .. "  " .. UI.places[item.where], 1, 1, 1, true) end
        end })
    -- The heading in "Where to go" is a row too, but not one of the places to count.
    local drawList = sideList.Draw
    function sideList.Draw()
        drawList()
        if view ~= "places" or #sideList.entries == 0 then return end
        local before, shown, total = 0, 0, 0
        for i, entry in ipairs(sideList.entries) do
            if entry.place then
                total = total + 1
                if i <= sideList.offset then before = before + 1 elseif i <= sideList.offset + ROWS then shown = shown + 1 end
            end
        end
        sideList.page:SetText(string.format("%d-%d of %d", before + 1, before + shown, total))
    end
    local note = UI.Label(body, "GameFontDisableSmall", "RIGHT")
    note:SetPoint("BOTTOMRIGHT", -14, 14)
    itemNote = note
    if UI.Stats then UI.Stats.Create(window, function() ShowPage("gear") end) end
    window:SetScript("OnShow", Start)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local TOGGLES = { caps = "defense, hit and expertise caps first ", crafted = "crafted gear ", tokens = "gear for emblems and tokens ", world = "rare world drops ", ranks = "gear that needs a PvP rank ", era = "only gear of the expansion that ends at level 60 or 70 ", guide = "the guide's stat priorities ", tips = "item tooltip line " }

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")

-- Standard or original items: what you set, or what this server had last time until it answers.
local function UseItems(which)
    if not UI.Server.Use(which) then return end
    STEPS[60][5] = which and OLD_NAXXRAMAS or nil
    byID = nil
    Forget()
end

local function ChooseItems()
    local realm = GetRealmName()
    if db.items then return UseItems(db.items == "original") end
    UseItems(db.realms[realm])
    UI.Server.Ask(STATS, scan, function(original)
        if db.items then return end
        db.realms[realm] = original
        UseItems(original)
    end)
end

core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(BestInSlotDB) ~= "table" then BestInSlotDB = {} end
        if type(BestInSlotCharDB) ~= "table" then BestInSlotCharDB = {} end
        db, chardb = BestInSlotDB, BestInSlotCharDB
        for option, on in pairs({ crafted = true, tokens = true, world = false, ranks = false, era = true, caps = true, guide = true, tips = true }) do
            if db[option] == nil then db[option] = on end
        end
        for _, part in ipairs({ "raid", "skip", "weights", "hit", "group" }) do chardb[part] = chardb[part] or {} end
        db.realms = db.realms or {}
        if UI.Upgrades then UI.Upgrades.Setup(chardb) end
        chardb.level, chardb.size, chardb.pieces = chardb.level or 0, chardb.size or 1, chardb.pieces or 0
    elseif event == "PLAYER_LOGIN" then
        local _
        _, class = UnitClass("player")
        side = UnitFactionGroup("player") == "Horde" and 2 or 1
        chardb.spec = SPECS[class][chardb.spec or 0] and chardb.spec or DetectSpec()
        CreateWindow()
        options = UI.Options(ADDON, "The best whole set of gear for your class, role and level.", "/bis", db,
            { { "Use crafted gear", "crafted", "crafted" }, { "Use gear bought with emblems and tokens", "tokens", "tokens" }, { "Use rare world drops", "world", "world" },
                { "Use gear that needs a PvP rank, on servers with ranks", "ranks", "ranks" },
                { "At level 60 and 70, only gear of that expansion", "era", "era" },
                { "Reach the defense, hit and expertise caps first", "caps", "caps" }, { "Follow the stat priorities of the guide", "guide", "guide" },
                { "Add how much better it is to item tooltips", "tips", "tips" } })
        if UI.Upgrades then UI.Upgrades.HookTooltips(function() return db.tips end) end
        for _, old in ipairs({ "GearGuide", "StatSmith" }) do
            if rawget(_G, "IsAddOnLoaded") and IsAddOnLoaded(old) then Print(old .. " is part of BestInSlot now. Delete its folder, or both answer the same commands.") end
        end
        if UI.original then ChooseItems() end
        core:RegisterEvent("UNIT_INVENTORY_CHANGED")
        core:RegisterEvent("PLAYER_LEVEL_UP")
        for _, change in ipairs({ "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "CHARACTER_POINTS_CHANGED" }) do core:RegisterEvent(change) end
    elseif event == "PLAYER_LEVEL_UP" then
        Forget()
    elseif event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "CHARACTER_POINTS_CHANGED" then
        if UI.Upgrades then UI.Upgrades.Forget() end
        if window:IsShown() and Key() ~= shown then Start() end
    elseif event == "UNIT_INVENTORY_CHANGED" and name == "player" then
        if UI.Upgrades then UI.Upgrades.Forget() end
        if window:IsShown() and (best or view == "upgrades") then Draw(true) end
    end
end)

local function ListWeights()
    BuildWeights(false, best)
    local parts = {}
    for code, names in pairs(STATS) do
        if weights[code] > 0 then parts[#parts + 1] = { names[1], weights[code] } end
    end
    table.sort(parts, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1] < b[1] end)
    for i, part in ipairs(parts) do parts[i] = part[1] .. " " .. string.format("%.4g", part[2]) end
    Print(Spec()[1] .. ", with " .. (guide and "the guide's priorities" or counted.whose) .. ": " .. table.concat(parts, ", "))
end

-- Opens the window on a page, or closes it if that is the page on screen. to: a view of the gear page, or nil for the one it was on.
local function Toggle(page, to)
    local there = window:IsShown() and (page == "stats") == not body:IsShown() and (not to or view == to)
    if there then return window:Hide() end
    view = to or view
    ShowPage(page)
    if window:IsShown() then Draw() else window:Show() end
    if page == "stats" then UI.Stats.Refresh() end
end
UI.Toggle = Toggle

SLASH_BESTINSLOT1 = "/bis"
SLASH_BESTINSLOT2 = "/bestinslot"
SlashCmdList["BESTINSLOT"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    local stat, value = string.match(msg, "^weight%s+(%a+%d?)%s+(%d+%.?%d*)$")
    local talent = string.match(msg, "^hit%s+(%d+)$")
    local kind, percent = string.match(msg, "^(%a+)%s+(%d+%.?%d*)$")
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
    elseif kind == "haste" or kind == "crit" then
        chardb.group[Spec()[1]] = chardb.group[Spec()[1]] or {}
        chardb.group[Spec()[1]][kind] = math.min(tonumber(percent), 50)
        Print("counting " .. percent .. "% " .. kind .. " from your group for the " .. kind .. " limit of " .. Spec()[1] .. (Spec()[kind] and "." or ", which has none."))
        Forget()
    elseif TOGGLES[msg] then
        db[msg] = not db[msg]
        Print(TOGGLES[msg] .. (db[msg] and "on." or "off."))
        options.Sync()
        Forget()
    elseif msg == "items" or string.match(msg, "^items ") then
        local which = string.match(msg, "^items (%a+)$")
        if which == "auto" or which == "original" or which == "standard" then
            db.items = which ~= "auto" and which or nil
            ChooseItems()
        end
        Print((UI.isOriginal and "original" or "standard") .. " items, " .. (db.items and "set by you." or "as this server has them.") .. " Change it with /bis items auto, original or standard.")
    elseif msg == "weights" then
        ListWeights()
    elseif msg == "weights reset" then
        chardb.weights[Spec()[1]], chardb.hit[Spec()[1]], chardb.group[Spec()[1]] = nil, nil, nil
        Print("weights for " .. Spec()[1] .. " are back to the originals.")
        Forget()
    elseif msg == "unskip" then
        wipe(chardb.skip)
        Print("nothing is left out any more.")
        Forget()
    elseif msg == "center" then
        window.Center()
    elseif msg == "upgrades" or msg == "gear" then
        Toggle("gear", "upgrades")
    elseif msg == "stats" then
        Toggle("stats")
    elseif msg == "" then
        Toggle("gear")
    else
        Print("/bis | upgrades | stats | guide | tips | crafted | tokens | world | ranks | era | caps | items | unskip | weights | weight STAT NUMBER | hit, haste or crit PERCENT | weights reset | center")
    end
end

-- The command of GearGuide, which is the Upgrades view now. What it could do beside that, /bis can.
SLASH_BESTINSLOTGEAR1 = "/gear"
SLASH_BESTINSLOTGEAR2 = "/gearguide"
SlashCmdList["BESTINSLOTGEAR"] = function(msg)
    msg = UI.Trim(msg)
    SlashCmdList["BESTINSLOT"](msg == "" and "upgrades" or msg)
end
