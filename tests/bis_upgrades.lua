-- BestInSlot's view "Upgrades" and its line in tooltips (once the addon GearGuide).
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord", "SetUnit", "Undress", "TryOn", "SetRotation" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
local talents = { 3, 55, 13 }
function GetTalentTabInfo(i) return "t", "i", talents[i] end
function GetActiveTalentGroup() return 1 end
function GetNumSkillLines() return 0 end
function GetItemStats() return { ITEM_MOD_STRENGTH_SHORT = 10, RESISTANCE0_NAME = 50 } end
function GetItemCount() return 0 end
function GetItemGem() end
function GetCombatRating() return 0 end
function GetSpellInfo() return "s", "", "icon" end
local loaded = {}
function IsAddOnLoaded(name) return loaded[name] end

units.player.class, units.player.level = "WARRIOR", 80
items[49623] = { name = "Shadowmourne", place = "INVTYPE_2HWEAPON" }
items[12640] = { name = "Lionheart Helm", place = "INVTYPE_HEAD" }
worn = { [1] = 12640, [5] = 99999, [16] = 49623 }
loaded.GearGuide = true
local U = boot("BestInSlot")
ok(said("GearGuide is part of BestInSlot now"), "says that the old addon can go")
SlashCmdList.BESTINSLOTGEAR("")
local W = BestInSlotWindow
ok(W.shown and btn("Spec: Fury") and btn("From: Small group") and btn("Usable now"), "/gear opens the upgrades, with the filters")

-- The list as the addon has it, and every item from the raw data.
local raw = {}
for _, lists in ipairs({ U.items, U.pvp.items }) do
    for place, list in pairs(lists) do
        for _, line in ipairs(list) do
            local p = { U.Split(line) }
            raw[tonumber(p[1])] = { place = place, kind = p[4], need = tonumber(p[6]) or 0, classes = tonumber(p[7]), team = p[8], from = p[11], name = p[2], stats = p[9] }
        end
    end
end
local SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 13, 16, 17, 18 }
local function each(f)
    local n = 0
    for _, number in ipairs(SLOTS) do
        for _, e in ipairs(U.Upgrades.List(number)) do n = n + 1; f(raw[e.item.id], e, number) end
    end
    return n
end
local list = U.Upgrades.List(1)
ok(#list > 10 and #rows() == 14 and rows()[1].entry == list[1] and list[1].gain >= list[2].gain, "upgrades for the head, best first: " .. list[1].item.name)
ok(flat(rows()[1].right.text_):find("^%+%d+%.%d%%$"), "with the gain of everything you wear: " .. flat(rows()[1].right.text_))
local n = each(function(r, e)
    assert(string.find(r.from, "[DVCQW]"), "raid or token item " .. e.item.name)
    assert(r.need <= 80 and r.team ~= "2" and (not r.classes or bit.band(r.classes, 1) > 0), e.item.name)
    assert(e.item.id ~= 12640 and e.item.id ~= 49623)
end)
ok(n > 100, "small group: " .. n .. " pieces, none only from raids or tokens, all for your side and class")

-- The gain is what the set really gets better by: put it on and compare.
local core = U.Core
local function Whole()
    local worth
    core.Now({ ahead = 0, lines = function() return {} end, allow = function() end }, function()
        local all = {}
        for number, link in pairs(worn) do for _, part in ipairs(core.RateWorn(GetInventoryItemLink("player", number), number)) do all[#all + 1] = part end end
        worth = U.Solver.Worth(all, core.Caps())
    end)
    return worth
end
local plain
for _, e in ipairs(U.Upgrades.List(9)) do if not plain and (e.item.g or "") == "" and not e.item.meta then plain = e end end
local before = Whole()
worn[9] = plain.item.id
ok(math.abs(Whole() - before - plain.gain) < 1e-6, "the gain of " .. plain.item.name .. " is what your gear is worth more with it on")
worn[9] = nil
-- The weapons: a two-hander against Shadowmourne, and one-handers only together with an off hand.
local alone
for _, e in ipairs(U.Upgrades.List(17)) do if raw[e.item.id].place ~= "Two-Hand" and not e.partner then alone = e end end
ok(not alone or U.Core.TwoInOneHand(), "an off hand beside a two-hander: only with Titan's Grip")

-- Hit past the cap adds nothing, which GearGuide could not know.
local function HitOnly(have)
    function GetItemStats() return { ITEM_MOD_HIT_RATING_SHORT = have } end
    U.Upgrades.Forget()
    return U.Upgrades.List(2)
end
local function GainOf(list, id) for _, e in ipairs(list) do if e.item.id == id then return e.gain end end end
local without, id = HitOnly(0), nil
for _, e in ipairs(without) do local h = tonumber(string.match(raw[e.item.id].stats, "H(%d+)")); if not id and h and h > 25 then id = e.item.id end end
local low = GainOf(without, id)
local high = GainOf(HitOnly(400), id)
ok(id and low > (high or 0) * 1.5, "hit counts until its cap only: " .. raw[id].name .. string.format(" adds %d without hit, %d with enough", low / 100, (high or 0) / 100))
function GetItemStats() return { ITEM_MOD_STRENGTH_SHORT = 10, RESISTANCE0_NAME = 50 } end
U.Upgrades.Forget()

-- Filters
local function Filter(number) select(3, U.Upgrades.Filters())(number) end
Filter(8); each(function(r, e) assert(string.find(r.from, "R"), e.item.name) end); ok(#U.Upgrades.List(1) > 0, "raids only")
Filter(6); local pvp = 0
each(function(r, e) assert(string.find(r.from, "T"), e.item.name); if string.find(r.stats, "L%d") then pvp = pvp + 1; assert(U.places[e.item.where], e.item.name) end end)
ok(pvp > 10, "tokens: " .. pvp .. " pieces of PvP gear, with their places")
Filter(1)
local r = U.SolveAll()
for _, item in pairs(r.set) do assert(not string.find(raw[item.id].stats, "L%d"), item.name) end
ok(true, "the best set still has none")

-- Clicks
click("Upgrades"); tick(0.1)
click("Every slot")
local frames_ = 0
repeat tick(0.02); frames_ = frames_ + 1 until not U.Upgrades.Next() or frames_ > 200
ok(#rows() >= 13 and frames_ >= 2, "the best for every slot, one slot in each frame: " .. #rows() .. " rows")
local other
for _, f in ipairs(rows()) do if f.entry.slot == 8 then other = f end end
click(other); ok(btn("Every slot") and text("Feet, better than yours"), "a click opens that slot")
local e = rows()[1]
ok(hover(e):find("item:" .. e.entry.item.id, 1, true), "hover shows the item")
shift = true; click(e); shift = false
ok(linked[1]:find("item:" .. e.entry.item.id), "shift-click links it")
local gone = e.entry.item.id
click(e, "RightButton"); tick(0.1)
ok(BestInSlotCharDB.skip[gone] and rows()[1].entry.item.id ~= gone, "right-click leaves it out")
SlashCmdList.BESTINSLOT("unskip")
SlashCmdList.BESTINSLOTGEAR(""); ok(not W.shown, "/gear closes it"); SlashCmdList.BESTINSLOT(""); ok(W.shown, "/bis opens the window")
SlashCmdList.BESTINSLOTSTATS(""); ok(W.shown and btn("Back to the gear") and btn("Ratings") and not btn("Upgrades"), "/stats turns to the other page"); click("Back to the gear"); ok(btn("Upgrades"), "and back")
SlashCmdList.BESTINSLOTGEAR("weight agility 500"); ok(BestInSlotCharDB.weights.Fury.A == 500, "/gear weight sets the weight of the whole addon"); SlashCmdList.BESTINSLOTGEAR("weights reset")

-- Tooltips
local best = U.Upgrades.List(1)[1].item
local function Point(link) function GameTooltip:GetItem() return "x", link end; tip = {}; GameTooltip.scripts.OnTooltipCleared(GameTooltip); GameTooltip.scripts.OnTooltipSetItem(GameTooltip); return tip end
Point("item:" .. best.id); ok(#tip == 1 and tip[1]:find("^BestInSlot, Fury = %+%d+%.%d%%$"), "tooltip: " .. tostring(tip[1]))
ok(tip[1]:match("%+.*") == U.Upgrades.GainText(U.Upgrades.List(1)[1]), "the same number as in the list")
Point("item:12640"); ok(#tip == 0, "nothing on what you wear")
Point("item:40000000"); ok(#tip == 0, "nor on what it does not know")
local cloth; for id, r in pairs(raw) do if r.kind == "Libram" then cloth = id end end
Point("item:" .. cloth); ok(#tip == 0, "nor on what a warrior cannot use")
SlashCmdList.BESTINSLOT("tips"); Point("item:" .. best.id); ok(#tip == 0, "/bis tips switches it off"); SlashCmdList.BESTINSLOT("tips")
-- It always counts for your own level, and does not disturb the plan.
BestInSlotCharDB.level = 0; units.player.level = 60; BestInSlotCharDB.level = 80; fire("PLAYER_LEVEL_UP")
Point("item:" .. best.id)
ok(btn("Plan for level 80") and U.Upgrades.List(1)[1] and raw[U.Upgrades.List(1)[1].item.id].need <= 60, "planning for 80 at level 60: upgrades are for 60")

-- Other classes and levels
local function as(class, level, tal)
    units.player.class, units.player.level, talents, worn = class, level, tal, {}
    BestInSlotCharDB = nil
    for i = #frames, 1, -1 do if frames[i] ~= UIParent then frames[i].events = {}; frames[i].shown = false end end
    GameTooltip.scripts, ItemRefTooltip.scripts = {}, {}
    U = boot("BestInSlot")
end
local RANK = { Cloth = 1, Leather = 2, Mail = 3, Plate = 4 }
for class, t in pairs({ MAGE = { 1, "Cloth" }, ROGUE = { 2, "Leather" }, HUNTER = { 2, "Mail" }, PALADIN = { 3, "Plate" }, DRUID = { 1, "Leather" }, SHAMAN = { 3, "Mail" }, PRIEST = { 3, "Cloth" }, WARLOCK = { 1, "Cloth" }, DEATHKNIGHT = { 2, "Plate" } }) do
    local tal = { 0, 0, 0 }; tal[t[1]] = 50; as(class, 80, tal)
    local got
    for _, e in ipairs(U.Upgrades.List(5)) do local k = raw[e.item.id].kind; assert(RANK[k] <= RANK[t[2]], class .. e.item.name); got = got or k == t[2] end
    assert(got, class)
    for number = 16, 17 do
        for _, e in ipairs(U.Upgrades.List(number)) do assert(class ~= "ROGUE" or raw[e.item.id].place ~= "Two-Hand", e.item.name); assert(U.Core.WearsTwoHander() == false) end
    end
end
ok(true, "all classes only get armor and weapons that they can use")
as("PALADIN", 60, { 0, 51, 0 })
local shield; for _, e in ipairs(U.Upgrades.List(17)) do shield = shield or raw[e.item.id].place == "Shield" end
items[12784] = { name = "Arcanite Reaper", place = "INVTYPE_2HWEAPON" }; worn = { [16] = 12784 }; U.Upgrades.Forget()
local with; for _, e in ipairs(U.Upgrades.List(17)) do with = with or e.partner end
ok(shield and with, "a tank gets shields, and with a two-hander on, one together with a weapon: " .. with.name)
as("HUNTER", 30, { 0, 20, 0 })
for _, e in ipairs(U.Upgrades.List(5)) do assert(raw[e.item.id].kind ~= "Mail" and raw[e.item.id].need <= 30) end
ok(#U.Upgrades.List(5) > 0, "a level 30 hunter gets leather up to level 30")
select(3, U.Upgrades.Aheads())(2)
local later; for _, e in ipairs(U.Upgrades.List(5)) do local need = raw[e.item.id].need; assert(need <= 35); later = later or need > 30 end
ok(later, "and up to 35 with 5 levels ahead")
local BITS = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, SHAMAN = 64, MAGE = 128, WARLOCK = 256, DRUID = 1024 }
local seen = 0
for class, bit_ in pairs(BITS) do
    as(class, 60, { 50, 0, 0 }); Filter(2)
    each(function(r, e) assert(not r.classes or bit.band(r.classes, bit_) > 0, class .. " is offered " .. e.item.name); if r.classes == bit_ then seen = seen + 1 end end)
end
ok(seen > 50, "no class is offered gear of another, not even quest rewards, and each still gets its own (" .. seen .. ")")
print("ALL PASS")
