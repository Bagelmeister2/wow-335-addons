-- BestInSlot lists every weapon that a class can use for the hands, whatever kind the best set has.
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
local U
local function Open(class, spec, level, skip)
    units.player.class, units.player.level = class, level
    for i = #frames, 1, -1 do if frames[i] ~= UIParent then frames[i].events, frames[i].shown, frames[i] = {}, false, nil end end
    for i = #texts, 1, -1 do texts[i] = nil end
    GameTooltip.scripts, ItemRefTooltip.scripts = {}, {}
    BestInSlotDB, BestInSlotCharDB = nil, { spec = spec, skip = skip }
    U = boot("BestInSlot")
    SlashCmdList.BESTINSLOT("")
    local n = 0
    repeat tick(0.02); n = n + 1 until n > 3000 or not text("Working...")
end
-- The kinds listed for a slot, and the entries of all pages.
local function Listed(number)
    for _, f in ipairs(frames) do if f.slot == number and f.kind == "Button" and vis(f) then click(f) break end end
    local kinds, all = {}, {}
    for _ = 1, 30 do
        local first = rows()[1]
        for _, f in ipairs(rows()) do kinds[f.entry.item.kind] = true; all[#all + 1] = f.entry end
        local before = first and first.entry
        click(page_next())
        if not rows()[1] or rows()[1].entry == before then break end
    end
    return kinds, all
end
function page_next() for _, f in ipairs(frames) do if f.way == "Next" and vis(f) then return f end end end
local function Has(kinds, wanted) for kind in string.gmatch(wanted, "%S+") do assert(kinds[kind], "no " .. kind) end return true end

-- The skill window of a level 42 hunter: axes, daggers, polearms, staves, swords, with one and two hands. No maces.
for spec = 1, 3 do
    Open("HUNTER", spec, 42)
    local kinds = Listed(16)
    assert(Has(kinds, "Axe Dagger Polearm Staff Sword") and not kinds.Mace)
end
ok(true, "hunter, level 42, all specs: axes, daggers, polearms, staves and swords, and no maces")
local skip = {}
-- Without good one-handers a two-hander wins, and the others are still there.
for _, place in ipairs({ "One-Hand", "Main Hand", "Off Hand" }) do for _, line in ipairs(U.items[place]) do local id, _, _, _, level = U.Split(line); if tonumber(level) > 12 then skip[tonumber(id)] = true end end end
Open("HUNTER", 2, 42, skip)
local kinds, all = Listed(16)
ok(all[1].item.kind and U.SolveAll().set[17] == nil and Has(kinds, "Axe Polearm Staff Sword"), "with a two-hander in the set (" .. all[1].item.kind .. ") too")
local pair
for _, e in ipairs(all) do if e.partner and not pair then pair = e end end
ok(pair, "one-handers come with a piece for the other hand: " .. pair.item.name .. " with " .. pair.partner.name)
local last = math.huge
for i, e in ipairs(all) do if i > 1 then assert(e.worth <= last); last = e.worth end end
ok(true, "best first, over all kinds")
kinds = Listed(17)
ok(next(kinds), "the off hand is not empty beside a two-hander")
kinds = Listed(18)
ok(Has(kinds, "Bow Gun Crossbow") and not kinds.Thrown, "ranged: bows, guns and crossbows. Not thrown weapons, which their shots do not work with")
for _, c in ipairs({ { "PRIEST", 2, "Staff Mace Dagger" }, { "DRUID", 3, "Staff Mace Polearm" }, { "WARRIOR", 1, "Staff Axe Mace Sword Polearm" }, { "SHAMAN", 3, "Staff Mace Axe Dagger" }, { "MAGE", 1, "Staff Sword Dagger" } }) do
    Open(c[1], c[2], 42)
    Has(Listed(16), c[3])
end
ok(true, "priest, druid, warrior, shaman and mage: every kind that their spec uses")
-- The worth of another kind is what the set is worth with it: build the set with only that kind and compare.
Open("PRIEST", 2, 42)
kinds, all = Listed(16)
local other
for _, e in ipairs(all) do if e.other and not other then other = e end end
local set, only = U.SolveAll(), {}
for _, form in ipairs(set.forms) do for _, item in ipairs(form[1]) do if item.id ~= other.item.id then only[item.id] = true end end end
Open("PRIEST", 2, 42, only)
local best = U.SolveAll()
ok(best.set[16].id == other.item.id and math.abs(best.worth / other.worth - 1) < 0.01, string.format("%s: listed at %d, a set built around it %d", other.item.name, other.worth / 100, best.worth / 100))
-- A server with the original items. Feral staffs have attack power that only druids in their forms can use.
local prof = {}
function GetNumSkillLines() return #prof end
function GetSkillLineInfo(i) return prof[i][1], nil, nil, prof[i][2] end
local function Set(class, spec, level, plan)
    units.player.class, units.player.level = class, level
    for i = #frames, 1, -1 do if frames[i] ~= UIParent then frames[i].events, frames[i].shown, frames[i] = {}, false, nil end end
    GameTooltip.scripts, ItemRefTooltip.scripts = {}, {}
    BestInSlotDB, BestInSlotCharDB = { items = "original" }, { spec = spec, level = plan }
    U = boot("BestInSlot")
    return U.SolveAll().set[16]
end
local feral, wrong = {}, 0
for spec = 1, 3 do
    local item = Set("HUNTER", spec, 70)
    assert(item.kind == "Polearm", item.name)
end
for _, lines in pairs(U.items) do for _, line in ipairs(lines) do
    local id, name, _, _, _, _, _, _, stats = U.Split(line)
    if string.find(stats, "E%d") then feral[tonumber(id)] = name end
    if tonumber(string.match(stats, "K(%d+)") or 0) >= 200 and string.find(line, "~Staff~") and tonumber((select(6, U.Split(line)))) == 70 then wrong = wrong + 1 end
end end
local n = 0; for _ in pairs(feral) do n = n + 1 end
ok(n == 26 and feral[28658] and wrong == 0, n .. " pieces, such as Terestian's Stranglestaff, have attack power for druid forms apart from the usual")
ok(true, "hunter at 70 before the first raids: a polearm for every spec, no feral staff")
local item = Set("HUNTER", 1, 42, 70)
ok(item.id ~= 28435, "without Blacksmithing no Mooncleaver, which only its smith can wear")
prof = { { "Blacksmithing", 200 } }
item = Set("HUNTER", 1, 42, 70)
ok(item.name == "Mooncleaver", "a smith who plans for 70 gets it, though the skill is only 200 yet")
item = Set("HUNTER", 1, 70)
ok(item.name ~= "Mooncleaver", "but not at 70 with a skill of 200")
prof = {}
item = Set("DRUID", 3, 70)
ok(feral[item.id], "a bear still gets a weapon with it: " .. item.name)
-- Hunters get no weapon with spell power. Other gear may have some.
local checked, others = 0, 0
for _, which in ipairs({ "standard", "original" }) do
    for _, at in ipairs({ { 60, 5 }, { 70, 2 }, { 70, 5 }, { 80, 5 } }) do
        for spec = 1, 3 do
            Set("HUNTER", spec, at[1])
            BestInSlotDB.items = which; SlashCmdList.BESTINSLOT("items " .. which)
            BestInSlotCharDB.raid[at[1]] = at[2]
            local r = U.SolveAll()
            local function Look(part, stats) checked = checked + 1; assert(not string.find(stats, "[Whfnisc]%d"), part.name .. " " .. stats) end
            for number, item in pairs(r.set) do
                local raw = (item.base or item).raw
                if number >= 16 then Look(item, raw[1] .. raw[2]) end
            end
            for number, list in pairs(r.lists) do
                for _, item in ipairs(list) do
                    if number >= 16 then Look(item, item.raw[1] .. item.raw[2]) elseif string.find(item.raw[1], "W%d") then others = others + 1 end
                end
            end
        end
    end
end
ok(checked > 400 and others > 100, "hunters, 24 sets: no spell power on the weapons, nor on any to choose from (" .. checked .. "). Other gear with it is still there")
Set("HUNTER", 1, 70)
for _, number in ipairs({ 16, 17, 18 }) do for _, e in ipairs(U.Upgrades.List(number)) do assert(not string.find(e.item.raw[1], "[Whfnisc]%d"), e.item.name) end end
local talon; for _, line in ipairs(U.items["Main Hand"]) do if string.find(line, "~Talon of the Tempest~", 1, true) then talon = tonumber(string.match(line, "^%d+")) end end
ok(talon and not U.Upgrades.ForTip(talon), "nor under Upgrades, and Talon of the Tempest has no line in its tooltip")
item = Set("MAGE", 2, 70)
ok(string.find((item.base or item).raw[1], "W%d"), "a mage still gets it: " .. item.name)
print("ALL PASS")
