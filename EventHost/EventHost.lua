-- EventHost: run a small event for your players, for 3.3.5a and AzerothCore.
--
-- Gather people, bring them over, announce, count down, pick winners and hand
-- out prizes. The window types GM commands for you.

local ADDON, UI = ...
local WIDTH, HEIGHT = 700, 470
local Color, Print = UI.Color, UI.Print
local ROLL_SECONDS = 20
local MAIL_STACKS = 12          -- the most a letter can hold
local CHANNELS = { { "Whole server", "announce " }, { "Middle of the screen", "notify " }, { "My group" } }

local db
local window, list, addBox, textBox, itemBox, countBox, goldBox, statusText, channelButton, prizeText, scan
local core = CreateFrame("Frame")
local countdown, countAt        -- seconds left, and when the next one is due
local rollUntil                 -- /roll results are read until then
local rolls = {}

local function Status(text) statusText:SetText(text) end

---------------------------------------------------------------------------
-- The list of players: { name, picked, winner }
---------------------------------------------------------------------------

-- string.lower only knows A to Z, but names can also have letters such as É or Ж.
local function Lower(name)
    name = string.gsub(string.lower(name), "\195([\128-\150\152-\158])", function(letter) return "\195" .. string.char(string.byte(letter) + 32) end)
    name = string.gsub(name, "\208([\144-\159])", function(letter) return "\208" .. string.char(string.byte(letter) + 32) end)
    name = string.gsub(name, "\208([\160-\175])", function(letter) return "\209" .. string.char(string.byte(letter) - 32) end)
    return (string.gsub(name, "\208\129", "\209\145"))
end

local function Find(name)
    for i, entry in ipairs(db.players) do
        if Lower(entry.name) == Lower(name) then return entry, i end
    end
end

local function IsChecked(name)
    local entry = Find(name)
    return entry and entry.picked
end

local function Draw() list.Set(db.players, true) end

local function Add(name)
    if not string.find(name, "^[^%s%d%p]+$") or Find(name) then return false end
    db.players[#db.players + 1] = { name = string.upper(string.sub(name, 1, 1)) .. string.lower(string.sub(name, 2)), picked = true }
    return true
end

local function AddGroup()
    local added, raid = 0, GetNumRaidMembers()
    for i = 1, raid > 0 and raid or GetNumPartyMembers() do
        local unit = (raid > 0 and "raid" or "party") .. i
        local name = UnitName(unit)
        if name and not UnitIsUnit(unit, "player") and Add(name) then added = added + 1 end
    end
    Print(added .. " added from your group.")
    Draw()
end

local function AddTyped()
    local text = addBox.Get()
    for name in string.gmatch(text, "[^%s,;]+") do
        if not Add(name) then Print(name .. " is already on the list, or is not a name.") end
    end
    addBox:SetText("")
    Draw()
end

local function Picked(winners)
    local names = {}
    for _, entry in ipairs(db.players) do
        if winners and entry.winner or not winners and entry.picked then names[#names + 1] = entry.name end
    end
    return names
end

---------------------------------------------------------------------------
-- Commands for everyone who is checked
---------------------------------------------------------------------------

local function ForAll(command, ask)
    local names = Picked()
    if #names == 0 then
        Print("nobody is checked.")
        return
    end
    if ask and not UI.Confirm(ask .. " " .. #names .. " players") then return end
    local lines = {}
    for i, name in ipairs(names) do lines[i] = string.gsub(command, "%%n", function() return name end) end
    if UI.Command(unpack(lines)) then Status(string.format("Sending %d commands", #lines)) end
end

---------------------------------------------------------------------------
-- Talking and counting down
---------------------------------------------------------------------------

local function Say(text)
    local channel = CHANNELS[db.channel]
    if channel[2] then
        UI.Command(channel[2] .. text)
    elseif GetNumRaidMembers() > 0 then
        SendChatMessage(text, (IsRaidLeader() or IsRaidOfficer()) and "RAID_WARNING" or "RAID")
    elseif GetNumPartyMembers() > 0 then
        SendChatMessage(text, "PARTY")
    else
        Print("you are not in a group. " .. text)
    end
end

local function StopAll()
    local left = UI.StopCommands()
    countdown, rollUntil = nil, nil
    core:Hide()
    Status("Stopped" .. (left > 0 and ", " .. left .. " commands not sent" or ""))
end

local function StartCountdown(seconds)
    countdown, countAt = seconds, GetTime()
    core:Show()
end

local function FinishRolls()
    rollUntil = nil
    local best, winners = 0, {}
    for name, roll in pairs(rolls) do
        if IsChecked(name) and roll >= best then
            if roll > best then best, winners = roll, {} end
            winners[#winners + 1] = name
        end
    end
    for _, entry in ipairs(db.players) do entry.winner = false end
    if #winners == 0 then
        Say(next(rolls) and "Nobody on the list rolled." or "Nobody rolled.")
        Status("No winner")
        Draw()
        return
    end
    table.sort(winners)
    for _, name in ipairs(winners) do Find(name).winner = true end
    Say(table.concat(winners, " and ") .. (#winners > 1 and " tie" or " wins") .. " with " .. best .. "!")
    Status("Winner: " .. table.concat(winners, ", "))
    Draw()
end

core:Hide()
core:SetScript("OnUpdate", function(self)
    local now = GetTime()
    if countdown and now >= countAt then
        countAt = countAt + 1
        if countdown == 0 then
            Say("Go!")
            countdown = nil
            Status("Started")
        else
            -- Few enough lines that nobody is flooded.
            if countdown <= 5 or countdown == 10 or countdown % 30 == 0 then Say("Starting in " .. countdown .. " second" .. (countdown > 1 and "s" or "")) end
            Status("Countdown: " .. countdown)
            countdown = countdown - 1
        end
    end
    if rollUntil and now >= rollUntil then FinishRolls() end
    if not countdown and not rollUntil then self:Hide() end
end)

-- The client's own "%s rolls %d (%d-%d)" in the player's language, turned into a pattern.
local rollPattern = string.gsub(string.gsub(string.gsub(RANDOM_ROLL_RESULT, "([%(%)%-%+%.%[%]%*%?%^])", "%%%1"), "%%s", "(.+)"), "%%d", "(%%d+)")

local function OnSystem(text)
    if not rollUntil then return end
    local name, roll, low, high = string.match(text, "^" .. rollPattern .. "$")
    if name and low == "1" and high == "100" and not rolls[name] then      -- only the first roll counts
        rolls[name] = tonumber(roll)
        if IsChecked(name) then
            Status(name .. " rolled " .. roll)
        else
            Print(name .. " rolled " .. roll .. ", but is not " .. (Find(name) and "checked" or "on your list") .. ". It counts only if you change that before the time is up.")
        end
    end
end

local function StartRolls()
    if #Picked() == 0 then
        Print("nobody is checked, so nobody could win.")
        return
    end
    wipe(rolls)
    rollUntil = GetTime() + ROLL_SECONDS
    core:Show()
    Say("Type /roll now! You have " .. ROLL_SECONDS .. " seconds.")
end

local function RandomWinner()
    local names = Picked()
    if #names == 0 then
        Print("nobody is checked.")
        return
    end
    local lucky = names[math.random(#names)]
    for _, entry in ipairs(db.players) do entry.winner = entry.name == lucky end
    Say("The winner is " .. lucky .. "!")
    Status("Winner: " .. lucky)
    Draw()
end

---------------------------------------------------------------------------
-- Prizes, sent by mail so that full bags and offline players are no problem
---------------------------------------------------------------------------

local function ItemID()
    local text = itemBox.Get()
    return tonumber(string.match(text, "item:(%d+)") or string.match(text, "^%d+$"))
end

local function ShowPrize()
    local id = ItemID()
    local name = id and GetItemInfo(id)
    prizeText:SetText(id and (name or "Item " .. id .. " (not seen by your game yet)") or "")
end

-- The server refuses a letter with too many stacks.
local function FitsInLetter(id, count)
    if count <= MAIL_STACKS then return true end        -- fits even if the item does not stack
    local stack = select(8, GetItemInfo(id))
    if not stack then
        scan:SetOwner(UIParent, "ANCHOR_NONE")
        scan:SetHyperlink("item:" .. id)                -- makes the game ask the server
        Print("your game has not seen item " .. id .. " yet, so it is not known how many fit in a letter. Try again in a few seconds, or send at most " .. MAIL_STACKS .. ".")
    elseif count > stack * MAIL_STACKS then
        Print("a letter holds " .. MAIL_STACKS .. " stacks, so at most " .. stack * MAIL_STACKS .. " of these. Nothing was sent.")
    else
        return true
    end
end

local function GivePrize(winners)
    local names, id = Picked(winners), ItemID()
    local count, gold = tonumber(countBox.Get()) or 1, tonumber(goldBox.Get()) or 0
    if #names == 0 then
        Print(winners and "there is no winner yet. Use Roll-off or Random winner, or right-click a name." or "nobody is checked.")
        return
    end
    if itemBox.Get() ~= "" and not id then
        Print("type an item ID, or shift-click an item into the box.")
        return
    end
    if not id and gold == 0 then
        Print("enter an item or some gold.")
        return
    end
    if count < 1 or count > 1000 or count % 1 ~= 0 or gold < 0 or gold > 100000 or gold % 1 ~= 0 then
        Print("use 1 to 1000 items and up to 100000 gold.")
        return
    end
    if id and not FitsInLetter(id, count) then return end
    local what = (id and count .. " x " .. (GetItemInfo(id) or "item " .. id) or "") .. (id and gold > 0 and " and " or "") .. (gold > 0 and gold .. " gold" or "")
    if not UI.Confirm("mail " .. what .. " to " .. (#names > 4 and #names .. " players" or table.concat(names, ", "))) then return end
    local lines = {}
    for _, name in ipairs(names) do
        if id then lines[#lines + 1] = "send items " .. name .. ' "Event prize" "Thanks for playing!" ' .. id .. ":" .. count end
        if gold > 0 then lines[#lines + 1] = "send money " .. name .. ' "Event prize" "Thanks for playing!" ' .. gold .. "g" end
    end
    if UI.Command(unpack(lines)) then
        Status("Mailing prizes to " .. #names)
        Print("mailing " .. what .. " to " .. table.concat(names, ", ") .. ".")
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    scan = CreateFrame("GameTooltip", "EventHostScan", nil, "GameTooltipTemplate")
    window = UI.Window(WIDTH, HEIGHT, db)
    UI.Text(window, "GameFontNormalSmall", 12, -36):SetText("Players")
    list = UI.List(window, { left = 12, top = -54, width = 214, rows = 16, height = 20, pager = true, rightWidth = 60,
        selected = function(entry) return entry.picked end,
        draw = function(row, entry)
            row.name:SetText((entry.picked and Color("40ff40", "+ ") or "   ") .. entry.name)
            row.right:SetText(entry.winner and Color("ffd100", "Winner") or "")
        end,
        click = function(entry, mouse)
            if IsShiftKeyDown() then
                local _, i = Find(entry.name)
                table.remove(db.players, i)
            elseif mouse == "RightButton" then
                entry.winner = not entry.winner
            else
                entry.picked = not entry.picked
            end
            Draw()
        end,
        tip = function(entry)
            GameTooltip:SetText(entry.name)
            GameTooltip:AddLine("Click: check or uncheck", 1, 1, 1)
            GameTooltip:AddLine("Right-click: winner or not", 1, 1, 1)
            GameTooltip:AddLine("Shift-click: remove", 1, 1, 1)
        end })
    list.empty = "Nobody yet"
    addBox = UI.Box(window, "Add", 12, -414, 146, AddTyped)
    UI.PutButton(window, "Add", 166, -414, 60, AddTyped)
    UI.PutButton(window, "Add my group", 12, -438, 104, AddGroup)
    UI.PutButton(window, "Clear list", 122, -438, 104, function()
        if #db.players > 0 and UI.Confirm("clear the list of players") then
            wipe(db.players)
            Draw()
        end
    end)

    local left = 246
    local function Heading(y, text) UI.Text(window, "GameFontNormalSmall", left, y):SetText(text) end
    local function Buttons(y, ...)
        for i = 1, select("#", ...) do
            local entry = select(i, ...)
            UI.PutButton(window, entry[1], left + (i - 1) * 110, y, 106, entry[2], 22)
        end
    end
    UI.Panel(window, left - 4, -36, 444, HEIGHT - 82, true)
    Heading(-40, "Everyone who is checked")
    Buttons(-56, { "Bring here", function() ForAll("summon %n", "bring") end }, { "Send back", function() ForAll("recall %n", "send back") end },
        { "Revive", function() ForAll("revive %n") end }, { "Repair gear", function() ForAll("gear repair %n") end })
    Buttons(-82, { "Freeze", function() ForAll("freeze %n", "freeze") end }, { "Unfreeze", function() ForAll("unfreeze %n") end },
        { "End combat", function() ForAll("combatstop %n") end }, { "Invite", function()
            for _, name in ipairs(Picked()) do InviteUnit(name) end
        end })

    Heading(-118, "Talk to")
    channelButton = UI.PutButton(window, "", left + 60, -114, 150)
    UI.Drop(channelButton, function()
        return CHANNELS, db.channel, function(number)
            db.channel = number
            channelButton.label:SetText(CHANNELS[number][1])
        end
    end)
    channelButton.label:SetText(CHANNELS[db.channel][1])
    local function SayTyped()
        if textBox.Get() ~= "" then Say(textBox.Get()) end
    end
    textBox = UI.Box(window, "Text", left, -138, 350, SayTyped)
    textBox:SetMaxLetters(200)
    UI.PutButton(window, "Say", left + 356, -138, 80, SayTyped)
    Buttons(-164, { "Count from 5", function() StartCountdown(5) end }, { "Count from 10", function() StartCountdown(10) end },
        { "Count from 30", function() StartCountdown(30) end }, { "Count from 60", function() StartCountdown(60) end })

    Heading(-200, "Pick a winner")
    Buttons(-216, { "Roll-off", StartRolls }, { "Random winner", RandomWinner })

    Heading(-252, "Prize, by mail")
    UI.Text(window, nil, left, -272):SetText("Item")
    itemBox = UI.Box(window, "Item", left + 34, -268, 170)
    itemBox:SetScript("OnTextChanged", ShowPrize)
    UI.Text(window, nil, left + 214, -272):SetText("How many")
    countBox = UI.Box(window, "Count", left + 274, -268, 46)
    countBox:SetText("1")
    UI.Text(window, nil, left + 332, -272):SetText("Gold")
    goldBox = UI.Box(window, "Gold", left + 364, -268, 70)
    prizeText = UI.Text(window, "GameFontNormalSmall", left + 36, -292, 390)
    Buttons(-310, { "To the winner", function() GivePrize(true) end }, { "To everyone", function() GivePrize(false) end })
    local help = UI.Lines(window, "GameFontDisableSmall", left, -344, 430, 40)
    help:SetText("Shift-click an item to put it in the box. Everyone checked can win or get a prize. Prizes ask for a second click.")

    statusText = UI.Text(window, nil, left, -442, 300)
    local stop = UI.PutButton(window, "Stop everything", left + 310, -438, 126, StopAll, 22)
    window.stop = stop
    window:SetScript("OnShow", Draw)
    hooksecurefunc("ChatEdit_InsertLink", function(link)
        if link and itemBox:IsVisible() and itemBox:HasFocus() then
            itemBox:SetText(string.match(link, "item:(%d+)") or "")
        end
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= ADDON then return end
        if type(EventHostDB) ~= "table" then EventHostDB = {} end
        db = EventHostDB
        db.players, db.channel = db.players or {}, db.channel or 3
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        UI.Options(ADDON, "Run an event: gather, announce, roll and hand out prizes. Needs a GM account.", "/host", db, {})
        core:RegisterEvent("CHAT_MSG_SYSTEM")
    elseif event == "CHAT_MSG_SYSTEM" then
        OnSystem(arg)
    end
end)

SLASH_EVENTHOST1 = "/host"
SLASH_EVENTHOST2 = "/eventhost"
SlashCmdList["EVENTHOST"] = function(msg)
    msg = string.lower(UI.Trim(msg))
    if msg == "center" then
        window.Center()
    elseif msg == "stop" then
        StopAll()
    else
        UI.SetShown(window, not window:IsShown())
    end
end
