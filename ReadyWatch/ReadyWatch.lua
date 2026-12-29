-- ReadyWatch: cooldown numbers on the action bars, with ready alerts, for 3.3.5a.
--
-- A separate row of cooldown icons is also available. It is off by default.

local ADDON = "ReadyWatch"
local _, UI = ...               -- Style.lua fills this
local GCD_MAX = 1.5
local SPACING = 4
local ITEM_SLOTS = { 6, 8, 10, 13, 14, 15 } -- belt, boots, gloves, trinkets, cloak

-- Fonts that come with the game. Its Arial is the narrow one.
local FONTS = { { "Arial", "Fonts\\ARIALN.TTF" }, { "Skurri", "Fonts\\SKURRI.TTF" }, { "Morpheus", "Fonts\\MORPHEUS.TTF" }, { "Friz", "Fonts\\FRIZQT__.TTF" } }
-- Action buttons of the default bars, Bartender4 and Dominos.
local BUTTONS = {
    "^ActionButton%d+$", "^BonusActionButton%d+$", "^MultiBar%a+Button%d+$", "^PetActionButton%d+$",
    "^ShapeshiftButton%d+$", "^MultiCastActionButton%d+$", "^BT4%a*Button%d+$", "^Dominos%a*Button%d+$",
}

local DEFAULTS = {
    numbers = true, typeface = 1, textScale = 100, icons = false,
    size = 36, perRow = 8, minCooldown = 8,
    auto = true, alert = false, sound = true,
    x = 0, y = -240, alertX = 0, alertY = 120,
}

local db
local unlocked = false
local spells, spellByName = {}, {}
local state = {}     -- key -> { start, duration, endTime, name, icon }
local icons, display = {}, {}
local queue = {}     -- ready alerts waiting to be shown
local anchor, mover, alertFrame
local scanAt
local isDeathKnight
local page               -- the page in the Interface options
local numbers = {}   -- cooldown frame -> its number, or false if not on an action button
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffReadyWatch|r: " .. msg)
end

local function FormatTime(s)
    if s >= 3600 then return string.format("%dh", math.ceil(s / 3600)) end
    if s >= 60 then return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60)) end
    if s >= 3 then return string.format("%d", math.ceil(s)) end
    return string.format("%.1f", s)
end

---------------------------------------------------------------------------
-- Numbers on the action buttons
---------------------------------------------------------------------------

local IsRuneRecharge

local function OnActionButton(cooldown)
    local button = cooldown:GetParent()
    local name = button and button:GetName()
    if not name or cooldown.noCooldownCount then return nil end
    for _, pattern in ipairs(BUTTONS) do
        if string.find(name, pattern) then return button end
    end
end

local function GetNumber(cooldown)
    local number = numbers[cooldown]
    if number == nil then
        local button = OnActionButton(cooldown)
        number = false
        if button then
            number = CreateFrame("Frame", nil, button)
            number:SetAllPoints(button)
            number:SetFrameLevel(cooldown:GetFrameLevel() + 3)  -- above the dark sweep
            number.button = button
            number.text = number:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
            number.text:SetPoint("CENTER", 0, 0)
            number:Hide()
        end
        numbers[cooldown] = number
    end
    return number
end

-- Runs after the game starts any cooldown sweep.
local function OnSetCooldown(cooldown, start, duration)
    local number = GetNumber(cooldown)
    if not number then return end
    start, duration = start or 0, duration or 0
    if start > 0 and duration > GCD_MAX and start + duration > GetTime() and not IsRuneRecharge(start, duration) then
        number.endTime = start + duration
    else
        number.endTime = nil
        number:Hide()
    end
end

local function SetNumberFont(number, size)
    local path = FONTS[db.typeface][2]
    if number.size == size and number.path == path then return end
    number.size, number.path = size, path
    -- A client without that font file gets the standard one.
    if not number.text:SetFont(path, size, "THICKOUTLINE") then
        number.text:SetFont(STANDARD_TEXT_FONT, size, "THICKOUTLINE")
    end
end

local function UpdateNumbers(now)
    for cooldown, number in pairs(numbers) do
        if number and number.endTime then
            local left = number.endTime - now
            if left <= 0 or not cooldown:IsShown() then
                number.endTime = nil
                number:Hide()
            elseif db.numbers then
                local text = FormatTime(left)
                local share = #text <= 2 and 0.66 or #text == 3 and 0.55 or 0.44
                SetNumberFont(number, math.max(8, math.floor(number.button:GetWidth() * share * db.textScale / 100 + 0.5)))
                number.text:SetText(text)
                if left < 5 then number.text:SetTextColor(1, 0.2, 0.15)
                elseif left < 60 then number.text:SetTextColor(1, 0.82, 0.1)
                else number.text:SetTextColor(1, 1, 1) end
                number:Show()
            else
                number:Hide()
            end
        end
    end
end

---------------------------------------------------------------------------
-- Cooldown state
---------------------------------------------------------------------------

local function BuildSpellList()
    wipe(spells)
    wipe(spellByName)
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, count = GetSpellTabInfo(tab)
        for slot = offset + 1, offset + count do
            local name = GetSpellName(slot, BOOKTYPE_SPELL)
            if name and not IsPassiveSpell(slot, BOOKTYPE_SPELL) then
                local lower = string.lower(name)
                local entry = spellByName[lower]
                if not entry then
                    entry = { name = name, key = "spell:" .. name }
                    spellByName[lower] = entry
                    spells[#spells + 1] = entry
                end
                entry.slot = slot
                entry.icon = GetSpellTexture(slot, BOOKTYPE_SPELL)
            end
        end
    end
end

function IsRuneRecharge(start, duration)
    if not isDeathKnight then return false end
    for i = 1, 6 do
        local rs, rd = GetRuneCooldown(i)
        if rs and rd and math.abs(rs - start) < 0.05 and math.abs(rd - duration) < 0.05 then
            return true
        end
    end
    return false
end

local function FindPin(key)
    for i, pin in ipairs(db.pins) do
        if pin.key == key then return i end
    end
end

local function QueueAlert(name, icon)
    if db.alert or db.sound then queue[#queue + 1] = { name = name, icon = icon } end
end

-- Compares a fresh reading with the stored one and detects "became ready".
local function Track(key, name, icon, start, duration, enabled)
    local now = GetTime()
    local old = state[key]
    local real = start and start > 0 and enabled ~= 0 and duration > GCD_MAX
        and start + duration > now
    if real then
        if not old then
            old = {}
            state[key] = old
        end
        old.start, old.duration, old.endTime = start, duration, start + duration
        old.name, old.icon = name, icon
    elseif old then
        -- In its last moments a cooldown can be masked by the global cooldown.
        local masked = start and start > 0 and duration > 0 and duration <= GCD_MAX
            and old.endTime > now and old.endTime - now <= GCD_MAX
        if not masked then
            state[key] = nil
            if (db.auto and old.duration >= db.minCooldown) or FindPin(key) then
                QueueAlert(old.name, old.icon)
            end
        end
    end
end

local function SortByEnd(a, b)
    if a.cd.endTime == b.cd.endTime then return a.key < b.key end
    return a.cd.endTime < b.cd.endTime
end

local function Scan()
    for _, spell in ipairs(spells) do
        local start, duration, enabled = GetSpellCooldown(spell.slot, BOOKTYPE_SPELL)
        if start and start > 0 and IsRuneRecharge(start, duration) then start = 0 end
        Track(spell.key, spell.name, spell.icon, start, duration, enabled)
    end

    local pinnedItems = {}
    for _, pin in ipairs(db.pins) do
        if pin.itemID then
            pinnedItems[pin.itemID] = true
            local start, duration, enabled = GetItemCooldown(pin.itemID)
            Track(pin.key, pin.name, pin.icon, start, duration, enabled)
        end
    end
    for _, slot in ipairs(ITEM_SLOTS) do
        local link = GetInventoryItemLink("player", slot)
        local id = link and tonumber(string.match(link, "item:(%d+)"))
        local key = "slot:" .. slot
        local old = state[key]
        if old and old.itemID ~= id then state[key] = nil end -- swapped, not ready
        if id and not pinnedItems[id] then
            local start, duration, enabled = GetInventoryItemCooldown("player", slot)
            Track(key, GetItemInfo(link) or "Item", GetInventoryItemTexture("player", slot),
                start, duration, enabled)
            if state[key] then state[key].itemID = id end
        else
            state[key] = nil
        end
    end

    -- Pinned entries come first in pin order, then the rest by time left.
    wipe(display)
    if not db.icons then return end
    for _, pin in ipairs(db.pins) do
        display[#display + 1] = { key = pin.key, icon = pin.icon, cd = state[pin.key], pinned = true }
    end
    if db.auto then
        local rest = {}
        for key, cd in pairs(state) do
            if cd.duration >= db.minCooldown and not FindPin(key) then
                rest[#rest + 1] = { key = key, icon = cd.icon, cd = cd }
            end
        end
        table.sort(rest, SortByEnd)
        for _, entry in ipairs(rest) do display[#display + 1] = entry end
    end
end

---------------------------------------------------------------------------
-- Icons
---------------------------------------------------------------------------

-- The frame of the game's own action buttons, drawn around a square of this size.
local BUTTON_FRAME, BUTTON_SIZE = 66, 36
local function AddButtonFrame(parent)
    local border = parent:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    border:SetPoint("CENTER", 0, -1)
    return border
end
local function SizeButtonFrame(border, size)
    border:SetWidth(size * BUTTON_FRAME / BUTTON_SIZE)
    border:SetHeight(size * BUTTON_FRAME / BUTTON_SIZE)
end

local function GetIcon(i)
    local icon = icons[i]
    if icon then return icon end
    icon = CreateFrame("Frame", "ReadyWatchIcon" .. i, anchor)
    local bg = icon:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(icon)
    bg:SetTexture(0, 0, 0, 0.9)
    icon.border = AddButtonFrame(icon)
    icon.texture = icon:CreateTexture(nil, "ARTWORK")
    icon.texture:SetAllPoints(icon)
    icon.texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon.sweep = CreateFrame("Cooldown", "ReadyWatchIcon" .. i .. "Cooldown", icon, "CooldownFrameTemplate")
    icon.sweep:SetAllPoints(icon)
    icon.sweep.noCooldownCount = true -- stops cooldown-text addons adding a second number
    local top = CreateFrame("Frame", nil, icon)
    top:SetAllPoints(icon)
    top:SetFrameLevel(icon.sweep:GetFrameLevel() + 2)
    icon.time = top:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    icon.time:SetPoint("CENTER")
    icons[i] = icon
    return icon
end

local function LayoutIcons()
    for i, entry in ipairs(display) do
        local icon = GetIcon(i)
        local column, row = (i - 1) % db.perRow, math.floor((i - 1) / db.perRow)
        icon:SetWidth(db.size)
        icon:SetHeight(db.size)
        SizeButtonFrame(icon.border, db.size)
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", anchor, "TOPLEFT",
            column * (db.size + SPACING), -row * (db.size + SPACING))
        icon.texture:SetTexture(entry.icon)
        local cd = entry.cd
        icon.cd = cd
        if cd then
            icon.texture:SetDesaturated(entry.pinned)
            icon.sweep:SetCooldown(cd.start, cd.duration)
            icon.sweep:Show()
        else
            icon.texture:SetDesaturated(false)
            icon.sweep:Hide()
            icon.time:SetText("")
        end
        icon:Show()
    end
    for i = #display + 1, #icons do
        icons[i].cd = nil
        icons[i]:Hide()
    end
end

local function UpdateIcons(now)
    for i = 1, #display do
        local cd = icons[i] and icons[i].cd
        if cd then
            local left = cd.endTime - now
            if left > 0 then
                icons[i].time:SetText(FormatTime(left))
                if left < 5 then icons[i].time:SetTextColor(1, 0.35, 0.3)
                else icons[i].time:SetTextColor(1, 1, 1) end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Ready alert
---------------------------------------------------------------------------

local function CreateAlert()
    alertFrame = CreateFrame("Frame", nil, UIParent)
    alertFrame:SetFrameStrata("HIGH")
    alertFrame:SetWidth(64)
    alertFrame:SetHeight(64)
    alertFrame:SetPoint("CENTER", UIParent, "CENTER", db.alertX, db.alertY)
    alertFrame.icon = alertFrame:CreateTexture(nil, "ARTWORK")
    alertFrame.icon:SetAllPoints(alertFrame)
    alertFrame.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    SizeButtonFrame(AddButtonFrame(alertFrame), 64)
    local glow = alertFrame:CreateTexture(nil, "OVERLAY")
    glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(1, 0.82, 0.3)
    glow:SetWidth(116)
    glow:SetHeight(116)
    glow:SetPoint("CENTER")
    alertFrame.text = alertFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    alertFrame.text:SetPoint("TOP", alertFrame, "BOTTOM", 0, -4)
    alertFrame:Hide()
    alertFrame:SetScript("OnUpdate", function(self, elapsed)
        self.left = self.left - elapsed
        if self.left <= 0 then self:Hide() else self:SetAlpha(math.min(self.left / 0.6, 1)) end
    end)
end

local function ShowNextAlert()
    if #queue == 0 or alertFrame:IsShown() then return end
    local item = table.remove(queue, 1)
    if db.sound then PlaySound("ReadyCheck") end
    if db.alert then
        alertFrame.icon:SetTexture(item.icon)
        alertFrame.text:SetText(item.name .. " ready")
        alertFrame.left = 1.1
        alertFrame:SetAlpha(1)
        alertFrame:Show()
    else
        wipe(queue)  -- sound only: one sound covers everything ready at once
    end
end

---------------------------------------------------------------------------
-- Pins
---------------------------------------------------------------------------

local function PinSpell(name)
    local spell = spellByName[string.lower(name)]
    if not spell then return nil end
    return { key = spell.key, name = spell.name, icon = spell.icon }
end

local function PinItem(item)
    local name, link, _, _, _, _, _, _, _, icon = GetItemInfo(item)
    local id = link and tonumber(string.match(link, "item:(%d+)"))
    if not id then return nil end
    return { key = "item:" .. id, name = name, icon = icon, itemID = id }
end

-- Accepts a spell name, item name, or a shift-clicked link.
local function ResolvePin(text)
    local itemID = string.match(text, "item:(%d+)")
    if itemID then return PinItem(tonumber(itemID)) end
    local spellID = string.match(text, "spell:(%d+)")
    if spellID then
        local name = GetSpellInfo(tonumber(spellID))
        return name and PinSpell(name)
    end
    return PinSpell(text) or PinItem(text)
end

local function AddPin(pin)
    if not pin then
        Print("not found. Use a spell you know, or an item you carry or wear.")
    elseif FindPin(pin.key) then
        Print(pin.name .. " is already pinned.")
    else
        db.pins[#db.pins + 1] = pin
        scanAt = GetTime()
        Print("pinned " .. pin.name .. ".")
    end
end

local function AcceptDrop()
    local kind, id, book = GetCursorInfo()
    if kind == "spell" and book == BOOKTYPE_SPELL then
        local name = GetSpellName(id, book)
        AddPin(name and PinSpell(name))
        ClearCursor()
    elseif kind == "item" then
        AddPin(PinItem(id))
        ClearCursor()
    end
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------

local function ApplySettings()
    anchor:SetWidth(db.perRow * (db.size + SPACING) - SPACING)
    anchor:SetHeight(db.size)
    anchor:ClearAllPoints()
    anchor:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    if unlocked then mover:Show() else mover:Hide() end
    scanAt = GetTime()
    if page then page.Sync() end
end

local function CreateAnchor()
    anchor = CreateFrame("Frame", "ReadyWatchAnchor", UIParent)
    anchor:SetMovable(true)
    anchor:SetClampedToScreen(true)
    mover = CreateFrame("Frame", nil, anchor)
    mover:SetAllPoints(anchor)
    mover:SetFrameStrata("DIALOG")
    mover:EnableMouse(true)
    mover:RegisterForDrag("LeftButton")
    mover:SetScript("OnDragStart", function() anchor:StartMoving() end)
    mover:SetScript("OnDragStop", function()
        anchor:StopMovingOrSizing()
        local ax, ay = anchor:GetCenter()
        local ux, uy = UIParent:GetCenter()
        db.x, db.y = ax - ux, ay - uy
        ApplySettings()
    end)
    mover:SetScript("OnReceiveDrag", AcceptDrop)
    mover:SetScript("OnMouseUp", AcceptDrop)
    mover:SetBackdrop(UI.INSET)
    mover:SetBackdropColor(0.1, 0.08, 0.04, 0.9)
    mover:SetBackdropBorderColor(1, 0.82, 0.3)
    local text = mover:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")
    text:SetText("ReadyWatch: drag to move, drop a spell or item to pin")
    mover:Hide()
end

local RANGES = { text = { "textScale", 50, 160 }, size = { "size", 16, 96 }, row = { "perRow", 1, 24 },
                 min = { "minCooldown", 2, 3600 } }

local function CreatePage()
    page = UI.Options(ADDON, "Cooldown numbers on your action bars.", "/rwatch", db, {
        { "Numbers on the action buttons", "numbers", "numbers" },
        { "Sound when a longer cooldown is ready", "sound", "sound" },
        { "Pop-up when a longer cooldown is ready", "alert", "alert" },
        { "Separate row of cooldown icons", "icons", "icons" },
        { "Fill the icon row automatically (off: only pins)", "auto", "auto" },
    })
    -- The first check box starts at -100 and they are 26 apart.
    for i, font in ipairs(FONTS) do
        local button = page.AddButton(font[1], 88, 16 + (i - 1) * 92, -66, function()
            db.typeface = i
            page.Sync()
        end)
        page.syncs[#page.syncs + 1] = function()
            if db.typeface == i then button:LockHighlight() else button:UnlockHighlight() end
        end
    end
    local function Slider(name, text, x, y, range, high)
        UI.Slider(page, "ReadyWatchSlider" .. name, text, x, y, { range[2], high or range[3] },
            function() return db[range[1]] end,
            function(value)
                db[range[1]] = value
                ApplySettings()
            end)
    end
    Slider("Text", "Number size, percent", 20, -254, RANGES.text)
    Slider("Min", "Longer means at least (seconds)", 210, -254, RANGES.min, 300)
    Slider("Size", "Icon size", 20, -300, RANGES.size)
    Slider("Row", "Icons in a row", 210, -300, RANGES.row)
    page.AddButton("Test pop-up and sound", 160, 16, -340, function() SlashCmdList.READYWATCH("test") end)
    local lock = page.AddButton("", 160, 206, -340, function()
        unlocked = not unlocked
        ApplySettings()
    end)
    page.syncs[#page.syncs + 1] = function() lock:SetText(unlocked and "Lock the icon row" or "Unlock the icon row") end

    -- Cancel puts back what you had when the page opened. Pins are not on this page and stay.
    local before = {}
    local function Restore(from)
        for key in pairs(DEFAULTS) do
            if from[key] ~= nil then db[key] = from[key] end
        end
        ApplySettings()
    end
    InterfaceOptionsFrame:HookScript("OnShow", function()
        for key in pairs(DEFAULTS) do before[key] = db[key] end
    end)
    page.cancel = function() Restore(before) end
    page.default = function() Restore(DEFAULTS) end
end

local function Initialize()
    local _, class = UnitClass("player")
    isDeathKnight = class == "DEATHKNIGHT"
    CreateAnchor()
    CreateAlert()
    BuildSpellList()
    ApplySettings()
    CreatePage()
    if IsAddOnLoaded("OmniCC") then
        Print("OmniCC already puts numbers on your buttons, so ReadyWatch leaves them to it.")
    else
        local sample = CreateFrame("Cooldown", nil, UIParent)   -- every sweep shares its methods
        sample:Hide()
        hooksecurefunc(getmetatable(sample).__index, "SetCooldown", OnSetCooldown)
    end
    core:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    core:RegisterEvent("BAG_UPDATE_COOLDOWN")
    core:RegisterEvent("PLAYER_ENTERING_WORLD")
    core:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    core:RegisterEvent("SPELLS_CHANGED")
    core:RegisterEvent("LEARNED_SPELL_IN_TAB")

    local sinceDraw = 0
    core:SetScript("OnUpdate", function(_, elapsed)
        local now = GetTime()
        if scanAt and now >= scanAt then
            scanAt = nil
            Scan()
            LayoutIcons()
            sinceDraw = 1
        end
        sinceDraw = sinceDraw + elapsed
        if sinceDraw >= 0.1 then
            sinceDraw = 0
            UpdateNumbers(now)
            for _, cd in pairs(state) do    -- no event is guaranteed when one ends
                if cd.endTime <= now then scanAt = scanAt or now end
            end
            UpdateIcons(now)
            ShowNextAlert()
        end
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(ReadyWatchDB) ~= "table" then ReadyWatchDB = {} end
        db = ReadyWatchDB
        -- Version 1 showed icons and a pop-up. Version 2 puts numbers on the bars instead.
        if db.numbers == nil then db.alert = nil end
        db.font = nil   -- the 2.0 setting; 2.1 starts everyone on Arial
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then db[k] = v end
        end
        if type(db.pins) ~= "table" then db.pins = {} end
    elseif event == "PLAYER_LOGIN" then
        Initialize()
    else
        if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" then BuildSpellList() end
        scanAt = scanAt or GetTime() + 0.05
    end
end)

SLASH_READYWATCH1 = "/rwatch"
SlashCmdList["READYWATCH"] = function(msg)
    local cmd, arg = string.match(msg or "", "^%s*(%S*)%s*(.-)%s*$")
    cmd = string.lower(cmd)
    if cmd == "unlock" or cmd == "lock" then
        unlocked = cmd == "unlock"
        ApplySettings()
        if unlocked and not db.icons then Print("the icons are off. Type /rwatch icons to show them.") end
        Print(unlocked and "unlocked. Type /rwatch lock when finished." or "locked.")
    elseif cmd == "pin" and arg ~= "" then
        AddPin(ResolvePin(arg))
    elseif cmd == "unpin" and arg ~= "" then
        local index = tonumber(arg)
        if not index then
            local lower = string.lower(arg)
            for i, pin in ipairs(db.pins) do
                if string.lower(pin.name) == lower then index = i end
            end
        end
        if index and db.pins[index] then
            Print("unpinned " .. table.remove(db.pins, index).name .. ".")
            scanAt = GetTime()
        else
            Print("no such pin. See /rwatch list.")
        end
    elseif cmd == "list" then
        if #db.pins == 0 then Print("nothing is pinned.") end
        for i, pin in ipairs(db.pins) do Print(i .. ". " .. pin.name) end
    elseif cmd == "font" then
        db.typeface = db.typeface % #FONTS + 1
        Print("font = " .. FONTS[db.typeface][1])
    elseif cmd == "numbers" or cmd == "icons" or cmd == "auto" or cmd == "alert" or cmd == "sound" then
        db[cmd] = not db[cmd]
        scanAt = GetTime()
        Print(cmd .. " " .. (db[cmd] and "on." or "off."))
    elseif cmd == "" or cmd == "options" then
        InterfaceOptionsFrame_OpenToCategory(page)
    elseif cmd == "test" then
        QueueAlert("Test", "Interface\\Icons\\INV_Misc_PocketWatch_01")
    elseif RANGES[cmd] then
        local key, low, high = unpack(RANGES[cmd])
        local value = tonumber(arg)
        if value and value >= low and value <= high then
            db[key] = math.floor(value)
            ApplySettings()
            Print(cmd .. " = " .. db[key])
        else
            Print(string.format("%s must be between %d and %d (now %d).", cmd, low, high, db[key]))
        end
    else
        Print("/rwatch  (opens the options page) | numbers  (on or off) | font  (next font) | text <50-160>  (size, percent)")
        Print("/rwatch icons  (separate icon row) | unlock | lock | list | test")
        Print("/rwatch pin <spell or item> | unpin <name or number>")
        Print("/rwatch auto | alert | sound  (toggles)")
        Print("/rwatch size <16-96> | row <1-24> | min <seconds>")
    end
end
