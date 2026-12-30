-- Finds the best whole set of gear, for BestInSlot. Pure arithmetic, no game functions.
--
-- Every item has a value b, and amounts c[1..n] of the stats that have a cap. A set is worth
--   the sum of b + for each capped stat: before * amount up to the cap + after * amount above it.
-- With one price between "after" and "before" for each capped stat, every slot can be solved on
-- its own, and the result is never less than the best possible worth. The prices are moved until
-- that limit is as low as it gets. Then items are swapped, one and two at a time, until nothing helps.
--
-- Items with sockets also have g, the colors of their sockets, extra for sockets of any color, meta, and
-- bonus for filling every socket with its color. At given prices the best gems of an item are easy to
-- find: either the best gem everywhere, or the best of each color together with the bonus.
-- Enchants are items of their own, in slots of their own, but only count on a slot with an item. An item
-- that is worth nothing by itself is used if its enchant is worth something.
-- Of the rewards of one quest you can choose one. Items that share a choice are never in a set together.

local _, UI = ...
local Solver = {}
UI.Solver = Solver

-- A trinket can give much of a capped stat for a moment. In c is what that comes to on average, but while it runs, less
-- is needed to reach the cap. pulses = { { amount, share of the time }, ... }. Returns how much of the total is wasted on average.
local function Capped(total, amount, pulses, i)
    if i == 0 then return math.min(total, amount) end
    local much, share = pulses[i][1], pulses[i][2]
    return share * Capped(total + much, amount, pulses, i - 1) + (1 - share) * Capped(total, amount, pulses, i - 1)
end
local function Wasted(total, amount, pulses, count)
    local always, peak = total, total
    for i = 1, count do
        always = always - pulses[i][1] * pulses[i][2]
        peak = peak + pulses[i][1] * (1 - pulses[i][2])
    end
    if count == 0 or peak <= amount then return 0 end
    return math.min(total, amount) - Capped(always, amount, pulses, count)
end

-- caps.pulse is the number of the cap that the pulses of items are for.
local function Worth(state, caps)
    local worth, totals = 0, {}
    local pulse, pulses = caps.pulse, {}
    for k = 1, #caps do totals[k] = 0 end
    for i = 1, #state do
        local item = state[i].item
        if item then
            worth = worth + item.b
            for k = 1, #caps do totals[k] = totals[k] + item.c[k] end
            if pulse and item.pulse then pulses[#pulses + 1] = item.pulse end
        end
    end
    for k, cap in ipairs(caps) do
        worth = worth + cap.before * math.min(totals[k], cap.amount) + cap.after * math.max(totals[k] - cap.amount, 0)
    end
    local wasted = pulse and Wasted(totals[pulse], caps[pulse].amount, pulses, #pulses) or 0
    if wasted > 0 then worth = worth - (caps[pulse].before - caps[pulse].after) * wasted end
    return worth, totals, wasted
end
Solver.Worth, Solver.Wasted = Worth, Wasted

-- Two items that cannot be worn together: the same one, or two of a group that allows one.
local function Clash(a, b) return a and b and a.key == b.key and (a.only or b.only) end

-- An item together with its gems. Everything else about it is read from the item.
local function Filled(item, gems, caps, meta)
    local made = setmetatable({ b = item.b, c = {}, gems = gems, base = item }, { __index = item })
    for k = 1, #caps do made.c[k] = item.c[k] end
    local function Add(part)
        made.b = made.b + part.b
        for k = 1, #caps do made.c[k] = made.c[k] + part.c[k] end
    end
    local fits = #item.g > 0 and #gems >= #item.g
    for i, gem in ipairs(gems) do
        Add(gem)
        if i <= #item.g and not string.find(gem.colors, string.sub(item.g, i, i), 1, true) then fits = false end
    end
    if fits and item.bonus then Add(item.bonus) end
    if item.meta and meta then Add(meta) end
    made.fits = fits
    return made
end
Solver.Filled = Filled

local function Price(part, prices)
    local v = part.b
    for k = 1, #prices do v = v + prices[k] * part.c[k] end
    return v
end

-- The best gem at these prices for any socket, and for each color.
local function BestGems(gems, prices)
    local best = { any = { v = 0 }, R = { v = 0 }, Y = { v = 0 }, B = { v = 0 } }
    for _, gem in ipairs(gems and gems.list or {}) do
        local v = Price(gem, prices)
        if v > best.any.v then best.any = { v = v, gem = gem } end
        for color in string.gmatch(gem.colors, "%u") do
            if v > best[color].v then best[color] = { v = v, gem = gem } end
        end
    end
    best.meta = gems and gems.meta and Price(gems.meta, prices) or 0
    return best
end

-- What an item with its best gems is worth, and whether that means matching the colors.
local function Rate(item, prices, best)
    local v = Price(item, prices)
    local g = item.g
    if not g then return v end
    if item.meta then v = v + best.meta end
    v = v + (item.extra or 0) * best.any.v
    if g == "" then return v end
    local match = item.bonus and Price(item.bonus, prices) or 0
    for i = 1, #g do match = match + best[string.sub(g, i, i)].v end
    if match >= #g * best.any.v then return v + match, true end
    return v + #g * best.any.v, false
end

-- The item with the gems that Rate counted on.
local function Fit(item, prices, best, caps, meta)
    if not item or not item.g then return item end
    local _, match = Rate(item, prices, best)
    local gems = {}
    for i = 1, #item.g do gems[i] = (match and best[string.sub(item.g, i, i)] or best.any).gem end
    for _ = 1, item.extra or 0 do gems[#gems + 1] = best.any.gem end
    return Filled(item, gems, caps, meta)
end

-- For many items at the same prices: a function that gives an item its best gems.
function Solver.Fitter(prices, gems, caps)
    local best = BestGems(gems, prices)
    return function(item) return Fit(item, prices, best, caps, gems and gems.meta) end
end

-- Drops items that others beat in everything. For pairs of slots, two different ones must beat it.
-- Only items with the same sockets are compared, because gems can turn the tables.
local PruneAlike
function Solver.Prune(items, caps, wanted)
    local kinds, order, kept = {}, {}, {}
    for _, item in ipairs(items) do
        local kind = item.g and item.g .. (item.meta and "M" or "") .. (item.bonusKey or "") or ""
        if not kinds[kind] then
            kinds[kind] = {}
            order[#order + 1] = kind
        end
        table.insert(kinds[kind], item)
    end
    for _, kind in ipairs(order) do
        for _, item in ipairs(PruneAlike(kinds[kind], caps, wanted)) do kept[#kept + 1] = item end
    end
    return kept
end

function PruneAlike(items, caps, wanted)
    local sorted, kept = {}, {}
    for i, item in ipairs(items) do sorted[i] = item end
    table.sort(sorted, function(x, y)
        if x.b ~= y.b then return x.b > y.b end
        for k = 1, #caps do
            if x.c[k] ~= y.c[k] then return x.c[k] > y.c[k] end
        end
        if x.b == 0 and x.level ~= y.level then return (x.level or 0) > (y.level or 0) end
        return x.id < y.id
    end)
    for _, item in ipairs(sorted) do
        local beaten, by = 0, nil
        for _, other in ipairs(kept) do
            local better = other.key ~= by
            for k = 1, #caps do
                if other.c[k] < item.c[k] then
                    better = false
                    break
                end
            end
            if caps.pulse and other.pulse and not item.pulse then better = false end
            if better then
                beaten, by = beaten + 1, other.key
                if beaten >= wanted then break end
            end
        end
        if beaten < wanted then kept[#kept + 1] = item end
    end
    return kept
end

-- The best two items and their worth, each with what the slot's enchant adds. Pieces that are worth nothing
-- are left out, unless the slot must be filled.
local function Top(items, prices, gems, enchant, must)
    local best, value, second, secondValue = nil, must and -math.huge or 0, nil, 0
    for _, item in ipairs(items) do
        local v = Rate(item, prices, gems) + (enchant or 0)
        if v > value then
            if best and best.key ~= item.key then second, secondValue = best, value end
            best, value = item, v
        elseif v > secondValue and best and item.key ~= best.key then
            second, secondValue = item, v
        end
    end
    return best, best and value or 0, second, secondValue
end

-- The best set at these prices, and the limit on what any set can be worth.
local function Priced(problem, prices)
    local state, limit, caps, gems = {}, 0, problem.caps, BestGems(problem.gems, prices)
    local meta = problem.gems and problem.gems.meta
    local function Fitted(item) return Fit(item, prices, gems, caps, meta) end
    local enchants, filled = {}, {}
    for _, group in ipairs(problem.groups) do
        local slot = group.slots[1]
        if type(slot) == "string" then
            local item, value = Top(group.items, prices, gems)
            enchants[tonumber(string.sub(slot, 2))] = { item, value }
        end
    end
    for _, group in ipairs(problem.groups) do
        local first = group.slots[1]
        if type(first) == "string" then     -- its worth is already in that of the slot
            local place = filled[tonumber(string.sub(first, 2))]
            state[#state + 1] = { items = group.items, item = place and place.item and Top(group.items, prices, gems) or nil, slot = first, on = place }
        elseif group.forms then             -- weapons: several ways to fill both hands
            local most, one, two, form = -1, nil, nil, nil
            for _, f in ipairs(group.forms) do
                local e, ev = Top(f[3] or {}, prices, gems)     -- enchants for both hands
                local h, hv = Top(f[4] or {}, prices, gems)
                local a, av, a2, a2v = Top(f[1], prices, gems, ev)
                local b, bv, b2, b2v = Top(f[2] or {}, prices, gems, hv)
                local value = av + bv
                if Clash(a, b) then
                    if a2v + bv >= av + b2v then a, value = a2, a2v + bv else b, value = b2, av + b2v end
                end
                if value > most then most, one, two, form = value, a, b, { f, a and e, b and h } end
            end
            limit = limit + most
            state[#state + 1] = { items = form[1][1], item = Fitted(one), slot = group.slots[1], form = form[1] }
            state[#state + 1] = { items = form[1][2] or {}, item = Fitted(two), slot = group.slots[2] }
            state[#state - 1].mate, state[#state].mate = state[#state], state[#state - 1]
            local hands = { state[#state - 1], state[#state] }
            for hand = 1, 2 do
                if form[1 + hand] then state[#state + 1] = { items = form[1][2 + hand], item = form[1 + hand], slot = "e" .. group.slots[hand], on = hands[hand] } end
            end
        else
            local enchant = enchants[first]
            local a, av, b, bv = Top(group.items, prices, gems, enchant and enchant[2], group.must)
            limit = limit + av
            state[#state + 1] = { items = group.items, item = Fitted(a), slot = first }
            filled[first] = state[#state]
            if group.slots[2] then
                limit = limit + bv
                state[#state + 1] = { items = group.items, item = Fitted(b), slot = group.slots[2] }
                filled[group.slots[2]] = state[#state]
                state[#state - 1].mate, state[#state].mate = state[#state], state[#state - 1]
            end
        end
    end
    for k, cap in ipairs(problem.caps) do limit = limit + (cap.before - prices[k]) * cap.amount end
    return state, limit
end

local function Allowed(place, item) return not (place.mate and Clash(item, place.mate.item)) and (not place.on or place.on.item ~= nil) end

local function Improve(state, caps, pause)
    local n, count = #caps, 0
    local function Value(totals)
        local v = 0
        for k = 1, n do
            local cap, t = caps[k], totals[k]
            v = v + (t < cap.amount and cap.before * t or cap.before * cap.amount + cap.after * (t - cap.amount))
        end
        return v
    end
    -- What the pulses of all places but two cost, together with those of two items.
    local pulse, pulses = caps.pulse, {}
    local steep = pulse and caps[pulse].before - caps[pulse].after or 0
    local function Cost(total, i, j, x, y)
        local count = 0
        for m = 1, #state do
            local item = state[m].item
            if m == i then item = x elseif m == j then item = y end
            if item and item.pulse then
                count = count + 1
                pulses[count] = item.pulse
            end
        end
        return count > 0 and steep * Wasted(total, caps[pulse].amount, pulses, count) or 0
    end
    local none = { b = 0, c = {}, key = "" }
    for k = 1, n do none.c[k] = 0 end
    local again = true
    while again do
        again = false
        local _, totals = Worth(state, caps)
        local now, try = Value(totals) - (pulse and Cost(totals[pulse]) or 0), {}
        for i = 1, #state do
            local p = state[i]
            for j = i, #state do
                local q, best, bestP, bestQ = state[j], 1e-6, nil, nil
                for _, x in ipairs(p.try) do
                    local old, oldQ = p.item or none, q.item or none
                    if j == i then
                        for k = 1, n do try[k] = totals[k] - old.c[k] + x.c[k] end
                        local gain = x.b - old.b + Value(try) - now
                        if pulse and gain > best then gain = gain - Cost(try[pulse], i, i, x) end
                        if gain > best and Allowed(p, x) then best, bestP = gain, x end
                    elseif x ~= p.item then
                        for _, y in ipairs(q.try) do
                            for k = 1, n do try[k] = totals[k] - old.c[k] + x.c[k] - oldQ.c[k] + y.c[k] end
                            local gain = x.b - old.b + y.b - oldQ.b + Value(try) - now
                            if pulse and gain > best then gain = gain - Cost(try[pulse], i, j, x, y) end
                            if gain > best then
                                local fits
                                if p.mate == q then fits = not Clash(x, y) else fits = Allowed(p, x) and Allowed(q, y) end
                                if fits then best, bestP, bestQ = gain, x, y end
                            end
                        end
                    end
                end
                if bestP then
                    p.item = bestP
                    if bestQ then q.item = bestQ end
                    _, totals = Worth(state, caps)
                    now, again = Value(totals) - (pulse and Cost(totals[pulse]) or 0), true
                end
                count = count + 1
                if pause and count % 15 == 0 then pause() end
            end
        end
    end
    return state
end

-- The items worth trying in each slot: the best at these prices, with gems chosen at these prices and at the
-- lowest and highest price of each capped stat. A full comparison of everything would take minutes.
local function Shortlist(state, problem, prices)
    local caps, meta = problem.caps, problem.gems and problem.gems.meta
    local sets = { { prices, BestGems(problem.gems, prices) } }
    if problem.gems then
        for k, cap in ipairs(caps) do
            for _, price in ipairs({ cap.before, cap.after }) do
                local other = {}
                for n = 1, #caps do other[n] = n == k and price or prices[n] end
                sets[#sets + 1] = { other, BestGems(problem.gems, other) }
            end
        end
    end
    local done = {}
    for _, place in ipairs(state) do
        if not done[place.items] then
            local sorted, try, seen = {}, {}, {}
            for _, item in ipairs(place.items) do sorted[#sorted + 1] = { item, (Rate(item, prices, sets[1][2])) } end
            table.sort(sorted, function(a, b) return a[2] > b[2] or a[2] == b[2] and a[1].id < b[1].id end)
            for i = 1, math.min(#sorted, 14) do
                local item = sorted[i][1]
                for n = 1, item.g and #sets or 1 do
                    local made = Fit(item, sets[n][1], sets[n][2], caps, meta)
                    local key = item.id .. ":"
                    for _, gem in ipairs(made and made.gems or {}) do key = key .. gem.id .. "," end
                    if not seen[key] then
                        seen[key] = true
                        try[#try + 1] = made
                    end
                end
            end
            done[place.items] = try
        end
        place.try = done[place.items]
    end
end

local function Copy(state)
    local new = {}
    for i, place in ipairs(state) do new[i] = { items = place.items, try = place.try, item = place.item, slot = place.slot, form = place.form } end
    for i, place in ipairs(state) do
        for j, other in ipairs(state) do
            if place.mate == other then new[i].mate = new[j] end
            if place.on == other then new[i].on = new[j] end
        end
    end
    return new
end

-- problem = { groups = { { slots, items, must } or { slots, forms = { { main, off }, ... } } }, caps = { { amount, before, after } } }
-- Returns the set, its worth, the limit nothing can pass, and the prices. pause is called now and then.
local function Solve(problem, pause)
    local caps, prices = problem.caps, {}
    for k, cap in ipairs(caps) do prices[k] = cap.before end
    local best, worth, limit, bestPrices, starts = nil, -1, math.huge, prices, {}
    local function Try()
        local state, bound = Priced(problem, prices)
        local value, totals = Worth(state, caps)
        if bound < limit then
            limit, bestPrices = bound, {}
            for k = 1, #prices do bestPrices[k] = prices[k] end
        end
        if value > worth then
            best, worth = state, value
            starts[#starts + 1] = state
        end
        return totals
    end
    Try()
    for _ = 1, 4 do
        for k, cap in ipairs(caps) do
            local low, high = cap.after, cap.before
            for _ = 1, 9 do
                prices[k] = (low + high) / 2
                if Try()[k] > cap.amount then high = prices[k] else low = prices[k] end
            end
            if pause then pause() end
        end
    end
    -- From the best few starting points, not only the best one.
    for i = #starts, math.max(1, #starts - 1), -1 do
        Shortlist(starts[i], problem, bestPrices)
        local state = Improve(Copy(starts[i]), caps, pause)
        if problem.gems then Solver.Regem(state, problem, problem.gems.list, pause) end
        local value = Worth(state, caps)
        if value > worth then best, worth = state, value end
    end
    return best, worth, limit, bestPrices
end

-- The search fills a cap to the brim, as if every effect were always on by its average. Where the best set then wastes
-- some, it also tries the room that is left while the effects last, and sets with none of them.
function Solver.Solve(problem, pause)
    local state, worth, limit, prices = Solve(problem, pause)
    local caps = problem.caps
    if not caps.pulse or select(3, Worth(state, caps)) == 0 then return state, worth, limit, prices end
    local rooms, all = { 0 }, 0
    for _, place in ipairs(state) do
        local pulse = place.item and place.item.pulse
        if pulse then
            rooms[#rooms + 1], all = pulse[1], all + pulse[1]
        end
    end
    if #rooms > 2 then rooms[#rooms + 1] = all end
    local function Calm(items)
        local calm = {}
        for _, item in ipairs(items or {}) do
            if not item.pulse then calm[#calm + 1] = item end
        end
        return calm
    end
    for i, room in ipairs(rooms) do
        local other = { groups = problem.groups, caps = {}, gems = problem.gems }
        for k, cap in ipairs(caps) do other.caps[k] = { amount = math.max(cap.amount - (k == caps.pulse and room or 0), 0), before = cap.before, after = cap.after } end
        if i == 1 then
            other.groups = {}
            for n, group in ipairs(problem.groups) do
                local forms
                for f, form in ipairs(group.forms or {}) do
                    forms = forms or {}
                    forms[f] = { Calm(form[1]), Calm(form[2]), Calm(form[3]), Calm(form[4]), whole = form.whole }
                end
                other.groups[n] = { slots = group.slots, forms = forms, items = group.items and Calm(group.items), must = group.must }
            end
        end
        local found, _, _, theirs = Solve(other, pause)
        other.caps, other.groups = caps, problem.groups
        Shortlist(found, other, theirs)
        Improve(found, caps, pause)
        if problem.gems then Solver.Regem(found, problem, problem.gems.list, pause) end
        local value = Worth(found, caps)
        if value > worth then state, worth, prices = found, value, theirs end
    end
    return state, worth, limit, prices
end

-- Two rewards of the same quest choice in a set: that choice, and the groups they are in.
local function Twice(state, problem)
    local seen = {}
    for _, place in ipairs(state) do
        local choice = place.item and place.item.choice
        if choice then
            for i, group in ipairs(problem.groups) do
                if group.slots[1] == place.slot or group.slots[2] == place.slot then
                    if seen[choice] and seen[choice] ~= i then return choice, seen[choice], i end
                    seen[choice] = i
                end
            end
        end
    end
end

-- The same problem without the rewards of a choice in one of its groups.
local function Without(problem, choice, number)
    local function Others(items)
        local others = {}
        for _, item in ipairs(items or {}) do
            if item.choice ~= choice then others[#others + 1] = item end
        end
        return others
    end
    local new = { groups = {}, caps = problem.caps, gems = problem.gems }
    for i, group in ipairs(problem.groups) do
        new.groups[i] = group
        if i == number and group.forms then
            local forms = {}
            for n, f in ipairs(group.forms) do forms[n] = { Others(f[1]), Others(f[2]), f[3], f[4], whole = f.whole } end
            new.groups[i] = { slots = group.slots, forms = forms }
        elseif i == number then
            new.groups[i] = { slots = group.slots, items = Others(group.items), must = group.must }
        end
    end
    return new
end

-- Like Solve, but with at most one reward of each quest choice. Where the best set has two of them, it is
-- solved without the one and without the other: every set that you can have is among those of one or both.
-- known is what a set is worth that this one has to beat.
function Solver.SolveChoices(problem, pause, known)
    local state, worth, limit, prices = Solver.Solve(problem, pause)
    local choice, one, two = Twice(state, problem)
    if not choice or limit <= (known or 0) then return state, choice and -1 or worth, limit, prices end
    local best, most, bound, bestPrices = Solver.SolveChoices(Without(problem, choice, one), pause, known)
    local other, value, otherBound, otherPrices = Solver.SolveChoices(Without(problem, choice, two), pause, math.max(known or 0, most))
    bound = math.max(bound, otherBound)
    if value > most then return other, value, bound, otherPrices end
    return best, most, bound, bestPrices
end

---------------------------------------------------------------------------
-- Gems one by one
---------------------------------------------------------------------------

-- need is how many gems of each color the meta gem asks for.
local function Colors(state, need)
    local count, meta, used = { R = 0, Y = 0, B = 0 }, false, {}
    for _, place in ipairs(state) do
        local item = place.item
        if item and item.gems then
            meta = meta or item.meta
            for _, gem in ipairs(item.gems) do
                for color in string.gmatch(gem.colors, "%u") do count[color] = count[color] + 1 end
                used[gem.id] = (used[gem.id] or 0) + 1
            end
        end
    end
    local missing = 0
    for color, amount in pairs(need or {}) do missing = missing + math.max(amount - count[color], 0) end
    return meta and missing or 0, used
end
Solver.Colors = Colors

-- The best change of one gem. accept(missing, gem, old) decides whether a change is allowed; price(gain, missing) ranks it.
local function BestChange(state, problem, gems, accept, rank)
    local caps, meta = problem.caps, problem.gems.meta
    local before = Worth(state, caps)
    local need = problem.gems.need
    local missing, used = Colors(state, need)
    local best, change = nil, nil
    for _, place in ipairs(state) do
        local item = place.item
        for i, old in ipairs(item and item.gems or {}) do
            for _, gem in ipairs(gems) do
                if gem ~= old and not (gem.only and used[gem.id]) then
                    local list = {}
                    for n, g in ipairs(item.gems) do list[n] = g end
                    list[i] = gem
                    place.item = Filled(item.base, list, caps, meta)
                    local gain, now = Worth(state, caps) - before, (Colors(state, need))
                    if accept(gain, now, missing, gem, old) then
                        local value = rank(gain, now, missing)
                        if not best or value > best then best, change = value, { place, place.item } end
                    end
                end
            end
        end
        place.item = item
    end
    if change then change[1].item = change[2] end
    return change ~= nil
end

function Solver.Regem(state, problem, gems, pause)
    for _ = 1, 40 do
        if not BestChange(state, problem, gems, function(gain, now, missing, _, old) return gain > 1e-6 and now <= missing and not old.own end, function(gain) return gain end) then break end
        if pause then pause() end
    end
end

-- Gives the meta gem the colors it needs at the lowest cost, then uses gems that only a jeweler can wear.
function Solver.Finish(state, problem, own, pause)
    local everything = {}
    for _, gem in ipairs(problem.gems.list) do everything[#everything + 1] = gem end
    for _, gem in ipairs(problem.gems.single or {}) do everything[#everything + 1] = gem end
    for _ = 1, 4 do
        if Colors(state, problem.gems.need) == 0 then break end
        BestChange(state, problem, everything, function(_, now, missing) return now < missing end, function(gain, now, missing) return gain / (missing - now) end)
        if pause then pause() end
    end
    Solver.Regem(state, problem, everything, pause)
    for _ = 1, 3 do
        if not own or #own == 0 then break end
        BestChange(state, problem, own, function(gain, now, missing, _, old) return gain > 1e-6 and now <= missing and not old.own end, function(gain) return gain end)
        if pause then pause() end
    end
    return (Worth(state, problem.caps))
end
