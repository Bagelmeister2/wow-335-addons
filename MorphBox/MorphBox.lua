-- MorphBox: find a creature's look by name and wear it. For GMs, for 3.3.5a with AzerothCore.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local KINDS = { "All", "Beast", "Critter", "Demon", "Dragonkin", "Elemental", "Gas cloud", "Giant", "Humanoid", "Mechanical", "Mount", "Undead", "Other" }
local MOST_RECENT = 30

local db
local window, search, list, model, titleText, targetText, scaleBox, buttons = nil, nil, nil, nil, nil, nil, nil, {}
local looks = {}                        -- looks[kind] = list, unpacked when first needed
local byDisplay = {}
local kind, view, selected = 1, "all", nil
local core = CreateFrame("Frame")

local function Looks(name)
    if not looks[name] then
        looks[name] = {}
        for line in string.gmatch(UI.looks[name] or "", "[^\n]+") do
            local display, creature, title = string.match(line, "^(%d+)~(%d+)~(.*)$")
            local look = { display = tonumber(display), creature = tonumber(creature), name = title, kind = name, low = string.lower(title) }
            table.insert(looks[name], look)
            byDisplay[look.display] = look
        end
        UI.looks[name] = nil
    end
    return looks[name]
end

local function Each(run)
    for i = 2, #KINDS do
        if kind == 1 or kind == i then
            for _, look in ipairs(Looks(KINDS[i])) do run(look) end
        end
    end
end

local function Target()
    if not UnitExists("target") then return "you" end
    return UnitIsUnit("target", "player") and "you" or UnitName("target")
end

local function Refresh(keep)
    if not window:IsShown() then return end
    local words, shown = search.Words(), {}
    local id = #words == 1 and tonumber(words[1])
    local function Fits(look)
        if id then return look.display == id or look.creature == id end
        for _, word in ipairs(words) do
            if not string.find(look.low, word, 1, true) then return false end
        end
        return true
    end
    if view == "all" then
        Each(function(look) if Fits(look) then shown[#shown + 1] = look end end)
        if kind == 1 then table.sort(shown, function(a, b) return a.low < b.low or a.low == b.low and a.display < b.display end) end
    else
        for i = 2, #KINDS do Looks(KINDS[i]) end
        if view == "recent" then
            for _, display in ipairs(db.recent) do shown[#shown + 1] = byDisplay[display] end
        else
            for display in pairs(db.favorites) do shown[#shown + 1] = byDisplay[display] end
            table.sort(shown, function(a, b) return a.low < b.low or a.low == b.low and a.display < b.display end)
        end
        for i = #shown, 1, -1 do
            if not Fits(shown[i]) or kind > 1 and shown[i].kind ~= KINDS[kind] then table.remove(shown, i) end
        end
    end
    buttons.kind.label:SetText("Kind: " .. KINDS[kind])
    for _, name in ipairs({ "all", "favorites", "recent" }) do UI.Mark(buttons[name], view == name) end
    list.empty = view == "favorites" and "Right-click a look to keep it here" or view == "recent" and "Nothing used yet" or "No looks like that"
    list.Set(shown, keep)
    targetText:SetText("Changes: " .. Color("ffd100", Target()))
    titleText:SetText(selected and selected.name or "Pick a look from the list")
    model.Look(selected and selected.creature or nil)
end

local function Pick(look)
    selected = look
    Refresh(true)
end

local function Use(command)
    if not selected then
        Print("pick a look from the list first.")
        return
    end
    UI.Command(command .. " " .. selected.display)
    for i = #db.recent, 1, -1 do
        if db.recent[i] == selected.display then table.remove(db.recent, i) end
    end
    table.insert(db.recent, 1, selected.display)
    db.recent[MOST_RECENT + 1] = nil
end

local function CreateWindow()
    window = UI.Window(720, 500, db)
    search = UI.Search(window, "Name or number", 170, function() Refresh() end)
    buttons.all = UI.PutButton(window, "All looks", 12, -32, 90, function()
        view = "all"
        Refresh()
    end)
    buttons.favorites = UI.PutButton(window, "Favorites", 106, -32, 90, function()
        view = "favorites"
        Refresh()
    end)
    buttons.recent = UI.PutButton(window, "Recent", 200, -32, 90, function()
        view = "recent"
        Refresh()
    end)
    buttons.kind = UI.PutButton(window, "", 12, -56, 184)
    UI.Drop(buttons.kind, function()
        return KINDS, kind, function(number)
            kind = number
            Refresh()
        end
    end)
    UI.PutButton(window, "Surprise me", 200, -56, 110, function()
        local shown = list.entries
        if #shown > 0 then Pick(shown[math.random(#shown)]) end
    end)
    list = UI.List(window, { left = 12, top = -84, width = 376, rows = 20, height = 18, pager = true, aged = true, rightWidth = 110,
        selected = function(entry) return entry == selected end,
        draw = function(row, entry)
            row.name:SetText((db.favorites[entry.display] and Color("ffd100", "* ") or "") .. entry.name)
            row.right:SetText(Color("9d9d9d", entry.kind .. "  " .. entry.display))
        end,
        click = function(entry, mouse)
            if mouse == "RightButton" then
                db.favorites[entry.display] = not db.favorites[entry.display] or nil
                Refresh(true)
            else
                Pick(entry)
            end
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name)
            GameTooltip:AddLine("Look " .. entry.display .. ", worn by creature " .. entry.creature, 1, 1, 1)
            GameTooltip:AddLine("Right-click to add or remove a favorite", 0.6, 0.6, 0.6)
        end })
    UI.Panel(window, 400, -56, 308, 250)
    model = UI.Creature(window, 404, -60, 300, 242)
    titleText = UI.Text(window, "GameFontNormalLarge", 402, -314, 306)
    titleText:SetHeight(18)
    targetText = UI.Text(window, nil, 402, -336, 306)
    UI.PutButton(window, "Change the look", 400, -356, 151, function() Use("morph target") end, 24)
    UI.PutButton(window, "Back to normal", 557, -356, 151, function() UI.Command("morph reset") end, 24)
    UI.PutButton(window, "Ride it", 400, -386, 151, function() Use("modify mount") end, 24)
    UI.PutButton(window, "Get off", 557, -386, 151, function() UI.Command("dismount") end, 24)
    UI.Text(window, nil, 402, -423):SetText("Size, 0.1 to 10")
    scaleBox = UI.Box(window, "Scale", 494, -418, 57, function() buttons.scale:GetScript("OnClick")(buttons.scale) end)
    scaleBox:SetText("1")
    buttons.scale = UI.PutButton(window, "Set size", 557, -416, 151, function()
        local size = tonumber(scaleBox.Get())
        if size and size >= 0.1 and size <= 10 then UI.Command("modify scale " .. size) else Print("the size must be from 0.1 to 10.") end
    end, 24)
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -14, 14)
    hint:SetText("Sends .morph and .modify commands. Your account needs the rights.")
    window:SetScript("OnShow", function() Refresh() end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(MorphBoxDB) ~= "table" then MorphBoxDB = {} end
        db = MorphBoxDB
        db.favorites, db.recent = db.favorites or {}, db.recent or {}
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        UI.Options(ADDON, "Find a creature's look by name and wear it. For GMs.", "/morph", db, {})
        core:RegisterEvent("PLAYER_TARGET_CHANGED")
    elseif window:IsShown() then
        targetText:SetText("Changes: " .. Color("ffd100", Target()))
    end
end)

SLASH_MORPHBOX1 = "/morph"
SLASH_MORPHBOX2 = "/morphbox"
SlashCmdList["MORPHBOX"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "" then
        SetShown(window, not window:IsShown())
    elseif msg == "center" then
        window.Center()
    elseif msg == "reset" then
        UI.Command("morph reset")
    else
        window:Show()
        view, kind = "all", 1
        search:SetText(msg)
        Refresh()
    end
end
