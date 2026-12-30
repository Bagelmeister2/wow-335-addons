-- Better gear for one slot at a time, against what you wear now: the view "Upgrades" and the line in item tooltips.
-- It has the weights and caps of the best set, but always for your own level. Each piece is put in the place of yours,
-- and the gain is that of everything you wear together. So hit past the cap adds nothing here either.

local _, UI = ...
local Core, Solver = UI.Core, UI.Solver
local Upgrades = {}
UI.Upgrades = Upgrades

local FILTERS = { { "Small group", "DVCQW" }, { "Everything", "DRVTCQWP" }, { "Dungeons", "D" }, { "Quests", "Q" }, { "Vendors, for gold", "V" },
    { "Vendors, for tokens", "T" }, { "Crafted", "C" }, { "Raids", "R" } }
local AHEAD = { 0, 5, 10, 80 }
local function AheadText(ahead) return ahead == 0 and "Usable now" or ahead == 80 and "Any level" or "Up to " .. ahead .. " levels ahead" end
local MOST = 100
local TWINS = { [11] = 12, [12] = 11, [13] = 14, [14] = 13 }
local PLACES = { [1] = "Head", [2] = "Neck", [3] = "Shoulder", [15] = "Back", [5] = "Chest", [9] = "Wrist", [10] = "Hands", [6] = "Waist", [7] = "Legs", [8] = "Feet",
    [11] = "Finger", [12] = "Finger", [13] = "Trinket", [14] = "Trinket" }
local ORDER = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 13, 16, 17, 18 }

local settings                      -- chardb.upgrades: filter and ahead
local wear                          -- what you wear, rated, until something changes
local found, tips = {}, {}          -- finished lists by slot, and finished tooltips by item

function Upgrades.Forget()
    wear = nil
    wipe(found)
    wipe(tips)
end

local function Lines(place)
    local lines, pvp = UI.items[place] or {}, UI.pvp and UI.pvp.items[place]
    if not pvp then return lines end
    local all = {}
    for i, line in ipairs(lines) do all[i] = line end
    for _, line in ipairs(pvp) do all[#all + 1] = line end
    return all
end

-- What Core.Now sets while it works: which sources count, how many levels ahead, and the only item to look at.
local function Listing()
    local letters = FILTERS[settings.filter][2]
    return { ahead = AHEAD[settings.ahead], lines = Lines, allow = function(from)
        for source in string.gmatch(from, "(%u)%d+") do
            if string.find(letters, source, 1, true) and (source ~= "P" or Core.Ranks()) then return true end
        end
        return false
    end }
end

-- Your gear by slot, each with its gems. Enchants are kept apart, because the next piece can have the same one.
local function Wear()
    if wear then return wear end
    local caps = Core.Caps()
    wear = { parts = {}, enchants = {}, ids = {}, own = Core.Professions(), two = Core.WearsTwoHander() }
    local all = {}
    for number = 1, 18 do
        local link = number ~= 4 and GetInventoryItemLink("player", number)
        if link then
            wear.ids[number] = Core.LinkID(link)
            wear.parts[number] = {}
            for _, part in ipairs(Core.RateWorn(link, number)) do
                all[#all + 1] = part
                if part.enchant then wear.enchants[number] = part else table.insert(wear.parts[number], part) end
            end
        end
    end
    local totals
    wear.worth, totals = Solver.Worth(all, caps)
    wear.prices = {}
    for k, cap in ipairs(caps) do wear.prices[k] = totals[k] < cap.amount and cap.before or cap.after end
    wear.gems = Core.ReadGems(wear.own)
    wear.fit = Solver.Fitter(wear.prices, wear.gems, caps)
    return wear
end

-- A function that says what everything is worth with other pieces in these slots. Slots without a piece stay empty.
local function Swap(...)
    local caps, out, sum, rest = Core.Caps(), {}, { b = 0, c = {} }, {}
    local slots = { ... }
    for _, number in ipairs(slots) do out[number] = true end
    for k = 1, #caps do sum.c[k] = 0 end
    local function Add(part)
        if part.item.pulse then
            rest[#rest + 1] = part
            return
        end
        sum.b = sum.b + part.item.b
        for k = 1, #caps do sum.c[k] = sum.c[k] + part.item.c[k] end
    end
    for number, parts in pairs(wear.parts) do
        if not out[number] then
            for _, part in ipairs(parts) do Add(part) end
            if wear.enchants[number] then Add(wear.enchants[number]) end
        end
    end
    return function(...)
        local state = { { item = sum } }
        for _, part in ipairs(rest) do state[#state + 1] = part end
        for i, number in ipairs(slots) do
            local item = select(i, ...)
            if item then
                state[#state + 1] = { item = item }
                if wear.enchants[number] then state[#state + 1] = wear.enchants[number] end
            end
        end
        return (Solver.Worth(state, caps))
    end
end

local function Price(item)
    local v = item.b
    for k, price in ipairs(wear.prices) do v = v + price * item.c[k] end
    return v
end

local function Best(items)
    local best, most
    for _, item in ipairs(items) do
        local made = wear.fit(item)
        local v = Price(made)
        if not most or v > most then best, most = made, v end
    end
    return best
end

-- Every piece for a slot with what it would add. partner = the piece that has to come with it, for a hand that your two-hander fills.
local function Candidates(number)
    Wear()
    local entries, byID = {}, {}
    local function Try(items, worth, partner)
        for _, item in ipairs(items) do
            local worn = false
            for _, id in pairs(wear.ids) do worn = worn or id == item.id end
            if not worn then
                local made = wear.fit(item)
                local gain = worth(made) - wear.worth
                local entry = byID[item.id]
                if not entry then
                    entry = { item = item, gain = gain, partner = partner }
                    byID[item.id], entries[#entries + 1] = entry, entry
                elseif gain > entry.gain then
                    entry.gain, entry.partner = gain, partner
                end
            end
        end
    end
    if PLACES[number] then
        local items = Core.Read(PLACES[number], 0, wear.own, nil, {})
        Try(items, Swap(number))
        if TWINS[number] then Try(items, Swap(TWINS[number])) end
    elseif number == 18 then
        Try(Core.Read("Relic", 0, wear.own, nil, Core.Read("Ranged", 3, wear.own, nil, {})), Swap(18))
    else
        for _, form in ipairs(Core.Forms(wear.own)) do
            local main, off = form[1], form[2]
            local both = Swap(16, 17)
            if #off == 0 then
                if number == 16 then Try(main, both) end        -- a two-hander, or a hand that stays empty
            elseif number == 16 then
                local partner = not wear.ids[17] and Best(off) or nil
                if partner then Try(main, function(item) return both(item, partner) end, partner) else Try(main, Swap(16)) end
            else
                local needs = not wear.ids[16] or wear.two and not Core.TwoInOneHand()
                local partner = needs and Best(main) or nil
                if partner then Try(off, function(item) return both(partner, item) end, partner) else Try(off, Swap(17)) end
            end
        end
    end
    return entries
end

-- The best pieces for a slot, most gain first.
function Upgrades.List(number)
    number = number == 12 and 11 or number == 14 and 13 or number
    if found[number] then return found[number] end
    local list = {}
    Core.Now(Listing(), function()
        for _, entry in ipairs(Candidates(number)) do
            if entry.gain > 1e-6 then
                entry.percent = wear.worth > 0 and entry.gain / wear.worth * 100 or nil
                entry.upgrade = true
                list[#list + 1] = entry
            end
        end
    end)
    table.sort(list, function(a, b)
        if a.gain ~= b.gain then return a.gain > b.gain end
        return a.item.id < b.item.id
    end)
    for i = #list, MOST + 1, -1 do list[i] = nil end
    found[number] = list
    return list
end

-- The best one of every slot that is worked out, and the next slot to work out.
function Upgrades.Overview()
    local list = {}
    for _, number in ipairs(ORDER) do
        local first = found[number] and found[number][1]
        if first then list[#list + 1] = { item = first.item, gain = first.gain, percent = first.percent, partner = first.partner, upgrade = true, slot = number } end
    end
    table.sort(list, function(a, b) return a.gain > b.gain or a.gain == b.gain and a.slot < b.slot end)
    return list
end
function Upgrades.Next()
    for _, number in ipairs(ORDER) do
        if not found[number] then return number end
    end
end

function Upgrades.GainText(entry)
    if not entry.percent then return "new" end
    return string.format(math.abs(entry.percent) < 0.05 and "%+.2f%%" or "%+.1f%%", entry.percent)
end

---------------------------------------------------------------------------
-- Drop-down lists
---------------------------------------------------------------------------

function Upgrades.Setup(chardb)
    chardb.upgrades = chardb.upgrades or {}
    settings = chardb.upgrades
    settings.filter = FILTERS[settings.filter or 0] and settings.filter or 1
    settings.ahead = AHEAD[settings.ahead or 0] and settings.ahead or 1
end
function Upgrades.Filters()
    return FILTERS, settings.filter, function(number)
        settings.filter = number
        Upgrades.Forget()
    end
end
function Upgrades.Aheads()
    local texts = {}
    for i, ahead in ipairs(AHEAD) do texts[i] = AheadText(ahead) end
    return texts, settings.ahead, function(number)
        settings.ahead = number
        Upgrades.Forget()
    end
end
function Upgrades.Labels() return "From: " .. FILTERS[settings.filter][1], AheadText(AHEAD[settings.ahead]) end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------

-- What an item would add in its best slot, whatever its source and level. false for one that you wear or cannot use.
local function ForTip(id)
    if tips[id] ~= nil then return tips[id] end
    tips[id] = false
    local line, place = Core.Line(id)
    if not line then return false end
    for number = 1, 18 do
        if GetInventoryItemLink("player", number) and Core.LinkID(GetInventoryItemLink("player", number)) == id then return false end
    end
    local best
    Core.Now({ ahead = 80, line = line, place = place, lines = Lines, allow = function() return true end }, function()
        local slots = { 16, 17 }
        for number, name in pairs(PLACES) do
            if name == place then slots = { number } end        -- of a pair, either finds the better slot
        end
        if place == "Ranged" or place == "Relic" then slots = { 18 } end
        for _, number in ipairs(slots) do
            for _, entry in ipairs(Candidates(number)) do
                if entry.item.id == id and (not best or entry.gain > best.gain) then best = entry end
            end
        end
        if best then best.percent = wear.worth > 0 and best.gain / wear.worth * 100 or nil end
    end)
    tips[id] = best or false
    return tips[id]
end
Upgrades.ForTip = ForTip

local labelled = {}
function Upgrades.HookTooltips(on)
    for _, name in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
        local tooltip = _G[name]
        tooltip:HookScript("OnTooltipSetItem", function(self)
            if labelled[self] or not on() then return end
            local _, link = self:GetItem()
            local id = Core.LinkID(link)
            local entry = id and ForTip(id)
            if not entry then return end
            labelled[self] = true
            local better = entry.gain > 1e-6
            self:AddDoubleLine("BestInSlot, " .. Core.SpecName(), Upgrades.GainText(entry), 0.29, 0.64, 1, better and 0.25 or 1, better and 1 or 0.4, better and 0.25 or 0.4)
            self:Show()
        end)
        tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
    end
end
