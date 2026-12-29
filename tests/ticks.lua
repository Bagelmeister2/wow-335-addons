-- Tick marks on channeled spells.
local root=...; root_=root; dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
function M:SetPoint(p,a,b,c,d) self.pts=self.pts or {}; self.pts[p]={a,b,c,d} end; function M:ClearAllPoints() self.pts={} end; function M:GetWidth() return self.kind=="StatusBar" and 300 or self.w or 0 end; function M:SetAlpha(a) self.alpha=a end
local names={[5143]={"Missiles","Rank 1"},[5144]={"Missiles","Rank 2"},[42846]={"Missiles","Rank 13"},[48156]={"Gedankenschinden","Rank 9"},[53003]={"Penance","Rank 4"},[64901]={"Hymn",""},[746]={"Bandage","Rank 1"},[47823]={"Hellfire","Rank 5"}}
function GetSpellInfo(i) if names[i] then return unpack(names[i]) end end
local isPlayer=false; function UnitIsPlayer() return isPlayer end
TempoBarsDB={}; load_styled("TempoBars"); fire("ADDON_LOADED","TempoBars"); fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); tick(.2)
local function bar(l) for _,f in ipairs(frames) do if f.kind=="StatusBar" and f.label and f.label.text_==l and vis(f) then return f end end end
-- the client's own order: name, rank, text, icon, start, end
local function channel(unit,name,rank,seconds) chan[unit]={name,rank,name,"i",now*1000,(now+seconds)*1000,nil,false}; fire("UNIT_SPELLCAST_CHANNEL_START",unit,name,rank); return assert(bar(name),"no bar") end
local function marks(b) local r={}; for i,m in ipairs(b.ticks) do if m.shown then r[#r+1]=math.floor(m.pts.TOP[3]+.5) end end return table.concat(r," ") end
local function stop(unit) chan[unit]=nil; fire("UNIT_SPELLCAST_CHANNEL_STOP",unit) tick(1) end
local b=channel("player","Gedankenschinden","Rank 9",3); ok(marks(b)=="200 100","3 ticks in 3 s, in any language: marks at two thirds and one third"); tick(1.2); ok(b.ticks[1].alpha==.3 and b.ticks[2].alpha==1,"a tick that has passed fades"); stop("player"); ok(marks(b)=="","marks go when the channel ends")
b=channel("player","Gedankenschinden","Rank 9",2.1); ok(marks(b)=="200 100","haste keeps the number of ticks"); stop("player")
b=channel("player","Missiles","Rank 1",3); ok(marks(b)=="200 100","rank 1 has 3 ticks"); stop("player"); b=channel("player","Missiles","Rank 2",4); ok(marks(b)=="225 150 75","rank 2 has 4"); stop("player"); b=channel("player","Missiles","Rank 12",5); ok(marks(b)=="240 180 120 60","higher ranks have 5"); stop("player")
b=channel("player","Penance","Rank 4",2); ok(marks(b)=="150","Penance: first tick at once, one mark in the middle"); stop("player")
b=channel("player","Hymn","",8); ok(marks(b)=="225 150 75","4 ticks"); stop("player"); glyphs[4]=63246; b=channel("player","Hymn","",10); ok(marks(b)=="240 180 120 60","5 with its glyph"); stop("player")
b=channel("player","Bandage","Rank 1",6); ok(marks(b)=="250 200 150 100 50","bandages tick every second"); stop("player")
b=channel("player","Hellfire","Rank 5",15); ok(#b.tickTimes==14,"15 ticks give 14 marks"); local s,e=chan.player[5],chan.player[6]; tick(1.5); chan.player[5],chan.player[6]=s-3750,e-3750; fire("UNIT_SPELLCAST_CHANNEL_UPDATE","player","Hellfire","Rank 5"); ok(marks(b):find("^205 185 165") and select(2,marks(b):gsub("%d+",""))==11,"damage cuts off the last ticks, the others keep their time"); stop("player")
b=channel("player","Mystery","",5); ok(marks(b)=="","unknown spells get no marks"); stop("player")
b=channel("target","Hellfire","Rank 5",15); ok(marks(b)=="","none for a monster using a spell of that name"); stop("target"); isPlayer=true; b=channel("target","Hellfire","Rank 5",15); ok(#b.tickTimes==14 and marks(b)~="","but for another player"); stop("target")
b=channel("player","Penance","Rank 4",2); SlashCmdList.TEMPOBARS("ticks"); ok(marks(b)=="" and TempoBarsDB.showTicks==false,"/tempo ticks turns them off mid-channel"); SlashCmdList.TEMPOBARS("ticks"); ok(marks(b)=="150","and on"); stop("player")
cast.player={"Penance","Rank 4","Penance","i",now*1000,now*1000+2000,nil,9,false}; fire("UNIT_SPELLCAST_START","player","Penance","Rank 4",9); ok(marks(bar("Penance"))=="","no marks on normal casts"); print("ALL PASS")
