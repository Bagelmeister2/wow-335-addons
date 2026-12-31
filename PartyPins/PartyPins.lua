-- PartyPins: notes on the world map that your group or guild sees too, for 3.3.5a.

local ADDON, UI = ...
local Color, Print, SetShown = UI.Color, UI.Print, UI.SetShown
local ICON = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_"
local ICON_NAMES = { "Star", "Circle", "Diamond", "Triangle", "Moon", "Square", "Cross", "Skull" }
local PIN_SIZE = 18
local MAX_TEXT = 120                    -- bytes; one message holds 254 with everything around it
local MAX_OWN, MAX_KEPT = 60, 600       -- notes of one player, and of everybody together
local GAP = 0.15                        -- seconds between messages, far below the server's limit
local AUDIENCE = { group = "My group", guild = "My guild", me = "Only me" }
local NEXT = { group = "guild", guild = "me", me = "group" }
local FILTERS = { "All notes", "This zone", "My notes", "From others" }

-- Messages, with ~ between the parts:
--   N owner id version map floor x y icon text   a new or changed note
--   S (the same)                                 a note sent again because somebody asked
--   D owner id                                   a note was removed
--   B owner / E owner count                      around a full set of S, so that removed notes can be told
--   Q                                            asks everybody for their notes
-- An owner is an account, so your other characters still own your notes.

local db, realm, notes                  -- notes["owner:id"] = { owner, id, rev, file, level, x, y, icon, text, by, at, to }
local window, search, list, filterButton, filter = nil, nil, nil, nil, 1
local overlay, catcher, editor
local pins, zones = {}, {}              -- zones[map file] = { continent, number, name }
local queue, sendAt = {}, 0
local syncAt = { }                      -- syncAt.group = when to send all my notes
local askAt = { }
local arriving = {}                     -- full sets being received: arriving[channel .. owner] = { key = true }
local grouped, inGuild = false, false
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Notes
---------------------------------------------------------------------------

local function Key(owner, id) return owner .. ":" .. id end
local function Mine(note) return note.owner == db.owner end

-- No color codes or line breaks, and never cut inside a letter of several bytes.
local function Clean(text)
    text = UI.Trim(string.gsub(string.gsub(text or "", "|", "/"), "%c", " "))
    if #text > MAX_TEXT then
        local last = MAX_TEXT
        while last > 0 and (string.byte(text, last + 1) or 0) >= 128 and string.byte(text, last + 1) < 192 do last = last - 1 end
        text = string.sub(text, 1, last)
    end
    return text
end

local function ZoneName(file)
    return zones[file] and zones[file][3] or (string.gsub(file, "(%l)(%u)", "%1 %2"))
end

local function Where(note) return string.format("%s %.0f, %.0f", ZoneName(note.file), note.x / 100, note.y / 100) end

-- The map that is open, or nil if it is a continent.
local function Place()
    local file, level = GetMapInfo(), GetCurrentMapDungeonLevel() or 0
    if not file or ((GetCurrentMapZone() or 0) < 1 and level < 1) then return nil end
    return file, level
end

-- Learns which map belongs to which zone, in any language.
local function ReadZones()
    for continent = 1, select("#", GetMapContinents()) do
        for number = 1, select("#", GetMapZones(continent)) do
            SetMapZoom(continent, number)
            local file = GetMapInfo()
            if file then zones[file] = { continent, number, (select(number, GetMapZones(continent))) } end
        end
    end
    SetMapToCurrentZone()
end

local function Sorted()
    local all = {}
    for _, note in pairs(notes) do all[#all + 1] = note end
    table.sort(all, function(a, b)
        if a.at ~= b.at then return a.at > b.at end
        return Key(a.owner, a.id) < Key(b.owner, b.id)
    end)
    return all
end

local function Count(owner)
    local own, all = 0, 0
    for _, note in pairs(notes) do
        all = all + 1
        if note.owner == owner then own = own + 1 end
    end
    return own, all
end

---------------------------------------------------------------------------
-- Sending
---------------------------------------------------------------------------

local function Channel(to)
    if to == "guild" then return IsInGuild() and "GUILD" or nil end
    if to ~= "group" or select(2, IsInInstance()) == "pvp" then return nil end     -- not to strangers in a battleground
    return GetNumRaidMembers() > 0 and "RAID" or GetNumPartyMembers() > 0 and "PARTY" or nil
end

local function Send(to, ...)
    if Channel(to) then queue[#queue + 1] = { to, table.concat({ ... }, "~") } end
end

local function SendNote(kind, note)
    Send(note.to, kind, note.owner, note.id, note.rev, note.file, note.level, note.x, note.y, note.icon, note.text)
end

local function SendAll(to)
    local count = 0
    Send(to, "B", db.owner)
    for _, note in ipairs(Sorted()) do
        if Mine(note) and note.to == to then
            SendNote("S", note)
            count = count + 1
        end
    end
    Send(to, "E", db.owner, count)
end

-- Tell everybody what I have, and ask for what they have.
local function Meet(to, wait)
    askAt[to] = GetTime() + wait
    syncAt[to] = GetTime() + wait
end

local function Work()
    local now = GetTime()
    for to, at in pairs(askAt) do
        if now >= at then
            askAt[to] = nil
            Send(to, "Q")
        end
    end
    for to, at in pairs(syncAt) do
        if now >= at then
            syncAt[to] = nil
            SendAll(to)
        end
    end
    if #queue > 0 and now >= sendAt then
        local message = table.remove(queue, 1)
        local channel = Channel(message[1])
        if channel then
            SendAddonMessage(ADDON, message[2], channel)
            sendAt = now + GAP
        end
    end
end

---------------------------------------------------------------------------
-- The world map
---------------------------------------------------------------------------

local Refresh, Edit

local function Hide(note)
    realm.hidden[Key(note.owner, note.id)] = note.rev
    notes[Key(note.owner, note.id)] = nil
    Print("hidden. " .. note.by .. " and the others still see it. /pins unhide brings hidden notes back.")
    Refresh()
end

local function Remove(note)
    notes[Key(note.owner, note.id)] = nil
    Send(note.to, "D", note.owner, note.id)
    Print("removed: " .. note.text)
    Refresh()
end

local function About(note)
    local who = Mine(note) and (note.to == "me" and "You, only for yourself" or "You, for your " .. note.to) or note.by .. ", to your " .. note.to
    return who .. ", " .. date("%d %b", note.at)
end

local function GetPin(i)
    local pin = pins[i]
    if not pin then
        pin = CreateFrame("Button", nil, overlay)
        pin:SetWidth(PIN_SIZE)
        pin:SetHeight(PIN_SIZE)
        pin:SetFrameLevel(overlay:GetFrameLevel() + 1)
        pin.icon = pin:CreateTexture(nil, "OVERLAY")
        pin.icon:SetAllPoints(pin)
        pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        pin:SetScript("OnClick", function(self, mouse)
            WorldMapTooltip:Hide()
            if Mine(self.note) then Edit(self.note) elseif mouse == "RightButton" then Hide(self.note) end
        end)
        pin:SetScript("OnEnter", function(self)
            local note = self.note
            WorldMapTooltip:SetOwner(self, "ANCHOR_RIGHT")
            WorldMapTooltip:SetText(note.text, 1, 0.82, 0, 1, true)
            WorldMapTooltip:AddLine(About(note), 1, 1, 1)
            WorldMapTooltip:AddLine(string.format("%.1f, %.1f", note.x / 100, note.y / 100), 0.6, 0.6, 0.6)
            WorldMapTooltip:AddLine(Mine(note) and "Click to change or remove it" or "Right-click to hide it", 0.6, 0.6, 0.6)
            WorldMapTooltip:Show()
        end)
        pin:SetScript("OnLeave", function() WorldMapTooltip:Hide() end)
        pins[i] = pin
    end
    return pin
end

local function DrawPins()
    if not overlay:IsVisible() then return end
    local used = 0
    local file, level = Place()
    if db.shown and file then
        local width = WorldMapDetailFrame:GetWidth() * WorldMapDetailFrame:GetEffectiveScale() / overlay:GetEffectiveScale()
        local height = width * WorldMapDetailFrame:GetHeight() / WorldMapDetailFrame:GetWidth()
        for _, note in ipairs(Sorted()) do
            if note.file == file and note.level == level then
                used = used + 1
                local pin = GetPin(used)
                pin.note = note
                pin.icon:SetTexture(ICON .. note.icon)
                pin:ClearAllPoints()
                pin:SetPoint("CENTER", overlay, "TOPLEFT", note.x / 10000 * width, -note.y / 10000 * height)
                pin:Show()
            end
        end
    end
    for i = used + 1, #pins do pins[i]:Hide() end
end

local function ShowOnMap(note)
    local zone = zones[note.file]
    ShowUIPanel(WorldMapFrame)
    if zone then
        SetMapZoom(zone[1], zone[2])
    else
        SetMapToCurrentZone()
    end
    if note.level > 0 and GetMapInfo() == note.file then SetDungeonMapLevel(note.level) end
    if GetMapInfo() ~= note.file then Print("that map can only be opened inside " .. ZoneName(note.file) .. ".") end
    if not db.shown then
        db.shown = true
        Print("notes on the map are on again.")
    end
    DrawPins()
end

---------------------------------------------------------------------------
-- Writing a note
---------------------------------------------------------------------------

local function MarkIcon()
    for i, button in ipairs(editor.icons) do button.icon:SetAlpha(i == editor.icon and 1 or 0.3) end
    editor.toButton.label:SetText("For: " .. AUDIENCE[editor.to])
end

-- With a note it changes that one; otherwise it starts a new one at the given place.
function Edit(note, file, level, x, y)
    editor.note = note
    editor.file, editor.level, editor.x, editor.y = note and note.file or file, note and note.level or level, note and note.x or x, note and note.y or y
    editor.icon, editor.to = note and note.icon or db.icon, note and note.to or db.to
    editor.title:SetText((note and "Change note: " or "New note: ") .. Where(editor))
    editor.box:SetText(note and note.text or "")
    SetShown(editor.remove, note)
    MarkIcon()
    editor:Show()
    editor.box:SetFocus()
end

local function Save(note, place, icon, to, text)
    text = Clean(text)
    if text == "" then text = "Look here" end
    if not note then
        if Count(db.owner) >= MAX_OWN then
            Print("you have " .. MAX_OWN .. " notes. Remove one first.")
            return
        end
        db.last = db.last + 1
        note = { owner = db.owner, id = db.last, rev = 0, file = place.file, level = place.level, x = place.x, y = place.y }
        notes[Key(note.owner, note.id)] = note
    elseif note.to ~= to then
        Send(note.to, "D", note.owner, note.id)         -- the old readers lose it
    end
    note.rev, note.icon, note.to, note.text, note.by, note.at = note.rev + 1, icon, to, text, UnitName("player"), time()
    db.icon, db.to = icon, to
    SendNote("N", note)
    if to ~= "me" and not Channel(to) then
        Print(to == "group" and "saved. Your group gets it when you are in one." or "saved, but you are not in a guild.")
    end
    Refresh()
    return true
end

local function CreateEditor()
    editor = CreateFrame("Frame", "PartyPinsEditor", overlay)
    editor:SetWidth(350)
    editor:SetHeight(118)
    editor:SetPoint("TOP", overlay, "TOP", 0, -40)
    editor:EnableMouse(true)
    editor:SetBackdrop(UI.INSET)
    editor:SetBackdropColor(0.03, 0.03, 0.03, 0.95)
    editor:SetBackdropBorderColor(0.6, 0.55, 0.48)
    editor.title = UI.Text(editor, "GameFontNormal", 12, -10, 326)
    editor.box = UI.Box(editor, "Text", 12, -28, 326)
    editor.box:SetMaxLetters(MAX_TEXT)
    local function Done()
        if Save(editor.note, editor, editor.icon, editor.to, editor.box:GetText()) then editor:Hide() end
    end
    editor.box:SetScript("OnEnterPressed", Done)
    editor.box:SetScript("OnEscapePressed", function() editor:Hide() end)
    editor.icons = {}
    for i = 1, 8 do
        local button = CreateFrame("Button", nil, editor)
        button:SetWidth(20)
        button:SetHeight(20)
        button:SetPoint("TOPLEFT", 12 + (i - 1) * 24, -56)
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetAllPoints(button)
        button.icon:SetTexture(ICON .. i)
        button.name = ICON_NAMES[i]
        button:SetScript("OnClick", function()
            editor.icon = i
            MarkIcon()
        end)
        editor.icons[i] = button
    end
    editor.toButton = UI.PutButton(editor, "", 212, -56, 126, function()
        editor.to = NEXT[editor.to]
        MarkIcon()
    end)
    UI.PutButton(editor, "Save", 12, -86, 90, Done)
    UI.PutButton(editor, "Cancel", 108, -86, 90, function() editor:Hide() end)
    editor.remove = UI.PutButton(editor, "Remove", 248, -86, 90, function()
        Remove(editor.note)
        editor:Hide()
    end)
    editor:SetScript("OnHide", function() editor.box:ClearFocus() end)
    editor:Hide()
end

local function CreateOverlay()
    overlay = CreateFrame("Frame", "PartyPinsOverlay", WorldMapFrame)
    overlay:SetPoint("TOPLEFT", WorldMapDetailFrame, "TOPLEFT")
    overlay:SetPoint("BOTTOMRIGHT", WorldMapDetailFrame, "BOTTOMRIGHT")
    -- Lies over the map only while Ctrl is held, so normal clicks still reach the map.
    catcher = CreateFrame("Button", nil, overlay)
    catcher:SetAllPoints(overlay)
    catcher:RegisterForClicks("LeftButtonUp")
    catcher:Hide()
    catcher:SetScript("OnClick", function()
        local file, level = Place()
        local left, top = WorldMapDetailFrame:GetLeft(), WorldMapDetailFrame:GetTop()
        if not file or not left then return end
        local scale, cx, cy = WorldMapDetailFrame:GetEffectiveScale(), GetCursorPosition()
        local x = (cx / scale - left) / WorldMapDetailFrame:GetWidth()
        local y = (top - cy / scale) / WorldMapDetailFrame:GetHeight()
        if x < 0 or x > 1 or y < 0 or y > 1 then return end
        Edit(nil, file, level, math.floor(x * 10000 + 0.5), math.floor(y * 10000 + 0.5))
    end)
    CreateEditor()
    local since, scale = 0, nil
    overlay:SetScript("OnShow", DrawPins)
    overlay:SetScript("OnUpdate", function(_, elapsed)
        since = since + elapsed
        if since < 0.05 then return end
        since = 0
        local level = WorldMapPOIFrame:GetFrameLevel() + 5
        if overlay:GetFrameLevel() ~= level then
            overlay:SetFrameLevel(level)
            for _, pin in ipairs(pins) do pin:SetFrameLevel(level + 1) end
            catcher:SetFrameLevel(level + 10)
            editor:SetFrameLevel(level + 20)
            for _, child in ipairs({ editor:GetChildren() }) do child:SetFrameLevel(level + 21) end
        end
        if scale ~= WorldMapDetailFrame:GetEffectiveScale() then     -- large or small map
            scale = WorldMapDetailFrame:GetEffectiveScale()
            DrawPins()
        end
        SetShown(catcher, IsControlKeyDown() and Place() and not editor:IsShown())
    end)
end

-- Where you stand, as map file, floor, x and y.
local function Here()
    SetMapToCurrentZone()
    local file, level = Place()
    local x, y = GetPlayerMapPosition("player")
    if not file or not x or x == 0 and y == 0 then
        Print("this place has no map.")
        return nil
    end
    return file, level, math.floor(x * 10000 + 0.5), math.floor(y * 10000 + 0.5)
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

function Refresh()
    DrawPins()
    if not window:IsShown() then return end
    filterButton.label:SetText("Show: " .. FILTERS[filter])
    local words, shown, here = search.Words(), {}, GetRealZoneText()
    for _, note in ipairs(Sorted()) do
        local text = string.lower(note.text .. " " .. note.by .. " " .. ZoneName(note.file))
        local fits = filter == 1 or filter == 2 and ZoneName(note.file) == here or filter == 3 and Mine(note) or filter == 4 and not Mine(note)
        for _, word in ipairs(words) do fits = fits and string.find(text, word, 1, true) end
        if fits then shown[#shown + 1] = note end
    end
    list.empty = "No notes here"
    list.Set(shown, true)
end

local function CreateWindow()
    window = UI.Window(460, 420, db)
    search = UI.Search(window, "Search", 130, function() Refresh() end)
    filterButton = UI.PutButton(window, "", 12, -34, 150)
    UI.Drop(filterButton, function()
        return FILTERS, filter, function(number)
            filter = number
            Refresh()
        end
    end)
    UI.PutButton(window, "Pin where I am", 318, -34, 130, function()
        local file, level, x, y = Here()
        if not file then return end
        ShowUIPanel(WorldMapFrame)
        Edit(nil, file, level, x, y)
    end)
    list = UI.List(window, { left = 12, top = -60, width = 436, rows = 11, height = 28, pager = true, aged = true, icon = true, rightWidth = 170,
        draw = function(row, note)
            row.icon:SetTexture(ICON .. note.icon)
            row.name:SetText(note.text)
            row.right:SetText(Color("ffd100", Where(note)))
            row.text:SetText(About(note))
        end,
        click = function(note, mouse)
            if mouse ~= "RightButton" then
                ShowOnMap(note)
            elseif not Mine(note) then
                Hide(note)
            elseif UI.Confirm("remove \"" .. note.text .. "\"" .. (note.to == "me" and "" or " for everybody")) then
                Remove(note)
            end
        end,
        tip = function(note)
            GameTooltip:SetText(note.text, 1, 0.82, 0, 1, true)
            GameTooltip:AddLine("Click to show it on the map", 0.6, 0.6, 0.6)
            GameTooltip:AddLine(Mine(note) and "Right-click to remove it" or "Right-click to hide it", 0.6, 0.6, 0.6)
        end })
    local hint = UI.Label(window, "GameFontDisableSmall", "RIGHT")
    hint:SetPoint("BOTTOMRIGHT", -16, 12)
    hint:SetText("Ctrl-click the world map to add a note.")
    window:SetScript("OnShow", function() Refresh() end)
end

---------------------------------------------------------------------------
-- Receiving
---------------------------------------------------------------------------

local function Ignored(name)
    for i = 1, GetNumIgnores() do
        if GetIgnoreName(i) == name then return true end
    end
end

local function Whole(text, low, high)
    local number = string.find(text or "", "^%d+$") and tonumber(text)
    return number and number >= low and number <= high and number or nil
end

local function TakeNote(kind, to, sender, message)
    -- The text comes last and may hold a ~ itself.
    local owner, id, rev, file, level, x, y, icon, text = string.match(message, "^%u~(%x+)~(%d+)~(%d+)~(%w+)~(%d+)~(%d+)~(%d+)~(%d)~(.*)$")
    id, rev, level, x, y, icon = Whole(id, 1, 1e6), Whole(rev, 1, 1e6), Whole(level, 0, 20), Whole(x, 0, 10000), Whole(y, 0, 10000), Whole(icon, 1, 8)
    text = Clean(text)
    if not (owner and id and rev and level and x and y and icon) or #owner ~= 8 or #file > 40 or text == "" or owner == db.owner then return end
    local key = Key(owner, id)
    local set, old, hidden = arriving[to .. owner], notes[key], realm.hidden[key]
    if set then set[key] = true end
    if hidden and hidden >= rev or old and old.rev > rev then return end
    if not old then
        local own, all = Count(owner)
        if own >= MAX_OWN or all >= MAX_KEPT then return end
    end
    local new = not old or old.rev < rev
    realm.hidden[key] = nil
    notes[key] = { owner = owner, id = id, rev = rev, file = file, level = level, x = x, y = y, icon = icon, text = text, by = sender, to = to,
        at = not new and old.at or time() }
    if kind == "N" and new and db.alert then
        Print(string.format("%s %s a note in %s: %s", Color("ffd100", sender), old and "changed" or "left", Where(notes[key]), text))
        PlaySound("MapPing")
    end
    return new
end

local function Receive(message, distribution, sender)
    local to = distribution == "GUILD" and "guild" or (distribution == "PARTY" or distribution == "RAID") and "group"
    if not to or sender == UnitName("player") or Ignored(sender) then return end
    local kind, owner, number = UI.Split(message)
    if kind == "Q" then
        syncAt[to] = syncAt[to] or GetTime() + 1 + math.random() * 3     -- not everybody at once
    elseif kind == "N" or kind == "S" then
        if (to ~= "guild" or db.guild) and TakeNote(kind, to, sender, message) then Refresh() end
    elseif not owner or #owner ~= 8 or string.find(owner, "%X") or owner == db.owner then
        return
    elseif kind == "D" then
        local note = notes[Key(owner, number or "")]
        if note and note.to == to then
            notes[Key(owner, number)] = nil
            Refresh()
        end
        realm.hidden[Key(owner, number or "")] = nil
    elseif kind == "B" then
        arriving[to .. owner] = {}
    elseif kind == "E" then
        local set, count = arriving[to .. owner], 0
        arriving[to .. owner] = nil
        for _ in pairs(set or {}) do count = count + 1 end
        if not set or count ~= tonumber(number) then return end          -- something got lost, so do not guess
        for key, note in pairs(notes) do
            if note.owner == owner and note.to == to and not set[key] then notes[key] = nil end
        end
        Refresh()
    end
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

-- Eight letters that no other account has. Random numbers alone can be the same on two
-- computers just after the game starts, so the character's own ID is mixed in.
local function NewOwner()
    local text, a, b = UnitGUID("player") .. GetRealmName() .. time() .. GetTime() .. math.random(), 7, 11
    for i = 1, #text do
        a = (a * 31 + string.byte(text, i)) % 65521
        b = (b * 37 + a) % 65521
    end
    return string.format("%04x%04x", a, b)
end

local function CheckGroup(wait)
    local now, guild = Channel("group") ~= nil, IsInGuild() and true or false
    if now and not grouped then Meet("group", wait) end
    if guild and not inGuild then Meet("guild", wait + 3) end
    grouped, inGuild = now, guild
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1, message, distribution, sender)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(PartyPinsDB) ~= "table" then PartyPinsDB = {} end
        db = PartyPinsDB
        db.last, db.icon, db.to, db.realms = db.last or 0, db.icon or 1, db.to or "group", db.realms or {}
        for _, name in ipairs({ "shown", "alert", "guild" }) do
            if db[name] == nil then db[name] = true end
        end
    elseif event == "PLAYER_LOGIN" then
        local name = GetRealmName()
        db.owner = db.owner or NewOwner()
        db.realms[name] = db.realms[name] or { notes = {}, hidden = {} }
        realm = db.realms[name]
        notes = realm.notes
        ReadZones()
        CreateWindow()
        CreateOverlay()
        UI.Options(ADDON, "Notes on the world map that your group or guild sees too.", "/pins", db,
            { { "Show notes on the world map", "shown", "shown" }, { "Tell me when somebody leaves a note", "alert", "alert" }, { "Also take notes from my guild", "guild", "guild" } })
        for _, other in ipairs({ "CHAT_MSG_ADDON", "PARTY_MEMBERS_CHANGED", "RAID_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "PLAYER_ENTERING_WORLD", "WORLD_MAP_UPDATE" }) do
            core:RegisterEvent(other)
        end
        core:SetScript("OnUpdate", Work)
        CheckGroup(5)
    elseif event == "CHAT_MSG_ADDON" then
        if arg1 == ADDON then Receive(message, distribution, sender) end
    elseif event == "WORLD_MAP_UPDATE" then
        DrawPins()
    else
        CheckGroup(2)
    end
end)

local TOGGLES = { shown = "notes on the map ", alert = "messages about new notes ", guild = "notes from your guild " }

SLASH_PARTYPINS1 = "/pins"
SLASH_PARTYPINS2 = "/partypins"
SlashCmdList["PARTYPINS"] = function(msg)
    msg = UI.Trim(msg)
    local command, rest = string.match(msg, "^(%S*)%s*(.*)$")
    command = string.lower(command)
    if TOGGLES[command] and rest == "" then
        db[command] = not db[command]
        Print(TOGGLES[command] .. (db[command] and "on." or "off."))
        if command == "guild" and db.guild and IsInGuild() then Meet("guild", 0) end
        DrawPins()
    elseif command == "here" then
        local file, level, x, y = Here()
        if file and Save(nil, { file = file, level = level, x = x, y = y }, db.icon, db.to, rest) then
            Print("pinned for " .. string.lower(AUDIENCE[db.to]) .. ": " .. (rest == "" and "Look here" or Clean(rest)))
        end
    elseif command == "sync" then
        local group, guild = Channel("group"), Channel("guild")
        if group then Meet("group", 0) end
        if guild then Meet("guild", 0) end
        Print((group or guild) and "asking for everybody's notes." or "you are not in a group or guild.")
    elseif command == "unhide" then
        wipe(realm.hidden)
        if Channel("group") then Meet("group", 0) end
        if Channel("guild") then Meet("guild", 0) end
        Print("hidden notes come back when their owners are online with you.")
    elseif command == "clear" then
        if UI.Confirm("clear all notes from other players", true) then
            for key, note in pairs(notes) do
                if not Mine(note) then notes[key] = nil end
            end
            Print("cleared.")
            Refresh()
        end
    elseif command == "center" then
        window.Center()
    elseif msg == "" then
        SetShown(window, not window:IsShown())
    else
        Print("/pins | here TEXT | sync | unhide | clear | shown | alert | guild | center")
        Print("Or Ctrl-click the world map to add a note.")
    end
end
