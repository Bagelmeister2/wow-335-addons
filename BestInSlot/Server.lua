-- Which gear the server has. With the module Individual Progression, items of level 60 and 70 have the
-- stats, sources and quests from before Wrath of the Lich King. Original.lua holds those that differ.
-- The addon asks the server for a few such items and takes the list that fits the answer.

local _, UI = ...
local Server = {}
UI.Server = Server

-- How much of a spec's spell damage is of each school: h holy, f fire, n nature, i frost, s shadow,
-- c arcane. Damage of one school does nothing for heals, so healers have none. The halves and fifths
-- are estimates from the spells that each spec casts most up to level 70.
local SCHOOLS = {
    PALADIN = { nil, { h = 1 }, { h = 1 } },
    PRIEST = { nil, nil, { s = 1 } },
    SHAMAN = { { n = 0.8, f = 0.2 }, { n = 0.6, f = 0.4 } },
    MAGE = { { c = 1 }, { f = 1 }, { i = 1 } },
    WARLOCK = { { s = 1 }, { s = 0.8, f = 0.2 }, { f = 0.8, s = 0.2 } },
    DRUID = { { c = 0.5, n = 0.5 } },
}
local TRIES, PAUSE = 10, 2      -- how often and how many seconds apart it asks

local standard                  -- the list of Items.lua: items and places

function Server.Schools(class, spec)
    return UI.isOriginal and SCHOOLS[class] and SCHOOLS[class][spec] or {}
end

-- The standard list with the other lines in place of its own.
local function Merge()
    local own, places, gone = {}, {}, {}
    for i, place in ipairs(standard.places) do places[i] = place end
    local first = #places
    for i, place in ipairs(UI.original.places) do places[first + i] = place end
    for _, id in ipairs(UI.original.gone) do gone[id] = true end
    for slot, lines in pairs(UI.original.items) do
        own[slot] = {}
        for _, line in ipairs(lines) do
            gone[tonumber(string.match(line, "^%d+"))] = true
            local text, place = string.match(line, "^(.*~)(%d+)$")
            table.insert(own[slot], text .. place + first)
        end
    end
    local items = {}
    for slot, lines in pairs(standard.items) do
        items[slot] = own[slot] or {}
        for _, line in ipairs(lines) do
            if not gone[tonumber(string.match(line, "^%d+"))] then table.insert(items[slot], line) end
        end
    end
    return { items = items, places = places }
end

-- Takes one of the lists. Returns true if it was the other one before.
function Server.Use(which)
    which = which == true
    if which == (UI.isOriginal or false) then return false end
    standard = standard or { items = UI.items, places = UI.places }
    if which then UI.original.list = UI.original.list or Merge() end
    local list = which and UI.original.list or standard
    UI.items, UI.places, UI.isOriginal = list.items, list.places, which
    return true
end

-- What the server says: true for original, false for standard, nil if it has not answered yet.
local function Answer(names)
    for _, test in ipairs(UI.original.tests) do
        local id, code, usual, before = unpack(test)
        local stats = GetItemInfo(id) and GetItemStats("item:" .. id)
        local amount = stats and stats[names[code][2]]
        if amount == before then return true end
        if amount == usual then return false end
    end
end

-- Asks until there is an answer. A tooltip fetches an item that this client has not seen yet.
function Server.Ask(names, tooltip, done)
    local frame, tries, wait = CreateFrame("Frame"), 0, 0
    frame:SetScript("OnUpdate", function(self, passed)
        wait = wait - passed
        if wait > 0 then return end
        local answer = Answer(names)
        if answer ~= nil or tries >= TRIES then
            self:Hide()
            if answer ~= nil then done(answer) end
            return
        end
        tries, wait = tries + 1, PAUSE
        for _, test in ipairs(UI.original.tests) do
            tooltip:SetOwner(UIParent, "ANCHOR_NONE")
            tooltip:SetHyperlink("item:" .. test[1])
        end
    end)
end
