-- Minimal simulated 3.3.5a client shared by the tests.
-- mock client -------------------------------------------------
now=1000; frames={}; chat={}; sounds={}; opened=nil
function GetTime() return now end
local M={}; 
local function obj(kind,parent,name) local o=setmetatable({kind=kind,parent=parent,name=name,shown=true,scripts={},events={},w=200,h=100,level=1,scale=1},{__index=M}); if name then _G[name]=o end; return o end
for _,m in ipairs{"SetPoint","ClearAllPoints","SetAllPoints","SetTexCoord","SetJustifyH","SetMovable","SetClampedToScreen","SetUserPlaced","SetFrameStrata","EnableMouse","RegisterForDrag","StartMoving","StopMovingOrSizing","SetStatusBarTexture","SetStatusBarColor","SetTextColor"} do M[m]=function(s) end end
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
-- A drop-down list takes the entry after the current one, as the buttons did before there were lists. Tests of the lists set openMenus.
function MouseIsOver() return rawget(_G,"mouseOver")~=false end; function M:IsVisible() local f=self; while f do if not f.shown then return false end f=f.parent end return true end
do local show=M.Show; function M:Show() show(self); if self.choices and self.owner and not rawget(_G,"openMenus") then local at=0; for i,c in ipairs(self.choices) do if c[3] then at=i end end; local r=self.rows[at%#self.choices+1]; r.scripts.OnClick(r,"LeftButton") end end end
function M:Hide() if self.shown then self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end end
function M:IsShown() return self.shown end
function M:SetScript(k,f) self.scripts[k]=f end; M.HookScript=M.SetScript
function M:RegisterEvent(e) self.events[e]=true end; function M:UnregisterAllEvents() self.events={} end
function M:CreateTexture() return obj("Texture",self) end; function M:CreateFontString() return obj("Font",self) end
function CreateFrame(k,n,p) local f=obj(k,p,n); frames[#frames+1]=f; return f end
for _,m in ipairs{"SetBackdrop","SetBackdropColor","SetBackdropBorderColor","SetBlendMode","SetVertexColor","SetValueStep","LockHighlight","UnlockHighlight","SetHighlightTexture","SetNormalTexture","SetPushedTexture"} do M[m]=function() end end
do local create=CreateFrame; function CreateFrame(k,n,p,t) local f=create(k,n,p); if t=="OptionsSliderTemplate" or t=="InterfaceOptionsCheckButtonTemplate" then for _,s in ipairs{"Text","Low","High"} do _G[n..s]=f:CreateFontString() end end return f end end
function M:GetScript(k) return self.scripts[k] end; function M:SetChecked(v) self.checked=v and 1 or nil end; function M:GetChecked() return self.checked end
options={}; function InterfaceOptions_AddCategory(p) assert(p.name); options[#options+1]=p end; function InterfaceOptionsFrame_OpenToCategory(p) optionsOpened=p; for _,o in ipairs(options) do if o.refresh then o.refresh() end end p:Show() end
STANDARD_TEXT_FONT="Fonts\\FRIZQT__.TTF"; netms=0; function GetNetStats() return 0,0,netms end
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
gcd={0,0}
function GetSpellCooldown(i) local c=cds[book[i][1]]; local a,b=0,0; if c and c[1]+c[2]>now then a,b=c[1],c[2] end
  if gcd[1]+gcd[2]>now and gcd[1]+gcd[2]>a+b then a,b=gcd[1],gcd[2] end return a,b,1 end
function GetRuneCooldown(i) local r=runes[i]; if r then return r[1],r[2],false end return 0,10,true end
function GetInventoryItemLink(_,s) if s==13 then return "|cff|Hitem:555:0|h[Trinket]|h|r" end end
function GetInventoryItemCooldown(_,s) if s==13 and rawget(_G,"trinket") then return trinket[1],trinket[2],1 end return 0,0,1 end
function GetInventoryItemTexture() return "ttex" end
function GetItemInfo(x) if x==777 or x=="Potion" then return "Potion","|Hitem:777|h",1,1,1,"","",1,"","ptex" elseif type(x)=="string" and x:find("555") then return "Trinket",x,1,1,1,"","",1,"","ttex" end end
function GetItemCooldown() return 0,0,1 end; function GetSpellInfo(i) return i==1953 and "Blink" or nil end
function PlaySound(s) sounds[#sounds+1]=s end; function PlaySoundFile(s) sounds[#sounds+1]=s end; function GetCursorInfo() local c=rawget(_G,"cur"); if c then return unpack(c) end end; function ClearCursor() cur=nil end
cast,chan={}, {}; function UnitCastingInfo(u) if cast[u] then return unpack(cast[u],1,9) end end; function UnitChannelInfo(u) if chan[u] then return unpack(chan[u],1,8) end end
zone,pos=5,{0.4523,0.601}; shownZone=0
function SetMapToCurrentZone() shownZone=zone end; function GetCurrentMapZone() return shownZone end; function GetCurrentMapContinent() return 1 end; function GetCurrentMapDungeonLevel() return 0 end
function GetPlayerMapPosition() return pos[1],pos[2] end; function GetCursorPosition() return 350,450 end
function GetRealZoneText() return "Dalaran" end; function ChatFrame_OpenChat(t) opened=t end
function M:GetParent() return self.parent end; function M:GetName() return self.name end; function M:SetFont(f,s,o) self.fontset={f,s,o}; return 1 end
function M:SetRotation(r) self.rot=r end; function M:GetStringWidth() return 80 end
function hooksecurefunc(n,f,g) if g then local t,k,o=n,f,n[f]; assert(o,k); t[k]=function(...) o(...); g(...) end return end; local o=_G[n]; assert(type(o)=="function",n); _G[n]=function(...) o(...); f(...) end end
for _,n in ipairs{"MoveForward","MoveBackward","StrafeLeft","StrafeRight","TurnLeft","TurnRight","MoveAndSteer","CameraOrSelectOrMove","TurnOrAction"} do _G[n.."Start"]=function() end; _G[n.."Stop"]=function() end end
function ToggleAutoRun() end
asked={}; function SendAddonMessage(p,m,c,t) asked[#asked+1]=p..":"..m..":"..c..":"..t end
function UnitName(u) return u=="player" and "Me" or u end
setmetatable(_G,{__index=function(_,k) if k:match("DB$") then return nil end error("unknown global "..k,2) end})
function fire(e,...) for i=1,#frames do local f=frames[i]; if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f,e,...) end end end
function vis(f) while f do if not f.shown then return false end f=f.parent end return true end
function tick(t) local e=now+t; while now<e-1e-9 do now=now+0.02; for i=1,#frames do local f=frames[i]; if f.scripts.OnUpdate and vis(f) then f.scripts.OnUpdate(f,0.02) end end end end
local n=0; function ok(c,m) n=n+1; if not c then error("FAIL: "..m,2) end print("ok "..n.." "..m) end

CreateFrame("Frame","InterfaceOptionsFrame")

-- Loads an addon that uses the shared window style, the way the game does: one table for all its files.
function load_styled(name) local shared={}; for _,f in ipairs{"Style","Ticks","Areas",name} do local c=loadfile(root_.."/"..name.."/"..f..".lua"); assert(c or f~=name,name); if c then c(name,shared) end end end
function page_button(way) for _,f in ipairs(frames) do if f.way==way and vis(f) then return f end end end
function GetNumGlyphSockets() return 6 end; glyphs={}; function GetGlyphSocketInfo(i) return 1,1,glyphs[i] end
function UnitIsPlayer() return false end
