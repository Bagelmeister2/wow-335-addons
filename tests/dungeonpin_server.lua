local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
local kind,name,file="party","Sample Cavern",nil
function IsInInstance() return kind~="none",kind end; function GetInstanceInfo() return name end; function GetRealZoneText() return name end
function GetMapInfo() return file end; function DungeonUsesTerrainMap() end; function GetNumPartyMembers() return 0 end; function GetNumRaidMembers() return 0 end
RAID_CLASS_COLORS={MAGE={r=.4,g=.8,b=.9}}
local facing,speed=0,0; function GetPlayerFacing() return facing end; function GetUnitSpeed() return speed end; function GetPlayerMapPosition() return 0,0 end
local placed={}; local sp=M.SetPoint; M.SetPoint=function(s,...) sp(s,...); placed[s]={...} end
function M:SetTexture(a) self.tex=a; return 1 end
assert(loadfile(root.."/DungeonPin/DungeonPin.lua"))(); fire("ADDON_LOADED","DungeonPin"); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.2)
local W=DungeonPinWindow; local C=SlashCmdList.DUNGEONPIN
local function msg(m,who) fire("CHAT_MSG_ADDON","DPIN",m,"WHISPER",who or "Me") end
local function has(txt) for t in pairs(placed) do if t.kind=="Font" and t.parent==W and t.text_ and t.text_:find(txt,1,true) then return true end end end
local function all(f) local r={} for t in pairs(placed) do if t.kind=="Texture" and t.shown and f(t) then r[#r+1]=t end end return r end
local S=420/160; local function rel(t) return (placed[t][4]-210)/S,(placed[t][5]+140)/S end
local function entrance() return all(function(t) return t.w==8 end)[1] end
local function crumbs() return #all(function(t) return t.w==4*S end) end
local function near(a,b) return math.abs(a-b)<.1 end
ok(asked[1]=="DPIN:HELLO:WHISPER:Me","asks the server on entry"); msg("HELLO"); tick(.2); ok(has("Estimated: 0 yd"),"own echo ignored without the module")
speed=7; tick(2); speed=0; tick(.2); ok(has("Estimated: 14 yd"),"estimates until the server answers"); tick(31); ok(#asked==2,"asks again while silent")
msg("P;36;-100.0;50.0;20.0"); tick(.2); ok(has("Exact: 0 yd"),"switches to server position"); ok(crumbs()==1,"estimated trail dropped")
speed=7; tick(.5); ok(has("Exact: 0 yd"),"movement guess unused while live"); speed=0
msg("P;36;-70.0;50.0;20.0"); tick(.2); local x,y=rel(entrance()); ok(near(x,0) and near(y,-30),"server +x is north"); msg("P;36;-70.0;10.0;20.0"); tick(.2); x,y=rel(entrance()); ok(near(x,-40) and near(y,-30),"server -y is east"); ok(has("Exact: 50 yd"),"distance")
msg("P;36;0;0;0","Stranger"); fire("CHAT_MSG_ADDON","OTHER","P;36;0;0;0","WHISPER","Me"); msg("P;36;bad;0;0"); tick(.2); ok(has("Exact: 50 yd"),"other senders, prefixes and bad data ignored")
msg("G;Ana,-60.0,10.0,20.0;Bo,-70.0,-10.0,20.0"); tick(.2); local d=all(function(t) return t.w==7 end); ok(#d==2,"group members drawn"); local sum=0; for _,t in ipairs(d) do local a,b=rel(t); sum=sum+a+b end; ok(near(sum,30),"group members placed"); msg("P;36;-70.0;10.0;20.0"); tick(1.5); msg("P;36;-70.0;10.0;20.0"); tick(2); ok(#all(function(t) return t.w==7 end)==0,"absent members removed")
msg("P;36;-70.0;10.0;20.0"); tick(.2); local n=crumbs(); msg("P;36;-70.0;10.0;50.0"); tick(.2); ok(n==3 and crumbs()==1,"floors kept apart")
tick(3.2); ok(has("Estimated: 50 yd"),"falls back when data stops"); facing=0; speed=7; tick(1); speed=0; tick(.2); ok(has("Estimated: 5") ,"keeps estimating from the last position")
fire("PLAYER_ENTERING_WORLD"); tick(.2); ok(has("Estimated: 0 yd") and crumbs()==1,"re-entry starts clean"); msg("P;36;-70.0;10.0;20.0"); tick(.2); ok(crumbs()>=3,"saved trail returns")
fire("PLAYER_ENTERING_WORLD"); msg("P;99;0.0;0.0;0.0"); tick(.2); ok(crumbs()==1,"other instances have their own trail")
C("reset"); tick(.2); ok(crumbs()==1 and has("Exact: 0 yd"),"reset clears the saved trail")
AtlasMaps={Cav={ZoneName={"Sample Cavern"}}}; fire("PLAYER_ENTERING_WORLD"); msg("P;36;0.0;0.0;0.0"); tick(.2); ok(has("Right-click your spot"),"Atlas map needs lining up once")
local cur; function GetCursorPosition() return 100+cur[1]*420,700-cur[2]*420 end; local function click(u,v) cur={u,v}; W.scripts.OnMouseUp(W,"RightButton"); tick(.1) end
local function pin(u,v) local t=all(function(t) return t.rot end)[1]; return t and near(placed[t][4]/4.2,u*100) and near(placed[t][5]/-4.2,v*100) end
click(.5,.5); msg("P;36;50.0;0.0;0.0"); click(.5,.3); msg("P;36;0.0;-50.0;0.0"); tick(.2); ok(pin(.7,.5) and has("Exact position"),"exact pin on an Atlas map")
fire("PLAYER_ENTERING_WORLD"); msg("P;36;25.0;-25.0;0.0"); tick(.2); ok(pin(.6,.4),"placement holds wherever you come in")
kind="none"; fire("PLAYER_ENTERING_WORLD"); ok(asked[#asked]=="DPIN:BYE:WHISPER:Me","unsubscribes on leaving"); print("ALL PASS")
