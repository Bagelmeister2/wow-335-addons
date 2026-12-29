-- EventBoard: world events, when they run and what they bring, for 3.3.5a.
--
-- Times are worked out from AzerothCore's own schedule. A GM can also ask the
-- server which events are running, and start or stop them.

local ADDON = "EventBoard"
local WIDTH, HEIGHT = 800, 470
local SIDE, LIST, DETAIL = 130, 340, 300        -- column widths
local TOP = -56
local ROWS, ROW_HEIGHT = 19, 20
local LINES, LINE_HEIGHT = 20, 15
local SOON_DAYS = 60                -- how far "Coming up" looks ahead
local REMIND_MINUTES = 10
local CONFIRM_SECONDS = 4
local LIVE_SECONDS = 600            -- how long the server's answer is trusted
local GROUPS = { "Holidays", "Battlegrounds", "Contests", "Small events", "Arena seasons", "Story events" }
local VIEWS = { "On now", "Coming up", "Favorites", "Holidays", "Battlegrounds", "Contests", "Small events", "Arena seasons", "Story events" }
local GOLD, GREEN, GRAY, BLUE, RED = "ffd100", "40ff40", "9d9d9d", "60c0ff", "ff6060"
local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }

local db
local events, byID = {}, {}
local window, searchBox, titleText, pageText, clockText, lineText, startButton, stopButton
local viewButtons, rows, lineRows = {}, {}, {}
local view = "On now"
local results, lines = {}, {}
local offset, lineOffset = 0, 0
local selected
local live, liveAt                  -- what the server said is running, and when
local listening                     -- until when replies to .event activelist are read
local refreshAt, checkAt
local sure, sureUntil
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffEventBoard|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

---------------------------------------------------------------------------
-- Time, in minutes since 1 January 2000 by the server's clock
---------------------------------------------------------------------------

local function Days(year, month, day)
    -- Counts March as the first month, so a leap day comes last.
    if month <= 2 then year, month = year - 1, month + 12 end
    return 365 * year + math.floor(year / 4) - math.floor(year / 100) + math.floor(year / 400)
        + math.floor((153 * (month - 3) + 2) / 5) + day - 730426
end

local function FromDays(days)
    local year = 2000 + math.floor(days / 366)
    while Days(year + 1, 1, 1) <= days do year = year + 1 end
    local month = 12
    while Days(year, month, 1) > days do month = month - 1 end
    return year, month, days - Days(year, month, 1) + 1
end

local function Now()
    local _, month, day, year = CalendarGetDate()
    local hour, minute = GetGameTime()
    return Days(year, month, day) * 1440 + hour * 60 + minute
end

local function DateText(when, withTime)
    local year, month, day = FromDays(math.floor(when / 1440))
    local clock = when % 1440
    return day .. " " .. MONTHS[month] .. " " .. year .. (withTime and string.format(", %d:%02d", math.floor(clock / 60), clock % 60) or "")
end

local function Span(minutes)
    if minutes >= 2880 then return math.floor(minutes / 1440 + 0.5) .. " days" end
    if minutes >= 120 then return math.floor(minutes / 60 + 0.5) .. " hours" end
    return minutes == 1 and "1 minute" or minutes .. " minutes"
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------

local function Load()
    for number, line in ipairs(EventBoardEvents) do
        local f, n = {}, 0
        for field in string.gmatch(line .. "~", "([^~]*)~") do
            n = n + 1
            f[n] = field
        end
        local event = { id = tonumber(f[1]), name = f[2], group = tonumber(f[3]), who = f[5] or "", quests = f[6] or "" }
        local kind, length, rest = string.match(f[4], "^(%a);?(%d*);?(.*)$")
        event.kind, event.length = kind, tonumber(length)
        if kind == "h" then
            event.starts = {}
            for day in string.gmatch(rest, "%d+") do event.starts[#event.starts + 1] = tonumber(day) * 1440 end
        elseif kind == "t" then
            local start, every, stop = string.match(rest, "^(%d+);(%d+);(%d*)$")
            event.start, event.every, event.stop = tonumber(start), tonumber(every), tonumber(stop)
        end
        events[number] = event
        byID[event.id] = event
    end
    EventBoardEvents = nil
end

-- Returns whether it should be running at a time, and when that changes.
local function Schedule(event, now)
    if event.kind == "h" then
        for _, start in ipairs(event.starts) do
            if now < start then return false, start end
            if now < start + event.length then return true, start + event.length end
        end
    elseif event.kind == "t" then
        if now < event.start then return false, event.start end
        if not event.stop or now < event.stop then
            local part = (now - event.start) % event.every
            if part < event.length then
                local ends = now - part + event.length
                return true, event.stop and math.min(ends, event.stop) or ends
            end
            local start = now - part + event.every
            if not event.stop or start < event.stop then return false, start end
        end
    end
    return false, nil
end

local function LiveKnown() return live and GetTime() - liveAt < LIVE_SECONDS end

-- The server's answer wins over the schedule while it is fresh.
local function Running(event, now)
    local on, changes = Schedule(event, now)
    if LiveKnown() then
        if live[event.id] then return true, on and changes or nil, not on end
        return false, not on and changes or nil, on
    end
    return on, changes
end

---------------------------------------------------------------------------
-- Asking and telling the server (GM only)
---------------------------------------------------------------------------

local function Send(command) SendChatMessage(command, "SAY") end

local function Ask()
    live, liveAt = {}, GetTime()
    listening = GetTime() + 5
    Send(".event activelist")
end

-- "2 - [Winter Veil] [active]", with the name as a gameevent link
local function ReadReply(text)
    if not listening or GetTime() > listening then return end
    local id = string.match(text, "Hgameevent:(%d+)|h")
    if id then
        live[tonumber(id)] = true
        refreshAt = GetTime() + 0.2
    end
end

local function Change(verb)
    local event = selected
    if not event then return end
    local key = verb .. event.id
    if sure ~= key or GetTime() > sureUntil then
        sure, sureUntil = key, GetTime() + CONFIRM_SECONDS
        Print("this " .. (verb == "start" and "starts " or "stops ") .. event.name .. " for everyone on the server. Click again within "
            .. CONFIRM_SECONDS .. " seconds.")
        return
    end
    sure = nil
    Send(".event " .. verb .. " " .. event.id)
    checkAt = GetTime() + 1.5       -- then ask what is running
end

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local function Fill(frame, r, g, b, a)
    local texture = frame:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints(frame)
    texture:SetTexture(r, g, b, a)
    return texture
end

local function Label(parent, template, justify)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    label:SetJustifyH(justify or "LEFT")
    return label
end

local function MakeButton(parent, width, height, text, onClick, justify)
    local button = CreateFrame("Button", nil, parent)
    button:SetWidth(width)
    button:SetHeight(height)
    button.bg = Fill(button, 0.16, 0.24, 0.33, 1)
    button.label = Label(button, nil, justify or "CENTER")
    button.label:SetPoint("LEFT", 4, 0)
    button.label:SetPoint("RIGHT", -4, 0)
    button.label:SetHeight(12)
    button.label:SetText(text)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(self) self.label:SetAlpha(0.7) end)
    button:SetScript("OnLeave", function(self) self.label:SetAlpha(1) end)
    return button
end

local function Mark(button, active)
    if active then button.bg:SetTexture(0.25, 0.38, 0.52, 1) else button.bg:SetTexture(0.12, 0.15, 0.19, 1) end
end

---------------------------------------------------------------------------
-- Contents
---------------------------------------------------------------------------

local function StatusText(event, now)
    local on, changes, odd = Running(event, now)
    if on then return Color(GREEN, changes and Span(changes - now) .. " left" or odd and "on, started by hand" or "on") end
    if changes then return Color(changes - now < 1440 and GOLD or "ffffff", "in " .. Span(changes - now)) end
    if odd then return Color(RED, "not running") end
    return Color(GRAY, event.kind == "m" and "by GM or script" or "over")
end

local function Collect(now)
    wipe(results)
    local text = string.lower(Trim(searchBox:GetText()))
    for _, event in ipairs(events) do
        local on, changes = Running(event, now)
        local match
        if text ~= "" then
            match = tostring(event.id) == text or string.find(string.lower(event.name), text, 1, true)
                or string.find(string.lower(event.quests), text, 1, true)
        elseif view == "On now" then match = on
        elseif view == "Coming up" then match = not on and changes and changes - now <= SOON_DAYS * 1440 and event.group <= 3
        elseif view == "Favorites" then match = db.favorites[event.id]
        else match = GROUPS[event.group] == view end
        if match then results[#results + 1] = { event = event, on = on, changes = changes or 1e9 } end
    end
    table.sort(results, function(a, b)
        if view == "On now" and text == "" and a.event.group ~= b.event.group then return a.event.group < b.event.group end
        if a.on ~= b.on then return a.on end
        if a.changes ~= b.changes then return a.changes < b.changes end
        return a.event.id < b.event.id
    end)
    return text ~= "" and "Search results" or view
end

local function BuildLines(now)
    wipe(lines)
    local function Add(text, quest) lines[#lines + 1] = { text = text, quest = quest } end
    local event = selected
    if not event then
        Add("Pick an event.")
        Add(Color(GRAY, "Right-click one to make it a favorite. You get"))
        Add(Color(GRAY, "a reminder " .. REMIND_MINUTES .. " minutes before a favorite starts."))
        return
    end
    Add(Color(GOLD, event.name) .. Color(GRAY, "  event " .. event.id))
    Add(StatusText(event, now))
    if event.kind == "m" then
        Add("Has no schedule. A GM or a script starts it.")
    else
        Add("Lasts " .. Span(event.length) .. (event.kind == "t" and ", every " .. Span(event.every) or ""))
        local at, shown = now, 0
        local on, changes = Schedule(event, at)
        if on then
            Add("Ends " .. DateText(changes, event.kind == "t"))
            at = changes
        end
        for _ = 1, 12 do          -- some runs end the moment the next begins
            if shown == 3 then break end
            local running, start = Schedule(event, at)
            if running then start, at = nil, start      -- starts again the moment it ends
            elseif start then
                shown = shown + 1
                Add((shown == 1 and "Next: " or "Then: ") .. DateText(start, event.kind == "t"))
                at = start + event.length
            else break end
        end
    end
    if event.who ~= "" then Add(Color(GOLD, "Who comes")) end
    for text in string.gmatch(event.who, "[^%^]+") do
        local kind, name, title, where = string.match(text .. "```", "^([^`]*)`([^`]*)`([^`]*)`([^`]*)")
        if kind == "m" then Add(Color(GRAY, "  and " .. name .. " more"))
        else
            Add("  " .. name .. (where ~= "" and Color(BLUE, "  " .. where) or "") .. (title ~= "" and Color(GRAY, "  " .. title) or ""))
        end
    end
    if event.quests ~= "" then
        local _, count = string.gsub(event.quests, "%^", "")
        Add(Color(GOLD, "Quests (" .. count + 1 .. ")"))
    end
    for text in string.gmatch(event.quests, "[^%^]+") do
        local id, name, where = string.match(text .. "``", "^(%d+)`([^`]*)`([^`]*)")
        Add("  " .. name .. (where ~= "" and Color(BLUE, "  " .. where) or ""), tonumber(id))
    end
end

local function DrawLines()
    lineOffset = math.max(0, math.min(lineOffset, #lines - LINES))
    for i, row in ipairs(lineRows) do
        local line = lines[lineOffset + i]
        row.line = line
        if line then
            row.label:SetText(line.text)
            row.bg:SetAlpha(line.quest and rawget(_G, "QuestFinderWindow") and 1 or 0)
        end
        SetShown(row, line)
    end
    lineText:SetText(#lines > LINES and string.format("%d-%d of %d  (scroll)", lineOffset + 1, math.min(lineOffset + LINES, #lines), #lines) or "")
end

local function Refresh()
    local now = Now()
    titleText:SetText(Collect(now))
    if offset >= #results then offset = 0 end
    for i, button in ipairs(viewButtons) do Mark(button, VIEWS[i] == view and Trim(searchBox:GetText()) == "") end
    for i, row in ipairs(rows) do
        local entry = results[offset + i]
        row.event = entry and entry.event
        if entry then
            row.label:SetText((db.favorites[entry.event.id] and Color(GOLD, "* ") or "") .. entry.event.name)
            row.right:SetText(StatusText(entry.event, now))
            Mark(row, entry.event == selected)
        end
        SetShown(row, entry)
    end
    pageText:SetText(#results == 0 and "Nothing to show"
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    clockText:SetText("Server time " .. DateText(now, true) .. "\n"
        .. (LiveKnown() and Color(GREEN, "Checked with the server") or "Worked out from the schedule"))
    SetShown(startButton, selected)
    SetShown(stopButton, selected)
    BuildLines(now)
    DrawLines()
end

local function Turn(pages)
    local new = offset + pages * ROWS
    if new >= 0 and new < #results then
        offset = new
        Refresh()
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateWindow()
    window = CreateFrame("Frame", "EventBoardWindow", UIParent)
    window:SetWidth(WIDTH)
    window:SetHeight(HEIGHT)
    window:SetPoint("CENTER", UIParent, "CENTER", db.x, db.y)
    window:SetFrameStrata("HIGH")
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:EnableMouseWheel(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", function() window:StartMoving() end)
    window:SetScript("OnDragStop", function()
        window:StopMovingOrSizing()
        local wx, wy = window:GetCenter()
        local ux, uy = UIParent:GetCenter()
        db.x, db.y = wx - ux, wy - uy
    end)
    window:SetScript("OnMouseWheel", function(_, delta) Turn(-delta) end)
    Fill(window, 0.05, 0.06, 0.08, 0.95)
    tinsert(UISpecialFrames, "EventBoardWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("EventBoard")
    MakeButton(window, 20, 18, "X", function() window:Hide() end):SetPoint("TOPRIGHT", -8, -7)
    searchBox = CreateFrame("EditBox", nil, window)
    searchBox:SetWidth(200)
    searchBox:SetHeight(20)
    searchBox:SetFontObject(GameFontHighlightSmall)
    searchBox:SetAutoFocus(false)
    searchBox:SetTextInsets(6, 6, 0, 0)
    Fill(searchBox, 0, 0, 0, 0.7)
    searchBox:SetPoint("TOPRIGHT", -36, -6)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function() offset, refreshAt = 0, GetTime() + 0.2 end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Event or quest")

    for i, name in ipairs(VIEWS) do
        local button = MakeButton(window, SIDE, 22, name, function()
            searchBox:SetText("")
            searchBox:ClearFocus()
            view, offset = name, 0
            Refresh()
        end, "LEFT")
        button:SetPoint("TOPLEFT", 8, TOP - (i - 1) * 24 - (i > 3 and 10 or 0))
        viewButtons[i] = button
    end
    local ask = MakeButton(window, SIDE, 22, "Ask server (GM)", Ask)
    ask:SetPoint("BOTTOMLEFT", 8, 44)
    clockText = Label(window, "GameFontDisableSmall")
    clockText:SetPoint("BOTTOMLEFT", 10, 10)

    local left = 8 + SIDE + 8
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -37)
    for i = 1, ROWS do
        local row = MakeButton(window, LIST, ROW_HEIGHT - 1, "", function(self, mouse)
            if mouse == "RightButton" then
                db.favorites[self.event.id] = not db.favorites[self.event.id] or nil
            else
                selected, lineOffset = self.event, 0
            end
            Refresh()
        end, "LEFT")
        row.label:SetPoint("RIGHT", -110, 0)
        row.right = Label(row, nil, "RIGHT")
        row.right:SetPoint("RIGHT", -5, 0)
        row:SetPoint("TOPLEFT", left, TOP - (i - 1) * ROW_HEIGHT)
        rows[i] = row
    end
    pageText = Label(window, nil, "RIGHT")
    pageText:SetPoint("BOTTOMLEFT", left + LIST - 90, 12)
    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left + LIST - 150, 10)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)

    left = left + LIST + 10
    for i = 1, LINES do
        local row = MakeButton(window, DETAIL, LINE_HEIGHT - 1, "", function(self)
            local open = SlashCmdList["QUESTFINDER"]
            if self.line.quest and open then open("|Hquest:" .. self.line.quest .. "|h") end
        end, "LEFT")
        row:SetPoint("TOPLEFT", left, -37 - (i - 1) * LINE_HEIGHT)
        row:EnableMouseWheel(true)
        row:SetScript("OnMouseWheel", function(_, delta)
            lineOffset = lineOffset - delta * 5
            DrawLines()
        end)
        lineRows[i] = row
    end
    lineText = Label(window, "GameFontDisableSmall")
    lineText:SetPoint("BOTTOMLEFT", left, 62)
    startButton = MakeButton(window, 145, 22, "Start (GM)", function() Change("start") end)
    startButton:SetPoint("BOTTOMLEFT", left, 32)
    stopButton = MakeButton(window, 145, 22, "Stop (GM)", function() Change("stop") end)
    stopButton:SetPoint("BOTTOMLEFT", left + 151, 32)
    window:Hide()
end

---------------------------------------------------------------------------
-- Reminders
---------------------------------------------------------------------------

local reminded = {}

local function Remind()
    local now = Now()
    for id in pairs(db.favorites) do
        local event = byID[id]
        local on, start = Schedule(event, now)
        if not on and start and start - now <= REMIND_MINUTES and reminded[id] ~= start then
            reminded[id] = start
            Print(Color(GOLD, event.name) .. " starts in " .. Span(start - now) .. ".")
            PlaySound("ReadyCheck")
        end
    end
end

local function Greet()
    local now, names = Now(), {}
    for _, event in ipairs(events) do
        local on, ends = Schedule(event, now)
        if on and event.group <= 2 and not string.find(event.name, "Brew of the Month", 1, true) then
            names[#names + 1] = Color(GOLD, event.name) .. " (" .. Span(ends - now) .. " left)"
        end
    end
    if #names > 0 then Print("on now: " .. table.concat(names, ", ") .. ". Type /events for more.") end
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, text)
    if event == "ADDON_LOADED" then
        if text ~= ADDON then return end
        if type(EventBoardDB) ~= "table" then EventBoardDB = {} end
        db = EventBoardDB
        db.favorites = db.favorites or {}
        if db.greet == nil then db.greet = true end
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        Load()
        CreateWindow()
        core:RegisterEvent("CHAT_MSG_SYSTEM")
        local greetAt, nextLook = GetTime() + 6, GetTime() + 5
        core:SetScript("OnUpdate", function()
            local time = GetTime()
            if time >= nextLook then
                nextLook = time + 20
                Remind()
                if window:IsShown() then refreshAt = refreshAt or time end      -- keeps the countdowns moving
            end
            if greetAt and time >= greetAt then
                if db.greet then Greet() end
                greetAt = nil
            end
            if checkAt and time >= checkAt then
                checkAt = nil
                Ask()
            end
            if refreshAt and time >= refreshAt then
                refreshAt = nil
                if window:IsShown() then Refresh() end
            end
        end)
    else
        ReadReply(text or "")
    end
end)

SLASH_EVENTBOARD1 = "/events"
SlashCmdList["EVENTBOARD"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    if command == "login" then
        db.greet = not db.greet
        Print("message at login " .. (db.greet and "on." or "off."))
    elseif command == "ask" then
        window:Show()
        Ask()
        Refresh()
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        offset = 0
        searchBox:SetText(msg)
        window:Show()
        Refresh()
    elseif window:IsShown() then
        window:Hide()
    else
        window:Show()
        Refresh()
    end
end
