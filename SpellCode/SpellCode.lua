-- SpellCode: shows the spell ID in spell, buff and debuff tooltips for 3.3.5a.

local ADDON = "SpellCode"
local db
local labelled = {}  -- tooltips that already carry the line
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffSpellCode|r: " .. msg)
end

-- Profession recipes use "enchant" links whose number is also a spell ID.
local function IDFromLink(link)
    if not link then return nil end
    return tonumber(string.match(link, "spell:(%d+)") or string.match(link, "enchant:(%d+)"))
end

-- One tooltip can be reported by several hooks; label it only once.
local function Label(tooltip, id)
    if not db.enabled or not id or labelled[tooltip] then return end
    labelled[tooltip] = true
    tooltip:AddDoubleLine("Spell ID", id, 0.29, 0.64, 1, 1, 1, 1)
    tooltip:Show()  -- resizes the tooltip to fit the new line
end

local function OnSpell(tooltip)
    local name, rank, id = tooltip:GetSpell()
    if not id and name then id = IDFromLink(GetSpellLink(name, rank or "")) end
    Label(tooltip, id)
end

local function OnCleared(tooltip) labelled[tooltip] = nil end

local function OnHyperlink(tooltip, link)
    if tooltip:IsShown() then Label(tooltip, IDFromLink(link)) end
end

-- The spell ID is the 11th value the aura functions return.
local function HookAura(method, query)
    hooksecurefunc(GameTooltip, method, function(tooltip, unit, index, filter)
        Label(tooltip, (select(11, query(unit, index, filter))))
    end)
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(SpellCodeDB) ~= "table" then SpellCodeDB = {} end
        db = SpellCodeDB
        if db.enabled == nil then db.enabled = true end
    elseif event == "PLAYER_LOGIN" then
        for _, tooltip in ipairs({ GameTooltip, ItemRefTooltip }) do
            tooltip:HookScript("OnTooltipSetSpell", OnSpell)
            tooltip:HookScript("OnTooltipCleared", OnCleared)
            hooksecurefunc(tooltip, "SetHyperlink", OnHyperlink)
        end
        HookAura("SetUnitAura", UnitAura)
        HookAura("SetUnitBuff", UnitBuff)
        HookAura("SetUnitDebuff", UnitDebuff)
    end
end)

---------------------------------------------------------------------------
-- Commands
---------------------------------------------------------------------------

local function ListAuras()
    local unit = UnitExists("target") and "target" or "player"
    local count = 0
    for _, query in ipairs({ UnitBuff, UnitDebuff }) do
        for i = 1, 40 do
            local name, _, _, _, _, _, _, _, _, _, id = query(unit, i)
            if not name then break end
            count = count + 1
            Print(name .. " = " .. (id or "unknown"))
        end
    end
    if count == 0 then Print(UnitName(unit) .. " has no buffs or debuffs.") end
end

local function Lookup(text)
    local number = tonumber(text)
    if number then  -- ID to name
        local name, rank = GetSpellInfo(number)
        if name and rank and rank ~= "" then name = name .. " (" .. rank .. ")" end
        Print(name and (number .. " = " .. name) or ("no spell has ID " .. number .. "."))
        return
    end
    -- Links always work; names only for spells your character knows.
    local id = IDFromLink(text) or IDFromLink(GetSpellLink(text))
    if id then
        Print((GetSpellInfo(id) or text) .. " = " .. id)
    else
        Print("not found. Use a spell you know, or shift-click a spell into the command.")
    end
end

SLASH_SPELLCODE1 = "/spellcode"
SlashCmdList["SPELLCODE"] = function(msg)
    msg = string.match(msg or "", "^%s*(.-)%s*$")
    local cmd = string.lower(msg)
    if cmd == "toggle" then
        db.enabled = not db.enabled
        Print("tooltip line " .. (db.enabled and "on." or "off."))
    elseif cmd == "auras" then
        ListAuras()
    elseif msg ~= "" then
        Lookup(msg)
    else
        Print("/spellcode <spell name, link or ID>")
        Print("/spellcode auras  (your target's, or yours with no target) | toggle")
    end
end
