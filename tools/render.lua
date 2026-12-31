-- Runs one addon in the simulated client, resolves the frames it created and
-- writes them as HTML. Usage: lua5.1 render.lua <root> <scene> > out.html
local root, scene = ...
dofile(root .. "/tests/mock.lua")
local M = getmetatable(UIParent).__index
local all, seq = {}, 0
local SW, SH = 1280, 720
local function reg(o) seq = seq + 1; o.seq = seq; o.pts = {}; all[#all+1] = o; return o end
for _, f in ipairs(frames) do reg(f); f.w, f.h = 0, 0 end
UIParent.fixed = {0, 0, SW, SH}
for _, n in ipairs{"Minimap","WorldMapFrame","WorldMapDetailFrame","WorldMapPOIFrame"} do _G[n].parent = UIParent end
WorldMapDetailFrame.parent = WorldMapFrame
WorldMapFrame.fixed = {139, 26, 1141, 694}; WorldMapDetailFrame.fixed = WorldMapFrame.fixed
WorldMapDetailFrame.w, WorldMapDetailFrame.h = 1002, 668
Minimap.fixed = {1145, 585, 1260, 700}
local create = CreateFrame
local ct, cf = M.CreateTexture, M.CreateFontString
function CreateFrame(k, n, p, t)
  local o = reg(create(k, n, p)); o.w, o.h = 0, 0; o.level = p and p.level + 1 or 1; o.template = t
  if t == "OptionsSliderTemplate" or t == "InterfaceOptionsCheckButtonTemplate" then
    for _, part in ipairs{"Text","Low","High"} do
      local f = o:CreateFontString(nil, "OVERLAY", t == "OptionsSliderTemplate" and part ~= "Text" and "GameFontHighlightSmall" or t == "OptionsSliderTemplate" and "GameFontNormalSmall" or "GameFontHighlight")
      _G[n .. part] = f
      if k == "CheckButton" then f:SetPoint("LEFT", o, "RIGHT", 0, 1) elseif part == "Text" then f:SetPoint("BOTTOM", o, "TOP", 0, 2)
      else f:SetPoint(part == "Low" and "TOPLEFT" or "TOPRIGHT", o, part == "Low" and "BOTTOMLEFT" or "BOTTOMRIGHT", 0, 3) end
    end
    o.w, o.h = k == "Slider" and 144 or 26, k == "Slider" and 17 or 26
  elseif t == "UIPanelCloseButton" then o.w, o.h = 32, 32 end
  return o
end
function M:SetBackdrop(b) self.bd = b or nil end
function M:SetBackdropColor(r, g, b, a) self.bdc = {r, g, b, a or 1} end
function M:SetBackdropBorderColor(r, g, b, a) self.bdb = {r, g, b, a or 1} end
function M:SetVertexColor(r, g, b, a) self.vc = {r, g, b, a or 1} end
function M:SetStatusBarTexture(t) self.st = t end
function M:LockHighlight() self.lit = true end
function M:UnlockHighlight() self.lit = false end
function M:SetHighlightTexture() end
function M:SetNormalTexture(t) self.normal = t end
function M:SetPushedTexture() end
function M:SetDisabledTexture() end
function M:CreateTexture(_, layer) local o = reg(ct(self)); o.layer, o.w, o.h = layer, 0, 0; return o end
local FONT = { GameFontHighlight={12,"#fff"}, GameFontNormal={12,"#ffd100"}, GameFontDisable={12,"#8a8a8a"}, GameFontHighlightSmall={10,"#fff"}, GameFontNormalSmall={10,"#ffd100"}, GameFontDisableSmall={10,"#8a8a8a"}, NumberFontNormalSmall = { 11, "#fff" }, GameFontNormalLarge={16,"#ffd100"}, NumberFontNormal={14,"#fff"} }
function M:CreateFontString(_, layer, t) local o = reg(cf(self)); o.layer, o.w, o.h, o.font = layer, 0, 0, assert(FONT[t], t); return o end
function M:ClearAllPoints() self.pts = {} end
function M:SetPoint(p, a, b, c, d)
  local rel, rp, x, y
  if type(a) == "number" then rel, rp, x, y = nil, p, a, b
  else rel = a; if type(b) == "string" then rp, x, y = b, c, d else rp, x, y = p, b, c end end
  self.pts[p] = { rel or self.parent or UIParent, rp or p, x or 0, y or 0 }
end
function M:SetAllPoints(o) o = o or self.parent; self.pts = { TOPLEFT = {o,"TOPLEFT",0,0}, BOTTOMRIGHT = {o,"BOTTOMRIGHT",0,0} } end
function M:SetFrameStrata(s) self.strata = s end
function M:SetJustifyV(j) self.top = j == "TOP" end
function M:SetJustifyH(j) self.just = j end
function M:SetTexture(...) self.tex = {...} end
function M:SetTextColor(r, g, b) self.tc = {r, g, b} end
function M:GetEffectiveScale() local s, o = 1, self; while o do s = s * o.scale; o = o.parent end return s end
function M:SetText(t) self.text_ = t ~= nil and tostring(t) or nil end
local function plain(t) return (t or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end
function M:GetStringWidth() return #plain(self.text_) * self.font[1] * 0.56 end
function rect(o)
  if o.fixed then return unpack(o.fixed) end
  local s, l, r, t, b, cx, cy = o:GetEffectiveScale()
  for p, a in pairs(o.pts) do
    local L, B, R, T = rect(a[1]); local rp = a[2]
    local x = (rp:find("LEFT") and L or rp:find("RIGHT") and R or (L+R)/2) + a[3]*s
    local y = (rp:find("TOP") and T or rp:find("BOTTOM") and B or (T+B)/2) + a[4]*s
    if p:find("LEFT") then l = x elseif p:find("RIGHT") then r = x else cx = x end
    if p:find("TOP") then t = y elseif p:find("BOTTOM") then b = y else cy = y end
  end
  local w, h = o.w*s, o.h*s
  if o.font then if w == 0 then w = o:GetStringWidth()*s end; if h == 0 then h = o.font[1]*1.3*s end end
  if not (l and r) then if l then r = l+w elseif r then l = r-w else cx = cx or 0; l, r = cx-w/2, cx+w/2 end end
  if not (t and b) then if t then b = t-h elseif b then t = b+h else cy = cy or 0; b, t = cy-h/2, cy+h/2 end end
  return l, b, r, t
end
function M:GetLeft() return (rect(self)) / self:GetEffectiveScale() end
function M:GetTop() return select(4, rect(self)) / self:GetEffectiveScale() end
function M:GetCenter() local l,b,r,t = rect(self); local s = self:GetEffectiveScale(); return (l+r)/2/s, (b+t)/2/s end
function M:SetMinMaxValues(a, b) self.min, self.max = a, b end
function M:GetWidth() local l,_,r = rect(self); return (r-l)/self:GetEffectiveScale() end
function M:GetHeight() local _,b,_,t = rect(self); return (t-b)/self:GetEffectiveScale() end
-- scenes ---------------------------------------------------------
local function load_(a)
  local shared = {}
  for l in io.lines(root .. "/" .. a .. "/" .. a .. ".toc") do
    l = l:gsub("\\", "/")
    if l == "Style.lua" or l == "NodeMap.lua" or l == "Window.lua" or l == "Ticks.lua" or l == "Areas.lua" or l == a .. ".lua" or rawget(_G, "WITH_DATA") and l:match("%.lua$") then assert(loadfile(root .. "/" .. a .. "/" .. l))(a, shared) end
  end
  fire("ADDON_LOADED", a); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.2)
  return shared
end
openMenus = true          -- lists stay open
function MouseIsOver() return true end
function M:IsVisible() return vis(self) end
local kind, file, level, facing, speed, iname = "none", nil, 0, 0, 0, ""
function GetMapInfo() return file end
function GetCurrentMapDungeonLevel() return level end
function IsInInstance() return kind ~= "none", kind end
function GetInstanceInfo() return iname end
function DungeonUsesTerrainMap() return nil end
function GetPlayerFacing() return facing end
function GetUnitSpeed() return speed end
function GetNumRaidMembers() return 0 end
local party = 0; function GetNumPartyMembers() return party end
function UnitIsUnit() return false end
RAID_CLASS_COLORS = { MAGE={r=.41,g=.8,b=.94} }
function GetMapZones() return "Sample Zone" end
local crop, back = {0,0,SW,SH}, "world"
function GetSpellInfo(i) if i == 2575 then return "Mining" end end
book = {{"Frost Bolt",0},{"Quick Step",0},{"Cold Burst",0},{"Mana Well",0},{"Ice Shell",0},{"Mirror Trick",0}}
local S = {}
function S.tempobars()
  load_("TempoBars")
  cds = { ["Quick Step"]={now-6,15}, ["Cold Burst"]={now-3,25}, ["Mana Well"]={now-20,240}, ["Ice Shell"]={now-100,300} }
  trinket = {now-30,120}
  cast.target = {"Dark Mending","","Dark Mending","i",now*1000,now*1000+2500,nil,9,true}; fire("PLAYER_TARGET_CHANGED")
  fire("UNIT_SPELLCAST_SENT","player","Frost Bolt"); tick(.18)
  cast.player = {"Frost Bolt","","Frost Bolt","i",now*1000,now*1000+2500,nil,7,false}; gcd = {now,1.5}
  fire("UNIT_SPELLCAST_START","player","Frost Bolt","",7); fire("SPELL_UPDATE_COOLDOWN"); tick(1.1)
  crop = {470,370,610,220}
end
for _, name in ipairs{"gold","frost","fel","dragon","moon"} do S["tempotheme_" .. name] = function()
  TempoBarsDB = { theme = name, version = 2 }; S.tempobars(); crop = {490, 512, 300, 84}
end end
function S.tempobars_options()
  ReadyWatchDB = { sound = true }; SlashCmdList.READYWATCH = function() end; load_("TempoBars"); InterfaceOptionsFrame_OpenToCategory(TempoBarsOptions)
  local P = TempoBarsOptions; P:ClearAllPoints(); P:SetPoint("TOPLEFT", 430, -150); P:SetWidth(420); P:SetHeight(440); P:SetFrameStrata("DIALOG")
  P:SetBackdrop({ bgFile = "Tooltip", edgeFile = "Tooltip" }); P:SetBackdropBorderColor(.5, .5, .5); crop = {410, 130, 460, 480}
end
function S.mapreadout() file = "Sample"; load_("MapReadout"); WorldMapFrame:Show(); function GetCursorPosition() return 760, 420 end; tick(.3); back = "map" end
function IsAddOnLoaded() return false end
STANDARD_TEXT_FONT = "standard"
function M:SetFont(_, size, flags) self.font = { size, "#fff" }; self.outlined = flags and flags ~= ""; return 1 end
function S.readywatch()
  local left = { [2] = 7, [3] = 42, [5] = 2.4, [6] = 95, [8] = 18, [11] = 240 }
  local cooldown, bar = {}, CreateFrame("Frame", nil, UIParent)
  bar:SetPoint("TOPLEFT", 390, -330); bar:SetWidth(500); bar:SetHeight(48)
  local bg = bar:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(bar); bg:SetTexture(.08, .07, .06, .95)
  for i = 1, 12 do
    local b = CreateFrame("CheckButton", "ActionButton" .. i, bar); b:SetWidth(36); b:SetHeight(36); b:SetPoint("LEFT", 6 + (i - 1) * 41, 0)
    local icon = b:CreateTexture(nil, "ARTWORK"); icon:SetAllPoints(b); icon:SetTexture("ability" .. i * 7)
    cooldown[i] = CreateFrame("Cooldown", nil, b); cooldown[i]:SetAllPoints(b)
  end
  load_("ReadyWatch")
  for i, s in pairs(left) do cooldown[i]:SetCooldown(now - s * .5, s * 1.5) end
  tick(.12); crop = {370, 300, 540, 110}
end
local function nodemap(addon, spell, skill, rank)
  file, zone, WITH_DATA = "SholazarBasin", 1, true
  function GetRealZoneText() return "Sample Zone" end; function GetNumSkillLines() return 1 end; function GetItemInfo() end
  function GetSpellInfo(i) return i == spell and "Gather" or "Skill" end; function GetSkillLineInfo() return "Skill", nil, nil, rank, 0, 0, 450 end
  function GetItemIcon(id) return "herb" .. id * 37 end
  load_(addon); SetMapToCurrentZone(); WorldMapFrame:Show()
  function GetCursorPosition() return 139 + 1002 * .5, 694 - 668 * .5 end
  tick(.3); back = "map"
end
function S.lodemap() nodemap("LodeMap", 0, 2575, 450) end
function S.bloommap() nodemap("BloomMap", 0, 9134, 390) end
function S.maplayers()
  function GetMapInfo() return "Tanaris" end; zone = 1; WITH_DATA = true
  function M:IsMouseOver() return false end; function M:GetText() return self.text_ end
  function GetNumSkillLines() return 0 end; function GetItemInfo() end; function GetSpellInfo() return "x" end; function GetRealZoneText() return "Tanaris" end; function GetItemIcon(id) return "ore" .. id end
  function UnitFactionGroup() return "Alliance" end; function UnitClass() return "Warrior", "WARRIOR" end
  for _, a in ipairs{"RareFinder", "QuestFinder"} do _G[a .. "DB"] = { pins = true }; SlashCmdList[a:upper()] = function() end end
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks"} do M[m] = function() end end
  load_("LodeMap"); load_("MapLayers"); SetMapToCurrentZone(); WorldMapFrame:Show(); LodeMapDB.shown = false
  for _, l in ipairs{"repair", "profession", "chest"} do MapLayersDB.on[l] = true end
  MapLayersMenu:Show(); function GetCursorPosition() return 139 + 1002 * .52, 694 - 668 * .28 end
  tick(.3); back = "map"
end
function S.dungeonpin_exact()
  load_("DungeonPin"); kind, iname, file, level, party, facing = "party", "Sample Dungeon", "SampleDungeon", 1, 3, -0.9
  local P = { player={.47,.52}, party1={.44,.55}, party2={.45,.50}, party3={.43,.53} }; function GetPlayerMapPosition(u) return unpack(P[u]) end
  fire("PLAYER_ENTERING_WORLD"); tick(.3); crop = {715,140,450,325}
end
function S.dungeonpin_estimated()
  load_("DungeonPin"); function GetPlayerMapPosition() return 0, 0 end
  kind, iname = "party", "Unmapped Dungeon"; fire("PLAYER_ENTERING_WORLD"); tick(.2); MoveForwardStart()
  local function walk(f, yd) facing = f; speed = 7; tick(yd/7); speed = 0 end
  local N, W_, So, E_ = 0, math.pi/2, math.pi, -math.pi/2
  walk(N,24); walk(E_,28); for _=1,2 do walk(N,12); walk(E_,4); walk(So,12); walk(E_,4) end
  walk(W_,40); walk(N,16); walk(W_,30); walk(N,10); walk(E_,18); tick(.2); crop = {715,140,450,325}
end
-- Stand-in for the client's tooltip: a frame that stacks lines of text.
local function tooltip(x, y, w)
  local tip = CreateFrame("Frame", "GameTooltip", UIParent)
  tip:SetPoint("TOPLEFT", x, y); tip:SetWidth(w)
  local bg = tip:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(tip); bg:SetTexture(.03, .04, .1, .95)
  local n = 0
  local function add(text, side, r, g, b)
    local f = tip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    f:SetPoint("TOP" .. side, side == "LEFT" and 10 or -10, -8 - n * 15); f:SetText(tostring(text)); f:SetTextColor(r or 1, g or .82, b or 0)
  end
  function tip:AddLine(t, r, g, b) add(t, "LEFT", r, g, b); n = n + 1; tip:SetHeight(16 + n * 15) end
  function tip:AddDoubleLine(a, b, r, g, bl, r2, g2, b2) add(b, "RIGHT", r2, g2, b2); tip:AddLine(a, r, g, bl) end
  function tip:SetText(t) self:AddLine(t) end
  function tip:SetHyperlink() end
  function tip:SetOwner() end
  function tip:IsOwned() return false end
  return tip
end
function S.itemcode()
  local tip = tooltip(480, -300, 210)
  function tip:GetItem() return "Sample Blade", "|Hitem:12345:0:0:0:0:0:0:0:80|h[Sample Blade]|h" end
  for _, n in ipairs{"ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","ShoppingTooltip3","ItemRefShoppingTooltip1","ItemRefShoppingTooltip2","ItemRefShoppingTooltip3"} do CreateFrame("Frame", n, UIParent) end
  load_("ItemCode")
  tip:AddLine("Sample Blade", .64, .21, .93); for _, t in ipairs{"Binds when equipped", "One-Hand", "Requires Level 80"} do tip:AddLine(t, 1, 1, 1) end
  tip.scripts.OnTooltipSetItem(tip); crop = {430, 270, 310, 150}
end
local function idlens()
  CreateFrame("Frame", "ItemRefTooltip", UIParent).SetHyperlink = function() end
  CreateFrame("Frame", "QuestFrameProgressPanel", UIParent)
  function QuestInfo_ShowTitle() end; function QuestInfo_Display() end; function QuestLog_UpdatePartyInfoTooltip() end
  function GameTooltip_SetDefaultAnchor() end
  function GetQuestLogTitle(i) return ({"A Sample Errand", "The Missing Ledger", "Wolves at the Gate"})[i], 80, nil, nil, nil, nil, nil, nil, 90000 + i end
  function GetQuestLogSelection() return 2 end
end
function S.idlens_npc()
  local tip = tooltip(480, -300, 210); idlens()
  function tip:GetUnit() return "Sample Guard", "mouseover" end
  function UnitGUID() return "0xF1300030390004D2" end
  load_("IDLens"); tip:AddLine("Sample Guard", .1, 1, .1); tip:AddLine("Level 80 Humanoid", 1, 1, 1)
  tip.scripts.OnTooltipSetUnit(tip); crop = {430, 270, 310, 150}
end
function S.idlens_quest()
  local tip = tooltip(585, -318, 170); idlens()
  local log = CreateFrame("Frame", nil, UIParent); log:SetPoint("TOPLEFT", 440, -280); log:SetWidth(330); log:SetHeight(175)
  local bg = log:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(log); bg:SetTexture(.16, .13, .09, 1)
  local function text(t, y, font, r, g, b) local f = log:CreateFontString(nil, "OVERLAY", font); f:SetPoint("TOPLEFT", 12, y); f:SetText(t); f:SetTextColor(r, g, b); return f end
  for i = 1, 3 do text(GetQuestLogTitle(i), 8 - i * 17, "GameFontHighlightSmall", 1, .82, 0) end
  QuestInfoTitleHeader = text("The Missing Ledger", -112, "GameFontNormalLarge", .95, .85, .6)
  function QuestInfoTitleHeader:GetText() return self.text_ end
  text("Find the ledger and return it to the clerk.", -140, "GameFontHighlightSmall", .9, .86, .78)
  load_("IDLens"); QuestInfo_Display({ questLog = true, elements = { QuestInfo_ShowTitle } })
  GameTooltip.shown = false; QuestLog_UpdatePartyInfoTooltip({ GetID = function() return 1 end }); crop = {420, 265, 370, 205}
end
local function spellcode()
  local tip = tooltip(480, -300, 210)
  CreateFrame("Frame", "ItemRefTooltip", UIParent).SetHyperlink = function() end
  for _, m in ipairs{"SetUnitAura", "SetUnitBuff", "SetUnitDebuff"} do tip[m] = function() end end
  function UnitBuff() return "Swift Blessing", "", "i", 0, nil, 0, 0, "player", nil, nil, 90102 end
  UnitAura, UnitDebuff = UnitBuff, UnitBuff
  function tip:GetSpell() return "Frost Bolt", "Rank 3", 90101 end
  crop = {430, 270, 310, 150}; load_("SpellCode"); return tip
end
function S.spellcode_spell()
  local tip = spellcode(); tip:AddLine("Frost Bolt", 1, 1, 1); tip:AddDoubleLine("120 Mana", "30 yd range", 1, 1, 1, 1, 1, 1)
  tip:AddLine("2.5 sec cast", 1, 1, 1); tip:AddLine("Hurls a sample bolt of frost."); tip.scripts.OnTooltipSetSpell(tip)
end
function S.spellcode_buff()
  local tip = spellcode(); tip:AddLine("Swift Blessing"); tip:AddLine("Movement speed increased.", 1, 1, 1); tip:AddLine("12 minutes remaining")
  tip:SetUnitBuff("player", 1)
end
local function objectcode(name, second)
  local tip = tooltip(445, -300, 280)
  function tip:GetOwner() return UIParent end; function tip:GetUnit() end; function tip:GetItem() end; function tip:GetSpell() end
  tip:AddLine(name); if second then tip:AddLine(second, 1, .3, .3) end
  GameTooltipTextLeft1 = { GetText = function() return name end }
  ObjectCodeData = { ["Old Sample Chest"] = {90210}, ["Plain Sample Chair"] = {90301, 90302, 90303, 90304, 90305} }
  crop = {430, 275, 310, 110}; load_("ObjectCode")
end
function S.objectcode_exact() objectcode("Old Sample Chest", "Locked") end
function S.objectcode_shared() objectcode("Plain Sample Chair") end
function S.dungeonpin_atlas()
  AtlasMaps = { Sample = { ZoneName = { "Sample Cavern" } } }
  function GetRealZoneText() return "Sample Cavern" end
  function GetPlayerMapPosition() return 0, 0 end
  -- The renderer's SetTexture returns nothing; the client returns 1 on success.
  local set = M.SetTexture; function M:SetTexture(...) set(self, ...); return 1 end
  load_("DungeonPin"); DungeonPinDB.fits.Sample = { ax = .004, ay = 0, bx = .17, by = -.56 }
  kind, iname = "party", "Sample Cavern"; fire("PLAYER_ENTERING_WORLD"); tick(.2)
  MoveForwardStart(); facing = -math.pi/2; speed = 7; tick(8); speed = 0; tick(.2); crop = {715, 70, 450, 465}
end
function S.dungeonpin_server()
  load_("DungeonPin"); function GetPlayerMapPosition() return 0, 0 end
  kind, iname = "party", "Unmapped Dungeon"; fire("PLAYER_ENTERING_WORLD"); facing = -math.pi/2
  local function at(x, y) fire("CHAT_MSG_ADDON", "DPIN", string.format("P;36;%.1f;%.1f;0.0", x, y), "WHISPER", "Me") end
  -- A walked floor plan: a corridor, a hall and a side room.
  for y = 0, 40, 4 do at(0, -y) end
  for x = -12, 16, 4 do for y = 44, 72, 4 do at(x, -y) end end
  for x = 20, 32, 4 do at(x, -58) end
  for x = 36, 48, 4 do for y = 48, 68, 4 do at(x, -y) end end
  at(4, -60); fire("CHAT_MSG_ADDON", "DPIN", "G;Ana,8.0,-50.0,0.0;Bo,-6.0,-64.0,0.0;Cy,40.0,-56.0,0.0", "WHISPER", "Me")
  tick(.2); crop = {715, 140, 450, 325}
end
function S.readywatch_options()
  load_("ReadyWatch"); InterfaceOptionsFrame_OpenToCategory(ReadyWatchOptions)
  local P = ReadyWatchOptions; P:ClearAllPoints(); P:SetPoint("TOPLEFT", 430, -150); P:SetWidth(420); P:SetHeight(385); P:SetFrameStrata("DIALOG")
  P:SetBackdrop({ bgFile = "Tooltip", edgeFile = "Tooltip" }); P:SetBackdropBorderColor(.5, .5, .5); crop = {410, 130, 460, 425}
end
function S.readywatch_icons()
  ReadyWatchDB = { numbers = true, icons = true, alert = true, y = 0, alertY = 90 }
  local spells = { { "Blink", 14 }, { "Cold Burst", 75 }, { "Mana Well", 220 }, { "Ice Shell", 3 } }
  function GetSpellTabInfo() return "", "", 0, #spells end; function GetNumSpellTabs() return 1 end
  function GetSpellName(i) return spells[i] and spells[i][1] end; function GetSpellTexture(i) return "ability" .. i * 7 end; function IsPassiveSpell() end
  function GetSpellCooldown(i) return now - spells[i][2] * .2, spells[i][2], 1 end
  load_("ReadyWatch"); fire("PLAYER_ENTERING_WORLD"); tick(.3); SlashCmdList.READYWATCH("test"); tick(.15); crop = {440, 200, 400, 200}
end
function S.tempobars_ticks()
  function GetSpellInfo(i) if i == 48156 then return "Mind Flay", "Rank 9" elseif i == 47823 then return "Hellfire", "Rank 5" elseif i == 42940 then return "Blizzard", "Rank 9" end end
  function UnitIsPlayer() return true end
  function GetNetStats() return 0, 0, 64 end
  TempoBarsDB = { theme = "moon", version = 2 }; load_("TempoBars"); fire("PLAYER_ENTERING_WORLD")
  function UnitCastingInfo() end
  local t0 = now
  function UnitChannelInfo(u) if u == "player" then return "Blizzard", "Rank 9", "Blizzard", "ability5", t0*1000, t0*1000 + 6900, nil, false end; return "Mind Flay", "Rank 9", "Mind Flay", "ability9", t0*1000, t0*1000 + 2700, nil, false end
  fire("UNIT_SPELLCAST_CHANNEL_START", "player", "Blizzard", "Rank 9"); fire("UNIT_SPELLCAST_CHANNEL_START", "target", "Mind Flay", "Rank 9")
  tick(1.2); crop = {490, 450, 300, 140}
end
-- The addons built on Window.lua, with the pretend player and group from tests/kit.lua.
local function world(name, class, level)
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks","SetFocus","ClearFocus","Enable"} do M[m] = function() end end
  function M:GetText() return self.text_ end; function M:Disable() self.off = true end; function M:GetScale() return self.scale end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  tooltip(480, -300, 250); GameTooltip:Hide(); CreateFrame("Frame", "ItemRefTooltip", UIParent)
  local f = assert(io.open(root .. "/tests/kit.lua")); local kit = f:read("*a"); f:close()
  assert(loadstring(assert(kit:match("%-%- units:.-\n(.-)%-%- helpers"))))()
  assert(loadstring(assert(kit:match("\n(bit=.-)\nRAID"))))()
  RANDOM_ROLL_RESULT = "%s rolls %d (%d-%d)"; function ChatEdit_InsertLink() end; function IsShiftKeyDown() end; IsControlKeyDown = IsShiftKeyDown; _G.party, _G.raid = 0, 0
  local function c(r, g, b) return { r = r, g = g, b = b } end
  RAID_CLASS_COLORS = { MAGE = c(.41,.8,.94), PRIEST = c(1,1,1), WARRIOR = c(.78,.61,.43), DRUID = c(1,.49,.04), ROGUE = c(1,.96,.41) }
  CLASS_ICON_TCOORDS = {}; units.player.class, units.player.level = class or "WARRIOR", level or 80; WITH_DATA = true
  local shared = load_(name); SlashCmdList[name:upper()](""); tick(.8); return shared
end
local function press(test, method) for _, f in ipairs(frames) do if test(f) then f.scripts.OnClick(f, "LeftButton") return f end end end
local function rowOf(text) press(function(f) return f.entry and vis(f) and f.name and f.name.text_ and f.name.text_:find(text, 1, true) end) end
function S.itemgiver()
  world("ItemGiver"); ItemGiverSearch:SetText("epic plate head"); SlashCmdList.ITEMGIVER("epic plate head"); press(function(f) return f.entry and type(f.entry) == "table" and vis(f) end); crop = {196, 72, 888, 578}
end
function S.playercard()
  function CanInspect() return true end; function CheckInteractDistance() return true end; function NotifyInspect() end
  world("PlayerCard"); units.target = { name = "Bob", class = "WARRIOR", race = "Dwarf", level = 72, hp = 9120, hpm = 11300, player = true, guild = "Sample Guild", worn = { [1] = 1, [5] = 2 }, on = true }
  items[1] = { name = "a", level = 174 }; items[2] = { name = "b", level = 181 }
  PlayerCardDB.history = { "Ann", "Cat" }; SlashCmdList.PLAYERCARD(""); SlashCmdList.PLAYERCARD("")
  for _, l in ipairs{"Player Bob (guid: 12)", "Account: BOB (ID: 7), GMLevel: 0", "Latency: 48 ms", "Level: 72 (310500/1555500 XP (1245000 XP left))", "Race: Male Dwarf, Warrior", "Alive ?: Yes", "Money: 812g45s10c", "Map: Northrend, Zone: Howling Fjord", "Guild: Sample Guild (ID: 3)", "Played time: 9d 4h 12m", "Mails: 2 Read/5 Total"} do fire("CHAT_MSG_SYSTEM", l) end
  crop = {286, 96, 708, 528}
end
function S.eventhost()
  world("EventHost"); for _, n in ipairs{"Ann", "Bob", "Cat", "Dora", "Eli"} do EventHostDB.players[#EventHostDB.players + 1] = { name = n, picked = n ~= "Dora", winner = n == "Cat" } end
  items[49623] = { name = "Shadowmourne" }; EventHostItem:SetText("49623"); EventHostItem.scripts.OnTextChanged(); EventHostGold:SetText("100"); EventHostText:SetText("Hide and seek starts in Stormwind!"); EventHostWindow.scripts.OnShow(); crop = {246, 76, 788, 568}
  end
function S.alttracker()
  function GetContainerNumSlots() return 0 end; function GetMoney() return 48123456 end; function GetRealmName() return "Home" end; function UnitXP() return 0 end; function UnitXPMax() return 0 end; function GetXPExhaustion() end; function IsResting() end; function GetNumSkillLines() return 0 end; function GetSpellInfo() end
  world("AltTracker"); local R = AltTrackerDB.realms.Home; local t = time()
  R.Me.bags, R.Me.bank = {}, {}
  R.Sample = { class = "PRIEST", race = "Human", level = 80, money = 91234567, seen = t - 7200, zone = "Dalaran", bank = {}, guild = "Sample Guild" }
  R.Tester = { class = "ROGUE", race = "Gnome", level = 64, money = 3456789, seen = t - 86400 * 4, zone = "Shattrath City", bank = {}, xp = 220000, xpMax = 600000, rest = 100000, resting = true }
  R.Banker = { class = "MAGE", race = "Human", level = 12, money = 512345600, seen = t - 86400, zone = "Stormwind City", xp = 2000, xpMax = 10000, rest = 0, resting = true }
  SlashCmdList.ALTTRACKER(""); SlashCmdList.ALTTRACKER(""); crop = {206, 88, 868, 546}
end
function S.kickwatch()
  function GetSpellInfo(i) return i == 6552 and "Pummel" or nil end; function GetSpellCooldown() return 0, 0, 1 end
  world("KickWatch"); options[1]:Hide(); KickWatchDB.y = 0; SlashCmdList.KICKWATCH("center"); SlashCmdList.KICKWATCH("test"); tick(1.4); crop = {470, 150, 340, 104}
end
function S.pullcheck()
  local sp = { [21562] = "Prayer of Fortitude", [20217] = "Kings", [1126] = "Mark", [35272] = "Well Fed", [27681] = "Prayer of Spirit" }; function GetSpellInfo(i) return sp[i] end; function GetInventoryItemDurability() return 90, 100 end; function SendAddonMessage() end
  world("PullCheck"); function GetNumPartyMembers() return 4 end; local F, S_, K, W = { "Prayer of Fortitude", 21562 }, { "Prayer of Spirit", 27681 }, { "Mark", 1126 }, { "Well Fed", 1 }
  local function u(n, c, b, x) local t = { name = n, class = c, level = 80, hp = 100, hpm = 100, mp = 100, mpm = 100, on = true, near = true, buffs = b }; for k, v in pairs(x or {}) do t[k] = v end return t end
  units.player = u("You", "WARRIOR", { F, K, W }); units.party1 = u("Ann", "PRIEST", { F, S_, K, W }); units.party2 = u("Bob", "DRUID", { S_, K }, { mp = 52 }); units.party3 = u("Cat", "MAGE", { F, S_, K, W }, { near = false }); units.party4 = u("Eli", "ROGUE", { F, K, W })
  fire("CHAT_MSG_ADDON", "PullCheck", "18", "PARTY", "Bob"); tick(1.2); crop = {361, 148, 558, 428}
  function IsPartyLeader() return true end; function GetReadyCheckStatus(u) return ({ player = "ready", party1 = "ready", party2 = "waiting", party3 = "ready", party4 = "notready" })[u] end; fire("READY_CHECK", "You", 30); tick(1.2)
end
function S.repplanner()
  local list = { { "Argent Crusade", 7, 30500 }, { "Kirin Tor", 6, 12200 }, { "Knights of the Ebon Blade", 6, 9800 }, { "The Wyrmrest Accord", 7, 24100 }, { "The Kalu'ak", 5, 5200 }, { "Timbermaw Hold", 4, 900 }, { "Stormwind", 8, 42500 }, { "Ironforge", 7, 33000 }, { "The Sons of Hodir", 4, 0 }, { "Argent Dawn", 5, 4100 } }
  function GetNumFactions() return #list end; function GetFactionInfo(i) local f = list[i]; return f[1], "", f[2], 0, 0, f[3] end; function GetQuestsCompleted() return {} end
  world("RepPlanner"); fire("QUEST_QUERY_COMPLETE"); rowOf("Timbermaw"); crop = {206, 78, 868, 566}
end
local function partypins()
  CreateFrame("Frame", "WorldMapTooltip", UIParent):Hide()
  file, zone = "Elwynn", 2; function GetCurrentMapDungeonLevel() return 0 end; function GetRealZoneText() return "Westfall" end; function GetRealmName() return "x" end; function UnitGUID() return "0x1" end
  local names, num = { { "Tanaris", "Winterspring" }, { "Elwynn Forest", "Westfall" } }, 2; local files, c_ = { { "Tanaris", "Winterspring" }, { "Elwynn", "Westfall" } }, 2
  function GetMapContinents() return "a", "b" end; function GetMapZones(c) return unpack(names[c]) end; function SetMapZoom(c, z) c_, num, file = c, z, files[c][z] end; function GetCurrentMapZone() return num end; function SetMapToCurrentZone() SetMapZoom(2, 2) end
  function IsInGuild() end; function GetNumIgnores() return 0 end; function date(_, t) return ({ "27 Dec", "28 Dec", "29 Dec" })[t] or "29 Dec" end; function SendAddonMessage() end; function M:GetChildren() end; function M:IsVisible() return vis(self) end
  world("PartyPins"); function GetNumPartyMembers() return 2 end
  local list = { { "Bob", 8, "Westfall", 4250, 7180, "Deadmines run at 8, meet here", 1 }, { "Me", 1, "Westfall", 5630, 4750, "Free mailbox and inn", 1 }, { "Ann", 3, "Westfall", 6120, 6700, "Good spot for linen cloth", 2 }, { "Bob", 7, "Westfall", 3050, 4480, "Careful, elite patrol", 2 }, { "Me", 4, "Tanaris", 3870, 2010, "Zul'Farrak door", 2 }, { "Ann", 6, "Winterspring", 6120, 3700, "Leather farm", 3 } }
  local notes = select(2, next(PartyPinsDB.realms)).notes
  for i, n in ipairs(list) do local o = n[1] == "Me" and PartyPinsDB.owner or n[1]; notes[o .. ":" .. i] = { owner = o, id = i, rev = 1, by = n[1], icon = n[2], file = n[3], level = 0, x = n[4], y = n[5], text = n[6], at = n[7], to = i == 5 and "me" or "group" } end
end
function S.partypins_list()
  partypins(); PartyPinsWindow:Hide(); PartyPinsWindow:Show(); crop = {390, 105, 500, 490}
end
function S.partypins_map()
  partypins(); PartyPinsWindow:Hide(); WorldMapFrame:Show(); SetMapToCurrentZone(); fire("WORLD_MAP_UPDATE"); tick(.2); back = "map"
  for _, f in ipairs(frames) do if f.note and f.note.text == "Free mailbox and inn" then f.scripts.OnClick(f, "LeftButton") end end
end
local function bestinslot()
  function GetTalentTabInfo(i) return "", nil, ({ 5, 60, 6 })[i] end; function GetNumTalents() return 0 end; function GetActiveTalentGroup() return 1 end; function GetNumSkillLines() return 0 end; function GetItemStats() return {} end; function GetItemCount() return 0 end
  for _, m in ipairs{"SetBlendMode","SetTexCoord","SetUnit","Undress","TryOn","SetRotation","SetOwner","SetHyperlink"} do M[m] = function() end end; function M:SetVertexColor(...) self.vc = { ... } end
  function GetInventorySlotInfo(n) return 1, "PaperDoll-" .. n end; function GetSpellInfo(i) return "", "", "spell" .. i end
  BestInSlotCharDB = { raid = { [80] = 5 }, size = 2 }
  local worn = { [1] = "47717:3817", [2] = 47607, [3] = "46037:3808", [5] = "45712:3832", [6] = 47614, [7] = 47830, [8] = 45330, [9] = 47680, [10] = 47609, [11] = 47703, [12] = 47578, [13] = 47726, [14] = 46312, [15] = 46032, [16] = 49299, [17] = 46067, [18] = 49305 }
  world("BestInSlot", "WARRIOR", 80)
  function GetItemGem(_, i) if i == 1 then return "gem", "|Hitem:40111:0|h" end end
  function GetInventoryItemLink(_, s) return worn[s] and "|cffa335ee|Hitem:" .. worn[s] .. ":0|h[x]|h|r" end
  function GetItemInfo() return "x", "|Hitem:1|h", 4, 238, 80, "", "", 1, "" end
  tick(20); crop = {184, 21, 912, 690}
end
function S.bestinslot() bestinslot(); press(function(f) return f.slot == 5 and f.kind == "Button" and vis(f) end) end
function S.bestinslot_menu() bestinslot(); press(function(f) return f.label and f.arrow and vis(f) and f.label.text_:find("Getting ready") end); crop = {184, 21, 912, 342} end
function S.bestinslot_totals() bestinslot(); press(function(f) return f.view == "totals" and vis(f) end) end
function S.bestinslot_gems() bestinslot(); press(function(f) return f.view == "extras" and vis(f) end) end
function S.bestinslot_priorities() bestinslot(); press(function(f) return f.view == "guide" and vis(f) end) end
function S.bestinslot_upgrades() bestinslot(); press(function(f) return f.slot == 11 and f.kind == "Button" and vis(f) end); press(function(f) return f.view == "upgrades" and vis(f) end); tick(.2) end
local function extras()
  for _, m in ipairs{"SetOwner","SetHyperlink","ClearModel","SetCreature","SetRotation","HighlightText","SetTexCoord"} do M[m] = function() end end; function M:SetVertexColor(...) self.vc = { ... } end
  function GetSpellInfo(i) return "Spell " .. i, "", "spell" .. i end; CreateFrame("Frame", "WorldMapTooltip", UIParent):Hide()
  local names, files, n = { "Elwynn Forest", "Sholazar Basin", "Zul'Drak", "The Storm Peaks" }, { "Elwynn", "SholazarBasin", "ZulDrak", "TheStormPeaks" }, 1
  function GetMapContinents() return "a" end; function GetMapZones() return unpack(names) end; function SetMapZoom(_, z) n = z end; function SetMapToCurrentZone() n = 1 end; function GetCurrentMapZone() return n end; function GetMapInfo() return files[n] end; function GetRealZoneText() return names[1] end; function GetPlayerMapPosition() return .42, .65 end
end
function S.bestinslot_stats()
  bestinslot(); extras(); local rate = { [6] = 198, [9] = 742, [18] = 210, [24] = 131, [25] = 456, [2] = 0, [3] = 0 }
  function GetCombatRating(i) return rate[i] or 0 end; function GetCombatRatingBonus(i) return (rate[i] or 0) / 32.79 end; function UnitStat(_, i) return ({ 1650, 420, 1900, 60, 80 })[i], 0, 0, 0 end; function UnitAttackPower() return 5200, 900, 0 end; function UnitArmor() return 14000, 14000 end; function UnitDefense() return 400, 0 end
  function OffhandHasWeapon() return true end; function UnitRace() return "Orc", "Orc" end; function GetNumTalentTabs() return 1 end; function GetNumTalents() return 1 end; function GetActiveTalentGroup() return 1 end; function GetTalentInfo() return "Precision", "", 5, 1, 3 end; function GetExpertise() return 16, 16 end; function GetCritChance() return 38.4 end; function GetDodgeChance() return 9 end; function GetParryChance() return 11 end; function GetBlockChance() return 5 end; function GetShieldBlock() return 0 end
  units.player.ptype = 1; SlashCmdList.BESTINSLOTSTATS(""); tick(.1)
end
function S.talentplanner()
  extras(); function GetNumTalents() return 0 end; function GetGlyphSocketInfo() end; world("TalentPlanner", "WARRIOR", 80); SlashCmdList.TALENTPLANNER("warrior/30202300233-305053000500310153120511351/43418,43423,43432"); TalentPlannerDB.builds["Fury raid"] = "warrior/30202300233-305053000500310153120511351"; TalentPlannerDB.builds["Prot, dungeons"] = "warrior/2500030023-302-053351225000210521030113321"; TalentPlannerDB.builds["Cat for Tom"] = "druid/-553202032322010053100030310511"; TalentPlannerWindow:Hide(); TalentPlannerWindow:Show(); crop = {182, 14, 916, 700}
end
function S.petfinder()
  extras(); world("PetFinder", "HUNTER", 80); SlashCmdList.PETFINDER("spirit beast"); tick(.5); rowOf("Loque"); tick(.2); crop = {186, 60, 908, 606}
end
function S.trainerplan()
  extras(); function GetNumSpellTabs() return 1 end; function GetSpellTabInfo() return "", "", 0, 3 end; function GetSpellLink(i) return "|Hspell:" .. ({ 6673, 100, 772 })[i] .. "|h" end; function GetNumSkillLines() return 1 end; function GetSkillLineInfo() return "Mining", nil, nil, 60 end; function GetMoney() return 14250 end
  world("TrainerPlan", "WARRIOR", 18); press(function(f) return f.label and f.label.text_ == "Show: Now" and vis(f) end); press(function(f) return f.pick and vis(f) and f.label.text_ == "Next 10 levels" end); crop = {216, 60, 848, 610}
end
function S.settracker()
  extras(); function GetItemCount(i) return i == 16905 and 1 or 0 end; M.NumLines = function() return 0 end; world("SetTracker", "ROGUE", 60)
  function GetInventoryItemLink(_, s) local w = ({ [1] = 16908, [3] = 16832, [10] = 16907, [9] = 16911 })[s]; return w and "|Hitem:" .. w .. ":0|h" end
  M.NumLines = function() return 3 end; for i, t in ipairs{ "(3) Set: (the game's own words)", "(5) Set: (the game's own words)", "(8) Set: (the game's own words)" } do local f = UIParent:CreateFontString(nil, "ARTWORK", "GameFontNormal"); f:SetText(t); f:Hide(); _G["SetTrackerScanTextLeft" .. i] = f end
  SlashCmdList.SETTRACKER("bloodfang"); tick(.5); crop = {196, 60, 888, 606}
end
function S.morphbox()
  extras(); world("MorphBox", "MAGE", 80); SlashCmdList.MORPHBOX("murloc"); tick(.5); press(function(f) return f.entry and vis(f) and f.entry.name == "Murloc Warrior" end); tick(.2); units.target = { name = "Bob" }; crop = {236, 70, 808, 586}
end
function S.dungeonguide()
  extras(); M.SetModelScale = function() end; function M:GetStringHeight() return 12 end
  saved_ = { { "Utgarde Keep", 7, 41000, 2, true, false, 0, false, 5, "Heroic" } }; function GetQuestsCompleted() return {} end
  world("DungeonGuide", "WARRIOR", 80); function GetNumSavedInstances() return 1 end; function GetSavedInstanceInfo() return unpack(saved_[1], 1, 10) end; fire("UPDATE_INSTANCE_INFO"); SlashCmdList.DUNGEONGUIDE("utgarde keep"); press(function(f) return f.label and f.label.text_ == "Loot" and vis(f) end); rowOf("Ingvar"); crop = {128, 56, 1024, 620}
end
local function bossPage(place, boss, spell)
  extras(); local N = {[26662]="Berserk",[42669]="Smash",[42705]="Enrage",[42708]="Staggering Roar",[42723]="Dark Smash",[42724]="Cleave",[42729]="Dreadful Roar",[42730]="Woe Strike",[42749]="Throw Axe",[42912]="Summon Banshee",[69055]="Bone Slice",[69057]="Bone Spike Graveyard",[69065]="Impaled",[69076]="Bone Storm",[69140]="Coldflame",[69147]="Coldflame",[70337]="Necrotic Plague",[70358]="Summon Drudge Ghouls",[70372]="Summon Shambling Horror",[70541]="Infest",[72133]="Pain and Suffering",[72350]="Fury of Frostmourne",[73539]="Summon Shadow Trap"}; function GetSpellInfo(i) return N[i] or "Spell " .. i, "", "spell" .. i end
  function M:GetStringHeight() local n = 0; for line in ((self.text_ or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") .. "\n"):gmatch("(.-)\n") do n = n + math.max(1, math.ceil(#line * 5.3 / self.w)) end; return self.text_ == "" and 0 or n * 12 end
  M.SetModelScale = function() end; world("DungeonGuide", "WARRIOR", 80); SlashCmdList.DUNGEONGUIDE(place); rowOf(boss); crop = {128, 56, 1024, 620}
end
function S.stepout()
  extras(); world("StepOut"); options[1]:Hide(); StepOutDB.y = 0; SlashCmdList.STEPOUT("center"); StepOutDB.y = 0; for i = 1, 3 do fire("COMBAT_LOG_EVENT_UNFILTERED", 1, "SPELL_DAMAGE", "M", "Void Zone", 1, UnitGUID("player"), "You", 1, 28865, "Consumption", 32, 3120, 0, 32, 0, 0, 0); tick(.7) end; crop = {420, 40, 440, 170}
end
function S.dungeonguide_boss() bossPage("icecrown citadel", "Lord Marrowgar") end
function S.dungeonguide_lichking() bossPage("icecrown citadel", "The Lich King") end
-- A made-up two-minute boss fight after three smaller ones, played through the combat log.
local function battle()
  INSTANCE_RESET_SUCCESS = "%s"; function date() return "20:00" end
  local busy = false
  math.randomseed(7); world("FightMeter", "MAGE"); function UnitAffectingCombat() return busy end; function IsInGuild() end; function IsInInstance() return true, "party" end; function GetInstanceInfo() return "Utgarde Keep", "party", 2 end; fire("PLAYER_ENTERING_WORLD"); SlashCmdList.FIGHTMETER("")
  local function u(n, c, g) return { name = n, class = c, level = 80, guid = g, on = true, hp = 9000, hpm = 10000 } end
  function UnitIsFeignDeath() end
  units.player = u("You", "MAGE", "P0"); units.party1 = u("Bob", "WARRIOR", "P1"); units.party2 = u("Ann", "PRIEST", "P2"); units.party3 = u("Eli", "ROGUE", "P3"); units.party4 = u("Dora", "DRUID", "P4"); function GetNumPartyMembers() return 4 end; fire("PARTY_MEMBERS_CHANGED")
  local function log(e, s, d, ...) fire("COMBAT_LOG_EVENT_UNFILTERED", 1, e, s.guid, s.name, 0x512, d.guid, d.name, d.flags or 0x512, ...) end
  local P = units
  local kit_ = { { P.player, 1.8, { { "Fireball", 5200 }, { "Scorch", 2300 }, { "Living Bomb", 1500 }, { "Fire Blast", 2600 }, { "Pyroblast", 7800 } } }, { P.party1, 1.4, { { "Heroic Strike", 2100 }, { "Shield Slam", 2900 }, { "Revenge", 1300 }, { "Melee", 800 } } },
    { P.party3, .8, { { "Sinister Strike", 1500 }, { "Eviscerate", 4100 }, { "Melee", 900 }, { "Deadly Poison", 700 } } }, { P.party4, 2, { { "Wrath", 3200 }, { "Starfire", 6100 }, { "Moonfire", 1100 } } }, { P.party2, 4, { { "Smite", 1600 }, { "Holy Fire", 2500 } } } }
  local function fight(name, seconds, boss, dead)
    busy = true; local foe = { guid = "M" .. name, name = name, flags = 0x10a48 }; units.party1target = { name = name, foe = true, level = boss and -1 or 80 }
    local due = {}; local t = 0
    while t < seconds do
      for i, k in ipairs(kit_) do
        due[i] = due[i] or math.random() * k[2]
        if t >= due[i] and not (dead and i == 3 and t > dead) then
          local rush = boss and (t > seconds * .72 and 1.9 or t > 42 and t < 54 and .25) or 1
          local s = k[3][math.random(#k[3])]; local crit = math.random() < .28
          if rush > .3 or math.random() < .3 then log("SPELL_DAMAGE", k[1], foe, 1, s[1], 4, math.floor(s[2] * (.8 + math.random() * .4) * (crit and 1.8 or 1) * math.max(rush, 1)), 0, 4, 0, 0, 0, crit and 1 or nil) end
          due[i] = t + k[2] * (.8 + math.random() * .4)
        end
      end
      if math.random() < .3 then log("SPELL_DAMAGE", { guid = "x", name = name }, P.party1, 1, "Smash", 1, math.random(2000, 6000), 0, 1) end
      if math.random() < .25 then local h = ({ "Flash Heal", "Renew", "Prayer of Mending", "Greater Heal" })[math.random(4)]; log("SPELL_HEAL", P.party2, P.party1, 1, h, 2, math.random(2500, 6500), math.random(0, 1500), 0, nil) end
      if boss then
        if t % 12 == 0 then log("SPELL_AURA_APPLIED", P.player, foe, 1, "Living Bomb", 4, "DEBUFF") elseif t % 12 == 10.5 then log("SPELL_AURA_REMOVED", P.player, foe, 1, "Living Bomb", 4, "DEBUFF") end
        if t == 2 or t == 60 then log("SPELL_AURA_APPLIED", P.player, foe, 1, "Improved Scorch", 4, "DEBUFF") elseif t == 45 then log("SPELL_AURA_REMOVED", P.player, foe, 1, "Improved Scorch", 4, "DEBUFF") end
        if t % 40 == 20 then log("SPELL_AURA_APPLIED", P.player, P.player, 1, "Combustion", 4, "BUFF") elseif t % 40 == 32 then log("SPELL_AURA_REMOVED", P.player, P.player, 1, "Combustion", 4, "BUFF") end
        if t % 17 == 5 then log("SPELL_INTERRUPT", t % 2 == 1 and P.party3 or P.party1, foe, 1, "Kick", 1, 2, "Dreadful Roar", 1) end
        if t % 45 == 11 then log("SPELL_DISPEL", P.party2, P.party1, 1, "Dispel Magic", 2, 3, "Woe Strike", 1) end
        if t % 9 == 4 and not (dead and t > dead and t % 2 == 0) then log("SPELL_DAMAGE", { guid = "x", name = name }, t % 2 == 0 and P.party3 or P.party4, 1, "Dark Smash", 32, math.random(1800, 3400), 0, 32) end
        if dead then units.party3.hp = math.max(400, 10000 - math.max(0, t - dead + 8) * 1150) end
        if dead and t > dead - 8 and t < dead and t % 2 == 0 then log("SPELL_DAMAGE", { guid = "x", name = name }, P.party3, 1, t % 4 == 0 and "Dark Smash" or "Smash", 32, math.random(1900, 2600), 0, 32) end
        if dead and t == dead - 5 then log("SPELL_HEAL", P.party2, P.party3, 1, "Flash Heal", 2, 2200, 0, 0, nil) end
      end
      if math.random() < .06 then log("SPELL_MISSED", P.party3, foe, 1, "Sinister Strike", 1, ({ "DODGE", "PARRY", "MISS" })[math.random(3)]) end
      if math.random() < .05 then log("SPELL_HEAL", P.party4, P.party1, 1, "Rejuvenation", 8, math.random(1000, 2500), 300, 0, nil) end
      if dead and t >= dead and t < dead + .5 then fire("COMBAT_LOG_EVENT_UNFILTERED", 1, "UNIT_DIED", nil, nil, 0, "P3", "Eli", 0x512) end
      now = now + .5; t = t + .5; if t % 5 == 0 then tick(.02) end
    end
    if boss then fire("COMBAT_LOG_EVENT_UNFILTERED", 1, "UNIT_DIED", nil, nil, 0, foe.guid, name, foe.flags) end
    busy = false; tick(4.5)
  end
  fight("Dragonflayer Ironhelm", 24); fight("Prince Keleseth", 71, true); fight("Proto-Drake Rider", 33); fight("Dalronn the Controller", 64, true, 40); fight("Dragonflayer Strategist", 28); fight("Tunneling Ghoul", 19); fight("Ingvar the Plunderer", 118, true, 88)
end
function S.fightmeter()
  battle(); local f = FightMeterFrame; FightMeterDB.meterX, FightMeterDB.meterY = 60, 0; SlashCmdList.FIGHTMETER("center"); FightMeterWindow:Hide()
  tooltip(388, -300, 190); f.rows[1].scripts.OnEnter(f.rows[1]); GameTooltip:ClearAllPoints(); GameTooltip:SetPoint("TOPLEFT", 300, -285); crop = {285, 270, 500, 185}
end
local function metermenu(button)
  battle(); FightMeterDB.meterX, FightMeterDB.meterY = 60, 0; SlashCmdList.FIGHTMETER("center"); FightMeterWindow:Hide(); function MouseIsOver() return true end
  function date(_, t) t = t % 86400; return string.format("%02d:%02d:%02d", t / 3600, t / 60 % 60, t % 60) end
  function GetCursorPosition() return 760, 520 end; local b = FightMeterFrame[button]; b.scripts.OnClick(b, "RightButton"); crop = {480, 180, 620, 480}
end
function S.fightmeter_menu() metermenu("kind") end
function S.fightmeter_fights() metermenu("view") end
function S.fightmeter_group() battle(); FightMeterDB.shown = false; SlashCmdList.FIGHTMETER("graph"); FightMeterFrame:Hide(); crop = {176, 60, 928, 606} end
function S.fightmeter_player() S.fightmeter_group(); press(function(f) return f.entry and vis(f) and f.entry.name == "You" and f.entry.rate end) end
function S.fightmeter_both() S.fightmeter_group(); SlashCmdList.FIGHTMETER("both"); FightMeterFrame:Hide(); press(function(f) return f.entry and vis(f) and f.entry.name == "Bob" and f.entry.rate end) end
local function more(id, who)
  S.fightmeter_group(); FightMeterAccountDB.avoid["Dark Smash"] = true; SlashCmdList.FIGHTMETER(id); FightMeterFrame:Hide()
  if who then press(function(f) return f.entry and vis(f) and f.entry.name == who and f.entry.right end) end
end
function S.fightmeter_deaths() more("deaths", "Eli") end
function S.fightmeter_uptime() more("uptime", "You") end
function S.fightmeter_avoidable() more("avoidable") end
function S.fightmeter_activity() more("activity") end
function S.fightmeter_interrupts() more("interrupts") end
function S.fightmeter_instance() S.fightmeter_group(); press(function(f) return f.entry and vis(f) and f.entry.bars end) end
local function staffpanel()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks","SetFocus","ClearFocus"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  function ChatEdit_InsertLink() end
  function UnitExists() return false end
  assert(loadfile(root .. "/StaffPanel/Commands.lua"))(); load_("StaffPanel"); SlashCmdList.STAFFPANEL("")
  crop = {260, 78, 760, 550}
end
function S.staffpanel_buttons() staffpanel() end
function S.staffpanel_commands()
  staffpanel()
  press(function(f) return f.index and f.label.text_ == "Items, bags and mail" end)
  press(function(f) return f.command and f.command[1] == "additem" end)
  local n = 0
  for _, f in ipairs(frames) do if f.kind == "EditBox" then n = n + 1; if n == 2 then f.text_ = "Bob 6948" end end end
end
local function craftfinder()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","RegisterForClicks","ClearFocus"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  tooltip(480, -300, 210); CreateFrame("Frame", "ItemRefTooltip", UIParent)
  local bags = { [12360] = 41, [12810] = 14, [12644] = 3, [12359] = 60, [12655] = 9, [7078] = 6 }
  function GetItemCount(id) return bags[id] or 0 end
  function GetItemIcon(id) return "item" .. id end
  local names = { [2018] = "Blacksmithing", [2575] = "Mining" }
  function GetSpellInfo(id) return names[id], "", "spell" .. id end
  function GetNumSkillLines() return 2 end
  function GetSkillLineInfo(i) return ({ "Blacksmithing", "Mining" })[i], false, true, ({ 305, 300 })[i] end
  function IsShiftKeyDown() return false end
  local known = { 16994, 16985, 16995, 16988, 16984, 16991, 9972, 16992 }
  function IsTradeSkillLinked() return false end
  function GetNumTradeSkills() return #known end
  function GetTradeSkillRecipeLink(i) return "|Henchant:" .. known[i] .. "|h" end
  assert(loadfile(root .. "/CraftFinder/Recipes.lua"))(); load_("CraftFinder"); fire("TRADE_SKILL_SHOW"); tick(.5)
  crop = {211, 74, 858, 558}
end
local function lootledger()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","RegisterForClicks","ClearFocus"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  tooltip(480, -300, 250); CreateFrame("Frame", "ItemRefTooltip", UIParent)
  function GetItemIcon(id) return "item" .. id end
  function UnitExists() return false end
  assert(loadfile(root .. "/LootLedger/Loot.lua"))(); load_("LootLedger"); crop = {171, 64, 938, 578}
end
local function open(text) press(function(f) return f.label and vis(f) and f.label.text_ == text end) end
function S.lootledger_boss()
  lootledger(); GameTooltip:Hide(); SlashCmdList.LOOTLEDGER(""); open("Wrath"); open("Ulduar"); open("Freya"); open("25"); open("Show: Green and better"); open("Show: Blue and better")
  LootLedgerWindow.scripts.OnMouseWheel(LootLedgerWindow, -1)
end
function S.lootledger_search()
  lootledger(); GameTooltip:Hide(); SlashCmdList.LOOTLEDGER("bonereaver"); SlashCmdList.LOOTLEDGER("tier"); SlashCmdList.LOOTLEDGER("reins")
end
function S.lootledger_tooltip()
  lootledger(); local tip = GameTooltip; crop = {460, 270, 310, 150}
  function tip:GetItem() return "Invincible's Reins", "|Hitem:50818:0|h" end
  tip:AddLine("Invincible's Reins", .64, .21, .93); tip:AddLine("Mount", 1, 1, 1); tip.scripts.OnTooltipSetItem(tip)
end
local function shopfinder()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","RegisterForClicks","ClearFocus"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  tooltip(480, -300, 250); CreateFrame("Frame", "ItemRefTooltip", UIParent)
  function GetItemIcon(id) return "item" .. id end
  function UnitExists() return false end
  function UnitGUID() end
  function GetRealZoneText() return "Orgrimmar" end
  ShopFinderDB = { costs = { [2743] = { { count = 1, name = "Emblem of Frost" } } } }
  assert(loadfile(root .. "/ShopFinder/Shops.lua"))(); load_("ShopFinder"); crop = {171, 64, 938, 578}
end
function S.shopfinder_vendor()
  shopfinder(); GameTooltip:Hide(); SlashCmdList.SHOPFINDER("borya"); press(function(f) return f.entry and vis(f) and f.entry.vendor end)
end
function S.shopfinder_item()
  shopfinder(); GameTooltip:Hide(); SlashCmdList.SHOPFINDER("|Hitem:17020:0|h")
end
function S.shopfinder_tooltip()
  shopfinder(); local tip = GameTooltip; crop = {460, 270, 310, 150}
  function tip:GetItem() return "Bag", "|Hitem:38082:0|h" end
  tip:AddLine('"Gigantique" Bag', .64, .21, .93); tip:AddLine("Bag", 1, 1, 1); tip.scripts.OnTooltipSetItem(tip)
end
local function rarefinder()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","ClearFocus","RegisterForClicks"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  function M:SetVertexColor(...) self.vc = {...} end
  function M:GetChildren() end
  UISpecialFrames, tinsert, GameFontHighlightSmall, ChatTypeInfo = {}, table.insert, {}, { RAID_WARNING = {} }
  for _, n in ipairs{"WorldFrame","WorldMapTooltip","RaidWarningFrame"} do CreateFrame("Frame", n, UIParent) end
  local clock = 1000000; function time() return clock end
  function RaidNotice_AddMessage() end
  function UnitExists() return false end
  function UnitLevel() return 80 end
  function GetRealZoneText() return "The Storm Peaks" end
  RareFinderDB = { killed = { [35189] = clock - 9000 }, seen = { [32630] = { time = clock - 700 } } }
  assert(loadfile(root .. "/RareFinder/Rares.lua"))(); RareFinderMaps = {}
  if scene == "rarefinder_map" then RareFinderMaps.Sample = { 1, 300, -2700, 1300, -900 } end
  load_("RareFinder")
end
function S.rarefinder_list()
  rarefinder(); SlashCmdList.RAREFINDER(""); press(function(f) return f.entry and vis(f) and f.entry.rare.npc == 32491 end); crop = {201, 74, 878, 558}
end
function S.rarefinder_map()
  -- Real spawn points of the Storm Peaks on placeholder map art.
  file, zone = "TheStormPeaks", 1; function GetCurrentMapZone() return 1 end
  assert(loadfile(root .. "/RareFinder/Pins.lua"))()
  rarefinder(); back = "map"; RareFinderWindow:Hide(); WorldMapFrame:Show(); fire("WORLD_MAP_UPDATE")
end
local function questfinder()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","ClearFocus","RegisterForClicks"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  CreateFrame("Frame", "WorldMapTooltip", UIParent)
  function UnitRace() return "Human", "Human" end
  function UnitClass() return "Warrior", "WARRIOR" end
  function UnitLevel() return 8 end
  function UnitGUID() end
  function GetQuestGreenRange() return 6 end
  function GetQuestDifficultyColor(l) if l >= 11 then return {r=1,g=.5,b=.25} elseif l >= 6 then return {r=1,g=1,b=0} elseif l >= 3 then return {r=.25,g=.75,b=.25} end return {r=.5,g=.5,b=.5} end
  function GetNumQuestLogEntries() return 2 end
  function GetNumQuestLeaderBoards() return 0 end
  function GetQuestLogTitle(i) return "x", 1, nil, nil, nil, nil, i == 2 and 1 or nil, nil, ({ 11, 40 })[i] end
  function QueryQuestsCompleted() end
  function GetQuestsCompleted(t) for _, q in ipairs{783,7,15,21,54,62,5261,33,18,6,60,47,61,106} do t[q] = true end return t end
  function GetRealZoneText() return "Elwynn Forest" end
  assert(loadfile(root .. "/QuestFinder/Quests.lua"))(); QuestFinderMaps = {}
  if scene == "questfinder_map" then QuestFinderMaps.Sample = { 0, 1500, -1950, -7950, -10250 } end
  load_("QuestFinder"); fire("QUEST_QUERY_COMPLETE")
end
function S.questfinder_list()
  questfinder(); SlashCmdList.QUESTFINDER(""); QuestFinderWindow.scripts.OnMouseWheel(QuestFinderWindow, -1); QuestFinderWindow.scripts.OnMouseWheel(QuestFinderWindow, -1); press(function(f) return f.quest and vis(f) and f.quest.id == 11 end); crop = {181, 64, 918, 578}
end
function S.questfinder_map()
  -- Real quest givers of one region, drawn on a placeholder map with sample edges.
  file, zone = "Sample", 1; function GetCurrentMapZone() return 1 end
  questfinder(); SlashCmdList.QUESTFINDER("|Hquest:11:1|h"); QuestFinderWindow:Hide(); back = "map"; WorldMapFrame:Show(); fire("WORLD_MAP_UPDATE")
end
function S.questfinder_areas()
  -- Real areas and quest givers of Elwynn Forest, on placeholder map art.
  file, zone = "Elwynn", 1; function GetCurrentMapZone() return 1 end; function GetCurrentMapDungeonLevel() return 0 end
  scene = "questfinder_map"; questfinder()
  local log = { { 11 }, { 40, 1 }, { 60, nil, { "Gold Dust: 4/10", "item" } }, { 83, nil, { "Red Linen Bandana: 2/6", "item" } }, { 88 }, { 176 }, { 46 }, { 52 } }
  function GetNumQuestLogEntries() return #log end
  function GetQuestLogTitle(i) return "x", 1, nil, nil, nil, nil, log[i][2], nil, log[i][1] end
  function GetNumQuestLeaderBoards(i) return log[i][3] and 1 or 0 end
  function GetQuestLogLeaderBoard(_, i) return unpack(log[i][3]) end
  assert(loadfile(root .. "/QuestFinder/Maps.lua"))(); back = "map"; WorldMapFrame:Show(); WorldMapTooltip:Hide()
  fire("QUEST_LOG_UPDATE"); fire("WORLD_MAP_UPDATE"); tick(.5)
  function GetCursorPosition() return 139 + 1002 * .39, 694 - 668 * .83 end
  tick(.2)
end
function S.portfinder_list()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","SetFocus","ClearFocus","RegisterForClicks","SetMaxLetters"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  CreateFrame("Frame", "WorldMapTooltip", UIParent)
  function GetRealZoneText() return "Tanaris" end
  PortFinderDB = { favorites = { [".teleport Gadgetzan"] = true } }
  assert(loadfile(root .. "/PortFinder/Ports.lua"))(); load_("PortFinder"); SlashCmdList.PORTFINDER("")
  press(function(f) return f.port and vis(f) and f.port.name == "Gadgetzan" end); crop = {196, 64, 888, 578}
end
local function eventboard()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","ClearFocus","RegisterForClicks"} do M[m] = function() end end
  function M:GetText() return self.text_ end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}
  function CalendarGetDate() return 3, 12, 29, 2026 end
  function GetGameTime() return 20, 15 end
  EventBoardDB = { favorites = { [15] = true } }
  assert(loadfile(root .. "/EventBoard/Events.lua"))(); load_("EventBoard"); SlashCmdList.EVENTBOARD(""); crop = {196, 74, 888, 558}
end
function S.eventboard_now()
  eventboard(); press(function(f) return f.event and vis(f) and f.event.name == "Winter Veil" end)
end
function S.eventboard_soon()
  eventboard(); press(function(f) return f.label and vis(f) and f.label.text_ == "Coming up" end)
  press(function(f) return f.event and vis(f) and f.event.name == "Darkmoon Faire (Mulgore)" end)
end
local function pick(id) press(function(f) return f.recipe and f.recipe.spell == id and vis(f) end) end
function S.craftfinder_recipe()
  craftfinder(); GameTooltip:Hide(); SlashCmdList.CRAFTFINDER("arcanite bar"); pick(16994)
end
function S.craftfinder_tooltip()
  craftfinder(); local tip = GameTooltip; crop = {430, 270, 310, 150}
  function tip:GetItem() return "Thorium Bar", "|Hitem:12359:0|h" end
  tip:AddLine("Thorium Bar", 1, 1, 1); tip:AddLine("Trade Goods", 1, 1, 1); tip.scripts.OnTooltipSetItem(tip)
end
local function matfinder()
  craftfinder(); CraftFinderWindow:Hide(); for _, m in ipairs{"SetTexCoord", "HasFocus", "SetHyperlink"} do M[m] = M[m] or function() end end; GameTooltip:Hide()
  function GetItemInfo() end; function GetCursorInfo() end; function ChatEdit_InsertLink() end; function IsTradeSkillLinked() end
  local bags = { [2589] = 34, [2840] = 20, [2842] = 6, [3371] = 5, [4338] = 11, [7078] = 6, [12359] = 60, [12644] = 3, [12655] = 9, [12800] = 2, [12803] = 4, [12809] = 1, [12810] = 14, [7910] = 5, [12799] = 3, [7077] = 8 }; function GetItemCount(id) return bags[id] or 0 end
  MatFinderCharDB = { known = { [16643] = true, [16644] = true, [16642] = true, [9964] = true, [16639] = true, [16640] = true, [16641] = true } }; WITH_DATA = true; load_("MatFinder")
end
function S.matfinder()
  matfinder(); SlashCmdList.MATFINDER("item:12359"); press(function(f) return f.entry and vis(f) and f.entry.spell == 16642 end); GameTooltip:Hide(); crop = {190, 74, 902, 562}
end
function S.matfinder_tooltip()
  matfinder(); local tip = GameTooltip; crop = {430, 270, 420, 190}; tip:SetWidth(300)
  function tip:GetItem() return "Thorium Bar", "|Hitem:12359:0|h" end
  tip:AddLine("Thorium Bar", 1, 1, 1); tip:AddLine("Trade Goods", 1, 1, 1); tip.scripts.OnTooltipSetItem(tip)
end
local function professionledger()
  for _, m in ipairs{"SetFontObject","SetAutoFocus","ClearFocus","SetToplevel","SetClampRectInsets","SetHitRectInsets","SetHighlightTexture","SetCheckedTexture","SetSpacing","SetVerticalScroll","UpdateScrollChildRect","SetClampedToScreen","SetHyperlink"} do M[m] = function() end end
  function M:GetText() return self.text_ or "" end; function M:GetCheckedTexture() return self:CreateTexture(nil, "OVERLAY") end
  function M:SetScrollChild(c) c.pane = self; c:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0) end
  function M:SetNormalTexture(i) local x = self:CreateTexture(nil, "ARTWORK"); x:SetAllPoints(self); x:SetTexture(i) end
  UISpecialFrames, tinsert, GameFontHighlightSmall = {}, table.insert, {}; function strtrim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
  local make = CreateFrame
  function CreateFrame(k, n, p, t)
    local o = make(k, n, p, t)
    if t == "UICheckButtonTemplate" then local f = o:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); f:SetPoint("LEFT", o, "RIGHT", 0, 1); _G[n .. "Text"] = f; o.template = "InterfaceOptionsCheckButtonTemplate"
    elseif t and t:find("ScrollFrame") then _G[n .. "ScrollBar"] = { SetValue = function() end }; o.offset = 0 end
    return o
  end
  function FauxScrollFrame_Update() end; function FauxScrollFrame_GetOffset(f) return f.offset end; function FauxScrollFrame_SetOffset(f, v) f.offset = v end
  local names = { [3908] = "Tailoring", [2550] = "Cooking", [3273] = "First Aid", [7411] = "Enchanting" }
  function GetSpellInfo(i) return names[i], "", "spell" .. i end
  local bags = { [2589] = 34, [2592] = 60, [2320] = 12, [2321] = 5, [2996] = 8, [4306] = 21, [2605] = 2 }
  function GetItemCount(i) return bags[i] or 0 end; function GetItemIcon(i) return "item" .. i end; function GetItemInfo() end
  function UnitLevel() return 34 end; function UnitFactionGroup() return "Alliance" end; function GetRealZoneText() return "Stormwind City" end
  function IsSpellKnown() end; function QueryQuestsCompleted() fire("QUEST_QUERY_COMPLETE") end; function GetQuestsCompleted() end
  local skill = { { "Tailoring", 150, 225 }, { "Enchanting", 140, 150 }, { "Cooking", 90, 150 }, { "First Aid", 120, 150 } }
  function GetNumSkillLines() return #skill end; function GetSkillLineInfo(i) local s = skill[i]; return s[1], nil, nil, s[2], 0, 0, s[3] end
  WITH_DATA = true
  ProfessionLedgerCharDB = { scanned = { [197] = true }, known = { [197] = {} } }
  ProfessionLedgerDB = ProfessionLedgerDB or {}; ProfessionLedgerDB.last = 197; load_("ProfessionLedger")
  for id, r in pairs(ProfessionLedgerDB_Static.recipes[197]) do if r.s < 100 then ProfessionLedgerCharDB.known[197][id] = true end end
  tick(6); SlashCmdList.PROFESSIONLEDGER(""); ProfessionLedgerFrame:ClearAllPoints(); ProfessionLedgerFrame:SetPoint("TOPLEFT", 150, -30); crop = {138, 20, 1000, 680}
  ProfessionLedgerMinimap:Hide(); for _, f in ipairs(frames) do if f.template == "InterfaceOptionsCheckButtonTemplate" then f.scripts.OnShow(f) end end
end
function S.professionledger() professionledger(); press(function(f) return f.entry and f.entry.r and f.entry.r.n == "Gray Woolen Shirt" end) end
function S.professionledger_raw() ProfessionLedgerDB = { selOnly = true, raw = true }; S.professionledger() end
S[scene]()
-- output ---------------------------------------------------------
local STR = { BACKGROUND=1, LOW=2, MEDIUM=3, HIGH=4, DIALOG=5, FULLSCREEN=6, FULLSCREEN_DIALOG=7 }
local LAY = { BACKGROUND=1, BORDER=2, ARTWORK=3, OVERLAY=4 }
local function strata(o) while o do if o.strata then return STR[o.strata] end o = o.parent end return 3 end
local function shownAll(o) local a = 1; while o do if not o.shown then return nil end a = a * (o.alpha or 1); o = o.parent end return a end
local list = {}
for _, o in ipairs(all) do
  local fr = (o.kind == "Texture" or o.kind == "Font") and o.parent or o
  if not o.fixed and shownAll(o) and fr ~= CastingBarFrame and (next(o.pts)) then
    o.z = strata(fr)*1e7 + fr.level*1e5 + (o == fr and (o.kind == "Cooldown" and 5 or 2) or LAY[o.layer] or 3)*1e4 + o.seq
    list[#list+1] = o
  end
end
table.sort(list, function(a, b) return a.z < b.z end)
local function css(r, g, b, a) return string.format("rgba(%d,%d,%d,%.2f)", r*255, g*255, b*255, a or 1) end
-- TempoBars' own art as PNG tiles, from tools/tempobars/make_art.py --png
local art = {}
local function data(name)
  if not art[name] then
    local f = assert(io.popen("base64 -w0 '" .. assert(os.getenv("ART"), "set ART") .. "/" .. name .. ".png'")); art[name] = "url(data:image/png;base64," .. f:read("*a") .. ")"; f:close()
  end
  return art[name]
end
local function tinted(name, c, l, t, w, h, a, full)
  local d = data(name); local size = (full and full .. "px 100%" or "100% 100%")
  c = c or {1, 1, 1}
  io.write(string.format('<div style="left:%.2fpx;top:%.2fpx;width:%.2fpx;height:%.2fpx;opacity:%.2f;background:%s 0 0/%s,%s;background-blend-mode:multiply;-webkit-mask:%s 0 0/%s"></div>\n', l, t, w, h, a, d, size, css(c[1], c[2], c[3]), d, size))
end
local function nine(c, e, l, t, w, h, a)
  tinted("L", c, l, t+e, e, h-2*e, a); tinted("R", c, l+w-e, t+e, e, h-2*e, a); tinted("T", c, l+e, t, w-2*e, e, a); tinted("B", c, l+e, t+h-e, w-2*e, e, a)
  tinted("TL", c, l, t, e, e, a); tinted("TR", c, l+w-e, t, e, e, a); tinted("BL", c, l, t+h-e, e, e, a); tinted("BR", c, l+w-e, t+h-e, e, e, a)
end
-- Plain stand-ins for the game's own window art, which is not included.
local function backdrop(o, st, l, t, w, h, a)
  local b, edge, bg = o.bd, o.bd.edgeFile or "", o.bd.bgFile
  if edge:find("Art\\Border") then nine(o.bdb, b.edgeSize * o:GetEffectiveScale(), l, t, w, h, a) return end
  local c = o.bdc or {1, 1, 1, 1}
  local look = "background:" .. (not bg and "none" or bg:find("DialogBox") and "repeating-linear-gradient(38deg,rgba(255,255,255,.012) 0 3px,transparent 3px 7px),rgba(13,12,11,.93)" or css(c[1]*.12, c[2]*.12, c[3]*.13, c[4]*.9)) .. ";"
  if edge:find("DialogBox") then look = look .. "border:9px solid;border-image:linear-gradient(160deg,#8d8a86,#4d4a47 25%,#75726e 50%,#3b3937 75%,#6b6864) 1;box-shadow:inset 0 0 0 1px #000,0 0 0 2px #0a0908,0 6px 18px rgba(0,0,0,.6);"
  elseif edge:find("Tooltip") then local e = o.bdb or {.8, .8, .8}; look = look .. "border:2px solid " .. css(e[1], e[2], e[3]) .. ";border-radius:7px;box-shadow:inset 0 0 0 1px rgba(0,0,0,.7),0 0 0 1px rgba(0,0,0,.6);" end
  io.write('<div style="', st, look, '"></div>\n')
end
local function hue(s) local h = 7; for i = 1, #s do h = (h*31 + s:byte(i)) % 360 end return (h*67) % 360 end
io.write('<!DOCTYPE html><meta charset="utf-8"><style>*{box-sizing:border-box}body{margin:0;width:1280px;height:720px;position:relative;overflow:hidden;font-family:"DejaVu Sans","Liberation Sans",sans-serif;background:linear-gradient(#36424d,#28323a 55%,#2f3530)}div{position:absolute}.t{white-space:nowrap;overflow:visible;display:flex;align-items:center;text-shadow:1px 1px 1px #000;letter-spacing:-.2px}</style>')
io.write('<meta name="crop" content="', table.concat(crop, ","), '">')
if back == "map" then io.write([[<div style="left:139px;top:26px;width:1002px;height:668px;background:url(zone.svg)"></div>]]) end
if scene == "mapreadout" then io.write('<div style="left:1145px;top:20px;width:115px;height:115px;border-radius:50%;background:#4c6a48;border:3px solid #222"></div>') end
for _, o in ipairs(list) do
  local l, b, r, t = rect(o); local w, h = r-l, t-b
  local st = string.format("left:%.1fpx;top:%.1fpx;width:%.1fpx;height:%.1fpx;opacity:%.2f;", l, SH-t, w, h, shownAll(o))
  local T = SH - t
  if o.bd then backdrop(o, st, l, T, w, h, shownAll(o)) end
  if o.template == "UIPanelButtonTemplate" then
    io.write('<div style="', st, "border-radius:4px;border:1px solid #1a0a08;background:", o.lit and "linear-gradient(#d23a22,#8e1408 45%,#6d0d05 55%,#a5230f)" or "linear-gradient(#a02414,#6b0f07 45%,#4c0904 55%,#7a190c)", ';box-shadow:inset 0 0 0 1px ', o.lit and "#ffcf6a" or "#8a6a3c", '"></div>\n')
    if o.text_ then io.write('<div class="t" style="', st, 'justify-content:center;font-size:', (o.fs or 11) * o:GetEffectiveScale(), 'px;color:#ffd100">', o.text_, "</div>\n") end
  elseif type(o.normal) == "string" and (o.normal:find("MinimizeButton") or o.normal:find("OptionsButton")) then       -- stand-ins for the close and options icons
    local close = o.normal:find("MinimizeButton"); io.write('<div class="t" style="', st, 'justify-content:center;font:900 ', close and 11 or 15, 'px sans-serif;color:#ffd100;', close and 'background:#8c1010;border:1px solid #b88a3a;border-radius:3px;transform:scale(.68);' or '', '">', close and '&#10005;' or '&#9881;', '</div>\n')
  elseif o.template == "UIPanelCloseButton" then
    io.write('<div class="t" style="', st, 'padding:6px"><span style="width:100%;height:100%;border-radius:4px;background:linear-gradient(#b52a17,#5c0c05);box-shadow:0 0 0 1px #000,inset 0 0 0 1px #c49a4c;display:flex;align-items:center;justify-content:center;color:#ffd100;font:bold 13px sans-serif">&#10005;</span></div>\n')
  elseif o.template == "InputBoxTemplate" then
    io.write('<div style="', st, 'border-radius:6px;background:rgba(0,0,0,.65);box-shadow:0 0 0 1.5px #7d7568,inset 0 1px 3px #000"></div>\n')
  elseif o.template == "OptionsSliderTemplate" then
    local v = ((o.value or 0) - (o.min or 0)) / math.max((o.max or 1) - (o.min or 0), 1e-6)
    io.write('<div style="', st, 'border-radius:5px;height:9px;margin-top:4px;background:rgba(0,0,0,.6);box-shadow:0 0 0 1px #777"></div><div style="left:', l + v * (w - 12), 'px;top:', T, 'px;width:12px;height:17px;border-radius:3px;background:linear-gradient(#f2e2b0,#9a7a35);box-shadow:0 0 0 1px #000"></div>\n')
  elseif o.template == "InterfaceOptionsCheckButtonTemplate" then
    io.write('<div class="t" style="', st, 'padding:4px"><span style="width:100%;height:100%;border-radius:3px;background:rgba(0,0,0,.7);box-shadow:0 0 0 1px #8a8a8a;display:flex;align-items:center;justify-content:center;color:#ffd100;font:bold 16px sans-serif">', o.checked and "&#10003;" or "", "</span></div>\n")
  elseif o.normal and o.normal:find("Page") then
    io.write('<div class="t" style="', st, 'justify-content:center;border-radius:50%;background:radial-gradient(#6b4a1c,#2a1a08);box-shadow:0 0 0 1.5px #b8923f;color:#ffd100;font:bold 11px sans-serif">', o.normal:find("Prev") and "&#9664;" or "&#9654;", "</div>\n")
  end
  if o.kind == "Font" and o.text_ and o.text_ ~= "" then
    local j = o.just or (o.pts.LEFT or o.pts.TOPLEFT) and "LEFT" or (o.pts.RIGHT or o.pts.TOPRIGHT) and "RIGHT" or "CENTER"
    local txt = o.text_:gsub("|H.-|h(.-)|h", "%1"):gsub("&","&amp;"):gsub("<","&lt;"):gsub("|cff(%x%x%x%x%x%x)", '<span style="color:#%1;white-space:pre">'):gsub("|r", "</span>")
    if o.parent.pane then local _, pb, _, pt = rect(o.parent.pane); st = st .. string.format("clip-path:inset(0 0 calc(100%% - %.1fpx) 0);", pt - pb) end -- text that scrolls is cut off at the end of its pane
    io.write('<div class="t" style="', st, "font-size:", o.font[1]*o:GetEffectiveScale(), "px;", (o.pts.LEFT and o.pts.RIGHT or o.w > 0) and not o.top and "overflow:hidden;" or "", o.outlined and "font-family:'Liberation Sans Narrow','Arial Narrow','Liberation Sans',Arial,sans-serif;font-weight:bold;letter-spacing:0;-webkit-text-stroke:3px #000;paint-order:stroke fill;" or "", "color:", o.tc and css(unpack(o.tc)) or o.font[2], ";justify-content:", j == "LEFT" and "flex-start" or j == "RIGHT" and "flex-end" or "center", o.top and ";align-items:flex-start;height:auto;line-height:1.25" or "", '"><span style="white-space:', o.top and "pre-wrap" or "pre", '">', txt, "</span></div>\n")
  elseif o.kind == "EditBox" and o.text_ and o.text_ ~= "" then
    io.write('<div class="t" style="', st, 'font-size:10px;color:#fff;padding-left:6px">', o.text_, "</div>\n")
  elseif o.kind == "StatusBar" and o.value and o.color then
    local part = w * math.max(0, math.min(1, o.value/(o.max or 1)))
    if o.st and o.st:find("Art") then tinted("Fill", o.color, l, T, part, h, shownAll(o), w)
    else io.write('<div style="', st, "width:", part, "px;background:linear-gradient(rgba(255,255,255,.3),rgba(0,0,0,.25)),", css(unpack(o.color)), '"></div>\n') end
  elseif o.kind == "PlayerModel" then
    io.write('<div class="t" style="', st, 'justify-content:center;background:linear-gradient(#33404e,#4a4034 75%,#241f19);color:#d8d0c0;font:12px sans-serif">the game draws the creature here</div>\n')
  elseif o.kind == "DressUpModel" then
    io.write('<div class="t" style="', st, 'justify-content:center;align-items:flex-end;background:linear-gradient(#3c4a5c,#55483a 70%,#2b241c)"><svg viewBox="0 0 100 120" style="height:96%"><g fill="#8d8375" stroke="#1c1712" stroke-width="1.5"><circle cx="50" cy="17" r="10"/><path d="M30 34q20-9 40 0l9 28-8 4-7-17-2 24 5 41H55l-5-34-5 34H33l5-41-2-24-7 17-8-4z"/></g><text x="50" y="66" text-anchor="middle" font-size="7" fill="#fff" font-family="sans-serif">your character,</text><text x="50" y="74" text-anchor="middle" font-size="7" fill="#fff" font-family="sans-serif">wearing the set</text></svg></div>\n')
  elseif o.kind == "Cooldown" and o.cdv then
    local p = (now - o.cdv[1]) / o.cdv[2] * 360
    io.write('<div style="', st, string.format("background:conic-gradient(transparent %.0fdeg,rgba(0,0,0,.62) %.0fdeg)", p, p), '"></div>\n')
  elseif o.kind == "Texture" and o.tex and o.tex[1] then
    local a = o.tex[1]
    if type(a) == "number" then io.write('<div style="', st, "background:", css(unpack(o.tex)), '"></div>\n')
    elseif a:find("Art\\Gem") then tinted("Gem", o.vc, l, T, w, h, shownAll(o))
    elseif a:find("Spark") then io.write('<div style="', st, 'mix-blend-mode:screen;background:radial-gradient(ellipse 18% 46% at center,rgba(255,250,225,.95),rgba(255,230,160,.35) 55%,transparent)"></div>\n')
    elseif a:find("DialogBox%-Header") then io.write('<div style="left:', l + w*.22, 'px;top:', T, 'px;width:', w*.56, 'px;height:', h*.6, 'px;border-radius:3px;background:linear-gradient(#4b4038,#2a231e);box-shadow:0 0 0 3px #6f6c68,0 0 0 4px #0a0908,inset 0 0 6px #000"></div>\n')
    elseif a:find("QuestTitleHighlight") then io.write('<div style="', st, 'background:linear-gradient(90deg,transparent,rgba(90,140,220,.55) 12%,rgba(90,140,220,.55) 88%,transparent)"></div>\n')
    elseif a:find("Parchment") then local c = o.vc or {1,1,1}; io.write('<div style="', st, "background:radial-gradient(ellipse at 30% 20%,", css(c[1]*.95, c[2]*.80, c[3]*.58), ",", css(c[1]*.62, c[2]*.48, c[3]*.32), ')"></div>\n')
    elseif a:find("Quickslot2") then local z = w * 36 / 66; io.write('<div style="left:', l + (w - z) / 2 - 2, 'px;top:', T + (h - z) / 2 - 2, 'px;width:', z + 4, 'px;height:', z + 4, 'px;border-radius:5px;box-shadow:inset 0 0 0 2px #7a756b,inset 0 0 0 3px #1a1814,0 0 0 1px #000"></div>\n')
    elseif not o.vc and a:find("ActionButton%-Border") then io.write('<div style="', st, 'mix-blend-mode:screen;background:radial-gradient(circle,transparent 42%,rgba(255,205,80,.75) 50%,transparent 66%)"></div>\n')
    elseif a:find("UI%-ActionButton%-Border") then local v = o.vc or { 1, 1, 1 }; io.write('<div class="t" style="', st, 'box-sizing:border-box;border:15px solid transparent"><div style="width:100%;height:100%;box-shadow:0 0 0 2px rgb(', math.floor(v[1] * 255), ',', math.floor(v[2] * 255), ',', math.floor(v[3] * 255), '),0 0 6px 2px rgba(', math.floor(v[1] * 255), ',', math.floor(v[2] * 255), ',', math.floor(v[3] * 255), ',.7)"></div></div>\n')
    elseif a:find("CheckButtonHilight") then io.write('<div class="t" style="', st, 'box-shadow:inset 0 0 0 3px #8fd0ff,0 0 10px 3px #5fb0ff"></div>\n')
    elseif a:find("Tracking") then
      local n = a:match("(%w+)$"); local L = ({ FlightMaster={"&#9992;","#7ec8ff"}, Innkeeper={"&#8962;","#ffd27a"}, Mailbox={"&#9993;","#fff"}, Repair={"&#9874;","#ffb060"}, Banker={"$","#ffe14d"}, Auctioneer={"&#9878;","#c0ff8a"}, StableMaster={"&#9816;","#e0b0ff"}, Class={"&#9733;","#ff8a8a"}, Profession={"&#9881;","#9ff0e0"} })[n] or {"?","#fff"}
      io.write('<div class="t" style="', st, 'justify-content:center;border-radius:50%;background:#14100a;box-shadow:0 0 0 1.5px #b8923f;font:900 ', math.floor(w * .72), 'px sans-serif;color:', L[2], '">', L[1], '</div>\n')
    elseif a:find("ScrollDownButton") then io.write('<div class="t" style="', st, 'justify-content:center;font:900 13px sans-serif;color:#ffd100">&#9662;</div>\n')
    elseif a:find("UI%-CheckBox%-Check") then io.write('<div class="t" style="', st, 'justify-content:center;font:900 14px sans-serif;color:#ffd100">&#10003;</div>\n')
    elseif a:find("ReadyCheck") then io.write('<div class="t" style="', st, 'justify-content:center;font:900 18px sans-serif;color:#40ff40">&#10003;</div>\n')
    elseif a:find("QuestIcon") then io.write('<div class="t" style="', st, 'justify-content:center;font:900 19px serif;color:#ffd100;-webkit-text-stroke:3px #000;paint-order:stroke fill">', a:find("Available") and "!" or "?", '</div>\n')
    elseif a:find("RaidTargetingIcon_[2-8]") or scene:find("partypins") and a:find("RaidTargetingIcon_1") then
      local I = ({ {"&#9733;","#ffe640"}, {"&#9679;","#ff9a2e"}, {"&#9670;","#c060ff"}, {"&#9650;","#40e040"}, {"&#9790;","#b8d8ff"}, {"&#9632;","#40a0ff"}, {"&#10006;","#ff4040"}, {"&#9760;","#fff"} })[tonumber(a:match("_(%d)$"))]
      io.write('<div class="t" style="', st, 'justify-content:center;font-size:', math.floor(w), 'px;color:', I[2], ';-webkit-text-stroke:3px #000;paint-order:stroke fill">', I[1], '</div>\n')
    elseif a:find("RaidTargetingIcon_1") then io.write('<div class="t" style="', st, 'justify-content:center;font-size:17px;color:#fff04a;-webkit-text-stroke:2px #000;paint-order:stroke fill">&#9733;</div>\n')
    elseif a:find("TargetingFrame%-Skull") or a:find("Skull") then io.write('<div style="', st, '"><svg viewBox="0 0 20 20" width="100%" height="100%"><path d="M10 1C5 1 2 4.500 2 9c0 3 1.500 5 3.500 6v3h9v-3C16.500 14 18 12 18 9c0-4.500-3-8-8-8z" fill="', o.vc and css(unpack(o.vc)) or "#fff", '" stroke="#000" stroke-width="1.5"/><circle cx="7" cy="9.500" r="2.200"/><circle cx="13" cy="9.500" r="2.200"/></svg></div>\n')
    elseif a:find("Arrow") then io.write('<div style="', st, "transform:rotate(", -(o.rot or 0), 'rad)"><svg viewBox="0 0 28 28" width="100%" height="100%"><path d="M14 4 L20 22 L14 18 L8 22Z" fill="#ffd84a" stroke="#000" stroke-width="1.5"/></svg></div>\n')
    elseif a:find("Atlas") then io.write('<div style="', st, 'background:url(dungeon.svg) center/100% 100%"></div>\n')
    elseif a:find("WorldMap") then
      local i = tonumber(a:match("(%d+)$")) - 1; local cw = DungeonPinDB.width / 1002
      io.write('<div style="', st, string.format("background:url(dungeon.svg) %.1fpx %.1fpx/%.1fpx auto", -(i%4)*256*cw, -math.floor(i/4)*256*cw, 1024*cw), '"></div>\n')
    else local hh = hue(a); io.write('<div style="', st, o.desat and "filter:grayscale(1);" or "", string.format("background:radial-gradient(circle at 35%% 30%%,hsl(%d 80%% 75%%),hsl(%d 65%% 42%%) 45%%,hsl(%d 60%% 18%%))", hh, hh, (hh+40)%360), '"></div>\n') end
  end
end
