-- What your talents do to the caps and to the worth of each stat.
--
-- Only talents that always work and that change a stat itself are here: those that add hit, expertise or
-- armor penetration, raise a stat by a percentage, or turn one stat into another. The effects are those of
-- the spell tooltips of 3.3.5a. Left out are procs, cooldowns, weapon specialties, more damage or crit for
-- single spells, flat dodge, parry or block (a point of gear stays worth the same), and stamina for specs
-- whose weights do not count it. Haste and crit are here only for their limits, for the specs that have one.

local _, UI = ...

-- tree.row.column (counted from 1, as the game does), effects of each rank, and the ranks in the usual level 80
-- build of each spec, in the order of SPECS in BestInSlot.lua. "-" = the talent does nothing for that spec.
-- Effects, with the stats as in BestInSlot.lua:
--   H1 = 1% hit, X2 = 2 expertise, Z3 = 3% armor penetration, U2 = 2% less chance to be hit by a critical strike
--   F2 = 2% faster casts, B5 = 5% faster casts for a moment after a proc, Q1 = 1% crit, E2 = 2% hit with weapons only
--   G5 = 5% more dodge, parry or block
--   L1 = 1% haste of the kind that Swift Retribution gives, O5 = 5% of the kind of the Wrath of Air Totem
--   S+3 = 3% more strength, P+4/7/10 = that much spirit at rank 1, 2 and 3
--   I>W4 = 4% of intellect counts as spell power too
-- "0.0.0" is no talent, but what the class always gets: S>K200 = 2 attack power for each strength. Z10 of Arms is Battle Stance.
-- P>M is mana regeneration while casting: half of 0.0167 x the square root of 1200 intellect, at level 80.
-- The usual builds are the presets of the WoWSims simulator, github.com/wowsims/wotlk (MIT License). Hit and
-- expertise talents that those leave to other raid members are filled up to what the guides count.
-- Unholy has Bladed Armor, because its weight for armor can come from nothing else.
local TALENTS = {
    WARRIOR = { "0.0.0 S>K200,S>V50 1 1 1", "0.0.0 Z10 1 0 0", "1.1.2 G1 - - 5", "3.1.2 G1 - - 5", "3.2.3 G1 - - 5",
        "1.6.1 X4 1 0 0", "1.7.3 X2,S+2,T+2 2 0 0", "2.1.1 J>K0.926 3 3 3", "2.1.3 Q1 - 5 -", "2.5.1 H1 0 3 0", "2.8.4 S+4 - 5 -",
        "3.3.3 V+15 0 0 2", "3.3.4 J+2 0 0 5", "3.8.2 X2,S+2,T+3 0 0 3" },
    PALADIN = { "0.0.0 S>K200,S>V50 1 1 1", "2.2.3 G1 - 5 -", "2.7.2 G30 - 1 -", "3.1.2 G1 - 5 -",
        "1.2.2 I+2 5 0 5", "1.8.3 I>W4 5 0 0", "1.9.3 F3 5 - -", "2.1.3 S+3 0 5 5", "2.3.3 J+2 0 5 0", "2.6.1 T+2 0 2 0", "2.8.1 V+10 0 3 0",
        "2.8.3 X2,T+2 0 3 0", "3.9.3 K>W10 0 0 3" },
    HUNTER = { "0.0.0 A>R100 1 1 1",
        "2.1.2 H1 3 3 3", "2.2.1 I>R33/66/100 3 3 3", "2.6.1 A+2,I+2 0 2 0", "2.7.2 K+10,R+10 0 1 0", "3.6.1 A+3 0 0 5", "3.10.3 A+1 0 0 3" },
    ROGUE = { "0.0.0 S>K100,A>K100 1 1 1",
        "1.1.3 Q1 5 5 5", "2.2.4 H1 5 5 5", "2.6.2 X5 0 2 0", "2.9.3 K+2 0 2 0", "3.3.3 Z3 0 0 3", "3.6.3 K+2 0 0 5", "3.8.2 A+3 0 0 5" },
    PRIEST = {
        "1.3.1 P>M9.8/19.1/29 3 3 3", "1.5.2 I+3 5 0 0", "1.6.3 P+2,F2 3 0 0", "1.10.2 B5 5 - -", "2.5.2 P+5 0 1 0", "2.5.3 P>W5 0 5 0",
        "3.2.3 H1 - - 3", "3.8.3 H1 - - 3", "3.10.3 P>W4 0 0 5" },
    DEATHKNIGHT = { "0.0.0 S>K200 1 1 1 1",
        "1.2.1 J>K0.556 5 5 5 5", "1.5.3 X2,S+2,T+1 3 3 0 0", "1.6.3 K+5,S+1 2 2 0 0", "1.10.2 Z2 0 5 0 0", "2.1.3 J+2 5 0 0 0",
        "2.2.4 H1 - - 3 -", "2.4.4 S+2 2 0 2 2", "2.10.2 X1 0 0 5 0", "3.2.4 S+1 0 3 0 3", "3.10.2 X1 0 0 0 5" },
    SHAMAN = { "0.0.0 S>K100,A>K100 1 1 1", "0.0.0 O5 1 - 1",
        "1.5.4 I>M4 3 0 0", "1.6.1 H1 3 0 -", "2.1.3 I+2 5 4 2", "2.2.2 Q1 - 5 -",
        "2.5.3 I>K33/66/100 0 3 0", "2.6.1 X3,K+4/7/10 0 3 0", "2.7.1 E2 - 3 -", "2.9.1 K>W10 0 3 0", "3.8.3 I>W5 - - 3" },
    MAGE = {
        "1.1.2 H1 3 - -", "1.3.3 P+4/7/10 3 1 1", "1.5.4 I+3 5 0 0", "1.8.3 I>W3 5 0 0", "3.2.3 H1 3 3 3" },
    WARLOCK = {
        "1.1.2 H1 3 0 0", "2.3.4 P>W3 0 3 3" },
    DRUID = { "0.0.0 S>K200 1 1 1 1", "0.0.0 A>K100 - 1 - -",
        "1.2.2 Q2 2 - - -", "1.3.2 B20/20/20 3 - - -", "1.4.3 F1 3 - - 3", "1.5.1 I>W4 3 0 0 0", "1.6.1 I>M4/7/10 0 0 0 0",
        "1.6.3 H2 2 0 0 -", "1.7.3 P>W10,L1 3 - - -", "1.7.4 H1,Q1 3 0 0 -",
        "2.2.3 J+4/7/10 0 0 3 0", "2.4.4 X5 0 2 2 0", "2.6.2 I+4 0 5 5 0", "2.6.2 K+2 - 5 - -", "2.6.2 T+2 - - 5 -",
        "2.6.3 U2,S+2,A+2,T+2,I+2,P+2 0 3 3 0", "2.6.3 J+11 - - 3 -", "2.8.1 K+2 - - 3 -", "3.1.1 S+1,A+1,T+1,I+1,P+1 2 2 2 2",
        "3.1.3 I+2 5 - - -", "3.3.1 P>M9.8/19.1/29 0 0 0 3", "3.7.1 P+5 0 0 0 3", "3.9.3 P>W5 - - - 3", "3.10.3 F2 - - - 5" },
}
local ORDER = { "V", "K", "R", "S", "A", "I", "P", "T", "J" }       -- a stat comes after those it turns into
local Talents = {}
UI.Talents = Talents

-- Your talents of the active group: rank and name by "tree.row.column", and the points in each tree.
function Talents.Own()
    local ranks, names, points = {}, {}, {}
    for t = 1, 3 do
        points[t] = 0
        for i = 1, GetNumTalents(t) or 0 do
            local name, _, row, column, rank = GetTalentInfo(t, i, false, false, GetActiveTalentGroup())
            if row then
                local key = t .. "." .. row .. "." .. column
                ranks[key], names[key] = rank or 0, name
                points[t] = points[t] + (rank or 0)
            end
        end
    end
    return ranks, names, points
end

local function Amount(steps, rank)
    if rank == 0 then return 0 end
    if not string.find(steps, "/", 1, true) then return tonumber(steps) * rank end
    for step in string.gmatch(steps, "[^/]+") do
        rank = rank - 1
        if rank == 0 then return tonumber(step) end
    end
    return 0
end

-- What the talents of a spec add up to: hit (H), expertise (X), armor penetration (Z), less critical strikes taken (U)
-- and the rest of the letters above, with F multiplied as the game does,
-- the factor for each stat, and what a point of it gives of others. ranks = your own, or nil for the usual build as far
-- as the points of that level reach. from = the talents behind each.
function Talents.Sum(class, spec, level, ranks)
    local sum = { H = 0, X = 0, Z = 0, U = 0, F = 0, B = 0, Q = 0, E = 0, L = 0, O = 0, G = 0, factor = {}, gives = {}, from = {}, key = "" }
    for _, line in ipairs(TALENTS[class]) do
        local place, effects, usual = string.match(line, "^(%S+) (%S+) (.+)$")
        for _ = 2, spec do usual = string.match(usual, "^%S+ (.+)$") end
        usual = tonumber(string.match(usual, "^%S+"))
        if usual then
            local row, rank = tonumber(string.match(place, "%.(%d+)%.")), usual
            if row > 0 then
                rank = ranks and (ranks[place] or 0) or math.max(math.min(usual, level - 9 - (row - 1) * 5), 0)
            end
            sum.key = sum.key .. rank
            for stat, kind, to, steps in string.gmatch(effects, "(%u)([+>]?)(%u?)([%d./]+)") do
                local amount = Amount(steps, rank)
                if kind == "" then
                    sum[stat] = stat == "F" and sum.F + amount + sum.F * amount / 100 or sum[stat] + amount
                    if amount > 0 then
                        sum.from[stat] = sum.from[stat] or {}
                        table.insert(sum.from[stat], { place = place, rank = rank })
                    end
                elseif kind == "+" then
                    sum.factor[stat] = (sum.factor[stat] or 1) * (1 + amount / 100)
                else
                    sum.gives[stat] = sum.gives[stat] or {}
                    sum.gives[stat][to] = (sum.gives[stat][to] or 0) + amount / 100
                end
            end
        end
    end
    return sum
end

-- The weights were made for a full level 80 build, so its talents are in them. This takes them out and puts yours in:
--   plain = weight / usual factor - what the usual talents turn a point into
--   yours = your factor x (plain + what your talents turn a point into)
-- With the usual level 80 build, every weight stays as it is. Where the usual conversions alone would be worth more than
-- the weight, they count for less, so that this still holds.
function Talents.Fit(weights, usual, mine)
    local fitted = {}
    for code, weight in pairs(weights) do fitted[code] = weight end
    for _, code in ipairs(ORDER) do
        local before, now = 0, 0
        for to, share in pairs(usual.gives[code] or {}) do before = before + share * weights[to] end
        for to, share in pairs(mine.gives[code] or {}) do now = now + share * fitted[to] end
        local plain = weights[code] / (usual.factor[code] or 1)
        local part = before > plain and plain / before or 1
        fitted[code] = math.floor((mine.factor[code] or 1) * (plain + (now - before) * part) * 100 + 0.5) / 100
    end
    return fitted
end
