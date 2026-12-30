-- TempoBars: cast bars, global cooldown and cooldown timer bars for 3.3.5a.
--
-- The rounded frame, misty fill and gem in the Art folder were drawn for this
-- addon by tools/tempobars/make_art.py. They are gray and tinted by the theme.

local ADDON = "TempoBars"
local _, shared = ...           -- Ticks.lua fills this
local GCD_MAX = 1.5          -- longest possible global cooldown, seconds
local HOLD_TIME = 0.6        -- how long a finished/failed cast stays visible
local SCAN_DELAY = 0.05      -- merges bursts of cooldown events into one scan
local ART = "Interface\\AddOns\\TempoBars\\Art\\"
local PLAIN_TEXTURE = "Interface\\TargetingFrame\\UI-StatusBar"
local INSET = 0.26           -- how far a bar sits inside its frame, as a part of the frame's edge
local ITEM_SLOTS = { 6, 8, 10, 13, 14, 15 } -- belt, boots, gloves, trinkets, cloak

local DEFAULTS = {
    width = 275, height = 29, theme = "gold", showLatency = true, showTicks = true, scale = 1, minCooldown = 3, maxBars = 8,
    showTarget = true, showGCD = true, showCooldowns = true, hideBlizzard = true, clicks = true, grow = "auto",
    positions = {
        player    = { "CENTER", 0, -180 },
        target    = { "CENTER", 0, -130 },
        cooldowns = { "CENTER", 300, -60 },
    },
}

local DONE, FAILED_COLOR = { 0.35, 0.85, 0.35 }, { 0.85, 0.25, 0.25 }
-- frame, gem, background, cast, channel, target cast that cannot be interrupted, global cooldown
local THEMES = {
    { key = "gold", name = "Royal Gold", frame = { 1, 0.80, 0.36 }, gem = { 0.95, 0.20, 0.22 }, back = { 0.09, 0.06, 0.03 },
        cast = { 0.30, 0.56, 1 }, channel = { 0.30, 0.86, 0.50 }, locked = { 0.62, 0.60, 0.56 }, gcd = { 1, 0.86, 0.42 } },
    { key = "frost", name = "Frostforged", frame = { 0.72, 0.86, 1 }, gem = { 0.35, 0.85, 1 }, back = { 0.03, 0.07, 0.12 },
        cast = { 0.42, 0.80, 1 }, channel = { 0.62, 0.72, 1 }, locked = { 0.55, 0.60, 0.68 }, gcd = { 0.85, 0.95, 1 } },
    { key = "fel", name = "Felfire", frame = { 0.56, 0.60, 0.50 }, gem = { 0.45, 1, 0.20 }, back = { 0.04, 0.07, 0.02 },
        cast = { 0.45, 0.95, 0.20 }, channel = { 0.95, 0.75, 0.20 }, locked = { 0.55, 0.55, 0.60 }, gcd = { 0.75, 1, 0.45 } },
    { key = "dragon", name = "Dragonfire", frame = { 0.86, 0.50, 0.28 }, gem = { 1, 0.70, 0.15 }, back = { 0.11, 0.03, 0.02 },
        cast = { 1, 0.46, 0.14 }, channel = { 1, 0.78, 0.25 }, locked = { 0.60, 0.55, 0.55 }, gcd = { 1, 0.65, 0.30 } },
    { key = "moon", name = "Moonlit Grove", frame = { 0.78, 0.72, 0.95 }, gem = { 0.75, 0.45, 1 }, back = { 0.06, 0.04, 0.12 },
        cast = { 0.66, 0.42, 1 }, channel = { 0.25, 0.85, 0.80 }, locked = { 0.58, 0.58, 0.64 }, gcd = { 0.86, 0.80, 1 } },
    { key = "plain", name = "Plain", back = { 0.05, 0.05, 0.07 },
        cast = { 0.25, 0.55, 0.95 }, channel = { 0.30, 0.75, 0.45 }, locked = { 0.55, 0.55, 0.60 }, gcd = { 0.95, 0.85, 0.45 } },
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
local theme = THEMES[1]
local panel                  -- the page in the Interface options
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

local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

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

-- Styles a bar to a height in the current theme. x and y place its outer top left corner.
local function StyleBar(bar, height)
    local edge = theme.frame and math.floor(height * 0.5) or 0
    local inset = math.max(1, edge * INSET)
    bar.inset, bar.outer = inset, height
    bar:SetStatusBarTexture(theme.frame and ART .. "Fill" or PLAIN_TEXTURE)

    local function Surround(frame, inner)
        if theme.frame then
            frame:SetBackdrop({ edgeFile = ART .. "Border", edgeSize = edge })
            frame:SetBackdropBorderColor(theme.frame[1], theme.frame[2], theme.frame[3], 1)
        else
            frame:SetBackdrop(nil)
        end
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", inner, "TOPLEFT", -inset, inset)
        frame:SetPoint("BOTTOMRIGHT", inner, "BOTTOMRIGHT", inset, -inset)
    end
    Surround(bar.frame, bar)
    if bar.iconFrame then Surround(bar.iconFrame, bar.iconBox) end
    bar.back:SetTexture(theme.back[1], theme.back[2], theme.back[3], 0.88)
    if not bar.icon then return end

    local box = height - 2 * inset
    bar.iconBox:SetWidth(box)
    bar.iconBox:SetHeight(box)
    bar.iconBox:ClearAllPoints()
    bar.iconBox:SetPoint("RIGHT", bar, "LEFT", -2 * inset - 2, 0)
    local font = math.max(8, math.floor(height * 0.42 + 0.5))
    bar.label:SetFont(STANDARD_TEXT_FONT, font)
    bar.label:SetHeight(font + 3)
    bar.time:SetFont(STANDARD_TEXT_FONT, math.max(8, math.floor(height * (bar.zoneText and 0.36 or 0.42) + 0.5)))
    if bar.gem then
        bar.gem:SetWidth(height * 0.62)
        bar.gem:SetHeight(height * 0.72)
        SetShown(bar.gem, theme.gem)
        if theme.gem then bar.gem:SetVertexColor(theme.gem[1], theme.gem[2], theme.gem[3]) end
        bar.spark:SetWidth(height * 0.8)
        bar.spark:SetHeight(height * 2)
    end
end

-- Puts a bar's outer edges on its anchor, leaving room for the icon.
local function PlaceBar(bar, anchor, y)
    local inset, height = bar.inset, bar.outer
    bar:ClearAllPoints()
    bar:SetPoint("TOPLEFT", anchor, "TOPLEFT", height + 2 + inset, -y - inset)
    bar:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", -inset, -y - inset)
    bar:SetHeight(height - 2 * inset)
end

local function CreateBar(parent, fancy)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetStatusBarTexture(PLAIN_TEXTURE)
    bar:SetMinMaxValues(0, 1)
    bar.back = bar:CreateTexture(nil, "BACKGROUND")
    bar.back:SetAllPoints(bar)

    bar.iconBox = CreateFrame("Frame", nil, bar)
    bar.icon = bar.iconBox:CreateTexture(nil, "ARTWORK")
    bar.icon:SetAllPoints(bar.iconBox)
    bar.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    bar.iconFrame = CreateFrame("Frame", nil, bar)

    -- The metal frame lies over the bar and hides its square corners. Text goes on top of that.
    bar.frame = CreateFrame("Frame", nil, bar)
    bar.frame:SetFrameLevel(bar:GetFrameLevel() + 3)
    bar.iconFrame:SetFrameLevel(bar:GetFrameLevel() + 3)
    local top = CreateFrame("Frame", nil, bar)
    top:SetAllPoints(bar)
    top:SetFrameLevel(bar:GetFrameLevel() + 4)

    bar.time = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.time:SetPoint("RIGHT", -5, 0)
    bar.time:SetJustifyH("RIGHT")
    bar.label = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.label:SetPoint("LEFT", 6, 0)
    bar.label:SetPoint("RIGHT", bar.time, "LEFT", -4, 0)
    bar.label:SetJustifyH("LEFT")
    if fancy then
        bar.spark = bar:CreateTexture(nil, "OVERLAY")
        bar.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
        bar.spark:SetBlendMode("ADD")
        bar.gem = top:CreateTexture(nil, "ARTWORK")
        bar.gem:SetTexture(ART .. "Gem")
        bar.gem:SetPoint("CENTER", bar, "TOP", 0, 1)
    end
    return bar
end

-- An anchor is an invisible frame; its overlay appears while unlocked.
-- Cooldown bars stack away from the nearer edge of the screen, so that all of them stay on it.
local function GrowsUp()
    if db.grow ~= "auto" then return db.grow == "up" end
    local _, y = cooldownAnchor:GetCenter()
    local _, middle = UIParent:GetCenter()
    return y and y * cooldownAnchor:GetEffectiveScale() < middle * UIParent:GetEffectiveScale() or false
end

local function PlaceCooldownBars()
    local up = GrowsUp()
    for i, bar in ipairs(cooldownBars) do
        PlaceBar(bar, cooldownAnchor, (i - 1) * (bar.outer + 3) * (up and -1 or 1))
    end
end

local ApplySettings
local function CreateAnchor(key, title)
    local anchor = CreateFrame("Frame", "TempoBarsAnchor_" .. key, UIParent)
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
        anchor:SetUserPlaced(false)         -- the addon remembers it, not the game
        PlaceCooldownBars()
        if panel and panel.Moved then panel.Moved(key, pos) end
    end)
    mover:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" then
            unlocked = false
            ApplySettings()
            Print("locked.")
        end
    end)
    local tex = mover:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints(mover)
    tex:SetTexture(0.2, 0.5, 0.9, 0.55)
    local text = mover:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER")
    text:SetText(title .. "  (right-click: lock)")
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

-- The time sits in the top right corner when the latency is in the bottom right one.
local function ShowLatencyText(bar, latency)
    local shown = latency and db.showLatency
    bar.zoneText:SetText(shown and string.format("%d ms", latency * 1000 + 0.5) or "")
    bar.time:ClearAllPoints()
    if shown then bar.time:SetPoint("TOPRIGHT", bar, "TOPRIGHT", -5, -1)
    else bar.time:SetPoint("RIGHT", -5, 0) end
end

local function UpdateLatencyZone(bar)
    if not bar.zone then return end
    local latency = bar.latency
    if not latency or latency <= 0 then
        bar.zone:Hide()
        ShowLatencyText(bar, nil)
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
    ShowLatencyText(bar, latency)
end

---------------------------------------------------------------------------
-- Ticks of channeled spells
---------------------------------------------------------------------------

local HYMN_OF_HOPE, HYMN_GLYPH = 64901, 63246      -- the glyph adds 2 seconds, which is 1 tick
local ticksByName = {}

-- The client names a channel but gives no ID, so the table is turned into your language's names.
local function NameTicks()
    for _, entry in ipairs(shared.ticks) do
        local name, rank = GetSpellInfo(entry.id)
        if name then ticksByName[entry.rank and name .. (rank or "") or name] = entry end
    end
end

local function HasGlyph(id)
    for socket = 1, GetNumGlyphSockets() do
        local _, _, spell = GetGlyphSocketInfo(socket)
        if spell == id then return true end
    end
end

-- Stores the time of every tick. Damage cuts the end off a channel but moves no tick,
-- so this is worked out once, when the channel starts.
local function FindTicks(bar, name, rank)
    wipe(bar.tickTimes)
    if bar.mode ~= "channel" or (bar.unit ~= "player" and not UnitIsPlayer(bar.unit)) then return end
    local entry = ticksByName[name .. (rank or "")] or ticksByName[name]
    if not entry then return end
    local count, every = entry.ticks, entry.every
    if count then
        if entry.id == HYMN_OF_HOPE and bar.unit == "player" and HasGlyph(HYMN_GLYPH) then count = count + 1 end
        every = bar.duration / (entry.first and count - 1 or count)
    end
    -- Ticks right at the start or the end would sit under the frame.
    for i = 1, math.ceil(bar.duration / every - 0.05) - 1 do bar.tickTimes[i] = bar.startTime + i * every end
end

local function PlaceTicks(bar)
    local width = bar:GetWidth()
    for i = 1, math.max(#bar.tickTimes, #bar.ticks) do
        local at, mark = bar.tickTimes[i], bar.ticks[i]
        local left = at and db.showTicks and bar.mode == "channel" and bar.endTime - at or 0
        if left > 0.05 then
            if not mark then
                mark = bar:CreateTexture(nil, "OVERLAY")
                mark:SetTexture(1, 1, 1, 0.8)
                mark:SetWidth(2)
                bar.ticks[i] = mark
            end
            local x = width * left / bar.duration
            mark:ClearAllPoints()
            mark:SetPoint("TOP", bar, "TOPLEFT", x, 0)
            mark:SetPoint("BOTTOM", bar, "BOTTOMLEFT", x, 0)
            mark:Show()
        elseif mark then
            mark:Hide()
        end
    end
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
        ShowLatencyText(bar, nil)
    end
    if bar.spark then bar.spark:Hide() end
    PlaceTicks(bar)
end

-- The game's own measurement, for casts the addon could not time itself.
local function NetLatency()
    local _, _, ms = GetNetStats()
    return ms and ms > 0 and ms / 1000 or nil
end

-- Reads the unit's current cast or channel. Returns false if there is none.
local function ReadCast(bar, isNew)
    local mode, castID = "cast", nil
    local name, rank, text, icon, startMS, endMS, _, id, noInterrupt = UnitCastingInfo(bar.unit)
    if name then
        castID = id
    else
        mode = "channel"
        name, rank, text, icon, startMS, endMS, _, noInterrupt = UnitChannelInfo(bar.unit)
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
        if bar.zone and not bar.latency then bar.latency = NetLatency() end
        FindTicks(bar, name, rank)
    end
    PlaceTicks(bar)
    bar.icon:SetTexture(icon)
    bar.label:SetText(text or name)
    if noInterrupt and bar.unit ~= "player" then
        SetBarColor(bar, theme.locked)
    else
        SetBarColor(bar, theme[mode])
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
    local value = bar.mode == "channel" and left or (bar.duration - left)
    bar:SetValue(value)
    bar.spark:SetPoint("CENTER", bar, "LEFT", bar:GetWidth() * value / bar.duration, 0)
    SetShown(bar.spark, theme.frame)
    for i, at in ipairs(bar.tickTimes) do
        if bar.ticks[i] then bar.ticks[i]:SetAlpha(at > now and 1 or 0.3) end     -- past ticks fade
    end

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
                and theme.locked or theme[bar.mode])
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if bar.mode == "channel" then FinishBar(bar, DONE) end
    elseif bar.mode == "cast" and castID == bar.castID then
        -- Another button press can fail mid-cast; only the matching ID counts.
        if event == "UNIT_SPELLCAST_STOP" then
            FinishBar(bar, DONE)
        elseif event == "UNIT_SPELLCAST_FAILED" then
            FinishBar(bar, FAILED_COLOR, FAILED)
        elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
            FinishBar(bar, FAILED_COLOR, INTERRUPTED)
        end
    end
end

local CAST_EVENTS = {
    "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
    "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
    "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE",
    "UNIT_SPELLCAST_CHANNEL_STOP", "PLAYER_ENTERING_WORLD",
}

local function CreateCastBar(unit, title)
    local anchor = CreateAnchor(unit, title)
    local bar = CreateBar(anchor, true)
    bar.unit = unit
    bar.tickTimes, bar.ticks = {}, {}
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
        bar.zoneText = bar.time:GetParent():CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        bar.zoneText:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -5, 1)
        bar.zoneText:SetTextColor(0.85, 0.85, 0.80)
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

-- The other bars keep their size next to the player's cast bar.
local function TargetHeight() return math.floor(db.height * 0.8 + 0.5) end
local function CooldownHeight() return math.max(14, math.floor(db.height * 0.72 + 0.5)) end

local function GetCooldownBar(i)
    local bar = cooldownBars[i]
    if not bar then
        bar = CreateBar(cooldownAnchor)
        cooldownBars[i] = bar
        StyleBar(bar, CooldownHeight())
        PlaceCooldownBars()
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
    gcdBar.back = gcdBar:CreateTexture(nil, "BACKGROUND")
    gcdBar.back:SetAllPoints(gcdBar)
    gcdBar.frame = CreateFrame("Frame", nil, gcdBar)
    gcdBar.frame:SetFrameLevel(gcdBar:GetFrameLevel() + 3)
    gcdBar:Hide()
    gcdBar:SetScript("OnUpdate", function(self)
        local elapsed = GetTime() - self.start
        if elapsed >= self.duration then self:Hide() else self:SetValue(elapsed) end
    end)
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------

function ApplySettings()
    theme = THEMES[1]
    for _, other in ipairs(THEMES) do
        if other.key == db.theme then theme = other end
    end
    local heights = { player = db.height, target = TargetHeight(), cooldowns = CooldownHeight() }
    for _, m in ipairs(movers) do
        local pos = db.positions[m.anchor.key]
        m.anchor:SetScale(db.scale)
        m.anchor:SetWidth(db.width)
        m.anchor:SetHeight(heights[m.anchor.key])
        m.anchor:ClearAllPoints()
        m.anchor:SetPoint(pos[1], UIParent, "CENTER", pos[2], pos[3])
        SetShown(m.mover, unlocked)
    end
    for unit, bar in pairs(castBars) do
        StyleBar(bar, heights[unit])
        PlaceBar(bar, bar.anchor, 0)
        if bar.zoneText then bar.zoneText:SetFont(STANDARD_TEXT_FONT, math.max(7, math.floor(db.height * 0.29 + 0.5))) end
        if bar.mode == "cast" or bar.mode == "channel" then
            SetBarColor(bar, theme[bar.mode])
            UpdateLatencyZone(bar)
            PlaceTicks(bar)
        end
    end
    for i, bar in ipairs(cooldownBars) do
        StyleBar(bar, heights.cooldowns)
    end
    PlaceCooldownBars()
    local thin = math.max(7, math.floor(db.height * 0.28 + 0.5))
    StyleBar(gcdBar, thin)
    gcdBar:ClearAllPoints()
    gcdBar:SetPoint("TOPLEFT", castBars.player, "BOTTOMLEFT", 0, -castBars.player.inset - 2 - gcdBar.inset)
    gcdBar:SetPoint("RIGHT", castBars.player, "RIGHT", 0, 0)
    gcdBar:SetHeight(thin - 2 * gcdBar.inset)
    gcdBar:SetStatusBarColor(theme.gcd[1], theme.gcd[2], theme.gcd[3])

    SetShown(castBars.target.anchor, db.showTarget)
    if db.hideBlizzard then
        CastingBarFrame:UnregisterAllEvents()
        CastingBarFrame:Hide()
    end
    scanAt = GetTime()
    if panel and panel.Sync then panel.Sync() end
end

-- Sample casts and cooldowns, so you can see what a setting does.
local function Test()
    local now = GetTime()
    testUntil, scanAt = now + 15, now
    for unit, bar in pairs(castBars) do
        if bar.mode ~= "cast" and bar.mode ~= "channel" then
            bar.mode, bar.castID = unit == "player" and "cast" or "channel", nil
            bar.startTime, bar.endTime, bar.originalEnd, bar.duration = now, now + 12, now + 12, 12
            bar.latency = bar.zone and (NetLatency() or 0.09)
            bar:SetMinMaxValues(0, bar.duration)
            bar:SetAlpha(1)
            bar.icon:SetTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
            bar.label:SetText(unit == "player" and "Sample cast" or "Sample target channel")
            SetBarColor(bar, theme[bar.mode])
            wipe(bar.tickTimes)
            for i = 1, bar.mode == "channel" and 5 or 0 do bar.tickTimes[i] = now + i * 2 end
            PlaceTicks(bar)
            UpdateLatencyZone(bar)
            bar:Show()
        end
    end
end

local function ResetSettings()
    wipe(db)
    CopyDefaults(DEFAULTS, db)
    db.version = 2
    ApplySettings()
end

---------------------------------------------------------------------------
-- The page under Interface, AddOns
---------------------------------------------------------------------------

-- ReadyWatch plays a sound when a longer cooldown is ready. Nil without ReadyWatch.
local function CooldownSound()
    local other = rawget(_G, "ReadyWatchDB")
    if type(other) ~= "table" or not rawget(SlashCmdList, "READYWATCH") then return nil end
    return other.sound and true or false
end

local function SetCooldownSound(on)
    if CooldownSound() ~= nil and CooldownSound() ~= on then SlashCmdList.READYWATCH("sound") end
end

local function CreatePanel()
    panel = CreateFrame("Frame", "TempoBarsOptions", UIParent)
    panel.name = ADDON
    panel:Hide()
    local controls, before, syncing = {}, nil, false

    local function Text(font, text, x, y)
        local label = panel:CreateFontString(nil, "ARTWORK", font)
        label:SetPoint("TOPLEFT", x, y)
        label:SetJustifyH("LEFT")
        label:SetText(text)
        return label
    end

    local function Check(text, x, y, get, set)
        local name = "TempoBarsCheck" .. #controls + 1
        local box = CreateFrame("CheckButton", name, panel, "InterfaceOptionsCheckButtonTemplate")
        box:SetPoint("TOPLEFT", x, y)
        _G[name .. "Text"]:SetText(text)
        box:SetScript("OnClick", function(self)
            set(self:GetChecked() and true or false)
            if db.clicks then PlaySound(self:GetChecked() and "igMainMenuOptionCheckBoxOn" or "igMainMenuOptionCheckBoxOff") end
            ApplySettings()
        end)
        controls[#controls + 1] = function() box:SetChecked(get()) end
    end

    local function Slider(text, x, y, key, low, high, step, format)
        local name = "TempoBarsSlider" .. #controls + 1
        local slider = CreateFrame("Slider", name, panel, "OptionsSliderTemplate")
        slider:SetPoint("TOPLEFT", x, y)
        slider:SetWidth(170)
        slider:SetMinMaxValues(low, high)
        slider:SetValueStep(step)
        _G[name .. "Low"]:SetText(low)
        _G[name .. "High"]:SetText(high)
        local function Show() _G[name .. "Text"]:SetText(text .. ": " .. string.format(format, db[key])) end
        slider:SetScript("OnValueChanged", function(_, value)
            if syncing then return end      -- moved by the addon, not by you
            db[key] = math.floor(value / step + 0.5) * step
            ApplySettings()
        end)
        controls[#controls + 1] = function()
            slider:SetValue(db[key])
            Show()
        end
    end

    local function Button(text, width, x, y, onClick)
        local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        button:SetPoint("TOPLEFT", x, y)
        button:SetWidth(width)
        button:SetHeight(22)
        button:SetText(text)
        button:SetScript("OnClick", onClick)
        return button
    end

    Text("GameFontNormalLarge", ADDON, 16, -16)
    Text("GameFontHighlightSmall", "Cast bars, global cooldown and cooldown timers.", 16, -36)
    Button("Show sample bars", 130, 250, -14, Test)

    Text("GameFontNormal", "Theme", 16, -62)
    for i, other in ipairs(THEMES) do
        local button = Button(other.name, 118, 16 + (i - 1) % 3 * 122, -78 - math.floor((i - 1) / 3) * 25, function()
            db.theme = other.key
            ApplySettings()
        end)
        controls[#controls + 1] = function()
            if other == theme then button:LockHighlight() else button:UnlockHighlight() end
        end
    end

    Slider("Width", 20, -154, "width", 100, 600, 5, "%d")
    Slider("Height", 210, -154, "height", 16, 60, 1, "%d")
    Slider("Scale", 20, -198, "scale", 0.5, 3, 0.05, "%.2f")
    Slider("Most cooldown bars", 210, -198, "maxBars", 1, 30, 1, "%d")
    Slider("Shortest cooldown shown", 20, -242, "minCooldown", 2, 120, 1, "%d s")

    Text("GameFontNormalSmall", "Cooldown bars stack", 210, -230)
    for i, way in ipairs({ { "auto", "Auto" }, { "down", "Down" }, { "up", "Up" } }) do
        local button = Button(way[2], 58, 206 + (i - 1) * 60, -244, function()
            db.grow = way[1]
            ApplySettings()
        end)
        controls[#controls + 1] = function()
            if db.grow == way[1] then button:LockHighlight() else button:UnlockHighlight() end
        end
    end

    local function Setting(key) return function() return db[key] end, function(on) db[key] = on end end
    Check("Target cast bar", 14, -272, Setting("showTarget"))
    Check("Global cooldown bar", 204, -272, Setting("showGCD"))
    Check("Cooldown bars", 14, -298, Setting("showCooldowns"))
    Check("Latency time", 204, -298, Setting("showLatency"))
    Check("Tick marks on channeled spells", 14, -350, Setting("showTicks"))
    Check("Hide the default cast bar", 14, -324, function() return db.hideBlizzard end, function(on)
        db.hideBlizzard = on
        if not on then Print("type /reload to restore the default cast bar.") end
    end)
    Check("Unlock to move the bars", 204, -324, function() return unlocked end, function(on) unlocked = on end)
    Check("Click sounds on this page", 14, -376, Setting("clicks"))
    -- The sound people hear while casting is ReadyWatch's, so it can be switched off here too.
    if CooldownSound() ~= nil then
        Check("Sound when a cooldown is ready (ReadyWatch)", 14, -402, CooldownSound, SetCooldownSound)
    end
    Button("Reset positions", 130, 250, -352, function()
        db.positions = nil
        CopyDefaults(DEFAULTS, db)
        ApplySettings()
    end)

    function panel.Sync()
        syncing = true
        for _, control in ipairs(controls) do control() end
        syncing = false
    end
    -- Cancel puts back what you had when the page opened.
    local Copy
    function Copy(from)
        local to = {}
        for k, v in pairs(from) do to[k] = type(v) == "table" and Copy(v) or v end
        return to
    end
    function panel.refresh()
        before = before or Copy(db)
        panel.Sync()
    end
    function panel.okay()
        before = nil        -- unlocked bars stay unlocked, so you can drag them now
    end
    -- A bar you have dragged stays there, however the window is closed. Unlocked bars stay unlocked, too.
    function panel.Moved(key, pos)
        if before then before.positions[key] = { pos[1], pos[2], pos[3] } end
    end
    function panel.cancel()
        if before then
            wipe(db)
            for k, v in pairs(before) do db[k] = v end
            before = nil
        end
        ApplySettings()
    end
    InterfaceOptionsFrame:HookScript("OnShow", function() before = Copy(db) end)
    panel.default = ResetSettings
    InterfaceOptions_AddCategory(panel)
end

local function Initialize()
    local _, class = UnitClass("player")
    isDeathKnight = class == "DEATHKNIGHT"
    CreateCastBar("player", "TempoBars: player cast")
    CreateCastBar("target", "TempoBars: target cast")
    CreateGCDBar(castBars.player)
    cooldownAnchor = CreateAnchor("cooldowns", "TempoBars: cooldowns")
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
        if unlocked and now > testUntil then Test() end       -- so that you see what you move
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
            -- Version 1 saved its default width of 240. A width you chose yourself is kept.
            if not db.version and db.width == 240 then db.width = nil end
            CopyDefaults(DEFAULTS, db)
            db.version = 2
        end
    elseif event == "PLAYER_LOGIN" then
        Initialize()
        CreatePanel()
        NameTicks()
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

local TOGGLES = { ticks = "showTicks", latency = "showLatency", target = "showTarget", gcd = "showGCD",
                  cooldowns = "showCooldowns", blizzard = "hideBlizzard" }
local NUMBERS = { height = { "height", 16, 60 }, width = { "width", 100, 600 }, scale = { "scale", 0.5, 3 },
                  min = { "minCooldown", 2, 600 }, max = { "maxBars", 1, 30 } }

SLASH_TEMPOBARS1 = "/tempo"
SlashCmdList["TEMPOBARS"] = function(msg)
    local cmd, arg = string.match(string.lower(msg or ""), "^%s*(%S*)%s*(.-)%s*$")
    if cmd == "unlock" or cmd == "lock" then
        unlocked = cmd == "unlock"
        ApplySettings()
        Print(unlocked and "unlocked. Drag the blue boxes, then type /tempo lock." or "locked.")
    elseif cmd == "test" then
        Test()
        Print("showing sample bars.")
    elseif cmd == "reset" then
        ResetSettings()
        Print("settings reset.")
    elseif cmd == "options" or cmd == "" then
        InterfaceOptionsFrame_OpenToCategory(panel)
    elseif cmd == "theme" then
        local found
        for _, other in ipairs(THEMES) do found = found or other.key == arg and other end
        if found then
            db.theme = found.key
            ApplySettings()
            Print("theme = " .. found.name)
        else
            local names = {}
            for i, other in ipairs(THEMES) do names[i] = other.key end
            Print("/tempo theme " .. table.concat(names, " | "))
        end
    elseif cmd == "sound" then      -- all of them at once
        db.clicks = not db.clicks
        SetCooldownSound(db.clicks)
        ApplySettings()
        Print("sounds " .. (db.clicks and "on." or "off.") .. (CooldownSound() ~= nil and " That includes ReadyWatch's sound for cooldowns." or ""))
    elseif cmd == "grow" then
        if arg == "auto" or arg == "down" or arg == "up" then
            db.grow = arg
            ApplySettings()
            Print("cooldown bars stack: " .. arg)
        else
            Print("/tempo grow auto | down | up")
        end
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
            if key == "maxBars" or key == "height" then value = math.floor(value) end
            db[key] = value
            ApplySettings()
            Print(key .. " = " .. value)
        else
            Print(string.format("%s must be between %s and %s (now %s).", cmd, low, high, db[key]))
        end
    else
        Print("/tempo  (opens the options page) | unlock | lock | test | reset")
        Print("/tempo theme <name> | target | gcd | cooldowns | latency | ticks | blizzard | sound  (toggles)")
        Print("/tempo width <100-600> | height <16-60> | scale <0.5-3> | min <seconds> | max <bars>")
        Print("/tempo grow auto | down | up  (which way cooldown bars stack)")
    end
end
