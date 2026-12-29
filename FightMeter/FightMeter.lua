-- FightMeter: damage, healing and damage taken, per fight and per instance, for 3.3.5a.
--
-- Per second always means over the whole length of the fight, the same for
-- everyone, so the rates add up to the group's rate.

local ADDON, UI = ...
local Color, Print = UI.Color, UI.Print
local KINDS = { "damage", "healing", "taken" }
local TITLES = { damage = "Damage", healing = "Healing", taken = "Damage taken" }
local MAX_FIGHTS, MAX_BARS = 20, 60
local WIDE_BARS = 30           -- fewer bars show the shape of a fight, more show single hits
local QUIET = 3                 -- seconds without combat that end a fight
local STEPS = { 1, 2, 3, 5, 10, 15, 20, 30, 60, 120, 300 }      -- seconds one bar of the graph can cover
local TOP = 5                   -- players or spells with their own color, the rest is gray
-- Colors that stay apart for color-blind players too.
local PALETTE = { { 0.90, 0.62, 0 }, { 0.34, 0.71, 0.91 }, { 0, 0.62, 0.45 }, { 0.94, 0.89, 0.26 }, { 0.80, 0.47, 0.65 }, { 0.55, 0.55, 0.55 } }
local DONE_COLOR, TAKEN_COLOR = { 0.34, 0.71, 0.91 }, { 0.84, 0.37, 0 }
local GROUP, PET = 7, 0x3000    -- combat log flags: mine, party or raid; pet or guardian
local REACTION_HOSTILE = 0x60   -- neutral or hostile

local db
local fight                     -- the one going on
local lastSet                   -- the newest fight, also after it has ended
local here                      -- key of the instance you are in, or "world"
local owners, classes = {}, {}  -- pet GUID -> owner's name, player's name -> class
local core = CreateFrame("Frame")
local meter, window
local Refresh

---------------------------------------------------------------------------
-- Recording. A set is a fight, or everything in an instance:
-- { name, length, players = { name = { class, deaths, damage = { total, spells } } } }
---------------------------------------------------------------------------

local function NewSet(name) return { name = name, length = 0, players = {}, stamp = time() } end

local function Player(set, name)
    local player = set.players[name]
    if not player then
        player = { class = classes[name], deaths = 0 }
        for _, kind in ipairs(KINDS) do player[kind] = { total = 0, over = 0, spells = {} } end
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

local function StartFight()
    fight = NewSet("Fight")
    fight.start, fight.last, fight.enemies, fight.deaths = GetTime(), GetTime(), {}, {}
    lastSet = fight
    -- Each fight belongs to the instance it is in, or to the outside world.
    local key = here == "world" and "world" or "instance"
    db[key] = db[key] or NewSet("Outside instances")
    db[key].bars = db[key].bars or {}
    fight.whole = key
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

local function EndFight()
    local set = fight
    fight = nil
    set.length = math.max(1, set.last - set.start)
    set.name, set.stamp = FightName(set), time()
    local whole = db[set.whole]
    whole.length, whole.stamp = whole.length + set.length, time()
    -- One line for the instance graph: what everyone did in this fight.
    local bar = { name = set.name, length = set.length, boss = set.boss and true, killed = set.killed, deaths = #set.deaths, players = {} }
    for name, player in pairs(set.players) do bar.players[name] = { damage = player.damage.total, healing = player.healing.total, taken = player.taken.total } end
    whole.bars[#whole.bars + 1] = bar
    if #whole.bars > MAX_BARS then table.remove(whole.bars, 1) end
    set.enemies, set.whole, set.start, set.last = nil, nil, nil, nil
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
    for _, unit in ipairs(Units()) do
        local name = UnitName(unit)
        if name then
            local _, class = UnitClass(unit)
            classes[name] = class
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

local function Record(kind, name, spell, amount, crit, over)
    if amount <= 0 and over <= 0 then return end
    Add(fight, kind, name, spell, amount, crit, over, math.floor(GetTime() - fight.start) + 1)
    Add(db[fight.whole], kind, name, spell, amount, crit, over)
end

local function Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, spell, amount, crit)
    local who, pet = Source(srcGUID, srcName, srcFlags)
    local victimInGroup = bit.band(dstFlags, GROUP) ~= 0
    if who and not victimInGroup then
        if not fight then
            if bit.band(dstFlags, REACTION_HOSTILE) == 0 then return end
            StartFight()
        end
        fight.last = GetTime()
        fight.enemies[dstName or "?"] = (fight.enemies[dstName or "?"] or 0) + amount
        Record("damage", who, pet and pet .. ": " .. spell or spell, amount, crit, 0)
    elseif victimInGroup and bit.band(dstFlags, PET) == 0 and dstName then
        if not fight then
            if who or not srcName or bit.band(srcFlags, REACTION_HOSTILE) == 0 then return end
            StartFight()
        end
        if not who then fight.last = GetTime() end
        Record("taken", dstName, (srcName and srcName .. ": " or "") .. spell, amount, crit, 0)
    end
end

local SPELLS = { SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true, RANGE_DAMAGE = true, DAMAGE_SHIELD = true, DAMAGE_SPLIT = true, SPELL_BUILDING_DAMAGE = true }

local function OnLog(_, what, srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, a, b, c, d, e, f, g, h, i, j)
    if what == "SWING_DAMAGE" then          -- amount, overkill, school, resisted, blocked, absorbed, critical
        Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, "Melee", a, g)
    elseif SPELLS[what] then                -- spell ID, name, school, then the same as above
        Damage(srcGUID, srcName, srcFlags, dstGUID, dstName, dstFlags, what == "SPELL_PERIODIC_DAMAGE" and b .. " (over time)" or b, d, j)
    elseif what == "ENVIRONMENTAL_DAMAGE" then      -- type, amount
        if fight and dstName and bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 then
            Record("taken", dstName, string.upper(string.sub(a, 1, 1)) .. string.lower(string.sub(a, 2)), b, false, 0)
        end
    elseif what == "SPELL_HEAL" or what == "SPELL_PERIODIC_HEAL" then      -- spell ID, name, school, amount, overhealing, absorbed, critical
        local who, pet = Source(srcGUID, srcName, srcFlags)
        if fight and who then
            local name = what == "SPELL_PERIODIC_HEAL" and b .. " (over time)" or b
            Record("healing", who, pet and pet .. ": " .. name or name, d - (e or 0), g, e or 0)
        end
    elseif what == "SPELL_SUMMON" then
        local who = Source(srcGUID, srcName, srcFlags)
        if who then owners[dstGUID] = who end
    elseif what == "UNIT_DIED" and fight then
        if dstName == fight.boss then fight.killed = true end
        if bit.band(dstFlags, GROUP) ~= 0 and bit.band(dstFlags, PET) == 0 and dstName then
            fight.deaths[#fight.deaths + 1] = { name = dstName, at = GetTime() - fight.start }
            for _, set in ipairs({ fight, db[fight.whole] }) do
                local player = Player(set, dstName)
                player.deaths = player.deaths + 1
            end
        end
    end
end

-- Names the fight after a boss that someone has targeted, and ends it once nobody is fighting.
local function Watch()
    local busy = false
    for _, unit in ipairs(Units()) do
        busy = busy or UnitAffectingCombat(unit)
        local target = unit .. "target"
        if not fight.boss and UnitExists(target) and not UnitIsPlayer(target) and UnitCanAttack("player", target)
            and (UnitClassification(target) == "worldboss" or UnitLevel(target) == -1) then
            fight.boss = UnitName(target)
        end
    end
    fight.length = math.max(1, fight.last - fight.start)
    if not busy and GetTime() - fight.last > QUIET then EndFight() end
end

local function EnterPlace()
    local _, kind = IsInInstance()
    if kind ~= "party" and kind ~= "raid" then
        here = "world"
        return
    end
    local name, _, difficulty = GetInstanceInfo()
    here = name .. " " .. (difficulty or 1)
    if not db.instance or db.instance.key ~= here then
        db.instance = NewSet(name)
        db.instance.key, db.instance.bars = here, {}
    end
end

---------------------------------------------------------------------------
-- Reading the numbers
---------------------------------------------------------------------------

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
        entry.share, entry.rate = sum > 0 and entry.total / sum or 0, entry.total / Length(set)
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

local function PlayerTip(set, kind, name, count)
    GameTooltip:SetText(name .. ": " .. string.lower(TITLES[kind]))
    local list = Spells(set, kind, name)
    for i = 1, math.min(count or 10, #list) do
        local entry = list[i].entry
        GameTooltip:AddDoubleLine(i .. ". " .. list[i].spell .. (entry.crits > 0 and Color("9d9d9d", string.format("  %d%% crit", entry.crits / entry.hits * 100)) or ""),
            string.format("%s  %.0f%%", Short(list[i].total), list[i].share * 100), 1, 1, 1, 1, 0.82, 0)
    end
    if #list > (count or 10) then GameTooltip:AddLine("and " .. #list - (count or 10) .. " more", 0.6, 0.6, 0.6) end
    local player = set.players[name]
    if kind == "healing" and player and player.healing.over > 0 then
        GameTooltip:AddDoubleLine("Overhealing", string.format("%s  %.0f%%", Short(player.healing.over),
            player.healing.over / (player.healing.over + player.healing.total) * 100), 1, 0.5, 0.4, 1, 0.5, 0.4)
    end
    if player and player.deaths > 0 then GameTooltip:AddLine(player.deaths == 1 and "Died once" or "Died " .. player.deaths .. " times", 1, 0.4, 0.4) end
end

---------------------------------------------------------------------------
-- Reporting
---------------------------------------------------------------------------

local function Send(lines)
    local channel = db.channel
    if channel == "GROUP" then
        channel = GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY" or nil
    elseif channel == "PARTY" and GetNumPartyMembers() == 0 or channel == "GUILD" and not IsInGuild() then
        channel = nil
    end
    for _, line in ipairs(lines) do
        if channel then SendChatMessage(string.sub(line, 1, 250), channel) else Print(line) end
    end
end

local function Report(set, kind)
    local list, sum = Ranking(set, kind)
    if sum == 0 then
        Print("nothing to report yet.")
        return
    end
    local lines = { string.format("%s: %s (%s), %s, %d per second", TITLES[kind], SetTitle(set), Clock(Length(set)), Short(sum), sum / Length(set)) }
    for i = 1, math.min(db.lines, #list) do
        lines[#lines + 1] = string.format("%d. %s  %s  (%d per second, %.0f%%)", i, list[i].name, Short(list[i].total), list[i].rate, list[i].share * 100)
    end
    Send(lines)
end

local function ReportPlayer(set, kind, name)
    local list = Spells(set, kind, name)
    if #list == 0 then return end
    local lines = { string.format("%s's %s: %s (%s)", name, string.lower(TITLES[kind]), SetTitle(set), Clock(Length(set))) }
    for i = 1, math.min(db.lines, #list) do
        lines[#lines + 1] = string.format("%d. %s  %s  (%.0f%%)", i, list[i].spell, Short(list[i].total), list[i].share * 100)
    end
    Send(lines)
end

---------------------------------------------------------------------------
-- The small meter
---------------------------------------------------------------------------

local function MeterSet()
    if db.view == "instance" then return Overall() end
    return lastSet or db.fights[1]
end

local function DrawMeter()
    if not meter:IsShown() then return end
    local set = MeterSet()
    local list, sum = Ranking(set, db.kind)
    meter.title:SetText(set and SetTitle(set) .. Color("9d9d9d", "  " .. Clock(Length(set))) or "No fight yet")
    meter.total:SetText(sum > 0 and Short(sum / Length(set)) .. "/s" or "")
    meter.kind.label:SetText(TITLES[db.kind])
    meter.view.label:SetText(db.view == "instance" and "Instance" or "Fight")
    if meter.offset >= #list then meter.offset = 0 end
    for i, row in ipairs(meter.rows) do
        local entry = i <= db.rows and list[meter.offset + i]
        row.who = entry and entry.name
        UI.SetShown(row, entry)
        if entry then
            local r, g, b = ClassColor(entry.class)
            row:SetStatusBarColor(r * 0.75, g * 0.75, b * 0.75)
            row:SetMinMaxValues(0, math.max(1, list[1].total))
            row:SetValue(entry.total)
            row.name:SetText(meter.offset + i .. ". " .. entry.name)
            row.amount:SetText(string.format("%s  (%s, %.0f%%)", Short(entry.total), Short(entry.rate), entry.share * 100))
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
    local wide = (db.width - 12) / 4
    for i, button in ipairs({ meter.kind, meter.view, meter.report, meter.graph }) do
        button:SetWidth(wide - 2)
        button:ClearAllPoints()
        button:SetPoint("BOTTOMLEFT", 6 + (i - 1) * wide, 6)
    end
    UI.SetShown(meter, db.shown)
    DrawMeter()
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
    meter.title:SetPoint("RIGHT", meter, "RIGHT", -58, 0)
    meter.title:SetHeight(12)
    meter.total = UI.Label(meter, nil, "RIGHT")
    meter.total:SetPoint("TOPRIGHT", -9, -7)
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
        row:SetScript("OnMouseUp", function(self)
            if not self.who then return end
            if IsShiftKeyDown() then ReportPlayer(MeterSet(), db.kind, self.who) else OpenWindow(MeterSet(), self.who) end
        end)
        row:SetScript("OnEnter", function(self)
            local set = MeterSet()
            if not self.who or not set then return end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            PlayerTip(set, db.kind, self.who)
            GameTooltip:AddLine("Click for the graph, Shift-click to report", 0.6, 0.6, 0.6)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        meter.rows[i] = row
    end
    local function Button(onClick) return UI.Button(meter, 50, 18, "", onClick) end
    meter.kind = Button(function(_, mouse)
        local now = 1
        for i, kind in ipairs(KINDS) do if kind == db.kind then now = i end end
        db.both = false
        db.kind = KINDS[(now - 1 + (mouse == "RightButton" and 2 or 1)) % 3 + 1]
        Refresh()
    end)
    meter.view = Button(function()
        db.view = db.view == "instance" and "fight" or "instance"
        Refresh()
    end)
    meter.report = Button(function() Report(MeterSet(), db.kind) end)
    meter.report.label:SetText("Report")
    meter.graph = Button(function()
        if window:IsShown() then window:Hide() else OpenWindow(MeterSet()) end
    end)
    meter.graph.label:SetText("Graph")
end

---------------------------------------------------------------------------
-- The graph
---------------------------------------------------------------------------

local GRAPH = { left = 252, top = -64, width = 574, height = 150 }
local shownSet, shownName       -- what the window shows; no name means everyone
local fightList, playerList, spellList, graph, kindButtons, viewButton, barsButton, bothButton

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
    local bars, totals = {}, {}
    for i, source in ipairs(set.bars or {}) do
        local bar = { name = source.name, boss = source.boss, killed = source.killed, parts = {}, total = 0, seconds = source.length, deaths = {}, count = source.deaths }
        for name, player in pairs(source.players) do
            if not who or name == who then
                bar.parts[name], bar.total = player[kind], bar.total + player[kind]
                totals[name] = (totals[name] or 0) + player[kind]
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
    local bars, _, step = Bars(shownSet, "damage", shownName)
    local taken, most = Bars(shownSet, "taken", shownName), 0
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
    DrawLabels(bars, wide, whole, step, { "Damage done", "Damage taken" }, (shownName or "Everyone") .. ", damage done and taken")
end

local function DrawGraph()
    if db.both then
        DrawBoth()
        return
    end
    graph.low:SetText("")
    local whole = shownSet.bars ~= nil
    local bars, totals, step = (whole and InstanceBars or FightBars)(shownSet, db.kind, shownName)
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
    for rank = 1, math.min(TOP, #names) do keys[rank] = names[rank] end
    if #names > TOP then keys[TOP + 1] = "Others" end
    DrawLabels(bars, wide, whole, step, keys, (shownName and shownName .. (whole and "" or ", by spell") or "Everyone") .. ", " .. string.lower(TITLES[db.kind]))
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
        GameTooltip:AddDoubleLine(names[i], string.format("%s  %.0f%%", Short(bar.parts[names[i]]), bar.parts[names[i]] / bar.total * 100), color[1], color[2], color[3], 1, 1, 1)
    end
end

local function BarTip(bar)
    GameTooltip:SetText(bar.name and bar.name .. (bar.killed and " (killed)" or "") or Clock(bar.from) .. " to " .. Clock(bar.to))
    local function Total(title, total, color)
        GameTooltip:AddDoubleLine(title, Short(total) .. "  (" .. Short(total / math.max(1, bar.seconds)) .. "/s)", color[1], color[2], color[3], color[1], color[2], color[3])
    end
    if db.both and bar.taken then
        Total("Damage done", bar.total, DONE_COLOR)
        PartsTip(bar, 4, { 1, 1, 1 })
        Total("Damage taken", bar.taken.total, TAKEN_COLOR)
        PartsTip(bar.taken, 4, { 1, 1, 1 })
    else
        Total(TITLES[db.kind], bar.total, { 1, 0.82, 0 })
        PartsTip(bar, 8)
    end
    if bar.name then GameTooltip:AddLine("Lasted " .. Clock(bar.seconds), 0.6, 0.6, 0.6) end
    for _, name in ipairs(bar.deaths) do GameTooltip:AddLine(name .. " died", 1, 0.4, 0.4) end
    if (bar.count or 0) > 0 then GameTooltip:AddLine(bar.count .. (bar.count == 1 and " death" or " deaths"), 1, 0.4, 0.4) end
end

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
    if shownName and not shownSet.players[shownName] then shownName = nil end
    for kind, button in pairs(kindButtons) do UI.Mark(button, kind == db.kind and not db.both) end
    UI.Mark(bothButton, db.both)
    fightList.Set(sets, true)
    playerList.Set((Ranking(shownSet, db.kind)), keep)
    local name = shownName or playerList.entries[1] and playerList.entries[1].name
    spellList.Set(name and Spells(shownSet, db.kind, name) or {}, keep)
    window.spells:SetText(name and name .. "'s spells" or "Spells")
    if db.kind == "taken" and name then window.spells:SetText("What hit " .. name) end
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
    for i, kind in ipairs(KINDS) do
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
    fightList = UI.List(window, { left = 12, top = -56, width = 184, rows = 25, height = 17, rightWidth = 42,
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

    UI.Text(window, "GameFontNormalSmall", 212, -280):SetText("Players")
    playerList = UI.List(window, { left = 212, top = -298, width = 256, rows = 10, height = 17, rightWidth = 128,
        selected = function(entry) return entry.name == shownName end,
        draw = function(row, entry)
            row.name:SetText(entry.name)
            row.name:SetTextColor(ClassColor(entry.class))
            row.right:SetText(string.format("%s  (%s, %.0f%%)", Short(entry.total), Short(entry.rate), entry.share * 100))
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
            row.name:SetText(entry.spell)
            row.right:SetText(string.format("%s  %.0f%%", Short(entry.total), entry.share * 100))
        end,
        tip = function(row)
            local entry = row.entry
            GameTooltip:SetText(row.spell)
            GameTooltip:AddDoubleLine("Hits", entry.hits, 1, 1, 1, 1, 1, 1)
            GameTooltip:AddDoubleLine("Average", Short(entry.total / entry.hits), 1, 1, 1, 1, 1, 1)
            GameTooltip:AddDoubleLine("Largest", Short(entry.most), 1, 1, 1, 1, 1, 1)
            GameTooltip:AddDoubleLine("Critical", string.format("%.0f%%", entry.crits / entry.hits * 100), 1, 1, 1, 1, 1, 1)
            if entry.over > 0 then
                GameTooltip:AddDoubleLine("Overhealing", string.format("%.0f%%", entry.over / (entry.over + entry.total) * 100), 1, 0.5, 0.4, 1, 0.5, 0.4)
            end
        end })
    window:SetScript("OnShow", function() DrawWindow() end)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local function Reset()
    fight, lastSet, shownSet, shownName = nil, nil, nil, nil
    db.instance, db.world, db.fights = nil, nil, {}
    EnterPlace()
    Refresh()
end

local DEFAULTS = { shown = true, locked = false, kind = "damage", view = "fight", rows = 6, width = 260, scale = 100, lines = 5, channel = "GROUP", meterX = 420, meterY = -160 }
local CHANNELS = { "GROUP", "PARTY", "GUILD", "SAY" }
local CHANNEL_NAMES = { GROUP = "party or raid", PARTY = "party", GUILD = "guild", SAY = "say" }

local function CreatePage()
    local page = UI.Options(ADDON, "Damage and healing for each fight and instance.", "/meter", db, {
        { "Show the small meter", "shown", "show" }, { "Lock the small meter in place", "locked", "lock" } })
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
    Slider("Rows", "Players shown", 20, -178, { 3, 15 }, "rows")
    Slider("Width", "Width", 210, -178, { 220, 420 }, "width")
    Slider("Scale", "Size, percent", 20, -224, { 60, 180 }, "scale")
    Slider("Lines", "Lines in a report", 210, -224, { 3, 15 }, "lines")
    local channel = page.AddButton("", 180, 16, -264, function()
        for i, name in ipairs(CHANNELS) do
            if name == db.channel then
                db.channel = CHANNELS[i % #CHANNELS + 1]
                break
            end
        end
        page.Sync()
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
        for key, value in pairs(DEFAULTS) do if db[key] == nil then db[key] = value end end
        db.fights = db.fights or {}
    elseif event == "PLAYER_LOGIN" then
        EnterPlace()
        ReadRoster()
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
    end
end)

SLASH_FIGHTMETER1 = "/meter"
SLASH_FIGHTMETER2 = "/fightmeter"
SlashCmdList["FIGHTMETER"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "" or msg == "show" then
        db.shown = not db.shown
        LayoutMeter()
        if not db.shown then Print("hidden, but still counting. /meter shows it again.") end
    elseif msg == "graph" then
        if window:IsShown() then window:Hide() else OpenWindow(MeterSet()) end
    elseif msg == "report" then
        Report(MeterSet(), db.kind)
    elseif msg == "damage" or msg == "healing" or msg == "taken" then
        db.kind, db.both = msg, false
        Refresh()
    elseif msg == "both" then
        db.kind, db.both = "damage", true
        OpenWindow(MeterSet())
    elseif msg == "fight" or msg == "instance" then
        db.view = msg
        Refresh()
    elseif msg == "lock" then
        db.locked = not db.locked
        Print(db.locked and "locked." or "unlocked. Drag it anywhere.")
    elseif msg == "reset" then
        if UI.Confirm("clear all numbers") then
            Reset()
            Print("cleared.")
        end
    elseif msg == "center" then
        db.meterX, db.meterY = 0, 0
        LayoutMeter()
        window.Center()
    else
        Print("/meter  (show or hide) | graph | report | damage | healing | taken | both | fight | instance | lock | center | reset")
    end
end
