-- FightMeter: damage, healing and damage taken, per fight and per instance, for 3.3.5a.
--
-- Per second is over the time a player was active, counted the way Recount does, or over the
-- whole length of the fight, the same for everyone. "/meter recount" switches between the two.

local ADDON, UI = ...
local Color, Print = UI.Color, UI.Print
local KINDS = { "damage", "healing", "taken", "healed" }        -- these have amounts, spells and a graph
local TITLES = { damage = "Damage", healing = "Healing", taken = "Damage taken", healed = "Healing taken", dps = "DPS", friendly = "Friendly fire",
    absorbs = "Absorbs", overheal = "Overhealing", dots = "DoT uptime", hots = "HoT uptime", dispels = "Dispels", dispelled = "Dispelled", ress = "Resurrections",
    ccbreak = "Crowd control broken", mana = "Mana gained", energy = "Energy gained", rage = "Rage gained", runic = "Runic power gained", avoidable = "Avoidable damage", deaths = "Deaths",
    activity = "Activity", interrupts = "Interrupts and dispels", uptime = "Effect uptime", misses = "Misses", bests = "Personal bests" }
local MORE = { "healed", "avoidable", "deaths", "activity", "interrupts", "uptime", "misses", "bests",
    "dps", "friendly", "absorbs", "overheal", "dots", "hots", "dispels", "dispelled", "ress", "ccbreak", "mana", "energy", "rage", "runic" }     -- the window's list
local MENU = { "damage", "dps", "friendly", "taken", "avoidable", "healing", "absorbs", "healed", "overheal", "deaths", "dots", "hots", "uptime", "activity", "interrupts", "dispels",
    "dispelled", "ress", "ccbreak", "misses", "mana", "energy", "rage", "runic", "bests" }       -- the small meter's right-click menu
local AMOUNTS = { "friendly", "absorbs", "mana", "energy", "rage", "runic" }     -- these have amounts and spells, but no graph
local POWER = { [0] = "mana", [1] = "rage", [3] = "energy", [6] = "runic" }      -- the game's numbers for them
local RATED = { damage = true, healing = true, dps = true }       -- per second over a player's active time
-- Shields that absorb damage. The combat log only gives their names, so other ranks are found as well.
local SHIELDS = { 17, 47753, 58597, 64413, 11426, 1463, 543, 6143, 6229, 7812, 62606, 48707, 69069 }
local SACRED = 58597            -- its buff has the same name, but absorbs nothing itself
local GAP = 3.5                 -- seconds that Recount adds at most between two actions, and before the first
-- What the graph shows for measurements without a graph of their own.
local GRAPH_KIND = { avoidable = "avoidable", deaths = "taken", activity = "damage", interrupts = "damage", uptime = "damage", misses = "damage", bests = "damage",
    dps = "damage", friendly = "damage", absorbs = "healing", overheal = "healing", dots = "damage", hots = "healing", dispels = "damage", dispelled = "taken",
    ress = "healing", ccbreak = "damage", mana = "damage", energy = "damage", rage = "damage", runic = "damage" }
local ACTIVE = 3                -- seconds that one action counts as being busy
local RECAP, RECAP_SECONDS = 25, 10     -- what is kept of the moments before a death
local SHORT_BUFF = 120          -- longer buffs than this are not tracked if they were up before the fight
local LOST = { MISS = "missed", DODGE = "dodged", PARRY = "parried", RESIST = "resisted", DEFLECT = "deflected", REFLECT = "reflected" }
local THROUGH = "Got through"
local MAX_FIGHTS, MAX_BARS = 20, 60
local WIDE_BARS = 30           -- fewer bars show the shape of a fight, more show single hits
local QUIET = 1                 -- seconds after the last hit until a fight can end, because combat can begin a moment late
local WIDTHS, ROWS = { 220, 600 }, { 3, 15 }      -- how small and large the meter can be
local STEPS = { 1, 2, 3, 5, 10, 15, 20, 30, 60, 120, 300 }      -- seconds one bar of the graph can cover
local TOP = 5                   -- players or spells with their own color, the rest is gray
-- Colors that stay apart for color-blind players too.
local PALETTE = { { 0.90, 0.62, 0 }, { 0.34, 0.71, 0.91 }, { 0, 0.62, 0.45 }, { 0.94, 0.89, 0.26 }, { 0.80, 0.47, 0.65 }, { 0.55, 0.55, 0.55 } }
local DONE_COLOR, TAKEN_COLOR = { 0.34, 0.71, 0.91 }, { 0.84, 0.37, 0 }
local GROUP, PET = 7, 0x3000    -- combat log flags: mine, party or raid; pet or guardian
local REACTION_HOSTILE = 0x60   -- neutral or hostile

local db, account
local fight                     -- the one going on
local lastSet                   -- the newest fight, also after it has ended
local here                      -- key of the instance you are in, or "world"
local owners, classes, unitOf = {}, {}, {}      -- pet GUID -> owner's name, player's name -> class, player's name -> unit
local counting = true           -- whether fights count in this kind of place
local lastAct = {}              -- player's name, or player~pet -> when they last did something
local shieldNames, shields = {}, {}     -- names of absorbing shields, and target's GUID -> { { name, who }, ... } the oldest first
local picked                    -- an older fight chosen for the small meter
local recent = {}               -- player's name -> the last hits and heals
local difficultyName
local core = CreateFrame("Frame")
local meter, window
local Refresh

---------------------------------------------------------------------------
-- Recording. A set is a fight, or everything in an instance:
-- { name, length, players = { name = { class, deaths, damage = { total, spells }, ... } } }
---------------------------------------------------------------------------

local function NewSet(name) return { name = name, length = 0, players = {}, stamp = time() } end

-- Gives a player everything that is measured. Fights saved by older versions lack some of it.
local function Fill(player)
    for _, kind in ipairs(KINDS) do player[kind] = player[kind] or { total = 0, over = 0, spells = {} } end
    for _, kind in ipairs(AMOUNTS) do player[kind] = player[kind] or { total = 0, over = 0, spells = {} } end
    if player.pets and not player.petDid then      -- saved by version 1.3 or 1.4, which did not tell damage from healing
        player.petDid = {}
        for pet in pairs(player.pets) do player.petDid["damage~" .. pet], player.petDid["healing~" .. pet] = true, true end
    end
    for _, kind in ipairs({ "removed", "ress", "breaks", "pets", "petDid" }) do player[kind] = player[kind] or {} end
    player.clock = player.clock or 0
    player.deaths, player.active, player.tries = player.deaths or 0, player.active or 0, player.tries or 0
    player.lost, player.stops, player.effects = player.lost or {}, player.stops or {}, player.effects or {}
    return player
end

local function Player(set, name)
    local player = set.players[name]
    if not player then
        player = Fill({ class = classes[name] })
        set.players[name] = player
    end
    player.class = player.class or classes[name]
    return player
end

-- second is given for fights only: an instance keeps no timeline of its own.
local function Add(set, kind, name, spell, amount, crit, over, second)
    local part = Player(set, name)[kind]
    local entry = part.spells[spell]
    if not entry then
        entry = { total = 0, hits = 0, crits = 0, most = 0, over = 0, times = second and {} or nil }
        part.spells[spell] = entry
    end
    part.total, part.over = part.total + amount, part.over + over
    entry.total, entry.over, entry.hits = entry.total + amount, entry.over + over, entry.hits + 1
    if crit then entry.crits = entry.crits + 1 end
    if amount > entry.most then entry.most = amount end
    if second then entry.times[second] = (entry.times[second] or 0) + amount end
end

local function Overall()
    if here ~= "world" then return db.instance end
    local a, b = db.instance, db.world
    return a and (not b or a.stamp >= b.stamp) and a or b
end

local ScanBuffs

local function StartFight()
    fight = NewSet("Fight")
    fight.start, fight.last, fight.enemies, fight.deaths = GetTime(), GetTime(), {}, {}
    fight.live, fight.busy, fight.casts, fight.through = {}, {}, {}, {}     -- effects, activity, enemy casts, casts nobody stopped
    lastSet = fight
    -- Each fight belongs to the instance it is in, or to the outside world.
    local key = here == "world" and "world" or "instance"
    db[key] = db[key] or NewSet("Outside instances")
    db[key].bars = db[key].bars or {}
    db[key].deaths, db[key].through = db[key].deaths or {}, db[key].through or {}
    fight.whole = key
    ScanBuffs()
end

---------------------------------------------------------------------------
-- Activity: an action keeps a player busy for a few seconds, or until the cast is over
---------------------------------------------------------------------------

local function Both(name) return Player(fight, name), Player(db[fight.whole], name) end

-- The time that Recount divides by: up to 3.5 seconds before every action, whether it lands or not.
-- Pets have a clock of their own. did is "damage" or "healing": a healing totem does not count for damage.
local function Tick(who, pet, did)
    local now, key = GetTime(), pet and who .. "~" .. pet or who
    local more = lastAct[key] and math.min(now - lastAct[key], GAP) or GAP
    lastAct[key] = now
    for _, player in ipairs({ Both(who) }) do
        if pet then
            player.pets[pet] = (player.pets[pet] or 0) + more
            if did then player.petDid[did .. "~" .. pet] = true end
        else
            player.clock = player.clock + more
        end
    end
end

local function Count(who, list, what)
    for _, player in ipairs({ Both(who) }) do player[list][what] = (player[list][what] or 0) + 1 end
end

local function Act(name)
    local now, unit = GetTime(), unitOf[name]
    local stop = now + ACTIVE
    if unit then
        local _, _, _, _, _, ends = UnitCastingInfo(unit)
        if not ends then _, _, _, _, _, ends = UnitChannelInfo(unit) end
        if ends then stop = math.max(stop, ends / 1000) end
    end
    local known = fight.busy[name] or now
    if stop > known then
        local more = stop - math.max(now, known)
        local a, b = Both(name)
        a.active, b.active = a.active + more, b.active + more
        fight.busy[name] = stop
    end
end

---------------------------------------------------------------------------
-- Effects: how long each buff and debuff of a player was up on at least one target
---------------------------------------------------------------------------

local function EffectOn(who, name, guid, buff)
    local key = who .. "~" .. name
    local live = fight.live[key]
    if not live then
        live = { who = who, name = name, count = 0, on = {}, buff = buff }
        fight.live[key] = live
        for _, player in ipairs({ Both(who) }) do player.effects[name] = player.effects[name] or { time = 0, count = 0, buff = buff } end
    end
    for _, player in ipairs({ Both(who) }) do player.effects[name].count = player.effects[name].count + 1 end
    if live.on[guid] then return end
    live.on[guid], live.count = true, live.count + 1
    if live.count == 1 then live.since = GetTime() end
end

local function StopEffect(live, now)
    for _, player in ipairs({ Both(live.who) }) do player.effects[live.name].time = player.effects[live.name].time + math.max(0, now - live.since) end
    live.count, live.on = 0, {}
end

local function EffectOff(who, name, guid)
    local live = fight.live[who .. "~" .. name]
    if not live or not live.on[guid] then return end
    if live.count == 1 then
        StopEffect(live, GetTime())
    else
        live.on[guid], live.count = nil, live.count - 1
    end
end

-- Remembers that an effect does damage or heals over time. One from before the fight counts from here on.
local function OverTime(who, name, guid, buff)
    local live = fight.live[who .. "~" .. name]
    if not live or not live.on[guid] then EffectOn(who, name, guid, buff) end
    for _, player in ipairs({ Both(who) }) do player.effects[name].tick = true end
end

---------------------------------------------------------------------------
-- Absorbs. The log says how much was absorbed, but not by whose shield: it is the one that was just
-- used up, or else the oldest one on the target.
---------------------------------------------------------------------------

local function Shield(what, id, name, who, guid)
    if not shieldNames[name] or id ~= SACRED and name == shieldNames[SACRED] then return end
    local list = shields[guid] or {}
    shields[guid] = list
    for i = #list, 1, -1 do
        if list[i].name == name and list[i].who == who then
            if what == "SPELL_AURA_REFRESH" then return end
            table.remove(list, i)
        end
    end
    if what == "SPELL_AURA_REMOVED" then list.gone = { name = name, who = who, at = GetTime() } else list[#list + 1] = { name = name, who = who } end
end

local Record
local function Absorbed(guid, amount)
    local list = fight and (amount or 0) > 0 and shields[guid]
    if not list then return end
    local shield = list.gone and GetTime() - list.gone.at < 0.3 and list.gone or list[1]
    if shield then Record("absorbs", shield.who, shield.name, amount, nil, 0) end
end

-- Short buffs that were already up when the fight began.
function ScanBuffs()
    for _, unit in pairs(unitOf) do
        for i = 1, 40 do
            local name, _, _, _, _, duration, _, caster, _, _, id = UnitBuff(unit, i)
            if not name then break end
            local who = caster and UnitName(caster)
            if who and unitOf[who] then Shield("SPELL_AURA_REFRESH", id, name, who, UnitGUID(unit)) end      -- does nothing for a known one
            if who and unitOf[who] and duration and duration > 0 and duration <= SHORT_BUFF then EffectOn(who, name, UnitGUID(unit), true) end
        end
    end
end

---------------------------------------------------------------------------
-- The moments before a death
---------------------------------------------------------------------------

-- amount is below zero for damage.
local function Remember(name, text, amount)
    local list, unit = recent[name], unitOf[name]
    if not list then
        list = {}
        recent[name] = list
    end
    local most = unit and UnitHealthMax(unit) or 0
    list[#list + 1] = { at = GetTime(), text = text, amount = amount, health = most > 0 and UnitHealth(unit) / most or nil }
    if #list > RECAP then table.remove(list, 1) end
end

local function Died(name)
    if unitOf[name] and UnitIsFeignDeath(unitOf[name]) then return end
    local now, log = GetTime(), {}
    for _, entry in ipairs(recent[name] or {}) do
        if now - entry.at <= RECAP_SECONDS then log[#log + 1] = { before = now - entry.at, text = entry.text, amount = entry.amount, health = entry.health } end
    end
    recent[name] = nil
    local whole = db[fight.whole]
    local death = { name = name, at = now - fight.start, log = log }
    fight.deaths[#fight.deaths + 1] = death
    whole.deaths[#whole.deaths + 1] = death
    if #whole.deaths > MAX_FIGHTS then table.remove(whole.deaths, 1) end
    for _, player in ipairs({ Both(name) }) do player.deaths = player.deaths + 1 end
end

local function FightName(set)
    if set.boss then return set.boss end
    local best, most, count = "Fight", 0, 0
    for name, amount in pairs(set.enemies) do
        count = count + 1
        if amount > most then best, most = name, amount end
    end
    return best .. (count > 1 and " +" .. count - 1 or "")
end

-- Remembers your best damage and healing on each boss, for all your characters.
local function SaveBest(set)
    local own = set.players[UnitName("player")]
    if not own then return end
    local key = set.boss .. " (" .. (difficultyName or "Normal") .. ")"
    account.bests[key] = account.bests[key] or {}
    local mine = account.bests[key][UnitName("player")] or { class = own.class }
    account.bests[key][UnitName("player")] = mine
    local role = own.healing.total > own.damage.total and "healing" or "damage"
    for _, kind in ipairs({ "damage", "healing" }) do
        local rate, old = own[kind].total / set.length, mine[kind]
        if own[kind].total > 0 and (not old or rate > old.rate) then
            mine[kind] = { rate = rate, total = own[kind].total, length = set.length, stamp = time() }
            if old and kind == role then Print(string.format("new personal best on %s: %d %s per second (was %d).", key, rate, kind, old.rate)) end
        end
    end
end

local function EndFight()
    local set = fight
    fight = nil
    set.length = math.max(1, set.last - set.start)
    set.name, set.stamp = FightName(set), time() - math.floor(GetTime() - set.last)
    local whole = db[set.whole]
    fight = set                                 -- the two loops below still add to it
    for _, live in pairs(set.live) do
        if live.count > 0 then StopEffect(live, set.last) end
    end
    for name, busy in pairs(set.busy) do        -- nobody is busy after the end
        if busy > set.last then
            for _, player in ipairs({ Both(name) }) do player.active = math.max(0, player.active - (busy - set.last)) end
        end
    end
    fight = nil
    if set.killed and set.whole == "instance" then SaveBest(set) end
    whole.length, whole.stamp = whole.length + set.length, time()
    -- One line for the instance graph: what everyone did in this fight.
    local bar = { name = set.name, length = set.length, boss = set.boss and true, killed = set.killed, deaths = #set.deaths, players = {} }
    for name, player in pairs(set.players) do bar.players[name] = { damage = player.damage.total, healing = player.healing.total, taken = player.taken.total, healed = player.healed.total } end
    whole.bars[#whole.bars + 1] = bar
    if #whole.bars > MAX_BARS then table.remove(whole.bars, 1) end
    set.enemies, set.whole, set.start, set.last, set.live, set.busy, set.casts = nil, nil, nil, nil, nil, nil, nil
    if db.bossOnly and not set.boss then return end
    table.insert(db.fights, 1, set)
    if #db.fights > MAX_FIGHTS then
        local drop = #db.fights
        for i = #db.fights, 4, -1 do        -- boss fights are kept the longest
            if not db.fights[i].boss then
                drop = i
                break
            end
        end
        table.remove(db.fights, drop)
    end
end

local function Units()
    local list, raid = { "player" }, GetNumRaidMembers()
    if raid > 0 then
        for i = 1, raid do list[i] = "raid" .. i end
    else
        for i = 1, GetNumPartyMembers() do list[#list + 1] = "party" .. i end
    end
    return list
end

local function ReadRoster()
    wipe(unitOf)
    for _, unit in ipairs(Units()) do
        local name = UnitName(unit)
        if name then
            local _, class = UnitClass(unit)
            classes[name], unitOf[name] = class, unit
            local pet = unit == "player" and "pet" or string.gsub(unit, "(%a+)(%d+)", "%1pet%2")
            local guid = UnitExists(pet) and UnitGUID(pet)
            if guid then owners[guid] = name end
        end
    end
end

-- Whose numbers these are, and the pet's name if a pet did it. Nil if not in your group.
local function Source(guid, name, flags)
    if owners[guid] then return owners[guid], name end
    if not name or bit.band(flags, GROUP) == 0 then return nil end
    if bit.band(flags, PET) ~= 0 and bit.band(flags, 1) ~= 0 then return (UnitName("player")), name end
    return name
end

function Record(kind, name, spell, amount, crit, over)
    if amount <= 0 and over <= 0 then return end
    Add(fight, kind, name, spell, amount, crit, over, math.floor(GetTime() - fight.start) + 1)
    Add(db[fight.whole], kind, name, spell, amount, crit, over)
end

local function Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, spell, amount, crit, direct)
    local who, pet = Source(srcGUID, srcName, srcFlags)
    local victimInGroup = bit.band(dstFlags, GROUP) ~= 0
    if not fight and not counting then return end
    if fight and who and victimInGroup then Tick(who, pet) end
    if fight and who and victimInGroup and srcGUID ~= dstGUID then Record("friendly", who, spell .. " on " .. (dstName or "?"), amount, crit, 0) end
    if who and not victimInGroup then
        if not fight then
            if bit.band(dstFlags, REACTION_HOSTILE) == 0 then return end
            StartFight()
        end
        fight.last = GetTime()
        fight.enemies[dstName or "?"] = (fight.enemies[dstName or "?"] or 0) + amount
        Tick(who, pet, "damage")
        Record("damage", who, pet and pet .. ": " .. spell or spell, amount, crit, 0)
        if not pet then
            local unit = unitOf[who]
            if direct or unit and UnitChannelInfo(unit) then Act(who) end
            if direct then
                for _, player in ipairs({ Both(who) }) do player.tries = player.tries + 1 end
            end
        end
    elseif victimInGroup and bit.band(dstFlags, PET) == 0 and dstName then
        if not fight then
            if who or not srcName or bit.band(srcFlags, REACTION_HOSTILE) == 0 then return end
            StartFight()
        end
        if not who then fight.last = GetTime() end
        local attack = (srcName and srcName .. ": " or "") .. spell
        Record("taken", dstName, attack, amount, crit, 0)
        Remember(dstName, attack, -amount)
    end
end

-- An attack that did not land.
local function Missed(srcGUID, srcName, srcFlags, dstFlags, spell, how, aside)
    local who, pet = Source(srcGUID, srcName, srcFlags)
    local victimInGroup = bit.band(dstFlags, GROUP) ~= 0
    if not fight then           -- a fight can begin with a miss, of either side
        local other = who and not victimInGroup and dstFlags or not who and victimInGroup and srcName and srcFlags
        if not counting or not other or bit.band(other, REACTION_HOSTILE) == 0 then return end
        StartFight()
    end
    if not who then return end
    Tick(who, pet)
    if victimInGroup then return end
    fight.last = GetTime()
    if aside or pet or not LOST[how] then return end       -- aside: a tick or a damage shield, which hit rating does not help
    Act(who)
    for _, player in ipairs({ Both(who) }) do
        player.tries = player.tries + 1
        local key = spell .. "~" .. how
        player.lost[key] = (player.lost[key] or 0) + 1
    end
end

-- Whether an enemy's cast can be interrupted. Only known while someone in the group has it targeted.
local function CanStop(guid)
    for _, unit in pairs(unitOf) do
        local target = unit .. "target"
        if UnitExists(target) and UnitGUID(target) == guid then
            local name, _, _, _, _, _, _, _, locked = UnitCastingInfo(target)
            if name then return not locked end
        end
    end
end

local function Stopped(who, verb, what)
    for _, player in ipairs({ Both(who) }) do
        local key = verb .. " " .. what
        player.stops[key] = (player.stops[key] or 0) + 1
    end
end

local SPELLS = { SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true, RANGE_DAMAGE = true, DAMAGE_SHIELD = true, DAMAGE_SPLIT = true, SPELL_BUILDING_DAMAGE = true }

local function OnLog(_, what, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, a, b, c, d, e, f, g, h, i, j)
    if what == "SWING_DAMAGE" then Absorbed(dstGUID, f)
    elseif SPELLS[what] then Absorbed(dstGUID, i)
    elseif what == "ENVIRONMENTAL_DAMAGE" then Absorbed(dstGUID, g)
    elseif what == "SWING_MISSED" and a == "ABSORB" then Absorbed(dstGUID, b)
    elseif (what == "SPELL_MISSED" or what == "RANGE_MISSED" or what == "SPELL_PERIODIC_MISSED") and d == "ABSORB" then Absorbed(dstGUID, e)
    elseif (what == "SPELL_AURA_APPLIED" or what == "SPELL_AURA_REFRESH" or what == "SPELL_AURA_REMOVED") and srcName and unitOf[srcName] then Shield(what, a, b, srcName, dstGUID) end
    if what == "SWING_DAMAGE" then          -- amount, overkill, school, resisted, blocked, absorbed, critical
        Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, "Melee", a, g, true)
    elseif SPELLS[what] then                -- spell ID, name, school, then the same as above
        Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, what == "SPELL_PERIODIC_DAMAGE" and b .. " (over time)" or b, d, j,
            what == "SPELL_DAMAGE" or what == "RANGE_DAMAGE")
        if fight and what == "SPELL_PERIODIC_DAMAGE" and srcName and unitOf[srcName] and bit.band(dstFlags, GROUP) == 0 then OverTime(srcName, b, dstGUID, false) end
    elseif what == "ENVIRONMENTAL_DAMAGE" then      -- type, amount
        if fight and dstName and bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 then
            local cause = string.upper(string.sub(a, 1, 1)) .. string.lower(string.sub(a, 2))
            Record("taken", dstName, cause, b, false, 0)
            Remember(dstName, cause, -b)
        end
    elseif what == "SPELL_HEAL" or what == "SPELL_PERIODIC_HEAL" then      -- spell ID, name, school, amount, overhealing, absorbed, critical
        local who, pet = Source(srcGUID, srcName, srcFlags)
        if fight and who then
            local name = what == "SPELL_PERIODIC_HEAL" and b .. " (over time)" or b
            Record("healing", who, pet and pet .. ": " .. name or name, d - (e or 0), g, e or 0)
            if dstName and bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 then
                Record("healed", dstName, who .. ": " .. name, d - (e or 0), g, e or 0)
                Remember(dstName, who .. ": " .. name, d)
            end
            if d - (e or 0) > 0 then Tick(who, pet, "healing") end
            if not pet and what == "SPELL_HEAL" then Act(who) end
            if what == "SPELL_PERIODIC_HEAL" and unitOf[srcName] and bit.band(dstFlags, GROUP) ~= 0 then OverTime(srcName, b, dstGUID, true) end
        end
    elseif what == "SWING_MISSED" then
        Missed(srcGUID, srcName, srcFlags, dstFlags, "Melee", a)
    elseif what == "SPELL_MISSED" or what == "RANGE_MISSED" then
        Missed(srcGUID, srcName, srcFlags, dstFlags, b, d)
    elseif what == "SPELL_PERIODIC_MISSED" or what == "DAMAGE_SHIELD_MISSED" then
        Missed(srcGUID, srcName, srcFlags, dstFlags, b, d, true)
    elseif what == "SPELL_ENERGIZE" or what == "SPELL_PERIODIC_ENERGIZE" then       -- spell ID, name, school, amount, kind of power
        if fight and POWER[e] and dstName and bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 then Record(POWER[e], dstName, b, d, nil, 0) end
    elseif what == "SPELL_LEECH" or what == "SPELL_PERIODIC_LEECH" then     -- the same, then what the other side gained
        if fight and POWER[e] and srcName and bit.band(srcFlags, GROUP) ~= 0 and bit.band(srcFlags, PET) == 0 then Record(POWER[e], srcName, b, f or 0, nil, 0) end
    elseif what == "SPELL_AURA_BROKEN" or what == "SPELL_AURA_BROKEN_SPELL" then    -- the broken spell, then the one that broke it
        local who, pet = Source(srcGUID, srcName, srcFlags)
        if fight and who and bit.band(dstFlags, GROUP) == 0 then
            Count(who, "breaks", b .. " with " .. (pet and pet .. ": " or "") .. (what == "SPELL_AURA_BROKEN_SPELL" and e or "Melee"))
        end
    elseif what == "SPELL_RESURRECT" then
        local who = Source(srcGUID, srcName, srcFlags)
        for _, set in ipairs(who and { fight or lastSet or db.fights[1] or false, Overall() } or {}) do     -- mostly after a fight
            if set then
                local list = Player(set, who).ress
                list[dstName or "?"] = (list[dstName or "?"] or 0) + 1
            end
        end
    elseif what == "SPELL_CAST_START" or what == "SPELL_CAST_SUCCESS" then
        if not fight then return end
        local who, pet = Source(srcGUID, srcName, srcFlags)
        if who then
            if not pet then Act(who) end
        elseif what == "SPELL_CAST_START" then
            fight.casts[srcGUID] = { spell = b, who = srcName, open = CanStop(srcGUID) }
        else
            local cast = fight.casts[srcGUID]
            if cast and cast.spell == b and cast.open then
                for _, set in ipairs({ fight, db[fight.whole] }) do
                    local key = (srcName or "?") .. ": " .. b
                    set.through[key] = (set.through[key] or 0) + 1
                end
            end
            fight.casts[srcGUID] = nil
        end
    elseif what == "SPELL_INTERRUPT" or what == "SPELL_DISPEL" or what == "SPELL_STOLEN" then      -- your spell, then the ID and name of the other one
        local who = Source(srcGUID, srcName, srcFlags)
        if fight and what ~= "SPELL_INTERRUPT" and dstName and bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 then
            Count(dstName, "removed", (e or "?") .. " by " .. (srcName or "?"))
        end
        if fight and who then
            if what == "SPELL_INTERRUPT" then fight.casts[dstGUID] = nil end
            Stopped(who, what == "SPELL_INTERRUPT" and "Interrupted" or what == "SPELL_STOLEN" and "Stole" or "Dispelled", e or "?")
        end
    elseif what == "SPELL_AURA_APPLIED" or what == "SPELL_AURA_REFRESH" or what == "SPELL_AURA_REMOVED" then
        if not fight or not srcName or not unitOf[srcName] then return end
        local friend = bit.band(dstFlags, GROUP) ~= 0
        if friend ~= (d == "BUFF") then return end
        if what == "SPELL_AURA_REMOVED" then EffectOff(srcName, b, dstGUID) else EffectOn(srcName, b, dstGUID, friend) end
    elseif what == "SPELL_SUMMON" then
        local who = Source(srcGUID, srcName, srcFlags)
        if who then owners[dstGUID] = who end
    elseif what == "UNIT_DIED" and fight then
        if dstName == fight.boss then fight.killed = true end
        fight.casts[dstGUID] = nil
        for _, live in pairs(fight.live) do EffectOff(live.who, live.name, dstGUID) end
        if bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 and dstName then Died(dstName) end
    end
end

-- Names the fight after a boss that someone has targeted, and ends it once nobody is fighting.
local function Watch()
    local busy = false
    for _, unit in ipairs(Units()) do
        busy = busy or UnitAffectingCombat(unit) or UnitAffectingCombat(unit == "player" and "pet" or (string.gsub(unit, "(%a+)(%d+)", "%1pet%2")))
        local target = unit .. "target"
        if not fight.boss and UnitExists(target) and not UnitIsPlayer(target) and UnitCanAttack("player", target)
            and (UnitClassification(target) == "worldboss" or UnitLevel(target) == -1) then
            fight.boss = UnitName(target)
        end
    end
    for guid, cast in pairs(fight.casts) do     -- the client may not have known yet when the cast began
        if cast.open == nil then cast.open = CanStop(guid) end
    end
    fight.length = math.max(1, fight.last - fight.start)
    if not busy and GetTime() - fight.last > QUIET then EndFight() end
end

local function EnterPlace()
    local _, kind = IsInInstance()
    counting = db[(kind == "party" or kind == "raid") and "dungeons" or (kind == "pvp" or kind == "arena") and "pvp" or "outside"]
    if kind ~= "party" and kind ~= "raid" then
        here, difficultyName = "world", nil
        return
    end
    local name, _, difficulty, label = GetInstanceInfo()
    difficultyName = label and label ~= "" and label or nil
    here = name .. " " .. (difficulty or 1)
    if not db.instance or db.instance.key ~= here then
        db.instance = NewSet(name)
        db.instance.key, db.instance.bars = here, {}
    end
end

---------------------------------------------------------------------------
-- Reading the numbers
---------------------------------------------------------------------------

-- 13945, never 13.9k. Only the scale of the graph is short.
local function Full(value) return string.format("%d", value + 0.5) end

local function Short(value)
    if value >= 1e6 then return string.format("%.2fm", value / 1e6) end
    if value >= 1e4 then return string.format("%.1fk", value / 1e3) end
    return string.format("%d", value)
end

local function Clock(seconds)
    seconds = math.floor(seconds + 0.5)
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end
local function Length(set) return math.max(1, set.length + (fight and set == db[fight.whole] and fight.length or 0)) end

-- What a player's damage or healing is divided by. Fights saved by older versions only know their length.
local function Seconds(set, player, kind)
    local time = 0
    if db.recount and RATED[kind] then
        time = player.clock
        for pet, clock in pairs(player.pets) do
            if player.petDid[(kind == "healing" and "healing~" or "damage~") .. pet] then time = math.max(time, clock) end
        end
    end
    return time > 0 and time or Length(set)
end

local function PerSecond(value) return string.format("%.1f", value) end

local function SetTitle(set)
    if set == fight then return FightName(set) end
    return set.name
end

-- Everyone in a set, the most first: { name, class, total, share, rate }, and the sum.
local function Ranking(set, kind)
    local list, sum = {}, 0
    for name, player in pairs(set and set.players or {}) do
        local total = player[kind].total
        if total > 0 or kind == "healing" and player.healing.over > 0 then
            list[#list + 1] = { name = name, class = player.class, total = total, player = player }
            sum = sum + total
        end
    end
    table.sort(list, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.name < b.name
    end)
    for _, entry in ipairs(list) do
        entry.share, entry.rate = sum > 0 and entry.total / sum or 0, entry.total / Seconds(set, entry.player, kind)
    end
    return list, sum
end

local function Spells(set, kind, name)
    local list, player = {}, set and set.players[name]
    if not player then return list end
    for spell, entry in pairs(player[kind].spells) do
        list[#list + 1] = { spell = spell, total = entry.total, entry = entry, share = player[kind].total > 0 and entry.total / player[kind].total or 0 }
    end
    table.sort(list, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.spell < b.spell
    end)
    return list
end

local function ClassColor(class)
    local color = RAID_CLASS_COLORS[class or ""] or { r = 0.6, g = 0.6, b = 0.6 }
    return color.r, color.g, color.b
end

---------------------------------------------------------------------------
-- Every measurement answers two questions: who is on the list, and what is behind one name.
-- Rank gives { name, class, total, right, report }, Details gives { spell, right, tip }.
---------------------------------------------------------------------------

-- "Ingvar: Smash" -> "Smash". That is the name you mark as avoidable.
local function Attack(spell) return (string.gsub(spell, "^.-: ", "")) end

local function Avoidable(player)
    local sum = 0
    for spell, entry in pairs(player.taken.spells) do
        if account.avoid[Attack(spell)] then sum = sum + entry.total end
    end
    return sum
end

local function Percent(part, whole) return whole > 0 and math.min(100, part / whole * 100) or 0 end

local function Sum(list)
    local sum = 0
    for _, amount in pairs(list) do sum = sum + amount end
    return sum
end

local function EffectTime(set, name, effect, entry)
    local live = fight and (set == fight or set == db[fight.whole]) and fight.live[name .. "~" .. effect]
    return entry.time + (live and live.count > 0 and GetTime() - live.since or 0)
end

local function Amount(kind)
    return function(player) return player[kind].total, Full(player[kind].total) end
end

local function Times(list)
    return function(player)
        local count = Sum(player[list])
        return count, tostring(count)
    end
end

-- The effect over time that was up the longest.
local function Longest(buff)
    return function(player, set, name)
        local most, best = 0, nil
        for effect, entry in pairs(player.effects) do
            local share = entry.tick and (entry.buff and true or false) == buff and Percent(EffectTime(set, name, effect, entry), Length(set)) or 0
            if share > most or share == most and best and share > 0 and effect < best then most, best = share, effect end
        end
        return most, best and string.format("%s  %.0f%%", best, most) or ""
    end
end

local function Dispelled(what) return not string.find(what, "^Interrupted") end

-- Measurements with one number per player: the number to sort by, and how it is written.
local SINGLE = {
    dps = function(player, set)
        local rate = player.damage.total / Seconds(set, player, "dps")
        return rate, string.format("%s  (%s)", PerSecond(rate), Full(player.damage.total))
    end,
    friendly = Amount("friendly"), absorbs = Amount("absorbs"), mana = Amount("mana"), energy = Amount("energy"), rage = Amount("rage"), runic = Amount("runic"),
    overheal = function(player)
        local over = player.healing.over
        return over, string.format("%s  (%.0f%% of all)", Full(over), Percent(over, over + player.healing.total))
    end,
    dots = Longest(false), hots = Longest(true),
    dispels = function(player)
        local count = 0
        for what, times in pairs(player.stops) do if Dispelled(what) then count = count + times end end
        return count, tostring(count)
    end,
    dispelled = Times("removed"), ress = Times("ress"), ccbreak = Times("breaks"),
    avoidable = function(player)
        local sum = Avoidable(player)
        return sum, string.format("%s  (%.0f%% of all)", Full(sum), Percent(sum, player.taken.total))
    end,
    deaths = function(player) return player.deaths, tostring(player.deaths) end,
    activity = function(player, set)
        local share = Percent(player.active, Length(set))
        return share, string.format("%.0f%%", share)
    end,
    interrupts = function(player)
        local stops, others = 0, 0
        for what, count in pairs(player.stops) do
            if string.find(what, "^Interrupted") then stops = stops + count else others = others + count end
        end
        return stops * 1000 + others, stops .. " / " .. others
    end,
    uptime = function(player)
        local count = 0
        for _ in pairs(player.effects) do count = count + 1 end
        return count, count .. (count == 1 and " effect" or " effects")
    end,
    misses = function(player)
        local lost = Sum(player.lost)
        return player.tries > 0 and Percent(lost, player.tries) + 0.001 or 0, string.format("%.1f%% of %d", Percent(lost, player.tries), player.tries)
    end,
}

local function RankBests()
    local list = {}
    for boss, characters in pairs(account.bests) do
        local best, newest = { rate = 0 }, 0
        for _, mine in pairs(characters) do
            for _, kind in ipairs({ "damage", "healing" }) do
                if mine[kind] then
                    if mine[kind].rate > best.rate then best = { rate = mine[kind].rate, kind = kind } end
                    newest = math.max(newest, mine[kind].stamp)
                end
            end
        end
        local right = string.format("%s/s", PerSecond(best.rate))
        list[#list + 1] = { name = boss, total = newest, right = right, report = right .. " " .. (best.kind or "") }
    end
    return list
end

local function Rank(set, id)
    if SINGLE[id] then
        local list = {}
        for name, player in pairs(set and set.players or {}) do
            local total, right = SINGLE[id](player, set, name)
            if total > 0 then list[#list + 1] = { name = name, class = player.class, total = total, right = right, report = right } end
        end
        if id == "interrupts" and set and set.through and next(set.through) then
            local count = Sum(set.through)
            list[#list + 1] = { name = THROUGH, total = -1, right = tostring(count), report = count .. (count == 1 and " cast" or " casts") }
        end
        table.sort(list, function(a, b)
            if a.total ~= b.total then return a.total > b.total end
            return a.name < b.name
        end)
        return list, #list
    elseif id == "bests" then
        local list = RankBests()
        table.sort(list, function(a, b)
            if a.total ~= b.total then return a.total > b.total end
            return a.name < b.name
        end)
        return list, #list
    end
    local list, sum = Ranking(set, id)
    for _, entry in ipairs(list) do
        entry.right = string.format("%s  (%s, %.1f%%)", Full(entry.total), PerSecond(entry.rate), entry.share * 100)
        entry.report = string.format("%s  (%.1f per second, %.1f%%)", Full(entry.total), entry.rate, entry.share * 100)
    end
    return list, sum
end

-- What everyone does per second together, or nil for measurements that are not a rate.
local function GroupRate(set, kind)
    if kind ~= "dps" and (SINGLE[kind] or kind == "bests") then return nil end
    local rate = 0
    for _, entry in ipairs((Ranking(set, kind == "dps" and "damage" or kind))) do rate = rate + entry.rate end
    return rate
end

local function SortDetails(list)
    table.sort(list, function(a, b)
        if a.total ~= b.total then return a.total > b.total end
        return a.spell < b.spell
    end)
    return list
end

local function Tally(list, keep)
    return function(_, player)
        local rows = {}
        for what, count in pairs(player[list]) do
            if not keep or keep(what) then rows[#rows + 1] = { spell = what, total = count, right = "x" .. count } end
        end
        return SortDetails(rows)
    end
end

local function OwnSpells(kind)
    return function(set, _, name)
        local list = Spells(set, kind, name)
        for _, row in ipairs(list) do row.right = string.format("%s  %.0f%%", Full(row.total), row.share * 100) end
        return list
    end
end

local function OwnTicks(buff)
    return function(set, player, name)
        local list = {}
        for effect, entry in pairs(player.effects) do
            if entry.tick and (entry.buff and true or false) == buff then
                local share = Percent(EffectTime(set, name, effect, entry), Length(set))
                list[#list + 1] = { spell = effect, total = share, right = string.format("%.0f%%", share), effect = entry }
            end
        end
        return SortDetails(list)
    end
end

local DETAILS = {
    dps = OwnSpells("damage"), friendly = OwnSpells("friendly"), absorbs = OwnSpells("absorbs"), mana = OwnSpells("mana"), energy = OwnSpells("energy"), rage = OwnSpells("rage"),
    runic = OwnSpells("runic"), dots = OwnTicks(false), hots = OwnTicks(true), dispels = Tally("stops", Dispelled), dispelled = Tally("removed"), ress = Tally("ress"), ccbreak = Tally("breaks"),
    overheal = function(set, _, name)
        local list = {}
        for _, row in ipairs(Spells(set, "healing", name)) do
            local entry = row.entry
            if entry.over > 0 then list[#list + 1] = { spell = row.spell, total = entry.over, right = string.format("%s  %.0f%%", Full(entry.over), Percent(entry.over, entry.over + entry.total)) } end
        end
        return SortDetails(list)
    end,
    avoidable = function(set, player, name)
        local list = {}
        for _, row in ipairs(Spells(set, "taken", name)) do
            if account.avoid[Attack(row.spell)] then
                row.right = Full(row.total)
                list[#list + 1] = row
            end
        end
        return list
    end,
    deaths = function(set, _, name)
        local list = {}
        for i = #set.deaths, 1, -1 do           -- the latest death first
            local death = set.deaths[i]
            if death.name == name then
                list[#list + 1] = { spell = "Died at " .. Clock(death.at), right = "", heading = true }
                for n = #death.log, 1, -1 do
                    local entry = death.log[n]
                    list[#list + 1] = { spell = string.format("%.1f s before: %s", entry.before, entry.text), recap = entry,
                        right = (entry.amount > 0 and Color("40ff40", "+" .. Full(entry.amount)) or Color("ff6060", "-" .. Full(-entry.amount)))
                            .. (entry.health and string.format("  %3.0f%%", entry.health * 100) or "") }
                end
            end
        end
        return list
    end,
    activity = function(set, player)
        local length = Length(set)
        local busy = math.min(player.active, length)
        return { { spell = "Acting", right = Clock(busy) }, { spell = "Doing nothing", right = Clock(length - busy) }, { spell = "Length", right = Clock(length) } }
    end,
    interrupts = function(_, player)
        local list = {}
        for what, count in pairs(player.stops) do list[#list + 1] = { spell = what, total = count, right = "x" .. count } end
        return SortDetails(list)
    end,
    uptime = function(set, player, name)
        local list = {}
        for effect, entry in pairs(player.effects) do
            local share = Percent(EffectTime(set, name, effect, entry), Length(set))
            list[#list + 1] = { spell = effect, total = share, right = string.format("%.0f%%", share), effect = entry }
        end
        return SortDetails(list)
    end,
    misses = function(_, player)
        local list = {}
        for key, count in pairs(player.lost) do
            local spell, how = UI.Split(key)
            list[#list + 1] = { spell = spell .. " " .. LOST[how], total = count, right = string.format("%d  %.1f%%", count, Percent(count, player.tries)), how = how }
        end
        return SortDetails(list)
    end,
}

local function Details(set, id, name)
    if id == "bests" then
        local list = {}
        for character, mine in pairs(account.bests[name] or {}) do
            for _, kind in ipairs({ "damage", "healing" }) do
                if mine[kind] then list[#list + 1] = { spell = character .. ", " .. kind, total = mine[kind].rate, right = PerSecond(mine[kind].rate) .. "/s", best = mine[kind] } end
            end
        end
        return SortDetails(list)
    elseif id == "interrupts" and name == THROUGH then
        local list = {}
        for what, count in pairs(set.through or {}) do list[#list + 1] = { spell = what, total = count, right = "x" .. count } end
        return SortDetails(list)
    elseif not set or not set.players[name] then
        return {}
    elseif DETAILS[id] then
        return DETAILS[id](set, set.players[name], name)
    end
    local list = Spells(set, id, name)
    for _, row in ipairs(list) do row.right = string.format("%s  %.0f%%", Full(row.total), row.share * 100) end
    return list
end

local function PlayerTip(set, kind, name, count)
    GameTooltip:SetText(name .. ": " .. string.lower(TITLES[kind]))
    local list = Details(set, kind, name)
    for i = 1, math.min(count or 10, #list) do
        local entry = list[i].entry
        GameTooltip:AddDoubleLine((list[i].entry and i .. ". " or "") .. list[i].spell
            .. (entry and entry.crits > 0 and Color("9d9d9d", string.format("  %d%% crit", entry.crits / entry.hits * 100)) or ""), list[i].right, 1, 1, 1, 1, 0.82, 0)
    end
    if #list > (count or 10) then GameTooltip:AddLine("and " .. #list - (count or 10) .. " more", 0.6, 0.6, 0.6) end
    local player = set.players[name]
    if kind == "healing" and player and player.healing.over > 0 then
        GameTooltip:AddDoubleLine("Overhealing", string.format("%s  %.0f%%", Full(player.healing.over),
            player.healing.over / (player.healing.over + player.healing.total) * 100), 1, 0.5, 0.4, 1, 0.5, 0.4)
    end
    if player and RATED[kind] then
        local total, seconds = player[kind == "healing" and "healing" or "damage"].total, Seconds(set, player, kind)
        GameTooltip:AddDoubleLine(string.format("%s in %.1f s", Full(total), seconds), PerSecond(total / seconds) .. " per second", 0.6, 0.8, 1, 0.6, 0.8, 1)
    end
    if player and player.deaths > 0 and kind ~= "deaths" then GameTooltip:AddLine(player.deaths == 1 and "Died once" or "Died " .. player.deaths .. " times", 1, 0.4, 0.4) end
end

---------------------------------------------------------------------------
-- Reporting
---------------------------------------------------------------------------

-- channel and target are for one report. Without them it goes where the options say.
local function Send(lines, channel, target)
    channel = channel or db.channel
    if channel == "GROUP" then
        channel = GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY" or nil
    elseif channel == "PARTY" and GetNumPartyMembers() == 0 or channel == "GUILD" and not IsInGuild() then
        channel = nil
    elseif channel == "SELF" then
        channel = nil
    end
    for _, line in ipairs(lines) do
        if channel then SendChatMessage(string.sub(line, 1, 250), channel, nil, target) else Print(line) end
    end
end

local function Report(set, kind, channel, target)
    local list, sum = Rank(set, kind)
    if sum == 0 then
        Print("nothing to report yet.")
        return
    end
    local head = kind == "bests" and TITLES[kind] or string.format("%s: %s (%s)", TITLES[kind], SetTitle(set), Clock(Length(set)))
    local rate = GroupRate(set, kind)
    if rate and kind == "dps" then head = head .. string.format(", %.1f per second", rate) elseif rate then head = head .. string.format(", %s, %.1f per second", Full(sum), rate) end
    local lines = { head }
    for i = 1, math.min(db.lines, #list) do lines[#lines + 1] = string.format("%d. %s  %s", i, list[i].name, list[i].report) end
    Send(lines, channel, target)
end

local function ReportPlayer(set, kind, name)
    local list = Details(set, kind, name)
    if #list == 0 then return end
    local head = kind == "bests" and name or string.format("%s's %s: %s (%s)", name, string.lower(TITLES[kind]), SetTitle(set), Clock(Length(set)))
    if name == THROUGH then head = "Casts that got through: " .. SetTitle(set) end
    local lines = { head }
    for i = 1, math.min(db.lines + (kind == "deaths" and 1 or 0), #list) do
        -- Chat refuses some color codes, so reports are plain.
        local right = string.gsub(string.gsub(list[i].right, "|c%x%x%x%x%x%x%x%x", ""), "|r", "")
        lines[#lines + 1] = (list[i].entry and i .. ". " or "") .. list[i].spell .. (right ~= "" and "  " .. (list[i].entry and list[i].share and string.format("%s  (%.0f%%)", Full(list[i].total), list[i].share * 100) or right) or "")
    end
    Send(lines)
end

---------------------------------------------------------------------------
-- The small meter
---------------------------------------------------------------------------

local function MeterSet()
    if db.view == "instance" then return Overall() end
    return picked or lastSet or db.fights[1]
end

---------------------------------------------------------------------------
-- Menus of the small meter
---------------------------------------------------------------------------

local function KindMenu(button)
    local entries = {}
    for i, kind in ipairs(MENU) do
        entries[i] = { TITLES[kind], function()
            db.kind, db.both = kind, false
            Refresh()
        end, kind == db.kind }
    end
    UI.Menu(entries, button)
end

local AskToClear
local function FightMenu(button)
    local function Pick(view, set)
        return function()
            db.view, picked = view, set
            Refresh()
        end
    end
    local whole = Overall()
    local entries = { { "Everything" .. (whole and ": " .. whole.name or ""), Pick("instance"), db.view == "instance" },
        { "Current or last fight", Pick("fight"), db.view ~= "instance" and not picked } }
    for i, set in ipairs(db.fights) do
        entries[#entries + 1] = { string.format("%d. %s  %s-%s", i, set.name, date("%H:%M:%S", set.stamp - set.length), date("%H:%M:%S", set.stamp)), Pick("fight", set), db.view ~= "instance" and picked == set }
    end
    entries[#entries + 1] = { Color("ff6060", "Clear all numbers"), function() AskToClear() end }
    UI.Menu(entries, button)
end

local function ReportMenu(button)
    local function To(channel, target)
        return function() Report(MeterSet(), db.kind, channel, target) end
    end
    local entries = { { "Party or raid", To("GROUP") }, { "Guild", To("GUILD") }, { "Say", To("SAY") } }
    local target = UnitIsPlayer("target") and UnitName("target")
    if target and target ~= UnitName("player") then entries[#entries + 1] = { "Whisper to " .. target, To("WHISPER", target) } end
    entries[#entries + 1] = { "Only me", To("SELF") }
    UI.Menu(entries, button)
end

local function DrawMeter()
    if not meter:IsShown() then return end
    local set = MeterSet()
    local list, sum = Rank(set, db.kind)
    meter.title:SetText(set and SetTitle(set) .. Color("9d9d9d", "  " .. Clock(Length(set))) .. (RATED[db.kind] and not db.recount and Color("ff9040", "  fight time") or "") or "No fight yet")
    meter.total:SetText(sum > 0 and GroupRate(set, db.kind) and PerSecond(GroupRate(set, db.kind)) .. "/s" or "")
    meter.kind.label:SetText(db.kind == "interrupts" and "Interrupts" or db.kind == "bests" and "Bests" or TITLES[db.kind])
    meter.view.label:SetText(db.view == "instance" and "Instance" or picked and "Old fight" or "Fight")
    if meter.offset >= #list then meter.offset = 0 end
    for i, row in ipairs(meter.rows) do
        local entry = i <= db.rows and list[meter.offset + i]
        row.who = entry and entry.name
        UI.SetShown(row, entry)
        if entry then
            local r, g, b = ClassColor(entry.class)
            row:SetStatusBarColor(r * 0.75, g * 0.75, b * 0.75)
            row:SetMinMaxValues(0, math.max(1, list[1].total))
            row:SetValue(math.max(0, entry.total))
            row.name:SetText(meter.offset + i .. ". " .. entry.name)
            row.amount:SetText(entry.right)
        end
    end
end

local OpenWindow

local function LayoutMeter()
    meter:SetWidth(db.width)
    meter:SetHeight(50 + db.rows * 17)
    meter:SetScale(db.scale / 100)
    meter:ClearAllPoints()
    meter:SetPoint("CENTER", UIParent, "CENTER", db.meterX, db.meterY)
    for _, row in ipairs(meter.rows) do row:SetWidth(db.width - 14) end
    local wide = (db.width - 30) / 4
    for i, button in ipairs({ meter.kind, meter.view, meter.report, meter.graph }) do
        button:SetWidth(wide - 2)
        button:ClearAllPoints()
        button:SetPoint("BOTTOMLEFT", 16 + (i - 1) * wide, 6)
    end
    for _, grip in ipairs(meter.grips) do UI.SetShown(grip, not db.locked) end
    UI.SetShown(meter, db.shown)
    DrawMeter()
end

local function CloseMeter()
    db.shown = false
    LayoutMeter()
    Print("hidden, but still counting. /meter shows it again.")
end

local OpenOptions
local function Hint(button, title, ...)
    local lines = { ... }
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(title)
        for _, line in ipairs(lines) do GameTooltip:AddLine(line, 1, 1, 1) end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- A corner to drag: wider or narrower, and more or fewer names. The corner across from it stays where it is.
local function CreateGrip(right)
    local grip = CreateFrame("Button", nil, meter)
    grip:SetWidth(14)
    grip:SetHeight(14)
    grip:SetPoint(right and "BOTTOMRIGHT" or "BOTTOMLEFT", right and -3 or 3, 3)
    grip.dots = {}
    for row = 0, 2 do                   -- three rows of dots, like stairs into the corner
        for column = 0, 2 - row do
            local dot = grip:CreateTexture(nil, "OVERLAY")
            dot:SetTexture(0.8, 0.7, 0.45, 0.9)
            dot:SetWidth(2)
            dot:SetHeight(2)
            dot:SetPoint(right and "BOTTOMRIGHT" or "BOTTOMLEFT", (right and -1 or 1) * (1 + column * 4), 1 + row * 4)
            grip.dots[#grip.dots + 1] = dot
        end
    end
    local function Color3(r, g, b) for _, dot in ipairs(grip.dots) do dot:SetTexture(r, g, b, 0.9) end end
    local fromX, fromY, width, rows, x, y
    grip:SetScript("OnMouseDown", function()
        fromX, fromY = GetCursorPosition()
        width, rows, x, y = db.width, db.rows, db.meterX, db.meterY
    end)
    grip:SetScript("OnMouseUp", function() fromX = nil end)
    grip:SetScript("OnHide", function() fromX = nil end)
    grip:SetScript("OnUpdate", function()
        if not fromX then return end
        local nowX, nowY = GetCursorPosition()
        local scale = meter:GetEffectiveScale()
        local wider, taller = (nowX - fromX) / scale * (right and 1 or -1), (fromY - nowY) / scale
        local newWidth = math.floor(math.max(WIDTHS[1], math.min(WIDTHS[2], width + wider)) + 0.5)
        local newRows = math.max(ROWS[1], math.min(ROWS[2], math.floor(rows + taller / 17 + 0.5)))
        if newWidth == db.width and newRows == db.rows then return end
        db.width, db.rows = newWidth, newRows
        db.meterX, db.meterY = x + (newWidth - width) / 2 * (right and 1 or -1), y - (newRows - rows) * 17 / 2
        LayoutMeter()
    end)
    Hint(grip, "Drag to resize", "Sideways for the width, up or down for more names.")
    local enter, leave = grip:GetScript("OnEnter"), grip:GetScript("OnLeave")
    grip:SetScript("OnEnter", function(self)
        Color3(1, 1, 1)
        enter(self)
    end)
    grip:SetScript("OnLeave", function(self)
        Color3(0.8, 0.7, 0.45)
        leave(self)
    end)
    return grip
end

local function CreateMeter()
    meter = CreateFrame("Frame", "FightMeterFrame", UIParent)
    meter.rows, meter.offset = {}, 0
    meter:SetFrameStrata("LOW")
    meter:SetMovable(true)
    meter:SetClampedToScreen(true)
    meter:EnableMouse(true)
    meter:EnableMouseWheel(true)
    meter:RegisterForDrag("LeftButton")
    meter:SetBackdrop(UI.INSET)
    meter:SetBackdropColor(0.03, 0.03, 0.03, 0.85)
    meter:SetBackdropBorderColor(0.8, 0.65, 0.35)
    meter:SetScript("OnDragStart", function() if not db.locked then meter:StartMoving() end end)
    meter:SetScript("OnDragStop", function()
        meter:StopMovingOrSizing()
        local mx, my = meter:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local scale = meter:GetScale()
        db.meterX, db.meterY = mx - ux / scale, my - uy / scale
        LayoutMeter()
    end)
    meter:SetScript("OnMouseWheel", function(_, delta)
        meter.offset = math.max(0, meter.offset - delta * 3)
        DrawMeter()
    end)
    meter.title = UI.Label(meter, "GameFontNormalSmall")
    meter.title:SetPoint("TOPLEFT", 9, -7)
    meter.title:SetPoint("RIGHT", meter, "RIGHT", -88, 0)
    meter.title:SetHeight(12)
    meter.total = UI.Label(meter, nil, "RIGHT")
    meter.total:SetPoint("TOPRIGHT", -39, -7)
    meter:SetScript("OnMouseUp", function(_, mouse) if mouse == "RightButton" then KindMenu() end end)
    local function Icon(x, texture, size, onClick)
        local icon = CreateFrame("Button", nil, meter)
        icon:SetWidth(size)
        icon:SetHeight(size)
        icon:SetPoint("CENTER", meter, "TOPRIGHT", x, -13)
        icon:SetNormalTexture(texture)
        icon:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
        icon:SetScript("OnClick", function()
            PlaySound("igMainMenuOption")
            onClick()
        end)
        return icon
    end
    meter.close = Icon(-13, "Interface\\Buttons\\UI-Panel-MinimizeButton-Up", 22, CloseMeter)
    Hint(meter.close, "Close", "It keeps counting. Type /meter to show it again.")
    meter.gear = Icon(-29, "Interface\\Buttons\\UI-OptionsButton", 14, function() OpenOptions() end)
    Hint(meter.gear, "Options")
    for i = 1, 15 do
        local row = CreateFrame("StatusBar", nil, meter)
        row:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        row:SetHeight(16)
        row:SetPoint("TOPLEFT", 7, -22 - (i - 1) * 17)
        row:SetFrameLevel(meter:GetFrameLevel() + 1)
        row.name = UI.Label(row)
        row.name:SetPoint("LEFT", 4, 0)
        row.amount = UI.Label(row, nil, "RIGHT")
        row.amount:SetPoint("RIGHT", -4, 0)
        row:EnableMouse(true)
        row:RegisterForDrag("LeftButton")
        row:SetScript("OnDragStart", function() meter:GetScript("OnDragStart")() end)
        row:SetScript("OnDragStop", function() meter:GetScript("OnDragStop")() end)
        row:SetScript("OnMouseUp", function(self, mouse)
            if mouse == "RightButton" then
                KindMenu()
                return
            end
            if not self.who then return end
            if IsShiftKeyDown() then ReportPlayer(MeterSet(), db.kind, self.who) else OpenWindow(MeterSet(), self.who) end
        end)
        row:SetScript("OnEnter", function(self)
            local set = MeterSet()
            if not self.who or not set then return end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            PlayerTip(set, db.kind, self.who)
            GameTooltip:AddLine("Click for the graph, Shift-click to report", 0.6, 0.6, 0.6)
            GameTooltip:AddLine("Right-click to measure something else", 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        meter.rows[i] = row
    end
    local function Button(onClick) return UI.Button(meter, 50, 18, "", onClick) end
    meter.kind = Button(function(self) KindMenu(self) end)
    Hint(meter.kind, "What to measure")
    meter.view = Button(function(self) FightMenu(self) end)
    Hint(meter.view, "Which fight")
    meter.report = Button(function(self, mouse)
        if mouse == "RightButton" then ReportMenu(self) else Report(MeterSet(), db.kind) end
    end)
    Hint(meter.report, "Report", "Click to report to where the options say.", "Right-click to choose who gets it.")
    meter.report.label:SetText("Report")
    meter.graph = Button(function()
        if window:IsShown() then window:Hide() else OpenWindow(MeterSet()) end
    end)
    meter.graph.label:SetText("Graph")
    meter.grips = { CreateGrip(false), CreateGrip(true) }
end

---------------------------------------------------------------------------
-- The graph
---------------------------------------------------------------------------

local GRAPH = { left = 252, top = -64, width = 574, height = 150 }
local shownSet, shownName       -- what the window shows; no name means everyone
local graphName                 -- the same name if it is a player, who can have a graph
local MORE_ROWS = 6             -- as many of the other measurements as fit in the window at once
local moreKind                  -- the measurement that the list was last turned to
local moreList, fightList, playerList, spellList, graph, kindButtons, viewButton, barsButton, bothButton

-- The names that get a color, the most first. Everything else is added up as "Others".
local function TopNames(totals)
    local names = {}
    for name, total in pairs(totals) do if total > 0 then names[#names + 1] = name end end
    table.sort(names, function(a, b)
        if totals[a] ~= totals[b] then return totals[a] > totals[b] end
        return a < b
    end)
    local colored = {}
    for i = 1, math.min(#names, TOP) do colored[names[i]] = i end
    return names, colored
end

-- Bars of a fight: { from, to, parts = { name = amount }, total, seconds, deaths }.
-- One bar covers as many seconds as it takes to fit the fight in 30 bars, or 60 fine ones.
local function FightBars(set, kind, who)
    local avoidable = kind == "avoidable"
    if avoidable then kind = "taken" end
    local length, step = math.ceil(Length(set)), STEPS[#STEPS]
    for _, s in ipairs(STEPS) do
        if length / s <= (db.fine and MAX_BARS or WIDE_BARS) then
            step = s
            break
        end
    end
    local bars, totals = {}, {}
    for i = 1, math.ceil(length / step) do
        bars[i] = { from = (i - 1) * step, to = math.min(length, i * step), parts = {}, total = 0, deaths = {} }
        bars[i].seconds = bars[i].to - bars[i].from
    end
    for name, player in pairs(set.players) do
        if not who or name == who then
            for spell, entry in pairs(player[kind].spells) do
                if avoidable and not account.avoid[Attack(spell)] then entry = { total = 0 } end
                local key = who and spell or name
                totals[key] = (totals[key] or 0) + entry.total
                for second, amount in pairs(entry.times or {}) do
                    local bar = bars[math.min(#bars, math.floor((second - 1) / step) + 1)]
                    bar.parts[key] = (bar.parts[key] or 0) + amount
                    bar.total = bar.total + amount
                end
            end
        end
    end
    for _, death in ipairs(set.deaths or {}) do
        local bar = bars[math.min(#bars, math.floor(death.at / step) + 1)]
        if not who or death.name == who then bar.deaths[#bar.deaths + 1] = death.name end
    end
    return bars, totals, step
end

-- An instance has one bar for every fight.
local function InstanceBars(set, kind, who)
    if kind == "avoidable" then kind = "taken" end      -- its fights only keep totals
    local bars, totals = {}, {}
    for i, source in ipairs(set.bars or {}) do
        local bar = { name = source.name, boss = source.boss, killed = source.killed, parts = {}, total = 0, seconds = source.length, deaths = {}, count = source.deaths }
        for name, player in pairs(source.players) do
            if not who or name == who then
                local amount = player[kind] or 0
                bar.parts[name], bar.total = amount, bar.total + amount
                totals[name] = (totals[name] or 0) + amount
            end
        end
        bars[i] = bar
    end
    return bars, totals
end

local function NiceTop(value)
    if value <= 0 then return 1 end
    local power = 10 ^ math.floor(math.log10(value))
    for _, step in ipairs({ 1, 1.5, 2, 3, 4, 5, 7.5, 10 }) do
        if value <= step * power then return step * power end
    end
end

local function Slab(number)
    local slab = graph.slabs[number]
    if not slab then
        slab = graph:CreateTexture(nil, "ARTWORK")
        graph.slabs[number] = slab
    end
    return slab
end

-- Puts a colored piece of a bar on the graph. y is its lower edge.
local function PutSlab(number, color, x, y, wide, height)
    local slab = Slab(number)
    slab:SetTexture(color[1], color[2], color[3], 1)
    slab:ClearAllPoints()
    slab:SetPoint("BOTTOMLEFT", x + 0.5, y)
    slab:SetWidth(math.max(1, wide - 1))
    slab:SetHeight(height)
    slab:Show()
end

local function PlaceColumns(bars, wide)
    for i, column in ipairs(graph.columns) do
        local bar = bars[i]
        column.bar = bar
        UI.SetShown(column, bar)
        UI.SetShown(column.death, bar and (#bar.deaths > 0 or (bar.count or 0) > 0))
        if bar then
            column:ClearAllPoints()
            column:SetPoint("BOTTOMLEFT", (i - 1) * wide, 0)
            column:SetWidth(wide)
        end
    end
end

-- Texts below the graph, and the colors' names.
local function DrawLabels(bars, wide, whole, step, names, what)
    graph.from:SetText(whole and "First fight" or "0:00")
    graph.to:SetText(#bars == 0 and "" or whole and "Fight " .. #bars or Clock(math.max(#bars, 20) * step))
    graph.to:SetPoint("TOPRIGHT", graph, "BOTTOMLEFT", whole and math.max(#bars * wide, 130) or GRAPH.width, -3)
    graph.caption:SetText(what .. " per second" .. (whole and ". One bar for each fight" or step > 1 and ". One bar is " .. step .. " seconds" or ""))
    for i = 1, TOP + 1 do
        UI.SetShown(graph.keys[i], names[i])
        if names[i] then graph.keys[i].text:SetText(names[i]) end
        local color = db.both and (i == 1 and DONE_COLOR or TAKEN_COLOR) or PALETTE[i]
        graph.keys[i].square:SetTexture(color[1], color[2], color[3], 1)
    end
end

-- Damage done goes up from the middle, damage taken goes down, on the same scale.
local function DrawBoth()
    local whole = shownSet.bars ~= nil
    local Bars = whole and InstanceBars or FightBars
    local bars, _, step = Bars(shownSet, "damage", graphName)
    local taken, most = Bars(shownSet, "taken", graphName), 0
    for i, bar in ipairs(bars) do
        bar.taken = taken[i]
        most = math.max(most, bar.total / math.max(1, bar.seconds), taken[i].total / math.max(1, bar.seconds))
    end
    local top, half, used = NiceTop(most), GRAPH.height / 2, 0
    local wide = GRAPH.width / math.max(#bars, whole and 8 or 20)
    PlaceColumns(bars, wide)
    for i, bar in ipairs(bars) do
        local seconds, x = math.max(1, bar.seconds), (i - 1) * wide
        local up, down = bar.total / seconds / top * half, bar.taken.total / seconds / top * half
        if up >= 0.5 then
            used = used + 1
            PutSlab(used, DONE_COLOR, x, half, wide, up)
        end
        if down >= 0.5 then
            used = used + 1
            PutSlab(used, TAKEN_COLOR, x, half - down, wide, down)
        end
    end
    for i = used + 1, #graph.slabs do graph.slabs[i]:Hide() end
    graph.high:SetText(most > 0 and Short(top) .. "/s" or "")
    graph.middle:SetText(most > 0 and "0" or "")
    graph.low:SetText(most > 0 and Short(top) .. "/s" or "")
    graph.none:SetText(most > 0 and "" or "Nothing here yet")
    DrawLabels(bars, wide, whole, step, { "Damage done", "Damage taken" }, (graphName or "Everyone") .. ", damage done and taken")
end

local function DrawGraph()
    if db.both then
        DrawBoth()
        return
    end
    graph.low:SetText("")
    local whole = shownSet.bars ~= nil
    local kind = GRAPH_KIND[db.kind] or db.kind
    if whole and kind == "avoidable" then kind = "taken" end
    local bars, totals, step = (whole and InstanceBars or FightBars)(shownSet, kind, graphName)
    local names, colored = TopNames(totals)
    local most, used = 0, 0
    for _, bar in ipairs(bars) do most = math.max(most, bar.total / math.max(1, bar.seconds)) end
    local top = NiceTop(most)
    local wide = GRAPH.width / math.max(#bars, whole and 8 or 20)
    PlaceColumns(bars, wide)
    for i, bar in ipairs(bars) do
        local x, y = (i - 1) * wide, 0
        local rest = bar.total
        for rank = 1, TOP + 1 do
            local name = names[rank]
            local amount = rank <= TOP and (name and bar.parts[name] or 0) or rest
            if rank <= TOP then rest = rest - amount end
            local height = amount / math.max(1, bar.seconds) / top * GRAPH.height
            if height >= 0.5 then
                used = used + 1
                PutSlab(used, PALETTE[rank], x, y, wide, height)
            end
            y = y + height
        end
    end
    for i = used + 1, #graph.slabs do graph.slabs[i]:Hide() end
    graph.high:SetText(most > 0 and Short(top) .. "/s" or "")
    graph.middle:SetText(most > 0 and Short(top / 2) or "")
    graph.none:SetText(most > 0 and "" or "Nothing here yet")
    local keys = {}
    for rank = 1, math.min(TOP, #names) do
        -- The enemy's name would leave no room for the attack.
        keys[rank] = graphName and (kind == "taken" or kind == "avoidable") and Attack(names[rank]) or names[rank]
    end
    if #names > TOP then keys[TOP + 1] = "Others" end
    DrawLabels(bars, wide, whole, step, keys, (graphName and graphName .. (whole and "" or ", by spell") or "Everyone") .. ", " .. string.lower(TITLES[kind]))
    graph.names, graph.colored = names, colored
end

local function PartsTip(bar, count, plain)
    local names = {}
    for name, amount in pairs(bar.parts) do if amount > 0 then names[#names + 1] = name end end
    table.sort(names, function(a, b)
        if bar.parts[a] ~= bar.parts[b] then return bar.parts[a] > bar.parts[b] end
        return a < b
    end)
    for i = 1, math.min(count, #names) do
        local color = plain or PALETTE[graph.colored[names[i]] or TOP + 1]
        GameTooltip:AddDoubleLine(names[i], string.format("%s  %.0f%%", Full(bar.parts[names[i]]), bar.parts[names[i]] / bar.total * 100), color[1], color[2], color[3], 1, 1, 1)
    end
end

local function BarTip(bar)
    GameTooltip:SetText(bar.name and bar.name .. (bar.killed and " (killed)" or "") or Clock(bar.from) .. " to " .. Clock(bar.to))
    local function Total(title, total, color)
        GameTooltip:AddDoubleLine(title, Full(total) .. "  (" .. PerSecond(total / math.max(1, bar.seconds)) .. "/s)", color[1], color[2], color[3], color[1], color[2], color[3])
    end
    if db.both and bar.taken then
        Total("Damage done", bar.total, DONE_COLOR)
        PartsTip(bar, 4, { 1, 1, 1 })
        Total("Damage taken", bar.taken.total, TAKEN_COLOR)
        PartsTip(bar.taken, 4, { 1, 1, 1 })
    else
        Total(TITLES[GRAPH_KIND[db.kind] or db.kind], bar.total, { 1, 0.82, 0 })
        PartsTip(bar, 8)
    end
    if bar.name then GameTooltip:AddLine("Lasted " .. Clock(bar.seconds), 0.6, 0.6, 0.6) end
    for _, name in ipairs(bar.deaths) do GameTooltip:AddLine(name .. " died", 1, 0.4, 0.4) end
    if (bar.count or 0) > 0 then GameTooltip:AddLine(bar.count .. (bar.count == 1 and " death" or " deaths"), 1, 0.4, 0.4) end
end

local HEADINGS = {
    damage = function(name) return name .. "'s spells" end, taken = function(name) return "What hit " .. name end, healed = function(name) return "Who healed " .. name end,
    avoidable = function(name) return "What " .. name .. " could have avoided" end, deaths = function(name) return "Before " .. name .. " died, latest first" end,
    activity = function(name) return name .. "'s time" end, interrupts = function(name) return name == THROUGH and "Casts nobody stopped" or "What " .. name .. " stopped" end,
    uptime = function(name) return name .. "'s effects" end, misses = function(name) return "How " .. name .. "'s attacks failed" end,
    friendly = function(name) return "Who " .. name .. " hit" end, absorbs = function(name) return name .. "'s shields" end, overheal = function(name) return "Too much healing by " .. name end,
    dots = function(name) return name .. "'s damage over time" end, hots = function(name) return name .. "'s healing over time" end, dispels = function(name) return "What " .. name .. " removed" end,
    dispelled = function(name) return "Removed from " .. name end, ress = function(name) return "Brought back by " .. name end, ccbreak = function(name) return "What " .. name .. " broke" end,
    mana = function(name) return "Where " .. name .. "'s mana came from" end, energy = function(name) return "Where " .. name .. "'s energy came from" end,
    rage = function(name) return "Where " .. name .. "'s rage came from" end, runic = function(name) return "Where " .. name .. "'s runic power came from" end, bests = function(name) return name end,
}
local HINTS = {
    taken = "Right-click an attack to mark it as avoidable.", avoidable = "Right-click an attack to unmark it.", interrupts = "Interrupts / dispels.",
    deaths = "The health is the last your game knew of.", activity = "Each action counts as " .. ACTIVE .. " seconds, or until the cast is over.",
    uptime = "Up on at least one target.", dots = "The one that was up the longest. Up on at least one target.", hots = "The one that was up the longest. Up on at least one target.",
    absorbs = "Estimated: the combat log does not say whose shield it was.", mana = "Only from spells and effects, not normal regeneration.", energy = "Only from spells and effects, not normal regeneration.",
    rage = "Only from spells and effects, not from hitting or being hit.", misses = "Missed: more hit helps. Dodged or parried: more expertise, or stand behind.",
}
local EMPTY = {
    avoidable = "Nothing marked was taken. Open Taken and right-click an attack to mark it.", deaths = "Nobody died.", interrupts = "Nobody interrupted or dispelled.",
    bests = "Kill a boss in an instance to set your first.",
}

local function DrawWindow(keep)
    if not window:IsShown() then return end
    local sets = {}
    if db.instance then sets[#sets + 1] = db.instance end
    if db.world then sets[#sets + 1] = db.world end
    if fight then sets[#sets + 1] = fight end
    for _, set in ipairs(db.fights) do sets[#sets + 1] = set end
    local known = false
    for _, set in ipairs(sets) do known = known or set == shownSet end
    if not known then shownSet = fight or db.fights[1] or sets[1] or NewSet("No fight yet") end
    local ranked = Rank(shownSet, db.kind)
    local listed = shownName and shownSet.players[shownName] and db.kind ~= "bests"
    for _, entry in ipairs(ranked) do listed = listed or entry.name == shownName end
    if not listed then shownName = nil end
    graphName = db.kind ~= "bests" and shownName and shownSet.players[shownName] and shownName or nil
    for kind, button in pairs(kindButtons) do UI.Mark(button, kind == db.kind and not db.both) end
    UI.Mark(bothButton, db.both)
    if db.kind ~= moreKind then      -- it can be chosen elsewhere, so turn to its page
        moreKind = db.kind
        for i, kind in ipairs(MORE) do
            if kind == moreKind then moreList.offset = i - 1 - (i - 1) % MORE_ROWS end
        end
    end
    moreList.Set(MORE, true)
    fightList.Set(sets, true)
    playerList.empty = EMPTY[db.kind] or "Nothing here yet"
    playerList.Set(ranked, keep)
    local name = shownName or ranked[1] and ranked[1].name
    spellList.Set(name and Details(shownSet, db.kind, name) or {}, keep)
    window.players:SetText(db.kind == "bests" and "Bosses" or TITLES[db.kind])
    window.spells:SetText(name and (HEADINGS[db.kind] or HEADINGS.damage)(name) or "Details")
    window.hint:SetText(#ranked == 0 and EMPTY[db.kind] or HINTS[db.kind] or "")
    UI.SetShown(viewButton, shownName)
    barsButton.label:SetText(db.fine and "Wider bars" or "Finer bars")
    UI.SetShown(barsButton, not shownSet.bars)
    DrawGraph()
end

function OpenWindow(set, name)
    shownSet, shownName = set, name
    if window:IsShown() then DrawWindow() else window:Show() end
end

function Refresh()
    DrawMeter()
    DrawWindow(true)
end

local function CreateWindow()
    window = UI.Window(840, 508, db)
    kindButtons = {}
    for i, kind in ipairs({ "damage", "healing", "taken" }) do
        kindButtons[kind] = UI.PutButton(window, kind == "taken" and "Taken" or TITLES[kind], GRAPH.left - 40 + (i - 1) * 72, -30, 70, function()
            db.kind, db.both = kind, false
            Refresh()
        end)
    end
    bothButton = UI.PutButton(window, "Done + taken", GRAPH.left - 40 + 216, -30, 96, function()
        db.kind, db.both = "damage", true
        Refresh()
    end)
    viewButton = UI.PutButton(window, "Show everyone", 530, -30, 102, function()
        shownName = nil
        DrawWindow()
    end)
    barsButton = UI.PutButton(window, "", 636, -30, 82, function()
        db.fine = not db.fine
        DrawWindow(true)
    end)
    UI.PutButton(window, "Report", 722, -30, 76, function()
        if shownName then ReportPlayer(shownSet, db.kind, shownName) else Report(shownSet, db.kind) end
    end)
    UI.Text(window, "GameFontNormalSmall", 12, -36):SetText("Fights")
    fightList = UI.List(window, { left = 12, top = -56, width = 184, rows = 15, height = 17, rightWidth = 42,
        selected = function(set) return set == shownSet end,
        draw = function(row, set)
            local name = SetTitle(set)
            row.name:SetText(set.bars and Color("ffd100", set == db.world and name or "All of " .. name) or set == fight and Color("40ff40", name) or set.boss and Color(set.killed and "ff9040" or "ff6060", name) or name)
            row.right:SetText(Clock(Length(set)))
        end,
        click = function(set)
            shownSet = set
            DrawWindow()
        end,
        tip = function(set)
            GameTooltip:SetText(SetTitle(set))
            GameTooltip:AddLine(date("%H:%M, %d %b", set.stamp), 1, 1, 1)
            if set.boss then GameTooltip:AddLine(set.killed and "Boss, killed" or "Boss, not killed", 1, 0.56, 0.25) end
        end })

    UI.Text(window, "GameFontNormalSmall", 12, -330):SetText("More measurements")
    moreList = UI.List(window, { left = 12, top = -348, width = 184, rows = MORE_ROWS, height = 17, rightWidth = 5, pager = true,
        selected = function(id) return id == db.kind and not db.both end,
        draw = function(row, id) row.name:SetText(TITLES[id]) end,
        click = function(id)
            db.kind, db.both = id, false
            Refresh()
            DrawWindow()
        end })

    UI.Panel(window, GRAPH.left - 40, GRAPH.top, GRAPH.width + 40, GRAPH.height + 46)
    graph = CreateFrame("Frame", nil, window)
    graph:SetPoint("TOPLEFT", GRAPH.left, GRAPH.top - 8)
    graph:SetWidth(GRAPH.width)
    graph:SetHeight(GRAPH.height)
    graph.slabs, graph.columns, graph.keys = {}, {}, {}
    for _, part in ipairs({ 0, 0.5, 1 }) do
        local line = graph:CreateTexture(nil, "BACKGROUND")
        line:SetTexture(1, 1, 1, part == 0.5 and 0.25 or part == 0 and 0.4 or 0.12)
        line:SetHeight(1)
        line:SetPoint("BOTTOMLEFT", 0, part * GRAPH.height)
        line:SetPoint("BOTTOMRIGHT", 0, part * GRAPH.height)
    end
    for i = 1, MAX_BARS do
        local column = CreateFrame("Button", nil, graph)
        column:SetHeight(GRAPH.height)
        column:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
        column.death = column:CreateTexture(nil, "OVERLAY")
        column.death:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
        column.death:SetWidth(14)
        column.death:SetHeight(14)
        column.death:SetPoint("TOP", 0, 4)
        column:SetScript("OnEnter", function(self)
            if not self.bar then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            BarTip(self.bar)
            GameTooltip:Show()
        end)
        column:SetScript("OnLeave", function() GameTooltip:Hide() end)
        graph.columns[i] = column
    end
    local function Mark(point, x, y, justify)
        local label = UI.Label(graph, "GameFontDisableSmall", justify)
        label:SetPoint(point, graph, "BOTTOMLEFT", x, y)
        return label
    end
    graph.high, graph.middle = Mark("RIGHT", -3, GRAPH.height - 3, "RIGHT"), Mark("RIGHT", -3, GRAPH.height / 2, "RIGHT")
    graph.low = Mark("RIGHT", -3, 3, "RIGHT")
    graph.from, graph.to = Mark("TOPLEFT", 0, -3), Mark("TOPRIGHT", GRAPH.width, -3, "RIGHT")
    graph.caption = UI.Label(graph, "GameFontNormalSmall", "CENTER")
    graph.caption:SetPoint("TOP", graph, "BOTTOM", 0, -3)
    graph.none = UI.Label(graph, "GameFontDisable", "CENTER")
    graph.none:SetPoint("CENTER")
    for i = 1, TOP + 1 do
        local key = CreateFrame("Frame", nil, graph)
        key:SetWidth(100)
        key:SetHeight(12)
        key:SetPoint("TOPLEFT", graph, "BOTTOMLEFT", (i - 1) * 101 - 30, -20)
        local square = key:CreateTexture(nil, "ARTWORK")
        key.square = square
        square:SetWidth(9)
        square:SetHeight(9)
        square:SetPoint("LEFT")
        key.text = UI.Label(key)
        key.text:SetPoint("LEFT", 12, 0)
        key.text:SetWidth(86)
        key.text:SetHeight(12)
        graph.keys[i] = key
    end

    window.players = UI.Text(window, "GameFontNormalSmall", 212, -280, 250)
    playerList = UI.List(window, { left = 212, top = -298, width = 256, rows = 10, height = 17, rightWidth = 128,
        selected = function(entry) return entry.name == shownName end,
        draw = function(row, entry)
            row.name:SetText(entry.name)
            if entry.class then row.name:SetTextColor(ClassColor(entry.class)) end
            row.right:SetText(entry.right)
        end,
        click = function(entry)
            if IsShiftKeyDown() then
                ReportPlayer(shownSet, db.kind, entry.name)
                return
            end
            shownName = shownName ~= entry.name and entry.name or nil
            DrawWindow()
        end,
        tip = function(entry) PlayerTip(shownSet, db.kind, entry.name) end })
    window.spells = UI.Text(window, "GameFontNormalSmall", 482, -280, 340)
    spellList = UI.List(window, { left = 482, top = -298, width = 344, rows = 10, height = 17, rightWidth = 100, aged = true,
        draw = function(row, entry)
            local marked = (db.kind == "taken" or db.kind == "avoidable") and account.avoid[Attack(entry.spell)]
            row.name:SetText(entry.heading and Color("ffd100", entry.spell) or marked and Color("ff9040", entry.spell) or entry.spell)
            row.right:SetText(entry.right)
        end,
        click = function(entry, mouse)
            if mouse ~= "RightButton" or db.kind ~= "taken" and db.kind ~= "avoidable" then return end
            local attack = Attack(entry.spell)
            account.avoid[attack] = not account.avoid[attack] or nil
            Print(attack .. (account.avoid[attack] and " now counts as avoidable, in every fight." or " no longer counts as avoidable."))
            Refresh()
        end,
        tip = function(row)
            GameTooltip:SetText(row.spell)
            local function Line(label, value) GameTooltip:AddDoubleLine(label, value, 1, 1, 1, 1, 1, 1) end
            local entry = row.entry
            if entry then
                Line("Hits", entry.hits)
                Line("Average", Full(entry.total / entry.hits))
                Line("Largest", Full(entry.most))
                Line("Critical", string.format("%.0f%%", entry.crits / entry.hits * 100))
                if entry.over > 0 then
                    GameTooltip:AddDoubleLine("Overhealing", string.format("%.0f%%", entry.over / (entry.over + entry.total) * 100), 1, 0.5, 0.4, 1, 0.5, 0.4)
                end
            elseif row.recap and row.recap.health then
                Line("Health", string.format("about %.0f%%", row.recap.health * 100))
            elseif row.effect then
                Line("Times applied or renewed", row.effect.count)
                GameTooltip:AddLine(row.effect.buff and "On you or your group" or "On enemies", 0.6, 0.6, 0.6)
            elseif row.how then
                GameTooltip:AddLine((row.how == "DODGE" or row.how == "PARRY") and "Expertise lowers this. Attacks from behind cannot be parried." or "Hit rating lowers this.", 0.6, 0.6, 0.6, true)
            elseif row.best then
                Line("Total", Full(row.best.total))
                Line("Length", Clock(row.best.length))
                Line("When", date("%d %b %Y", row.best.stamp))
            end
        end })
    window.hint = UI.Text(window, "GameFontDisableSmall", 212, -482, 610)
    window:SetScript("OnShow", function() DrawWindow() end)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local function Reset()
    fight, lastSet, shownSet, shownName, picked = nil, nil, nil, nil, nil
    db.instance, db.world, db.fights = nil, nil, {}
    EnterPlace()
    Refresh()
end

-- Asks in the middle of the screen, once for the button and once for a new group.
function AskToClear(why)
    StaticPopupDialogs["FIGHTMETER_CLEAR"] = StaticPopupDialogs["FIGHTMETER_CLEAR"]
        or { button1 = YES, button2 = NO, OnAccept = Reset, timeout = 0, whileDead = 1, hideOnEscape = 1 }
    StaticPopupDialogs["FIGHTMETER_CLEAR"].text = (why or "") .. "Clear all of FightMeter's numbers?"
    StaticPopup_Show("FIGHTMETER_CLEAR")
end

local function CheckGroup()
    local grouped = GetNumRaidMembers() > 0 or GetNumPartyMembers() > 0
    if grouped and not db.grouped and db.askGroup and (db.instance or db.world) then AskToClear("You are in a new group. ") end
    db.grouped = grouped
end

local SWITCHES = { recount = "recount", outside = "outside", dungeons = "dungeons", pvp = "pvp", bossonly = "bossOnly", askgroup = "askGroup" }
local DEFAULTS = { recount = true, outside = true, dungeons = true, pvp = true, bossOnly = false, askGroup = false, shown = true, locked = false, kind = "damage", view = "fight", rows = 6, width = 260, scale = 100, lines = 5, channel = "GROUP", meterX = 420, meterY = -160 }
local CHANNELS = { "GROUP", "PARTY", "GUILD", "SAY" }
local CHANNEL_NAMES = { GROUP = "party or raid", PARTY = "party", GUILD = "guild", SAY = "say" }

local function CreatePage()
    local page = UI.Options(ADDON, "Damage and healing for each fight and instance.", "/meter", db, {
        { "Show the small meter", "shown", "show" }, { "Lock the small meter in place", "locked", "lock" },
        { "Count time like Recount, so that DPS is the same", "recount", "recount" }, { "Count outside of dungeons", "outside", "outside" }, { "Count in dungeons and raids", "dungeons", "dungeons" },
        { "Count in battlegrounds and arenas", "pvp", "pvp" }, { "Keep only boss fights in the list", "bossOnly", "bossonly" },
        { "Ask to clear the numbers when you join a group", "askGroup", "askgroup" } })
    function OpenOptions()
        InterfaceOptionsFrame_OpenToCategory(page)
        InterfaceOptionsFrame_OpenToCategory(page)      -- the first time, the game only opens the window
    end
    page.AddButton("Open the graph", 130, 16, -66, function()
        HideUIPanel(InterfaceOptionsFrame)
        HideUIPanel(GameMenuFrame)
        OpenWindow(MeterSet())
    end)
    page.AddButton("Clear all numbers", 130, 152, -66, function() if UI.Confirm("clear all numbers") then Reset() end end)
    local function Slider(name, text, x, y, range, key)
        UI.Slider(page, "FightMeter" .. name, text, x, y, range, function() return db[key] end, function(value)
            db[key] = value
            LayoutMeter()
        end)
    end
    Slider("Rows", "Players shown", 20, -334, ROWS, "rows")
    Slider("Width", "Width", 210, -334, WIDTHS, "width")
    Slider("Scale", "Size, percent", 20, -380, { 60, 180 }, "scale")
    Slider("Lines", "Lines in a report", 210, -380, { 3, 15 }, "lines")
    local channel = UI.Drop(page.AddButton("", 180, 16, -420), function()
        local texts, current = {}, nil
        for i, name in ipairs(CHANNELS) do
            texts[i] = "Report to: " .. CHANNEL_NAMES[name]
            if name == db.channel then current = i end
        end
        return texts, current, function(number)
            db.channel = CHANNELS[number]
            page.Sync()
        end
    end)
    page.syncs[#page.syncs + 1] = function() channel:SetText("Report to: " .. CHANNEL_NAMES[db.channel]) end
    page.default = function()
        for key, value in pairs(DEFAULTS) do db[key] = value end
        LayoutMeter()
        page.Sync()
    end
end

local sinceWatch, sinceDraw = 0, 0
core:Hide()
core:SetScript("OnUpdate", function(_, elapsed)
    sinceWatch, sinceDraw = sinceWatch + elapsed, sinceDraw + elapsed
    if fight and sinceWatch >= 0.5 then
        sinceWatch = 0
        Watch()
        if not fight then Refresh() end
    end
    if fight and sinceDraw >= 0.5 then
        sinceDraw = 0
        Refresh()
    end
end)

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, ...)
    if event == "COMBAT_LOG_EVENT_UNFILTERED" then
        OnLog(...)
    elseif event == "ADDON_LOADED" then
        if ... ~= ADDON then return end
        if type(FightMeterDB) ~= "table" then FightMeterDB = {} end
        db = FightMeterDB
        -- It was easy to switch off without noticing, so version 1.6 switches it on once more.
        if not db.timeShown then db.recount, db.timeShown = true, true end
        for key, value in pairs(DEFAULTS) do if db[key] == nil then db[key] = value end end
        db.fights = db.fights or {}
        if type(FightMeterAccountDB) ~= "table" then FightMeterAccountDB = {} end
        account = FightMeterAccountDB
        account.avoid, account.bests = account.avoid or {}, account.bests or {}
        local sets = { db.instance or {}, db.world or {} }
        for _, set in ipairs(db.fights) do sets[#sets + 1] = set end
        for _, set in ipairs(sets) do
            set.deaths, set.through = set.deaths or {}, set.through or {}
            for _, death in ipairs(set.deaths) do death.log = death.log or {} end
            for _, player in pairs(set.players or {}) do Fill(player) end
        end
    elseif event == "PLAYER_LOGIN" then
        EnterPlace()
        ReadRoster()
        for _, id in ipairs(SHIELDS) do
            local name = GetSpellInfo(id)
            if name then shieldNames[name], shieldNames[id] = true, name end
        end
        CreatePage()        -- before the window, because /meter opens the small meter instead
        CreateMeter()
        CreateWindow()
        LayoutMeter()
        core:Show()
        for _, name in ipairs({ "COMBAT_LOG_EVENT_UNFILTERED", "PLAYER_ENTERING_WORLD", "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE", "UNIT_PET", "CHAT_MSG_SYSTEM", "PLAYER_LOGOUT" }) do
            core:RegisterEvent(name)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        if fight then EndFight() end
        EnterPlace()
        ReadRoster()
        Refresh()
    elseif event == "PLAYER_LOGOUT" then
        if fight then EndFight() end        -- so that a reload in the middle keeps it
    elseif event == "CHAT_MSG_SYSTEM" then
        -- "Utgarde Keep has been reset.": the next visit is a new run.
        if db.instance and here == "world" and ... == string.format(INSTANCE_RESET_SUCCESS, db.instance.name) then db.instance.key = nil end
    else
        ReadRoster()
        if event ~= "UNIT_PET" then CheckGroup() end
    end
end)

SLASH_FIGHTMETER1 = "/meter"
SLASH_FIGHTMETER2 = "/fightmeter"
SlashCmdList["FIGHTMETER"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "" or msg == "show" then
        if db.shown then
            CloseMeter()
        else
            db.shown = true
            LayoutMeter()
        end
    elseif msg == "graph" then
        if window:IsShown() then window:Hide() else OpenWindow(MeterSet()) end
    elseif msg == "report" then
        Report(MeterSet(), db.kind)
    elseif TITLES[msg] then
        db.kind, db.both = msg, false
        Refresh()
    elseif msg == "both" then
        db.kind, db.both = "damage", true
        OpenWindow(MeterSet())
    elseif msg == "fight" or msg == "instance" then
        db.view, picked = msg, nil
        Refresh()
    elseif SWITCHES[msg] then
        local key = SWITCHES[msg]
        db[key] = not db[key]
        EnterPlace()
        if key == "recount" then
            Print(db.recount and "DPS is over each player's own active time, like Recount." or "DPS is over the length of the fight, the same for everyone. Recount shows other numbers.")
        else
            Print(msg .. (db[key] and " on." or " off."))
        end
        Refresh()
    elseif msg == "lock" then
        db.locked = not db.locked
        LayoutMeter()
        Print(db.locked and "locked." or "unlocked. Drag it anywhere.")
    elseif msg == "reset" then
        if UI.Confirm("clear all numbers", true) then
            Reset()
            Print("cleared.")
        end
    elseif msg == "center" then
        db.meterX, db.meterY = 0, 0
        LayoutMeter()
        window.Center()
    else
        Print("/meter  (show or hide) | graph | report | damage | healing | taken | both | fight | instance | lock | center | reset")
        Print("/meter healed | avoidable | deaths | activity | interrupts | uptime | misses | bests")
        Print("/meter dps | friendly | absorbs | overheal | dots | hots | dispels | dispelled | ress | ccbreak | mana | energy | rage | runic")
        Print("/meter recount | outside | dungeons | pvp | bossonly | askgroup")
    end
end
