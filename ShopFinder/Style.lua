-- Shared look for the finder windows: the game's own borders, buttons and fonts.
-- The original is tools/ui/Style.lua. Run tools/ui/copy_style.sh after changing it.

local _, UI = ...

local DIALOG = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32, insets = { left = 11, right = 12, top = 12, bottom = 11 },
}
local INSET = {
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 },
}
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

-- A page under Interface, AddOns. checks: { text, setting name, slash command that switches it }.
function UI.Options(title, about, command, settings, checks)
    local page = CreateFrame("Frame", title .. "Options", UIParent)
    page.name = title
    page:Hide()
    local boxes = {}

    local function Text(font, text, y)
        local label = page:CreateFontString(nil, "ARTWORK", font)
        label:SetPoint("TOPLEFT", 16, y)
        label:SetJustifyH("LEFT")
        label:SetText(text)
    end
    local function Button(text, x, onClick)
        local button = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
        button:SetPoint("TOPLEFT", x, -66)
        button:SetWidth(130)
        button:SetHeight(22)
        button:SetText(text)
        button:SetScript("OnClick", onClick)
    end
    Text("GameFontNormalLarge", title, -16)
    Text("GameFontHighlightSmall", about .. "  Type " .. command .. " to open it.", -38)
    Button("Open window", 16, function()
        HideUIPanel(InterfaceOptionsFrame)
        HideUIPanel(GameMenuFrame)
        if not _G[title .. "Window"]:IsShown() then SlashCmdList[string.upper(title)]("") end
    end)
    Button("Center window", 152, function() SlashCmdList[string.upper(title)]("center") end)

    local function Sync()
        for i, box in ipairs(boxes) do box:SetChecked(settings[checks[i][2]]) end
    end
    for i, check in ipairs(checks) do
        local name = title .. "Check" .. i
        local box = CreateFrame("CheckButton", name, page, "InterfaceOptionsCheckButtonTemplate")
        box:SetPoint("TOPLEFT", 14, -74 - i * 26)
        _G[name .. "Text"]:SetText(check[1])
        box:SetScript("OnClick", function()
            SlashCmdList[string.upper(title)](check[3])
            Sync()
        end)
        boxes[i] = box
    end
    page.refresh = Sync
    InterfaceOptions_AddCategory(page)
    return page
end
