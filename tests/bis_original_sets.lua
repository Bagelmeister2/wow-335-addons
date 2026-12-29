-- The sets of BestInSlot with the items of level 60 and 70 as they once were: every spec at every raid step of both levels.
-- CLASSES = the classes to check. LIST=1 prints one line for each set.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
function GetTalentTabInfo() return "", nil, 0 end
function GetActiveTalentGroup() return 1 end
function GetNumSkillLines() return 0 end
function GetItemStats() return {} end
function GetItemCount() return 0 end

local SPECS = { WARRIOR = 3, PALADIN = 3, HUNTER = 3, ROGUE = 3, PRIEST = 3, DEATHKNIGHT = 4, SHAMAN = 3, MAGE = 3, WARLOCK = 3, DRUID = 4 }
local HEALS = { ["PALADIN 1"] = true, ["PRIEST 1"] = true, ["PRIEST 2"] = true, ["SHAMAN 3"] = true, ["DRUID 4"] = true }
local CASTS = { ["PRIEST 3"] = true, ["SHAMAN 1"] = true, ["MAGE 1"] = true, ["MAGE 2"] = true, ["MAGE 3"] = true,
    ["WARLOCK 1"] = true, ["WARLOCK 2"] = true, ["WARLOCK 3"] = true, ["DRUID 1"] = true }
local data, bare, code = {}, {}, {}
for _, f in ipairs({ "Items", "Extras", "Original" }) do
    assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("x", data)
end
for i, f in ipairs({ "Style", "Window", "Server", "Talents", "Solver", "BestInSlot" }) do code[i] = assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua")) end
-- The same list without any damage of a single school.
bare = { tests = data.original.tests, gone = data.original.gone, places = data.original.places, items = {} }
for slot, lines in pairs(data.original.items) do
    bare.items[slot] = {}
    for i, line in ipairs(lines) do
        local fields, n = {}, 0
        for field in string.gmatch(line .. "~", "([^~]*)~") do
            n = n + 1
            fields[n] = (n == 9 or n == 10) and string.gsub(field, "%l%-?%d+", "") or field
        end
        bare.items[slot][i] = table.concat(fields, "~")
    end
end

local function Solve(class, spec, level, step, db, original)
    units.player.class, units.player.level = class, level
    db.items = db.items or "original"
    BestInSlotDB, BestInSlotCharDB = db, { spec = spec, raid = { [level] = step } }
    for i = #frames, 1, -1 do frames[i] = nil end
    local s = { items = data.items, places = data.places, gems = data.gems, enchants = data.enchants, original = original or data.original }
    for _, f in ipairs(code) do f("BestInSlot", s) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
    assert(s.isOriginal == (db.items == "original") or db.items == "standard" and not s.isOriginal)
    return s.SolveAll(), s
end

local function Same(a, b)
    local ids = {}
    for _, item in pairs(b.set) do ids[item.id] = true end
    for _, item in pairs(a.set) do if not ids[item.id] then return false end end
    return true
end

local sets, worst, naxxramas, ranked, changed, compared, healers, healersChanged, schools, line = 0, 0, 0, 0, 0, 0, 0, 0, 0, nil
local classes = os.getenv("CLASSES") or "WARRIOR PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT SHAMAN MAGE WARLOCK DRUID"
for class in string.gmatch(classes, "%a+") do
    for spec = 1, SPECS[class] do
        local who, gain = class .. " " .. spec, 0
        for _, level in ipairs({ 60, 70 }) do
            local last = 0
            for step = 1, 6 do
                local what = who .. ", level " .. level .. ", step " .. step .. ": "
                local r, s = Solve(class, spec, level, step, {})
                if not line then
                    line = {}
                    for _, lines in pairs(s.items) do for _, l in ipairs(lines) do line[tonumber(string.match(l, "^%d+"))] = { s.Split(l) } end end
                end
                sets, worst = sets + 1, math.max(worst, (r.limit - r.free) / r.limit)
                assert(r.worth >= last * 0.999, what .. "worse than the step before")
                last = r.worth
                for _, item in pairs(r.set) do
                    local l = line[item.id]
                    local need, team, from, place = tonumber(l[6]) or 0, l[8], l[11], s.places[item.where]
                    assert(need <= level and team ~= "2", what .. item.name .. " is not for this character")
                    assert(not string.find(from, "P", 1, true), what .. item.name .. " needs a PvP rank")
                    if string.find(place, "Naxxramas, level 60", 1, true) or string.find(from, "^%u15") then
                        assert(level == 70 or step == 6, what .. item.name .. " needs Naxxramas")
                        if level == 60 then naxxramas = naxxramas + 1 end
                    end
                end
                if level == 60 then
                    if HEALS[who] or CASTS[who] and gain == 0 then
                        local without = Solve(class, spec, level, step, {}, bare)
                        if HEALS[who] then assert(math.abs(without.worth - r.worth) < 0.01, what .. "damage of a school counts for a healer") end
                        gain = math.max(gain, r.worth - without.worth)
                    end
                    if step < 6 then
                        local new = not Same(r, (Solve(class, spec, level, step, { items = "standard" })))
                        compared, changed = compared + 1, changed + (new and 1 or 0)
                        if HEALS[who] then healers, healersChanged = healers + 1, healersChanged + (new and 1 or 0) end
                    end
                end
                if os.getenv("LIST") then print(what .. string.format("%.0f of %.0f", r.worth, r.limit)) end
            end
        end
        if CASTS[who] then
            assert(gain > 0, who .. ": damage of its own school does not count")
            schools = schools + 1
        end
        local r, s = Solve(class, spec, 60, 2, { ranks = true })
        for _, item in pairs(r.set) do if string.find(s.places[item.where], "^PvP rank") then ranked = ranked + 1 end end
    end
end
ok(worst < 0.04, sets .. " sets for " .. classes .. ", at most " .. string.format("%.2f%%", worst * 100) .. " below the limit nothing can pass")
ok(true, "right level and side, none needs a PvP rank, and each step is at least as good as the one before")
ok(naxxramas > 0, "level 60 Naxxramas: " .. naxxramas .. " pieces after every raid, none before")
ok(ranked > 0, "with /bis ranks: " .. ranked .. " pieces that need a rank")
if healers > 0 then ok(true, "damage of a single school counts for no healer, in " .. healers * 6 / 5 .. " sets") end
if schools > 0 then ok(true, "but for " .. schools .. " specs that use it") end
ok(true, changed .. " of " .. compared .. " sets of level 60 differ from the standard list" .. (healers > 0 and ", " .. healersChanged .. " of " .. healers .. " for healers" or ""))
print("ALL PASS")
