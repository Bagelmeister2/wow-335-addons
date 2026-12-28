-- ObjectCode: shows game object IDs in tooltips for 3.3.5a.
--
-- The client tells addons an object's name but not its ID, so IDs come from:
--   1. replies to AzerothCore's .gobject near / .gobject target (exact)
--   2. ObjectData.lua, exported from your server's database (by name)
--   3. pfQuest's database, if installed (by name)

local ADDON = "ObjectCode"
local NEARBY_SECONDS = 60   -- how long a scan is trusted for exact IDs
local MAX_LISTED = 3

local db
local names                 -- name -> { [id] = true }, built on first use
local nearby = {}           -- the same, from the latest scan only
local nearbyTime
local lastReply = 0
local labelled
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffObjectCode|r: " .. msg)
end

---------------------------------------------------------------------------
-- Names and IDs
---------------------------------------------------------------------------

local function Remember(list, name, id)
    if type(name) ~= "string" or name == "" or not id then return end
    list[name] = list[name] or {}
    list[name][id] = true
end

local function LoadNames()
    if names then return end
    names = {}
    for name, ids in pairs(rawget(_G, "ObjectCodeData") or {}) do
        for _, id in ipairs(ids) do Remember(names, name, id) end
    end
    local pf = rawget(_G, "pfDB")
    local loc = type(pf) == "table" and pf.objects and pf.objects.loc
    if type(loc) == "table" then
        for id, name in pairs(loc) do Remember(names, name, id) end
    end
    for name, ids in pairs(db.learned) do
        for id in pairs(ids) do Remember(names, name, id) end
    end
end

local function Sorted(set)
    local list = {}
    for id in pairs(set) do list[#list + 1] = id end
    table.sort(list)
    return list
end

local function Describe(set)
    local list = Sorted(set)
    local text = table.concat(list, ", ", 1, math.min(#list, MAX_LISTED))
    if #list > MAX_LISTED then text = text .. " +" .. (#list - MAX_LISTED) .. " more" end
    return text, #list
end

---------------------------------------------------------------------------
-- Tooltip
---------------------------------------------------------------------------

-- No event exists for object tooltips. The client draws them on a tooltip
-- owned by UIParent (or the minimap) that has no unit, item or spell.
local function CheckTooltip(tooltip)
    if not db.enabled then return end
    local owner = tooltip:GetOwner()
    if owner ~= UIParent and owner ~= Minimap then return end
    if tooltip:GetUnit() or tooltip:GetItem() or tooltip:GetSpell() then return end
    local name = GameTooltipTextLeft1:GetText()
    if not name or name == labelled then return end
    labelled = name

    LoadNames()
    local fresh = nearbyTime and GetTime() - nearbyTime < NEARBY_SECONDS and nearby[name]
    local set = fresh or names[name]
    if not set then return end
    local text, count = Describe(set)
    tooltip:AddDoubleLine(count == 1 and "Object ID" or "Object ID (1 of " .. count .. ")", text,
        0.29, 0.64, 1, 1, 1, 1)
    tooltip:Show()  -- resizes the tooltip to fit the new line
end

---------------------------------------------------------------------------
-- Replies to AzerothCore GM commands
---------------------------------------------------------------------------

local function OnSystemMessage(msg)
    -- .gobject near:   123 (Entry: 456) - |cffffffff|Hgameobject:123|h[Name X:1 Y:2 Z:3 MapId:0]|h|r
    local id, name = string.match(msg, "%(Entry: (%d+)%) %- .-|Hgameobject:%d+|h%[(.-) X:%-?[%d%.]+ Y:")
    if not id then
        -- .gobject target: |cffffffff|Hgameobject:123|h[Name]|h|r GUID: 123 ID: 456
        name, id = string.match(msg, "|Hgameobject:%d+|h%[(.-)%]|h|r GUID: %d+ ID: (%d+)")
    end
    id = tonumber(id)
    if not id or name == "" then return end

    local now = GetTime()
    if now - lastReply > 2 then wipe(nearby) end  -- a new scan has started
    lastReply, nearbyTime = now, now
    LoadNames()
    Remember(nearby, name, id)
    Remember(names, name, id)
    Remember(db.learned, name, id)
    labelled = nil
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 ~= ADDON then return end
        if type(ObjectCodeDB) ~= "table" then ObjectCodeDB = {} end
        db = ObjectCodeDB
        if type(db.learned) ~= "table" then db.learned = {} end
        if db.enabled == nil then db.enabled = true end
    elseif event == "PLAYER_LOGIN" then
        GameTooltip:HookScript("OnUpdate", CheckTooltip)
        GameTooltip:HookScript("OnTooltipCleared", function() labelled = nil end)
        core:RegisterEvent("CHAT_MSG_SYSTEM")
    elseif event == "CHAT_MSG_SYSTEM" then
        OnSystemMessage(arg1)
    end
end)

local function Lookup(text)
    LoadNames()
    local number = tonumber(text)
    local lower = string.lower(text)
    for name, set in pairs(names) do
        if number and set[number] then
            Print(number .. " = " .. name)
            return
        elseif string.lower(name) == lower then
            Print(name .. " = " .. (Describe(set)))
            return
        end
    end
    Print("not known. Export your server's object names, or stand near it and use /objectcode near.")
end

SLASH_OBJECTCODE1 = "/objectcode"
SlashCmdList["OBJECTCODE"] = function(msg)
    msg = string.match(msg or "", "^%s*(.-)%s*$")
    local cmd, arg = string.match(string.lower(msg), "^(%S*)%s*(.-)$")
    if cmd == "near" and (arg == "" or tonumber(arg)) then
        local yards = math.max(1, math.min(tonumber(arg) or 10, 100))
        SendChatMessage(".gobject near " .. yards, "SAY")
    elseif msg:lower() == "target" then
        SendChatMessage(".gobject target", "SAY")
    elseif msg:lower() == "toggle" then
        db.enabled = not db.enabled
        Print("tooltip line " .. (db.enabled and "on." or "off."))
    elseif msg:lower() == "stats" then
        LoadNames()
        local total, learned = 0, 0
        for _ in pairs(names) do total = total + 1 end
        for _ in pairs(db.learned) do learned = learned + 1 end
        Print(total .. " object names known, " .. learned .. " learned from GM commands.")
    elseif msg ~= "" then
        Lookup(msg)
    else
        Print("/objectcode near [yards] | target  (needs a GM account)")
        Print("/objectcode <object name or ID> | toggle | stats")
    end
end
