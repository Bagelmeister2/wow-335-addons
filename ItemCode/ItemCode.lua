-- ItemCode: shows the item ID in item tooltips for 3.3.5a.

local ADDON = "ItemCode"
local TOOLTIPS = {
    "GameTooltip", "ItemRefTooltip",                              -- hover, clicked chat links
    "ShoppingTooltip1", "ShoppingTooltip2", "ShoppingTooltip3",   -- equipped-item comparison
    "ItemRefShoppingTooltip1", "ItemRefShoppingTooltip2", "ItemRefShoppingTooltip3",
}

local db
local labelled = {}  -- tooltips that already carry the line
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffItemCode|r: " .. msg)
end

local function IDFromLink(link)
    return link and tonumber(string.match(link, "item:(%d+)"))
end

local function OnItem(tooltip)
    -- Recipes set their item twice; label the tooltip only once.
    if not db.enabled or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = IDFromLink(link)
    if not id then return end
    labelled[tooltip] = true
    tooltip:AddDoubleLine("Item ID", id, 0.29, 0.64, 1, 1, 1, 1)
    tooltip:Show()  -- resizes the tooltip to fit the new line
end

local function OnCleared(tooltip) labelled[tooltip] = nil end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(ItemCodeDB) ~= "table" then ItemCodeDB = {} end
        db = ItemCodeDB
        if db.enabled == nil then db.enabled = true end
    elseif event == "PLAYER_LOGIN" then
        for _, tooltipName in ipairs(TOOLTIPS) do
            local tooltip = _G[tooltipName]
            if tooltip then
                tooltip:HookScript("OnTooltipSetItem", OnItem)
                tooltip:HookScript("OnTooltipCleared", OnCleared)
            end
        end
    end
end)

SLASH_ITEMCODE1 = "/itemcode"
SlashCmdList["ITEMCODE"] = function(msg)
    msg = string.match(msg or "", "^%s*(.-)%s*$")
    if string.lower(msg) == "toggle" then
        db.enabled = not db.enabled
        Print("tooltip line " .. (db.enabled and "on." or "off."))
    elseif msg ~= "" then
        -- Links always work; names only for items the client has already seen.
        local name, link = GetItemInfo(msg)
        local id = IDFromLink(msg) or IDFromLink(link)
        if id then
            Print((link or name or "item") .. " = " .. id)
        else
            Print("not found. Shift-click the item into the command instead of typing its name.")
        end
    else
        Print("/itemcode <shift-click an item> | toggle")
    end
end
