-- Moving TempoBars' bars, with real screen positions from the picture tool's layout code.
local root=...; local f=assert(io.open(root.."/tools/render.lua")); local code=f:read("*a"); f:close(); code=code:sub(1,assert(code:find("\nS[scene]()",1,true)))
local count=0; function ok(c,t) count=count+1; if not c then error("FAIL: "..t,2) end print("ok "..count.." "..t) end; local ok=ok
local body=[==[
local ok=TESTOK; load_("TempoBars"); local D,A,P,S=TempoBarsDB,TempoBarsAnchor_cooldowns,TempoBarsOptions,SlashCmdList.TEMPOBARS; local mv={}; for _,f in ipairs(frames) do if f.scripts.OnDragStop and f.parent and f.parent.key then mv[f.parent.key]=f end end; local m=mv.cooldowns
local function drag(x,y,m_) m_=m_ or m; local a=m_.parent; m_.scripts.OnDragStart(m_); a:ClearAllPoints(); local s=a:GetEffectiveScale(); a:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x/s,y/s); m_.scripts.OnDragStop(m_) end
local function bars() local r,off={},0; for _,f in ipairs(frames) do if f.parent==A and f.kind=="StatusBar" and vis(f) then local l,b,_,t=rect(f); if b<0 or t>SH or l<0 then off=off+1 end; r[#r+1]={(l),(b+t)/2} end end return r,off end
cds={["Quick Step"]={now-6,95},["Cold Burst"]={now-3,125},["Mana Well"]={now-20,240},["Ice Shell"]={now-100,300}}; fire("SPELL_UPDATE_COOLDOWN"); tick(.5); local b,off=bars(); ok(#b==4 and off==0,"four cooldown bars")
for _,sc in ipairs{1,1.4} do S("scale "..sc); for _,p in ipairs{{300,690},{300,600},{900,300},{640,30},{900,60},{200,12}} do drag(p[1],p[2]); tick(.3); b,off=bars(); local up=p[2]<360; assert(#b==4 and off==0,"scale "..sc.." at "..p[1]..","..p[2]..": "..off.." off the screen"); assert(math.abs(b[1][2]-p[2])<1 and (b[2][2]>b[1][2])==up and math.abs(math.abs(b[4][2]-b[1][2])-3*(21+3)*sc)<1,"stack") end end; ok(true,"dragged to 6 places in 2 sizes: every bar follows and stays on the screen")
S("scale 1"); drag(640,40); S("grow down"); b=bars(); ok(b[2][2]<b[1][2],"/tempo grow down: always down"); S("grow up"); drag(640,600); b=bars(); ok(b[2][2]>b[1][2],"up"); S("grow auto"); b=bars(); ok(b[2][2]<b[1][2],"auto")
-- however the options window is closed
InterfaceOptionsFrame.scripts.OnShow(InterfaceOptionsFrame); P.refresh(); S("unlock"); D.width=300; drag(800,300); local x,y=D.positions.cooldowns[2],D.positions.cooldowns[3]; P.cancel(); ok(math.abs(x-160)<1 and D.positions.cooldowns[2]==x and D.positions.cooldowns[3]==y and D.width==275,"Escape keeps the place, and still puts the other settings back"); ok(m.shown,"and leaves the boxes unlocked"); b=bars(); ok(math.abs(b[1][2]-300)<1,"the bars are really there")
drag(400,200,mv.player); ok(math.abs(D.positions.player[2]+240)<1 and math.abs(D.positions.cooldowns[2]-160)<1,"the others move on their own")
cds={}; fire("SPELL_UPDATE_COOLDOWN"); tick(16); b=bars(); ok(#b>=2,"while unlocked there are always sample bars to see"); m.scripts.OnMouseUp(m,"RightButton"); ok(not m.shown,"right-click locks"); tick(40); ok(#bars()==0,"and the samples end")
-- the next login
local saved={}; for k,v in pairs(D.positions.cooldowns) do saved[k]=v end; for i=#frames,1,-1 do frames[i].events={}; frames[i].shown=false end; UIParent.shown=true; load_("TempoBars"); cds={["Quick Step"]={now-6,95},["Cold Burst"]={now-3,125}}; fire("SPELL_UPDATE_COOLDOWN"); tick(.5); A=TempoBarsAnchor_cooldowns; b=bars(); ok(TempoBarsDB.positions.cooldowns[2]==saved[2] and #b==2 and math.abs(b[1][2]-300)<1 and b[2][2]>b[1][2],"still there after you log in again"); print("ALL PASS")
]==]
TESTOK=ok; assert(loadstring(code..body,"moving"))(root,"x")
