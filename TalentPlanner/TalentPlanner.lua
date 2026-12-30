-- TalentPlanner: plan talents and glyphs for any class and for hunter pets, for 3.3.5a.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local CLASSES = { "DEATHKNIGHT", "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR", "PETCUNNING", "PETFEROCITY", "PETTENACITY" }
local NAMES = { DEATHKNIGHT = "Death Knight", DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", PALADIN = "Paladin", PRIEST = "Priest", ROGUE = "Rogue", SHAMAN = "Shaman",
    WARLOCK = "Warlock", WARRIOR = "Warrior", PETCUNNING = "Pet: Cunning", PETFEROCITY = "Pet: Ferocity", PETTENACITY = "Pet: Tenacity" }
local CELL, ICON, TREE = 42, 32, 190
local POINTS, PET_POINTS = 71, 20               -- a pet has 16, and 4 more from its hunter's Beast Mastery
local GREEN, GRAY = "40ff40", "9d9d9d"

local db, class
local window, trees, buttons, codeBox, nameBox, sideList, infoText = nil, {}, {}, nil, nil, nil, nil
local plan = { class = nil, points = { {}, {}, {} }, glyphs = {} }      -- points[tree][talent] = ranks
local talents = {}                              -- talents[class][tree] = { name, back, list of { row, column, spells, needs, rank } }
local side = "builds"
local writing = false
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Rules
---------------------------------------------------------------------------

local function Trees(key)
    if talents[key] then return talents[key] end
    local found = {}
    for t, data in ipairs(UI.trees[key]) do
        local list = {}
        for text in string.gmatch(data[3], "%S+") do
            local row, column, spells, needs, rank = string.match(text, "^(%d+):(%d+):([%d/]+):(%d*):(%d*)$")
            local talent = { row = tonumber(row), column = tonumber(column), spells = {}, needs = tonumber(needs), rank = tonumber(rank) }
            for spell in string.gmatch(spells, "%d+") do talent.spells[#talent.spells + 1] = tonumber(spell) end
            list[#list + 1] = talent
        end
        found[t] = { name = data[1], back = data[2], list = list }
    end
    talents[key] = found
    return found
end

local function IsPet(key) return string.sub(key, 1, 3) == "PET" end
local function Most(key) return IsPet(key) and PET_POINTS or POINTS end
local function Step(key) return IsPet(key) and 3 or 5 end      -- points for each row

local function Spent(points, t)
    local sum = 0
    for i, amount in pairs(points[t] or {}) do sum = sum + amount end
    return sum
end
local function Total(points) return Spent(points, 1) + Spent(points, 2) + Spent(points, 3) end

-- The first thing that is wrong with a set of points, or nil.
local function Problem(key, points)
    if Total(points) > Most(key) then return "That is more than " .. Most(key) .. " points." end
    for t, tree in ipairs(Trees(key)) do
        local below = {}        -- points in the rows above each row
        for i, talent in ipairs(tree.list) do
            local have = points[t][i] or 0
            if have > #talent.spells then return "Too many points in one talent." end
            for row = talent.row + 1, 11 do below[row] = (below[row] or 0) + have end
        end
        for i, talent in ipairs(tree.list) do
            if (points[t][i] or 0) > 0 then
                if (below[talent.row] or 0) < talent.row * Step(key) then return "Needs " .. talent.row * Step(key) .. " points in " .. tree.name .. " first." end
                if talent.needs and (points[t][talent.needs] or 0) < talent.rank then return "Needs " .. talent.rank .. " points in " .. (GetSpellInfo(tree.list[talent.needs].spells[1]) or "another talent") .. "." end
            end
        end
    end
end

local function Change(t, i, by)
    local before = plan.points[t][i] or 0
    local now = before + by
    if now < 0 or now > #Trees(plan.class)[t].list[i].spells then return end
    plan.points[t][i] = now
    local problem = Problem(plan.class, plan.points)
    if problem then
        plan.points[t][i] = before
        return problem
    end
end

---------------------------------------------------------------------------
-- Codes. The talent part is the one of Wowhead's calculator: a digit for each talent, row by
-- row, a dash between trees, and no zeros at the end. "warrior/3022.../42743,43418"
---------------------------------------------------------------------------

local function Encode()
    local parts = {}
    for t, tree in ipairs(Trees(plan.class)) do
        local digits = {}
        for i = 1, #tree.list do digits[i] = plan.points[t][i] or 0 end
        parts[t] = string.gsub(table.concat(digits), "0+$", "")
    end
    local code = string.gsub(table.concat(parts, "-"), "%-+$", "")
    local glyphs = {}
    for id in pairs(plan.glyphs) do glyphs[#glyphs + 1] = id end
    table.sort(glyphs)
    return string.lower(string.gsub(NAMES[plan.class], "[: ]+", "-")) .. "/" .. code .. (#glyphs > 0 and "/" .. table.concat(glyphs, ",") or "")
end

local function Glyph(id)
    for _, glyph in ipairs(UI.glyphs) do
        if glyph.id == id then return glyph end
    end
end

-- Returns a plan, or nil and what is wrong.
local function Decode(text)
    text = string.lower(UI.Trim(text))
    text = string.match(text, "talent%-calc/(.+)$") or text         -- a whole Wowhead address works too
    local name, code, glyphs = string.match(text, "^([%a%-]+)/([%d%-]*)/?([%d,]*)")
    local key
    for _, other in ipairs(CLASSES) do
        if name and string.lower(string.gsub(NAMES[other], "[: ]+", "-")) == name then key = other end
    end
    if not key then return nil, "That is not a talent code." end
    local new, t = { class = key, points = { {}, {}, {} }, glyphs = {} }, 1
    for part in string.gmatch(code .. "-", "([^%-]*)%-") do
        local tree = Trees(key)[t]
        if #part > (tree and #tree.list or 0) then return nil, "That code does not fit this class." end
        for i = 1, #part do new.points[t][i] = tonumber(string.sub(part, i, i)) end
        t = t + 1
    end
    for id in string.gmatch(glyphs, "%d+") do
        local glyph = Glyph(tonumber(id))
        if glyph and glyph.class == key then new.glyphs[glyph.id] = true end
    end
    local problem = Problem(key, new.points)
    if problem then return nil, problem end
    return new
end

---------------------------------------------------------------------------
-- Your own talents
---------------------------------------------------------------------------

-- The game numbers talents in its own order, so they are matched by row and column.
local function EachOwn(tab, run)
    for i = 1, GetNumTalents(tab) do
        local _, _, tier, column, rank = GetTalentInfo(tab, i)
        for n, talent in ipairs(Trees(class)[tab].list) do
            if tier and talent.row == tier - 1 and talent.column == column - 1 then run(i, n, rank or 0) end
        end
    end
end

local function Import()
    local new = { class = class, points = { {}, {}, {} }, glyphs = {} }
    for tab = 1, 3 do EachOwn(tab, function(_, n, rank) new.points[tab][n] = rank end) end
    for socket = 1, 6 do
        local on, _, spell = GetGlyphSocketInfo(socket)
        for _, glyph in ipairs(UI.glyphs) do
            if on and spell and glyph.spell == spell then new.glyphs[glyph.id] = true end
        end
    end
    return new
end

-- Fills the game's own preview, so you can look at it once more and press its Learn button.
local function Preview()
    if plan.class ~= class then
        Print("this plan is for another class.")
        return
    end
    local missing, free = {}, UnitCharacterPoints("player")
    for tab = 1, 3 do
        local wrong
        EachOwn(tab, function(i, n, rank)
            local want = plan.points[tab][n] or 0
            if want < rank then wrong = true end
            if want > rank then missing[#missing + 1] = { tab, i, want - rank, Trees(class)[tab].list[n].row } end
        end)
        if wrong then
            Print("you have points in other talents. Reset your talents at a class trainer first.")
            return
        end
    end
    table.sort(missing, function(a, b) return a[4] < b[4] or a[4] == b[4] and (a[1] < b[1] or a[1] == b[1] and a[2] < b[2]) end)
    SetCVar("previewTalents", 1)
    TalentFrame_LoadUI()
    ResetGroupPreviewTalentPoints(false, GetActiveTalentGroup())
    for _, entry in ipairs(missing) do AddPreviewTalentPoints(entry[1], entry[2], entry[3], false, GetActiveTalentGroup()) end
    window:Hide()
    if not (rawget(_G, "PlayerTalentFrame") and PlayerTalentFrame:IsShown()) then ToggleTalentFrame() end
    Print(#missing == 0 and "you already have all of it." or "filled into the talent window, as far as your " .. free .. " free points go. Nothing is learned until you press Learn there.")
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------

local Refresh

local function Open(new)
    plan = new
    Refresh()
end

local function Tip(button)
    local talent, have = button.talent, plan.points[button.tree][button.number] or 0
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink("spell:" .. talent.spells[math.max(have, 1)])
    GameTooltip:AddLine("Rank " .. have .. " of " .. #talent.spells, 1, 0.82, 0)
    if have > 0 and have < #talent.spells then GameTooltip:AddLine("Click to see the next rank", 0.6, 0.6, 0.6) end
    if button.problem then GameTooltip:AddLine(button.problem, 1, 0.4, 0.4, true) end
    GameTooltip:Show()
end

local function TalentButton(t, i)
    local tree = trees[t]
    local button = tree.buttons[i]
    if button then return button end
    button = CreateFrame("Button", nil, tree)
    button:SetWidth(ICON)
    button:SetHeight(ICON)
    button.icon = button:CreateTexture(nil, "BORDER")
    button.icon:SetAllPoints(button)
    button.edge = button:CreateTexture(nil, "BACKGROUND")
    button.edge:SetPoint("TOPLEFT", -2, 2)
    button.edge:SetPoint("BOTTOMRIGHT", 2, -2)
    button.back = button:CreateTexture(nil, "ARTWORK")
    button.back:SetTexture(0, 0, 0, 0.85)
    button.back:SetWidth(22)
    button.back:SetHeight(12)
    button.back:SetPoint("BOTTOMRIGHT", 5, -5)
    button.count = UI.Label(button, "GameFontHighlightSmall", "CENTER")
    button.count:SetPoint("CENTER", button.back, "CENTER")
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button.tree, button.number = t, i
    button:SetFrameLevel(tree:GetFrameLevel() + 2)          -- above the lines
    button:SetScript("OnClick", function(self, mouse)
        self.problem = Change(t, i, mouse == "RightButton" and -1 or 1)
        PlaySound("igMainMenuOptionCheckBoxOn")
        Refresh()
        Tip(self)
        self.problem = nil
    end)
    button:SetScript("OnEnter", Tip)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tree.buttons[i] = button
    return button
end

local function Place(tree, talent)
    return 12 + talent.column * CELL, -26 - talent.row * CELL
end

local function DrawTree(t)
    local frame, tree = trees[t], Trees(plan.class)[t]
    SetShown(frame, tree)
    if not tree then return end
    local spent, lineCount = Spent(plan.points, t), 0
    frame.title:SetText(tree.name .. Color("ffffff", "  " .. spent))
    for i, name in ipairs({ "TopLeft", "TopRight", "BottomLeft", "BottomRight" }) do frame.back[i]:SetTexture("Interface\\TalentFrame\\" .. tree.back .. "-" .. name) end
    local function Line(x, y, width, height, lit)
        lineCount = lineCount + 1
        local line = frame.lines[lineCount]
        if not line then
            line = frame.over:CreateTexture(nil, "ARTWORK")
            frame.lines[lineCount] = line
        end
        if lit then line:SetTexture(1, 0.82, 0, 0.9) else line:SetTexture(0.45, 0.45, 0.45, 0.9) end
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
        line:SetWidth(width)
        line:SetHeight(height)
        line:Show()
    end
    for i, talent in ipairs(tree.list) do
        local button, have = TalentButton(t, i), plan.points[t][i] or 0
        local x, y = Place(tree, talent)
        local open = spent >= talent.row * Step(plan.class) and (not talent.needs or (plan.points[t][talent.needs] or 0) >= talent.rank) and (Total(plan.points) < Most(plan.class) or have > 0)
        button.talent = talent
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", x, y)
        button.icon:SetTexture((select(3, GetSpellInfo(talent.spells[1]))) or UI.UNKNOWN_ICON)
        button.icon:SetDesaturated(have == 0)
        button.icon:SetAlpha(have > 0 and 1 or open and 0.9 or 0.45)
        if have == #talent.spells then button.edge:SetTexture(1, 0.82, 0, 1) elseif have > 0 or open then button.edge:SetTexture(0.2, 0.9, 0.2, open and 1 or 0.7) else button.edge:SetTexture(0.3, 0.3, 0.3, 1) end
        button.count:SetText(Color(have == #talent.spells and "ffd100" or have > 0 and GREEN or open and "ffffff" or GRAY, have .. "/" .. #talent.spells))
        SetShown(button.count, have > 0 or open)
        SetShown(button.back, have > 0 or open)
        button:Show()
        if talent.needs then            -- a line from the talent it needs: sideways first, then down
            local fromX, fromY = Place(tree, tree.list[talent.needs])
            local lit = (plan.points[t][talent.needs] or 0) >= talent.rank
            local half = ICON / 2
            if fromX ~= x then Line(math.min(fromX, x) + half, fromY - half + 1, math.abs(fromX - x), 3, lit) end
            if fromY ~= y then Line(x + half - 1, fromY - (fromX == x and ICON or half), 3, fromY - y - (fromX == x and ICON or half), lit) end
        end
    end
    for i = #tree.list + 1, #frame.buttons do frame.buttons[i]:Hide() end
    for i = lineCount + 1, #frame.lines do frame.lines[i]:Hide() end
end

local function GlyphCount(kind)
    local count = 0
    for id in pairs(plan.glyphs) do count = count + (Glyph(id).kind == kind and 1 or 0) end
    return count
end

local function SideEntries()
    local entries = {}
    if side == "builds" then
        for name, code in pairs(db.builds) do entries[#entries + 1] = { build = name, code = code } end
        table.sort(entries, function(a, b) return string.lower(a.build) < string.lower(b.build) end)
        return entries
    end
    for _, kind in ipairs({ "major", "minor" }) do
        for _, glyph in ipairs(UI.glyphs) do
            if glyph.class == plan.class and glyph.kind == kind then entries[#entries + 1] = { glyph = glyph } end
        end
    end
    table.sort(entries, function(a, b)
        local x, y = a.glyph, b.glyph
        if (plan.glyphs[x.id] or false) ~= (plan.glyphs[y.id] or false) then return plan.glyphs[x.id] or false end
        if x.kind ~= y.kind then return x.kind == "major" end
        return x.name < y.name
    end)
    return entries
end

function Refresh()
    if not window:IsShown() then return end
    for t = 1, 3 do DrawTree(t) end
    local total, most = Total(plan.points), Most(plan.class)
    local level = IsPet(plan.class) and (total == 0 and 20 or total <= 16 and math.max(20, 16 + total * 4) or 80) or total == 0 and 10 or total + 9
    infoText:SetText(string.format("%s   %d of %d points, needs level %d", Color("ffd100", NAMES[plan.class]) .. "  " .. (IsPet(plan.class) and "" or Spent(plan.points, 1) .. "/" .. Spent(plan.points, 2) .. "/" .. Spent(plan.points, 3)), total, most, level)
        .. (IsPet(plan.class) and total > 16 and Color(GRAY, "  (needs Beast Mastery)") or ""))
    buttons.class.label:SetText("Class: " .. NAMES[plan.class])
    writing = true
    codeBox:SetText(Encode())
    writing = false
    UI.Mark(buttons.builds, side == "builds")
    UI.Mark(buttons.glyphs, side == "glyphs")
    buttons.glyphs.label:SetText(string.format("Glyphs %d+%d", GlyphCount("major"), GlyphCount("minor")))
    sideList.empty = side == "builds" and "No saved plans" or "No glyphs"
    sideList.Set(SideEntries(), true)
end

local function Load(text)
    local new, problem = Decode(text)
    if new then Open(new) else Print(problem) end
    return new
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateTree(t)
    local frame = CreateFrame("Frame", nil, window)
    frame:SetPoint("TOPLEFT", 12 + (t - 1) * (TREE + 6), -78)
    frame:SetWidth(TREE)
    frame:SetHeight(494)
    frame:SetBackdrop(UI.INSET)
    frame:SetBackdropColor(0, 0, 0, 0.8)
    frame:SetBackdropBorderColor(0.6, 0.55, 0.48)
    frame.buttons, frame.lines, frame.back = {}, {}, {}
    -- The game's own tree picture, in its four parts.
    for i, part in ipairs({ { 0, 0, 256, 256 }, { 256, 0, 64, 256 }, { 0, 256, 256, 128 }, { 256, 256, 64, 128 } }) do
        local texture = frame:CreateTexture(nil, "BORDER")
        local x, y = (TREE - 8) / 300, 486 / 331
        texture:SetPoint("TOPLEFT", 4 + part[1] * x, -4 - part[2] * y)
        texture:SetWidth(math.min(part[3], 300 - part[1]) * x)
        texture:SetHeight(math.min(part[4], 331 - part[2]) * y)
        texture:SetTexCoord(0, math.min(1, (300 - part[1]) / part[3]), 0, math.min(1, (331 - part[2]) / part[4]))
        texture:SetAlpha(0.55)
        frame.back[i] = texture
    end
    frame.over = CreateFrame("Frame", nil, frame)
    frame.over:SetAllPoints(frame)
    frame.over:SetFrameLevel(frame:GetFrameLevel() + 1)
    frame.title = UI.Label(frame.over, "GameFontNormal")
    frame.title:SetPoint("TOP", 0, -8)
    trees[t] = frame
end

local function CreateWindow()
    window = UI.Window(828, 612, db)
    buttons.class = UI.PutButton(window, "", 12, -30, 160)
    UI.Drop(buttons.class, function()
        local texts, current = {}, nil
        for i, key in ipairs(CLASSES) do
            texts[i] = NAMES[key]
            if key == plan.class then current = i end
        end
        return texts, current, function(number) Open({ class = CLASSES[number], points = { {}, {}, {} }, glyphs = {} }) end
    end)
    UI.PutButton(window, "My talents", 176, -30, 96, function() Open(Import()) end)
    UI.PutButton(window, "Clear", 276, -30, 70, function() Open({ class = plan.class, points = { {}, {}, {} }, glyphs = {} }) end)
    UI.PutButton(window, "Put into my talent window", 350, -30, 184, Preview)
    infoText = UI.Text(window, "GameFontHighlight", 14, -56, 580)
    for t = 1, 3 do CreateTree(t) end
    local left = 604
    UI.Text(window, "GameFontNormalSmall", left, -36, 200):SetText("Code, to copy or paste")
    codeBox = UI.Box(window, "Code", left, -50, 208, function(text) Load(text) end)
    codeBox:SetMaxLetters(300)
    codeBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    codeBox:SetScript("OnTextChanged", function(self)       -- pasted text loads at once
        if writing or not self:HasFocus() then return end
        local new = Decode(self:GetText() or "")
        if new and self:GetText() ~= Encode() then Open(new) end
    end)
    UI.PutButton(window, "Show to my group", left, -76, 208, function()
        local channel = GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY"
        if not channel then
            Print("you are not in a group.")
            return
        end
        SendChatMessage("TalentPlanner: " .. NAMES[plan.class] .. " " .. Spent(plan.points, 1) .. "/" .. Spent(plan.points, 2) .. "/" .. Spent(plan.points, 3), channel)
        SendChatMessage("/planner " .. Encode(), channel)
    end)
    buttons.builds = UI.PutButton(window, "My plans", left, -104, 102, function()
        side = "builds"
        Refresh()
    end)
    buttons.glyphs = UI.PutButton(window, "", left + 106, -104, 102, function()
        side = "glyphs"
        Refresh()
    end)
    sideList = UI.List(window, { left = left, top = -130, width = 208, rows = 13, height = 28, icon = true, pager = true, aged = true, rightWidth = 30,
        draw = function(row, entry)
            if entry.build then
                local shown = Decode(entry.code)
                row.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
                row.name:SetText(entry.build)
                row.text:SetText(shown and NAMES[shown.class] .. "  " .. Spent(shown.points, 1) .. "/" .. Spent(shown.points, 2) .. "/" .. Spent(shown.points, 3) or "")
            else
                local on = plan.glyphs[entry.glyph.id]
                row.icon:SetTexture(GetItemIcon(entry.glyph.id) or UI.UNKNOWN_ICON)
                row.name:SetText(on and Color(GREEN, entry.glyph.short) or entry.glyph.short)
                row.text:SetText(entry.glyph.kind .. ", level " .. entry.glyph.level)
                row.right:SetText(on and Color(GREEN, "on") or "")
            end
        end,
        click = function(entry, mouse)
            if entry.glyph then
                if plan.glyphs[entry.glyph.id] then
                    plan.glyphs[entry.glyph.id] = nil
                elseif GlyphCount(entry.glyph.kind) >= 3 then
                    Print("you can have 3 " .. entry.glyph.kind .. " glyphs.")
                else
                    plan.glyphs[entry.glyph.id] = true
                end
                Refresh()
            elseif mouse ~= "RightButton" then
                nameBox:SetText(entry.build)
                Load(entry.code)
            elseif UI.Confirm("delete the plan " .. entry.build) then
                db.builds[entry.build] = nil
                Refresh()
            end
        end,
        tip = function(entry)
            if entry.glyph then
                UI.ItemTip(entry.glyph.id)
            else
                GameTooltip:SetText(entry.build)
                GameTooltip:AddLine("Click to open it, right-click to delete it", 0.6, 0.6, 0.6)
            end
        end })
    nameBox = UI.Box(window, "Name", left, -530, 130, function() buttons.save.Run() end)
    nameBox:SetMaxLetters(30)
    buttons.save = UI.PutButton(window, "Save", left + 136, -530, 72, function() buttons.save.Run() end)
    function buttons.save.Run()
        local name = nameBox.Get()
        if name == "" then
            Print("type a name for this plan first.")
            return
        end
        db.builds[name] = Encode()
        side = "builds"
        Print("saved as " .. name .. ".")
        Refresh()
    end
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -14, 14)
    hint:SetText("Click adds a point, right-click takes one away.")
    window:SetScript("OnShow", function() Refresh() end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(TalentPlannerDB) ~= "table" then TalentPlannerDB = {} end
        db = TalentPlannerDB
        db.builds = db.builds or {}
        for i, line in ipairs(UI.glyphs) do
            local id, full, key, kind, spell, level = UI.Split(line)
            UI.glyphs[i] = { id = tonumber(id), name = full, short = string.gsub(full, "^Glyph of ", ""), class = key, kind = kind, spell = tonumber(spell), level = level }
        end
    elseif event == "PLAYER_LOGIN" then
        class = select(2, UnitClass("player"))
        plan.class = class
        CreateWindow()
        UI.Options(ADDON, "Plan talents and glyphs for any class and for hunter pets.", "/planner", db, {})
    end
end)

SLASH_TALENTPLANNER1 = "/planner"
SLASH_TALENTPLANNER2 = "/talentplanner"
SlashCmdList["TALENTPLANNER"] = function(msg)
    msg = UI.Trim(msg)
    if msg == "" then
        if not window:IsShown() and Total(plan.points) == 0 and plan.class == class then plan = Import() end
        SetShown(window, not window:IsShown())
    elseif string.lower(msg) == "center" then
        window.Center()
    elseif string.lower(msg) == "me" then
        plan = Import()
        window:Show()
        Refresh()
    elseif db.builds[msg] then
        window:Show()
        Load(db.builds[msg])
    elseif string.find(msg, "/", 1, true) then
        window:Show()
        Load(msg)
    else
        Print("/planner | me | CODE | NAME OF A PLAN | center")
    end
end
