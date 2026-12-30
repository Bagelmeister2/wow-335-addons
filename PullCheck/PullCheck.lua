-- PullCheck: is your group ready for the boss? For 3.3.5a.
--
-- Looks for missing buffs, food, flasks, low durability, and players who are
-- dead, away or far behind. Durability of others needs PullCheck on their side.

local ADDON, UI = ...
local WIDTH, HEIGHT = 470, 330
local Color, Print = UI.Color, UI.Print
local RED, ORANGE = "ff6060", "ffb040"
local LOW_DURABILITY, LOW_HEALTH, LOW_MANA, SOON = 35, 0.85, 0.75, 120
local WELL_FED = 35272
local MANA = { PALADIN = true, HUNTER = true, PRIEST = true, SHAMAN = true, MAGE = true, WARLOCK = true, DRUID = true }
-- Buffs are only missed when someone in the group can cast them. { name, class, level, mana users only, spells }
local BUFFS = {
    { "Fortitude", "PRIEST", 1, false, { 1243, 21562 } }, { "Spirit", "PRIEST", 30, true, { 14752, 27681 } },
    { "Mark of the Wild", "DRUID", 1, false, { 1126, 21849 } }, { "Intellect", "MAGE", 1, true, { 1459, 23028, 61024, 61316 } },
    { "a blessing", "PALADIN", 4, false, { 20217, 25898, 19740, 25782, 19742, 25894, 20911, 25899 } },
}

local db
local window, list, summary, announceButton
local durability = {}           -- name -> percent, as told by other copies of PullCheck
local checkedBoss
local askedAt = 0
local answers                   -- of the last ready check: name -> "ready", "notready" or "waiting"
local checkEnds, checkedAt      -- when the running one is over, and when you pressed the button
local note, noteUntil           -- why there is no ready check
local names = {}                -- buff name in your language -> its row in BUFFS
local wellFed
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Looking at the group
---------------------------------------------------------------------------

local function Units()
    local units, raid = {}, GetNumRaidMembers()
    if raid > 0 then
        for i = 1, raid do units[i] = "raid" .. i end
    else
        units[1] = "player"
        for i = 1, GetNumPartyMembers() do units[i + 1] = "party" .. i end
    end
    return units
end

-- The lowest of your items, in percent.
local function MyDurability()
    local lowest
    for slot = 1, 18 do
        local now, most = GetInventoryItemDurability(slot)
        if now and most and most > 0 then lowest = math.min(lowest or 100, now / most * 100) end
    end
    return lowest and math.floor(lowest)
end

-- What each class in the group can cast: class -> highest level.
local function Casters(units)
    local found = {}
    for _, unit in ipairs(units) do
        local _, class = UnitClass(unit)
        if class and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then found[class] = math.max(found[class] or 0, UnitLevel(unit)) end
    end
    return found
end

local function ReadBuffs(unit)
    local seen, food, flask, battle, guardian = {}, false, false, false, false
    local soon = {}
    for i = 1, 40 do
        local name, _, _, _, _, _, ends, _, _, _, id = UnitBuff(unit, i)
        if not name then break end
        local left = ends and ends > 0 and ends - GetTime() or 9999
        if names[name] then
            seen[names[name]] = true
            if left < SOON then soon[#soon + 1] = names[name][1] end
        elseif name == wellFed then
            food = true
        end
        if id then
            flask, battle, guardian = flask or UI.flasks[id], battle or UI.battle[id], guardian or UI.guardian[id]
        end
    end
    return seen, food, flask or battle and guardian, battle or guardian, soon
end

-- Returns the serious problems, then the smaller ones.
local function Check(unit, casters)
    local bad, minor = {}, {}
    if not UnitIsConnected(unit) then return { "offline" }, minor end
    if UnitIsDeadOrGhost(unit) then return { "dead" }, minor end
    if not UnitIsUnit(unit, "player") and not UnitInRange(unit) then bad[1] = "far away" end
    local _, class = UnitClass(unit)
    if not UnitIsVisible(unit) then return bad, minor end     -- buffs cannot be seen from there
    if UnitHealth(unit) < UnitHealthMax(unit) * LOW_HEALTH then bad[#bad + 1] = string.format("health %d%%", UnitHealth(unit) / UnitHealthMax(unit) * 100) end
    if MANA[class] and UnitPowerType(unit) == 0 and UnitPower(unit) < UnitPowerMax(unit) * LOW_MANA then
        bad[#bad + 1] = string.format("mana %d%%", UnitPower(unit) / UnitPowerMax(unit) * 100)
    end
    local seen, food, flask, half, soon = ReadBuffs(unit)
    for _, buff in ipairs(BUFFS) do
        if (casters[buff[2]] or 0) >= buff[3] and not seen[buff] and (not buff[4] or MANA[class]) then bad[#bad + 1] = "no " .. buff[1] end
    end
    for _, name in ipairs(soon) do minor[#minor + 1] = name .. " ends soon" end
    if db.food and not food then minor[#minor + 1] = "no food" end
    if db.flask and not flask then minor[#minor + 1] = half and "only one elixir" or "no flask" end
    local percent = UnitIsUnit(unit, "player") and MyDurability() or durability[UnitName(unit)]
    if percent and percent < LOW_DURABILITY then bad[#bad + 1] = "gear at " .. percent .. "%" end
    return bad, minor
end

local function Scan()
    local units, entries, ready = Units(), {}, 0
    local casters = Casters(units)
    for i, unit in ipairs(units) do
        if UnitExists(unit) then
            local bad, minor = Check(unit, casters)
            local _, class = UnitClass(unit)
            entries[#entries + 1] = { name = UnitName(unit), class = class, bad = bad, minor = minor, order = i, answer = answers and answers[UnitName(unit)] }
            if #bad == 0 then ready = ready + 1 end
        end
    end
    table.sort(entries, function(a, b)          -- problems first
        if #a.bad ~= #b.bad then return #a.bad > #b.bad end
        if #a.minor ~= #b.minor then return #a.minor > #b.minor end
        return a.order < b.order
    end)
    return entries, ready
end

---------------------------------------------------------------------------
-- The game's ready check
---------------------------------------------------------------------------

-- Why you cannot start one, or nil. The game itself says nothing.
local function CannotAsk()
    if GetNumRaidMembers() > 0 then
        if not IsRaidLeader() and not IsRaidOfficer() then return "Only the raid leader and assistants can start a ready check." end
    elseif GetNumPartyMembers() > 0 then
        if not IsPartyLeader() then return "Only the party leader can start a ready check." end
    else
        return "A ready check needs a group. You are alone."
    end
end

local function ReadAnswers()
    if not checkEnds then return end
    for _, unit in ipairs(Units()) do
        local answer = GetReadyCheckStatus(unit)
        if answer and UnitName(unit) then answers[UnitName(unit)] = answer end
    end
end

-- seconds is how long the game waits for answers. Only the leader and assistants are told them.
local function StartAnswers(starter, seconds)
    checkedAt, note = nil, nil
    if CannotAsk() then return end
    answers, checkEnds = {}, GetTime() + (tonumber(seconds) or 30)
    for _, unit in ipairs(Units()) do
        local name = UnitName(unit)
        if name then answers[name] = name == starter and "ready" or "waiting" end
    end
    ReadAnswers()
end

local function EndAnswers()
    if not checkEnds then return end
    checkEnds = nil
    local no, silent = {}, {}
    for name, answer in pairs(answers) do
        if answer == "notready" then no[#no + 1] = name elseif answer == "waiting" then silent[#silent + 1] = name end
    end
    table.sort(no)
    table.sort(silent)
    if #no + #silent == 0 then
        Print("ready check: everyone is ready.")
    else
        Print("ready check: " .. (#no > 0 and "not ready: " .. table.concat(no, ", ") .. ". " or "") .. (#silent > 0 and "No answer: " .. table.concat(silent, ", ") .. "." or ""))
    end
end

local function Summary(entries, ready)
    if note and GetTime() < noteUntil then return Color(ORANGE, note) end
    local text = ready == #entries and Color("40ff40", #entries == 1 and "You are ready" or "All " .. ready .. " are ready") or Color(RED, ready .. " of " .. #entries .. " ready")
    if checkEnds then
        local yes, all = 0, 0
        for _, answer in pairs(answers) do yes, all = yes + (answer == "ready" and 1 or 0), all + 1 end
        text = text .. Color("ffd100", string.format("     Ready check: %d of %d answered yes, %d s", yes, all, math.max(0, checkEnds - GetTime())))
    end
    return text
end

local ANSWERS = { ready = Color("40ff40", "ready"), notready = Color(RED, "not ready"), waiting = Color("9d9d9d", "waiting") }

local function Refresh()
    ReadAnswers()
    if checkEnds and GetTime() > checkEnds + 2 then EndAnswers() end       -- in case the game does not say that it is over
    if checkedAt and GetTime() > checkedAt + 3 then
        checkedAt, note, noteUntil = nil, "The server did not start the ready check.", GetTime() + 6
        Print("the server did not start the ready check. Some servers turn it off in battlegrounds.")
    end
    local entries, ready = Scan()
    list.Set(entries, true)
    summary:SetText(Summary(entries, ready))
    UI.SetShown(announceButton, #entries > 1)
end

-- Asks other copies of PullCheck for their durability, at most every 10 seconds.
local function AskOthers()
    local channel = GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY"
    if channel and GetTime() - askedAt > 10 then
        askedAt = GetTime()
        SendAddonMessage(ADDON, "?", channel)
    end
end

local function Open()
    AskOthers()
    window:Show()
    Refresh()
end

local function AskReady()
    local why = CannotAsk()
    if why then
        note, noteUntil = why, GetTime() + 6
        Print(why)
    else
        checkedAt = GetTime()
        DoReadyCheck()
    end
    Refresh()
end

local function Announce()
    local channel = GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY"
    if not channel then return end
    local entries, lines = Scan(), {}
    for _, entry in ipairs(entries) do
        if #entry.bad > 0 then lines[#lines + 1] = entry.name .. ": " .. table.concat(entry.bad, ", ") end
    end
    if #lines == 0 then
        SendChatMessage("PullCheck: everyone is ready.", channel)
        return
    end
    for i = 1, math.min(#lines, 5) do SendChatMessage("PullCheck: " .. string.sub(lines[i], 1, 200), channel) end
    if #lines > 5 then SendChatMessage("PullCheck: and " .. #lines - 5 .. " more.", channel) end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    list = UI.List(window, { left = 12, top = -54, width = WIDTH - 24, rows = 10, height = 22, rightWidth = 70, aged = true,
        draw = function(row, entry)
            local color = RAID_CLASS_COLORS[entry.class] or { r = 1, g = 1, b = 1 }
            local text = string.format("|cff%02x%02x%02x%s|r   ", color.r * 255, color.g * 255, color.b * 255, entry.name)
            if #entry.bad > 0 then text = text .. Color(RED, table.concat(entry.bad, ", ")) end
            if #entry.minor > 0 then text = text .. (#entry.bad > 0 and ", " or "") .. Color(ORANGE, table.concat(entry.minor, ", ")) end
            if #entry.bad + #entry.minor == 0 then text = text .. Color("40ff40", "ready") end
            row.name:SetText(text)
            row.right:SetText(ANSWERS[entry.answer == "waiting" and not checkEnds and "silent" or entry.answer] or entry.answer and Color(ORANGE, "no answer") or "")
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name)
            for _, text in ipairs(entry.bad) do GameTooltip:AddLine(text, 1, 0.38, 0.38) end
            for _, text in ipairs(entry.minor) do GameTooltip:AddLine(text, 1, 0.69, 0.25) end
        end })
    summary = UI.Text(window, "GameFontNormal", 14, -32, WIDTH - 60)
    UI.PutButton(window, "Ready check", 12, -290, 110, AskReady, 22)
    announceButton = UI.PutButton(window, "Tell the group", 128, -290, 110, Announce, 22)
    local since = 0
    window:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since >= 1 then
            since = 0
            Refresh()
        end
    end)
end

local function IsBoss()
    return UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDead("target") and not UnitIsPlayer("target")
        and (UnitClassification("target") == "worldboss" or UnitLevel("target") == -1)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg, message, _, sender)
    if event == "ADDON_LOADED" then
        if arg ~= ADDON then return end
        if type(PullCheckDB) ~= "table" then PullCheckDB = {} end
        db = PullCheckDB
        for key, value in pairs({ auto = true, boss = true, food = true, flask = false }) do
            if db[key] == nil then db[key] = value end
        end
    elseif event == "PLAYER_LOGIN" then
        for _, buff in ipairs(BUFFS) do
            for _, id in ipairs(buff[5]) do names[GetSpellInfo(id) or ""] = buff end
        end
        wellFed = GetSpellInfo(WELL_FED)
        CreateWindow()
        UI.Options(ADDON, "Is your group ready for the boss?", "/pullcheck", db, {
            { "Open on a ready check", "auto", "auto" }, { "Open when I target a boss", "boss", "boss" },
            { "Look for food buffs", "food", "food" }, { "Look for flasks and elixirs", "flask", "flask" } })
        for _, name in ipairs({ "READY_CHECK", "READY_CHECK_CONFIRM", "READY_CHECK_FINISHED", "PLAYER_TARGET_CHANGED", "PLAYER_REGEN_DISABLED", "CHAT_MSG_ADDON" }) do core:RegisterEvent(name) end
    elseif event == "READY_CHECK" then
        StartAnswers(arg, message)
        if db.auto then Open() elseif window:IsShown() then Refresh() end
    elseif event == "READY_CHECK_CONFIRM" then
        if window:IsShown() then Refresh() else ReadAnswers() end
    elseif event == "READY_CHECK_FINISHED" then
        ReadAnswers()
        EndAnswers()
        if window:IsShown() then Refresh() end
    elseif event == "PLAYER_REGEN_DISABLED" then
        answers, checkEnds, checkedAt = nil, nil, nil
        window:Hide()
    elseif event == "PLAYER_TARGET_CHANGED" then
        if db.boss and IsBoss() and not UnitAffectingCombat("player") and checkedBoss ~= UnitGUID("target") then
            checkedBoss = UnitGUID("target")
            Open()
        end
    elseif event == "CHAT_MSG_ADDON" and arg == ADDON and sender ~= UnitName("player") then
        if message == "?" then
            local percent = MyDurability()
            if percent then SendAddonMessage(ADDON, tostring(percent), GetNumRaidMembers() > 0 and "RAID" or "PARTY") end
        else
            durability[sender] = tonumber(message)
        end
    end
end)

SLASH_PULLCHECK1 = "/pullcheck"
SLASH_PULLCHECK2 = "/pch"
SlashCmdList["PULLCHECK"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "auto" or msg == "boss" or msg == "food" or msg == "flask" then
        db[msg] = not db[msg]
        Print(msg .. " " .. (db[msg] and "on." or "off."))
    elseif msg == "center" then
        window.Center()
    elseif msg == "ready" then
        Open()
        AskReady()
    elseif msg == "tell" then
        Announce()
    elseif window:IsShown() then
        window:Hide()
    else
        Open()
    end
end
