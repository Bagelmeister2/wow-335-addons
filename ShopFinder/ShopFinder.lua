-- ShopFinder: what every vendor sells, where and for how much, for 3.3.5a.
--
-- Prices in honor, emblems and other special currency are not in the built-in
-- list. The addon records them from the vendors you visit.

local ADDON = "ShopFinder"
local WIDTH, HEIGHT = 850, 490
local ZONES, VENDORS, SALES = 178, 190, 446     -- column widths
local TOP = -56
local LIST_ROWS, LIST_HEIGHT = 26, 14.8
local ROWS, ROW_HEIGHT = 12, 32
local REGIONS = { "Cities", "East", "Kalimdor", "Outland", "Northrend", "Other" }
local COLORS = { Gray = "9d9d9d", White = "ffffff", Green = "1eff00", Blue = "0070dd", Purple = "a335ee", Orange = "ff8000", Heirloom = "e6cc80" }
local FILTERS = { "Everything", "Limited stock", "Gold only", "Special currency" }
local TIP_VENDORS = 3
local TOOLTIPS = { "GameTooltip", "ItemRefTooltip" }

local db
local vendors, byZone, byNPC, sellers       -- filled the first time they are needed
local items = {}
local labelled = {}
local window, searchBox, titleText, subText, pageText, listText, filterButton
local regionButtons, zoneRows, vendorRows, rows = {}, {}, {}, {}
local region, zone, vendor, itemID = 1, nil, nil, nil   -- itemID: listing who sells one item
local zoneList, results = {}, {}
local listOffset, offset, filter = 0, 0, 1
local lastZone, hereZone
local refreshAt, recordAt
local core = CreateFrame("Frame")

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff4aa3ffShopFinder|r: " .. msg)
end

local function Trim(text) return (string.gsub(text or "", "^%s*(.-)%s*$", "%1")) end
local function Color(color, text) return "|cff" .. color .. text .. "|r" end
local function SetShown(frame, shown) if shown then frame:Show() else frame:Hide() end end

---------------------------------------------------------------------------
-- Data
---------------------------------------------------------------------------

local function Item(id)
    local item = items[id]
    if not item then
        local name, quality, level, price, count = string.match(ShopFinderItems[id], "^(.-)~(.-)~(.-)~(.-)~(.*)$")
        item = { id = id, name = name, quality = quality, level = tonumber(level), price = tonumber(price), count = tonumber(count) or 1 }
        items[id] = item
    end
    return item
end

local function Load()
    if vendors then return end
    vendors, byZone, byNPC, sellers = {}, {}, {}, {}
    local lists = {}
    for number, line in ipairs(ShopFinderLists) do
        local list = { vendors = {} }
        for text in string.gmatch(line, "[^;]+") do
            local id, stock, restock, cost, gold = string.match(text .. ",,,,", "^(%d+),([^,]*),([^,]*),([^,]*),([^,]*)")
            local sale = { id = tonumber(id), stock = tonumber(stock), restock = ShopFinderRestock[tonumber(restock)],
                cost = tonumber(cost), gold = cost == "" or gold == "g", list = list }
            list[#list + 1] = sale
            sellers[sale.id] = sellers[sale.id] or {}
            table.insert(sellers[sale.id], sale)
        end
        lists[number] = list
    end
    for number, line in ipairs(ShopFinderVendors) do
        local entry = { zone = line[1], name = line[2], title = line[3], spot = line[4], npc = line[5], list = lists[line[6]] }
        entry.text = string.lower(entry.name .. " " .. entry.title .. " " .. ShopFinderZones[entry.zone][1] .. " " .. entry.spot)
        vendors[number] = entry
        byNPC[entry.npc] = entry
        byZone[entry.zone] = byZone[entry.zone] or {}
        table.insert(byZone[entry.zone], entry)
        table.insert(entry.list.vendors, entry)
    end
    ShopFinderLists, ShopFinderVendors = nil, nil       -- the packed copies are no longer needed
end

local function Coins(copper)
    local gold, silver, rest = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if gold > 0 then parts[#parts + 1] = gold .. Color("ffd700", "g") end
    if silver > 0 then parts[#parts + 1] = silver .. Color("c7c7cf", "s") end
    if rest > 0 or #parts == 0 then parts[#parts + 1] = rest .. Color("eda55f", "c") end
    return table.concat(parts, " ")
end

-- The special part of a price, or nil if you have not visited such a vendor yet.
local function CostText(cost)
    local known = db.costs[cost]
    if not known then return nil end
    local parts = {}
    for _, part in ipairs(known) do parts[#parts + 1] = part.count .. " x " .. part.name end
    if (known.honor or 0) > 0 then parts[#parts + 1] = known.honor .. " honor" end
    if (known.arena or 0) > 0 then parts[#parts + 1] = known.arena .. " arena points" end
    return table.concat(parts, ", ")
end

local function PriceText(sale)
    if not sale.gold then return Color("c080ff", "Special") end
    local item = Item(sale.id)
    return (item.price == 0 and "Free" or Coins(item.price)) .. (sale.cost and Color("c080ff", " + special") or "")
        .. (item.count > 1 and " for " .. item.count or "")
end

local function Passes(sale)
    return filter == 1 or filter == 2 and sale.stock or filter == 3 and not sale.cost or filter == 4 and sale.cost
end

local function NPCID(unit)      -- see IDLens for the GUID layout
    local guid = UnitGUID(unit)
    if not guid or #guid ~= 18 then return nil end
    local kind = string.sub(guid, 5, 5)
    if kind ~= "3" and kind ~= "5" then return nil end
    return tonumber(string.sub(guid, 7, 12), 16)
end

---------------------------------------------------------------------------
-- Recording special prices from an open vendor window
---------------------------------------------------------------------------

local function Record()
    local id = NPCID("npc")
    if not id then return end
    Load()
    local entry = byNPC[id]
    if not entry then return end
    local costs = {}        -- item -> cost number, or false when two prices share one item
    for _, sale in ipairs(entry.list) do
        if sale.cost then costs[sale.id] = costs[sale.id] == nil and sale.cost or false end
    end
    local new = 0
    for i = 1, GetMerchantNumItems() do
        local item = tonumber(string.match(GetMerchantItemLink(i) or "", "item:(%d+)"))
        local cost = item and costs[item]
        if cost and select(7, GetMerchantItemInfo(i)) then
            local honor, arena, count = GetMerchantItemCostInfo(i)
            local price, complete = { honor = honor, arena = arena }, true
            for part = 1, count or 0 do
                local _, amount, link = GetMerchantItemCostItem(i, part)
                local name = string.match(link or "", "%[(.-)%]")
                if name then price[part] = { count = amount, name = name } else complete = false end
            end
            if complete and (#price > 0 or (honor or 0) > 0 or (arena or 0) > 0) then
                if not db.costs[cost] then new = new + 1 end
                db.costs[cost] = price      -- replaced each visit, in case the server changes it
            end
        end
    end
    if new > 0 then
        Print(new .. (new == 1 and " special price recorded." or " special prices recorded."))
        refreshAt = GetTime()
    end
end

---------------------------------------------------------------------------
-- Choosing what to show
---------------------------------------------------------------------------

local function ChooseVendor(entry)
    vendor, itemID, offset = entry, nil, 0
end

local function ChooseZone(number)
    zone, listOffset = number, 0
    region = ShopFinderZones[number][2]
    ChooseVendor(byZone[number][1])
end

local function ScrollTo(entry)
    for i, other in ipairs(byZone[zone]) do
        if other == entry then listOffset = math.max(0, math.min(i - 3, #byZone[zone] - LIST_ROWS)) end
    end
end

local function OpenVendor(entry)
    ChooseZone(entry.zone)
    ChooseVendor(entry)
    ScrollTo(entry)
end

local function FindZone(name)
    name = string.lower(name or "")
    if name == "" then return nil end
    if name == "stormwind city" or name == "city of ironforge" then name = name == "stormwind city" and "stormwind" or "ironforge" end
    for number, entry in ipairs(ShopFinderZones) do
        if string.lower(entry[1]) == name then return number end
    end
end

-- Jumps to the vendor you are talking to or have targeted, or to your zone.
local function Follow()
    local id = NPCID("npc") or UnitExists("target") and NPCID("target")
    local target = id and byNPC[id]
    hereZone = FindZone(GetRealZoneText())
    if target then
        OpenVendor(target)
    elseif hereZone and hereZone ~= lastZone then
        ChooseZone(hereZone)
    end
    lastZone = hereZone
    return target ~= nil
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

local function Place(entry)
    local name = ShopFinderZones[entry.zone][1]
    return Color(entry.zone == hereZone and "40ff40" or "ffd100", name) .. (entry.spot ~= "" and ", near " .. entry.spot or "")
end

local function HasAll(text, words)
    for _, word in ipairs(words) do
        if not string.find(text, word, 1, true) then return false end
    end
    return true
end

-- Vendors who sell an item: your zone first, then the cities.
local function Sellers(id)
    local list = {}
    for _, sale in ipairs(sellers[id]) do
        for _, entry in ipairs(sale.list.vendors) do list[#list + 1] = { sale = sale, vendor = entry } end
    end
    table.sort(list, function(a, b)
        local x, y = a.vendor, b.vendor
        if (x.zone == hereZone) ~= (y.zone == hereZone) then return x.zone == hereZone end
        if x.zone ~= y.zone then return x.zone < y.zone end
        if x.name ~= y.name then return x.name < y.name end
        if x.npc ~= y.npc then return x.npc < y.npc end
        return (a.sale.cost or 0) < (b.sale.cost or 0)
    end)
    return list
end

-- Fills results with { sale = }, { vendor = } or { item = } rows, and returns two headings.
local function Collect()
    wipe(results)
    local words = {}
    for word in string.gmatch(string.lower(searchBox:GetText() or ""), "%S+") do words[#words + 1] = word end
    if itemID then
        for _, row in ipairs(Sellers(itemID)) do
            if Passes(row.sale) then results[#results + 1] = row end
        end
        return "Who sells " .. Item(itemID).name, "Your zone comes first, in green."
    elseif #words == 0 then
        for _, sale in ipairs(vendor and vendor.list or {}) do
            if Passes(sale) then results[#results + 1] = { sale = sale } end
        end
        return vendor.name, (vendor.title ~= "" and vendor.title .. ", " or "") .. Place(vendor)
    end
    if filter == 1 then
        for _, entry in ipairs(vendors) do
            if HasAll(entry.text, words) then results[#results + 1] = { vendor = entry } end
        end
    end
    local found = {}
    for id in pairs(sellers) do
        if HasAll(string.lower(Item(id).name), words) then
            for _, sale in ipairs(sellers[id]) do
                if Passes(sale) then
                    found[#found + 1] = { item = id, sale = sale }
                    break
                end
            end
        end
    end
    table.sort(found, function(a, b)
        local x, y = Item(a.item).name, Item(b.item).name
        if x ~= y then return x < y end
        return a.item < b.item
    end)
    -- Items first: that is what most searches are for.
    local count = #results
    for i = count, 1, -1 do results[i + #found] = results[i] end
    for i, row in ipairs(found) do results[i] = row end
    return "Search results", #found .. " items, " .. count .. " vendors"
end

local function CountVendors(id)
    local count, only = 0, nil
    for _, sale in ipairs(sellers[id]) do
        count = count + #sale.list.vendors
        only = only or sale.list.vendors[1]
    end
    return count, only
end

local function SaleNotes(sale)
    local notes = {}
    if sale.cost then notes[#notes + 1] = Color("c080ff", CostText(sale.cost) or "special price, not recorded yet") end
    if sale.stock then
        notes[#notes + 1] = Color("ff9040", "only " .. sale.stock .. (sale.restock and ", restocks every " .. sale.restock or ""))
    end
    return notes
end

local function DrawRow(row, entry)
    local sale = entry.sale
    if entry.vendor and not sale then       -- a vendor found by searching
        row.icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
        row.name:SetText(entry.vendor.name)
        row.right:SetText(#entry.vendor.list .. " items")
        row.text:SetText((entry.vendor.title ~= "" and entry.vendor.title .. "  " or "") .. Place(entry.vendor))
        return
    end
    local item = Item(sale.id)
    row.icon:SetTexture(GetItemIcon(sale.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
    row.right:SetText(PriceText(sale))
    local notes = SaleNotes(sale)
    if entry.vendor then                    -- one of the vendors who sell an item
        row.name:SetText(entry.vendor.name .. (entry.vendor.title ~= "" and Color("9d9d9d", "  " .. entry.vendor.title) or ""))
        table.insert(notes, 1, Place(entry.vendor))
    else
        row.name:SetText(Color(COLORS[item.quality], item.name))
        if entry.item then
            local count, only = CountVendors(entry.item)
            notes = { count == 1 and "Sold by " .. only.name .. ", " .. Place(only) or "Sold by " .. count .. " vendors" }
        elseif item.level and item.level > 1 then
            table.insert(notes, 1, "Needs level " .. item.level)
        end
    end
    row.text:SetText(table.concat(notes, "  "))
end

local function Refresh()
    Load()
    if not zone then            -- first use; keep an item asked for by a command
        local wantedItem = itemID
        ChooseZone(1)
        itemID = wantedItem
    end
    local title, sub = Collect()
    local browsing = not itemID and Trim(searchBox:GetText()) == ""
    if offset >= #results then offset = 0 end

    for i, button in ipairs(regionButtons) do Mark(button, i == region) end
    wipe(zoneList)
    for number, entry in ipairs(ShopFinderZones) do
        if entry[2] == region then zoneList[#zoneList + 1] = number end
    end
    for i, row in ipairs(zoneRows) do
        local number = zoneList[i]
        row.zone = number
        if number then
            row.label:SetText(ShopFinderZones[number][1])
            Mark(row, number == zone)
        end
        SetShown(row, number)
    end
    local list = byZone[zone]
    for i, row in ipairs(vendorRows) do
        local entry = list[listOffset + i]
        row.vendor = entry
        if entry then
            row.label:SetText(entry.name .. (entry.title ~= "" and Color("9d9d9d", "  " .. entry.title) or ""))
            Mark(row, browsing and entry == vendor)
        end
        SetShown(row, entry)
    end
    listText:SetText(#list > LIST_ROWS and string.format("%d-%d of %d  (scroll)", listOffset + 1,
        math.min(listOffset + LIST_ROWS, #list), #list) or "")

    for i, row in ipairs(rows) do
        local entry = results[offset + i]
        row.entry = entry
        if entry then DrawRow(row, entry) end
        SetShown(row, entry)
    end
    titleText:SetText(title)
    subText:SetText(sub)
    pageText:SetText(#results == 0 and "Nothing to show" .. (filter > 1 and " with this filter" or "")
        or string.format("%d-%d of %d", offset + 1, math.min(offset + ROWS, #results), #results))
    filterButton.label:SetText("Show: " .. FILTERS[filter])
end

local function Turn(pages)
    local new = offset + pages * ROWS
    if new >= 0 and new < #results then
        offset = new
        Refresh()
    end
end

local function ClearSearch()
    searchBox:SetText("")
    searchBox:ClearFocus()
end

local function ItemLink(id)
    local _, link = GetItemInfo(id)
    if link then return link end
    local item = Item(id)       -- not seen by this client yet, so build the link
    return Color(COLORS[item.quality], "|Hitem:" .. id .. ":0:0:0:0:0:0:0:" .. UnitLevel("player") .. "|h[" .. item.name .. "]|h")
end

local function OpenItem(id)
    ClearSearch()
    itemID, offset = id, 0
    Refresh()
end

local function ClickRow(self)
    local entry = self.entry
    if not entry then return end
    if entry.sale and IsShiftKeyDown() then
        ChatEdit_InsertLink(ItemLink(entry.sale.id))
    elseif entry.sale and IsControlKeyDown() then
        DressUpItemLink(ItemLink(entry.sale.id))
    elseif entry.vendor then
        ClearSearch()
        OpenVendor(entry.vendor)
        Refresh()
    else
        OpenItem(entry.sale.id)
    end
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------

local function CreateRows(left)
    for i = 1, ROWS do
        local row = CreateFrame("Button", nil, window)
        row:SetWidth(SALES)
        row:SetHeight(ROW_HEIGHT - 1)
        row:SetPoint("TOPLEFT", left, TOP - 18 - (i - 1) * ROW_HEIGHT)
        Fill(row, 0.12, 0.15, 0.19, 1)
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetWidth(29)
        row.icon:SetHeight(29)
        row.icon:SetPoint("LEFT", 1, 0)
        row.name = Label(row)
        row.name:SetPoint("TOPLEFT", 36, -3)
        row.name:SetWidth(SALES - 176)
        row.name:SetHeight(12)
        row.text = Label(row, "GameFontDisableSmall")
        row.text:SetPoint("BOTTOMLEFT", 36, 3)
        row.text:SetWidth(SALES - 42)
        row.text:SetHeight(12)
        row.right = Label(row, nil, "RIGHT")
        row.right:SetPoint("TOPRIGHT", -6, -3)
        row:SetScript("OnClick", ClickRow)
        row:SetScript("OnEnter", function(self)
            if not self.entry or not self.entry.sale then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink("item:" .. self.entry.sale.id)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[i] = row
    end
end

local function CreateLists()
    for i, name in ipairs(REGIONS) do
        local button = MakeButton(window, 58, 16, name, function()
            ClearSearch()
            for number, entry in ipairs(ShopFinderZones) do
                if entry[2] == i then
                    ChooseZone(number)
                    break
                end
            end
            Refresh()
        end)
        button:SetPoint("TOPLEFT", 8 + (i - 1) % 3 * 60, -35 - math.floor((i - 1) / 3) * 18)
        regionButtons[i] = button
    end
    for i = 1, LIST_ROWS do
        local y = TOP - 18 - (i - 1) * LIST_HEIGHT
        local row = MakeButton(window, ZONES, LIST_HEIGHT - 1, "", function(self)
            ClearSearch()
            ChooseZone(self.zone)
            Refresh()
        end, "LEFT")
        row:SetPoint("TOPLEFT", 8, y)
        zoneRows[i] = row
        row = MakeButton(window, VENDORS, LIST_HEIGHT - 1, "", function(self)
            ClearSearch()
            ChooseVendor(self.vendor)
            Refresh()
        end, "LEFT")
        row:SetPoint("TOPLEFT", 8 + ZONES + 8, y)
        row:EnableMouseWheel(true)      -- the vendor list scrolls on its own
        row:SetScript("OnMouseWheel", function(_, delta)
            listOffset = math.max(0, math.min(listOffset - delta * 5, #byZone[zone] - LIST_ROWS))
            Refresh()
        end)
        vendorRows[i] = row
    end
    listText = Label(window, "GameFontDisableSmall")
    listText:SetPoint("TOPLEFT", 8 + ZONES + 12, TOP)
end

local function CreateWindow()
    window = CreateFrame("Frame", "ShopFinderWindow", UIParent)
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
    tinsert(UISpecialFrames, "ShopFinderWindow")  -- Escape closes it

    local heading = Label(window, "GameFontNormalLarge")
    heading:SetPoint("TOPLEFT", 10, -7)
    heading:SetText("ShopFinder")
    MakeButton(window, 20, 18, "X", function() window:Hide() end):SetPoint("TOPRIGHT", -8, -7)

    searchBox = CreateFrame("EditBox", nil, window)
    searchBox:SetWidth(220)
    searchBox:SetHeight(20)
    searchBox:SetFontObject(GameFontHighlightSmall)
    searchBox:SetAutoFocus(false)
    searchBox:SetTextInsets(6, 6, 0, 0)
    Fill(searchBox, 0, 0, 0, 0.7)
    searchBox:SetPoint("TOPRIGHT", -36, -6)
    searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    searchBox:SetScript("OnTextChanged", function(self)
        -- Typing leaves the one-item list. Clearing the box to open one does not.
        if self:GetText() ~= "" then itemID = nil end
        offset, refreshAt = 0, GetTime() + 0.25     -- wait for a pause in typing
        core:Show()
    end)
    local searchLabel = Label(window, nil, "RIGHT")
    searchLabel:SetPoint("RIGHT", searchBox, "LEFT", -6, 0)
    searchLabel:SetText("Item or vendor")
    CreateLists()

    local left = 8 + ZONES + 8 + VENDORS + 10
    titleText = Label(window, "GameFontNormalSmall")
    titleText:SetPoint("TOPLEFT", left, -37)
    titleText:SetWidth(SALES - 160)
    titleText:SetHeight(12)
    subText = Label(window, "GameFontDisableSmall")
    subText:SetPoint("TOPLEFT", left, TOP)
    subText:SetWidth(SALES)
    subText:SetHeight(12)
    filterButton = MakeButton(window, 150, 16, "", function()
        filter, offset = filter % #FILTERS + 1, 0
        Refresh()
    end)
    filterButton:SetPoint("TOPLEFT", left + SALES - 150, -35)
    CreateRows(left)
    local previous = MakeButton(window, 24, 16, "<", function() Turn(-1) end)
    previous:SetPoint("BOTTOMLEFT", left, 10)
    local following = MakeButton(window, 24, 16, ">", function() Turn(1) end)
    following:SetPoint("LEFT", previous, "RIGHT", 4, 0)
    pageText = Label(window)
    pageText:SetPoint("LEFT", following, "RIGHT", 8, 0)
    local note = Label(window, "GameFontDisableSmall", "RIGHT")
    note:SetPoint("BOTTOMRIGHT", -10, 12)
    note:SetText("Prices are before reputation discounts.")
    window:Hide()
end

---------------------------------------------------------------------------
-- Item tooltips
---------------------------------------------------------------------------

local function OnItem(tooltip)
    if not db.tips or labelled[tooltip] then return end
    local _, link = tooltip:GetItem()
    local id = link and tonumber(string.match(link, "item:(%d+)"))
    if not id then return end
    labelled[tooltip] = true
    Load()
    if not sellers[id] then return end
    local count, sale = CountVendors(id), sellers[id][1]
    local price = not sale.gold and CostText(sale.cost) or PriceText(sale)
    tooltip:AddDoubleLine(count == 1 and "Sold by 1 vendor" or "Sold by " .. count .. " vendors", price, 0.29, 0.64, 1, 1, 1, 1)
    if count <= TIP_VENDORS then
        for _, row in ipairs(Sellers(id)) do
            tooltip:AddLine(row.vendor.name .. ", " .. ShopFinderZones[row.vendor.zone][1], 0.7, 0.7, 0.7)
        end
    end
    tooltip:Show()  -- resizes the tooltip
end

---------------------------------------------------------------------------
-- Events and commands
---------------------------------------------------------------------------

for _, event in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "MERCHANT_SHOW", "MERCHANT_UPDATE" }) do core:RegisterEvent(event) end
core:Hide()
core:SetScript("OnUpdate", function()
    local now = GetTime()
    if recordAt and now >= recordAt then
        recordAt = nil
        Record()
    end
    if refreshAt and now >= refreshAt then
        refreshAt = nil
        if window:IsShown() then Refresh() end
    end
    if not recordAt and not refreshAt then core:Hide() end
end)
core:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON then return end
        if type(ShopFinderDB) ~= "table" then ShopFinderDB = {} end
        db = ShopFinderDB
        if db.tips == nil then db.tips = true end
        if type(db.costs) ~= "table" then db.costs = {} end
        db.x, db.y = db.x or 0, db.y or 0
    elseif event == "PLAYER_LOGIN" then
        CreateWindow()
        for _, tooltipName in ipairs(TOOLTIPS) do
            local tooltip = _G[tooltipName]
            tooltip:HookScript("OnTooltipSetItem", OnItem)
            tooltip:HookScript("OnTooltipCleared", function(self) labelled[self] = nil end)
        end
    elseif window then
        recordAt = GetTime() + 0.5      -- item names can arrive a moment later
        core:Show()
    end
end)

SLASH_SHOPFINDER1 = "/shop"
SlashCmdList["SHOPFINDER"] = function(msg)
    msg = Trim(msg)
    local command = string.lower(msg)
    local id = tonumber(string.match(msg, "item:(%d+)"))
    if command == "tips" then
        db.tips = not db.tips
        Print("item tooltip lines " .. (db.tips and "on." or "off."))
    elseif command == "forget" then
        wipe(db.costs)
        Print("recorded special prices cleared.")
        if window:IsShown() then Refresh() end
    elseif command == "center" then
        db.x, db.y = 0, 0
        window:ClearAllPoints()
        window:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    elseif msg ~= "" then
        Load()
        hereZone = FindZone(GetRealZoneText())
        if id and not sellers[id] then
            Print("no vendor on the list sells that item.")
            return
        end
        filter, offset = 1, 0
        window:Show()
        if id then
            OpenItem(id)
        else
            itemID = nil
            searchBox:SetText(msg)
            Refresh()
        end
    elseif window:IsShown() then
        window:Hide()
    else
        Load()
        if Follow() then ClearSearch() end
        window:Show()
        Refresh()
    end
end
