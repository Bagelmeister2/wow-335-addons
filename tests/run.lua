local root=...
dofile(root.."/tests/mock.lua")
for _,a in ipairs{"TempoBars","MapReadout","ReadyWatch"} do assert(loadfile(root.."/"..a.."/"..a..".lua"))(a,{}); fire("ADDON_LOADED",a) end
class=os.getenv("CLASS") or "MAGE"
function IsAddOnLoaded() return false end; fire("PLAYER_LOGIN"); SlashCmdList.READYWATCH("icons"); fire("PLAYER_ENTERING_WORLD"); tick(0.2)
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
