-- The stat priorities that the best set follows: "BiS Addon Stat Priority Lists", for level 60, 70 and 80.
--
-- Each list is in the order of the guide. A goal is written behind its stat:
--   H=8 8% hit, X=26 26 expertise (6.5%), F=242 haste rating, D=140 defense on top of the level (440, 490 and 540)
--   T=4500 stamina for that much health, J=7000 armor on the character
--   skill=308 weapon skill. This client has it as expertise: the 7 skill of Edgemaster's Handguards are 17 rating, 6.8 points
--   OY dodge and parry in one place, OYB all avoidance up to 102.4%, G weapon damage per second, slower weapons better
-- The other letters are those of STATS in BestInSlot.lua. BV is block chance and block value.
--
-- A set is chosen by a sum, so the order has to become numbers:
--   * Each place is worth 80% of the one before it, for the same share of an item. An item of the same level has 2 attack
--     power, 1.5 stamina or half a mana per 5 seconds in the place of 1 strength, so those are divided by that.
--   * Goals at the top of a list come first: until they are reached they count 3 times as much ("Caps first").
--   * Past its goal a stat counts as in the place where the list has it again, or else as one that the list leaves out.
--   * Stats that the list leaves out keep the weight they had, but at most half of the last place.
-- Weapon damage keeps its own weight, because most lists leave it out.

local _, UI = ...
local Guide = {}
UI.Guide = Guide

local STEP, FIRST, REST, WEAPON_FIRST = 0.8, 3, 0.5, 1.5
-- How much of a stat an item has in the place of 1 strength. Armor and block value are estimates.
local SHARE = { T = 1.5, K = 2, R = 2, W = 1.17, M = 0.5, J = 14, V = 1.54 }

-- In the order of SPECS in BestInSlot.lua. Death knights start at level 55, but the guide has them only at 80, so that list
-- counts for them everywhere. It has none for a Blood death knight who deals damage.
local BLOOD, FROST, UNHOLY = "D=140 H=7 T X O", "H=7 X=26 S Z C F", "H=7 S F Z C X"
local LISTS = {
    [60] = {
        WARRIOR = { "G skill=308 H=8 C S K A", "G skill=308 H=8 C S K A", "T=4500 J=7000 D=140 OY BV S A" },
        PALADIN = { "W I C M T P", "T=4500 J=7000 D=140 OY BV S A", "H=8 S A C K W T I" },
        HUNTER = { "H=8 C A KR T I P S", "H=8 C A KR T I P S", "H=8 C A KR T I P S" },
        ROGUE = { "H=8 skill=308 A S K C", "H=8 A S K C", "H=8 skill=308 A S K C" },
        PRIEST = { "W M P I C T", "W M P I C T", "H=5 W M I C P T" },
        DEATHKNIGHT = { BLOOD, false, FROST, UNHOLY },
        SHAMAN = { "H=15 W C M I", "G skill=308 H=8 C S K A M I", "M I W C P" },
        MAGE = { "H=9 C W I", "H=9 C W I", "H=9 C W I" },
        WARLOCK = { "W C H=15 I T P", "W C H=15 I T P", "W C H=15 I T P" },
        DRUID = { "H=15 C W I P T", "H=7 C F A S K", "T=5000 H=8 F C S T A K D J O", "W M I P C T" },
    },
    [70] = {
        WARRIOR = { "H=8 X=18 C Z S K F T", "H=8 X=18 C Z S K F T", "D=140 OYB T H=8 A" },
        PALADIN = { "W M C I F", "D=140 OYB T W H=8 X", "H=8 X=26 S K F Z A C" },
        HUNTER = { "H=5 Z A KR C", "H=5 Z A KR C", "A C H=5 Z KR" },
        ROGUE = { "H=7 X=26 A F C K S Z T", "H=7 X=26 A F C K S Z T", "H=7 X=26 A F C K S Z T" },
        PRIEST = { "F=242 W C P I M T", "F=242 W C P I M T", "H=15 W F C I P M T" },
        DEATHKNIGHT = { BLOOD, false, FROST, UNHOLY },
        SHAMAN = { "H=15 F W C I M T N P", "X S K H=8 F C A Z I T M P", "M F=242 W C I P" },
        MAGE = { "H=6 W F C I T P M", "H=13 W F C I T P M", "H=9 W F C I T P M" },
        WARLOCK = { "H=17 F=242 W I T P", "H=17 F=242 W C I T P", "H=17 F=242 W C I T P" },
        DRUID = { "H=15 W F C I P M T N", "H=8 A X=26 S C F K Z T", "X=26 A T H=8 S C F OYB D=140 K J", "W F=242 P M I C T" },
    },
    [80] = {
        WARRIOR = { "H=7 Z S C X F", "H=7 X=26 Z S C F", "D=140 T J H X BV O Y" },
        PALADIN = { "I F M C", "D=140 T BV X H O Y", "H=7 X=26 S A K C F Z" },
        HUNTER = { "H=8 KR A C Z F", "H=8 A Z C KR F", "H=8 A C KR Z F" },
        ROGUE = { "H=7 X=26 A S K F C Z", "H=7 X=26 A S K F C", "H=7 X=26 A S K Z F C" },
        PRIEST = { "F=325 W C I P M", "F=325 I W P C M", "H=10 W F=325 C P" },
        DEATHKNIGHT = { BLOOD, false, FROST, UNHOLY },
        SHAMAN = { "H=13 W F C I M", "H=7 X=26 K F A I W C S Z", "W F M C I" },
        MAGE = { "H=14 W F C P I T M", "H=14 W F C P I T M", "H=14 W F C P I T M" },
        WARLOCK = { "H=10 W F=325 C P I", "H=10 W F=325 P C I", "H=10 W F=325 C P I" },
        DRUID = { "H=13 W F C I P M", "S H=7 A X=26 C Z F K", "T X=26 A H=7 J S F Z D C O K", "W F=165 M I P C" },
    },
}
-- Health and agility without gear, and stamina, at level 60 (player_class_stats of AzerothCore, for a race without bonuses).
-- Bear form adds a quarter to stamina.
local BODY = { WARRIOR = { 1689, 80, 110 }, PALADIN = { 1381, 65, 100 }, DRUID = { 1483, 60, 70, 1.25 } }

function Guide.Bracket(class, level) return class == "DEATHKNIGHT" and 80 or level <= 60 and 60 or level <= 70 and 70 or 80 end

-- The places of a list: { codes = "OY", goal = 8, word = "H" }, or nil if the guide has none for the spec.
function Guide.List(class, spec, level)
    local text = LISTS[Guide.Bracket(class, level)][class][spec]
    if not text then return end
    local list = {}
    for word in string.gmatch(text, "%S+") do
        local codes, goal = string.match(word, "^(%a+)=?([%d.]*)$")
        list[#list + 1] = { word = codes, codes = codes == "skill" and "X" or codes, goal = tonumber(goal) }
    end
    return list
end

-- Weights by the list, in place of the usual ones, and what each stat with a goal is worth before and after it.
-- first = goals at the top come first.
function Guide.Weights(list, usual, first)
    local weights, goals, listed = {}, {}, {}
    local leading = true
    local rest = 100 * STEP ^ (#list - 1) * REST
    for place, entry in ipairs(list) do
        local worth = 100 * STEP ^ (place - 1)
        if not entry.goal and entry.codes ~= "G" then leading = false end
        entry.worth = worth
        for code in string.gmatch(entry.codes, "%u") do
            if code == "G" then
                weights.G, listed.G = usual.G * WEAPON_FIRST, true
            else
                local each = worth / (SHARE[code] or 1)
                if goals[code] and not listed[code] then goals[code].after = each end       -- the second time in the list
                if entry.goal and not goals[code] then
                    goals[code] = { amount = entry.goal, before = each * (leading and first and FIRST or 1), entry = entry }
                    weights[code] = each
                else
                    weights[code], listed[code] = math.max(weights[code] or 0, each), true
                end
            end
        end
    end
    for code, weight in pairs(usual) do
        local each = rest / (SHARE[code] or 1)
        if goals[code] then goals[code].after = math.min(goals[code].after or each, goals[code].before) end
        weights[code] = weights[code] or code == "G" and weight or math.min(weight, each)
    end
    return weights, goals
end

-- Stamina from gear for the health of the goal, and armor from gear for its armor. Also how to turn gear back into those.
-- factors = what talents multiply stamina and armor by. The first 20 stamina give 1 health each, the others 10.
function Guide.Body(class, code, goal, factors)
    local health, agility, stamina, form = unpack(BODY[class])
    if code == "J" then
        local factor = factors.J or 1
        return (goal - 2 * agility) / factor, function(gear) return gear * factor + 2 * agility end
    end
    local factor = (factors.T or 1) * (form or 1)
    return ((goal - health - 20) / 10 + 20) / factor - stamina, function(gear) return health + 20 + ((stamina + gear) * factor - 20) * 10 end
end

-- Weapons: how slow one is, against the speeds that the game counts attack power with, 3.3 for two hands and 2.4 for one.
-- Half of the damage of these specs is taken to be from attacks that hit for the damage of the weapon, which is more for a slow one.
local pace
function Guide.Pace(id)
    if not pace then
        pace = {}
        for group, usual in pairs({ two = 3.3, one = 2.4 }) do
            for item, seconds in string.gmatch(UI.speeds and UI.speeds[group] or "", "(%d+):([%d.]+)") do pace[tonumber(item)] = 0.5 + 0.5 * tonumber(seconds) / usual end
        end
    end
    return pace[id] or 1
end
