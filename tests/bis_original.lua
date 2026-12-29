-- BestInSlot on a server with the items of level 60 and 70 as they once were (Individual Progression):
-- how it finds out, and what you can set. bis_original_sets.lua looks at the sets.
local root = ...
assert(loadfile(root .. "/tests/kit.lua"))(root)
local MM = getmetatable(UIParent).__index
for _, m in ipairs({ "SetBlendMode", "SetVertexColor", "SetTexCoord", "SetUnit", "Undress", "TryOn", "SetRotation" }) do MM[m] = function() end end
function GetInventorySlotInfo() return 1, "x" end
function GetTalentTabInfo(i) return "", nil, i == 1 and 51 or 0 end
function GetActiveTalentGroup() return 1 end
function GetNumSkillLines() return 0 end
function GetItemCount() return 0 end

-- A server that answers after a while. Its amounts are written down here on purpose, not read from the addon:
-- Blademaster Leggings, Warstrife Leggings and Embrace of the Wind Serpent before and after the module.
local STANDARD = { [12963] = { ITEM_MOD_AGILITY_SHORT = 24 }, [11821] = { ITEM_MOD_AGILITY_SHORT = 24 }, [12462] = { ITEM_MOD_SPIRIT_SHORT = 12 } }
local ORIGINAL = { [12963] = { ITEM_MOD_AGILITY_SHORT = 5 }, [11821] = { ITEM_MOD_AGILITY_SHORT = 6 }, [12462] = { ITEM_MOD_SPIRIT_SHORT = 30 } }
local server, answers, asked
local info = GetItemInfo
function GetItemInfo(x)
    local id = tonumber(string.match(tostring(x), "(%d+)"))
    if STANDARD[id] then if answers then return "x", "l", 3, 60 end return end
    return info(x)
end
function GetItemStats(link) return server[tonumber(string.match(link, "item:(%d+)"))] or {} end
local hyperlink = MM.SetHyperlink
function MM:SetHyperlink(link)
    if STANDARD[tonumber(string.match(link, "item:(%d+)"))] then asked = asked + 1 end
    return hyperlink(self, link)
end

local shared, W
local function Boot(which, class, level, db)
    server, answers, asked = which, false, 0
    for i = #frames, 1, -1 do frames[i] = nil end
    units.player.class, units.player.level = class, level
    BestInSlotDB, BestInSlotCharDB = db, { spec = 1 }
    shared = boot("BestInSlot")
    W = BestInSlotWindow
end
local slash = function(text) SlashCmdList.BESTINSLOT(text) end
local function Wait() for _ = 1, 3000 do tick(0.02) if not text("Working...") then return end end error("never done") end
local function Later(seconds) for _ = 1, seconds * 10 do tick(0.1) end end
local function Lines() local n = 0 for _, lines in pairs(shared.items) do n = n + #lines end return n end
local function Neck()         -- item -> its rank among the necklaces
    Wait()
    for _, f in ipairs(frames) do if f.slot == 2 and f.kind == "Button" and vis(f) then click(f) end end
    local ranks, n = {}, 0
    for _ = 1, 7 do
        for _, f in ipairs(rows()) do n = n + 1 ranks[f.entry.item.id] = ranks[f.entry.item.id] or n end
        for _, f in ipairs(frames) do if f.way == "Next" and vis(f) then f.scripts.OnClick(f) break end end
    end
    return ranks
end

local DARK, MAYE = 18691, 14558         -- Dark Advisor's Pendant, Lady Maye's Pendant
Boot(ORIGINAL, "PRIEST", 60, { world = true })
local usual = Lines()
slash("")
local ranks = Neck()
ok(not shared.isOriginal and ranks[DARK] < ranks[MAYE], "before the server has answered: the standard list, where Dark Advisor's Pendant has 16 spell power")
Later(5)
ok(asked >= 6 and not shared.isOriginal, "asks again while there is no answer: " .. asked .. " tooltips")
answers = true
Later(3)
ok(shared.isOriginal and BestInSlotDB.realms.Home == true and text("Original level 60 and 70 items."), "then takes the original list, remembers it for this server and says so")
ranks = Neck()
ok(ranks[MAYE] and (not ranks[DARK] or ranks[MAYE] < ranks[DARK]), "Lady Maye's Pendant is number " .. ranks[MAYE] .. " for a Discipline priest, Dark Advisor's Pendant " .. (ranks[DARK] and "number " .. ranks[DARK] or "is not in the list"))
ok(Lines() == usual - #shared.original.gone + 301, "with " .. Lines() .. " items instead of " .. usual)
local count = asked
Later(30)
ok(asked == count, "and does not ask any more")
for _, step in ipairs({ "Molten Core", "Blackwing Lair", "Zul'Gurub", "Ahn'Qiraj", "Naxxramas" }) do click("Getting ready for: " .. step) end
ok(btn("After every raid"), "Naxxramas is the fifth raid of level 60")
slash("items standard")
Wait()
ok(not shared.isOriginal and said("standard items, set by you") and not text("Original level") and Lines() == usual, "/bis items standard goes back")
click("After every raid")
for _, step in ipairs({ "Molten Core", "Blackwing Lair", "Zul'Gurub", "Ahn'Qiraj" }) do click("Getting ready for: " .. step) end
ok(btn("After every raid"), "without Naxxramas")
slash("items original")
ok(shared.isOriginal and said("original items, set by you"), "/bis items original")
slash("items auto")
ok(shared.isOriginal and said("as this server has them"), "/bis items auto")
slash("items")
ok(shared.isOriginal and said("original items, as this server has them"), "/bis items says what is used")
slash("ranks")
ok(BestInSlotDB.ranks and said("gear that needs a PvP rank on"), "/bis ranks")

Boot(ORIGINAL, "PRIEST", 60, { realms = { Home = true } })
ok(shared.isOriginal, "the next time it starts with what this server had")
server, answers = STANDARD, true
Later(3)
ok(not shared.isOriginal and BestInSlotDB.realms.Home == false, "and corrects itself if the server has changed")
Boot(STANDARD, "PRIEST", 60, nil)
answers = true
Later(3)
ok(not shared.isOriginal and Lines() == usual and BestInSlotDB.realms.Home == false, "a server without the module keeps the standard list")
Boot(ORIGINAL, "PRIEST", 60, nil)
Later(60)
ok(not shared.isOriginal and asked == 30, "without any answer it stops after ten tries")
print("ALL PASS")
