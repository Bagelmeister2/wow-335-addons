-- The page "Stats and formulas": what every stat is worth to you, and the formulas behind it. It was the addon StatSmith.
--
-- Rating formulas are checked against the game's own tables when Growth.lua is written.
-- Chances to hit and be hit follow AzerothCore's combat code.

local _, UI = ...
local Stats = {}
UI.Stats = Stats
local Color, Print = UI.Color, UI.Print
local GREEN, RED, GRAY, BLUE = "40ff40", "ff6060", "9d9d9d", "60c0ff"

-- id = number of the rating, base = rating for one unit at level 60. low: below that level it stays the same.
local RATINGS = {
    { name = "Melee hit", id = 6, base = 10, cap = "melee" }, { name = "Ranged hit", id = 7, base = 10, cap = "melee" }, { name = "Spell hit", id = 8, base = 8, cap = "spell" },
    { name = "Melee crit", id = 9, base = 14 }, { name = "Ranged crit", id = 10, base = 14 }, { name = "Spell crit", id = 11, base = 14 },
    { name = "Melee haste", id = 18, base = 10, haste = true }, { name = "Ranged haste", id = 19, base = 10 }, { name = "Spell haste", id = 20, base = 10 },
    { name = "Expertise", id = 24, base = 2.5, unit = " expertise", cap = "expertise" }, { name = "Armor penetration", id = 25, base = 4.26923, cap = "armor" },
    { name = "Defense", id = 2, base = 1.5, low = 34, unit = " defense", cap = "defense" }, { name = "Dodge", id = 3, base = 13.8, low = 34, curve = "dodge" },
    { name = "Parry", id = 4, base = 13.8, low = 34, curve = "parry" }, { name = "Block", id = 5, base = 5, low = 34 },
    { name = "Resilience", id = 15, base = 28.75, low = 34 },
}
local TARGETS = { [0] = "same level", "1 level above", "2 levels above", "raid boss (+3)" }
local MELEE_MISS, SPELL_MISS = { [0] = 5, 5.5, 6, 8 }, { [0] = 4, 5, 6, 17 }
local ENEMY_DODGE, ENEMY_PARRY = { [0] = 5, 5.2, 5.4, 6.5 }, { [0] = 5, 5.2, 5.4, 14 }
-- Diminishing returns: x becomes x * cap / (x + cap * k). From the server's code, which has them for each class.
local CURVES = {
    WARRIOR = { 0.956, 88.129021, 47.003525, 0.85 }, PALADIN = { 0.956, 88.129021, 47.003525, 1 }, DEATHKNIGHT = { 0.956, 88.129021, 47.003525, 0.85 },
    HUNTER = { 0.988, 145.560408, 145.560408, 1.11 }, ROGUE = { 0.988, 145.560408, 145.560408, 2 }, SHAMAN = { 0.988, 145.560408, 145.560408, 1.6 },
    PRIEST = { 0.983, 150.37594, 0, 1 }, MAGE = { 0.983, 150.37594, 0, 1 }, WARLOCK = { 0.983, 150.37594, 0, 0.97 }, DRUID = { 0.972, 116.890707, 0, 2 },
}
local STRENGTH = { WARRIOR = 2, PALADIN = 2, DEATHKNIGHT = 2, DRUID = 2 }                       -- attack power from 1 strength, others 1
local AGILITY = { ROGUE = { 1, 1 }, HUNTER = { 1, 1 }, SHAMAN = { 1, 1 }, WARRIOR = { 0, 1 }, DRUID = { 1, 0 } }     -- melee and ranged attack power

-- Hit from talents, as tree.row.column: percent for each rank with weapons, and with spells. The 3.3.5a client has no
-- function for it. From Talent.dbc and Spell.dbc. Not here: talents for a single school (Shadow Focus, Arcane Focus).
local HIT_TALENTS = {
    WARRIOR = { ["2.5.1"] = { 1, 0 } }, PALADIN = { ["1.10.3"] = { 2, 2 } }, HUNTER = { ["2.1.2"] = { 1, 0 } }, ROGUE = { ["2.2.4"] = { 1, 1 } },
    DEATHKNIGHT = { ["2.2.4"] = { 1, 0, "one-handed" }, ["3.1.2"] = { 0, 1 } }, SHAMAN = { ["1.6.1"] = { 0, 1 }, ["2.7.1"] = { 2, 0, "dual" } },
    MAGE = { ["3.2.3"] = { 0, 1 } }, WARLOCK = { ["1.1.2"] = { 0, 1 } }, DRUID = { ["1.6.3"] = { 0, 2 } }, PRIEST = {},
}
local HEROIC_PRESENCE = 28878       -- 1% for a draenei and the party

local db, class, growth
local page, list, tabs, buttons, mathText, titleText, amountBox = nil, nil, {}, {}, nil, nil, nil
local shown, selected = "ratings", nil
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Formulas
---------------------------------------------------------------------------

local function Level() return math.max(db.level, UnitLevel("player")) end

local function Scale(level)
    if level <= 60 then return math.max(level - 8, 2) / 52, string.format("(%d - 8) / 52", level) end
    if level <= 70 then return 82 / (262 - 3 * level), string.format("82 / (262 - 3 x %d)", level) end
    return 82 / 52 * (131 / 63) ^ ((level - 70) / 10), string.format("82/52 x (131/63) ^ ((%d - 70) / 10)", level)
end

-- Rating for one percent (or one point of expertise or defense).
local function Cost(rating)
    local scale, how = Scale(math.max(Level(), rating.low or 1))
    return rating.base * scale / (rating.haste and growth[3] or 1), how
end

local function Growth(which) return growth[which][math.min(Level(), 80)] end

local function Stat(number)
    local _, value, plus, minus = UnitStat("player", number)
    return value, plus + minus
end

-- Dodge or parry before diminishing returns, from everything they count for.
local function Undiminished(kind)
    local curve = CURVES[class]
    local defense = math.floor(GetCombatRating(2) / Cost(RATINGS[12])) * 0.04
    if kind == "parry" then return GetCombatRating(4) / Cost(RATINGS[14]) + defense, curve[3], curve[1] end
    local _, bonus = Stat(2)
    return GetCombatRating(3) / Cost(RATINGS[13]) + defense + bonus * Growth(4) * 100 * curve[4] / 1.15, curve[2], curve[1]
end

local function Diminish(x, cap, k) return cap > 0 and x * cap / (x + cap * k) or 0 end

-- The rating that is needed, before talents.
local function Needed(rating)
    local cost, target = Cost(rating), db.target
    if rating.cap == "melee" then return MELEE_MISS[target] * cost, MELEE_MISS[target] .. "% so that special attacks never miss" end
    if rating.cap == "spell" then return SPELL_MISS[target] * cost, SPELL_MISS[target] .. "% so that spells never miss" end
    if rating.cap == "expertise" then return math.ceil(ENEMY_DODGE[target] * 4) * cost, math.ceil(ENEMY_DODGE[target] * 4) .. " so that it cannot dodge you" end
    if rating.cap == "armor" then return 100 * cost, "100%, more does nothing" end
    if rating.cap == "defense" then
        local points = (5 + 0.2 * target) / 0.04
        return points * cost, string.format("%d so that it cannot land critical hits on you", 5 * Level() + points)
    end
end

---------------------------------------------------------------------------
-- Pages. Each entry has a name, two texts for its row, and Math(amount) with the lines beside it.
---------------------------------------------------------------------------

local function N(value, digits)       -- without zeros at the end
    local text = string.format("%." .. (digits or 2) .. "f", value)
    if string.find(text, ".", 1, true) then text = string.gsub(string.gsub(text, "0+$", ""), "%.$", "") end
    return text
end

local function RatingPage()
    local entries = {}
    for _, rating in ipairs(RATINGS) do
        local cost, how = Cost(rating)
        local own, unit = GetCombatRating(rating.id), rating.unit or "%"
        local need, why = Needed(rating)
        entries[#entries + 1] = { name = rating.name, right = own > 0 and own .. " = " .. N(own / cost) .. unit or Color(GRAY, "none"),
            text = "1" .. unit .. " costs " .. N(cost) .. (need and "   needed: " .. math.ceil(need) or ""),
            Math = function(amount)
                local lines = { Color(BLUE, "Rating for 1" .. unit .. " at level " .. Level()), "= " .. N(rating.base, 5) .. " x " .. how .. (rating.haste and growth[3] ~= 1 and " / " .. growth[3] or ""), "= " .. N(cost, 3) }
                if rating.low and Level() < rating.low then lines[#lines + 1] = Color(GRAY, "Below level 34 this rating counts as at level 34.") end
                lines[#lines + 1] = " "
                lines[#lines + 1] = Color(BLUE, "What you have")
                lines[#lines + 1] = own .. " / " .. N(cost, 3) .. " = " .. N(own / cost) .. unit
                if rating.curve then
                    local x, cap, k = Undiminished(rating.curve)
                    if cap == 0 then
                        lines[#lines + 1] = "Your class cannot parry."
                    else
                        local now, after = Diminish(x, cap, k), Diminish(x + amount / cost, cap, k)
                        lines[#lines + 1] = " "
                        lines[#lines + 1] = Color(BLUE, "Diminishing returns")
                        lines[#lines + 1] = "real = x * c / (x + c * k), c = " .. N(cap) .. ", k = " .. k
                        lines[#lines + 1] = "x = " .. N(x) .. "% from rating, defense" .. (rating.curve == "dodge" and " and agility" or "") .. ", real = " .. N(now) .. "%"
                        lines[#lines + 1] = " "
                        lines[#lines + 1] = Color(GREEN, "+" .. amount .. " rating: +" .. N(after - now) .. "%")
                    end
                    return lines
                end
                lines[#lines + 1] = " "
                lines[#lines + 1] = Color(GREEN, "+" .. amount .. " rating: +" .. N(amount / cost) .. unit)
                if rating.cap == "expertise" then lines[#lines + 1] = "Each point of expertise takes 0.25% from dodge and parry." end
                if rating.cap == "defense" then lines[#lines + 1] = "Each point gives 0.04% miss, dodge, parry and block, and takes 0.04% from critical hits." end
                if need then
                    lines[#lines + 1] = " "
                    lines[#lines + 1] = Color(BLUE, "Against a " .. TARGETS[db.target])
                    lines[#lines + 1] = "You need " .. why .. "."
                    lines[#lines + 1] = "= " .. math.ceil(need) .. " rating, less what your talents give."
                    lines[#lines + 1] = own >= need and Color(GREEN, "You have it from rating alone.") or Color(RED, math.ceil(need - own) .. " more, without talents.")
                end
                return lines
            end }
    end
    return entries
end

local function StatPage()
    local entries = {}
    local function Add(name, value, text, lines) entries[#entries + 1] = { name = name, right = N(value, 0), text = text, Math = lines } end
    local strength, agility, stamina, intellect, spirit = Stat(1), Stat(2), Stat(3), Stat(4), Stat(5)
    local power = STRENGTH[class] or 1
    Add("Strength", strength, power .. " attack power each", function(amount)
        return { Color(BLUE, "1 strength"), power .. " attack power, " .. N(power / 14, 3) .. " damage per second", "0.5 block value, with a shield", " ",
            Color(GREEN, "+" .. amount .. " strength: +" .. amount * power .. " attack power"), "= +" .. N(amount * power / 14, 1) .. " damage per second before armor" }
    end)
    local crit, curve = Growth(4) * 100, CURVES[class]
    local melee, ranged = unpack(AGILITY[class] or { 0, 0 })
    Add("Agility", agility, N(1 / crit, 1) .. " for 1% melee crit", function(amount)
        local x, cap, k = Undiminished("dodge")
        local dodge = crit * curve[4] / 1.15
        return { Color(BLUE, "1 agility at level " .. Level()), N(crit, 4) .. "% melee and ranged crit", "2 armor",
            N(dodge, 4) .. "% dodge before diminishing returns", melee + ranged > 0 and (melee > 0 and "1 attack power" .. (ranged > 0 and ", melee and ranged" or class == "DRUID" and " in cat form" or "") or "1 ranged attack power") or "no attack power for your class", " ",
            Color(GREEN, "+" .. amount .. " agility: +" .. N(amount * crit) .. "% crit"), "+" .. N(Diminish(x + amount * dodge, cap, k) - Diminish(x, cap, k)) .. "% dodge", "+" .. amount * 2 .. " armor" }
    end)
    Add("Stamina", stamina, "10 health each", function(amount)
        return { Color(BLUE, "Health from stamina"), "The first 20 points give 1 each, the others 10.", "20 + (" .. N(stamina, 0) .. " - 20) x 10 = " .. N(20 + (stamina - 20) * 10, 0), " ", Color(GREEN, "+" .. amount .. " stamina: +" .. amount * 10 .. " health"),
            Color(GRAY, "Talents and forms can multiply this.") }
    end)
    local spellCrit, mana = Growth(5) * 100, Growth(6)
    local caster = UnitPowerType("player") == 0 or class == "DRUID"
    Add("Intellect", intellect, caster and "15 mana, " .. N(1 / spellCrit, 1) .. " for 1% spell crit" or "nothing for your class", function(amount)
        if not caster then return { "Your class has no mana, so intellect does nothing." } end
        return { Color(BLUE, "1 intellect at level " .. Level()), "15 mana", N(spellCrit, 4) .. "% spell crit", " ", Color(GREEN, "+" .. amount .. " intellect: +" .. amount * 15 .. " mana, +" .. N(amount * spellCrit) .. "% spell crit"),
            "It also makes spirit work better." }
    end)
    Add("Spirit", spirit, caster and "mana while not casting" or "health while resting", function(amount)
        if not caster then return { "Spirit only gives your class health while not fighting." } end
        local function Regen(points) return 5 * (0.001 + math.sqrt(intellect) * points * mana) end
        return { Color(BLUE, "Mana every 5 seconds, 5 seconds after a spell"), "= 5 x (0.001 + sqrt(intellect) x spirit x " .. N(mana, 6) .. ")", "= 5 x (0.001 + sqrt(" .. N(intellect, 0) .. ") x " .. N(spirit, 0) .. " x " .. N(mana, 6) .. ")", "= " .. N(Regen(spirit), 1), " ",
            Color(GREEN, "+" .. amount .. " spirit: +" .. N(Regen(spirit + amount) - Regen(spirit), 1) .. " mana every 5 seconds"), "While casting you keep only what your talents allow." }
    end)
    local base, plus, minus = UnitAttackPower("player")
    local own = base + plus + minus
    Add("Attack power", own, "14 for 1 damage per second", function(amount)
        return { Color(BLUE, "Damage per second from attack power"), "= attack power / 14", "= " .. N(own, 0) .. " / 14 = " .. N(own / 14, 1), " ", Color(GREEN, "+" .. amount .. " attack power: +" .. N(amount / 14, 1) .. " damage per second"),
            "before armor, critical hits and talents.", " ", "Many abilities use a fixed weapon speed: 1.7 for daggers, 2.4 for one-handers, 3.3 for two-handers." }
    end)
    local _, armor = UnitArmor("player")
    local attacker = Level() + db.target
    local constant = 400 + 85 * (attacker > 59 and attacker + 4.5 * (attacker - 59) or attacker)
    Add("Armor", armor, N(math.min(armor / (armor + constant) * 100, 75)) .. "% less physical damage", function(amount)
        local function Less(points) return math.min(points / (points + constant), 0.75) * 100 end
        return { Color(BLUE, "Against a level " .. attacker .. " attacker"), "K = 400 + 85 x (L + 4.5 x (L - 59)) = " .. N(constant, 0), "armor / (armor + K)", "= " .. armor .. " / (" .. armor .. " + " .. N(constant, 0) .. ") = " .. N(Less(armor)) .. "%", " ",
            Color(GREEN, "+" .. amount .. " armor: +" .. N(Less(armor + amount) - Less(armor), 3) .. "%"), Color(GRAY, "At most 75%.") }
    end)
    return entries
end

-- Hit that does not come from rating: percent with weapons, percent with spells.
local function OtherHit()
    local melee, spell = 0, 0
    for tab = 1, GetNumTalentTabs() do
        for i = 1, GetNumTalents(tab) or 0 do
            local _, _, row, column, rank = GetTalentInfo(tab, i, false, false, GetActiveTalentGroup())
            local gives = row and HIT_TALENTS[class][tab .. "." .. row .. "." .. column]
            if gives and rank > 0 then
                local counts = true
                if gives[3] == "dual" then
                    counts = OffhandHasWeapon()
                elseif gives[3] then
                    local link = GetInventoryItemLink("player", 16)
                    counts = link and select(9, GetItemInfo(link)) ~= "INVTYPE_2HWEAPON"
                end
                if counts then melee, spell = melee + gives[1] * rank, spell + gives[2] * rank end
            end
        end
    end
    local presence = GetSpellInfo(HEROIC_PRESENCE)
    if select(2, UnitRace("player")) == "Draenei" or presence and UnitBuff("player", presence) then melee, spell = melee + 1, spell + 1 end
    return melee, spell
end

-- One roll decides a white attack, so the chances push each other off the table. Special attacks roll twice.
local function AttackPage()
    local target = db.target
    local otherMelee, otherSpell = OtherHit()
    local hit = GetCombatRatingBonus(6) + otherMelee
    local dodgeCut = (GetExpertise() or 0) * 0.25
    local dual = OffhandHasWeapon() and 19 or 0
    local crit = math.max(GetCritChance() - 0.6 * target - (target == 3 and 3 or 0), 0)
    local miss, special = math.max(MELEE_MISS[target] + dual - hit, 0), math.max(MELEE_MISS[target] - hit, 0)
    local dodge, parry = math.max(ENEMY_DODGE[target] - dodgeCut, 0), db.front and math.max(ENEMY_PARRY[target] - dodgeCut, 0) or 0
    local block = db.front and 5 or 0
    local glancing = 6 + 6 * target
    local entries, left = {}, 100
    local function Row(name, chance, text, lines)
        chance = math.min(chance, left)
        left = left - chance
        entries[#entries + 1] = { name = name, right = N(chance) .. "%", text = text, Math = function() return lines end }
        return chance
    end
    local note = "Chances are for your own hits against a " .. TARGETS[target] .. ", standing " .. (db.front and "in front." or "behind.")
    Row("Auto attack: miss", miss, "less your hit of " .. N(hit) .. "%", { Color(BLUE, "Miss"), N(MELEE_MISS[target]) .. "% base" .. (dual > 0 and " + 19% with two weapons" or ""), "- " .. N(hit) .. "% hit: " .. N(hit - otherMelee) .. "% from rating, " .. N(otherMelee) .. "% from talents and race", "= " .. N(miss) .. "%", " ", note })
    Row("Auto attack: dodge", dodge, "less 0.25% for each expertise", { Color(BLUE, "Dodge"), N(ENEMY_DODGE[target]) .. "% base", "- " .. (GetExpertise() or 0) .. " expertise x 0.25% = " .. N(dodgeCut) .. "%", "= " .. N(dodge) .. "%", " ", note })
    Row("Auto attack: parry", parry, db.front and "only from the front" or "not from behind", { Color(BLUE, "Parry"), N(ENEMY_PARRY[target]) .. "% base from the front, none from behind", "- " .. N(dodgeCut) .. "% from expertise", "= " .. N(parry) .. "%", " ", note })
    Row("Auto attack: glancing", glancing, "weak hits, nothing prevents them", { Color(BLUE, "Glancing blows"), "6% + 6% for each level the enemy is above you", "= " .. glancing .. "%", "They do about 25% less damage against a raid boss.", " ", note })
    Row("Auto attack: block", block, db.front and "only from the front" or "not from behind", { Color(BLUE, "Block"), "5% from the front, none from behind.", " ", note })
    local room = left
    local real = Row("Auto attack: critical", crit, "of " .. N(crit) .. "% after level", { Color(BLUE, "Critical hits"), N(GetCritChance()) .. "% on your character", "- " .. N(0.6 * target + (target == 3 and 3 or 0)) .. "% because of its level", "= " .. N(crit) .. "%", " ",
        "Room left on the table: " .. N(room) .. "%", crit > room and Color(RED, N(crit - room) .. "% crit does nothing for auto attacks.") or Color(GREEN, N(room - crit) .. "% more crit would still count."), " ", note })
    Row("Auto attack: normal hit", left, "what is left", { Color(BLUE, "Normal hits"), "100% less everything above.", "Your auto attacks land " .. N(100 - miss - dodge - parry) .. "% of the time.", "Critical: " .. N(real) .. "%", " ", note })
    entries[#entries + 1] = { name = "Special attack: miss", right = N(special) .. "%", text = "no penalty for two weapons", Math = function() return { Color(BLUE, "Special attacks"), N(MELEE_MISS[target]) .. "% - " .. N(hit) .. "% = " .. N(special) .. "% miss", N(dodge) .. "% dodge, " .. N(parry) .. "% parry", "They cannot glance, and roll for critical hits afterwards.", " ", note } end }
    local spellHit = GetCombatRatingBonus(8) + otherSpell
    local spellMiss = math.max(SPELL_MISS[target] - spellHit, 0)
    entries[#entries + 1] = { name = "Spell: miss", right = N(spellMiss) .. "%", text = "less your spell hit of " .. N(spellHit) .. "%", Math = function() return { Color(BLUE, "Spells"), N(SPELL_MISS[target]) .. "% - " .. N(spellHit) .. "% = " .. N(spellMiss) .. "%", N(spellHit - otherSpell) .. "% from rating, " .. N(otherSpell) .. "% from talents and race", "Talents that give hit to one school only are not included.", " ", note } end }
    return entries
end

local function DefensePage()
    local target = db.target
    local base, bonus = UnitDefense("player")
    local skill = base + bonus
    local down = 0.2 * target           -- 5 skill for each level, 0.04% each
    local over = skill - 5 * UnitLevel("player")
    local rated = math.floor(GetCombatRating(2) / Cost(RATINGS[12])) * 0.04
    local miss = math.max(5 + (over * 0.04 - rated) + Diminish(rated, 16, CURVES[class][1]) - down, 0)
    local dodge, parry, block = math.max(GetDodgeChance() - down, 0), math.max(GetParryChance() - down, 0), math.max(GetBlockChance() - down, 0)
    local crit = math.max(5 + down - over * 0.04 - GetCombatRatingBonus(15), 0)
    local entries, left = {}, 100
    local function Row(name, chance, text, lines)
        chance = math.min(chance, left)
        left = left - chance
        entries[#entries + 1] = { name = name, right = N(chance) .. "%", text = text, Math = function() return lines end }
    end
    local who = "a " .. TARGETS[target]
    Row("It misses you", miss, "from defense", { Color(BLUE, "Miss"), "5% base, + 0.04% for each defense above " .. 5 * UnitLevel("player"), "- " .. N(down) .. "% against " .. who, "= " .. N(miss) .. "%", Color(GRAY, "The part from rating has diminishing returns, up to 16%.") })
    Row("You dodge", dodge, "on your character, less its level", { Color(BLUE, "Dodge"), N(GetDodgeChance()) .. "% - " .. N(down) .. "% = " .. N(dodge) .. "%" })
    Row("You parry", parry, "from the front", { Color(BLUE, "Parry"), N(GetParryChance()) .. "% - " .. N(down) .. "% = " .. N(parry) .. "%" })
    local avoided = 100 - left
    Row("You block", block, "from the front, with a shield", { Color(BLUE, "Block"), N(GetBlockChance()) .. "% - " .. N(down) .. "% = " .. N(block) .. "%", "A block takes your block value of " .. (rawget(_G, "GetShieldBlock") and GetShieldBlock() or 0) .. " off the hit." })
    Row("Critical hit on you", crit, crit <= 0 and Color(GREEN, "you are safe from them") or Color(RED, "too much for a tank"), { Color(BLUE, "Critical hits"), "5% + " .. N(down) .. "% for its level", "- " .. N(over * 0.04) .. "% from " .. over .. " defense above " .. 5 * UnitLevel("player"), "- " .. N(GetCombatRatingBonus(15)) .. "% from resilience", "= " .. N(crit) .. "%", " ",
        crit > 0 and Color(RED, math.ceil(crit / 0.04) .. " more defense, or " .. math.ceil(crit / 0.04 * Cost(RATINGS[12])) .. " rating, makes you safe.") or Color(GREEN, "It cannot land critical hits on you."), Color(GRAY, "Bears get there with a talent instead.") })
    Row("Normal hit", left, "what is left", { Color(BLUE, "Normal hits"), "You avoid " .. N(avoided) .. "% of attacks completely." })
    return entries
end

local PAGES = { { "ratings", "Ratings", RatingPage }, { "stats", "Main stats", StatPage }, { "attack", "Your attacks", AttackPage }, { "defense", "Attacks on you", DefensePage } }

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function Refresh(keep)
    if not page or not page:IsVisible() then return end
    local make
    for i, entry in ipairs(PAGES) do
        if entry[1] == shown then make = entry[3] end
        UI.Mark(tabs[i], entry[1] == shown)
    end
    local entries, name = make(), selected and selected.name
    selected = entries[1]
    for _, entry in ipairs(entries) do
        if entry.name == name then selected = entry end
    end
    buttons.level.label:SetText(db.level > UnitLevel("player") and "For level " .. db.level or "Level " .. UnitLevel("player") .. " (yours)")
    buttons.target.label:SetText("Against: " .. TARGETS[db.target])
    buttons.front.label:SetText(db.front and "From the front" or "From behind")
    UI.SetShown(buttons.front, shown == "attack")
    list.Set(entries, keep)
    local amount = math.min(tonumber(amountBox:GetText()) or 0, 99999)
    titleText:SetText(selected.name)
    mathText:SetText(table.concat(selected.Math(amount > 0 and math.floor(amount) or 10), "\n"))
end

-- window = that of the addon, back = what its button to the gear does.
function Stats.Create(window, back)
    page = CreateFrame("Frame", nil, window)
    page:SetAllPoints(window)
    page:SetFrameLevel(6)
    page:Hide()
    for i, entry in ipairs(PAGES) do
        tabs[i] = UI.PutButton(page, entry[2], 12 + (i - 1) * 112, -32, 108, function()
            shown, selected = entry[1], nil
            Refresh()
        end)
    end
    buttons.level = UI.PutButton(page, "", 470, -32, 124, function()
        local now = Level()
        db.level = now < 60 and 60 or now < 70 and 70 or now < 80 and 80 or 0
        Refresh(true)
    end)
    UI.PutButton(page, "Back to the gear", 598, -56, 222, back)
    buttons.target = UI.PutButton(page, "", 12, -56, 220, function()
        db.target = (db.target + 1) % 4
        Refresh(true)
    end)
    buttons.front = UI.PutButton(page, "", 236, -56, 108, function()
        db.front = not db.front
        Refresh(true)
    end)
    list = UI.List(page, { left = 12, top = -92, width = 390, rows = 16, height = 30, pager = true, rightWidth = 130,
        selected = function(entry) return entry == selected end,
        draw = function(row, entry)
            row.name:SetText(entry.name)
            row.right:SetText(entry.right)
            row.text:SetText(entry.text)
        end,
        click = function(entry)
            selected = entry
            Refresh(true)
        end })
    UI.Panel(page, 416, -92, 404, 480, true)
    titleText = UI.Text(page, "GameFontNormal", 428, -102, 240)
    UI.Text(page, nil, 682, -103):SetText("If I add")
    amountBox = UI.Box(page, "Amount", 736, -98, 72, function() Refresh(true) end)
    amountBox:SetText("100")
    amountBox:SetScript("OnTextChanged", function() if titleText then Refresh(true) end end)
    mathText = UI.Lines(page, "GameFontHighlightSmall", 428, -130, 384, 430)
    page:SetScript("OnShow", function() Refresh() end)
end

function Stats.Show(on)
    UI.SetShown(page, on)
    Refresh()
end
Stats.Refresh = Refresh

core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then          -- BestInSlot.lua comes later, and makes the window at this event too
        BestInSlotDB.stats = BestInSlotDB.stats or {}
        db = BestInSlotDB.stats
        db.level, db.target = db.level or 0, db.target or 3
        if db.front == nil then db.front = false end
        class = select(2, UnitClass("player"))
        growth = UI.growth[class]
        for _, other in ipairs({ "UNIT_STATS", "UNIT_INVENTORY_CHANGED", "UNIT_AURA", "COMBAT_RATING_UPDATE", "PLAYER_LEVEL_UP", "PLAYER_TALENT_UPDATE" }) do core:RegisterEvent(other) end
    elseif event == "COMBAT_RATING_UPDATE" or event == "PLAYER_TALENT_UPDATE" or event == "PLAYER_LEVEL_UP" or name == "player" then
        core.dirty = true
        core:Show()
    end
end)
core:SetScript("OnUpdate", function(self)       -- one update for many events
    if self.dirty then
        self.dirty = nil
        Refresh(true)
    end
    self:Hide()
end)

SLASH_BESTINSLOTSTATS1 = "/stats"
SLASH_BESTINSLOTSTATS2 = "/statsmith"
SlashCmdList["BESTINSLOTSTATS"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "" then
        UI.Toggle("stats")
    elseif msg == "front" then
        db.front = not db.front
        Print("showing attacks from " .. (db.front and "the front." or "behind."))
        Refresh(true)
    elseif msg == "center" then
        SlashCmdList["BESTINSLOT"]("center")
    else
        Print("/stats | front | center")
    end
end
