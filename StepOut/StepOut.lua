-- StepOut: warns you when you stand in something that hurts, for 3.3.5a.
--
-- The game tells addons what hit you, not where it lies. So the warning comes with the first hit,
-- and goes once the hits stop.

local ADDON, UI = ...
local Print = UI.Print
local GROUND = { LAVA = "Lava", SLIME = "Slime", FIRE = "Fire" }        -- burns without a spell
local ICONS = { LAVA = "Interface\\Icons\\Spell_Fire_Volcano", SLIME = "Interface\\Icons\\INV_Misc_Slime_01", FIRE = "Interface\\Icons\\Spell_Fire_Fire" }
local HITS = { SPELL_DAMAGE = true, SPELL_PERIODIC_DAMAGE = true, SPELL_MISSED = true, SPELL_PERIODIC_MISSED = true }
local STAYED = { ABSORB = true, RESIST = true, IMMUNE = true }          -- no damage, but you are still in it
local AGAIN = 1.8               -- seconds between two sounds while you stay in
local GUESS_HITS = 3            -- this many hits at the same pace look like something on the ground

local db
local frame, bar, mover, flash, page
local unlocked = false
local danger                    -- { name, icon, hits, total, last, start }
local paces, lastHit = {}, {}   -- by name: seconds between two hits, once known, and the time of the last one
local soundAt = 0
local lastName                  -- for /stepout ignore
local rhythm = {}               -- spell -> { last hit, pace, hits } for guessing
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- What counts
---------------------------------------------------------------------------

local function Has(list, name) return list[string.lower(name)] end

-- Something that hits again and again at the same pace, without being a debuff on you.
local function LooksLikeGround(name, periodic)
    local now, seen = GetTime(), rhythm[name]
    if not seen or now - seen.last > 4 then
        rhythm[name] = { last = now, hits = 1 }
        return false
    end
    local pace = now - seen.last
    if pace < 0.25 then return seen.hits >= GUESS_HITS end          -- two hits at once
    seen.hits = seen.pace and math.abs(pace - seen.pace) < 0.3 and seen.hits + 1 or 2
    seen.last, seen.pace = now, pace
    return seen.hits >= GUESS_HITS and not periodic and not UnitDebuff("player", name)
end

local function Counts(id, name, periodic)
    if Has(db.ignored, name) then return false end
    return UI.ground[id] or Has(db.added, name) or db.guess and LooksLikeGround(name, periodic)
end

---------------------------------------------------------------------------
-- The warning
---------------------------------------------------------------------------

local function Draw()
    bar.icon:SetTexture(danger.icon or UI.UNKNOWN_ICON)
    bar.name:SetText((danger.who and danger.who ~= danger.name and danger.who .. ": " or "") .. danger.name)
    bar.total:SetText(string.format("%d hit%s, %d damage", danger.hits, danger.hits == 1 and "" or "s", danger.total))
end

local function Stop()
    danger = nil
    flash:Hide()
    if not unlocked then frame:Hide() end
end

local function Hurt(name, icon, amount, who)
    local now = GetTime()
    local gap = now - (lastHit[name] or 0)
    -- Two of the same on top of each other hit more often, so a shorter pace is only taken over slowly.
    if gap > 0.25 and gap < 3.6 then paces[name] = math.max(gap, (paces[name] or 0) * 0.8) end
    lastHit[name] = now
    if danger and danger.name == name then
        danger.hits, danger.total, danger.last = danger.hits + 1, danger.total + amount, now
    else
        danger = { name = name, icon = icon, hits = 1, total = amount, last = now, start = now }
    end
    danger.who = who
    lastName = name
    if db.sound and now >= soundAt then
        PlaySound("AlarmClockWarning3")
        soundAt = now + AGAIN
    end
    Draw()
    frame:Show()
    UI.SetShown(flash, db.flash)
end

-- The next hit should have come by now, so you are out.
local function OnUpdate()
    if not danger then return end
    local now = GetTime()
    if now - danger.last > (paces[danger.name] or 1.5) + 0.6 then
        Stop()
        return
    end
    local pulse = 0.5 + 0.5 * math.cos((now - danger.start) * 9)
    bar.title:SetTextColor(1, 0.15 + 0.6 * pulse, 0.1)
    flash:SetAlpha(0.35 + 0.35 * pulse)
end

local function OnCombatLog(_, what, source, who, _, target, _, _, ...)
    local me = UnitGUID("player")
    if target ~= me or UnitIsDeadOrGhost("player") then return end
    if what == "ENVIRONMENTAL_DAMAGE" then
        local kind, amount = ...
        if db.lava and GROUND[kind] then Hurt(GROUND[kind], ICONS[kind], amount) end
    elseif HITS[what] and source ~= me then
        local id, name, _, amount = ...
        local missed = string.find(what, "MISSED", 1, true)
        if missed and not STAYED[amount] then return end
        if name and Counts(id, name, string.find(what, "PERIODIC", 1, true)) then
            Hurt(name, select(3, GetSpellInfo(id)), missed and 0 or amount, who)
        end
    end
end

local function Apply()
    frame:SetScale(db.scale / 100)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    UI.SetShown(mover, unlocked)
    if unlocked then frame:Show() elseif not danger then frame:Hide() end
end

local function CreateWarning()
    frame = CreateFrame("Frame", "StepOutFrame", UIParent)
    frame:SetWidth(310)
    frame:SetHeight(64)
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:SetBackdrop(UI.INSET)
    frame:SetBackdropColor(0.16, 0.02, 0.01, 0.92)
    frame:SetBackdropBorderColor(1, 0.25, 0.15)
    bar = {}
    bar.icon = frame:CreateTexture(nil, "ARTWORK")
    bar.icon:SetWidth(44)
    bar.icon:SetHeight(44)
    bar.icon:SetPoint("LEFT", 9, 0)
    bar.title = UI.Label(frame, "GameFontNormalLarge")
    bar.title:SetPoint("TOPLEFT", 62, -8)
    bar.title:SetText("STEP OUT!")
    bar.name = UI.Text(frame, "GameFontHighlight", 62, -28, 240)
    bar.total = UI.Text(frame, "GameFontHighlightSmall", 62, -44, 240)
    frame:Hide()

    -- The red edge of the screen, the one the game shows when your health is low
    flash = CreateFrame("Frame", "StepOutFlash", UIParent)
    flash:SetAllPoints(UIParent)
    flash:SetFrameStrata("BACKGROUND")
    local edge = flash:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints(flash)
    edge:SetTexture("Interface\\FullScreenTextures\\LowHealth")
    edge:SetBlendMode("ADD")
    flash:Hide()

    mover = CreateFrame("Frame", nil, frame)
    mover:SetAllPoints(frame)
    mover:SetFrameLevel(frame:GetFrameLevel() + 5)
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover:SetScript("OnDragStart", function() frame:StartMoving() end)
    mover:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local fx, fy = frame:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local scale = frame:GetScale()
        db.x, db.y = fx - ux / scale, fy - uy / scale
        Apply()
    end)
    UI.Fill(mover, 0.3, 0.12, 0.08, 0.9)
    local text = UI.Label(mover, "GameFontNormalSmall", "CENTER")
    text:SetPoint("CENTER")
    text:SetText("StepOut: drag to move")
    mover:Hide()
    core:SetScript("OnUpdate", OnUpdate)
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local function Test()
    danger, soundAt = nil, 0
    paces["StepOut test"] = 3
    Hurt("StepOut test", "Interface\\Icons\\Spell_Shadow_AntiShadow", 1250)
    lastName = nil
end

local function CreatePage()
    page = UI.Options(ADDON, "Warns you when you stand in something that hurts.", "/stepout", db, {
        { "Sound", "sound", "sound" },
        { "Red edge around the screen", "flash", "flash" },
        { "Warn about lava, slime and fire, too", "lava", "lava" },
        { "Also guess: warn about unknown attacks that hit again and again at the same pace", "guess", "guess" } })
    page.AddButton("Test", 130, 16, -66, Test)
    local lock = page.AddButton("", 130, 152, -66, function()
        unlocked = not unlocked
        Apply()
        page.Sync()
    end)
    page.syncs[#page.syncs + 1] = function() lock:SetText(unlocked and "Lock the warning" or "Move the warning") end
    UI.Slider(page, "StepOutScale", "Size, percent", 20, -232, { 50, 200 }, function() return db.scale end, function(value)
        db.scale = value
        Apply()
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, first, ...)
    if event == "ADDON_LOADED" then
        if first ~= ADDON then return end
        if type(StepOutDB) ~= "table" then StepOutDB = {} end
        db = StepOutDB
        for key, value in pairs({ sound = true, flash = true, lava = true, guess = false, scale = 100, x = 0, y = 230 }) do
            if db[key] == nil then db[key] = value end
        end
        db.ignored, db.added = db.ignored or {}, db.added or {}         -- names in small letters
    elseif event == "PLAYER_LOGIN" then
        CreateWarning()
        CreatePage()
        Apply()
        core:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
        core:RegisterEvent("PLAYER_DEAD")
        core:RegisterEvent("PLAYER_ENTERING_WORLD")
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        OnCombatLog(first, ...)
    else
        wipe(rhythm)
        wipe(lastHit)
        Stop()
    end
end)

local SWITCHES = { sound = "Sound", flash = "Red edge", lava = "Lava, slime and fire", guess = "Guessing" }

local function Names(list)
    local names = {}
    for name in pairs(list) do names[#names + 1] = name end
    table.sort(names)
    return #names > 0 and table.concat(names, ", ") or "nothing"
end

SLASH_STEPOUT1 = "/stepout"
SlashCmdList["STEPOUT"] = function(msg)
    msg = UI.Trim(msg)
    local word, rest = string.match(msg, "^(%S*)%s*(.-)$")
    word = string.lower(word)
    if SWITCHES[word] then
        db[word] = not db[word]
        if word == "flash" and not db.flash then flash:Hide() end
        page.Sync()
        Print(SWITCHES[word] .. (db[word] and " on." or " off."))
    elseif word == "test" then
        Test()
    elseif word == "ignore" or word == "add" then
        local name = rest ~= "" and rest or word == "ignore" and lastName
        if not name then
            Print("/stepout " .. word .. " NAME" .. (word == "ignore" and ". Without a name: the last thing it warned about." or ""))
            return
        end
        local key = string.lower(name)
        local list, other = db[word == "add" and "added" or "ignored"], db[word == "add" and "ignored" or "added"]
        list[key] = not list[key] or nil
        if list[key] then other[key] = nil end
        if word == "ignore" and danger and danger.name == name then Stop() end
        Print(name .. (word == "add" and (list[key] and ": you will be warned." or ": taken off your list.") or (list[key] and ": no more warnings. The same command undoes it." or ": you will be warned again.")))
    elseif word == "list" then
        Print("added: " .. Names(db.added))
        Print("ignored: " .. Names(db.ignored))
    elseif word == "unlock" or word == "lock" then
        unlocked = word == "unlock"
        Apply()
        page.Sync()
        Print(unlocked and "drag the warning, then type /stepout lock." or "locked.")
    elseif word == "center" then
        db.x, db.y = 0, 230
        Apply()
    elseif word == "" then
        InterfaceOptionsFrame_OpenToCategory(page)
    else
        Print("/stepout  (opens the options page) | test | unlock | lock | center | sound | flash | lava | guess")
        Print("/stepout ignore NAME | add NAME | list")
    end
end
