-- Shared look for the addon windows: the game's own borders, buttons and fonts.
-- The original is tools/ui/Style.lua. Run tools/ui/copy_style.sh after changing it.

local ADDON, UI = ...

local DIALOG = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
local INSET = {
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 },
}
UI.INSET = INSET
local GLOW = "Interface\\QuestFrame\\UI-QuestTitleHighlight"
local EDGE = 16         -- how far the stone border reaches outside the window's own area

function UI.Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints(frame)
    texture:SetTexture(r, g, b, a)
    return texture
end

function UI.Label(parent, template, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    label:SetJustifyH(justify or "LEFT")
    return label
end

-- A line in a list: glows under the mouse, and keeps glowing while picked.
function UI.Row(row)
    row.bg = UI.Fill(row, 1, 1, 1, 0.05)
    row.glow = row:CreateTexture(nil, "BORDER")
    row.glow:SetAllPoints(row)
    row.glow:SetTexture(GLOW)
    row.glow:SetBlendMode("ADD")
    row.glow:SetVertexColor(0.5, 0.7, 1)
    row.glow:Hide()
    row:SetHighlightTexture(GLOW, "ADD")
end

-- justify "LEFT" makes a line in a list. Anything else makes one of the game's red buttons.
function UI.Button(parent, width, height, text, onClick, justify)
    local list = justify == "LEFT"
    local button = CreateFrame("Button", nil, parent, not list and "UIPanelButtonTemplate" or nil)
    button:SetWidth(width)
    button:SetHeight(height)
    if list then UI.Row(button) end
    button.label = UI.Label(button, not list and "GameFontNormalSmall" or nil, justify or "CENTER")
    button.label:SetPoint("LEFT", list and 5 or 3, 0)
    button.label:SetPoint("RIGHT", list and -5 or -3, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", function(...)
        PlaySound(list and "igMainMenuOptionCheckBoxOn" or "igMainMenuOption")
        onClick(...)
    end)
    return button
end

-- Shows which button or line is picked.
function UI.Mark(button, active)
    button.active = active and true or false
    if button.glow then
        if active then button.glow:Show() else button.glow:Hide() end
    elseif active then
        button:LockHighlight()
    else
        button:UnlockHighlight()
    end
    if button.label then button.label:SetTextColor(1, active and 1 or 0.82, active and 1 or 0) end
end

---------------------------------------------------------------------------
-- Drop-down lists
---------------------------------------------------------------------------

local menu

local function CreateMenu()
    menu = CreateFrame("Frame", ADDON .. "Menu", UIParent)
    menu.rows = {}
    menu:SetFrameStrata("FULLSCREEN_DIALOG")
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:SetBackdrop(INSET)
    menu:SetBackdropColor(0.03, 0.03, 0.08, 0.96)
    menu:SetBackdropBorderColor(0.8, 0.65, 0.35)
    menu:SetScript("OnUpdate", function(self, elapsed)
        local over = MouseIsOver(self) or self.owner and MouseIsOver(self.owner)
        self.away = over and math.max(0, self.away) or self.away + elapsed
        if self.away > 1.5 or self.owner and not self.owner:IsVisible() then self:Hide() end
    end)
    table.insert(UISpecialFrames, ADDON .. "Menu")      -- Escape closes it
end

-- choices: { text, function to run, picked }. Opens under a button, or at the mouse without one.
-- It closes a moment after the mouse has left.
function UI.Menu(choices, button)
    if not menu then CreateMenu() end
    if button and menu:IsShown() and menu.owner == button then
        menu:Hide()             -- a second click on the button
        return
    end
    menu.owner, menu.choices = button, choices
    local wide = button and button:GetWidth() - 12 or 120
    for i, choice in ipairs(choices) do
        local row = menu.rows[i]
        if not row then
            row = UI.Button(menu, 100, 17, "", function(self)
                menu:Hide()
                self.pick()
            end, "LEFT")
            row:SetPoint("TOPLEFT", 6, -6 - (i - 1) * 17)
            row.label:SetPoint("LEFT", 20, 0)
            row.check = row:CreateTexture(nil, "ARTWORK")
            row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
            row.check:SetWidth(18)
            row.check:SetHeight(18)
            row.check:SetPoint("LEFT", 0, 0)
            menu.rows[i] = row
        end
        row.label:SetText(choice[1])
        row.pick = choice[2]
        if choice[3] then row.check:Show() else row.check:Hide() end
        row:Show()
        wide = math.max(wide, row.label:GetStringWidth() + 32)
    end
    for i, row in ipairs(menu.rows) do
        row:SetWidth(wide)
        if i > #choices then row:Hide() end
    end
    menu:SetWidth(wide + 12)
    menu:SetHeight(#choices * 17 + 12)
    menu.away = -2              -- time enough to get there
    menu:ClearAllPoints()
    if button then
        menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, 2)
    else
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale()
        menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale - 12, y / scale + 6)
    end
    menu:Show()
end

-- Makes a button open a list. read returns the texts (or tables that begin with one), the number
-- of the current one, and a function that takes the number of the new one.
function UI.Drop(button, read)
    local arrow = button:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    arrow:SetTexCoord(0.2, 0.8, 0.2, 0.8)
    arrow:SetWidth(12)
    arrow:SetHeight(12)
    arrow:SetPoint("RIGHT", -4, 0)
    button.arrow = arrow
    if button.label then button.label:SetPoint("RIGHT", -15, 0) end
    button:SetScript("OnClick", function(self)
        PlaySound("igMainMenuOptionCheckBoxOn")
        local texts, current, pick = read()
        local choices = {}
        for i, text in ipairs(texts) do choices[i] = { type(text) == "table" and text[1] or text, function() pick(i) end, i == current } end
        UI.Menu(choices, self)
    end)
    return button
end

-- The round page buttons of the spellbook. way is "Prev" or "Next".
function UI.PageButton(parent, way, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(24)
    button:SetHeight(24)
    local path = "Interface\\Buttons\\UI-SpellbookIcon-" .. way .. "Page-"
    button:SetNormalTexture(path .. "Up")
    button:SetPushedTexture(path .. "Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    button.way = way
    button:SetScript("OnClick", function(...)
        PlaySound("igMainMenuOptionCheckBoxOn")
        onClick(...)
    end)
    return button
end

function UI.EditBox(parent, name)
    local box = CreateFrame("EditBox", name, parent, "InputBoxTemplate")
    box:SetFontObject(GameFontHighlightSmall)
    return box
end

-- The stone border, title plate and close button around a window.
function UI.Dress(window, title)
    window:SetFrameLevel(6)
    local skin = CreateFrame("Frame", nil, window)
    skin:SetFrameLevel(4)
    skin:SetPoint("TOPLEFT", -EDGE, EDGE + 8)
    skin:SetPoint("BOTTOMRIGHT", EDGE, -EDGE)
    skin:SetBackdrop(DIALOG)
    skin:EnableMouse(true)
    skin:RegisterForDrag("LeftButton")      -- the border moves the window too
    skin:SetScript("OnDragStart", function() window:GetScript("OnDragStart")() end)
    skin:SetScript("OnDragStop", function() window:GetScript("OnDragStop")() end)
    skin:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen") end)
    skin:SetScript("OnHide", function() PlaySound("igCharacterInfoClose") end)

    local plate = skin:CreateTexture(nil, "ARTWORK")
    plate:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Header")
    plate:SetWidth(320)
    plate:SetHeight(64)
    plate:SetPoint("TOP", 0, 12)
    local text = skin:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOP", plate, "TOP", 0, -14)
    text:SetText(title)

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 6, 14)
    close:SetScript("OnClick", function() window:Hide() end)
end

-- A dark inner panel behind part of the window. aged gives it a worn parchment surface.
function UI.Panel(window, left, top, width, height, aged)
    local panel = CreateFrame("Frame", nil, window)
    panel:SetFrameLevel(5)
    panel:SetPoint("TOPLEFT", left - 5, top + 5)
    panel:SetWidth(width + 10)
    panel:SetHeight(height + 10)
    panel:SetBackdrop(INSET)
    panel:SetBackdropColor(0, 0, 0, 0.55)
    panel:SetBackdropBorderColor(0.6, 0.55, 0.48)
    if aged then
        local paper = panel:CreateTexture(nil, "BORDER")
        paper:SetPoint("TOPLEFT", 4, -4)
        paper:SetPoint("BOTTOMRIGHT", -4, 4)
        paper:SetTexture("Interface\\AchievementFrame\\UI-Achievement-Parchment-Horizontal")
        paper:SetVertexColor(0.20, 0.16, 0.12)     -- dark enough for light text
    end
    return panel
end

-- A slider on an options page. get and set read and store the value.
function UI.Slider(page, name, text, x, y, range, get, set)
    local slider = CreateFrame("Slider", name, page, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", x, y)
    slider:SetWidth(170)
    slider:SetMinMaxValues(range[1], range[2])
    slider:SetValueStep(1)
    _G[name .. "Low"]:SetText(range[1])
    _G[name .. "High"]:SetText(range[2])
    local moving = false
    local function Sync()
        moving = true           -- moved by the addon, not by you
        slider:SetValue(get())
        moving = false
        _G[name .. "Text"]:SetText(text .. ": " .. get())
    end
    slider:SetScript("OnValueChanged", function(_, value)
        if moving then return end
        set(math.floor(value + 0.5))
        Sync()
    end)
    page.syncs[#page.syncs + 1] = Sync
    return slider
end

-- A page under Interface, AddOns. checks: { text, setting name, slash command that switches it }.
-- page.syncs holds the functions that show the current settings, page.Sync runs them.
function UI.Options(title, about, command, settings, checks)
    local page = CreateFrame("Frame", title .. "Options", UIParent)
    page.name = title
    page.syncs = {}
    page:Hide()

    local function Text(font, text, y)
        local label = page:CreateFontString(nil, "ARTWORK", font)
        label:SetPoint("TOPLEFT", 16, y)
        label:SetJustifyH("LEFT")
        label:SetText(text)
    end
    function page.AddButton(text, width, x, y, onClick)
        local button = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        button:SetPoint("TOPLEFT", x, y)
        button:SetWidth(width)
        button:SetHeight(22)
        button:SetText(text)
        button:SetScript("OnClick", onClick)
        return button
    end
    Text("GameFontNormalLarge", title, -16)
    Text("GameFontHighlightSmall", about .. "  Type " .. command .. " to open it.", -38)
    local slash = string.upper(title)
    if rawget(_G, title .. "Window") then
        page.AddButton("Open window", 130, 16, -66, function()
            HideUIPanel(InterfaceOptionsFrame)
            HideUIPanel(GameMenuFrame)
            if not _G[title .. "Window"]:IsShown() then SlashCmdList[slash]("") end
        end)
        page.AddButton("Center window", 130, 152, -66, function() SlashCmdList[slash]("center") end)
    end

    function page.Sync()
        for _, sync in ipairs(page.syncs) do sync() end
    end
    for i, check in ipairs(checks) do
        local name = title .. "Check" .. i
        local box = CreateFrame("CheckButton", name, page, "InterfaceOptionsCheckButtonTemplate")
        box:SetPoint("TOPLEFT", 14, -74 - i * 26)
        _G[name .. "Text"]:SetText(check[1])
        box:SetScript("OnClick", function()
            SlashCmdList[slash](check[3])
            page.Sync()
        end)
        page.syncs[#page.syncs + 1] = function() box:SetChecked(settings[check[2]]) end
    end
    page.refresh = page.Sync
    InterfaceOptions_AddCategory(page)
    return page
end
