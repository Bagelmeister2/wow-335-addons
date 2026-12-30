-- A fuller stand-in client for the addons built on Window.lua. Loaded after mock.lua's own definitions.
root_=...; dofile(root_.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
for _,m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks","SetJustifyV","SetOwner","AddTexture"} do M[m]=function() end end
tip={}; function M:AddLine(t) assert(t); tip[#tip+1]=t end; function M:AddDoubleLine(a,b) tip[#tip+1]=a.." = "..b end; function M:SetHyperlink(l) tip[#tip+1]=l end
local focus; function M:SetFocus() focus=self end; function M:ClearFocus() if focus==self then focus=nil end end; function M:HasFocus() return focus==self end; function M:IsVisible() return vis(self) end
function M:GetText() return self.text_ end; function M:SetText(t) local c=self.text_~=t; self.text_=t; if c and self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
function M:Enable() self.off=nil end; function M:Disable() self.off=true end; function M:SetPoint(p,...) assert(type(p)=="string"); self.pt={p,...} end; function M:GetScale() return self.scale end
function M:SetMinMaxValues(a,b) assert(b>=a); self.min,self.max=a,b end; function M:SetTextColor(r,g,b) assert(r and g and b); self.tc={r,g,b} end
texts={}; do local c=M.CreateFontString; function M:CreateFontString(...) local f=c(self,...); texts[#texts+1]=f; return f end end
local make=CreateFrame; function CreateFrame(k,n,p,t) local f=make(k,n,p,t); f.template=t; return f end
GameFontHighlightSmall={}; UISpecialFrames={}; tinsert=table.insert; GameTooltip=CreateFrame("Frame","GameTooltip"); CreateFrame("Frame","ItemRefTooltip"); CreateFrame("Frame","GameMenuFrame"); function HideUIPanel() end
linked={}; chatopen=true; function ChatEdit_InsertLink(l) if chatopen then linked[#linked+1]=l; return true end end; function DressUpItemLink(l) linked[#linked+1]="dress:"..l end
shift,ctrl=false,false; function IsShiftKeyDown() return shift end; function IsControlKeyDown() return ctrl end
sent={}; function SendChatMessage(t,c) assert(#t<=255); sent[#sent+1]=t..":"..c end
bit={band=function(a,b) local r,v=0,1; while a>0 and b>0 do if a%2==1 and b%2==1 then r=r+v end a=math.floor(a/2); b=math.floor(b/2); v=v*2 end return r end}
RAID_CLASS_COLORS={MAGE={r=.41,g=.8,b=.94},PRIEST={r=1,g=1,b=1},WARRIOR={r=.78,g=.61,b=.43}}; CLASS_ICON_TCOORDS={MAGE={.25,.49,0,.25},WARRIOR={0,.25,0,.25}}; RANDOM_ROLL_RESULT="%s rolls %d (%d-%d)"
-- units: name -> table
units={player={name="Me",class="MAGE",race="Human",level=80,hp=100,hpm=100,mp=100,mpm=100,player=true,guid="0x1",on=true,near=true}}
local function U(u) return units[u] end
function UnitExists(u) return U(u)~=nil end; function UnitName(u) return U(u) and U(u).name end; function UnitClass(u) if U(u) then return U(u).class,U(u).class end end; function UnitRace(u) return U(u).race or "Human",U(u).race or "Human" end
function UnitLevel(u) return U(u).level end; function UnitIsPlayer(u) return U(u) and U(u).player end; function UnitGUID(u) return U(u) and U(u).guid end; function UnitHealth(u) return U(u).hp end; function UnitHealthMax(u) return U(u).hpm end
function UnitPower(u) return U(u).mp end; function UnitPowerMax(u) return U(u).mpm end; function UnitPowerType(u) return U(u).ptype or 0 end; function UnitIsConnected(u) return U(u).on end; function UnitIsDeadOrGhost(u) return U(u).dead end; UnitIsDead=UnitIsDeadOrGhost
function UnitInRange(u) return U(u).near end; function UnitIsVisible(u) return U(u).on and not U(u).unseen end; function UnitIsUnit(a,b) return U(a)==U(b) end; function UnitCanAttack(_,u) return U(u) and U(u).foe end; function UnitClassification(u) return U(u).kind or "normal" end
function UnitAffectingCombat() return false end; function UnitBuff(u,i) local b=U(u).buffs and U(u).buffs[i]; if b then return b[1],"","",0,nil,600,b[3] or now+600,"player",nil,nil,b[2] end end
function UnitIsFeignDeath() return false end; faction="Alliance"; function UnitFactionGroup() return faction end; function GetNumTalents() return 0 end; function GetGuildInfo(u) return U(u).guild,"Member" end
party,raid=0,0; function GetNumPartyMembers() return party end; function GetNumRaidMembers() return raid end; function IsRaidLeader() return true end; function IsRaidOfficer() return false end
clock=1800000000; function time() return clock+math.floor(now) end
function GetRealmName() return "Home" end; function GetNumSavedInstances() return 0 end; function RequestRaidInfo() end; function QueryQuestsCompleted() end; function GetNumQuestLogEntries() return 0 end; function GetNumQuestLeaderBoards() return 0 end; function GetItemIcon(i) return "icon"..i end; function IsInInstance() return false,"none" end; function GetInstanceInfo() return "x","none",1 end
items={}; function GetItemInfo(x) local id=type(x)=="number" and x or tonumber(tostring(x):match("item:(%d+)")); local i=items[id]; if i then return i.name,"|cffffffff|Hitem:"..id..":0|h["..i.name.."]|h|r",i.q or 4,i.level or 1,1,"","",i.stack or 1,i.place or "","tex" end end
worn={}; function GetInventoryItemLink(u,s) local w=u=="player" and worn or U(u).worn or {}; return w[s] and "|cffffffff|Hitem:"..w[s]..":0|h["..w[s].."]|h|r" end
-- helpers
-- creatures: like the real client, it only draws those in its cache and never asks for others. With creatureServer the server
-- answers mod-creature-pictures' message a moment later.
met={}; creatureServer=true; queries={}; local coming={}
do local link=M.SetHyperlink; function M:SetHyperlink(l) local id=l:match("^unit:0xF130(%x%x%x%x%x%x)"); if id then id=tonumber(id,16); if coming[id] and now>=coming[id] then met[id]=true end; self.lines=met[id] and 1 or 0 else return link(self,l) end end end
function M:NumLines() return self.lines or 0 end; function M:ClearModel() self.made=nil end; function M:SetCreature(i) if met[i] then self.made=i end end; function M:SetRotation() end
function SendAddonMessage(prefix,text,channel,to) if prefix=="CPIC" then assert(#prefix+1+#text<=254 and channel=="WHISPER" and to==UnitName("player")); queries[#queries+1]=text; if creatureServer then for id in text:gmatch("%d+") do coming[tonumber(id)]=now+.2 end end end end
function btn(t) for _,f in ipairs(frames) do if f.kind=="Button" and vis(f) and ((f.label and f.label.text_==t) or (not f.entry and not f.label and f.text_==t)) then return f end end end
function click(t,m) local b=type(t)=="table" and t or assert(btn(t),"no button "..tostring(t)); assert(not b.off,"disabled"); b.scripts.OnClick(b,m or "LeftButton") end
function row(t) for _,f in ipairs(frames) do if f.entry and vis(f) and f.name and type(f.name)=="table" and f.name.text_ and (flat(f.name.text_):find(t,1,true) or f.text and f.text.text_ and flat(f.text.text_):find(t,1,true)) then return f end end end
function rows() local r={}; for _,f in ipairs(frames) do if f.entry and vis(f) then r[#r+1]=f end end return r end
function box(n) return assert(rawget(_G,n),"no box "..n) end
function type_(b,t) b:SetText(t); tick(.3) end
function enter(b) b.scripts.OnEnterPressed(b) end
function said(t) return (chat[#chat] or ""):find(t,1,true) end
function hover(r) tip={}; r.scripts.OnEnter(r); return table.concat(tip," | ") end
function boot(n) local shared={}; for l in io.lines(root_.."/"..n.."/"..n..".toc") do if l:match("%.lua$") then assert(loadfile(root_.."/"..n.."/"..l))(n,shared) end end; fire("ADDON_LOADED",n); fire("PLAYER_LOGIN"); return shared end
function flat(s) return (tostring(s):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")) end
function text(t) for _,f in ipairs(texts) do if f.text_ and vis(f) and flat(f.text_):find(t,1,true) then return flat(f.text_) end end end
