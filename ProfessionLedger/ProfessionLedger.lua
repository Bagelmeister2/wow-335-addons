-- Profession Ledger - scanning, progression tier and list building (WoW 3.3.5a, no libraries).
local ADDON, PL = ...
ProfessionLedger = PL
local D = ProfessionLedgerDB_Static

-- skill line -> profession spell (for the localized name) and the spell that opens its window
PL.PROF = {
	[171] = { spell = 2259 },  [164] = { spell = 2018 },  [333] = { spell = 7411 }, [202] = { spell = 4036 },
	[773] = { spell = 45357 }, [755] = { spell = 25229 }, [165] = { spell = 2108 }, [197] = { spell = 3908 },
	[186] = { spell = 2575, open = 2656 }, [185] = { spell = 2550 }, [129] = { spell = 3273 },
}
PL.ORDER = { 171, 164, 333, 202, 773, 755, 165, 186, 197, 185, 129 }

-- what completing tier N unlocks (IndividualProgression.h)
PL.TIER = {
	[0] = "Start", "Molten Core", "Onyxia", "Blackwing Lair", "Pre-AQ", "AQ War", "Ahn'Qiraj", "Naxxramas 40", "Pre-TBC",
	"TBC Tier 1", "TBC Tier 2", "TBC Tier 3", "TBC Tier 4", "TBC Tier 5", "WotLK Tier 1", "WotLK Tier 2", "WotLK Tier 3", "WotLK Tier 4", "WotLK Tier 5",
}
local TIER_QUEST = 66000        -- the module rewards hidden quest 66000+N for tier N
local PATCH_SPELL = 81000       -- exists only in clients using the module's patch-S / patch-V

PL.skills = {}                  -- [skill line] = { rank, max }
PL.questTier = nil

function PL.Print(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffd100Profession Ledger:|r " .. msg) end

------------------------------------------------------------------- player state
function PL.Side() return UnitFactionGroup("player") == "Horde" and 2 or 1 end

-- Tier from the completed quests; the level gives a floor, because 61+ needs tier 8 and 71+ tier 13.
function PL.Tier()
	if PL.char.tier then return PL.char.tier end
	local lvl, floor = UnitLevel("player"), 0
	if lvl > 70 then floor = 13 elseif lvl > 60 then floor = 8 end
	return math.max(PL.questTier or 0, floor)
end

function PL.Patched()
	local o = PL.db.reagents
	if o == "stock" then return false elseif o == "patched" then return true end
	return GetSpellInfo(PATCH_SPELL) ~= nil
end
function PL.Reagents(r) return PL.Patched() and r.p or r.m end

local function ReadQuestTier()
	local done, tier = {}, 0
	GetQuestsCompleted(done)
	for i = 1, 18 do if done[TIER_QUEST + i] then tier = i end end
	PL.questTier = tier
end

function PL.ScanSkills()
	PL.skillScanAt = GetTime()                           -- expanding headers fires SKILL_LINES_CHANGED itself
	local byName, found = {}, {}
	for id, p in pairs(PL.PROF) do byName[GetSpellInfo(p.spell) or ""] = id end
	local reopen = {}
	for i = GetNumSkillLines(), 1, -1 do                 -- collapsed headers hide their skills
		local name, header, expanded = GetSkillLineInfo(i)
		if header and not expanded then reopen[name] = true; ExpandSkillHeader(i) end
	end
	for i = 1, GetNumSkillLines() do
		local name, header, _, rank, _, _, max = GetSkillLineInfo(i)
		local id = not header and byName[name]
		if id then found[id] = { rank = rank, max = max } end
	end
	for i = GetNumSkillLines(), 1, -1 do
		local name, header = GetSkillLineInfo(i)
		if header and reopen[name] then CollapseSkillHeader(i) end
	end
	if GetNumSkillLines() == 0 then return end           -- not loaded yet
	PL.skills = found
	for id in pairs(PL.char.known) do                    -- profession was dropped
		if not found[id] then PL.char.known[id] = nil; PL.char.scanned[id] = nil end
	end
end

------------------------------------------------------------------- recipe scan
local recipeProf = {}
for prof, list in pairs(D.recipes) do for id in pairs(list) do recipeProf[id] = prof end end

local function RecipeID(i)
	local link = GetTradeSkillRecipeLink(i)
	return link and tonumber(link:match("|H%a+:(%d+)"))
end

-- full = window just opened: clear the filters, replace the stored list, then put everything back.
-- otherwise only add what is visible (a recipe was learned with the window open).
function PL.ScanTradeSkill(full)
	if PL.scanning or IsTradeSkillLinked() then return end
	if (GetTradeSkillLine()) == "UNKNOWN" or GetNumTradeSkills() == 0 then return end
	PL.scanning = true
	local closed, sub, slot, avail = {}
	if full then
		local box = TradeSkillFrameAvailableFilterCheckButton
		avail = box and box:GetChecked()
		if avail then TradeSkillOnlyShowMakeable(false) end
		if not GetTradeSkillSubClassFilter(0) then
			for i = 1, select("#", GetTradeSkillSubClasses()) do if GetTradeSkillSubClassFilter(i) then sub = i end end
			SetTradeSkillSubClassFilter(0, 1, 1)
		end
		if not GetTradeSkillInvSlotFilter(0) then
			for i = 1, select("#", GetTradeSkillInvSlots()) do if GetTradeSkillInvSlotFilter(i) then slot = i end end
			SetTradeSkillInvSlotFilter(0, 1, 1)
		end
		for i = GetNumTradeSkills(), 1, -1 do
			local name, kind, _, expanded = GetTradeSkillInfo(i)
			if kind == "header" and not expanded then closed[name] = true; ExpandTradeSkillSubClass(i) end
		end
	end
	local known, prof, complete = {}, nil, true
	for i = 1, GetNumTradeSkills() do
		local _, kind = GetTradeSkillInfo(i)
		if kind and kind ~= "header" then
			local id = RecipeID(i)
			if id then known[id] = true; prof = prof or recipeProf[id] else complete = false end
		end
	end
	if full then
		for i = GetNumTradeSkills(), 1, -1 do
			local name, kind = GetTradeSkillInfo(i)
			if kind == "header" and closed[name] then CollapseTradeSkillSubClass(i) end
		end
		if sub then SetTradeSkillSubClassFilter(sub, 1, 1) end
		if slot then SetTradeSkillInvSlotFilter(slot, 1, 1) end
		if avail then TradeSkillOnlyShowMakeable(true) end
	end
	PL.scanning = false
	if not prof then return end
	local store = PL.char.known[prof]
	if full and complete then store = nil; PL.char.scanned[prof] = true end
	store = store or {}
	for id in pairs(known) do store[id] = true end
	PL.char.known[prof] = store
	PL.Refresh()
end

-- Opened windows are authoritative. IsSpellKnown only ever adds to them, so a client that does not
-- report recipes through it costs nothing.
function PL.IsKnown(prof, id)
	local k = PL.char.known[prof]
	return (k and k[id]) or (IsSpellKnown and IsSpellKnown(id)) or false
end

-- "You have learned how to create a new item: X."
local learnPattern
local function OnSystemMessage(msg)
	if not learnPattern then
		if not ERR_LEARN_RECIPE_S then return end
		learnPattern = "^" .. ERR_LEARN_RECIPE_S:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
	end
	local what = msg:match(learnPattern)
	if not what then return end
	what = what:match("|h%[(.-)%]|h") or what
	for prof in pairs(PL.skills) do
		for id, r in pairs(D.recipes[prof] or {}) do
			if GetSpellInfo(id) == what or r.n == what then
				PL.char.known[prof] = PL.char.known[prof] or {}
				PL.char.known[prof][id] = true
			end
		end
	end
	PL.Refresh()
end

------------------------------------------------------------------- names
local QUALITY = { [0] = "9d9d9d", "ffffff", "1eff00", "0070dd", "a335ee", "ff8000", "e6cc80", "e6cc80" }
function PL.ItemName(id, plain)
	local name, _, q = GetItemInfo(id)                   -- localized once the client has cached it
	local s = D.items[id]
	name, q = name or (s and s[1]) or ("item " .. id), q or (s and s[2]) or 1
	return plain and name or ("|cff" .. (QUALITY[q] or "ffffff") .. name .. "|r")
end
function PL.ItemIcon(id)
	return (GetItemIcon and GetItemIcon(id)) or select(10, GetItemInfo(id))
end
function PL.RecipeName(id, r) return GetSpellInfo(id) or r.n end
function PL.RecipeIcon(id, r)
	local _, _, icon = GetSpellInfo(id)
	return (r.i and PL.ItemIcon(r.i)) or icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

------------------------------------------------------------------- sources
PL.KIND = {
	T = "Trainer", V = "Vendor", D = "Drop", W = "World drop", Q = "Quest", O = "Object", L = "Automatic", I = "Discovery", N = "Taught by",
	A = "Crafted", H = "Herbalism", M = "Mining", S = "Skinning", G = "Engineering", F = "Fishing", P = "Pickpocket", E = "Disenchant", R = "Process", B = "Combine", C = "Container",
}
local KCOLOR = { T = "40c0ff", V = "ffd100", D = "ff8060", W = "ff8060", Q = "ffff60", N = "40c0ff", I = "c080ff", L = "80ff80", H = "60e060", M = "d0a070", S = "d0a070", F = "60a0ff", A = "e0e0e0" }

-- 0 = usable now, 1 = later tier, nil = other faction or already gone
local function Avail(o, tier, side)
	if o.f and o.f ~= side then return nil end
	if o.hi and tier > o.hi then return nil end
	return (o.lo and tier < o.lo) and 1 or 0
end

-- NPCs in your zone first, the rest in the order of the data: capitals before other places
local function Nearest(npcs)
	local zone, near, far = GetRealZoneText(), {}, {}
	if not zone or zone == "" then return npcs end
	for _, n in ipairs(npcs) do local l = n.t:find(zone, 1, true) and near or far; l[#l + 1] = n end
	for _, n in ipairs(far) do near[#near + 1] = n end
	return near
end

-- -> state (0/1/nil), tier needed, visible NPC records
function PL.SourceState(s)
	local tier, side = PL.Tier(), PL.Side()
	local st = Avail(s, tier, side)
	local list = s.n or (s.tr and D.trainers[s.tr])
	if not st or not list then return st, s.lo, nil end
	local now, later, need = {}, {}, nil
	for _, id in ipairs(list) do
		local n = D.npc[id]
		local a = Avail(n, tier, side)
		if a == 0 then now[#now + 1] = n
		elseif a == 1 then later[#later + 1] = n; if not need or n.lo < need then need = n.lo end end
	end
	if #now > 0 then return st, s.lo, Nearest(now) end
	if #later > 0 then return 1, math.max(need, s.lo or 0), Nearest(later) end
	return nil
end

local function Here(text)
	local zone = GetRealZoneText()
	return zone and zone ~= "" and text:find(zone, 1, true) and ("|cff40ff40" .. text .. "|r") or text
end

-- One formatted line per source; NPC lists become one indented line each (max per source).
function PL.SourceLines(s, out, max)
	local st, need, npcs = PL.SourceState(s)
	if not st then return nil end
	local head = "|cff" .. (KCOLOR[s.k] or "c0c0c0") .. (PL.KIND[s.k] or "?") .. "|r"
	if s.it then head = head .. " " .. PL.ItemName(s.it) end
	if s.c then head = head .. " |cffa0a0a0(" .. s.c .. (s.rk and (", skill " .. s.rk) or "") .. ")|r" end
	local tag = st == 1 and (" |cffff4040[after tier " .. need .. ": " .. (PL.TIER[need] or "?") .. "]|r") or ""
	if npcs then
		max = max or 8
		if #npcs == 1 then out[#out + 1] = head .. ": " .. Here(npcs[1].t) .. tag
		else
			out[#out + 1] = head .. ":" .. tag
			for i = 1, math.min(#npcs, max) do out[#out + 1] = "    " .. Here(npcs[i].t) end
			local more = #npcs - max
			if more < 0 then more = 0 end
			if s.more and s.more > 0 then out[#out + 1] = "    |cff808080and other vendors in more towns|r"
			elseif more > 0 then out[#out + 1] = "    |cff808080+" .. more .. " more|r" end
		end
	else
		out[#out + 1] = head .. ": " .. Here(s.t or "") .. tag
	end
	return st
end

-- all lines, reachable sources first
function PL.AllSourceLines(list, max)
	local now, later = {}, {}
	for _, s in ipairs(list or {}) do
		local st = PL.SourceState(s)
		if st == 0 then PL.SourceLines(s, now, max) elseif st == 1 then PL.SourceLines(s, later, max) end
	end
	for _, l in ipairs(later) do now[#now + 1] = l end
	return now
end

-- shortest useful description for a list row
function PL.Brief(list)
	local best, bstate
	for _, s in ipairs(list or {}) do
		local st = PL.SourceState(s)
		if st and (not bstate or st < bstate) then best, bstate = s, st end
		if bstate == 0 then break end
	end
	if not best then return "|cff808080No known source on this server|r" end
	local _, need, npcs = PL.SourceState(best)
	local t = best.t
	if npcs then
		t = npcs[1].t .. (#npcs > 1 and (" |cff808080+" .. (#npcs - 1) .. "|r") or "")
		if best.k == "D" and best.c then t = t .. " (" .. best.c .. ")" end
	end
	return "|cff" .. (KCOLOR[best.k] or "c0c0c0") .. PL.KIND[best.k] .. "|r " .. Here(t or "")
		.. (bstate == 1 and (" |cffff4040[tier " .. need .. "]|r") or "")
end

function PL.BestState(list)
	local best
	for _, s in ipairs(list) do
		local st, need = PL.SourceState(s)
		if st == 0 then return 0 end
		if st == 1 and (not best or need < best) then best = need end
	end
	if best then return 1, best end
end

------------------------------------------------------------------- lists
-- -> array of { id, r, state, need }, counts
function PL.BuildRecipes(prof)
	local o, out, total, known = PL.db, {}, 0, 0
	local rank = PL.skills[prof] and PL.skills[prof].rank or 0
	local find = (PL.search or ""):lower()
	for id, r in pairs(D.recipes[prof] or {}) do
		local isKnown = PL.IsKnown(prof, id)
		local st, need = PL.BestState(r.src)
		if st == 0 or isKnown then total = total + 1 end
		if isKnown then known = known + 1
		elseif (st == 0 or (st == 1 and o.showFuture) or (not st and o.showNone)) and (not o.skillOnly or r.s <= rank) then
			local hit = find == "" or PL.RecipeName(id, r):lower():find(find, 1, true) or (r.d and r.d:lower():find(find, 1, true))
			if not hit then
				local m = PL.Reagents(r)
				for i = 1, #m, 2 do if PL.ItemName(m[i], true):lower():find(find, 1, true) then hit = true end end
			end
			if hit then out[#out + 1] = { id = id, r = r, state = st, need = need } end
		end
	end
	table.sort(out, function(a, b)
		if a.r.s ~= b.r.s then return a.r.s < b.r.s end
		if a.r.n ~= b.r.n then return a.r.n < b.r.n end
		return a.id < b.id
	end)
	return out, total, known
end

-- Sum the reagents of a recipe list; "raw" replaces crafted intermediates by what they are made of.
function PL.BuildMaterials(list, raw)
	local need = {}
	for _, e in ipairs(list) do
		local m = PL.Reagents(e.r)
		for i = 1, #m, 2 do need[m[i]] = (need[m[i]] or 0) + m[i + 1] end
	end
	if raw then
		-- Parts before what they are made of, so that all demand for a part is known when it is rounded up to whole batches.
		local order, seen = {}, {}
		local function visit(item)
			local c = D.craft[item]
			if not c or seen[item] then return end
			seen[item] = true
			local m = PL.Reagents(c)
			for i = 1, #m, 2 do visit(m[i]) end
			order[#order + 1] = item
		end
		for item in pairs(need) do visit(item) end
		for k = #order, 1, -1 do
			local item = order[k]
			local c, n = D.craft[item], need[item]
			local m, batches = PL.Reagents(c), math.ceil(n / c.c)
			need[item] = nil
			for i = 1, #m, 2 do need[m[i]] = (need[m[i]] or 0) + m[i + 1] * batches end
		end
	end
	local out = {}
	for item, n in pairs(need) do
		local have = GetItemCount(item, true)
		out[#out + 1] = { id = item, need = n, have = have, name = PL.ItemName(item, true), done = have >= n }
	end
	table.sort(out, function(a, b)
		if a.done ~= b.done then return b.done end
		if a.name ~= b.name then return a.name < b.name end
		return a.id < b.id
	end)
	return out
end

------------------------------------------------------------------- events
local function Strip(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
function PL.ExportText(prof)
	local list = PL.BuildRecipes(prof)
	local t = { (GetSpellInfo(PL.PROF[prof].spell) or "") .. " - " .. #list .. " recipes left to learn (progression tier " .. PL.Tier() .. ")", "" }
	for _, e in ipairs(list) do
		local m, mats = PL.Reagents(e.r), {}
		for i = 1, #m, 2 do mats[#mats + 1] = m[i + 1] .. "x " .. PL.ItemName(m[i], true) end
		t[#t + 1] = "[" .. (e.r.e and "~" or "") .. e.r.s .. "] " .. PL.RecipeName(e.id, e.r)
		if e.r.d then t[#t + 1] = "  Provides: " .. e.r.d end
		t[#t + 1] = "  Materials: " .. table.concat(mats, ", ")
		for _, l in ipairs(PL.AllSourceLines(e.r.src, 4)) do t[#t + 1] = "  " .. Strip(l) end
	end
	t[#t + 1] = ""; t[#t + 1] = "ALL MATERIALS"
	for _, m in ipairs(PL.BuildMaterials(list, PL.db.raw)) do
		t[#t + 1] = m.need .. "x " .. m.name .. " (have " .. m.have .. ")"
		local l = PL.AllSourceLines(D.materials[m.id], 3)
		for i = 1, math.min(3, #l) do t[#t + 1] = "  " .. Strip(l[i]) end
	end
	return table.concat(t, "\n")
end

local f = CreateFrame("Frame")
PL.events = f
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "SKILL_LINES_CHANGED", "TRADE_SKILL_SHOW", "TRADE_SKILL_UPDATE",
	"QUEST_QUERY_COMPLETE", "CHAT_MSG_SYSTEM", "BAG_UPDATE", "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA" }) do f:RegisterEvent(e) end

local timers = {}
function PL.After(key, delay, fn) timers[key] = { GetTime() + delay, fn } end
f:SetScript("OnUpdate", function()
	local now = GetTime()
	local due
	for key, t in pairs(timers) do if now >= t[1] then due = due or {}; due[key] = t[2] end end
	if due then for key, fn in pairs(due) do timers[key] = nil; fn() end end
end)

function PL.Refresh() PL.After("refresh", 0.1, function() if PL.UpdateUI then PL.UpdateUI() end end) end
function PL.QueryTier() if QueryQuestsCompleted then QueryQuestsCompleted() end end

f:SetScript("OnEvent", function(_, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON then return end
		ProfessionLedgerDB = ProfessionLedgerDB or {}
		ProfessionLedgerCharDB = ProfessionLedgerCharDB or {}
		PL.db, PL.char = ProfessionLedgerDB, ProfessionLedgerCharDB
		PL.char.known = PL.char.known or {}
		PL.char.scanned = PL.char.scanned or {}
	elseif not PL.db then return
	elseif event == "PLAYER_ENTERING_WORLD" then
		PL.After("tier", 5, PL.QueryTier)
		PL.After("skills", 2, function() PL.ScanSkills(); PL.Refresh() end)
	elseif event == "SKILL_LINES_CHANGED" then
		if not timers.skills and GetTime() - (PL.skillScanAt or 0) > 0.5 then PL.After("skills", 1, function() PL.ScanSkills(); PL.Refresh() end) end
	elseif event == "TRADE_SKILL_SHOW" then
		PL.After("scan", 0.3, function() PL.ScanTradeSkill(true) end)
	elseif event == "TRADE_SKILL_UPDATE" then
		if not PL.scanning and not timers.scan then PL.After("scan", 0.5, function() PL.ScanTradeSkill(false) end) end
	elseif event == "QUEST_QUERY_COMPLETE" then
		ReadQuestTier(); PL.Refresh()
	elseif event == "CHAT_MSG_SYSTEM" then
		OnSystemMessage(arg1 or "")
	elseif event == "PLAYER_LEVEL_UP" then
		PL.After("tier", 3, PL.QueryTier); PL.Refresh()
	else
		if PL.IsShown and PL.IsShown() then PL.Refresh() end
	end
end)

SLASH_PROFESSIONLEDGER1 = "/pl"
SLASH_PROFESSIONLEDGER2 = "/proledger"
SlashCmdList.PROFESSIONLEDGER = function(msg)
	local cmd, arg = (msg or ""):lower():match("^(%S*)%s*(%S*)")
	if cmd == "" then PL.Toggle()
	elseif cmd == "tier" and (arg == "auto" or tonumber(arg)) then
		local n = tonumber(arg)
		if n and (n < 0 or n > 18 or n ~= math.floor(n)) then PL.Print("The tier must be a whole number from 0 to 18, or auto."); return end
		PL.char.tier = n
		if not n then PL.QueryTier() end
		PL.Print("Progression tier: " .. PL.Tier() .. " (" .. PL.TIER[PL.Tier()] .. ")" .. (n and ", set by hand" or ", automatic")); PL.Refresh()
	elseif cmd == "reagents" and (arg == "auto" or arg == "stock" or arg == "patched") then
		PL.db.reagents = arg ~= "auto" and arg or nil
		PL.Print("Reagents: " .. (PL.Patched() and "Individual Progression patch" or "stock 3.3.5a")); PL.Refresh()
	elseif cmd == "minimap" then PL.db.hideMinimap = not PL.db.hideMinimap; PL.UpdateMinimap()
	elseif cmd == "reset" then PL.db.pos = nil; PL.ResetPosition()
	else
		PL.Print("/pl - open or close"); PL.Print("/pl tier auto | 0-18 - progression tier"); PL.Print("/pl reagents auto | stock | patched")
		PL.Print("/pl minimap - toggle the minimap button"); PL.Print("/pl reset - centre the window")
	end
end
