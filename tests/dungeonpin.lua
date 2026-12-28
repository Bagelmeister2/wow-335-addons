local root=...
dofile(root.."/tests/mock.lua")
local kind,name,file,level="none","World",nil,0
function IsInInstance() return kind~="none",kind end
function GetInstanceInfo() return name end; function GetMapInfo() return file end; function GetCurrentMapDungeonLevel() return level end
function DungeonUsesTerrainMap() return nil end
local facing,speed=0,0; function GetPlayerFacing() return facing end; function GetUnitSpeed() return speed end
local party=0; function GetNumPartyMembers() return party end; function GetNumRaidMembers() return 0 end; function UnitIsUnit() return false end
RAID_CLASS_COLORS={MAGE={r=1,g=1,b=1}}
local P={player={0,0},party1={.2,.2}}; function GetPlayerMapPosition(u) return unpack(P[u]) end
-- capture placement: SetPoint on textures
local placed=setmetatable({},{__mode="k"}); local any=getmetatable(UIParent).__index; local sp=any.SetPoint; any.SetPoint=function(s,...) sp(s,...); placed[s]={...} end
assert(loadfile(root.."/DungeonPin/DungeonPin.lua"))(); fire("ADDON_LOADED","DungeonPin"); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.2)
local W=DungeonPinWindow; ok(not W.shown,"hidden outdoors")
local function status() for t in pairs(placed) do if t.kind=="Font" and t.parent==W and t.text_ and t.text_~=name then return t.text_ end end end
local function find(f) for t in pairs(placed) do if t.kind=="Texture" and f(t) then return t end end end
local function isPin(t) return t.rot~=nil end
kind,name="party","Old Dungeon"; fire("PLAYER_ENTERING_WORLD"); tick(.2); ok(W.shown and status():find("0 yd"),"estimated mode opens")
local function near(a,b) return math.abs(a-b)<2 end
local function entr() return find(function(t) return t.w==8 end) end
local function offset() local p=placed[entr()]; local s=420/400; return (210-p[4])/s,(p[5]+140)/s*-1 end -- player relative to entrance
SlashCmdList.DUNGEONPIN("range 200")
MoveForwardStart(); speed=7; tick(5); speed=0; tick(.2); local x,y=offset(); ok(near(x,0) and near(y,35),"north 35 yd"); MoveForwardStop()
facing=math.pi/2; StrafeRightStart(); speed=7; tick(5); speed=0; tick(.2); StrafeRightStop(); x,y=offset(); ok(near(x,0) and near(y,70),"facing west, strafe right = north")
MoveBackwardStart(); speed=4.5; tick(4); speed=0; tick(.2); MoveBackwardStop(); x,y=offset(); ok(near(x,18) and near(y,70) ,"backpedal = east "..x..","..y)
TurnOrActionStart(); CameraOrSelectOrMoveStart(); speed=7; tick(18/7); speed=0; tick(.2); TurnOrActionStop(); CameraOrSelectOrMoveStop(); x,y=offset(); ok(near(x,0),"both mouse buttons = forward")
ok(status():find("7%d yd") or status():find("69 yd"),status())
SlashCmdList.DUNGEONPIN("reset"); tick(.2); ok(status():find("%f[%d]0 yd"),"reset")
name,file,level="New Dungeon","NewDungeon",1; P.player={.5,.25}; party=1; fire("PLAYER_ENTERING_WORLD"); tick(.3)
ok(status()=="50.0, 25.0","exact mode"); local pin=find(isPin); ok(math.abs(placed[pin][4]-210)<.01 and math.abs(placed[pin][5]+70)<.01,"pin placed")
ok(find(function(t) return t.tex=="Interface\\WorldMap\\NewDungeon\\NewDungeon1_12" end),"floor 1 tiles"); ok(find(function(t) return t.w==7 and t.shown end),"party dot")
level=2; tick(1.3); ok(find(function(t) return t.tex=="Interface\\WorldMap\\NewDungeon\\NewDungeon2_1" end),"follows floor change")
WorldMapFrame:Show(); file="Elsewhere"; tick(1.3); ok(status():find("Paused"),"pauses while browsing"); file="NewDungeon"; WorldMapFrame:Hide(); tick(1.3); ok(status()=="50.0, 25.0","resumes")
for _,c in ipairs{"","","help","auto","width 600","width 5","alpha 0.5","range 100"} do SlashCmdList.DUNGEONPIN(c); tick(.1) end
W.scripts.OnDragStop(W); kind="none"; fire("PLAYER_ENTERING_WORLD"); ok(not W.shown,"closes on leaving"); print("ALL PASS")
