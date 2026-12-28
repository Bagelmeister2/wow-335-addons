local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
local zoneText,name,file="The Sample Pens","Coil: Sample Pens",nil
function IsInInstance() return true,"party" end; function GetInstanceInfo() return name end; function GetRealZoneText() return zoneText end
function GetMapInfo() return file end; function DungeonUsesTerrainMap() end; function GetNumPartyMembers() return 0 end; function GetNumRaidMembers() return 0 end
local facing,speed=0,0; function GetPlayerFacing() return facing end; function GetUnitSpeed() return speed end
local P={0,0}; function GetPlayerMapPosition() return P[1],P[2] end
local missing={}; function M:SetTexture(a) self.tex=a; if type(a)=="string" and missing[a:match("([^\\]+)$")] then return nil end return 1 end
local placed={}; local sp=M.SetPoint; M.SetPoint=function(s,...) sp(s,...); placed[s]={...} end
if os.getenv("ATLAS")~="0" then AtlasMaps={ PensA={ZoneName={"Coil Cave: The Sample Pens"}}, PensEnt={ZoneName={"The Sample Pens (Entrance)"}}, SpireLow={ZoneName={"Mountain: Sample Spire (Lower)"}}, SpireUp={ZoneName={"Mountain: Sample Spire (Upper)"}},
 Strat={ZoneName={"Sampleholme"}}, Cull={ZoneName={"Caves: The Culling of Sampleholme"}}, Abbey1={ZoneName={"Sample Abbey: Armory"}}, Abbey2={ZoneName={"Sample Abbey: Library"}}, Temple={ZoneName={"Dark Sample [A] (Start)"}} } end
assert(loadfile(root.."/DungeonPin/DungeonPin.lua"))(); fire("ADDON_LOADED","DungeonPin"); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.2)
local W=DungeonPinWindow; local C=SlashCmdList.DUNGEONPIN
local function tex(f) for t in pairs(placed) do if t.kind=="Texture" and f(t) then return t end end end
local function has(txt) for t in pairs(placed) do if t.kind=="Font" and t.parent==W and t.text_ and t.text_:find(txt,1,true) then return true end end end
if os.getenv("ATLAS")=="0" then ok(has("Estimated: 0 yd"),"trail is used without Atlas"); C("map next"); ok(chat[#chat]:find("not installed"),"says Atlas is missing"); print("ALL PASS") return end
local image; for _,f in ipairs(frames) do end
local function shownMap() local r; for _,k in ipairs{"PensA","PensEnt","SpireLow","SpireUp","Strat","Cull","Abbey1","Abbey2","Temple"} do local t=tex; end return r end
-- the Atlas image is anchored with SetAllPoints, so find it through SetTexture
local last; local st=M.SetTexture; M.SetTexture=function(s,a) if type(a)=="string" and a:find("Atlas") then last=a:match("([^\\]+)$"); image=s end return st(s,a) end
local function enter(n,z) name,zoneText,last=n,z,nil; fire("PLAYER_ENTERING_WORLD"); tick(.2); return last end
ok(enter("Coil: Sample Pens","The Sample Pens")=="PensA","matched by zone name, entrance map skipped"); ok(W.h==420+26 and W.w==428,"square window")
ok(enter("Sampleholme","Sampleholme")=="Strat","similar names not confused"); ok(enter("Dark Sample","Dark Sample")=="Temple","lettered parts matched")
ok(enter("Sample Spire","Sample Spire")=="SpireLow","split map: first part"); C("map next"); ok(last=="SpireUp","next part"); ok(enter("Sample Spire","Sample Spire")=="SpireUp","choice remembered")
ok(enter("Sample Abbey","Sample Abbey")=="Abbey1","group name matched"); ok(enter("Nowhere","Nowhere")==nil and has("Estimated: 0 yd"),"no match: trail"); C("map library"); ok(last=="Abbey2","manual search")
-- calibration: canvas at left 100, top 700, 420 px square; map rotated 90 deg, 0.004 per yard
enter("Coil: Sample Pens","The Sample Pens"); for _,f in ipairs(frames) do if f.parent==W and f.w==420 and f.h==420 then canvas_=f end end; ok(canvas_~=nil,"canvas found")
local cur; function GetCursorPosition() return 100+cur[1]*420,700-cur[2]*420 end
local function click(u,v) cur={u,v}; W.scripts.OnMouseUp(W,"RightButton"); tick(.2) end
local function walk(f,yd) facing=f; speed=7; tick(yd/7); speed=0; tick(.2) end
local function pin() local t=tex(function(t) return t.rot end); if t and t.shown then return placed[t][4]/420,-placed[t][5]/420,t.rot end end
local function at(u,v) local a,b=pin(); return a and math.abs(a-u)<.003 and math.abs(b-v)<.003 end
ok(has("Right-click your spot") and not pin(),"asks for a first click"); click(.5,.5); ok(has("Walk 20+ yd"),"asks for a second click")
walk(0,7); click(.47,.5); ok(chat[#chat]:find("too close"),"short distance refused"); walk(0,42); click(.302,.5); ok(at(.302,.5),"lined up after two clicks")
walk(-math.pi/2,35); ok(at(.302,.36),"rotated map: east walks up the image"); local _,_,r=pin(); ok(math.abs(math.sin(r))<.02 and math.cos(r)>.99,"arrow turned with the map")
click(.4,.4); ok(at(.4,.4),"one click corrects drift"); walk(0,35); ok(at(.26,.4),"scale kept after correction")
enter("Coil: Sample Pens","The Sample Pens"); ok(at(.498,.5),"next visit starts at the entrance"); C("reset"); tick(.2); ok(has("Right-click your spot") and not pin(),"reset asks again"); enter("Coil: Sample Pens","The Sample Pens"); C("map clear"); tick(.2); ok(not pin(),"placement cleared")
C("map off"); tick(.2); ok(has("Estimated:") and not image.shown,"trail when turned off"); C("map on"); missing.PensA=true; enter("Coil: Sample Pens","The Sample Pens"); ok(has("Estimated:"),"missing image: trail")
file="Real"; P={.5,.5}; enter("Real","Real"); ok(has("50.0, 50.0") and W.h<420,"client map still preferred"); P={0,0}; file=nil; missing={}; enter("Coil: Sample Pens","The Sample Pens"); ok(W.h==446,"square again"); file="Late"; P={.5,.5}; tick(1.3); ok(W.h<420 and has("50.0, 50.0"),"late client map resizes the window"); C("map"); print("ALL PASS")
