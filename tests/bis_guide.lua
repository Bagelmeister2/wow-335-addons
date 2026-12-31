-- BestInSlot's stat priorities: Guide.lua against the text of the guide, the numbers made from it, and the sets.
-- CLASSES = the classes whose sets to build. PART=lists leaves the sets out, PART=sets everything else.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord", "SetUnit", "Undress", "TryOn", "SetRotation" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
function GetTalentTabInfo() return "", nil, 0 end
function GetActiveTalentGroup() return 1 end
function GetNumSkillLines() return 0 end
function GetItemStats() return {} end
function GetItemCount() return 0 end
function GetItemGem() end
function GetSpellInfo() return "s", "", "icon" end

local PART = os.getenv("PART")
local data = {}
for _, f in ipairs({ "Items", "Extras", "More" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("x", data) end
local code = {}
for i, f in ipairs({ "Style", "Window", "Talents", "Guide", "Solver", "BestInSlot", "Upgrades" }) do code[i] = assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua")) end
local shared
local function Boot(class, spec, level, step, db)
    units.player.class, units.player.level = class, level
    for i = #frames, 1, -1 do if frames[i] ~= UIParent then frames[i].events, frames[i].shown, frames[i] = {}, false, nil end end
    for i = #texts, 1, -1 do texts[i] = nil end
    BestInSlotDB, BestInSlotCharDB = db, { spec = spec, raid = { [level] = step } }
    shared = {}
    for k, v in pairs(data) do shared[k] = v end
    for _, f in ipairs(code) do f("BestInSlot", shared) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
end
local SPECS = { WARRIOR = { "Arms Warrior", "Fury Warrior", "Protection Warrior" }, PALADIN = { "Holy Paladin", "Protection Paladin", "Retribution Paladin" },
    HUNTER = { "Beast Master Hunter", "Marksmanship Hunter", "Survival Hunter" }, ROGUE = { "Assassination Rogue", "Combat Rogue", "Subtlety Rogue" },
    PRIEST = { "Discipline Priest", "Holy Priest", "Shadow Priest" }, DEATHKNIGHT = { "Blood Death Knight", "", "Frost Death Knight", "Unholy Death Knight" },
    SHAMAN = { "Elemental Shaman", "Enhancement Shaman", "Restoration Shaman" }, MAGE = { "Arcane Mage", "Fire Mage", "Frost Mage" },
    WARLOCK = { "Affliction Warlock", "Demonology Warlock", "Destruction Warlock" },
    DRUID = { "Balance Druid", "Feral Druid (Kitty)", "Feral Druid (Bear)", "Restoration Druid" } }
local ORDER = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

if PART ~= "sets" then
    -- 1. Every list against the text of the PDF.
    local pages, level, now = {}, nil, nil
    for line in io.lines(root .. "/tools/bis/stat-priorities.txt") do
        local l, name, stat = string.match(line, "^== (%d+)"), string.match(line, "^(%u.*):$"), string.match(line, "^  (.+)$")
        if l then level = tonumber(l); pages[level] = {}
        elseif name then now = {}; pages[level][name] = now
        elseif stat then now[#now + 1] = stat end
    end
    local WORDS = { { "^Weapon DPS", "G" }, { "^Weapon Skill", "skill" }, { "^Health", "T" }, { "^Armor Pen", "Z" }, { "^Armor", "J" }, { "^Defense", "D" }, { "^Dodge/Parry", "OY" },
        { "^Total Avoid", "OYB" }, { "^Dodge", "O" }, { "^Parry", "Y" }, { "^Block", "BV" }, { "^Sten", "S" }, { "^Streng", "S" }, { "^Agil", "A" }, { "^Stam", "T" }, { "^Hit", "H" }, { "^Spell Hit", "H" },
        { "^Haste", "F" }, { "^Spell Haste", "F" }, { "^Crit", "C" }, { "^Attack", "K" }, { "^Spell Power", "W" }, { "^Spell Pen", "N" }, { "^Mana", "M" }, { "^Spirit", "P" }, { "^Intel", "I" }, { "^Expertise", "X" } }
    Boot("MAGE", 1, 80, 1)
    local lists, places = 0, 0
    for _, l in ipairs({ 60, 70, 80 }) do
        for _, class in ipairs(ORDER) do
            for spec, name in ipairs(SPECS[class]) do
                local want = pages[l][name]
                if want then
                    local got = shared.Guide.List(class, spec, l)
                    assert(#got == #want, name .. " " .. l .. ": " .. #got .. " of " .. #want)
                    for i, stat in ipairs(want) do
                        local letters
                        for _, word in ipairs(WORDS) do if not letters and string.find(stat, word[1]) then letters = word[2] end end
                        local number = tonumber(string.match(stat, "[%d.]+"))
                        if letters == "M" or letters == "OYB" then number = nil end
                        if letters == "X" and string.find(stat, "%%") then number = number * 4 end         -- 0.25% each
                        if letters == "D" and number == 490 then number = 140 end                           -- with the 350 of level 70
                        assert(got[i].word == letters or got[i].word == letters .. "R", name .. " " .. l .. ", " .. i .. ": " .. got[i].word .. " for " .. stat)
                        assert(got[i].goal == number, name .. " " .. l .. ", " .. stat .. ": " .. tostring(got[i].goal))
                        places = places + 1
                    end
                    lists, want.used = lists + 1, true
                end
            end
        end
        for name, list in pairs(pages[l]) do assert(list.used, name .. " " .. l .. " is not in the addon") end
    end
    ok(lists == 87, lists .. " lists with " .. places .. " places are those of the guide, in its order and with its goals")

    -- 2. The numbers. An item share of each place is worth less than that of the one before.
    local SHARE = { T = 1.5, K = 2, R = 2, W = 1.17, M = 0.5, J = 14, V = 1.54 }
    local usual = {}
    for c in string.gmatch("SATIPHCFXKRWNZMDOYBVLJG", "%u") do usual[c] = 1000 end
    local checked = 0
    for _, l in ipairs({ 60, 70, 80 }) do
        for _, class in ipairs(ORDER) do
            for spec in ipairs(SPECS[class]) do
                local list = shared.Guide.List(class, spec, l)
                if list then
                    local w, goals = shared.Guide.Weights(list, usual, true)
                    local last, listed = math.huge, {}
                    for _, e in ipairs(list) do
                        for c in string.gmatch(e.codes, "%u") do
                            local first = not listed[c]
                            listed[c] = true
                            if c ~= "G" and first and not goals[c] then
                                local each = w[c] * (SHARE[c] or 1)
                                assert(each <= last + 1e-9, class .. spec .. " " .. l .. " " .. c)
                                if c == string.sub(e.codes, -1) then last = each end
                            end
                        end
                    end
                    for c in pairs(usual) do
                        if not listed[c] and c ~= "G" then assert(w[c] * (SHARE[c] or 1) <= 50 * 0.8 ^ (#list - 1) + 1e-9, c) end
                        if goals[c] then assert(goals[c].before >= goals[c].after, class .. spec .. l .. c) end
                    end
                    checked = checked + 1
                end
            end
        end
    end
    ok(checked == 93, checked .. " lists: each place counts less than the one before, what is left out less than the last")
    local list = shared.Guide.List("DRUID", 3, 60)
    local w, goals = shared.Guide.Weights(list, usual, true)
    ok(goals.T.before == 100 / 1.5 * 3 and math.abs(goals.T.after - 100 * 0.8 ^ 5 / 1.5) < 1e-9, "stamina of a bear: first until 5000 health, then sixth")

    -- 3. Goals in numbers of the game, worked out by hand.
    local function Caps(class, spec, level, db)
        Boot(class, spec, level, 1, db)
        shared.items, shared.gems, shared.enchants = {}, {}, {}
        local r, found = shared.SolveAll(), {}
        for k, cap in ipairs(r.caps) do found[r.codes[k]] = found[r.codes[k]] or cap.amount end
        return found, r
    end
    local c = Caps("PALADIN", 1, 60)
    ok(not c.H and not c.T, "a holy paladin has no hit or health goal")
    c = Caps("MAGE", 1, 60)
    ok(c.H == 72, "mage at 60: 9% spell hit are 72 rating")
    c = Caps("ROGUE", 1, 60)
    ok(c.H == 80 and c.X == 20, "assassination rogue at 60: 8% hit are 80 rating, weapon skill 308 is 8 expertise, 20 rating")
    c = Caps("WARLOCK", 1, 70)
    ok(c.H == 177 and c.F == 242, "affliction at 70: 17% with the 3% of talents are 177 rating, not 215, as the guide asks to count talents. Haste 242")
    c = Caps("WARLOCK", 1, 80)
    ok(c.H == 263 and c.F == 325, "and at 80: 10% are 263 rating, haste 325")
    c = Caps("WARRIOR", 3, 70)
    ok(c.D == 332, "defense 490 at level 70 is 140 more than the level gives: 332 rating")
    c = Caps("DRUID", 4, 80)
    ok(c.F == 165, "restoration druid at 80: haste 165")
    c = Caps("MAGE", 1, 60, { guide = false })
    ok(c.H == 88, "with the guide off the mage has the cap of the game again: 14% after talents, 88 rating")
    local _, r = Caps("PALADIN", 2, 60)
    local health
    for k, cap in ipairs(r.caps) do if cap.turn and r.codes[k] == "T" then health = cap.turn(cap.amount) end end
    ok(health >= 4500 and health < 4515, "health of a paladin tank at the goal: " .. math.floor(health))
    local bear = shared.Guide.Body("DRUID", "T", 5000, {})
    ok(math.abs(((bear + 70) * 1.25 - 20) * 10 + 20 + 1483 - 5000) < 1e-6, "a bear needs " .. math.ceil(bear) .. " stamina from gear for 5000 health, without talents")
    ok(math.abs(shared.Guide.Pace(12784) - (0.5 + 0.5 * 3.8 / 3.3)) < 1e-9 and shared.Guide.Pace(1) == 1, "Arcanite Reaper, 3.8 seconds, counts 7.6% more for the specs that want slow weapons")

    -- 4. The window.
    Boot("PALADIN", 2, 60, 2)
    SlashCmdList.BESTINSLOT("")
    local function Wait() local n = 0; repeat tick(0.02); n = n + 1 until n > 3000 or not text("Working...") end
    Wait()
    click("Priorities")
    local list = rows()
    local first
    for _, f in ipairs(list) do if f.entry.number == 1 then first = f end end
    ok(#list == 7 and flat(first.name.text_) == "1. Stamina  4500 health" and first.text.text_:find("^Needs 4500, you have %d+$"), "Priorities: " .. flat(first.name.text_) .. " | " .. first.text.text_)
    ok(hover(first):find("Number 1 of 7 in the guide's list for Protection, level 60", 1, true), "its tooltip says where that is from")
    ok(row("3. Defense  440"), "defense as in the character window")
    click("Totals")
    ok(row("Health") and row("Armor") and row("Goal of"), "Totals have health and armor with their goals: " .. row("Goal of").text.text_)
    click("Guide: on"); Wait()
    ok(btn("Guide: off") and BestInSlotDB.guide == false, "the button switches it off")
    click("Priorities")
    ok(rows()[1].entry.priority and not flat(rows()[1].name.text_):find("^1%."), "then the weights by size, without places")
    SlashCmdList.BESTINSLOT("guide"); Wait()
    ok(btn("Guide: on"), "and /bis guide on again")
    SlashCmdList.BESTINSLOT("weight stamina 0"); Wait()
    ok(not row("Goal of 4500"), "a weight set by hand comes before the guide")
    Boot("DEATHKNIGHT", 2, 80, 1)
    SlashCmdList.BESTINSLOT(""); Wait(); click("Priorities")
    ok(hover(rows()[1]):find("The guide has no list for it", 1, true), "Blood that deals damage is not in the guide: built-in weights")
end

if PART ~= "lists" then
    -- 5. The sets follow it.
    local sets, reached, possible, worst = 0, 0, 0, 0
    for class in string.gmatch(os.getenv("CLASSES") or table.concat(ORDER, " "), "%u+") do
        for spec in ipairs(SPECS[class]) do
            for _, level in ipairs({ 60, 70, 80 }) do
                for _, step in ipairs({ 1, 5 }) do
                    Boot(class, spec, level, step)
                    local list = shared.Guide.List(class, spec, level)
                    if list then
                        local r = shared.SolveAll()
                        sets = sets + 1
                        worst = math.max(worst, r.limit / r.free - 1)
                        for k, cap in ipairs(r.caps) do
                            -- Goals before any other stat, with all raids done: there is gear enough for all of them.
                            if step == 5 and r.codes[k] == string.sub(list[1].codes, 1, 1) and list[1].goal and not cap.behind and not cap.limits then
                                possible = possible + 1
                                assert(r.totals[k] >= cap.amount * 0.97, class .. spec .. " " .. level .. " " .. r.codes[k] .. " " .. r.totals[k] .. " of " .. cap.amount)
                                reached = reached + (r.totals[k] >= cap.amount and 1 or 0)
                            end
                        end
                    end
                end
            end
        end
    end
    ok(sets > 0, sets .. " sets, at worst " .. string.format("%.1f%%", worst * 100) .. " below a score that no set can pass")
    ok(possible > 0, "a goal at the top of the list is reached in " .. reached .. " of " .. possible .. " sets with every raid done, and to 97% in the others")
end
print("ALL PASS")
