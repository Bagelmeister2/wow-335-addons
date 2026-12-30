-- BestInSlot with the character's own talents: hit, expertise, armor penetration and defense targets, and the worth of
-- each stat. The builds are the presets of the WoWSims simulator for level 80, cut to the points of level 60 and 70 by
-- filling the main tree from the top. TABLE=1 prints the targets and weights of every spec.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord" }) do MM[m] = function() end end
function MM:Undress() end
function MM:TryOn() end
function MM:SetUnit() end
function GetInventorySlotInfo() return 1, "x" end
function GetNumSkillLines() return 0 end
function GetItemStats() return {} end
function GetItemCount() return 0 end
function GetSpellInfo() return "s", "", "icon" end

-- The game's talents, from TalentPlanner's trees: spells and ranks of each place.
local planner = {}
assert(loadfile(root .. "/TalentPlanner/Trees.lua"))("x", planner)
local trees = {}
for class, list in pairs(planner.trees) do
    trees[class] = {}
    for t, tree in ipairs(list) do
        trees[class][t] = {}
        for row, column, spells in string.gmatch(tree[3], "(%d+):(%d+):([%d/]+):%d*:%d*") do
            local ranks = select(2, string.gsub(spells, "%d+", ""))
            table.insert(trees[class][t], { row = row + 1, column = column + 1, first = tonumber(string.match(spells, "^%d+")), most = ranks })
        end
    end
end

local group, builds = 1, { {}, {} }         -- your ranks by group, tree and number
function GetActiveTalentGroup() return group end
function GetNumTalents(t) return #trees[units.player.class][t] end
function GetTalentInfo(t, i, inspect, pet, which)
    assert(not inspect and not pet and which == group)
    local talent = trees[units.player.class][t][i]
    return "T" .. talent.first, "icon", talent.row, talent.column, builds[group][t] and builds[group][t][i] or 0, talent.most
end
function GetTalentTabInfo(t)
    local sum = 0
    for _, rank in pairs(builds[group][t] or {}) do sum = sum + rank end
    return "", nil, sum
end

-- "2-05-3" as ranks; with points, only so many: the biggest tree first, from the top.
local function Build(code, points)
    local build, main = { {}, {}, {} }, 1
    local sums = { 0, 0, 0 }
    local t = 1
    for part in string.gmatch(code .. "-", "([^%-]*)%-") do
        for i = 1, #part do
            build[t][i] = tonumber(string.sub(part, i, i))
            sums[t] = sums[t] + build[t][i]
        end
        if sums[t] > sums[main] then main = t end
        t = t + 1
    end
    for _, tree in ipairs({ main, main % 3 + 1, (main + 1) % 3 + 1 }) do
        for i, rank in ipairs(build[tree]) do
            build[tree][i] = math.min(rank, points or 71)
            points = (points or 71) - build[tree][i]
        end
    end
    return build
end

local shared
local function Boot(class, spec, level, code, saved)
    units.player.class, units.player.level = class, level
    group, builds = 1, { code and Build(code, level - 9) or {}, {} }
    for i = #frames, 1, -1 do frames[i].events, frames[i].shown, frames[i] = {}, false, nil end
    UIParent.shown = true
    for i = #texts, 1, -1 do texts[i] = nil end
    saved = saved or {}
    saved.spec = spec
    BestInSlotDB, BestInSlotCharDB = nil, saved
    shared = { items = {}, places = {}, gems = {}, enchants = {} }          -- the targets do not need the items
    for _, f in ipairs({ "Style", "Window", "Talents", "Solver", "BestInSlot" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("BestInSlot", shared) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
end
local function Targets()
    local r, found = shared.SolveAll(), {}
    for i, code in ipairs(r.codes) do found[code] = found[code] or r.caps[i].amount end
    return found
end
local function Weights()
    chat = {}
    SlashCmdList.BESTINSLOT("weights")
    local line, found = flat(chat[#chat]), {}
    for name, value in string.gmatch(string.match(line, ": (.+)$"), "(%a+%d?) ([%d.]+)") do found[name] = tonumber(value) end
    return found, line
end

-- 1. The places in Talents.lua are the talents they are meant to be.
local MEANT = {
    WARRIOR = { ["1.1.2"] = 16462, ["3.1.2"] = 12298, ["3.2.3"] = 12297, ["1.6.1"] = 20504, ["1.7.3"] = 46865, ["2.1.1"] = 61216, ["2.1.3"] = 12320, ["2.5.1"] = 29590, ["2.8.4"] = 29759, ["3.3.3"] = 29598, ["3.3.4"] = 12299, ["3.8.2"] = 29140 },
    PALADIN = { ["2.2.3"] = 20096, ["2.7.2"] = 20925, ["3.1.2"] = 20060, ["1.2.2"] = 20257, ["1.8.3"] = 31837, ["1.9.3"] = 53671, ["2.1.3"] = 20262, ["2.3.3"] = 20143, ["2.6.1"] = 31848, ["2.8.1"] = 20127, ["2.8.3"] = 31858, ["3.9.3"] = 53501 },
    HUNTER = { ["2.1.2"] = 53620, ["2.2.1"] = 34482, ["2.6.1"] = 34475, ["2.7.2"] = 19506, ["3.6.1"] = 19168, ["3.10.3"] = 53290 },
    ROGUE = { ["1.1.3"] = 14138, ["2.2.4"] = 13705, ["2.6.2"] = 30919, ["2.9.3"] = 51682, ["3.3.3"] = 14171, ["3.6.3"] = 30902, ["3.8.2"] = 31216 },
    PRIEST = { ["1.3.1"] = 14521, ["1.5.2"] = 18551, ["1.6.3"] = 34908, ["1.10.2"] = 52795, ["2.5.2"] = 20711, ["2.5.3"] = 14901, ["3.2.3"] = 15260, ["3.8.3"] = 33191, ["3.10.3"] = 47573 },
    DEATHKNIGHT = { ["1.2.1"] = 48978, ["1.5.3"] = 49006, ["1.6.3"] = 53137, ["1.10.2"] = 61154, ["2.1.3"] = 49042, ["2.2.4"] = 49226, ["2.4.4"] = 49137, ["2.10.2"] = 49202, ["3.2.4"] = 48965, ["3.10.2"] = 50117 },
    SHAMAN = { ["1.5.4"] = 30664, ["1.6.1"] = 30672, ["2.1.3"] = 17485, ["2.2.2"] = 16255, ["2.7.1"] = 30816, ["2.5.3"] = 51883, ["2.6.1"] = 30802, ["2.9.1"] = 30812, ["3.8.3"] = 30867 },
    MAGE = { ["1.1.2"] = 11222, ["1.3.3"] = 44397, ["1.5.4"] = 11232, ["1.8.3"] = 31584, ["3.2.3"] = 29438 },
    WARLOCK = { ["1.1.2"] = 18174, ["2.3.4"] = 30143 },
    DRUID = { ["1.2.2"] = 35363, ["1.3.2"] = 16880, ["1.4.3"] = 16850, ["1.5.1"] = 33589, ["1.6.1"] = 33597, ["1.6.3"] = 33592, ["1.7.3"] = 48384, ["1.7.4"] = 33600, ["2.2.3"] = 16929, ["2.4.4"] = 48409, ["2.6.2"] = 17003,
        ["2.6.3"] = 33853, ["2.8.1"] = 57873, ["3.1.1"] = 17050, ["3.1.3"] = 17056, ["3.3.1"] = 17106, ["3.7.1"] = 34151, ["3.9.3"] = 48535, ["3.10.3"] = 51179 },
}
local lines, seen = 0, {}
for line in io.lines(root .. "/BestInSlot/Talents.lua") do
    local class = string.match(line, "^    (%u+) = {")
    seen.class = class or seen.class
    for t, row, column, ranks in string.gmatch(line, '"([123])%.(%d+)%.(%d) %S+ ([%d %-]+)"') do
        local place, found = t .. "." .. row .. "." .. column, nil
        for _, talent in ipairs(trees[seen.class][tonumber(t)]) do
            if talent.row == tonumber(row) and talent.column == tonumber(column) then found = talent end
        end
        assert(found and found.first == MEANT[seen.class][place], seen.class .. " " .. place .. " is " .. (found and found.first or "nothing"))
        for rank in string.gmatch(ranks, "%d+") do assert(tonumber(rank) <= found.most, place) end
        seen[seen.class .. place] = true
        lines = lines + 1
    end
end
for class, places in pairs(MEANT) do for place in pairs(places) do assert(seen[class .. place], class .. place) end end
ok(lines > 60, "each of the " .. lines .. " entries stands at the row and column of its talent, with ranks that exist")

-- 2. The usual build at level 80 leaves every weight as it is.
Boot("WARRIOR", 1, 80)
local SPECS = { { "WARRIOR", 3 }, { "PALADIN", 3 }, { "HUNTER", 3 }, { "ROGUE", 3 }, { "PRIEST", 3 }, { "DEATHKNIGHT", 4 }, { "SHAMAN", 3 }, { "MAGE", 3 }, { "WARLOCK", 3 }, { "DRUID", 4 } }
math.randomseed(3)
local tries, specs = 0, 0
for _, entry in ipairs(SPECS) do
    for spec = 1, entry[2] do
        specs = specs + 1
        local usual = shared.Talents.Sum(entry[1], spec, 80)
        for _ = 1, 20 do
            local weights = {}
            for code in string.gmatch("SATIPHCFXKRWNZMDOYBVLJG", "%u") do weights[code] = math.random() < 0.3 and 0 or math.random(1, 100) end
            for code, weight in pairs(shared.Talents.Fit(weights, usual, usual)) do assert(weight == weights[code], entry[1] .. spec .. code) end
            for _, weight in pairs(shared.Talents.Fit(weights, usual, shared.Talents.Sum(entry[1], spec, 60, {}))) do assert(weight >= 0 and weight == weight) end
            tries = tries + 1
        end
    end
end
ok(true, "the usual level 80 talents change no weight, and no talents at all never make one negative: " .. specs .. " specs, " .. tries .. " sets of weights")

-- 3. Real builds at 60, 70 and 80: the targets worked out by hand, percent times rating.
local PRESETS = {
    { "WARRIOR", 1, "3022032023335100102012213231251-305-2033" }, { "WARRIOR", 2, "32002301233-305053000520310053120500351" }, { "WARRIOR", 3, "2500030023-302-053351225000012521030113321" },
    { "PALADIN", 1, "50350151020013053100515221-50023131203" }, { "PALADIN", 2, "-05005135200132311333312321-511302012003" }, { "PALADIN", 3, "050501-05-05232051203331302133231331" },
    { "HUNTER", 1, "51200201505112243120531251-025305101" }, { "HUNTER", 2, "502-025335101030013233135031051-5000032" }, { "HUNTER", 3, "-005305101-5000032500033330531135301331" },
    { "ROGUE", 1, "005303104352100520103331051-005005003-502" }, { "ROGUE", 2, "00532010414-0252051000035015223100501251" }, { "ROGUE", 3, "30532010114--5022012030321121350115031151" },
    { "PRIEST", 1, "0503203130300512301313231251-2351010303" }, { "PRIEST", 2, "05032031103-234051032002152530004311051" }, { "PRIEST", 3, "05032031--325023051223010323151301351" },
    { "DEATHKNIGHT", 1, "005512153330030320102013-3050505000023-005" }, { "DEATHKNIGHT", 2, "2305120530003303231023001351--2302003050032" },
    { "DEATHKNIGHT", 3, "23050005-32005350352203012300033101351" }, { "DEATHKNIGHT", 4, "-320050500002-2302003350032052000150013133151" },
    { "SHAMAN", 1, "0533001523213351322301351-005050031" }, { "SHAMAN", 2, "053030152-30405003105021333031131031051" }, { "SHAMAN", 3, "-30205033-05005331335010501122331251" },
    { "MAGE", 1, "23000513310033015032310250532-03-023303001" }, { "MAGE", 2, "23000503110003-0055030012303331053120301351" }, { "MAGE", 3, "23000503110003--0533030310233100030152231351" },
    { "WARLOCK", 1, "2350002030023510253500331151--550000051" }, { "WARLOCK", 2, "-203203301035012530135201351-550000052" }, { "WARLOCK", 3, "-03310030003-05203205210331051335230351" },
    { "DRUID", 1, "5032003115331303213305311231--205003012" }, { "DRUID", 2, "-543202132322010053120030310511-203503012" }, { "DRUID", 3, "-503232132322010353120300313511-20350001" },
    { "DRUID", 4, "05320031103--230023312131502331050313051" },
}
local function Preset(class, spec)
    for _, preset in ipairs(PRESETS) do
        if preset[1] == class and preset[2] == spec then return preset[3] end
    end
end
if os.getenv("TABLE") then
    for _, preset in ipairs(PRESETS) do
        for _, level in ipairs({ 60, 70, 80 }) do
            Boot(preset[1], preset[2], level, preset[3])
            local parts, targets = {}, Targets()
            for _, code in ipairs({ "H", "X", "Z", "D" }) do if targets[code] then parts[#parts + 1] = code .. targets[code] end end
            print("#", preset[1], preset[2], level, table.concat(parts, " "), (string.gsub(select(2, Weights()), "^.-BestInSlot:%s*", "")))
        end
    end
end
local PER = { [60] = 1, [70] = 82 / 52, [80] = 82 / 52 * 131 / 63 }
local function Rating(level, amount, each) return math.ceil(amount * each * PER[level] - 1e-9) end
local HAND = {      -- class, spec, level, percent of hit still needed and its rating, points of expertise
    { "WARRIOR", 1, 60, 8, 10 }, { "WARRIOR", 1, 80, 8, 10, 26 - 4 - 4 }, { "WARRIOR", 2, 60, 5, 10 }, { "WARRIOR", 2, 80, 5, 10, 26 }, { "WARRIOR", 3, 80, 8, 10, 26 - 6 },
    { "HUNTER", 3, 60, 8, 10 }, { "HUNTER", 1, 60, 8, 10 }, { "HUNTER", 1, 80, 6, 10 }, { "HUNTER", 2, 60, 6, 10 },
    { "ROGUE", 1, 60, 17, 8 }, { "ROGUE", 1, 80, 12, 8, 26 }, { "ROGUE", 2, 60, 12, 8 }, { "ROGUE", 2, 80, 12, 8, 26 - 10 }, { "ROGUE", 3, 80, 17, 8, 26 },
    { "PRIEST", 3, 60, 11, 8 }, { "PRIEST", 3, 80, 11, 8 }, { "DEATHKNIGHT", 3, 60, 5, 10 }, { "DEATHKNIGHT", 3, 80, 5, 10, 26 - 5 }, { "DEATHKNIGHT", 4, 80, 8, 10, 26 - 5 },
    { "SHAMAN", 1, 60, 14, 8 }, { "SHAMAN", 2, 60, 17, 8 }, { "SHAMAN", 2, 80, 17, 8, 26 - 9 },
    { "MAGE", 1, 60, 14, 8 }, { "MAGE", 1, 80, 11, 8 }, { "MAGE", 2, 60, 17, 8 }, { "MAGE", 2, 80, 17, 8 }, { "MAGE", 3, 60, 14, 8 }, { "MAGE", 3, 80, 14, 8 },
    { "WARLOCK", 1, 60, 14, 8 }, { "WARLOCK", 2, 80, 17, 8 }, { "DRUID", 1, 60, 10, 8 }, { "DRUID", 2, 80, 8, 10, 26 - 10 },
}
for _, t in ipairs(HAND) do
    Boot(t[1], t[2], t[3], Preset(t[1], t[2]))
    local targets, what = Targets(), t[1] .. " " .. t[2] .. " at " .. t[3]
    assert(targets.H == Rating(t[3], t[4], t[5]), what .. ": hit " .. tostring(targets.H) .. ", not " .. Rating(t[3], t[4], t[5]))
    assert(targets.X == (t[6] and Rating(t[3], t[6], 2.5)), what .. ": expertise " .. tostring(targets.X))
end
ok(true, "hit and expertise targets of " .. #HAND .. " real builds are those worked out by hand")
Boot("ROGUE", 3, 80, Preset("ROGUE", 3))
ok(Targets().Z == math.ceil(91 * 4.26923 * PER[80]), "Serrated Blades: 91% armor penetration is enough")

local function Near(a, b) return math.abs(a - b) < 0.006 end
Boot("PALADIN", 3, 60, Preset("PALADIN", 3))
local w = Weights()
ok(Near(w.strength, 80 / 1.15) and w.crit == 40 and w.attackpower == 34, "level 60 retribution without Divine Strength: strength " .. w.strength .. " instead of 80, crit as before")
Boot("PALADIN", 3, 80, Preset("PALADIN", 3))
ok(Weights().strength == 80, "with it at level 80: 80")
Boot("HUNTER", 3, 60, Preset("HUNTER", 3))
w = Weights()
ok(Near(w.intellect, 35 - 29) and Near(w.agility, 1.15 * (76 / 1.15 / 1.03)), "level 60 survival hunter without Careful Aim and Hunting Party: intellect " .. w.intellect .. " instead of 35, agility " .. w.agility .. " instead of 76")
Boot("PRIEST", 3, 80, "--325023051223010323151301351")
w = Weights()
ok(w.spirit == 16 and w.intellect == 16, "a shadow priest with Twisted Faith: spirit as before")
Boot("PRIEST", 3, 80, "--3250230512230103231513010")
ok(Near(Weights().spirit, 16 - 0.2 * 76), "and without it: " .. Weights().spirit)
Boot("ROGUE", 3, 80, "30532010114--502201203032112130011503015")
w = Weights()
ok(Near(w.attackpower, 50 / 1.1 * 1.0) and w.agility < 100, "a rogue without Deadliness: attack power " .. w.attackpower .. ", and agility " .. w.agility .. " with it")

-- 4. Bears: every rank of Survival of the Fittest takes 50 points off the 140.
local need = {}
for rank = 0, 3 do
    Boot("DRUID", 3, 60, "-5032321323220103" .. "0" .. "0")
    for i, talent in ipairs(trees.DRUID[2]) do if talent.first == 33853 then builds[1][2][i] = rank end end
    need[rank] = Targets().D or 0
end
ok(need[0] == 210 and need[1] == 135 and need[2] == 60 and need[3] == 0, "bears need 210, 135, 60 and no defense rating at level 60 with 0 to 3 ranks of Survival of the Fittest")
Boot("DEATHKNIGHT", 1, 80, Preset("DEATHKNIGHT", 1))
ok(Targets().D == math.ceil((140 - 25) * 1.5 * PER[80]), "the gargoyle rune still counts for a death knight tank")

-- 5. When your own talents can't tell.
Boot("HUNTER", 3, 60)
ok(Targets().H == 50 and select(2, Weights()):find("usual talents"), "no points spent: the usual talents")
Boot("HUNTER", 3, 60, Preset("HUNTER", 3), { level = 80 })
ok(Targets().H == Rating(80, 5, 10), "planning for another level: the usual talents")
Boot("HUNTER", 1, 60, Preset("HUNTER", 3))
ok(Targets().H == 50, "another spec than your own: the usual talents")
for spec = 1, 3, 2 do           -- 25 points in the first tree and 25 in the third
    Boot("HUNTER", spec, 60)
    for _, t in ipairs({ 1, 3 }) do for i = 1, 5 do builds[1][t] = builds[1][t] or {}; builds[1][t][i] = 5 end end
    assert(Targets().H == 80 and select(2, Weights()):find("your talents"), "spec " .. spec)
end
Boot("HUNTER", 2, 60)
builds[1] = { { 5, 5 }, { 5 }, { 5, 5 } }
ok(select(2, Weights()):find("usual talents"), "two trees with as many points: your own talents for the specs of both, not for the third")
Boot("PRIEST", 3, 20)
ok(Targets().H == math.ceil((4 - 3) * 8 * 12 / 52), "level 20 without points: Shadow Focus can be there, Misery cannot")
Boot("DRUID", 3, 60, Preset("DRUID", 2))
ok(not Targets().D and select(2, Weights()):find("your talents"), "cat and bear share a tree, so your own talents count for both")

-- 6. What you set yourself wins.
Boot("HUNTER", 3, 60, Preset("HUNTER", 3), { hit = { Survival = 2 }, weights = { Survival = { I = 50 } } })
ok(Targets().H == 60 and Weights().intellect == 50, "/bis hit and /bis weight win over the talents")

-- 7. The window: which talents count, and changes while it is open.
local function Wait() local n = 0; repeat tick(0.02); n = n + 1 until n > 3000 or not text("Working...") end
Boot("MAGE", 1, 60, Preset("MAGE", 1))
SlashCmdList.BESTINSLOT("")
Wait()
ok(text("Hit 0 of 112") and text("Counted with your own talents"), "the window says that your own talents count: " .. text("Hit 0"):match("Hit[^\n]*"))
click("Totals")
local tip = hover(rows()[1])
ok(tip:find("17%% for a raid boss, less 3%% from your talents %(T11222 3%)") and tip:find("Weight 100", 1, true), "Totals names them: " .. tip)
for i, talent in ipairs(trees.MAGE[3]) do if talent.first == 29438 then builds[1][3][i] = 3 end end
fire("PLAYER_TALENT_UPDATE")
ok(text("Working..."), "learning Precision starts again")
Wait()
ok(text("Hit 0 of 88"), "and lowers the target to 88")
fire("CHARACTER_POINTS_CHANGED", 1)
fire("PLAYER_TALENT_UPDATE")
ok(not text("Working..."), "an event without a change does not")
builds[2] = Build(Preset("MAGE", 2), 51)
group = 2
fire("ACTIVE_TALENT_GROUP_CHANGED", 2, 1)
Wait()
ok(text("Counted with the usual talents of level 60") and btn("Spec: Arcane"), "switching to a fire group: the usual talents for the arcane spec")
click("Spec: Arcane")
Wait()
ok(text("Counted with your own talents") and text("Hit 0 of 136"), "and your own for the fire spec")
group = 1
fire("ACTIVE_TALENT_GROUP_CHANGED", 1, 2)
click("Spec: Fire")
click("Spec: Frost")
Wait()
ok(text("Hit 0 of 88") and text("Counted with your own talents"), "and back")
BestInSlotWindow:Hide()
group = 2
fire("ACTIVE_TALENT_GROUP_CHANGED", 2, 1)
ok(not BestInSlotWindow.shown, "a switch does not open the window")
print("ALL PASS")
