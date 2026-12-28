local root=...
dofile(root.."/tests/mock.lua")
local file="Elwynn"; zone=1
function GetMapInfo() return file end
function GetMapZones() return "Elwynn Forest","Westfall" end
function GetRealZoneText() return "Elwynn Forest" end
function GetSpellInfo(i) if i==2575 then return "Mining" end end
if os.getenv("PF")~="0" then pfDB={meta={mines={[-1731]=1,[-1733]=75}},objects={loc={[1731]="Copper Vein",[1733]="Silver Vein"},data={
 [1731]={coords={{45.3,60.2,12,300},{10,10,12,300},{20,20,40,300}}},[1733]={coords={{80,80,12,300}}}}},zones={loc={[12]="Elwynn Forest",[40]="Westfall"}}} end
assert(loadfile(root.."/LodeMap/LodeMap.lua"))(); fire("ADDON_LOADED","LodeMap"); fire("PLAYER_LOGIN"); SetMapToCurrentZone()
local function shown() local c=0 for _,f in ipairs(frames) do if f==LodeMapOverlay then end end return c end
local function rowtext(p) for _,f in ipairs(frames) do if f.kind=="Button" and vis(f) and f.text.text_:find(p,1,true) then return f end end end
local function mine(t) fire("UNIT_SPELLCAST_SENT","player","Mining","",t); fire("UNIT_SPELLCAST_SUCCEEDED","player","Mining","",3) end
local L=SlashCmdList.LODEMAP
WorldMapFrame:Show(); tick(.2)
if os.getenv("PF")=="0" then
  ok(rowtext("No ore known"),"empty without pfQuest"); WorldMapFrame:Hide(); mine("Rich Saronite Deposit"); mine("Truesilver Deposit"); WorldMapFrame:Show(); tick(.2)
  ok(rowtext("Saronite (1)") and rowtext("Truesilver (1)") and not rowtext("|cffffffffSilver"),"records and classifies own nodes"); L("find saronite"); ok(chat[#chat]:find("Elwynn Forest (1)",1,true),"find own"); return end
ok(rowtext("Hide ore (3)") and rowtext("Copper (2)") and rowtext("Silver (1)"),"pfQuest nodes for shown zone only")
WorldMapFrame:Hide(); mine("Copper Vein"); mine("Copper Vein"); WorldMapFrame:Show(); tick(.2)
ok(rowtext("Copper (2)"),"own node merged with pfQuest"); ok(LodeMapDB.maps["Elwynn:0"].nodes[1].count==2,"repeat counted")
fire("UNIT_SPELLCAST_SENT","player","Mining","","Tin Vein"); fire("UNIT_SPELLCAST_SUCCEEDED","player","Fireball","",3); ok(#LodeMapDB.maps["Elwynn:0"].nodes==1,"other spells ignored")
shownZone=2; file="Westfall"; mine("Copper Vein"); ok(not LodeMapDB.maps["Westfall:0"],"no record while browsing elsewhere"); fire("WORLD_MAP_UPDATE"); tick(.2); ok(rowtext("Hide ore (1)"),"follows displayed zone")
shownZone=1; file="Elwynn"; fire("WORLD_MAP_UPDATE"); tick(.2); local r=rowtext("Copper"); r.scripts.OnClick(r); tick(.1); ok(LodeMapDB.hidden.Copper,"filter toggles")
r.scripts.OnClick(r); tick(.1)
function GetCursorPosition() return 100+453,700-302 end; tick(.1)
local tip; for _,f in ipairs(frames) do if f.kind=="Frame" and f.text and vis(f) and f.text.text_:find("mined 2x",1,true) then tip=f end end; ok(tip,"hover label")
shownZone=0; fire("WORLD_MAP_UPDATE"); tick(.2); ok(not LodeMapLegend.shown,"continent view hides legend")
for _,c in ipairs{"","find copper","find x","size 8","size 99","stats","toggle","toggle"} do L(c); tick(.1) end
ok(true,"commands"); print("ALL PASS")
