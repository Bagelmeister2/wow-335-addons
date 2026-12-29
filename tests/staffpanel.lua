local root=...
root_=root; dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
for _,m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks"} do M[m]=function() end end
local focus; function M:SetFocus() focus=self end; function M:ClearFocus() if focus==self then focus=nil end end; function M:HasFocus() return focus==self end
function M:IsVisible() return vis(self) end; function M:GetText() return self.text_ end; function M:Insert(t) self:SetText((self.text_ or "")..t) end
function M:SetText(t) local c=self.text_~=t; self.text_=t; if c and self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
GameFontHighlightSmall={}; UISpecialFrames={}; tinsert=table.insert; function ChatEdit_InsertLink() end
sent={}; function SendChatMessage(t,c) sent[#sent+1]=t..":"..c end
local target,isPlayer; function UnitExists() return target~=nil end; function UnitIsPlayer() return isPlayer end; function UnitName(u) return u=="target" and target or "Me" end
assert(loadfile(root.."/StaffPanel/Commands.lua"))(); load_styled("StaffPanel")
fire("ADDON_LOADED","StaffPanel"); fire("PLAYER_LOGIN"); local W=StaffPanelWindow; local S=SlashCmdList.STAFFPANEL
ok(not W.shown,"starts closed"); S(""); ok(W.shown,"/staff opens it")
local function btn(text) for _,f in ipairs(frames) do if f.kind=="Button" and vis(f) and f.label and f.label.text_==text then return f end end end
local function click(text,m) local b=assert(btn(text),"no button "..text); b.scripts.OnClick(b,m or "LeftButton") end
local function rowsShown() local r={} for _,f in ipairs(frames) do if f.command and vis(f) then r[#r+1]=f end end return r end
local function row(name) for _,f in ipairs(rowsShown()) do if f.command[1]==name then return f end end end
local function clickrow(name) local r=assert(row(name),"no row "..name); r.scripts.OnClick(r) end
local function said(t) return chat[#chat]:find(t,1,true) end
local boxes={}; for _,f in ipairs(frames) do if f.kind=="EditBox" then boxes[#boxes+1]=f end end; local search,value=boxes[1],boxes[2]
local n,seen=0,{}; for _,s in ipairs(StaffPanelCommands) do for i=2,#s do n=n+1; seen[s[i][1]]=true end end; ok(n==665,"holds all 665 commands")
click("GM mode on"); ok(sent[1]==".gm on:SAY","button sends its command")
click("Go to target"); ok(#sent==1 and said("select a player"),"target button needs a player"); target,isPlayer="Wolf",false; click("Go to target"); ok(#sent==1,"an NPC is not enough"); target,isPlayer="Bob",true; click("Go to target"); ok(sent[2]==".appear Bob:SAY","target name filled in")
click("Items, bags and mail"); ok(#rowsShown()==12 and row("additem"),"category lists commands"); clickrow("additem"); click("Run"); ok(#sent==2 and said("fill in"),"missing values refused")
value:SetText(""); click("Target name"); hooked=ChatEdit_InsertLink; ChatEdit_InsertLink("|cffffffff|Hitem:6948:0:0|h[Hearthstone]|h|r"); ok(value.text_=="Bob 6948 ","target name and shift-clicked item ID inserted")
value.scripts.OnEnterPressed(value); ok(sent[3]==".additem Bob 6948:SAY","Enter runs the command")
click("Save button"); click("My buttons"); ok(btn("additem Bob 6948"),"saved as a button"); click("additem Bob 6948"); ok(#sent==4,"saved button works"); click("additem Bob 6948","RightButton"); ok(not btn("additem Bob 6948"),"right-click removes it")
click("GM mode and yourself"); clickrow("gm fly"); ok(btn("On") and btn("Off") and not btn("Run"),"on/off commands get two buttons"); click("Off"); ok(sent[5]==".gm fly off:SAY","off button")
S("character check bank"); ok(#rowsShown()==1,"/staff searches"); clickrow("character check bank"); ok(sent[6]==".character check bank:SAY","command without values runs at once")
search:SetText(".bring player"); ok(row("summon"),"search reads descriptions"); search:SetText("zzzz"); ok(#rowsShown()==0,"no matches"); 
S("guild delete"); clickrow("guild delete"); value:SetText('"Old Guild"'); click("Run"); ok(#sent==6 and said("Click again"),"permanent command asks first"); click("Run"); ok(sent[7]=='.guild delete "Old Guild":SAY',"second click runs it")
click("Run"); tick(5); click("Run"); ok(#sent==7,"confirmation expires"); value:SetText('"Other"'); click("Run"); ok(#sent==7,"changed command asks again")
S("server restart cancel"); clickrow("server restart cancel"); ok(sent[8]==".server restart cancel:SAY","cancelling a restart never asks"); S("server restart"); clickrow("server restart"); value:SetText("15m"); click("Run"); ok(#sent==8,"restart asks first")
S("pinfo"); clickrow("pinfo"); value:SetText(""); click("Run"); ok(sent[9]==".pinfo:SAY","optional values can be left out"); value:SetText(("x"):rep(260)); click("Run"); ok(#sent==9 and said("too long"),"overlong command refused")
click("Debugging"); local first=rowsShown()[1].command; W.scripts.OnMouseWheel(W,-1); ok(rowsShown()[1].command~=first,"wheel turns the page"); local pb=page_button("Prev"); pb.scripts.OnClick(pb); ok(rowsShown()[1].command==first,"page buttons")
click("Show up to: Admin"); ok(btn("Show up to: Player") and #rowsShown()==0,"level filter hides higher commands"); click("Account and login"); ok(row("account password") and not row("account create"),"player commands remain"); click("Show up to: Player"); click("Show up to: Mod"); click("Show up to: GM")
click("My buttons"); click("Save","RightButton"); S("reset"); ok(btn("Save"),"reset restores buttons"); S(""); ok(not W.shown and UISpecialFrames[1]=="StaffPanelWindow","closes, also with Escape"); print("ALL PASS")
