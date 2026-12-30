-- BestInSlot telling the server its set (Share.lua): the talk with mod-rift-invaders, and that the window stays as it was.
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
function GetActiveTalentGroup() return 1 end
function GetTalentTabInfo(i) return "", nil, ({ 5, 60, 6 })[i] end

units.player.class, units.player.level = "WARRIOR", 80
local U = boot("BestInSlot")
local C, D, S, W = BestInSlotCharDB, BestInSlotDB, SlashCmdList.BESTINSLOT, BestInSlotWindow
local function from(text, who) fire("CHAT_MSG_ADDON", "BISB", text, "WHISPER", who or "Me") end
local function answer(most)
    local n = #asked
    for i = 1, most or 4000 do
        tick(.01)
        if #asked > n then return asked[#asked], i end
    end
end
local function parse(line)
    local level, step, list = string.match(line or "", "^BISB:SET;(%d+);(%d+);([%d,]+):WHISPER:Me$")
    local ids = {}
    for id in string.gmatch(list or "", "%d+") do ids[#ids + 1] = tonumber(id) end
    return tonumber(level), tonumber(step), ids, list
end
-- item levels, from the lines that the addon has
local levels = {}
for _, lines in pairs(U.items) do
    for _, line in ipairs(lines) do
        local id, level = string.match(line, "^(%d+)~[^~]*~%d+~[^~]*~(%d+)")
        levels[tonumber(id)] = tonumber(level)
    end
end
local function highest(ids)
    local top = 0
    for _, id in ipairs(ids) do top = math.max(top, (assert(levels[id], id))) end
    return top
end

ok(#asked == 0, "says nothing at once")
local hello = answer(400)
ok(hello == "BISB:HELLO:WHISPER:Me", "says hello to its own character a few seconds after the loading screen")
ok(not answer(300), "and nothing more on a server without the module")
from("HELLO")
ok(not answer(300), "its own echo is no question")
from("ASK;-1", "Stranger")
ok(not answer(300), "only its own character may ask")

from("ASK;-1")
local line, frames_ = answer()
local level, step, ids, own = parse(line)
ok(level == 80 and step == 1 and #ids >= 15 and #ids <= 17, "answers with " .. #ids .. " pieces for level 80, the raid that you chose")
ok(#line <= 255 and frames_ > 5, "fits into one message, and works in small steps (" .. frames_ .. " frames)")
ok(not W.shown and U.sharing == nil, "the window stays closed, and its own settings are back")
local before = highest(ids)

from("ASK;3")
level, step, ids = parse(answer())
ok(step == 3 and highest(ids) > before, "the server's tier counts instead: item level " .. before .. " before, " .. highest(ids) .. " after Ulduar")
ok((C.raid[80] or 1) == 1, "your own choice of raid is not changed")
from("ASK;3")
local _, quick = answer()
ok(quick <= 3, "asked again, it knows the answer")

-- a plan for a higher level is yours alone
units.player.level = 60
C.level = 80
fire("PLAYER_LEVEL_UP")
from("ASK;-1")
level, step, ids = parse(answer())
ok(level == 60 and highest(ids) < 80, "planning for level 80 at level 60: the server gets the set for level 60")
C.level = 0
units.player.level = 35
from("ASK;-1")
level, step, ids = parse(answer())
ok(level == 35 and step == 0 and #ids >= 12, "while leveling: level 35, no raid step")

-- the window comes first
units.player.level = 80
fire("PLAYER_LEVEL_UP")
from("ASK;4")
tick(.01) tick(.01)
S("")
local n = #asked
repeat tick(.01) until not text("Working...")
local shown = text("Best set ")
for _ = 1, 50 do tick(.01) end
ok(#asked == n and shown and text("Best set ") == shown, "opened while it works: the window finishes its own set, and the server waits")
S("")
level, step, ids = parse(answer())
ok(step == 4 and #ids >= 15, "closed again: the server gets its set")
S("")
for _ = 1, 3 do tick(.01) end
while text("Working...") do tick(.01) end
ok(text("Best set ") == shown, "and the window shows the same as before")
S("")

S("share")
ok(D.share == false and said("off"), "/bis share turns it off")
from("ASK;-1")
ok(not answer(300), "then it does not answer")
fire("PLAYER_ENTERING_WORLD")
ok(not answer(500), "and does not say hello")
S("share")
fire("PLAYER_ENTERING_WORLD")
ok(answer(500) == "BISB:HELLO:WHISPER:Me", "on again, with the next loading screen")
print("ALL PASS")
