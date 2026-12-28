-- TempoBars: cast bars, global cooldown and cooldown timer bars for 3.3.5a.

local ADDON = "TempoBars"
local GCD_MAX = 1.5          -- longest possible global cooldown, seconds
local HOLD_TIME = 0.6        -- how long a finished/failed cast stays visible
local SCAN_DELAY = 0.05      -- merges bursts of cooldown events into one scan
local BAR_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
local ITEM_SLOTS = { 6, 8, 10, 13, 14, 15 } -- belt, boots, gloves, trinkets, cloak

local DEFAULTS = {
    width = 240, scale = 1, minCooldown = 3, maxBars = 8,
    showTarget = true, showGCD = true, showCooldowns = true, hideBlizzard = true,
    positions = {
        player    = { "CENTER", 0, -180 },
        target    = { "CENTER", 0, -130 },
        cooldowns = { "CENTER", 300, -60 },
    },
}

local COLORS = {
    cast    = { 0.25, 0.55, 0.95 },
    channel = { 0.30, 0.75, 0.45 },
    locked  = { 0.55, 0.55, 0.60 },  -- target cast that cannot be interrupted
    done    = { 0.35, 0.85, 0.35 },
    failed  = { 0.85, 0.25, 0.25 },
}

local db
local unlocked = false
local castBars, cooldownBars, movers = {}, {}, {}
local spells = {}
local active = {}
local testUntil = 0
local scanAt
local lastCastName
local gcdBar, cooldownAnchor
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffTempoBars|r: " .. msg)
end

local function CopyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

local function FormatTime(s)
    if s >= 3600 then
        return string.format("%dh %02dm", math.floor(s / 3600), math.floor((s % 3600) / 60))
    elseif s >= 60 then
        return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60))
    end
    return string.format("%.1f", s)
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local function CreateBar(parent, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetHeight(height)
    bar:SetStatusBarTexture(BAR_TEXTURE)
    bar:SetMinMaxValues(0, 1)

    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("TOPLEFT", -height - 3, 1)
    bg:SetPoint("BOTTOMRIGHT", 1, -1)
    bg:SetTexture(0.05, 0.05, 0.07, 0.8)

    bar.icon = bar:CreateTexture(nil, "ARTWORK")
    bar.icon:SetWidth(height)
    bar.icon:SetHeight(height)
    bar.icon:SetPoint("RIGHT", bar, "LEFT", -2, 0)
    bar.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    bar.time = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.time:SetPoint("RIGHT", -4, 0)
    bar.time:SetJustifyH("RIGHT")

    bar.label = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.label:SetPoint("LEFT", 4, 0)
    bar.label:SetPoint("RIGHT", bar.time, "LEFT", -4, 0)
    bar.label:SetJustifyH("LEFT")
    bar.label:SetHeight(height)
    return bar
end

-- An anchor is an invisible frame; its overlay appears while unlocked.
local function CreateAnchor(key, title, height)
    local anchor = CreateFrame("Frame", "TempoBarsAnchor_" .. key, UIParent)
    anchor:SetHeight(height)
    anchor:SetMovable(true)
    anchor:SetClampedToScreen(true)

    local mover = CreateFrame("Frame", nil, anchor)
    mover:SetAllPoints(anchor)
    mover:SetFrameStrata("DIALOG")
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover:SetScript("OnDragStart", function() anchor:StartMoving() end)
    mover:SetScript("OnDragStop", function()
        anchor:StopMovingOrSizing()
        -- Store an offset from the screen centre in the anchor's own scale.
        local ratio = UIParent:GetEffectiveScale() / anchor:GetEffectiveScale()
        local ax, ay = anchor:GetCenter()
        local ux, uy = UIParent:GetCenter()
        local pos = db.positions[key]
        pos[1], pos[2], pos[3] = "CENTER", ax - ux * ratio, ay - uy * ratio
        anchor:ClearAllPoints()
        anchor:SetPoint("CENTER", UIParent, "CENTER", pos[2], pos[3])
    end)
    local tex = mover:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(mover)
    tex:SetTexture(0.2, 0.5, 0.9, 0.55)
    local text = mover:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER")
    text:SetText(title)
    mover:Hide()

    anchor.key = key
    movers[#movers + 1] = { anchor = anchor, mover = mover }
    return anchor
end

---------------------------------------------------------------------------
-- Cast bars
---------------------------------------------------------------------------

local function SetBarColor(bar, color)
    bar:SetStatusBarColor(color[1], color[2], color[3])
end

local function UpdateLatencyZone(bar)
    if not bar.zone then return end
    local latency = bar.latency
    if not latency or latency <= 0 then
        bar.zone:Hide()
        bar.zoneText:SetText("")
        return
    end
    local fraction = math.min(latency / bar.duration, 1)
    bar.zone:ClearAllPoints()
    -- Casts fill to the right, channels drain to the left.
    local side = bar.mode == "channel" and "LEFT" or "RIGHT"
    bar.zone:SetPoint("TOP" .. side, bar)
    bar.zone:SetPoint("BOTTOM" .. side, bar)
    bar.zone:SetWidth(math.max(1, bar:GetWidth() * fraction))
    bar.zone:Show()
    bar.zoneText:SetText(string.format("%d ms", latency * 1000))
end

local function StopBar(bar)
    bar.mode = nil
    bar.castID = nil
    bar:Hide()
end

local function FinishBar(bar, color, text)
    bar.mode = "fade"
    bar.castID = nil
    bar.fadeEnd = GetTime() + HOLD_TIME
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    SetBarColor(bar, color)
    bar.time:SetText("")
    if text then bar.label:SetText(text) end
    if bar.zone then
        bar.zone:Hide()
        bar.zoneText:SetText("")
    end
end

-- Reads the unit's current cast or channel. Returns false if there is none.
local function ReadCast(bar, isNew)
    local mode, castID = "cast", nil
    local name, _, text, icon, startMS, endMS, _, id, noInterrupt = UnitCastingInfo(bar.unit)
    if name then
        castID = id
    else
        mode = "channel"
        name, _, text, icon, startMS, endMS, _, noInterrupt = UnitChannelInfo(bar.unit)
    end
    if not name or not endMS or endMS <= startMS then return false end

    bar.mode, bar.castID = mode, castID
    bar.startTime, bar.endTime = startMS / 1000, endMS / 1000
    bar.duration = bar.endTime - bar.startTime
    bar:SetMinMaxValues(0, bar.duration)
    bar:SetAlpha(1)
    if isNew then
        bar.originalEnd = bar.endTime
        bar.latency = nil
        if bar.sentAt then
            local lag = GetTime() - bar.sentAt
            if lag < 2 then bar.latency = lag end
            bar.sentAt = nil
        end
    end
    bar.icon:SetTexture(icon)
    bar.label:SetText(text or name)
    if noInterrupt and bar.unit ~= "player" then
        SetBarColor(bar, COLORS.locked)
    else
        SetBarColor(bar, COLORS[mode])
    end
    UpdateLatencyZone(bar)
    bar:Show()
    return true
end

local function CastBar_OnUpdate(bar)
    local now = GetTime()
    if bar.mode == "fade" then
        local left = bar.fadeEnd - now
        if left <= 0 then
            StopBar(bar)
        else
            bar:SetAlpha(left / HOLD_TIME)
        end
        return
    elseif not bar.mode then
        bar:Hide()
        return
    end

    local left = bar.endTime - now
    if left < -0.5 then  -- the stop event was missed
        StopBar(bar)
        return
    end
    left = math.max(left, 0)
    bar:SetValue(bar.mode == "channel" and left or (bar.duration - left))

    local pushback = bar.endTime - (bar.originalEnd or bar.endTime)
    if math.abs(pushback) >= 0.05 then
        bar.time:SetText(string.format("|cffff6060%+.1f|r %.1f", pushback, left))
    else
        bar.time:SetText(string.format("%.1f / %.1f", left, bar.duration))
    end
end

local function CastBar_OnEvent(bar, event, unit, spell, _, castID)
    if event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_ENTERING_WORLD" then
        if not ReadCast(bar, true) then StopBar(bar) end
        return
    end
    if unit ~= bar.unit then return end

    if event == "UNIT_SPELLCAST_SENT" then
        bar.sentAt = GetTime()
    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        ReadCast(bar, true)
    elseif event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
        if bar.mode == "cast" or bar.mode == "channel" then ReadCast(bar, false) end
    elseif event == "UNIT_SPELLCAST_INTERRUPTIBLE" or event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE" then
        if bar.mode == "cast" or bar.mode == "channel" then
            SetBarColor(bar, event == "UNIT_SPELLCAST_NOT_INTERRUPTIBLE"
                and COLORS.locked or COLORS[bar.mode])
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if bar.mode == "channel" then FinishBar(bar, COLORS.done) end
    elseif bar.mode == "cast" and castID == bar.castID then
        -- Another button press can fail mid-cast; only the matching ID counts.
        if event == "UNIT_SPELLCAST_STOP" then
            FinishBar(bar, COLORS.done)
        elseif event == "UNIT_SPELLCAST_FAILED" then
            FinishBar(bar, COLORS.failed, FAILED)
        elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
            FinishBar(bar, COLORS.failed, INTERRUPTED)
        end
    end
end

local CAST_EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE",
    "UNIT_SPELLCAST_CHANNEL_STOP", "PLAYER_ENTERING_WORLD",
}

local function CreateCastBar(unit, title, height)
    local anchor = CreateAnchor(unit, title, height)
    local bar = CreateBar(anchor, height)
    bar:SetPoint("TOPLEFT", height + 2, 0)
    bar:SetPoint("BOTTOMRIGHT")
    bar.unit = unit
    bar.anchor = anchor
    bar:Hide()
    bar:SetScript("OnUpdate", CastBar_OnUpdate)
    bar:SetScript("OnEvent", CastBar_OnEvent)
    for _, event in ipairs(CAST_EVENTS) do bar:RegisterEvent(event) end
    if unit == "player" then
        bar:RegisterEvent("UNIT_SPELLCAST_SENT")
        bar.zone = bar:CreateTexture(nil, "OVERLAY")
        bar.zone:SetTexture(0.9, 0.2, 0.2, 0.45)
        bar.zone:Hide()
        bar.zoneText = bar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        bar.zoneText:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -8)
    else
        bar:RegisterEvent("PLAYER_TARGET_CHANGED")
        bar:RegisterEvent("UNIT_SPELLCAST_INTERRUPTIBLE")
        bar:RegisterEvent("UNIT_SPELLCAST_NOT_INTERRUPTIBLE")
    end
    castBars[unit] = bar
    return bar
end

---------------------------------------------------------------------------
-- Cooldowns
---------------------------------------------------------------------------

local function BuildSpellList()
    wipe(spells)
    local byName = {}
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, count = GetSpellTabInfo(tab)
        for slot = offset + 1, offset + count do
            local name = GetSpellName(slot, BOOKTYPE_SPELL)
            if name and not IsPassiveSpell(slot, BOOKTYPE_SPELL) then
                -- Ranks share a cooldown; the last one listed is the highest.
                local entry = byName[name]
                if not entry then
                    entry = { name = name }
                    byName[name] = entry
                    spells[#spells + 1] = entry
                end
                entry.slot = slot
                entry.icon = GetSpellTexture(slot, BOOKTYPE_SPELL)
            end
        end
    end
end

-- Death knight abilities report the rune's recharge as their own cooldown.
local isDeathKnight
local function IsRuneRecharge(start, duration)
    if not isDeathKnight then return false end
    for i = 1, 6 do
        local rs, rd = GetRuneCooldown(i)
        if rs and rd and math.abs(rs - start) < 0.05 and math.abs(rd - duration) < 0.05 then
            return true
        end
    end
    return false
end

local function SortByEnd(a, b)
    if a.endTime == b.endTime then return a.name < b.name end
    return a.endTime < b.endTime
end

local function ScanCooldowns()
    wipe(active)
    local shared = {}  -- one bar per identical start/duration (shocks, traps, lockouts)
    local gcdStart, gcdDuration

    local function Add(name, icon, start, duration)
        local key = string.format("%.2f:%.2f", start, duration)
        local entry = shared[key]
        if not entry then
            entry = { start = start, duration = duration, endTime = start + duration,
                      name = name, icon = icon }
            shared[key] = entry
            active[#active + 1] = entry
        elseif name == lastCastName then
            entry.name, entry.icon = name, icon
        end
    end

    for _, spell in ipairs(spells) do
        local start, duration, enabled = GetSpellCooldown(spell.slot, BOOKTYPE_SPELL)
        if start and start > 0 and enabled ~= 0 then
            if duration <= GCD_MAX then
                if duration > 0 then gcdStart, gcdDuration = start, duration end
            elseif duration >= db.minCooldown and not IsRuneRecharge(start, duration) then
                Add(spell.name, spell.icon, start, duration)
            end
        end
    end
    for _, slot in ipairs(ITEM_SLOTS) do
        local start, duration, enabled = GetInventoryItemCooldown("player", slot)
        if start and start > 0 and enabled ~= 0 and duration > GCD_MAX
            and duration >= db.minCooldown then
            local link = GetInventoryItemLink("player", slot)
            Add(link and GetItemInfo(link) or ("Item slot " .. slot),
                GetInventoryItemTexture("player", slot), start, duration)
        end
    end

    if testUntil > GetTime() then
        for i = 1, 4 do
            Add("Test cooldown " .. i, "Interface\\Icons\\INV_Misc_PocketWatch_01",
                testUntil - 15, 15 + i * 4)
        end
    end
    table.sort(active, SortByEnd)

    if db.showGCD and gcdStart then
        gcdBar.start, gcdBar.duration = gcdStart, gcdDuration
        gcdBar:SetMinMaxValues(0, gcdDuration)
        gcdBar:Show()
    else
        gcdBar:Hide()
    end
end

local function GetCooldownBar(i)
    local bar = cooldownBars[i]
    if not bar then
        bar = CreateBar(cooldownAnchor, 16)
        bar:SetPoint("TOPLEFT", cooldownAnchor, "TOPLEFT", 18, -(i - 1) * 19)
        bar:SetPoint("RIGHT", cooldownAnchor, "RIGHT")
        cooldownBars[i] = bar
    end
    return bar
end

local function UpdateCooldownBars(now)
    local shown = 0
    if db.showCooldowns then
        for _, cd in ipairs(active) do
            local left = cd.endTime - now
            if left > 0 then
                shown = shown + 1
                if shown > db.maxBars then
                    shown = db.maxBars
                    break
                end
                local bar = GetCooldownBar(shown)
                local fraction = math.min(left / cd.duration, 1)
                bar:SetValue(fraction)
                -- Red when just used, shifting to green as it comes back.
                bar:SetStatusBarColor(0.25 + 0.55 * fraction, 0.75 - 0.45 * fraction, 0.3)
                bar.icon:SetTexture(cd.icon)
                bar.label:SetText(cd.name)
                bar.time:SetText(FormatTime(left))
                bar:Show()
            end
        end
    end
    for i = shown + 1, #cooldownBars do cooldownBars[i]:Hide() end
end

local function CreateGCDBar(castBar)
    gcdBar = CreateFrame("StatusBar", nil, castBar.anchor)
    gcdBar:SetHeight(4)
    gcdBar:SetPoint("TOPLEFT", castBar, "BOTTOMLEFT", 0, -3)
    gcdBar:SetPoint("TOPRIGHT", castBar, "BOTTOMRIGHT", 0, -3)
    gcdBar:SetStatusBarTexture(BAR_TEXTURE)
    gcdBar:SetStatusBarColor(0.95, 0.85, 0.45)
    local bg = gcdBar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(gcdBar)
    bg:SetTexture(0.05, 0.05, 0.07, 0.8)
    gcdBar:Hide()
    gcdBar:SetScript("OnUpdate", function(self)
        local elapsed = GetTime() - self.start
        if elapsed >= self.duration then self:Hide() else self:SetValue(elapsed) end
    end)
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------

local function ApplySettings()
    for _, m in ipairs(movers) do
        local pos = db.positions[m.anchor.key]
        m.anchor:SetScale(db.scale)
        m.anchor:SetWidth(db.width)
        m.anchor:ClearAllPoints()
        m.anchor:SetPoint(pos[1], UIParent, "CENTER", pos[2], pos[3])
        if unlocked then m.mover:Show() else m.mover:Hide() end
    end
    if db.showTarget then castBars.target.anchor:Show() else castBars.target.anchor:Hide() end
    if db.hideBlizzard then
        CastingBarFrame:UnregisterAllEvents()
        CastingBarFrame:Hide()
    end
    scanAt = GetTime()
end

local function Initialize()
    local _, class = UnitClass("player")
    isDeathKnight = class == "DEATHKNIGHT"
    CreateCastBar("player", "TempoBars: player cast", 22)
    CreateCastBar("target", "TempoBars: target cast", 18)
    CreateGCDBar(castBars.player)
    cooldownAnchor = CreateAnchor("cooldowns", "TempoBars: cooldowns", 16)
    BuildSpellList()
    ApplySettings()

    core:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    core:RegisterEvent("BAG_UPDATE_COOLDOWN")
    core:RegisterEvent("PLAYER_ENTERING_WORLD")
    core:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    core:RegisterEvent("SPELLS_CHANGED")
    core:RegisterEvent("LEARNED_SPELL_IN_TAB")
    core:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")

    local sinceDraw = 0
    core:SetScript("OnUpdate", function(_, elapsed)
        local now = GetTime()
        if scanAt and now >= scanAt then
            scanAt = nil
            ScanCooldowns()
            sinceDraw = 1
        end
        sinceDraw = sinceDraw + elapsed
        if sinceDraw >= 0.05 then
            sinceDraw = 0
            UpdateCooldownBars(now)
        end
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            if type(TempoBarsDB) ~= "table" then TempoBarsDB = {} end
            db = TempoBarsDB
            CopyDefaults(DEFAULTS, db)
        end
    elseif event == "PLAYER_LOGIN" then
        Initialize()
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if arg1 == "player" then
            lastCastName = arg2
            scanAt = scanAt or GetTime() + SCAN_DELAY
        end
    else
        if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then BuildSpellList() end
        scanAt = scanAt or GetTime() + SCAN_DELAY
    end
end)

local TOGGLES = { target = "showTarget", gcd = "showGCD",
                  cooldowns = "showCooldowns", blizzard = "hideBlizzard" }
local NUMBERS = { width = { "width", 100, 600 }, scale = { "scale", 0.5, 3 },
                  min = { "minCooldown", 2, 600 }, max = { "maxBars", 1, 30 } }

SLASH_TEMPOBARS1 = "/tempo"
SlashCmdList["TEMPOBARS"] = function(msg)
    local cmd, arg = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "unlock" or cmd == "lock" then
        unlocked = cmd == "unlock"
        ApplySettings()
        Print(unlocked and "unlocked. Drag the blue boxes, then type /tempo lock." or "locked.")
    elseif cmd == "test" then
        testUntil = GetTime() + 15
        scanAt = GetTime()
        Print("showing test cooldown bars.")
    elseif cmd == "reset" then
        wipe(db)
        CopyDefaults(DEFAULTS, db)
        ApplySettings()
        Print("settings reset.")
    elseif TOGGLES[cmd] then
        local key = TOGGLES[cmd]
        db[key] = not db[key]
        ApplySettings()
        Print(key .. " = " .. tostring(db[key]))
        if cmd == "blizzard" and not db[key] then
            Print("type /reload to restore the default cast bar.")
        end
    elseif NUMBERS[cmd] then
        local key, low, high = unpack(NUMBERS[cmd])
        local value = tonumber(arg)
        if value and value >= low and value <= high then
            if key == "maxBars" then value = math.floor(value) end
            db[key] = value
            ApplySettings()
            Print(key .. " = " .. value)
        else
            Print(string.format("%s must be between %s and %s (now %s).", cmd, low, high, db[key]))
        end
    else
        Print("/tempo unlock | lock | test | reset")
        Print("/tempo target | gcd | cooldowns | blizzard  (toggles)")
        Print("/tempo width <100-600> | scale <0.5-3> | min <seconds> | max <bars>")
    end
end
