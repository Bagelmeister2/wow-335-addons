-- IDLens: NPC and quest IDs for 3.3.5a.

local ADDON = "IDLens"
local db
local labelled = {}  -- tooltips that already carry an NPC line
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffIDLens|r: " .. msg)
end

local function AddID(tooltip, label, id)
    tooltip:AddDoubleLine(label, id, 0.29, 0.64, 1, 1, 1, 1)
    tooltip:Show()  -- resizes the tooltip to fit the new line
end

---------------------------------------------------------------------------
-- NPCs
---------------------------------------------------------------------------

-- A creature GUID is 0xTTTTEEEEEECCCCCC: type, entry (NPC ID), spawn counter.
-- The type's third digit is 3 for creatures and 5 for vehicles. Players have
-- no entry, and pets (4) carry a pet number there instead of an NPC ID.
local function NPCID(unit)
    local guid = unit and UnitGUID(unit)
    if not guid or #guid ~= 18 then return nil end
    local kind = string.sub(guid, 5, 5)
    if kind ~= "3" and kind ~= "5" then return nil end
    return tonumber(string.sub(guid, 7, 12), 16)
end

local function OnUnit(tooltip)
    if not db.npc or labelled[tooltip] then return end
    local _, unit = tooltip:GetUnit()
    local id = NPCID(unit or "mouseover")
    if id then
        labelled[tooltip] = true
        AddID(tooltip, "NPC ID", id)
    end
end

local function OnCleared(tooltip) labelled[tooltip] = nil end

---------------------------------------------------------------------------
-- Quests
---------------------------------------------------------------------------

local function LogQuest(index)
    if not index or index < 1 then return nil end
    local title, _, _, _, isHeader, _, _, _, id = GetQuestLogTitle(index)
    if not title or isHeader or not id or id == 0 then return nil end
    return id, title
end

-- The quest being offered or turned in at an NPC.
local function OfferedQuest()
    local current = rawget(_G, "GetQuestID")
    local id = current and current()
    if id and id > 0 then return id end
    -- Fallback: a quest being turned in is still in the log.
    local wanted = GetTitleText()
    for i = 1, GetNumQuestLogEntries() do
        local logID, title = LogQuest(i)
        if logID and title == wanted then return logID end
    end
end

local function TagTitle(fontString, id)
    if not db.quest or not id then return end
    local text = fontString:GetText() or ""
    local suffix = " [" .. id .. "]"
    if string.sub(text, -#suffix) ~= suffix then fontString:SetText(text .. suffix) end
end

local function OnQuestInfo(template)
    -- Only templates that draw the title set it afresh; skip the others.
    if template.elements[1] ~= QuestInfo_ShowTitle then return end
    TagTitle(QuestInfoTitleHeader,
        template.questLog and LogQuest(GetQuestLogSelection()) or not template.questLog and OfferedQuest() or nil)
end

local function OnQuestLogHover(button)
    if not db.quest or button.isHeader then return end
    local id, title = LogQuest(button:GetID())
    if not id then return end
    -- In a group the default UI may already be showing a tooltip here.
    if not (GameTooltip:IsShown() and GameTooltip:IsOwned(button)) then
        GameTooltip_SetDefaultAnchor(GameTooltip, button)
        GameTooltip:SetText(title)
    end
    AddID(GameTooltip, "Quest ID", id)
end

local function OnHyperlink(tooltip, link)
    local id = db.quest and link and string.match(link, "quest:(%d+)")
    if id and tooltip:IsShown() then AddID(tooltip, "Quest ID", id) end
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------

local function Initialize()
    GameTooltip:HookScript("OnTooltipSetUnit", OnUnit)
    GameTooltip:HookScript("OnTooltipCleared", OnCleared)
    hooksecurefunc("QuestInfo_Display", OnQuestInfo)
    hooksecurefunc("QuestLog_UpdatePartyInfoTooltip", OnQuestLogHover)
    hooksecurefunc(ItemRefTooltip, "SetHyperlink", OnHyperlink)  -- links clicked in chat
    hooksecurefunc(GameTooltip, "SetHyperlink", OnHyperlink)
    QuestFrameProgressPanel:HookScript("OnShow", function()
        TagTitle(QuestProgressTitleText, OfferedQuest())
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(IDLensDB) ~= "table" then IDLensDB = {} end
        db = IDLensDB
        if db.npc == nil then db.npc = true end
        if db.quest == nil then db.quest = true end
    elseif event == "PLAYER_LOGIN" then
        Initialize()
    end
end)

SLASH_IDLENS1 = "/idlens"
SlashCmdList["IDLENS"] = function(msg)
    local cmd = string.match(string.lower(msg or ""), "^%s*(%S*)")
    if cmd == "target" then
        local id = NPCID("target")
        Print(id and (UnitName("target") .. " = " .. id) or "target an NPC first. Players and pets have no NPC ID.")
    elseif cmd == "quests" then
        local count = 0
        for i = 1, GetNumQuestLogEntries() do
            local id, title = LogQuest(i)
            if id then
                count = count + 1
                Print(title .. " = " .. id)
            end
        end
        if count == 0 then Print("no quests are listed in your log.") end
    elseif cmd == "npc" or cmd == "quest" then
        db[cmd] = not db[cmd]
        Print(cmd .. " IDs " .. (db[cmd] and "on." or "off."))
    else
        Print("/idlens target | quests")
        Print("/idlens npc | quest  (toggles)")
    end
end
