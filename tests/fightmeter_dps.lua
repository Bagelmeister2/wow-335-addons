-- DPS against a second calculator, written from Recount's rules: random fights, every action checked.
-- The rules: each action (hit, miss, tick, useful heal, friendly fire) adds the time since the last one, at most 3.5 s.
-- Pets have their own clock, the longest one counts, and only pets that did damage count for damage. A fight ends when nobody is in combat.
local root=...; assert(loadfile(root.."/tests/kit.lua"))(root); INSTANCE_RESET_SUCCESS="%s reset"; YES,NO="Y","N"; function IsInGuild() end; function date() return "" end
local combat=false; function UnitAffectingCombat() return combat end; function IsInInstance() return true,"party" end; function GetInstanceInfo() return "Keep","party",1,"Normal",5 end
party=2; units.player.guid,units.player.class="P0","PALADIN"; units.party1={name="Ann",class="SHAMAN",level=80,guid="P1",on=true}; units.party2={name="Bob",class="HUNTER",level=80,guid="P2",on=true}; units.partypet2={name="Wolf",guid="PET2"}
root_=os.getenv("FM") or root; boot("FightMeter"); local D=FightMeterDB; D.kind="damage"; if os.getenv("FM") then ok=function(c,t) print((c and "ok " or "BAD ")..t) end end
local ME,ANN,BOB={"P0","Me",0x511},{"P1","Ann",0x512},{"P2","Bob",0x512}; local PET,FIRE,STREAM={"PET2","Wolf",0x1112},{"T1","Searing Totem",0x2112},{"T2","Healing Stream Totem",0x2112}; local OWNER={PET2="Bob",T1="Ann",T2="Ann"}
-- the second calculator
local ref,last,running
local function sheet() return {own={},pets={},dmg={}} end
local all=sheet(); local fights={}
local function act(src,damage,heal) local who=OWNER[src[1]] or src[2]; local key=who..(OWNER[src[1]] and "<"..src[2] or ""); local gap=math.min(now-(last[key] or -99),3.5); last[key]=now
  for _,s in ipairs{all,running} do if OWNER[src[1]] then s.pets[who]=s.pets[who] or {}; local p=s.pets[who][src[2]] or {t=0,d=0}; s.pets[who][src[2]]=p; p.t=p.t+gap; p.d=p.d+(damage or 0) else s.own[who]=(s.own[who] or 0)+gap end; s.dmg[who]=(s.dmg[who] or 0)+(damage or 0) end end
local function dps(s,who) local t=s.own[who] or 0; for _,p in pairs(s.pets[who] or {}) do if p.d>0 then t=math.max(t,p.t) end end; return s.dmg[who] or 0,(s.dmg[who] or 0)/t end
last={}
local function log(e,s,d,...) fire("COMBAT_LOG_EVENT_UNFILTERED",1,e,s[1],s[2],s[3],d[1],d[2],d[3],...) end
log("SPELL_SUMMON",ANN,FIRE,1,"Searing Totem",4); log("SPELL_SUMMON",ANN,STREAM,1,"Healing Stream Totem",4)
local function hit(s,d,n,e) act(s,n); log(e or "SPELL_DAMAGE",s,d,1,"Bolt",2,n,0,2,0,0,0) end; local function miss(s,d,e,how) act(s); if e=="SWING_MISSED" then log(e,s,d,how,20) else log(e,s,d,1,"Bolt",2,how,20) end end
local function heal(s,d,n,over,e) if n>over then act(s) end; log(e or "SPELL_HEAL",s,d,3,"Heal",2,n,over,0) end
local on; local function fight(sec,i)
  combat=true; running=sheet(); fights[#fights+1]=running; local f={"M"..i,"Mob",0x10a48}; local ends=now+sec; local due={0,.4,.2,.5,1.1,1}; if on.first then miss(ME,f,"SWING_MISSED","DODGE"); tick(.7) end
  while now<ends do for k,p in ipairs{ME,ANN,BOB} do if now>=due[k] then due[k]=now+1.2+math.random()*2+(on.pause and math.random()<.25 and 6 or 0); if on.miss and math.random()<.25 then miss(p,f,({"SPELL_MISSED","SPELL_PERIODIC_MISSED","DAMAGE_SHIELD_MISSED","SWING_MISSED"})[math.random(4)],({"RESIST","ABSORB","IMMUNE","MISS"})[math.random(4)]) else hit(p,f,math.random(200,900)) end end end
    if on.dot and math.random()<.05 then hit(ME,f,120,"SPELL_PERIODIC_DAMAGE") end; if on.heal and math.random()<.06 then heal(ANN,ME,500,math.random()<.4 and 500 or 100) end; if on.heal and math.random()<.03 then heal(ME,BOB,400,0) end; if on.friendly and math.random()<.03 then act(ME); log("SPELL_DAMAGE",ME,math.random()<.5 and ME or ANN,1,"Recoil",2,50,0,2,0,0,0) end
    if on.pet and now>=due[4] then due[4]=now+1.7; hit(PET,f,150) end; if on.totem and now>=due[5] then due[5]=now+2.2; hit(FIRE,f,60) end; if on.stream and now>=due[6] then due[6]=now+2; heal(STREAM,ME,40,0,"SPELL_PERIODIC_HEAL") end; tick(.1) end
  hit(ME,f,500); log("UNIT_DIED",{nil,nil,0},f); combat=false end
local function shown(who) for _,r in ipairs(FightMeterFrame.rows) do if r.who==who and r.shown then local t=flat(r.amount.text_); local n,k=t:match("%(([%d.]+)(k?)"); return tonumber(n)*(k=="k" and 1000 or 1) end end end
local function compare(set,s) local worst=0; for _,who in ipairs{"Me","Ann","Bob"} do local d,r=dps(s,who); local mine=set.players[who].damage.total; if mine~=d then return 999 end; worst=math.max(worst,math.abs(shown(who)/r-1)*100) end return worst end
local CASES={{"plain hits",{}},{"misses, resists and immune",{miss=1}},{"a fight that opens with a miss",{first=1}},{"damage over time",{dot=1}},{"heals in between",{heal=1}},{"pets and fire totems",{pet=1,totem=1}},{"a healing totem",{stream=1}},{"friendly fire and recoil",{friendly=1}},{"long pauses",{pause=1}},{"the next pull two seconds later",{chain=1}},{"everything together",{miss=1,first=1,dot=1,heal=1,pet=1,totem=1,stream=1,friendly=1,pause=1,chain=1}}}
for n,case in ipairs(CASES) do on=case[2]; local worst,whole=0,0; for seed=1,6 do math.randomseed(n*100+seed); SlashCmdList.FIGHTMETER("reset"); SlashCmdList.FIGHTMETER("reset"); all,fights=sheet(),{}; tick(8); for i=1,3 do fight(({14,35,22})[i],i); if on.chain then tick(2) else tick(6) end end; tick(5)
    SlashCmdList.FIGHTMETER("fight"); worst=math.max(worst,#D.fights==3 and compare(D.fights[1],fights[3]) or 999); SlashCmdList.FIGHTMETER("instance"); whole=math.max(whole,compare(D.instance,all)) end
  ok(worst<.6 and whole<.6,string.format("%s: last fight within %.2f%%, everything within %.2f%%%s",case[1],worst,whole,worst==999 and " (fights split differently)" or "")) end; print("ALL PASS")
