-- AltTracker: gold, items, professions and lockouts of all your characters, for 3.3.5a.
--
-- Each character is recorded while you play it. The bank is read when you open it.

local ADDON, UI = ...
local WIDTH, HEIGHT = 780, 450
local Color, Print = UI.Color, UI.Print
local TABS = { "Characters", "Items", "Professions", "Lockouts" }
local BANK_BAGS = { -1, 5, 6, 7, 8, 9, 10, 11 }
local TIP_LINES = 6

local db, me, realm
local window, list, search, totalText, noteText
local tabButtons = {}
local tab = 1
local bankOpen, scanAt
local labelled = {}
local core = CreateFrame("Frame")

---------------------------------------------------------------------------
-- Recording
---------------------------------------------------------------------------

local function LinkID(link) return link and tonumber(string.match(link, "item:(%d+)")) end

local function Count(bags, into)
    for _, bag in ipairs(bags) do
        for slot = 1, GetContainerNumSlots(bag) do
            local id = LinkID(GetContainerItemLink(bag, slot))
            if id then
                local _, count = GetContainerItemInfo(bag, slot)
                into[id] = (into[id] or 0) + math.abs(count or 1)
            end
        end
    end
    return into
end

local function ScanItems()
    me.bags, me.worn = Count({ 0, 1, 2, 3, 4 }, {}), {}
    for slot = 1, 19 do
        local id = LinkID(GetInventoryItemLink("player", slot))
        if id then me.worn[id] = (me.worn[id] or 0) + 1 end
    end
    if bankOpen then me.bank = Count(BANK_BAGS, {}) end
end

local function ScanCharacter()
    local _
    _, me.class = UnitClass("player")
    me.race, me.side = UnitRace("player"), UnitFactionGroup("player")
    me.level, me.money, me.seen = UnitLevel("player"), GetMoney(), time()
    me.zone, me.guild = GetRealZoneText(), (GetGuildInfo("player"))
    me.xp, me.xpMax, me.rest = UnitXP("player"), UnitXPMax("player"), GetXPExhaustion() or 0
    me.resting = IsResting() and true or false
end

-- One spell named like each profession, which gives its name in your language. (2366 is "Herb Gathering", so 9134 stands for Herbalism.)
local PROFESSIONS = { 2259, 2018, 7411, 4036, 9134, 45357, 25229, 2108, 2575, 8613, 3908 }
local MINOR = { 2550, 3273, 7620 }

local function ScanSkills()
    local wanted, found = {}, {}
    for _, id in ipairs(PROFESSIONS) do wanted[GetSpellInfo(id) or ""] = 1 end
    for _, id in ipairs(MINOR) do wanted[GetSpellInfo(id) or ""] = 2 end
    for i = 1, GetNumSkillLines() do
        local name, header, _, rank, _, _, most = GetSkillLineInfo(i)
        if not header and wanted[name] then found[#found + 1] = { name = name, rank = rank, most = most, minor = wanted[name] == 2 } end
    end
    table.sort(found, function(a, b)
        if a.minor ~= b.minor then return b.minor end
        return a.name < b.name
    end)
    if #found > 0 then me.skills = found end       -- the list can be folded shut in the character window
end

local function ScanLockouts()
    me.lockouts = {}
    for i = 1, GetNumSavedInstances() do
        local name, id, reset, _, locked, extended, _, raid, _, difficulty = GetSavedInstanceInfo(i)
        if (locked or extended) and reset and reset > 0 then
            me.lockouts[#me.lockouts + 1] = { name = name, id = id, ends = time() + reset, raid = raid and true or false, difficulty = difficulty }
        end
    end
end

---------------------------------------------------------------------------
-- What to show
---------------------------------------------------------------------------

-- Characters of this realm, the one you are playing first.
local function Characters()
    local names = {}
    for name in pairs(db.realms[realm]) do names[#names + 1] = name end
    table.sort(names, function(a, b)
        local x, y = db.realms[realm][a], db.realms[realm][b]
        if (x == me) ~= (y == me) then return x == me end
        if (x.level or 0) ~= (y.level or 0) then return (x.level or 0) > (y.level or 0) end
        return a < b
    end)
    return names
end

local function NameOf(name)
    local color = RAID_CLASS_COLORS[db.realms[realm][name].class] or { r = 1, g = 1, b = 1 }
    return string.format("|cff%02x%02x%02x%s|r", color.r * 255, color.g * 255, color.b * 255, name)
end

local function Span(seconds)
    if seconds >= 86400 then return string.format("%d day%s", math.floor(seconds / 86400), seconds >= 172800 and "s" or "") end
    if seconds >= 3600 then return string.format("%d hour%s", math.floor(seconds / 3600), seconds >= 7200 and "s" or "") end
    return math.max(1, math.floor(seconds / 60)) .. " min"
end

-- Rested experience now. Resting fills 5% of a level in 8 hours, and a quarter of that outside an inn or city, up to one and a half levels.
local function Rested(alt)
    if not alt.xpMax or alt.xpMax == 0 or alt.level >= 80 then return nil end
    local gained = alt == me and 0 or (time() - alt.seen) / 28800 * 0.05 * alt.xpMax * (alt.resting and 1 or 0.25)
    return math.min(1.5, (alt.rest + gained) / alt.xpMax)
end

-- Bags, bank and worn, for one item and character.
local function Owned(alt, id)
    return alt.bags and alt.bags[id] or 0, alt.bank and alt.bank[id] or 0, alt.worn and alt.worn[id] or 0
end

local function Places(bags, bank, worn)
    local parts = {}
    if bags > 0 then parts[#parts + 1] = "bags " .. bags end
    if bank > 0 then parts[#parts + 1] = "bank " .. bank end
    if worn > 0 then parts[#parts + 1] = "worn" .. (worn > 1 and " " .. worn or "") end
    return table.concat(parts, ", ")
end

local function CollectItems(words)
    local totals, found = {}, {}
    for _, alt in pairs(db.realms[realm]) do
        for _, place in ipairs({ "bags", "bank", "worn" }) do
            for id, count in pairs(alt[place] or {}) do totals[id] = (totals[id] or 0) + count end
        end
    end
    for id, count in pairs(totals) do
        local name, _, quality = GetItemInfo(id)
        local fits, lower = true, string.lower(name or "item " .. id)
        for _, word in ipairs(words) do fits = fits and string.find(lower, word, 1, true) end
        if fits then found[#found + 1] = { item = id, name = name or "Item " .. id, quality = quality or 1, count = count } end
    end
    table.sort(found, function(a, b)
        if a.quality ~= b.quality then return a.quality > b.quality end
        if a.name ~= b.name then return a.name < b.name end
        return a.item < b.item
    end)
    return found
end

local function Refresh(keep)
    local entries, words = {}, search.Words()
    if tab == 2 or #words > 0 then
        entries = CollectItems(words)
        list.empty = "No such item. Open each character's bank once to include it."
    elseif tab == 1 then
        for _, name in ipairs(Characters()) do entries[#entries + 1] = { character = name } end
    elseif tab == 3 then
        for _, name in ipairs(Characters()) do entries[#entries + 1] = { skills = name } end
    else
        for _, name in ipairs(Characters()) do
            for _, lock in ipairs(db.realms[realm][name].lockouts or {}) do
                if lock.ends > time() then entries[#entries + 1] = { lock = lock, name = name } end
            end
        end
        list.empty = "No character is locked to a dungeon or raid"
    end
    for i, button in ipairs(tabButtons) do UI.Mark(button, i == tab and #words == 0 or i == 2 and #words > 0) end
    list.Set(entries, keep)
    local sum = 0
    for _, alt in pairs(db.realms[realm]) do sum = sum + (alt.money or 0) end
    totalText:SetText("All characters on " .. realm .. ": " .. UI.Money(sum))
end

local function DrawRow(row, entry)
    if entry.item then
        row.icon:SetTexture(GetItemIcon(entry.item) or UI.UNKNOWN_ICON)
        row.name:SetText(Color(UI.QUALITY[entry.quality], entry.name))
        row.right:SetText("x" .. entry.count)
        local parts = {}
        for _, name in ipairs(Characters()) do
            local bags, bank, worn = Owned(db.realms[realm][name], entry.item)
            if bags + bank + worn > 0 then parts[#parts + 1] = name .. " " .. bags + bank + worn end
        end
        row.text:SetText(table.concat(parts, ", "))
        return
    end
    local name = entry.character or entry.skills or entry.name
    local alt = db.realms[realm][name]
    row.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    if CLASS_ICON_TCOORDS[alt.class] and not entry.lock then
        row.icon:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
        row.icon:SetTexCoord(unpack(CLASS_ICON_TCOORDS[alt.class]))
    elseif entry.lock then
        row.icon:SetTexture("Interface\\Icons\\" .. (entry.lock.raid and "INV_Misc_Head_Dragon_01" or "INV_Misc_Key_10"))
    end
    if entry.character then
        row.name:SetText(NameOf(name) .. "  level " .. (alt.level or "?") .. " " .. (alt.race or "") .. (alt.guild and "  <" .. alt.guild .. ">" or ""))
        row.right:SetText(UI.Money(alt.money))
        local rested = Rested(alt)
        row.text:SetText((alt == me and "Playing now" or "Seen " .. Span(time() - alt.seen) .. " ago") .. " in " .. (alt.zone or "?")
            .. (alt.xpMax and alt.xpMax > 0 and alt.level < 80 and string.format(".  %d%% to the next level, %d%% rested", alt.xp / alt.xpMax * 100, rested * 100) or "")
            .. (alt.bank and "" or ".  Bank not seen yet"))
    elseif entry.skills then
        row.name:SetText(NameOf(name))
        local parts = {}
        for _, skill in ipairs(alt.skills or {}) do
            parts[#parts + 1] = (skill.minor and skill.name or Color("ffd100", skill.name)) .. " " .. skill.rank .. "/" .. skill.most
        end
        row.text:SetText(#parts > 0 and table.concat(parts, "   ") or "No professions")
        row.text:SetTextColor(1, 1, 1)
    else
        row.name:SetText(entry.lock.name .. (entry.lock.difficulty and entry.lock.difficulty ~= "" and Color("9d9d9d", "  " .. entry.lock.difficulty) or ""))
        row.right:SetText("resets in " .. Span(entry.lock.ends - time()))
        row.text:SetText(NameOf(name) .. ", ID " .. entry.lock.id)
    end
end

local function CreateWindow()
    window = UI.Window(WIDTH, HEIGHT, db)
    search = UI.Search(window, "Find an item", 200, function() Refresh() end)
    for i, name in ipairs(TABS) do
        tabButtons[i] = UI.PutButton(window, name, 8 + (i - 1) * 104, -30, 100, function()
            tab = i
            search.Clear()
            Refresh()
        end)
    end
    list = UI.List(window, { left = 12, top = -60, width = WIDTH - 24, rows = 11, height = 30, icon = true, pager = true, aged = true, rightWidth = 180,
        draw = function(row, entry)
            row.icon:SetTexCoord(0, 1, 0, 1)
            row.text:SetTextColor(0.6, 0.6, 0.6)
            DrawRow(row, entry)
        end,
        click = function(entry)
            if entry.item then
                UI.ItemClick(entry.item, entry.name, entry.quality)
            elseif entry.skills then
                Print(entry.skills .. ": use CraftFinder on that character to see its recipes.")
            end
        end,
        tip = function(entry)
            if entry.item then UI.ItemTip(entry.item) else GameTooltip:AddLine(entry.character or entry.skills or entry.name, 1, 0.82, 0) end
        end })
    totalText = UI.Label(window, nil, "RIGHT")
    totalText:SetPoint("BOTTOMRIGHT", -14, 20)
    window:SetScript("OnShow", function() Refresh() end)
end

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------

local function OnItem(tooltip)
    if not db.tips or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = LinkID(link)
    if not id then return end
    labelled[tooltip] = true
    local shown, total, holders = 0, 0, 0
    for _, name in ipairs(Characters()) do
        local bags, bank, worn = Owned(db.realms[realm][name], id)
        local count = bags + bank + worn
        if count > 0 then
            total, holders = total + count, holders + 1
            if shown < TIP_LINES then
                shown = shown + 1
                tooltip:AddDoubleLine(NameOf(name), count .. "  (" .. Places(bags, bank, worn) .. ")", 1, 1, 1, 1, 1, 1)
            end
        end
    end
    if holders > 1 then tooltip:AddDoubleLine("All characters", total, 1, 0.82, 0, 1, 0.82, 0) end
    if shown > 0 then tooltip:Show() end
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

core:Hide()
core:SetScript("OnUpdate", function(self)       -- bag events come in bursts, so wait a moment
    if GetTime() < scanAt then return end
    self:Hide()
    ScanItems()
    ScanSkills()
    ScanCharacter()
    if window:IsShown() then Refresh(true) end
end)

local function ScanSoon()
    scanAt = GetTime() + 0.5
    core:Show()
end

core:RegisterEvent("ADDON_LOADED")
core:RegisterEvent("PLAYER_LOGIN")
core:SetScript("OnEvent", function(_, event, arg)
    if event == "ADDON_LOADED" then
        if arg ~= ADDON then return end
        if type(AltTrackerDB) ~= "table" then AltTrackerDB = {} end
        db = AltTrackerDB
        db.realms = db.realms or {}
        if db.tips == nil then db.tips = true end
    elseif event == "PLAYER_LOGIN" then
        realm = GetRealmName()
        db.realms[realm] = db.realms[realm] or {}
        local name = UnitName("player")
        db.realms[realm][name] = db.realms[realm][name] or {}
        me = db.realms[realm][name]
        ScanCharacter()
        CreateWindow()
        UI.Options(ADDON, "Gold, items, professions and lockouts of all your characters.", "/alts", db, { { "Show who owns an item in its tooltip", "tips", "tips" } })
        for _, other in ipairs({ "BAG_UPDATE", "PLAYER_MONEY", "PLAYER_LEVEL_UP", "PLAYER_XP_UPDATE", "SKILL_LINES_CHANGED", "UNIT_INVENTORY_CHANGED",
            "PLAYERBANKSLOTS_CHANGED", "PLAYER_UPDATE_RESTING", "ZONE_CHANGED_NEW_AREA", "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "UPDATE_INSTANCE_INFO",
            "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT" }) do
            core:RegisterEvent(other)
        end
        for _, tooltipName in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
    elseif event == "PLAYER_LOGOUT" then
        ScanCharacter()
    elseif event == "UPDATE_INSTANCE_INFO" then
        ScanLockouts()
    elseif event == "PLAYER_ENTERING_WORLD" then
        RequestRaidInfo()       -- the answer is UPDATE_INSTANCE_INFO
        ScanSoon()
    elseif event == "BANKFRAME_CLOSED" then
        bankOpen = false
    elseif event == "UNIT_INVENTORY_CHANGED" and arg ~= "player" then
        return
    else
        if event == "BANKFRAME_OPENED" then bankOpen = true end
        ScanSoon()
    end
end)

SLASH_ALTTRACKER1 = "/alts"
SLASH_ALTTRACKER2 = "/alttracker"
SlashCmdList["ALTTRACKER"] = function(msg)
    msg = UI.Trim(msg)
    local command, rest = string.match(msg, "^(%S*)%s*(.*)$")
    command = string.lower(command)
    if command == "tips" then
        db.tips = not db.tips
        Print("item tooltip lines " .. (db.tips and "on." or "off."))
    elseif command == "center" then
        window.Center()
    elseif command == "forget" and rest ~= "" then
        for name, alt in pairs(db.realms[realm]) do
            if string.lower(name) == string.lower(rest) then
                if alt == me then
                    Print("you are playing that character.")
                elseif UI.Confirm("forget " .. name, true) then
                    db.realms[realm][name] = nil
                    Print(name .. " forgotten.")
                    if window:IsShown() then Refresh() end
                end
                return
            end
        end
        Print("no character called " .. rest .. ".")
    elseif msg ~= "" then
        window:Show()
        search:SetText(msg)
        Refresh()
    else
        UI.SetShown(window, not window:IsShown())
    end
end
