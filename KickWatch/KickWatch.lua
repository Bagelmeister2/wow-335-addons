-- KickWatch: a large cast bar for your focus or target that shows when to interrupt, for 3.3.5a.
--
-- An addon cannot cast for you. A macro such as /cast [@focus] Kick does that part.

local ADDON, UI = ...
local Print = UI.Print
-- Interrupts by class. The ones your character knows are used.
local KICKS = {
    WARRIOR = { 6552, 72 }, ROGUE = { 1766 }, SHAMAN = { 57994 }, MAGE = { 2139 }, DEATHKNIGHT = { 47528, 47476 },
    PRIEST = { 15487 }, HUNTER = { 34490 }, DRUID = { 16979, 8983, 5211 }, PALADIN = { 853 }, WARLOCK = {},
}
local PET_KICKS = { 19647 }         -- Spell Lock, by the felhunter
local STUNS = { [8983] = true, [5211] = true, [853] = true }     -- these stop a cast only if the enemy can be stunned
local UNITS = { "focus", "target" }
local OK, LOCKED, WAIT = { 0.25, 0.9, 0.3 }, { 0.55, 0.55, 0.58 }, { 1, 0.65, 0.15 }

local db, class
local frame, bar, mover
local kicks = {}            -- { name, stun, pet }
local unlocked = false
local casting               -- { unit, name, start, stop, channel, locked }
local warned
local testUntil
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Your interrupts
---------------------------------------------------------------------------

local function FindKicks()
    wipe(kicks)
    for _, id in ipairs(KICKS[class] or {}) do
        local name = GetSpellInfo(id)
        -- Asking by name only works for spells the character has.
        if name and GetSpellCooldown(name) then kicks[#kicks + 1] = { name = name, stun = STUNS[id] } end
    end
    for _, id in ipairs(PET_KICKS) do
        local name = GetSpellInfo(id)
        if name and class == "WARLOCK" and GetSpellCooldown(name) then kicks[#kicks + 1] = { name = name } end
    end
end

-- The interrupt that is ready first, and the seconds until then. The global cooldown is not counted.
local function NextKick()
    local best, least
    for _, kick in ipairs(kicks) do
        local start, duration = GetSpellCooldown(kick.name)
        local left = start and start > 0 and duration > 1.5 and start + duration - GetTime() or 0
        if not least or left < least then best, least = kick, left end
    end
    return best, math.max(0, least or 0)
end

---------------------------------------------------------------------------
-- The bar
---------------------------------------------------------------------------

local function ReadCast()
    for _, unit in ipairs(UNITS) do
        if (unit == "focus" or db.target) and UnitExists(unit) and UnitCanAttack("player", unit) then
            local name, _, _, icon, start, stop, _, _, locked = UnitCastingInfo(unit)
            local channel
            if not name then
                name, _, _, icon, start, stop, _, locked = UnitChannelInfo(unit)
                channel = true
            end
            if name and stop > start then
                return { unit = unit, who = UnitName(unit), name = name, icon = icon, start = start / 1000, stop = stop / 1000, channel = channel, locked = locked }
            end
        end
    end
end

local function Update()
    if testUntil and GetTime() < testUntil then return end
    testUntil = nil
    casting = ReadCast()
    if not casting then
        warned = nil
        if not unlocked then frame:Hide() end
        return
    end
    local key = casting.unit .. casting.name .. casting.start
    if warned ~= key then
        warned = key
        -- One sound for each new cast you could stop now.
        local kick, left = NextKick()
        if db.sound and not casting.locked and kick and left < casting.stop - GetTime() then PlaySound("RaidWarning") end
    end
    frame:Show()
end

local function OnUpdate()
    if not casting then
        if testUntil and GetTime() >= testUntil then Update() end
        return
    end
    local now = GetTime()
    if now > casting.stop then
        casting, testUntil = nil, nil
        Update()
        return
    end
    local left, length = casting.stop - now, casting.stop - casting.start
    bar:SetMinMaxValues(0, length)
    bar:SetValue(casting.channel and left or length - left)
    bar.time:SetText(string.format("%.1f", left))
    bar.icon:SetTexture(casting.icon)
    bar.title:SetText(casting.who .. ": " .. casting.name)
    local kick, wait = NextKick()
    local color, text
    if casting.locked then
        color, text = LOCKED, "Cannot be interrupted"
    elseif not kick then
        color, text = OK, "Can be interrupted"
    elseif wait >= left then
        color, text = WAIT, string.format("%s not ready (%.0f s)", kick.name, wait)
    elseif wait > 0 then
        color, text = WAIT, string.format("%s in %.1f", kick.name, wait)
    else
        color, text = OK, kick.name .. (kick.stun and " (stun)" or "") .. " now!"
    end
    bar:SetStatusBarColor(color[1], color[2], color[3])
    bar.advice:SetText(text)
    bar.advice:SetTextColor(color[1], color[2], color[3])
end

local function Apply()
    frame:SetScale(db.scale / 100)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    UI.SetShown(mover, unlocked)
    if unlocked then frame:Show() else Update() end
end

local function CreateBar()
    frame = CreateFrame("Frame", "KickWatchFrame", UIParent)
    frame:SetWidth(310)
    frame:SetHeight(64)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:SetBackdrop(UI.INSET)
    frame:SetBackdropColor(0.05, 0.04, 0.03, 0.9)
    frame:SetBackdropBorderColor(1, 0.82, 0.3)
    bar = CreateFrame("StatusBar", nil, frame)
    bar:SetPoint("TOPLEFT", 58, -24)
    bar:SetWidth(242)
    bar:SetHeight(16)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    UI.Fill(bar, 0, 0, 0, 0.6)
    bar.icon = frame:CreateTexture(nil, "ARTWORK")
    bar.icon:SetWidth(44)
    bar.icon:SetHeight(44)
    bar.icon:SetPoint("LEFT", 9, 0)
    bar.title = UI.Text(frame, "GameFontNormal", 58, -8, 242)
    bar.time = UI.Label(bar, "GameFontHighlightSmall", "RIGHT")
    bar.time:SetPoint("RIGHT", -4, 0)
    bar.advice = UI.Text(frame, "GameFontHighlight", 58, -43, 242)
    frame:Hide()
    frame:SetScript("OnUpdate", OnUpdate)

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
    UI.Fill(mover, 0.3, 0.25, 0.1, 0.85)
    local text = UI.Label(mover, "GameFontNormalSmall", "CENTER")
    text:SetPoint("CENTER")
    text:SetText("KickWatch: drag to move")
    mover:Hide()
end

local function Test()
    local now = GetTime()
    testUntil = now + 4
    casting = { unit = "test", who = "Training Dummy", name = "Greater Heal", icon = "Interface\\Icons\\Spell_Holy_GreaterHeal", start = now, stop = now + 4 }
    if db.sound then PlaySound("RaidWarning") end
    frame:Show()
end

---------------------------------------------------------------------------
-- Telling your group about interrupts
---------------------------------------------------------------------------

local function OnCombatLog(_, what, source, _, _, _, target, _, _, _, _, _, stopped)
    if what ~= "SPELL_INTERRUPT" or not db.announce or source ~= UnitGUID("player") and source ~= UnitGUID("pet") then return end
    if GetNumPartyMembers() > 0 or GetNumRaidMembers() > 0 then
        SendChatMessage("Interrupted " .. (target or "?") .. "'s " .. (stopped or "spell"), GetNumRaidMembers() > 0 and "RAID" or "PARTY")
    end
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

local CASTS = { "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_INTERRUPTIBLE", "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" }
local page

local function CreatePage()
    page = UI.Options(ADDON, "Shows when to interrupt your focus or target.", "/kw", db, {
        { "Watch my target when I have no focus casting", "target", "target" },
        { "Sound when I can interrupt", "sound", "sound" },
        { "Tell my group what I interrupted", "announce", "announce" } })
    page.AddButton("Test", 130, 16, -66, Test)
    local lock = page.AddButton("", 130, 152, -66, function()
        unlocked = not unlocked
        Apply()
        page.Sync()
    end)
    page.syncs[#page.syncs + 1] = function() lock:SetText(unlocked and "Lock the bar" or "Move the bar") end
    UI.Slider(page, "KickWatchScale", "Size, percent", 20, -206, { 50, 200 }, function() return db.scale end, function(value)
        db.scale = value
        Apply()
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, first, ...)
    if event == "ADDON_LOADED" then
        if first ~= ADDON then return end
        if type(KickWatchDB) ~= "table" then KickWatchDB = {} end
        db = KickWatchDB
        for key, value in pairs({ target = true, sound = true, announce = false, scale = 100, x = 0, y = 160 }) do
            if db[key] == nil then db[key] = value end
        end
    elseif event == "PLAYER_LOGIN" then
        local _
        _, class = UnitClass("player")
        CreateBar()
        FindKicks()
        CreatePage()
        Apply()
        for _, name in ipairs(CASTS) do core:RegisterEvent(name) end
        for _, name in ipairs({ "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "SPELLS_CHANGED", "UNIT_PET", "COMBAT_LOG_EVENT_UNFILTERED" }) do core:RegisterEvent(name) end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        OnCombatLog(first, ...)
    elseif event == "SPELLS_CHANGED" or event == "UNIT_PET" then
        FindKicks()
    elseif event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" or first == "focus" or first == "target" then
        Update()
    end
end)

SLASH_KICKWATCH1 = "/kickwatch"      -- the game uses /kick to remove someone from a group
SLASH_KICKWATCH2 = "/kw"
SlashCmdList["KICKWATCH"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "target" or msg == "sound" or msg == "announce" then
        db[msg] = not db[msg]
        Print(msg .. " " .. (db[msg] and "on." or "off."))
        Update()
    elseif msg == "test" then
        Test()
    elseif msg == "unlock" or msg == "lock" then
        unlocked = msg == "unlock"
        Apply()
        page.Sync()
        Print(unlocked and "drag the bar, then type /kw lock." or "locked.")
    elseif msg == "center" then
        db.x, db.y = 0, 160
        Apply()
    elseif msg == "" then
        InterfaceOptionsFrame_OpenToCategory(page)
    else
        Print("/kw  (opens the options page) | test | unlock | lock | center | target | sound | announce")
    end
end
