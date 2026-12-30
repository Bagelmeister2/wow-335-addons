-- Tells the server which pieces are in your best set, for servers with the module mod-rift-invaders: its bosses
-- can drop one of them. The addon whispers to your own character, and only the module reads it:
--
--   HELLO                       from here: the addon is there
--   ASK;step                    from the server: work out the set for this raid step, -1 for the one you chose
--   SET;level;step;id,id,...    from here: the pieces of the best set at your own level
--
-- Without the module nobody asks, and nothing is worked out.

local _, UI = ...
local Share = {}
UI.Share = Share

local PREFIX = "BISB"
local PAUSE = 3             -- seconds after a loading screen before it says hello
local db, asked, job, hello
local frame = CreateFrame("Frame")
frame:Hide()

local function Send(text) SendAddonMessage(PREFIX, text, "WHISPER", UnitName("player")) end

local function Report(result, level, step)
    local ids = {}
    for _, item in pairs(result.set) do ids[#ids + 1] = (item.base or item).id end
    table.sort(ids)
    Send("SET;" .. level .. ";" .. step .. ";" .. table.concat(ids, ","))
end

-- Does something as if the window were set to your own level and to the server's raid step.
local function AsAsked(action, ...)
    UI.sharing = asked
    local good, a, b, c = pcall(action, ...)
    UI.sharing = nil
    if not good then
        asked, job = nil, nil
        return
    end
    return a, b, c
end

local function Work(self, passed)
    if hello then
        hello = hello - passed
        if hello <= 0 then
            hello = nil
            if db.share then Send("HELLO") end
        end
    end
    if not asked then
        if not hello then self:Hide() end
        return
    end
    -- The window sets the weights for itself, so begin anew when it is done.
    if UI.Busy() then job = nil end
    if not job then
        local result, level, step = AsAsked(UI.Solved)
        if result then
            asked = nil
            Report(result, level, step)
        end
        if not asked or UI.Busy() then return end
    end
    job = job or coroutine.create(UI.SolveAll)
    AsAsked(function()
        local good, found = coroutine.resume(job, coroutine.yield)
        assert(good, found)
        if coroutine.status(job) == "dead" then
            job = nil
            UI.Solved(found)
        end
    end)
end

-- Something changed that the set depends on.
function Share.Again() job = nil end

frame:SetScript("OnUpdate", Work)
frame:SetScript("OnEvent", function(self, event, prefix, text, _, sender)
    if event == "PLAYER_LOGIN" then
        db = BestInSlotDB       -- BestInSlot.lua has filled it by now
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("CHAT_MSG_ADDON")
        hello = PAUSE           -- the loading screen of the login can be over already
        self:Show()
    elseif event == "PLAYER_ENTERING_WORLD" then
        hello = PAUSE
        self:Show()
    elseif prefix == PREFIX and sender == UnitName("player") and db.share then
        local step = tonumber(string.match(text, "^ASK;(%-?%d+)$") or "")
        if step then
            asked, job = { step = step >= 1 and step or nil }, nil
            self:Show()
        end
    end
end)
frame:RegisterEvent("PLAYER_LOGIN")
