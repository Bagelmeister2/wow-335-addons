-- Finds the best whole set of gear, for BestInSlot. Pure arithmetic, no game functions.
--
-- Every item has a value b, and amounts c[1..n] of the stats that have a cap. A set is worth
--   the sum of b + for each capped stat: before * amount up to the cap + after * amount above it.
-- With one price between "after" and "before" for each capped stat, every slot can be solved on
-- its own, and the result is never less than the best possible worth. The prices are moved until
-- that limit is as low as it gets. Then items are swapped, one and two at a time, until nothing helps.

local _, UI = ...
local Solver = {}
UI.Solver = Solver

local function Worth(state, caps)
    local worth, totals = 0, {}
    for k = 1, #caps do totals[k] = 0 end
    for i = 1, #state do
        local item = state[i].item
        if item then
            worth = worth + item.b
            for k = 1, #caps do totals[k] = totals[k] + item.c[k] end
        end
    end
    for k, cap in ipairs(caps) do
        worth = worth + cap.before * math.min(totals[k], cap.amount) + cap.after * math.max(totals[k] - cap.amount, 0)
    end
    return worth, totals
end
Solver.Worth = Worth

-- Two items that cannot be worn together: the same one, or two of a group that allows one.
local function Clash(a, b) return a and b and a.key == b.key and (a.only or b.only) end

-- Drops items that others beat in everything. For pairs of slots, two different ones must beat it.
function Solver.Prune(items, caps, wanted)
    local sorted, kept = {}, {}
    for i, item in ipairs(items) do sorted[i] = item end
    table.sort(sorted, function(x, y)
        if x.b ~= y.b then return x.b > y.b end
        for k = 1, #caps do
            if x.c[k] ~= y.c[k] then return x.c[k] > y.c[k] end
        end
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
            if better then
                beaten, by = beaten + 1, other.key
                if beaten >= wanted then break end
            end
        end
        if beaten < wanted then kept[#kept + 1] = item end
    end
    return kept
end

local function Top(items, prices)
    local best, value, second, secondValue = nil, 0, nil, 0
    for _, item in ipairs(items) do
        local v = item.b
        for k = 1, #prices do v = v + prices[k] * item.c[k] end
        if v > value then
            if best and best.key ~= item.key then second, secondValue = best, value end
            best, value = item, v
        elseif v > secondValue and best and item.key ~= best.key then
            second, secondValue = item, v
        end
    end
    return best, value, second, secondValue
end

-- The best set at these prices, and the limit on what any set can be worth.
local function Priced(problem, prices)
    local state, limit = {}, 0
    for _, group in ipairs(problem.groups) do
        if group.forms then             -- weapons: several ways to fill both hands
            local most, one, two, form = -1, nil, nil, nil
            for _, f in ipairs(group.forms) do
                local a, av, a2, a2v = Top(f[1], prices)
                local b, bv, b2, b2v = Top(f[2] or {}, prices)
                local value = av + bv
                if Clash(a, b) then
                    if a2v + bv >= av + b2v then a, value = a2, a2v + bv else b, value = b2, av + b2v end
                end
                if value > most then most, one, two, form = value, a, b, f end
            end
            limit = limit + most
            state[#state + 1] = { items = form[1], item = one, slot = group.slots[1] }
            state[#state + 1] = { items = form[2] or {}, item = two, slot = group.slots[2] }
            state[#state - 1].mate, state[#state].mate = state[#state], state[#state - 1]
        else
            local a, av, b, bv = Top(group.items, prices)
            limit = limit + av
            state[#state + 1] = { items = group.items, item = a, slot = group.slots[1] }
            if group.slots[2] then
                limit = limit + bv
                state[#state + 1] = { items = group.items, item = b, slot = group.slots[2] }
                state[#state - 1].mate, state[#state].mate = state[#state], state[#state - 1]
            end
        end
    end
    for k, cap in ipairs(problem.caps) do limit = limit + (cap.before - prices[k]) * cap.amount end
    return state, limit
end

local function Allowed(place, item) return not (place.mate and Clash(item, place.mate.item)) end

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
    local none = { b = 0, c = {}, key = "" }
    for k = 1, n do none.c[k] = 0 end
    local again = true
    while again do
        again = false
        local _, totals = Worth(state, caps)
        local now, try = Value(totals), {}
        for i = 1, #state do
            local p = state[i]
            for j = i, #state do
                local q, best, bestP, bestQ = state[j], 1e-6, nil, nil
                for _, x in ipairs(p.items) do
                    local old, oldQ = p.item or none, q.item or none
                    if j == i then
                        for k = 1, n do try[k] = totals[k] - old.c[k] + x.c[k] end
                        local gain = x.b - old.b + Value(try) - now
                        if gain > best and Allowed(p, x) then best, bestP = gain, x end
                    elseif x ~= p.item then
                        for _, y in ipairs(q.items) do
                            for k = 1, n do try[k] = totals[k] - old.c[k] + x.c[k] - oldQ.c[k] + y.c[k] end
                            local gain = x.b - old.b + y.b - oldQ.b + Value(try) - now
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
                    now, again = Value(totals), true
                end
                count = count + 1
                if pause and count % 15 == 0 then pause() end
            end
        end
    end
    return state
end

local function Copy(state)
    local new = {}
    for i, place in ipairs(state) do new[i] = { items = place.items, item = place.item, slot = place.slot } end
    for i, place in ipairs(state) do
        for j, other in ipairs(state) do
            if place.mate == other then new[i].mate = new[j] end
        end
    end
    return new
end

-- problem = { groups = { { slots, items } or { slots, forms = { { main, off }, ... } } }, caps = { { amount, before, after } } }
-- Returns the set, its worth, the limit nothing can pass, and the prices. pause is called now and then.
function Solver.Solve(problem, pause)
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
    for i = #starts, math.max(1, #starts - 2), -1 do
        local state = Improve(Copy(starts[i]), caps, pause)
        local value = Worth(state, caps)
        if value > worth then best, worth = state, value end
    end
    return best, worth, limit, bestPrices
end
