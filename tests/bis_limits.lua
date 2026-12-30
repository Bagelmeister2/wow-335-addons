-- BestInSlot's limits: where a point of haste or crit is worth less. The numbers of the guides, the solver against every
-- combination, sets of all specs that have a limit, and what the window says.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord", "Undress", "TryOn", "SetUnit" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
function GetNumSkillLines() return 0 end
function GetItemStats() return {} end
function GetItemCount() return 0 end
function GetSpellInfo() return "s", "", "icon" end
function GetActiveTalentGroup() return 1 end
-- Your talents, as { tree, row, column, rank }.
local mine = {}
function GetNumTalents() return #mine end
function GetTalentInfo(t, i)
    local talent = mine[i]
    if talent[1] ~= t then return "none", "icon", nil end
    return "T" .. i, "icon", talent[2], talent[3], talent[4], 5
end
function GetTalentTabInfo() return "", nil, 0 end

local data, empty = {}, { items = {}, places = {}, gems = {}, enchants = {} }
for _, f in ipairs({ "Items", "Extras" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("x", data) end
local shared
local function Boot(class, spec, level, step, from, talents, size)
    units.player.class, units.player.level, mine = class, level, talents or {}
    for i = #frames, 1, -1 do frames[i].events, frames[i].shown, frames[i] = {}, false, nil end
    UIParent.shown = true
    for i = #texts, 1, -1 do texts[i] = nil end
    BestInSlotDB, BestInSlotCharDB = nil, { spec = spec, size = size, raid = { [level] = step } }
    shared = { items = from.items, places = from.places, gems = from.gems, enchants = from.enchants }
    for _, f in ipairs({ "Style", "Window", "Talents", "Solver", "BestInSlot" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("BestInSlot", shared) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
end
-- The limits of a stat, as "154 1012".
local function Limits(code)
    local r, found = shared.SolveAll(), {}
    for k, cap in ipairs(r.caps) do if r.codes[k] == code then found[#found + 1] = cap.amount end end
    return table.concat(found, " "), r
end
local function Command(text) SlashCmdList.BESTINSLOT(text) end

-- 1. The numbers of the guides, and those worked out by hand: (1.5 / speed - 1) x 3279 at level 80.
Boot("PRIEST", 1, 80, 1, empty)
ok(Limits("F") == "154 1012", "discipline priest: 154, as Icy Veins has it with both raid effects. Without Borrowed Time 1012")
local got = {}
for i, percent in ipairs({ "0", "3", "5" }) do Command("haste " .. percent); got[i] = string.match(Limits("F"), "^%d+") end
ok(table.concat(got, " ") == "434 325 257", "/bis haste 0, 3 and 5: 434, 325 and 257, as there")
Command("weights reset")
ok(Limits("F") == "154 1012", "/bis weights reset takes it back")
Boot("DRUID", 1, 80, 1, empty)
ok(Limits("F") == "401 1137", "balance druid: 401 with Nature's Grace, as Icy Veins has it. Without it 1137")
Boot("DRUID", 4, 80, 1, empty)
ok(Limits("F") == "735", "restoration druid: 735 with Celestial Focus, as Icy Veins has it")
Boot("DRUID", 4, 80, 1, empty, { { 3, 10, 3, 5 }, { 3, 1, 1, 2 } })
ok(Limits("F") == "856", "and 856 without it, from the character's own talents")
Boot("DRUID", 4, 80, 1, empty, { { 3, 1, 1, 2 } })
ok(Limits("F") == "1269", "without Gift of the Earthmother too: 1269, as for every caster without haste talents")
for _, t in ipairs({ { "PALADIN", 1, "676" }, { "PRIEST", 2, "1269" }, { "PRIEST", 3, "1269" }, { "SHAMAN", 1, "1269" }, { "SHAMAN", 3, "1269" }, { "MAGE", 2, "1269" },
    { "MAGE", 3, "1269" }, { "WARLOCK", 1, "1269" }, { "WARLOCK", 2, "1269" }, { "WARLOCK", 3, "1269" } }) do
    Boot(t[1], t[2], 80, 1, empty)
    local found = Limits("F")
    assert(found == t[3], t[1] .. t[2] .. ": " .. found)
end
ok(true, "holy paladin 676, the other casters 1269")
Boot("SHAMAN", 1, 80, 1, empty)
Command("haste 0")
ok(Limits("F") == "1406", "a shaman always has the own totem: 1406 with /bis haste 0")
Boot("PRIEST", 1, 70, 1, empty)
ok(Limits("F") == "74 487", "level 70: the same percent, 15.8 rating each: 74 and 487")
Boot("PRIEST", 1, 75, 1, empty)
ok(string.match(Limits("F"), "^%d+") == "301", "while leveling no raid effects: 301 at level 75")
local none = 0
for class, count in pairs({ WARRIOR = 3, PALADIN = 3, HUNTER = 3, ROGUE = 3, DEATHKNIGHT = 4, SHAMAN = 3, MAGE = 3, DRUID = 4 }) do
    for spec = 1, count do
        Boot(class, spec, 80, 1, empty)
        local cast = class == "PALADIN" and spec == 1 or class == "SHAMAN" and spec ~= 2 or class == "MAGE" and spec > 1 or class == "DRUID" and (spec == 1 or spec == 4)
        local found = Limits("F")
        assert((found ~= "") == cast, class .. spec .. " " .. found)
        none = none + (cast and 0 or 1)
    end
end
ok(none == 19, none .. " specs have no haste limit: melee, hunters, tanks and arcane mages")
-- Crit, combat rogue: 17% hit for spells is 12% from gear with Precision, 315 rating, 9.6% for weapons. 27 - 9.6 - 5 = 12.4% miss.
-- 100 - 24 + 4.8 - 12.4 = 68.4%, less 2 (level) + 5 (Malice) + 10.7 (raid) = 50.7%, x 45.906 = 2328 rating or its worth in agility.
Boot("ROGUE", 2, 80, 1, empty)
ok(Limits("C") == "2328", "combat rogue: white hits crit no more often from 68.4%, 2328 crit rating beside talents and raid")
Command("crit 0")
ok(Limits("C") == "2819", "/bis crit 0: 10.7 x 45.906 = 491 more")
Boot("ROGUE", 2, 70, 1, empty)
ok(Limits("C") == "", "no crit limit below level 80")

-- 2. The solver with a stat that falls twice, a second one that counts for less, and both on every piece.
math.randomseed(11)
local Solver, same, below = shared.Solver, 0, 0
for _ = 1, 120 do
    local one = math.random(10, 30)
    local caps = { { amount = one, before = math.random(2, 5), after = 0 }, { amount = one + math.random(10, 40), before = math.random(3, 6), after = math.random(0, 2) },
        { amount = math.random(20, 60), before = math.random(4, 9), after = math.random(1, 3) } }
    local groups, id = {}, 0
    for slot = 1, 5 do
        local items = {}
        for i = 1, 6 do
            id = id + 1
            local x = math.random(0, 25)
            items[i] = { id = id, key = "k" .. id, b = math.random(0, 120), c = { x, x, math.random(0, 25) } }
        end
        groups[slot] = { slots = { slot }, items = items }
    end
    local best, state = 0, { {}, {}, {}, {}, {} }
    local function try(n)
        if n > 5 then best = math.max(best, (Solver.Worth(state, caps))) return end
        for _, item in ipairs(groups[n].items) do state[n].item = item; try(n + 1) end
    end
    try(1)
    for _, group in ipairs(groups) do group.items = Solver.Prune(group.items, caps, 1) end
    local _, worth, limit = Solver.Solve({ caps = caps, groups = groups })
    assert(limit >= best - 1e-6 and worth <= best + 1e-6)
    if worth >= best - 1e-6 then same = same + 1 else below = math.max(below, 1 - worth / best) end
end
ok(same >= 114 and below < 0.02, string.format("the solver with limits against all combinations: %d of 120 exact, the others within %.1f%%", same, below * 100))

-- The same with trinkets that give much of a capped stat for a moment: the worth is what comes of it on average.
local caps = { { amount = 100, before = 3, after = 0 }, pulse = 1 }
local function Item(b, c, pulse) return { item = { b = b, c = { c }, pulse = pulse } } end
local worth, totals, wasted = Solver.Worth({ Item(5, 70), Item(0, 15, { 60, 0.25 }) }, caps)
ok(totals[1] == 85 and worth == 5 + 3 * (0.75 * 70 + 0.25 * 100) and wasted == 7.5, "70 of 100, and 60 more for a quarter of the time: 77.5 on average, not 85")
worth = Solver.Worth({ Item(0, 60), Item(0, 15, { 60, 0.25 }), Item(0, 20, { 40, 0.5 }) }, caps)
ok(math.abs(worth - 3 * (0.375 * 60 + 0.125 * 100 + 0.375 * 100 + 0.125 * 100)) < 1e-9, "and two of them, each alone and both at once")
same, below, past = 0, 0, 0
for _ = 1, 120 do
    local caps, groups, id = { { amount = math.random(50, 90), before = math.random(3, 6), after = 0 }, { amount = math.random(20, 60), before = math.random(4, 9), after = math.random(1, 3) }, pulse = 1 }, {}, 0
    for slot = 1, 5 do
        local items = {}
        for i = 1, 6 do
            id = id + 1
            local pulse = slot > 3 and i < 4 and { math.random(30, 70), math.random(10, 40) / 100 } or nil
            items[i] = { id = id, key = "k" .. id, b = math.random(0, 90), pulse = pulse, c = { pulse and pulse[1] * pulse[2] or math.random(0, 30), math.random(0, 25) } }
        end
        groups[slot] = { slots = { slot }, items = items }
    end
    local best, state = 0, { {}, {}, {}, {}, {} }
    local function try(n)
        if n > 5 then best = math.max(best, (Solver.Worth(state, caps))) return end
        for _, item in ipairs(groups[n].items) do state[n].item = item; try(n + 1) end
    end
    try(1)
    for _, group in ipairs(groups) do group.items = Solver.Prune(group.items, caps, 1) end
    local found, worth, limit = Solver.Solve({ caps = caps, groups = groups })
    assert(limit >= best - 1e-6 and math.abs(worth - Solver.Worth(found, caps)) < 1e-6)
    if select(3, Solver.Worth(found, caps)) > 0 then past = past + 1 end
    if worth >= best - 1e-6 then same = same + 1 else below = math.max(below, 1 - worth / best) end
end
ok(same >= 114 and below < 0.02, string.format("the solver with such trinkets against all combinations: %d of 120 exact, %d of them past the cap for a moment, the others within %.1f%%", same, past, below * 100))

-- 3. Real sets: no swap of one piece is better, and the score is what the pieces come to.
local HAVE = { { "PRIEST", 1 }, { "DRUID", 1 }, { "DRUID", 4 }, { "PALADIN", 1 }, { "MAGE", 2 }, { "MAGE", 3 }, { "WARLOCK", 1 }, { "WARLOCK", 2 }, { "WARLOCK", 3 }, { "PRIEST", 3 },
    { "SHAMAN", 1 }, { "WARRIOR", 2 }, { "ROGUE", 1 }, { "ROGUE", 2 }, { "ROGUE", 3 }, { "SHAMAN", 2 } }
local sets, swaps, worst, past, haste = 0, 0, 0, 0, {}
local function Swaps(r)
    assert(math.abs(shared.Solver.Worth(r.state, r.caps) - r.worth) < 0.01)
    local fit, taken = shared.Solver.Fitter(r.prices, r.gems, r.caps), {}
    for _, item in pairs(r.set) do taken[item.choice or "none"] = true end
    for _, place in ipairs(r.state) do
        local kept, mate = place.item, place.mate and place.mate.item
        for _, item in ipairs(kept and r.lists[place.slot] or {}) do
            if not (mate and mate.key == item.key and (mate.only or item.only)) and not taken[item.choice or ""] then
                place.item = fit(item)
                if not r.meta or shared.Solver.Colors(r.state, r.gems.need) == 0 then
                    swaps, worst = swaps + 1, math.max(worst, shared.Solver.Worth(r.state, r.caps) / r.worth - 1)
                end
            end
        end
        place.item = kept
    end
end
for _, entry in ipairs(HAVE) do
    for _, step in ipairs({ 2, 6 }) do
        Boot(entry[1], entry[2], 80, step, data, nil, 4)
        local r = shared.SolveAll()
        sets = sets + 1
        haste[entry[1] .. entry[2] .. step] = 0
        for k, cap in ipairs(r.caps) do
            if cap.limits then
                if r.totals[k] > cap.amount then past = past + 1 end
                if r.codes[k] == "F" then haste[entry[1] .. entry[2] .. step] = r.totals[k] end
            end
        end
        Swaps(r)
    end
end
ok(worst < 0.003, sets .. " sets, " .. past .. " past a limit, " .. swaps .. " single swaps: the best gains " .. string.format("%.2f%%", worst * 100))
ok(haste.PRIEST12 < 250 and haste.DRUID12 < 500 and haste.DRUID42 <= 735 and haste.DRUID46 < 800, string.format("haste before Ulduar: discipline %d, balance %d, restoration druid %d, which gets %d in the end",
    haste.PRIEST12, haste.DRUID12, haste.DRUID42, haste.DRUID46))

-- 4. The window.
local function Wait() local n = 0; repeat tick(0.02); n = n + 1 until n > 5000 or not text("Working...") end
local function Total(name)
    for _, row in ipairs(rows()) do if flat(row.name.text_) == name then return row end end
end
Boot("PRIEST", 1, 80, 2, data)
Command("")
Wait()
ok(text("Haste ") and text("Haste "):find("limit 154, you 0"), "past the limit there is a line under the character: " .. string.match(text("Haste "), "Haste[^\n]*"))
click("Totals")
local row = Total("Haste")
ok(row.text.text_:find("past the limit of 154: more counts 25%", 1, true), "Totals: " .. row.text.text_)
local tip = hover(row)
ok(tip:find("Past 154 a point counts 25%.", 1, true) and tip:find("Past 1012 a point counts 10%.", 1, true) and tip:find("8.2% from raid effects", 1, true) and tip:find("6% from the usual talents", 1, true), "and why: " .. tip)
Boot("ROGUE", 2, 80, 2, data)
Command("")
Wait()
click("Totals")
row = Total("Crit")
ok(not text(", limit ") and row.text.text_:find("^[%d.]+%% in a raid, below the limit of 68.4%%$"), "below it there is no line, and Totals has: " .. row.text.text_)
-- Dodge of a protection warrior: the game's own formula, StatSystem.cpp in AzerothCore.
Boot("WARRIOR", 3, 80, 2, data)
Command("")
Wait()
click("Totals")
tip = hover(Total("Dodge"))
local before, after = string.match(tip, "gear: ([%d.]+)%% before the game's diminishing returns, ([%d.]+)%% after")
before, after = tonumber(before), tonumber(after)
ok(before and math.abs(before * 88.129021 / (before + 0.956 * 88.129021) - after) < 0.1, "a tank sees what dodge comes to: " .. tip)

-- 5. Defense as in the character window, with the points of a death knight's rune: 400 + 115 from 566 rating + 25 = 540.
local link, weapon = GetInventoryItemLink, nil
function GetItemGem() end
function GetInventoryItemLink(unit, number) return number == 16 and weapon and "|cffffffff|Hitem:49623:" .. weapon .. ":0:0|h[x]|h|r" or link(unit, number) end
local function Line() return flat(string.match(text("Defense "), "Defense [^\n]*")) end
Boot("DEATHKNIGHT", 1, 80, 2, data)
Command("")
Wait()
ok(tonumber(string.match(Line(), "%d+")) >= 540 and Line():find("of 540 (566 rating), you 400", 1, true), "a death knight tank, no rune on the weapon: " .. Line())
for enchant, points in pairs({ [3847] = 425, [3883] = 413, [3368] = 400 }) do
    weapon = enchant
    fire("UNIT_INVENTORY_CHANGED", "player")
    assert(Line():find("of 540 (566 rating), you " .. points, 1, true), enchant .. ": " .. Line())
end
ok(true, "425 with the Rune of the Stoneskin Gargoyle, 413 with the Nerubian Carapace, 400 with the Fallen Crusader")
weapon = nil
click("Totals")
row = Total("Defense")
ok(tonumber(flat(row.right.text_)) >= 540 and flat(row.text.text_) == "Cap of 540 reached (566 rating)", "Totals: " .. flat(row.right.text_) .. ", " .. flat(row.text.text_))
ok(hover(row):find("25 of them come from the Rune of the Stoneskin Gargoyle", 1, true), "and why: " .. hover(row))
-- A bear's talent takes from the boss's crit chance and adds no defense, so there the cap itself is lower: 540 - 50 x rank.
for rank, cap in ipairs({ "of 490 (443 rating)", "of 440 (197 rating)" }) do
    Boot("DRUID", 3, 80, 2, data, { { 2, 6, 3, rank }, { 2, 1, 1, 5 } })
    Command("")
    Wait()
    assert(Line():find(cap, 1, true), rank .. ": " .. Line())
end
ok(true, "a bear with 1 or 2 ranks of Survival of the Fittest: 490 and 440")

-- 6. Armor penetration while a trinket's effect lasts. Shown with Mjolnir Runestone: 665 more for 18% of the time.
local function Caps(code, talents)
    local r, found = shared.SolveAll(), {}
    for k, cap in ipairs(r.caps) do if r.codes[k] == code then found[#found + 1] = cap.amount .. ":" .. cap.before .. ":" .. cap.after end end
    return table.concat(found, " "), r
end
for level, cap in pairs({ [60] = 385, [70] = 606, [80] = 1260 }) do
    Boot("WARRIOR", 1, level, 1, empty)
    assert(string.match(Caps("Z"), "^%d+") == tostring(cap), level .. ": " .. Caps("Z"))
end
Boot("WARRIOR", 2, 80, 1, empty)
ok(string.match(Caps("Z"), "^%d+") == "1400", "armor penetration of Arms, less 10% from Battle Stance: 385, 606 and 1260 at level 60, 70 and 80. Fury 1400")
local function ArmorPen(weight)
    Boot("DEATHKNIGHT", 2, 80, 3, data, nil, 4)
    BestInSlotCharDB.weights = { ["Blood (damage)"] = { Z = weight } }
    local _, r = Caps("Z")
    local always, best = 0, 0
    for k, code in ipairs(r.codes) do if code == "Z" then always = r.totals[k] end end
    for _, item in pairs(r.set) do if item.pulse then always, best = always - item.pulse[1] * item.pulse[2], best + item.pulse[1] end end
    return always, best, r
end
local always, more, r = ArmorPen(100)
ok(always + more <= 1260 and r.wasted == 0 and more == 665, string.format("a Blood death knight before Trial of the Crusader: %d and %d more with the trinket, of 1260", always, more))
local found = {}
swaps, worst = 0, 0
for i, weight in ipairs({ 150, 250, 400 }) do
    always, more, r = ArmorPen(weight)
    assert(more == 0 or r.wasted > 0)
    Swaps(r)
    found[i] = string.format("%d + %d", always, more)
end
ok(worst < 0.003 and found[1] == "990 + 0" and found[3] == "1088 + 612", string.format("with more weight on it: %s. The best of %d single swaps gains %.2f%%", table.concat(found, ", "), swaps, worst * 100))

-- 7. Expertise of tanks: half its weight from 26 on, nothing from 56 on. While leveling both are at 20.
for _, t in ipairs({ { "WARRIOR", 3, 80, "164:13.3:0 410:9.5:0" }, { "PALADIN", 2, 77, "93:70.8:0" }, { "PALADIN", 2, 70, "79:41.3:0 198:29.5:0" }, { "WARRIOR", 2, 80, "214:120:0" } }) do
    Boot(t[1], t[2], t[3], 1, empty)
    assert(Caps("X") == t[4], t[1] .. t[2] .. ": " .. Caps("X"))
end
ok(true, "tanks with 6 from talents: 164 rating for dodge and 410 for parry at level 80, 79 and 198 at 70, while leveling only one stop")

-- 8. A paladin tank: misses, dodge, parry and block together, worked out by hand from the ratings of the set.
local function Table(step, size)
    Boot("PALADIN", 2, 80, step, data, nil, size)
    Command("")
    Wait()
    click("Totals")
    local sums = select(2, Caps("B")).sums
    local skill = sums.D / 4.9185 * 0.04
    local dodge = sums.O / 45.25 + skill + (sums.A + 207) * 1.1 / 59.9
    local parry = sums.Y / 45.25 + skill
    local all = 5 + 16 * skill / (skill + 0.956 * 16) + 10 + 88.129 * dodge / (dodge + 0.956 * 88.129) + 10 + 47.004 * parry / (parry + 0.956 * 47.004) + 5 + skill + 30 + (sums.B or 0) / 16.395
    return all, tonumber(string.match(Total("Block").text.text_, "^[%d.]+")), Total("Block")
end
local all, shown, row = Table(6, 4)
ok(math.abs(all - shown) < 0.3 and all > 102.4 and row.text.text_:find("past the limit of 102.4%: more counts nothing", 1, true) and text("Avoid or block "), string.format("a paladin tank with everything: %.1f%% by hand, and Totals has %s", all, flat(row.text.text_)))
ok(hover(row):find("40% from the usual talents", 1, true) and hover(row):find("Past 102.4% a point counts nothing.", 1, true), "and why: " .. hover(row))
all, shown, row = Table(4, 4)
ok(math.abs(all - 20 - shown) < 0.3 and row.text.text_:find("below the limit", 1, true) and hover(row):find("less 20% dodge in Icecrown Citadel", 1, true) and not text("Avoid or block "), string.format("before Icecrown Citadel its bosses take 20%% dodge: %.1f%%", shown))
ok(hover(Total("Armor")):find("that takes 49905", 1, true), "armor: " .. hover(Total("Armor")))
Boot("DEATHKNIGHT", 2, 80, 3, data, nil, 4)
Command("")
Wait()
click("Totals")
tip = hover(Total("Armor penetration"))
ok(tip:find("Mjolnir Runestone gives 665 more while its effect lasts, 18% of the time. Then all past 595", 1, true), "armor penetration: " .. tip)
print("ALL PASS")
