-- PlayerCard: everything about one player, with buttons to help them, for 3.3.5a and AzerothCore.
--
-- The window types GM commands for you. The server still decides whether your
-- account may use them.

local ADDON, UI = ...
local WIDTH, HEIGHT = 620, 430
local Color, Print = UI.Color, UI.Print
local LISTEN_SECONDS = 3
local GEAR_SLOTS = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }

local db
local window, nameText, infoText, serverList, nameBox, levelBox, goldBox, placeBox, messageBox, historyList
local player                -- the name on the card
local server = {}           -- lines of the server's answer
local listenUntil = 0
local gear                  -- item level and empty slots, once inspected

---------------------------------------------------------------------------
-- What is known about the player
---------------------------------------------------------------------------

local function Unit()
    if UnitExists("target") and UnitIsPlayer("target") and UnitName("target") == player then return "target" end
    if UnitName("player") == player then return "player" end
end

local function ReadGear(unit)
    local total, count, missing, unseen = 0, 0, 0, false
    for _, slot in ipairs(GEAR_SLOTS) do
        local link = GetInventoryItemLink(unit, slot)
        if link then
            local _, _, _, level, _, _, _, _, place = GetItemInfo(link)
            if level then
                total, count = total + level, count + 1
                if slot == 16 and place == "INVTYPE_2HWEAPON" and not GetInventoryItemLink(unit, 17) then total, count = total + level, count + 1 end
            else
                unseen = true
            end
        else
            missing = missing + 1
        end
    end
    if count == 0 then return nil end
    return { level = total / count, missing = missing, unseen = unseen }
end

local function Draw()
    UI.SetShown(nameText, player)
    if not player then
        infoText:SetText("Select a player and type /card, or type a name below.")
        serverList.Set({})
        historyList.Set(db.history)
        return
    end
    local unit, lines = Unit(), {}
    if unit then
        local _, class = UnitClass(unit)
        local color = RAID_CLASS_COLORS[class] or { r = 1, g = 1, b = 1 }
        nameText:SetText(player)
        nameText:SetTextColor(color.r, color.g, color.b)
        lines[1] = "Level " .. UnitLevel(unit) .. " " .. (UnitRace(unit) or "") .. " " .. (UnitClass(unit) or "")
        local guild, rank = GetGuildInfo(unit)
        if guild then lines[#lines + 1] = "<" .. guild .. "> " .. (rank or "") end
        lines[#lines + 1] = UnitIsDeadOrGhost(unit) and Color("ff6060", "Dead") or string.format("Health %d of %d", UnitHealth(unit), UnitHealthMax(unit))
        if gear then
            lines[#lines + 1] = string.format("Average item level %.0f%s", gear.level, gear.unseen and " (still loading)" or "")
        else
            lines[#lines + 1] = "Gear: too far away to inspect"
        end
    else
        nameText:SetText(player)
        nameText:SetTextColor(1, 0.82, 0)
        lines[1] = "Not your target. Buttons still work by name."
    end
    infoText:SetText(table.concat(lines, "\n"))
    serverList.empty = "No answer yet"
    serverList.Set(server, true)
    historyList.Set(db.history, true)
end

local function Ask()
    wipe(server)
    listenUntil = GetTime() + LISTEN_SECONDS
    UI.Command("pinfo " .. player)
end

local function Inspect()
    gear = nil
    local unit = Unit()
    if not unit then return end
    if unit == "player" then
        gear = ReadGear(unit)
    elseif CanInspect(unit) and CheckInteractDistance(unit, 1) then
        NotifyInspect(unit)
        gear = ReadGear(unit)
    end
end

local function Open(name)
    player = name
    for i = #db.history, 1, -1 do
        if db.history[i] == name then table.remove(db.history, i) end
    end
    table.insert(db.history, 1, name)
    db.history[9] = nil
    window:Show()
    Inspect()
    Ask()
    Draw()
end

-- The answer to .pinfo holds an email and an IP address. They are left out unless you ask for them.
local function OnSystem(text)
    if GetTime() > listenUntil or not window:IsShown() then return end
    text = string.gsub(string.gsub(string.gsub(text, "|c%x%x%x%x%x%x%x%x", ""), "|r", ""), "|H.-|h(.-)|h", "%1")
    text = UI.Trim((string.gsub(text, "^[%s|\194\166¦%-]+", "")))
    local lower = string.lower(text)
    if text == "" or not db.private and (string.find(lower, "email", 1, true) or string.find(lower, "last ip", 1, true)
        or string.find(text, "%d+%.%d+%.%d+%.%d+") or string.find(text, "%S+@%S+")) then
        return
    end
    if #server < 30 then server[#server + 1] = text end
    Draw()
end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------

local function Do(command, ask)
    if not player then
        Print("open a player's card first.")
        return
    end
    if ask and not UI.Confirm(ask .. " " .. player) then return end
    UI.Command((string.gsub(command, "%%n", function() return player end)))
end

-- These act on whoever is selected, so the card must be about your target.
local function DoTarget(command, ask)
    if Unit() ~= "target" then
        Print("select " .. (player or "the player") .. " first. This command works on your target.")
        return
    end
    Do(command, ask)
end

local BUTTONS = {
    { "Go to", "appear %n" }, { "Bring here", "summon %n" }, { "Send back", "recall %n" },
    { "Revive", "revive %n" }, { "Repair gear", "gear repair %n" }, { "Clear cooldowns", "cooldown", nil, true },
    { "End combat", "combatstop %n" }, { "Freeze", "freeze %n" }, { "Unfreeze", "unfreeze %n" },
    { "To their inn", "teleport name %n $home" }, { "Reset talents", "reset talents %n", "reset the talents of" }, { "Disconnect", "kick %n", "disconnect" },
}

local function SetLevel()
    local level = tonumber(levelBox.Get())
    if not level or level < 1 or level > 80 or level % 1 ~= 0 then
        Print("the level must be from 1 to 80.")
        return
    end
    Do("character level %n " .. level, "set level " .. level .. " for")
end

local function MailGold()
    local gold = tonumber(goldBox.Get())
    if not gold or gold < 1 or gold > 200000 or gold % 1 ~= 0 then
        Print("the gold must be from 1 to 200000.")
        return
    end
    Do('send money %n "A gift" "Enjoy!" ' .. gold .. "g", "mail " .. gold .. " gold to")
end

local function Teleport()
    local place = placeBox.Get()
    if place == "" or string.find(place, "%s") then
        Print("type a teleport name without spaces, such as Dalaran. /ports lists them.")
        return
    end
    Do("teleport name %n " .. place)
end

local function Message()
    local text = messageBox.Get()
    if text == "" then return end
    Do("send message %n " .. string.gsub(text, "%%", ""))
    messageBox:SetText("")
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    UI.Panel(window, 12, -36, 280, 92, true)
    nameText = UI.Text(window, "GameFontNormalLarge", 16, -40, 270)
    nameText:SetHeight(18)
    infoText = UI.Lines(window, nil, 16, -62, 270, 64)
    serverList = UI.List(window, { left = 12, top = -160, width = 280, rows = 13, height = 16, rightWidth = 5,
        draw = function(row, entry) row.name:SetText(entry) end,
        tip = function(entry) GameTooltip:AddLine(entry, 1, 1, 1, true) end })
    UI.Text(window, "GameFontNormalSmall", 12, -142):SetText("The server says")
    UI.PutButton(window, "Refresh", 212, -138, 80, function()
        if player then
            Inspect()
            Ask()
            Draw()
        end
    end, 18)

    local left = 306
    for i, entry in ipairs(BUTTONS) do
        local command, ask, target = entry[2], entry[3], entry[4]
        UI.PutButton(window, entry[1], left + (i - 1) % 3 * 102, -34 - math.floor((i - 1) / 3) * 26, 98, function()
            (target and DoTarget or Do)(command, ask)
        end, 22)
    end
    local function Row(y, label, name, width, button, onClick)
        UI.Text(window, "GameFontNormalSmall", left, y - 4):SetText(label)
        local box = UI.Box(window, name, left + 62, y, width, onClick)
        UI.PutButton(window, button, left + 68 + width, y, 232 - width, onClick)
        return box
    end
    levelBox = Row(-148, "Level", "Level", 60, "Set level", SetLevel)
    goldBox = Row(-174, "Gold", "Gold", 60, "Mail gold", MailGold)
    placeBox = Row(-200, "Place", "Place", 130, "Teleport", Teleport)
    messageBox = Row(-226, "Message", "Message", 160, "Send", Message)
    messageBox:SetMaxLetters(200)

    UI.Text(window, "GameFontNormalSmall", left, -258):SetText("Recent players")
    historyList = UI.List(window, { left = left + 4, top = -276, width = 296, rows = 8, height = 16, rightWidth = 5,
        selected = function(entry) return entry == player end,
        draw = function(row, entry) row.name:SetText(entry) end,
        click = function(entry) Open(entry) end })
    UI.Text(window, "GameFontNormalSmall", 12, -396):SetText("Name")
    local function OpenTyped()
        local name = nameBox.Get()
        if string.find(name, "^[^%s%d%p]+$") then Open(string.upper(string.sub(name, 1, 1)) .. string.lower(string.sub(name, 2))) end
    end
    nameBox = UI.Box(window, "Name", 50, -392, 150, OpenTyped)
    UI.PutButton(window, "Open", 212, -392, 80, OpenTyped)
    window:SetScript("OnShow", Draw)
end

local core = CreateFrame("Frame")
core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= ADDON then return end
        if type(PlayerCardDB) ~= "table" then PlayerCardDB = {} end
        db = PlayerCardDB
        db.history = db.history or {}
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        UI.Options(ADDON, "One player's details, with buttons to help them. Needs a GM account.", "/card", db,
            { { "Show email and IP address in the server's answer", "private", "private" }, { "Open for the player I select, while the window is open", "follow", "follow" } })
        core:RegisterEvent("CHAT_MSG_SYSTEM")
        core:RegisterEvent("PLAYER_TARGET_CHANGED")
        core:RegisterEvent("INSPECT_TALENT_READY")
    elseif event == "CHAT_MSG_SYSTEM" then
        OnSystem(arg)
    elseif event == "PLAYER_TARGET_CHANGED" then
        if not window:IsShown() then return end
        if db.follow and UnitExists("target") and UnitIsPlayer("target") and UnitName("target") ~= player then
            Open((UnitName("target")))
        else
            Inspect()
            Draw()
        end
    elseif event == "INSPECT_TALENT_READY" and window:IsShown() and Unit() == "target" then
        gear = ReadGear("target")
        Draw()
    end
end)

SLASH_PLAYERCARD1 = "/card"
SLASH_PLAYERCARD2 = "/playercard"
SlashCmdList["PLAYERCARD"] = function(msg)
    msg = UI.Trim(msg)
    local command = string.lower(msg)
    if command == "center" then
        window.Center()
    elseif command == "private" or command == "follow" then
        db[command] = not db[command]
        Print((command == "private" and "email and IP address " or "following your target ") .. (db[command] and "on." or "off."))
    elseif msg ~= "" then
        if string.find(msg, "^[^%s%d%p]+$") then
            Open(string.upper(string.sub(msg, 1, 1)) .. string.lower(string.sub(msg, 2)))
        else
            Print("type one character name.")
        end
    elseif window:IsShown() then
        window:Hide()
    elseif UnitExists("target") and UnitIsPlayer("target") then
        Open((UnitName("target")))
    else
        window:Show()
    end
end
