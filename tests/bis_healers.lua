-- Every healing set of BestInSlot: each healing spec at every raid step of level 60, 70 and 80, with the default settings.
-- LIST=1 prints one line for each set.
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

local data = {}
for _, f in ipairs({ "Items", "Extras" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("x", data) end

local HEALERS = { { "PALADIN", 1, "Holy paladin" }, { "PRIEST", 1, "Discipline priest" }, { "PRIEST", 2, "Holy priest" }, { "SHAMAN", 3, "Restoration shaman" }, { "DRUID", 4, "Restoration druid" } }
local STEPS = { [60] = 5, [70] = 6, [80] = 6 }        -- the raids of each level, and "After every raid"
local SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16 }
-- What each class can wear and hold, written down here on purpose instead of asking the addon.
local WEAR = {
    PALADIN = " Cloth Leather Mail Plate Axe Mace Polearm Sword Libram ", PRIEST = " Cloth Mace Staff Dagger Wand ",
    SHAMAN = " Cloth Leather Mail Axe Mace Staff Fist Dagger Totem ", DRUID = " Cloth Leather Mace Polearm Staff Fist Dagger Idol ",
}
local SHIELDS = { PALADIN = true, SHAMAN = true }

local function Solve(class, spec, level, step)
    units.player.class, units.player.level = class, level
    BestInSlotDB, BestInSlotCharDB = nil, { spec = spec, raid = { [level] = step } }
    for i = #frames, 1, -1 do frames[i] = nil end
    local shared = { items = data.items, places = data.places, gems = data.gems, enchants = data.enchants }
    for _, f in ipairs({ "Style", "Window", "Talents", "Solver", "BestInSlot" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("BestInSlot", shared) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
    assert(BestInSlotCharDB.spec == spec)
    return shared.SolveAll(), shared
end

-- item id -> its place, kind and stats
local raw, split = {}, nil
local function Load(shared)
    split = shared.Split
    for place, lines in pairs(data.items) do
        for _, line in ipairs(lines) do
            local id, _, _, kind, _, _, _, _, stats = split(line)
            raw[tonumber(id)] = { place = place, kind = kind, hit = string.find(stats, "H%d") ~= nil }
        end
    end
end

local sets, withHit, swaps, worst, relics = 0, 0, 0, 0, 0
for _, healer in ipairs(HEALERS) do
    local class, spec, name = healer[1], healer[2], healer[3]
    for _, level in ipairs({ 60, 70, 80 }) do
        for step = 1, STEPS[level] do
            local r, shared = Solve(class, spec, level, step)
            if not split then Load(shared) end
            local Solver, what = shared.Solver, name .. ", level " .. level .. ", step " .. step .. ": "
            for k, cap in ipairs(r.caps) do assert(r.codes[k] == "F" and (k > 1 or cap.limits), what .. "a healer has a limit for haste, but no cap, and so no use for hit") end
            for _, slot in ipairs(SLOTS) do assert(r.set[slot], what .. "slot " .. slot .. " is empty") end
            local main, off = raw[r.set[16].id], r.set[17] and raw[r.set[17].id]
            assert(main.place ~= "Off Hand" and (main.place == "Two-Hand") == (off == nil), what .. "weapon and off hand do not fit together")
            assert(not off or off.place == "Held" or off.place == "Shield" and SHIELDS[class], what .. "off hand")
            relics = relics + (r.set[18] and 1 or 0)
            local seen, hit = {}, 0
            for slot, item in pairs(r.set) do
                local own = raw[item.id]
                assert(own.kind == "Other" or slot == 15 or own.place == "Shield" or string.find(WEAR[class], " " .. own.kind .. " ", 1, true), what .. item.name .. " is " .. own.kind)
                assert(not seen[item.key], what .. "twice " .. item.name)
                seen[item.key] = true
                if own.hit then hit = hit + 1 end
            end
            for number in pairs(r.enchants) do assert(r.set[number], what .. "an enchant without a piece in slot " .. number) end
            if r.meta then assert(Solver.Colors(r.state, r.gems.need) == 0, what .. "meta gem not active") end
            local sum = 0
            for _, place in ipairs(r.state) do sum = sum + (place.item and place.item.b or 0) end
            for k, cap in ipairs(r.caps) do sum = sum + cap.before * math.min(r.totals[k], cap.amount) + cap.after * math.max(r.totals[k] - cap.amount, 0) end
            assert(math.abs(sum - r.worth) < 0.01, what .. "the score is not the sum of the pieces")
            -- Put every other item in its slot: none may make the set better, whether it has hit or not.
            local taken = {}
            for _, item in pairs(r.set) do taken[item.choice or "none"] = true end
            local fit = Solver.Fitter(r.prices, r.gems, r.caps)
            for _, place in ipairs(r.state) do
                local kept, mate = place.item, place.mate and place.mate.item
                for _, item in ipairs(kept and r.lists[place.slot] or {}) do
                    if not (mate and mate.key == item.key and (mate.only or item.only)) and not taken[item.choice or ""] then
                        place.item = fit(item)
                        if not r.meta or Solver.Colors(r.state, r.gems.need) == 0 then
                            swaps = swaps + 1
                            worst = math.max(worst, Solver.Worth(r.state, r.caps) / r.worth - 1)
                        end
                    end
                end
                place.item = kept
            end
            sets, withHit = sets + 1, withHit + (hit > 0 and 1 or 0)
            if os.getenv("LIST") then print(string.format("%s%d pieces with hit, score %d", what, hit, r.worth / 100)) end
        end
    end
end
ok(sets == 85, sets .. " sets: 5 healing specs, 5 steps at level 60 and 6 at 70 and 80")
ok(true, "every slot filled, except a relic in " .. sets - relics .. " sets where the addon has no score for one")
ok(true, "only armor and weapons the class can use, nothing twice, weapons and off hands fit together")
ok(true, "every meta gem active, every enchant on a piece, and the score is the sum of the pieces")
ok(worst < 0.003, swaps .. " single swaps tried: the best gains " .. string.format("%.2f%%", worst * 100))
-- The stats guide names this figure, so a change of the items or weights shows up here.
local file = assert(io.open(root .. "/docs/stats-guide.md"))
local guide = string.gsub(file:read("*a"), "%s+", " ")
file:close()
local all, some = string.match(guide, "In (%d+) healer sets, (%d+) had at least one item like that")
ok(tonumber(all) == sets and tonumber(some) == withHit, withHit .. " of " .. sets .. " sets have a piece with hit, as docs/stats-guide.md says")
print("ALL PASS")
