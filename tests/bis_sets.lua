-- What BestInSlot offers against what the server's database says about each piece: levels, classes, sides and
-- choices of quests, crafts, reputation, and gear that nobody can have. CLASSES = the classes to check.
-- Character: Alliance, no professions, default settings, and a few with world drops or a tier set. LEVELS=all takes every level.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local rules = assert(loadfile(root .. "/tests/bis_rules.lua"))()
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
function GetTalentTabInfo() return "", nil, 0 end
function GetActiveTalentGroup() return 1 end
function GetNumSkillLines() return 0 end
function GetItemStats() return {} end
function GetItemCount() return 0 end

local data, code = {}, {}
for _, f in ipairs({ "Items", "Extras" }) do assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua"))("x", data) end
for i, f in ipairs({ "Style", "Window", "Talents", "Solver", "BestInSlot" }) do code[i] = assert(loadfile(root .. "/BestInSlot/" .. f .. ".lua")) end
local BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local SPECS = { WARRIOR = 3, PALADIN = 3, HUNTER = 3, ROGUE = 3, PRIEST = 3, DEATHKNIGHT = 4, SHAMAN = 3, MAGE = 3, WARLOCK = 3, DRUID = 4 }
local CHECKS = { { "level", "no quest reward before its quest, and the ones before that, can be done" }, { "class", "none for another class" },
    { "side", "none for the Horde, and no gear of a Horde reputation" }, { "choice", "at most one of the rewards that a quest lets you choose from" },
    { "craft", "no gear that only its crafter can have or wear" }, { "nobody", "none that no quest gives, that is only lent, or that vanishes after a time" },
    { "thrown", "no thrown weapon for hunters" }, { "enchant", "no enchant on an empty slot" }, { "rune", "no rune before a trainer teaches it" },
    { "tier", "no empty slot in place of a tier piece" }, { "meta", "every meta gem active" }, { "expertise", "no expertise target up to level 60, and one above" } }
local sets, bad = 0, {}

local function Look(class, spec, level, step, world, pieces)
    units.player.class, units.player.level = class, level
    BestInSlotDB, BestInSlotCharDB = world and { world = true } or nil, { spec = spec, raid = { [level] = step }, pieces = pieces }
    for i = #frames, 1, -1 do frames[i] = nil end
    local shared = { items = data.items, places = data.places, gems = data.gems, enchants = data.enchants }
    for _, f in ipairs(code) do f("BestInSlot", shared) end
    fire("ADDON_LOADED", "BestInSlot")
    fire("PLAYER_LOGIN")
    assert(BestInSlotCharDB.spec == spec)
    local r, scene = shared.SolveAll(), class .. " " .. spec .. ", level " .. level .. ", step " .. step
    sets = sets + 1
    local function Bad(kind, what) bad[kind] = bad[kind] or scene .. ": " .. what end
    local quests = {}
    for slot, item in pairs(r.set) do
        local rule = rules.rules[item.id] or {}
        if (rule.level or 0) > level or (rule.chain or 0) > level then Bad("level", item.name) end
        if rule.classes and bit.band(rule.classes, BIT[class]) == 0 then Bad("class", item.name) end
        if rule.side == 2 then Bad("side", item.name) end
        if rule.spell or rule.bound then Bad("craft", item.name) end
        if rule.nogiver or rule.handed or rule.timed then Bad("nobody", item.name) end
        if class == "HUNTER" and slot == 18 and item.kind == "Thrown" then Bad("thrown", item.name) end
        quests[item.id] = rules.choices[item.id]
    end
    -- Every reward needs a quest of its own.
    local taken = {}
    local function Give(id, seen)
        for _, quest in ipairs(quests[id]) do
            if not seen[quest] then
                seen[quest] = true
                if not taken[quest] or Give(taken[quest], seen) then
                    taken[quest] = id
                    return true
                end
            end
        end
    end
    for _, item in pairs(r.set) do
        if quests[item.id] and not Give(item.id, {}) then Bad("choice", item.name) end
    end
    for slot, enchant in pairs(r.enchants) do
        if not r.set[slot] then Bad("enchant", enchant.name) end
        if enchant.id == "r62158" and level < 72 or enchant.id == "r53344" and level < 70 then Bad("rune", enchant.name) end
    end
    if pieces and r.tier then
        for _, slot in ipairs({ 1, 3, 5, 7, 10 }) do
            if not r.set[slot] then Bad("tier", "slot " .. slot) end
        end
    end
    if r.meta and shared.Solver.Colors(r.state, r.gems.need) > 0 then Bad("meta", r.gems.meta.name) end
    for _, stat in ipairs(r.codes) do
        if stat == "X" and level <= 60 then Bad("expertise", "a target of " .. level) end
    end
    if class == "WARRIOR" and level > 60 and not string.find(table.concat(r.codes), "X") then Bad("expertise", "no target") end
end

local levels = { 3, 6, 12, 33, 53, 65, 71, 79 }
if os.getenv("LEVELS") == "all" then
    levels = {}
    for level = 1, 79 do if level ~= 60 and level ~= 70 then levels[#levels + 1] = level end end
end
for class in string.gmatch(os.getenv("CLASSES") or "WARRIOR PALADIN HUNTER ROGUE PRIEST DEATHKNIGHT SHAMAN MAGE WARLOCK DRUID", "%u+") do
    local knight = class == "DEATHKNIGHT"
    for spec = 1, SPECS[class] do
        for _, level in ipairs(levels) do if not knight or level >= 55 then Look(class, spec, level, 1) end end
        for level, last in pairs({ [60] = 5, [70] = 6, [80] = 6 }) do
            for _, step in ipairs({ 1, last - 1 }) do Look(class, spec, level, step) end
        end
        Look(class, spec, 70, 1, true)
        if not knight then Look(class, spec, 60, 2, nil, 4) end
        Look(class, spec, 80, 3, nil, 4)
    end
end
for _, check in ipairs(CHECKS) do ok(not bad[check[1]], check[2] .. (bad[check[1]] and ": " .. bad[check[1]] or "")) end
ok(true, sets .. " sets looked at")
print("ALL PASS")
