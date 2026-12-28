local root=...
-- mock client -------------------------------------------------
local now=1000; local frames={}; chat={}; sounds={}; opened=nil
function GetTime() return now end
local M={}; 
local function obj(kind,parent,name) local o=setmetatable({kind=kind,parent=parent,name=name,shown=true,scripts={},events={},w=200,h=100,level=1,scale=1},{__index=M}); if name then _G[name]=o end; return o end
for _,m in ipairs{"SetPoint","ClearAllPoints","SetAllPoints","SetTexCoord","SetJustifyH","SetMovable","SetClampedToScreen","SetFrameStrata","EnableMouse","RegisterForDrag","StartMoving","StopMovingOrSizing","SetStatusBarTexture","SetStatusBarColor","SetTextColor"} do M[m]=function(s) end end
function M:SetStatusBarColor(r,g,b) assert(r and g and b); self.color={r,g,b} end
function M:SetPoint(p,a) assert(type(p)=="string"); if type(a)=="table" then assert(a~=self) end end
function M:SetWidth(v) assert(type(v)=="number") self.w=v end; function M:SetHeight(v) assert(type(v)=="number") self.h=v end
function M:GetWidth() return self.w end; function M:GetHeight() return self.h end
function M:SetScale(v) self.scale=v end; function M:GetEffectiveScale() return self.scale end
function M:GetCenter() return 500,400 end; function M:GetLeft() return 100 end; function M:GetTop() return 700 end
function M:SetFrameLevel(v) assert(v) self.level=v end; function M:GetFrameLevel() return self.level end
function M:SetText(t) self.text_=t end; function M:SetTexture(...) self.tex=... end
function M:SetDesaturated(v) self.desat=v end; function M:SetAlpha(a) assert(a>=0 and a<=1) self.alpha=a end
function M:SetMinMaxValues(a,b) self.max=b end; function M:SetValue(v) self.value=v end
function M:SetCooldown(a,b) self.cdv={a,b} end
function M:Show() if not self.shown then self.shown=true; if self.scripts.OnShow then self.scripts.OnShow(self) end end end
function M:Hide() if self.shown then self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function M:IsShown() return self.shown end
function M:SetScript(k,f) self.scripts[k]=f end; M.HookScript=M.SetScript
function M:RegisterEvent(e) self.events[e]=true end; function M:UnregisterAllEvents() self.events={} end
function M:CreateTexture() return obj("Texture",self) end; function M:CreateFontString() return obj("Font",self) end
function CreateFrame(k,n,p) local f=obj(k,p,n); frames[#frames+1]=f; return f end
for _,n in ipairs{"UIParent","Minimap","WorldMapFrame","WorldMapDetailFrame","WorldMapPOIFrame","CastingBarFrame"} do CreateFrame("Frame",n) end
WorldMapFrame.shown=false; WorldMapDetailFrame.w=1000; WorldMapDetailFrame.h=500
DEFAULT_CHAT_FRAME={AddMessage=function(_,m) chat[#chat+1]=m end}
SlashCmdList={}; FAILED="Failed"; INTERRUPTED="Interrupted"; BOOKTYPE_SPELL="spell"
function wipe(t) for k in pairs(t) do t[k]=nil end return t end
class="MAGE"; function UnitClass() return class,class end
book={{"Fireball",0},{"Fireball",0},{"Blink",0},{"Evocation",0},{"Armor",0,true}}
cds={}; runes={}
function GetNumSpellTabs() return 1 end; function GetSpellTabInfo() return "x","t",0,#book end
function GetSpellName(i) return book[i][1],"Rank" end; function IsPassiveSpell(i) return book[i][3] end; function GetSpellTexture(i) return "tex"..i end
local gcd={0,0}
function GetSpellCooldown(i) local c=cds[book[i][1]]; local a,b=0,0; if c and c[1]+c[2]>now then a,b=c[1],c[2] end
  if gcd[1]+gcd[2]>now and gcd[1]+gcd[2]>a+b then a,b=gcd[1],gcd[2] end return a,b,1 end
function GetRuneCooldown(i) local r=runes[i]; if r then return r[1],r[2],false end return 0,10,true end
function GetInventoryItemLink(_,s) if s==13 then return "|cff|Hitem:555:0|h[Trinket]|h|r" end end
function GetInventoryItemCooldown(_,s) if s==13 and rawget(_G,"trinket") then return trinket[1],trinket[2],1 end return 0,0,1 end
function GetInventoryItemTexture() return "ttex" end
function GetItemInfo(x) if x==777 or x=="Potion" then return "Potion","|Hitem:777|h",1,1,1,"","",1,"","ptex" elseif type(x)=="string" and x:find("555") then return "Trinket",x,1,1,1,"","",1,"","ttex" end end
function GetItemCooldown() return 0,0,1 end; function GetSpellInfo(i) return i==1953 and "Blink" or nil end
function PlaySound(s) sounds[#sounds+1]=s end; function GetCursorInfo() local c=rawget(_G,"cur"); if c then return unpack(c) end end; function ClearCursor() cur=nil end
cast,chan={}, {}; function UnitCastingInfo(u) if cast[u] then return unpack(cast[u],1,9) end end; function UnitChannelInfo(u) if chan[u] then return unpack(chan[u],1,8) end end
zone,pos=5,{0.4523,0.601}; shownZone=0
function SetMapToCurrentZone() shownZone=zone end; function GetCurrentMapZone() return shownZone end; function GetCurrentMapContinent() return 1 end; function GetCurrentMapDungeonLevel() return 0 end
function GetPlayerMapPosition() return pos[1],pos[2] end; function GetCursorPosition() return 350,450 end
function GetRealZoneText() return "Dalaran" end; function ChatFrame_OpenChat(t) opened=t end
local G=setmetatable({},{__index=function(_,k) end})
setmetatable(_G,{__index=function(_,k) if k:match("DB$") then return nil end error("unknown global "..k,2) end})
local function fire(e,...) for i=1,#frames do local f=frames[i]; if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f,e,...) end end end
local function vis(f) while f do if not f.shown then return false end f=f.parent end return true end
local function tick(t) local e=now+t; while now<e-1e-9 do now=now+0.02; for i=1,#frames do local f=frames[i]; if f.scripts.OnUpdate and vis(f) then f.scripts.OnUpdate(f,0.02) end end end end
local n=0; local function ok(c,m) n=n+1; if not c then error("FAIL: "..m,2) end print("ok "..n.." "..m) end
for _,a in ipairs{"TempoBars","MapReadout","ReadyWatch"} do assert(loadfile(root.."/"..a.."/"..a..".lua"))(a,{}); fire("ADDON_LOADED",a) end
class=os.getenv("CLASS") or "MAGE"
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(0.2)
local function bar(label) for _,f in ipairs(frames) do if f.kind=="StatusBar" and f.label and f.label.text_==label and vis(f) then return f end end end
local function nicons() local c=0 for i=1,30 do local f=rawget(_G,"ReadyWatchIcon"..i); if f and f.shown then c=c+1 end end return c end
if class=="DEATHKNIGHT" then
  runes[1]={now,10}; cds.Fireball={now,10}; cds.Blink={now,35}; fire("SPELL_UPDATE_COOLDOWN"); tick(0.2)
  ok(not bar("Fireball"),"rune recharge not shown"); ok(bar("Blink"),"real DK cooldown shown"); ok(nicons()==1,"ReadyWatch ignores rune recharge"); return end
-- cast
fire("UNIT_SPELLCAST_SENT","player","Fireball"); tick(0.1)
local s=now*1000; cast.player={"Fireball","","Fireball","i",s,s+3000,nil,7,false}; gcd={now,1.5}
fire("UNIT_SPELLCAST_START","player","Fireball","",7); fire("SPELL_UPDATE_COOLDOWN"); tick(1)
local b=bar("Fireball"); ok(b and math.abs(b.value-1)<0.03,"cast bar progress"); ok(b.zoneText.text_=="100 ms" or b.zoneText.text_=="99 ms","latency "..b.zoneText.text_)
ok(math.abs(b.zone.w-b.w*0.1/3)<0.1,"latency zone width")
fire("UNIT_SPELLCAST_FAILED","player","Blink","",8); ok(b.mode=="cast","unrelated failure ignored")
cast.player[5]=s+500; cast.player[6]=s+3500; fire("UNIT_SPELLCAST_DELAYED","player"); tick(0.1); ok(b.time.text_:find("+0.5",1,true),"pushback shown")
fire("UNIT_SPELLCAST_INTERRUPTED","player","Fireball","",7); cast.player=nil; ok(b.label.text_=="Interrupted","interrupt"); tick(1); ok(not b.shown,"bar fades out")
chan.player={"Evocation","","Evocation","i",now*1000,now*1000+8000,nil,false}; fire("UNIT_SPELLCAST_CHANNEL_START","player"); tick(2); b=bar("Evocation"); ok(math.abs(b.value-6)<0.05,"channel drains"); chan.player=nil; fire("UNIT_SPELLCAST_CHANNEL_STOP","player"); tick(1)
cast.target={"Heal","","Heal","i",now*1000,now*1000+2000,nil,9,true}; fire("PLAYER_TARGET_CHANGED"); tick(.1); ok(bar("Heal").color[1]==0.55,"uninterruptible target cast"); cast.target=nil; fire("PLAYER_TARGET_CHANGED"); ok(not bar("Heal"),"target cleared")
-- cooldowns
ok(nicons()==0,"no icons for GCD"); cds.Blink={now,15}; fire("SPELL_UPDATE_COOLDOWN"); tick(.2); ok(bar("Blink"),"cooldown bar"); ok(nicons()==1 and #sounds==0,"auto icon, no alert yet")
tick(13.8); gcd={now,1.5}; fire("SPELL_UPDATE_COOLDOWN"); tick(.3); ok(#sounds==0,"GCD masking does not alert early"); tick(1.2); ok(#sounds==1,"one ready alert"); tick(3); ok(#sounds==1 and nicons()==0,"no repeat")
trinket={now,45}; fire("BAG_UPDATE_COOLDOWN"); tick(.2); ok(bar("Trinket") and nicons()==1,"trinket"); trinket=nil; fire("BAG_UPDATE_COOLDOWN"); tick(3)
cds.Blink={now,24}; cds.Evocation={now,24}; fire("SPELL_UPDATE_COOLDOWN"); tick(.2); ok((bar("Blink") and 1 or 0)+(bar("Evocation") and 1 or 0)==1,"shared cooldown merged"); 
local R=SlashCmdList.READYWATCH
R("pin blink"); R("pin |Hitem:777:0|h[Potion]|h"); R("pin |Hspell:1953|h[Blink]|h"); R("pin nonsense"); ok(#ReadyWatchDB.pins==2,"pins"); tick(.2); ok(ReadyWatchIcon1.texture.desat==true and ReadyWatchIcon2.texture.desat==false and nicons()==3,"pinned order/state")
cur={"spell",4,"spell"}; for _,f in ipairs(frames) do if f.scripts.OnReceiveDrag then f.scripts.OnReceiveDrag(f) end end; ok(#ReadyWatchDB.pins==3,"drag pin"); R("unpin 1"); R("unpin Potion"); ok(#ReadyWatchDB.pins==1,"unpin")
for _,c in ipairs{"","unlock","lock","list","auto","auto","alert","alert","sound","sound","test","size 40","size 999","row 4","min 5"} do R(c); tick(.2) end
for _,c in ipairs{"","unlock","lock","test","target","target","gcd","gcd","cooldowns","cooldowns","blizzard","blizzard","width 300","width x","scale 1.2","min 5","max 3","reset"} do SlashCmdList.TEMPOBARS(c); tick(.2) end
for _,f in ipairs(frames) do if f.scripts.OnDragStop then f.scripts.OnDragStop(f) end end; ok(TempoBarsDB.positions.player[1]=="CENTER","drag saves position")
-- map
local C=SlashCmdList.MAPREADOUT
ok(MapReadoutMinimap.text.text_=="45.2, 60.1","minimap coords"); WorldMapFrame:Show(); tick(.2); ok(MapReadoutOverlay.cursor.text_:find("25.0, 50.0",1,true),"cursor coords")
shownZone=9; pos={.9,.9}; tick(.2); ok(MapReadoutMinimap.text.text_=="45.2, 60.1","held while browsing"); C("share"); ok(opened=="Dalaran 45.2, 60.1","share uses own zone"); fire("ZONE_CHANGED"); ok(shownZone==9,"browsed map untouched")
WorldMapFrame:Hide(); ok(shownZone==zone,"resync on close"); pos={0,0}; tick(.2); ok(MapReadoutMinimap.text.text_=="--, --","instance shows dashes"); C("share"); C("decimals 2"); C("decimals 7"); C("minimap"); C("worldmap"); C("")
print("ALL PASS")
