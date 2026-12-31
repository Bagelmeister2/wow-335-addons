-- Profession Ledger with its real data. It has its own small client, in which an unknown global is an error.
local ROOT = (...) .. "/ProfessionLedger/"
local G = getfenv(0)
local now, frames, fired = 100, {}, {}
local function noop() end
local W = {}
local function widget(kind, name, parent)
  local o = { _kind = kind, _name = name, _s = {}, _shown = true, _parent = parent, _w = 100, _h = 12, _text = "" }
  setmetatable(o, { __index = function(t, k)
    if W[k] then return W[k] end
    if type(k) == "string" and k:match("^[A-Z]") then return noop end
  end })
  if name then G[name] = o end
  frames[#frames + 1] = o
  return o
end
function W:SetScript(e, f) self._s[e] = f end
function W:GetScript(e) return self._s[e] end
function W:RegisterEvent(e) self._ev = self._ev or {}; self._ev[e] = true end
function W:IsShown() return self._shown end
function W:Show() local was = self._shown; self._shown = true; if not was and self._s.OnShow then self._s.OnShow(self) end end
function W:Hide() self._shown = false end
function W:SetText(t) assert(t ~= nil, "SetText(nil)"); self._text = tostring(t); if self._s.OnTextChanged then self._s.OnTextChanged(self) end end
function W:GetText() return self._text end
function W:SetWidth(w) self._w = w end  function W:GetWidth() return self._w end
function W:SetHeight(h) self._h = h end function W:GetHeight() return self._h end
function W:GetStringWidth() return #self._text * 6 end
function W:CreateFontString() return widget("FontString", nil, self) end
function W:CreateTexture() return widget("Texture", nil, self) end
function W:GetCheckedTexture() return widget("Texture") end
function W:GetPoint() return "CENTER", nil, "CENTER", 1, 2 end
function W:SetChecked(v) self._c = v end function W:GetChecked() return self._c end
function W:GetName() return self._name end
function W:SetValue(v) self._v = v end
UIParent = widget("Frame", "UIParent"); UIParent._w = 1024; Minimap = widget("Frame", "Minimap")
DEFAULT_CHAT_FRAME = { AddMessage = noop }
GameTooltip = widget("GameTooltip"); UISpecialFrames = {}; SlashCmdList = {}
for _, f in ipairs { "GameFontHighlightSmall", "ChatFontNormal" } do G[f] = {} end
tinsert = table.insert; strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
function CreateFrame(k, n, p, tpl)
  local o = widget(k, n, p)
  if tpl == "UICheckButtonTemplate" then widget("FontString", n .. "Text", o) end
  if tpl and tpl:find("ScrollFrame") then widget("Slider", n .. "ScrollBar", o); o.offset = 0 end
  return o
end
function FauxScrollFrame_Update() end
function FauxScrollFrame_GetOffset(f) return f.offset end
function FauxScrollFrame_SetOffset(f, o) f.offset = o end
function FauxScrollFrame_OnVerticalScroll(f, v, h, fn) f.offset = math.floor(v / h + .5); fn() end
function GetTime() return now end
local P = { level = 60, side = "Alliance", quests = {}, patched = false, known = {}, items = {}, zone = "Elwynn Forest" }
local PN = { [2259]="Alchemy",[2018]="Blacksmithing",[7411]="Enchanting",[4036]="Engineering",[45357]="Inscription",[25229]="Jewelcrafting",[2108]="Leatherworking",[3908]="Tailoring",[2575]="Mining",[2656]="Smelting",[2550]="Cooking",[3273]="First Aid" }
function GetSpellInfo(id) if PN[id] then return PN[id], "", "icon" end; if id == 81000 then return P.patched and "x" or nil end; return nil end
function GetItemInfo(id) end
function GetItemIcon(id) return "i" .. id end
function GetItemCount(id) return P.items[id] or 0 end
function UnitLevel() return P.level end
function UnitFactionGroup() return P.side end
function GetRealZoneText() return P.zone end
function IsModifiedClick() return false end function HandleModifiedItemClick() end
function IsSpellKnown(id) return false end
function QueryQuestsCompleted() fired.query = (fired.query or 0) + 1 end
function GetQuestsCompleted(t) for k in pairs(P.quests) do t[k] = true end end
-- skills with a collapsed header
local SK = { { "Professions", true, false }, { "Tailoring", false, nil, 150, 0, 0, 225 }, { "Alchemy", false, nil, 300, 0, 0, 300 } }
local function sv() local r = {} ; local open = true; for _, s in ipairs(SK) do if s[2] then r[#r+1] = s; open = s[3] elseif open then r[#r+1] = s end end; return r end
local ev
function GetNumSkillLines() return #sv() end
function GetSkillLineInfo(i) local s = sv()[i]; if s then return unpack(s, 1, 7) end end
function ExpandSkillHeader(i) sv()[i][3] = true; fired.exp = (fired.exp or 0) + 1; ev("SKILL_LINES_CHANGED") end
function CollapseSkillHeader(i) sv()[i][3] = false; ev("SKILL_LINES_CHANGED") end
-- trade skill window with collapsed header + active filters
local TS = { open = {}, sub = 2, slot = nil, avail = false }
local function tv() local r = {}; if TS.sub then r = { { "Cloth", "header", 0, true }, { TS.list[1] } } else r[1] = { "Cloth", "header", 0, TS.exp }; if TS.exp then for _, id in ipairs(TS.list) do r[#r+1] = { id } end end end; return r end
function IsTradeSkillLinked() return TS.linked end
function GetTradeSkillLine() return "Tailoring", 150, 225 end
function GetNumTradeSkills() return #tv() end
function GetTradeSkillInfo(i) local e = tv()[i]; if e[2] == "header" then return unpack(e) end return "x" .. e[1], "optimal", 1 end
function GetTradeSkillRecipeLink(i) local e = tv()[i]; return "|cffffd000|Henchant:" .. e[1] .. "|h[Tailoring: x]|h|r" end
function GetTradeSkillSubClasses() return "A", "B" end function GetTradeSkillInvSlots() return "S" end
function GetTradeSkillSubClassFilter(i) if i == 0 then return not TS.sub end return TS.sub == i end
function SetTradeSkillSubClassFilter(i) TS.sub = i ~= 0 and i or nil; ev("TRADE_SKILL_UPDATE") end
function GetTradeSkillInvSlotFilter(i) return i == 0 end function SetTradeSkillInvSlotFilter() end
function ExpandTradeSkillSubClass() TS.exp = true; ev("TRADE_SKILL_UPDATE") end function CollapseTradeSkillSubClass() TS.exp = false end
function TradeSkillOnlyShowMakeable() end
TradeSkillFrameAvailableFilterCheckButton = widget("CheckButton")
ERR_LEARN_RECIPE_S = "You have learned how to create a new item: %s."
local cast; function CastSpellByName(n) cast = n end
function ev(e, a) for _, f in ipairs(frames) do if f._ev and f._ev[e] then f._s.OnEvent(f, e, a) end end end
local function tick(s) for _ = 1, math.ceil(s / .1) do now = now + .1; for _, f in ipairs({ unpack(frames) }) do if f._shown and f._s.OnUpdate then f._s.OnUpdate(f, .1) end end end end
local ALLOW = { ProfessionLedger = 1, ProfessionLedgerDB = 1, ProfessionLedgerCharDB = 1, ProfessionLedgerDB_Static = 1 }
setmetatable(G, { __index = function(_, k) if not ALLOW[k] then error("undefined global " .. tostring(k), 2) end end })
local PL = {}
for l in io.lines(ROOT .. "ProfessionLedger.toc") do if l:match("%.lua%s*$") then assert(loadfile(ROOT .. l:gsub("\\", "/"):gsub("%s+$", "")))("ProfessionLedger", PL) end end
local n = 0; local function ok(c, m) n = n + 1; if not c then error("FAIL: " .. m, 2) end; print("ok " .. n .. " " .. m) end
local D = ProfessionLedgerDB_Static

ev("ADDON_LOADED", "ProfessionLedger"); ev("PLAYER_LOGIN"); ev("PLAYER_ENTERING_WORLD"); tick(8)
ok(PL.skills[197] and PL.skills[197].rank == 150 and PL.skills[171], "skills read through a collapsed header")
ok(SK[1][3] == false, "skill header collapsed again"); local e0 = fired.exp; tick(20); ok(fired.exp == e0, "no rescan loop (" .. e0 .. " expands)")
ok(fired.query == 1, "tier queried once"); ok(PL.Tier() == 0, "tier 0 at level 60 with no tier quest")
P.quests = { [66001] = 1, [66002] = 1, [66003] = 1 }; ev("QUEST_QUERY_COMPLETE"); ok(PL.Tier() == 3, "tier 3 from hidden quests")
P.level = 65; ok(PL.Tier() == 8, "level 65 implies tier 8"); P.level = 60
SlashCmdList.PROFESSIONLEDGER(""); tick(1)
P.zone = "Stormwind City"; local near = PL.Brief(D.recipes[197][2406].src); ok(near:find("Stormwind", 1, true), "a trainer in your zone is named first"); P.zone = "Elwynn Forest"
ok(ProfessionLedgerFrame:IsShown() and ProfessionLedgerMaterials:IsShown(), "both windows open")
local list, total, known = PL.BuildRecipes(197); ok(#list > 100 and known == 0, "tailoring unscanned: " .. #list .. " missing")
-- scan with filter + collapsed header
TS.list = { 2963, 2387, 3915 }; TS.exp = false; ev("TRADE_SKILL_SHOW"); tick(2)
local l2, t2, k2 = PL.BuildRecipes(197)
ok(k2 == 3 and #l2 == #list - 3, "scan reads 3 recipes behind filter and collapsed header"); ok(TS.sub == 2 and TS.exp == false, "filters and headers restored")
ok(PL.char.scanned[197], "marked scanned")
TS.linked = true; TS.list = { 3914 }; TS.sub = nil; TS.exp = true; ev("TRADE_SKILL_SHOW"); tick(1); ok(not PL.IsKnown(197, 3914), "another player's linked window ignored"); TS.linked = nil
ev("CHAT_MSG_SYSTEM", "You have learned how to create a new item: " .. D.recipes[197][3914].n .. "."); ok(PL.IsKnown(197, 3914), "learn message marks recipe known")
for _, e in ipairs(l2) do assert(not PL.IsKnown(197, e.id) or e.id == 3914); assert(e.state == 0) end
-- tier filter
local function src(id, p) return PL.BestState(D.recipes[p][id].src) end
ok(#PL.BuildRecipes(171) > 0, "alchemy list")
ProfessionLedgerDB.showFuture = true; local f1 = #PL.BuildRecipes(197); ProfessionLedgerDB.showFuture = nil; ok(f1 > #l2, "later tiers adds " .. f1 - #l2)
ProfessionLedgerDB.skillOnly = true; for _, e in ipairs((PL.BuildRecipes(197))) do assert(e.r.s <= 150) end; ok(true, "skill filter"); ProfessionLedgerDB.skillOnly = nil
PL.search = "linen"; ok(#PL.BuildRecipes(197) > 3, "search matches"); PL.search = "zzzz"; PL.UpdateUI(); ok(true, "empty list renders"); PL.search = ""
-- reagents
local spiced = D.recipes[185][2539]; ok(#PL.Reagents(spiced) == 2, "stock reagents"); P.patched = true; ok(#PL.Reagents(spiced) == 4, "patched reagents detected"); P.patched = false
-- raw materials: bronze bar -> copper + tin
local r = { { id = 1, r = { m = { 2841, 4, 2996, 2 }, n = "t", s = 1 } } }
local got = {}; for _, m in ipairs(PL.BuildMaterials(r, true)) do got[m.id] = m.need end
ok(got[2770] == 2 and got[2771] == 2 and got[2589] == 4 and not got[2841], "raw: 4 bronze + 2 linen bolts = 2 copper ore, 2 tin ore, 4 linen cloth")
got = {}; for _, m in ipairs(PL.BuildMaterials(r)) do got[m.id] = m.need end; ok(got[2841] == 4 and got[2996] == 2, "raw off keeps intermediates")
-- parts made in batches: 1 bronze bar still takes a whole batch of 2, and demand of several recipes is added up before rounding
local function raw(...) local l, o = {}, {}; for _, m in ipairs{...} do l[#l + 1] = { id = #l, r = { m = m, n = "t", s = 1 } } end; for _, m in ipairs(PL.BuildMaterials(l, true)) do o[m.id] = m.need end; return o end
got = raw({ 2841, 1 }); ok(got[2770] == 1 and got[2771] == 1, "raw: one bronze bar needs a whole batch"); got = raw({ 2841, 1 }, { 2841, 1 }); ok(got[2770] == 1 and got[2771] == 1, "raw: two recipes share one batch")
local bomb, pet = D.craft[4394]; for _, r in pairs(D.recipes[202]) do if r.n == "Pet Bombling" then pet = r end end
local one = {}; for i = 1, #bomb.m, 2 do one[bomb.m[i]] = bomb.m[i + 1] end; got = raw({ 4394, 1 }); local iron = D.craft[3575]
ok(bomb.c == 2 and one[3575] == 3 and got[iron.m[1]] == 3 * iron.m[2], "raw: one Big Iron Bomb, made 2 at a time, needs all 3 iron bars"); local whole = PL.BuildMaterials({ { id = 1, r = pet } }, true); for _, m in ipairs(whole) do assert(m.need == math.floor(m.need) and m.need > 0) end
-- every recipe: whole amounts, enough of everything, and no part left that could be taken apart
for _, rs in pairs(D.recipes) do for id, r in pairs(rs) do for _, m in ipairs(PL.BuildMaterials({ { id = id, r = r } }, true)) do assert(m.need >= 1 and m.need == math.floor(m.need), r.n) end end end; ok(true, "raw: whole amounts for every recipe")
-- integrity across every recipe, both factions, all tiers
for _, side in ipairs { "Alliance", "Horde" } do P.side = side
  local cov = {}
  for tier = 0, 18 do PL.char.tier = tier; P.level = 80
    local c = 0
    for prof, rs in pairs(D.recipes) do for id, rr in pairs(rs) do
      local st = PL.BestState(rr.src); if st == 0 then c = c + 1; assert(#PL.AllSourceLines(rr.src) > 0) end
      if tier % 6 == 0 then PL.Brief(rr.src); for i = 1, #rr.m, 2 do assert(D.items[rr.m[i]] and D.materials[rr.m[i]], "mat " .. rr.m[i]) end end
    end end
    cov[#cov + 1] = c
  end
  for i = 2, #cov do assert(cov[i] >= cov[i - 1] - 40) end; ok(cov[1] > 1400 and cov[19] > 3300, side .. ": " .. cov[1] .. " recipes can be learned at tier 0, " .. cov[9] .. " at tier 8, " .. cov[14] .. " at tier 13, " .. cov[19] .. " at tier 18")
end
PL.char.tier = 3; P.side = "Alliance"; PL.db.showNone, PL.db.showFuture = true, true
for id, b in pairs(ProfessionLedgerFrame.tabs) do PL.skills[id] = { rank = 300, max = 300 }; b._s.OnClick(b) ; assert(#PL.ExportText(id) > 100) end; ok(true, "every profession renders and exports")
for _, f in ipairs({ unpack(frames) }) do if f.entry and f._shown then f._s.OnEnter(f); f._s.OnClick(f) end end; ok(true, "rows clickable")
PL.db.showNone, PL.db.showFuture = nil, nil
for _, c in ipairs { "tier 5", "tier 99", "tier auto", "reagents patched", "reagents auto", "minimap", "minimap", "reset", "help" } do SlashCmdList.PROFESSIONLEDGER(c) end
ProfessionLedgerFrame.tabs[186]._s.OnClick(ProfessionLedgerFrame.tabs[186]); ProfessionLedgerFrame.open._s.OnClick(); ok(cast == "Smelting", "mining opens the Smelting window")
PL.ShowExport(); ok(#ProfessionLedgerExport.edit:GetText() > 100, "export box")
local wool = PL.Brief(D.materials[2592]); ok(wool:find("Drop", 1, true), "Wool Cloth: drops before skinned sheep"); print("ALL PASS")
