-- Profession Ledger - recipe window, attached materials window, export box, minimap button.
local ADDON, PL = ...
local D = ProfessionLedgerDB_Static

local ROW_H, W_MAIN, W_SIDE, H = 32, 560, 420, 660
local LIST_ROWS = 9
local BACKDROP = {
	bgFile = "Interface\\ChatFrame\\ChatFrameBackground", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
	tile = false, edgeSize = 24, insets = { left = 6, right = 6, top = 6, bottom = 6 },
}
local INSET = {
	bgFile = "Interface\\ChatFrame\\ChatFrameBackground", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
	tile = false, edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

local main, side, export
local prof, recipes, mats = nil, {}, {}
local selRecipe, selMat

------------------------------------------------------------------- widgets
local function Window(name, parent, w, title)
	local f = CreateFrame("Frame", name, parent)
	f:SetWidth(w); f:SetHeight(H)
	f:SetBackdrop(BACKDROP); f:SetBackdropColor(0.05, 0.05, 0.07, 0.96)
	f:EnableMouse(true)
	f.title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	f.title:SetPoint("TOPLEFT", 16, -14); f.title:SetText(title)
	f.close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	f.close:SetPoint("TOPRIGHT", -4, -4)
	return f
end

local function Check(parent, name, label, tip, get, set)
	local c = CreateFrame("CheckButton", name, parent, "UICheckButtonTemplate")
	c:SetWidth(22); c:SetHeight(22)
	local t = _G[name .. "Text"]
	t:SetFontObject(GameFontHighlightSmall); t:SetText(label)
	c:SetHitRectInsets(0, -t:GetStringWidth() - 4, 0, 0)
	c:SetScript("OnShow", function(self) self:SetChecked(get()) end)
	c:SetScript("OnClick", function(self) set(self:GetChecked() and true or nil); PL.UpdateUI() end)
	c:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT"); GameTooltip:SetText(label); GameTooltip:AddLine(tip, 1, 1, 1, 1); GameTooltip:Show()
	end)
	c:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return c
end

local function Button(parent, text, w, click)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetWidth(w); b:SetHeight(20); b:SetText(text); b:SetScript("OnClick", click)
	return b
end

-- Fixed-height virtual list. row(btn, entry) fills a row.
local function List(name, parent, w, rows, fill, click, enter)
	local box = CreateFrame("Frame", nil, parent)
	box:SetWidth(w); box:SetHeight(rows * ROW_H + 10)
	box:SetBackdrop(INSET); box:SetBackdropColor(0, 0, 0, 0.5); box:SetBackdropBorderColor(0.4, 0.4, 0.4)
	local sf = CreateFrame("ScrollFrame", name, box, "FauxScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", 5, -5); sf:SetPoint("BOTTOMRIGHT", -27, 5)
	box.sf, box.rows, box.data = sf, {}, {}
	function box:Update()
		FauxScrollFrame_Update(sf, #self.data, rows, ROW_H)
		local off = FauxScrollFrame_GetOffset(sf)
		for i, b in ipairs(self.rows) do
			local e = self.data[i + off]
			b.entry = e
			if e then
				fill(b, e)
				if b.selected then b.sel:Show() else b.sel:Hide() end
				b:Show()
			else b:Hide() end
		end
	end
	function box:Set(data)
		self.data = data
		-- a shorter list can leave the scroll offset past its end
		local maxOff = math.max(0, #data - rows)
		if FauxScrollFrame_GetOffset(sf) > maxOff then
			FauxScrollFrame_SetOffset(sf, maxOff)
			_G[name .. "ScrollBar"]:SetValue(maxOff * ROW_H)
		end
		self:Update()
	end
	sf:SetScript("OnVerticalScroll", function(self, v) FauxScrollFrame_OnVerticalScroll(self, v, ROW_H, function() box:Update() end) end)
	for i = 1, rows do
		local b = CreateFrame("Button", nil, box)
		b:SetHeight(ROW_H); b:SetWidth(w - 34)
		b:SetPoint("TOPLEFT", 6, -5 - (i - 1) * ROW_H)
		b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
		b.sel = b:CreateTexture(nil, "BACKGROUND"); b.sel:SetAllPoints(); b.sel:SetTexture(1, 0.82, 0, 0.15)
		b.icon = b:CreateTexture(nil, "ARTWORK"); b.icon:SetWidth(26); b.icon:SetHeight(26); b.icon:SetPoint("LEFT", 2, 0)
		b.right = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.right:SetPoint("TOPRIGHT", -4, -4); b.right:SetWidth(76); b.right:SetJustifyH("RIGHT")
		b.name = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); b.name:SetPoint("TOPLEFT", 34, -3); b.name:SetWidth(w - 34 - 34 - 84)
		b.name:SetJustifyH("LEFT"); b.name:SetHeight(13)
		b.sub = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); b.sub:SetPoint("TOPLEFT", 34, -17); b.sub:SetWidth(w - 34 - 38)
		b.sub:SetJustifyH("LEFT"); b.sub:SetHeight(12)
		b:SetScript("OnClick", function(self) if self.entry then click(self.entry) end end)
		b:SetScript("OnEnter", function(self) if self.entry then enter(self, self.entry) end end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		box.rows[i] = b
	end
	return box
end

-- Scrolling text pane
local function Pane(name, parent, w, h)
	local box = CreateFrame("Frame", nil, parent)
	box:SetWidth(w); box:SetHeight(h)
	box:SetBackdrop(INSET); box:SetBackdropColor(0, 0, 0, 0.5); box:SetBackdropBorderColor(0.4, 0.4, 0.4)
	local sf = CreateFrame("ScrollFrame", name, box, "UIPanelScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", 8, -8); sf:SetPoint("BOTTOMRIGHT", -28, 7)
	local child = CreateFrame("Frame", nil, sf)
	child:SetWidth(w - 40); child:SetHeight(10)
	sf:SetScrollChild(child)
	local fs = child:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	fs:SetPoint("TOPLEFT"); fs:SetWidth(w - 42); fs:SetJustifyH("LEFT"); fs:SetJustifyV("TOP"); fs:SetSpacing(2)
	function box:SetText(t, keep)
		fs:SetText(t); child:SetHeight(math.max(10, fs:GetHeight() + 6)); sf:UpdateScrollChildRect()
		if not keep then sf:SetVerticalScroll(0) end
	end
	return box
end

------------------------------------------------------------------- content
local function SkillColor(r)
	local rank = PL.skills[prof] and PL.skills[prof].rank or 0
	if rank < r.s then return "ff4040" elseif rank < r.y then return "ff8040" elseif rank < (r.y + r.g) / 2 then return "ffff00"
	elseif rank < r.g then return "40c040" end
	return "808080"
end

local function MakesText(r)
	if not r.d or r.d == "" then return r.i and PL.ItemName(r.i) or "|cff808080Enchantment or effect|r" end
	return r.d
end

local function RecipeDetail(e)
	local r, t = e.r, {}
	t[#t + 1] = "|cffffd100" .. PL.RecipeName(e.id, r) .. "|r   |cff" .. SkillColor(r) .. "skill " .. (r.e and "about " or "") .. r.s .. "|r |cff808080(yellow " .. r.y .. ", grey " .. r.g .. ")|r"
	local made = MakesText(r)
	if r.i then
		local n = r.x and (r.c ~= r.x and (r.c .. "-" .. r.x) or r.x) or 1
		made = (n ~= 1 and (n .. "x ") or "") .. PL.ItemName(r.i) .. (r.d and ("\n" .. r.d) or "")
	end
	t[#t + 1] = "\n|cffffd100Provides|r\n" .. made
	if r.sp then t[#t + 1] = "|cffff8040Requires specialization: " .. r.sp .. "|r" end
	if r.t then t[#t + 1] = "|cffa0a0a0Tools: " .. r.t .. "|r" end
	t[#t + 1] = "\n|cffffd100Where to get it|r"
	local lines = PL.AllSourceLines(r.src)
	if #lines == 0 then lines[1] = "|cff808080No source exists in the server database. It may be unobtainable, or taught by a script.|r" end
	for _, l in ipairs(lines) do t[#t + 1] = l end
	local boe
	for _, s in ipairs(r.src) do if s.it and D.items[s.it] and D.items[s.it][3] ~= 1 and PL.SourceState(s) then boe = true end end
	if boe then t[#t + 1] = "|cff808080The recipe item is not bind on pickup, so it can also be bought or traded.|r" end
	t[#t + 1] = "\n|cffffd100Materials|r"
	local m = PL.Reagents(r)
	for i = 1, #m, 2 do
		local have = GetItemCount(m[i], true)
		t[#t + 1] = "|cff" .. (have >= m[i + 1] and "40c040" or "ff6060") .. have .. "/" .. m[i + 1] .. "|r " .. PL.ItemName(m[i])
	end
	if #m == 0 then t[#t + 1] = "None" end
	return table.concat(t, "\n")
end

local function MatDetail(e)
	local t = { PL.ItemName(e.id) .. "   |cff" .. (e.done and "40c040" or "ff6060") .. e.have .. " / " .. e.need .. "|r |cff808080(bags and bank)|r", "", "|cffffd100Where to find it|r" }
	local lines = PL.AllSourceLines(D.materials[e.id])
	if #lines == 0 then lines[1] = "|cff808080No source is available at your progression tier.|r" end
	for _, l in ipairs(lines) do t[#t + 1] = l end
	t[#t + 1] = "\n|cffffd100Used by|r"
	local n = 0
	local pool = PL.db.selOnly and selRecipe and { selRecipe } or recipes
	for _, r in ipairs(pool) do
		local m = PL.Reagents(r.r)
		for i = 1, #m, 2 do
			if m[i] == e.id then
				n = n + 1
				if n <= 12 then t[#t + 1] = m[i + 1] .. "x for " .. PL.RecipeName(r.id, r.r) end
			end
		end
	end
	if n > 12 then t[#t + 1] = "|cff808080+" .. (n - 12) .. " more recipes|r" end
	if n == 0 then t[#t + 1] = "|cff808080Intermediate crafting steps|r" end
	return table.concat(t, "\n")
end

local function LinkClick(link)
	if link and IsModifiedClick() then HandleModifiedItemClick(link); return true end
end

------------------------------------------------------------------- update
local function UpdateSide(keep)
	if not side:IsShown() then return end
	local pool = recipes
	if PL.db.selOnly then pool = selRecipe and { selRecipe } or {} end
	mats = PL.BuildMaterials(pool, PL.db.raw)
	local cur
	for _, m in ipairs(mats) do if m.id == selMat then cur = m end end
	cur = cur or mats[1]
	keep = keep and cur and cur.id == selMat
	selMat = cur and cur.id
	side.list:Set(mats)
	side.detail:SetText(cur and MatDetail(cur) or "", keep)
	local miss = 0
	for _, m in ipairs(mats) do if not m.done then miss = miss + 1 end end
	side.count:SetText(#mats .. " materials, " .. miss .. " still short")
end

function PL.IsShown() return main and main:IsShown() end

function PL.UpdateUI()
	if not PL.IsShown() then return end
	local x, first = 14, nil
	for _, id in ipairs(PL.ORDER) do
		local b = main.tabs[id]
		if PL.skills[id] then
			first = first or id
			b:ClearAllPoints(); b:SetPoint("TOPLEFT", x, -38); b:Show(); x = x + 38
		else b:Hide() end
	end
	if not prof or not PL.skills[prof] then prof = PL.db.last and PL.skills[PL.db.last] and PL.db.last or first; selRecipe = nil end
	for id, b in pairs(main.tabs) do b:SetChecked(id == prof) end
	local tier = PL.Tier()
	main.tier:SetText("Tier " .. tier .. ": " .. PL.TIER[tier] .. (PL.char.tier and " (manual)" or ""))
	if not prof then
		recipes, selRecipe = {}, nil
		main.list:Set(recipes); main.status:SetText("")
		main.detail:SetText("No crafting profession found on this character. Learn one from a trainer, then reopen this window.")
		main.open:Hide(); UpdateSide()
		return
	end
	local old = selRecipe and selRecipe.id
	local total, known
	recipes, total, known = PL.BuildRecipes(prof)
	selRecipe = nil
	for _, e in ipairs(recipes) do if e.id == old then selRecipe = e end end
	selRecipe = selRecipe or recipes[1]
	local s = PL.skills[prof]
	main.status:SetText(GetSpellInfo(PL.PROF[prof].spell) .. " " .. s.rank .. "/" .. s.max .. "   |cff40c040" .. known .. " known|r of " .. total
		.. " available   |cffffd100" .. #recipes .. " listed|r")
	main.open:Show()
	if PL.char.scanned[prof] then main.open:SetText("Rescan") else main.open:SetText("|cffff4040Scan now|r") end
	main.list:Set(recipes)
	local note = PL.char.scanned[prof] and "" or "|cffff4040Your known recipes have not been read yet. Click \"Scan now\"; it opens the profession window once.|r\n\n"
	main.detail:SetText(note .. (selRecipe and RecipeDetail(selRecipe) or "|cff40c040Nothing left to learn with these filters.|r"), selRecipe and selRecipe.id == old)
	UpdateSide(true)
end

------------------------------------------------------------------- build
function PL.ResetPosition()
	if not main then return end
	main:ClearAllPoints()
	local p = PL.db.pos
	if p then main:SetPoint(p[1], UIParent, p[1], p[2], p[3]) else main:SetPoint("CENTER", -W_SIDE / 2, 0) end
end

local function BuildMain()
	main = Window("ProfessionLedgerFrame", UIParent, W_MAIN, "Profession Ledger")
	main:SetFrameStrata("HIGH"); main:SetToplevel(true)
	main:SetMovable(true); main:SetClampedToScreen(true); main:SetClampRectInsets(0, W_SIDE - 4, 0, 0)
	 main:RegisterForDrag("LeftButton")
	main:SetScript("OnDragStart", main.StartMoving)
	main:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local p, _, _, x, y = self:GetPoint()
		PL.db.pos = { p, x, y }
	end)
	tinsert(UISpecialFrames, "ProfessionLedgerFrame")
	PL.ResetPosition()
	-- keep both windows on screen when the UI is small (4:3, high UI scale)
	local room = UIParent:GetWidth() / (W_MAIN + W_SIDE + 10)
	if room < 1 then main:SetScale(room) end

	main.tier = main:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); main.tier:SetPoint("TOPRIGHT", -38, -18)

	main.tabs = {}
	for _, id in ipairs(PL.ORDER) do
		local b = CreateFrame("CheckButton", nil, main)
		b:SetWidth(32); b:SetHeight(32)
		local name, _, icon = GetSpellInfo(PL.PROF[id].spell)
		b:SetNormalTexture(icon); b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
		b:SetCheckedTexture("Interface\\Buttons\\CheckButtonHilight"); b:GetCheckedTexture():SetBlendMode("ADD")
		b:SetScript("OnClick", function() prof = id; PL.db.last = id; selRecipe, selMat = nil, nil; PL.UpdateUI() end)
		b:SetScript("OnEnter", function(self) GameTooltip:SetOwner(self, "ANCHOR_BOTTOM"); GameTooltip:SetText(name); GameTooltip:Show() end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
		main.tabs[id] = b
	end

	main.status = main:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); main.status:SetPoint("TOPLEFT", 16, -76)
	main.open = Button(main, "Rescan", 80, function()
		local p = PL.PROF[prof]
		CastSpellByName((GetSpellInfo(p.open or p.spell)))        -- opening a trade skill is allowed from a click
	end)
	main.open:SetPoint("TOPRIGHT", -16, -72)

	local s = CreateFrame("EditBox", "ProfessionLedgerSearch", main, "InputBoxTemplate")
	s:SetWidth(130); s:SetHeight(18); s:SetPoint("TOPLEFT", 60, -97); s:SetAutoFocus(false)
	s:SetScript("OnTextChanged", function(self) PL.search = strtrim(self:GetText()); PL.Refresh() end)
	s:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
	s:SetScript("OnEnterPressed", s.ClearFocus)
	local sl = main:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); sl:SetPoint("TOPLEFT", 16, -100); sl:SetText("Search")

	local o = function(key) return function() return PL.db[key] end, function(v) PL.db[key] = v end end
	local g, set = o("skillOnly")
	Check(main, "ProfessionLedgerSkill", "My skill only", "Hide recipes that need a higher profession skill than you have now.", g, set):SetPoint("TOPLEFT", 202, -95)
	g, set = o("showFuture")
	Check(main, "ProfessionLedgerFuture", "Later tiers", "Also list recipes that need a progression tier you have not reached.", g, set):SetPoint("TOPLEFT", 312, -95)
	g, set = o("showNone")
	Check(main, "ProfessionLedgerNone", "Unobtainable", "Also list recipes that have no source for your character on this server.", g, set):SetPoint("TOPLEFT", 412, -95)

	main.list = List("ProfessionLedgerList", main, W_MAIN - 28, LIST_ROWS, function(b, e)
		b.icon:SetTexture(PL.RecipeIcon(e.id, e.r))
		b.name:SetText(e.r.i and D.items[e.r.i] and PL.ItemName(e.r.i) or PL.RecipeName(e.id, e.r))
		b.right:SetText("|cff" .. SkillColor(e.r) .. (e.r.e and "~" or "") .. e.r.s .. "|r")
		b.sub:SetText(PL.Brief(e.r.src))
		b.selected = selRecipe == e
	end, function(e)
		if e.r.i and LinkClick(select(2, GetItemInfo(e.r.i))) then return end
		selRecipe = e; main.list:Update(); main.detail:SetText(RecipeDetail(e))
		if PL.db.selOnly then UpdateSide() end
	end, function(self, e)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:SetHyperlink(e.r.i and ("item:" .. e.r.i) or ("enchant:" .. e.id)); GameTooltip:Show()
	end)
	main.list:SetPoint("TOPLEFT", 14, -120)
	local top = 120 + LIST_ROWS * ROW_H + 14
	main.detail = Pane("ProfessionLedgerDetail", main, W_MAIN - 28, H - top - 38)
	main.detail:SetPoint("TOPLEFT", 14, -top)

	Button(main, "Copy list", 90, function() PL.ShowExport() end):SetPoint("BOTTOMLEFT", 14, 13)
	main.sideBtn = Button(main, "Materials", 100, function()
		PL.db.hideSide = not PL.db.hideSide or nil
		if PL.db.hideSide then side:Hide() else side:Show() end
		UpdateSide()
	end)
	main.sideBtn:SetPoint("BOTTOMRIGHT", -14, 13)
end

local function BuildSide()
	side = Window("ProfessionLedgerMaterials", main, W_SIDE, "Materials needed")
	side:SetPoint("TOPLEFT", main, "TOPRIGHT", -4, 0)
	side.close:SetScript("OnClick", function() PL.db.hideSide = true; side:Hide() end)
	side.count = side:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); side.count:SetPoint("TOPLEFT", 16, -40)
	Check(side, "ProfessionLedgerSelOnly", "Selected recipe only", "Count materials for the selected recipe instead of one of every recipe listed.",
		function() return PL.db.selOnly end, function(v) PL.db.selOnly = v end):SetPoint("TOPLEFT", 14, -56)
	Check(side, "ProfessionLedgerRaw", "Raw materials", "Replace bars, bolts and other crafted parts with what they are made from.",
		function() return PL.db.raw end, function(v) PL.db.raw = v end):SetPoint("TOPLEFT", 190, -56)
	local rows = LIST_ROWS + 1
	side.list = List("ProfessionLedgerMatList", side, W_SIDE - 28, rows, function(b, e)
		b.icon:SetTexture(PL.ItemIcon(e.id) or "Interface\\Icons\\INV_Misc_QuestionMark")
		b.name:SetText(PL.ItemName(e.id))
		b.right:SetText("|cff" .. (e.done and "40c040" or "ff6060") .. e.have .. "/" .. e.need .. "|r")
		b.sub:SetText(PL.Brief(D.materials[e.id]))
		b.selected = selMat == e.id
	end, function(e)
		if LinkClick(select(2, GetItemInfo(e.id))) then return end
		selMat = e.id; side.list:Update(); side.detail:SetText(MatDetail(e))
	end, function(self, e)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:" .. e.id); GameTooltip:Show()
	end)
	side.list:SetPoint("TOPLEFT", 14, -82)
	local top = 82 + rows * ROW_H + 14
	side.detail = Pane("ProfessionLedgerMatDetail", side, W_SIDE - 28, H - top - 14)
	side.detail:SetPoint("TOPLEFT", 14, -top)
	if PL.db.hideSide then side:Hide() end
end

function PL.ShowExport()
	if not prof then return end
	if not export then
		export = Window("ProfessionLedgerExport", UIParent, 620, "Copy with Ctrl+C")
		export:SetPoint("CENTER"); export:SetFrameStrata("DIALOG"); tinsert(UISpecialFrames, "ProfessionLedgerExport")
		local sf = CreateFrame("ScrollFrame", "ProfessionLedgerExportScroll", export, "UIPanelScrollFrameTemplate")
		sf:SetPoint("TOPLEFT", 16, -42); sf:SetPoint("BOTTOMRIGHT", -38, 16)
		local e = CreateFrame("EditBox", nil, sf)
		e:SetMultiLine(true); e:SetMaxLetters(0); e:SetFontObject(ChatFontNormal); e:SetWidth(560); e:SetHeight(400); e:SetAutoFocus(false)
		e:SetScript("OnEscapePressed", function() export:Hide() end)
		sf:SetScrollChild(e); export.edit = e
	end
	export:Show()
	export.edit:SetText(PL.ExportText(prof)); export.edit:HighlightText(); export.edit:SetFocus()
end

function PL.Toggle()
	if not main then BuildMain(); main:Hide(); BuildSide() end
	if main:IsShown() then main:Hide() else PL.ScanSkills(); main:Show(); PL.UpdateUI() end
end

------------------------------------------------------------------- minimap button
local mm = CreateFrame("Button", "ProfessionLedgerMinimap", Minimap)
mm:SetWidth(31); mm:SetHeight(31); mm:SetFrameStrata("MEDIUM"); mm:SetFrameLevel(8)
mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local icon = mm:CreateTexture(nil, "BACKGROUND"); icon:SetWidth(20); icon:SetHeight(20); icon:SetPoint("TOPLEFT", 7, -5)
icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
local ring = mm:CreateTexture(nil, "OVERLAY"); ring:SetWidth(53); ring:SetHeight(53); ring:SetPoint("TOPLEFT"); ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
local function Place()
	local a = math.rad(PL.db.angle or 200)
	mm:ClearAllPoints(); mm:SetPoint("CENTER", Minimap, "CENTER", 80 * math.cos(a), 80 * math.sin(a))
end
function PL.UpdateMinimap() if PL.db.hideMinimap then mm:Hide() else mm:Show(); Place() end end
mm:RegisterForDrag("LeftButton")
mm:SetScript("OnDragStart", function(self)
	self:SetScript("OnUpdate", function()
		local x, y = Minimap:GetCenter(); local cx, cy = GetCursorPosition(); local s = Minimap:GetEffectiveScale()
		PL.db.angle = math.deg(math.atan2(cy / s - y, cx / s - x)); Place()
	end)
end)
mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
mm:SetScript("OnClick", function() PL.Toggle() end)
mm:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT"); GameTooltip:SetText("Profession Ledger")
	GameTooltip:AddLine("Click to open. Drag to move.", 1, 1, 1); GameTooltip:Show()
end)
mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
mm:RegisterEvent("PLAYER_LOGIN")
mm:SetScript("OnEvent", function() PL.UpdateMinimap() end)
