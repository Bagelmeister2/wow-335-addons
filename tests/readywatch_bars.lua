local root=...
dofile(root.."/tests/mock.lua")
local dk=os.getenv("CLASS")=="DEATHKNIGHT"; if dk then class="DEATHKNIGHT" end
local omni=false; function IsAddOnLoaded(n) return omni and n=="OmniCC" end; STANDARD_TEXT_FONT="standard"
local function button(n,w) local b=CreateFrame("CheckButton",n,UIParent); b:SetWidth(w or 36); local c=CreateFrame("Cooldown",n and n.."Cooldown",b); c.shown=false; return b,c end
-- the client's own helper: hides the sweep without calling SetCooldown when nothing is running
local function timer(c,s,d,e) if s>0 and d>0 and e>0 then c:SetCooldown(s,d); c:Show() else c:Hide() end end
local b1,c1=button("ActionButton1"); local b2,c2=button("MultiBarBottomLeftButton3"); local _,c3=button("PetActionButton2",30); local _,c4=button("BT4Button7"); local _,bag=button("ContainerFrame1Item1"); local _,anon=button(nil)
ReadyWatchDB={font=2,size=36,alert=true,auto=true,pins={}}   -- settings saved by version 1
assert(loadfile(root.."/ReadyWatch/ReadyWatch.lua"))("ReadyWatch",{}); fire("ADDON_LOADED","ReadyWatch"); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.3)
local function num(c) for _,f in ipairs(frames) do if f.text and f.button==c.parent and f.button then return f.shown and f.text.text_ or nil,f end end end
if dk then runes[1]={now,10}; timer(c1,now,10,1); timer(c2,now,35,1); tick(.2); ok(not num(c1),"rune recharge gets no number"); ok(num(c2)=="35","real death knight cooldown does"); print("ALL PASS") return end
ok(ReadyWatchDB.icons==false and ReadyWatchDB.alert==false and ReadyWatchDB.sound==true,"old settings move to numbers only, sound kept")
timer(c1,now,20,1); tick(.2); local t,f=num(c1); ok(t=="20","number appears on the action button"); ok(f.text.fontset[1]=="Fonts\\ARIALN.TTF" and f.text.fontset[3]=="THICKOUTLINE" and f.text.fontset[2]==24,"Arial with a thick outline, sized to the button, whatever font was saved before"); ok(f.level>c1.level,"drawn above the dark sweep")
timer(c2,now,1.5,1); tick(.2); ok(not num(c2),"global cooldown gets no number"); timer(c2,now,125,1); tick(.2); ok(num(c2)=="2:04","minutes and seconds"); local _,g=num(c2); ok(g.text.fontset[2]==16,"longer times use smaller text")
timer(c3,now,8,1); timer(c4,now,9,1); timer(bag,now,60,1); timer(anon,now,60,1); tick(.2); ok(num(c3)=="8" and num(c4)=="9","pet bar and Bartender buttons too"); ok(not num(bag) and not num(anon),"bags and other sweeps are left alone")
tick(13); ok(num(c1)=="7","counts down"); tick(5.2); ok(num(c1):find("^1%.%d$"),"tenths at the end"); ok(not num(c3),"disappears when ready"); tick(2); ok(not num(c1),"gone at zero")
timer(c1,now,30,1); tick(.2); timer(c1,0,0,0); tick(.2); ok(not num(c1),"cleared early when the cooldown is reset"); timer(c1,now,30,1); tick(.2); timer(c1,now,1.5,1); tick(.2); ok(not num(c1),"cleared when only the global cooldown is left")
cds.Blink={now,20}; fire("SPELL_UPDATE_COOLDOWN"); tick(.3); ok(not rawget(_G,"ReadyWatchIcon1"),"no separate icon"); tick(21); ok(#sounds==1,"ready sound still plays"); local pop; for _,f in ipairs(frames) do if f.icon and f.left then pop=true end end; ok(not pop,"no pop-up")
local R=SlashCmdList.READYWATCH; timer(c1,now,50,1); R("font"); tick(.2); _,f=num(c1); ok(f.text.fontset[1]:find("SKURRI"),"/rwatch font changes it"); R("text 150"); tick(.2); ok(f.text.fontset[2]==36,"/rwatch text changes the size"); R("text 900"); ok(ReadyWatchDB.textScale==150,"bad size refused")
R("numbers"); tick(.2); ok(not num(c1),"/rwatch numbers off"); R("numbers"); tick(.2); ok(num(c1),"and on again, mid-cooldown"); cds.Blink={now,20}; fire("SPELL_UPDATE_COOLDOWN"); R("icons"); tick(.3); ok(ReadyWatchIcon1.shown,"/rwatch icons brings the icon row back"); R("icons"); tick(.3); ok(not ReadyWatchIcon1.shown,"and hides it")
local M=getmetatable(UIParent).__index; local set=M.SetFont; function M:SetFont(p,...) if p~="standard" then return nil end return set(self,p,...) end; R("font"); tick(.2); ok(f.text.fontset[1]=="standard","missing font falls back"); print("ALL PASS")
