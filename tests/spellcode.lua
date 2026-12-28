local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
function M:AddDoubleLine(a,b) table.insert(self.lines,a..":"..b) end
function M:GetSpell() if self.spell then return unpack(self.spell,1,3) end end
local function clear(t) if t.scripts.OnTooltipCleared then t.scripts.OnTooltipCleared(t) end; t.lines={}; t.shown=true end
for _,n in ipairs{"GameTooltip","ItemRefTooltip"} do local t=CreateFrame("Frame",n); t.lines={}
  -- like the client, setting a spell link also fires OnTooltipSetSpell; enchant links do not
  t.SetHyperlink=function(s,l) clear(s); local id=l:match("^spell:(%d+)"); if id then s.spell={"x","",tonumber(id)}; s.scripts.OnTooltipSetSpell(s) end end end
for _,m in ipairs{"SetUnitAura","SetUnitBuff","SetUnitDebuff"} do GameTooltip[m]=clear end
local buffs={{"Swift Blessing",4001},{"Warm Meal",4002}}; local debuffs={{"Slow Venom",4003}}
local function aura(l) return function(_,i) local a=l[i]; if a then return a[1],"","icon",0,nil,0,0,"player",nil,nil,a[2] end end end
UnitBuff,UnitDebuff,UnitAura=aura(buffs),aura(debuffs),aura(buffs)
local target=true; function UnitExists() return target end; function UnitName(u) return u end
function GetSpellLink(n,r) if n=="Spark" then return "|cff71d5ff|Hspell:"..(r=="Rank 2" and 702 or 703).."|h[Spark]|h|r" end end
function GetSpellInfo(i) if i==703 then return "Spark","Rank 3" end end
assert(loadfile(root.."/SpellCode/SpellCode.lua"))(); fire("ADDON_LOADED","SpellCode"); fire("PLAYER_LOGIN")
local G=GameTooltip
local function hover(s,times) clear(G); G.spell=s; for _=1,times or 1 do G.scripts.OnTooltipSetSpell(G) end return G.lines end
ok(hover({"Spark","Rank 3",703})[1]=="Spell ID:703","spell tooltip"); ok(#hover({"Spark","Rank 3",703},2)==1,"labelled once")
ok(hover({"Spark","Rank 2"})[1]=="Spell ID:702","falls back to the spell link, by rank"); ok(#hover(nil)==0,"no line without a spell")
G:SetUnitBuff("target",2); ok(G.lines[1]=="Spell ID:4002","buff tooltip"); G:SetUnitDebuff("target",1); ok(G.lines[1]=="Spell ID:4003","debuff tooltip"); G:SetUnitAura("player",1,"HELPFUL"); ok(G.lines[1]=="Spell ID:4001","own aura tooltip")
G:SetUnitBuff("target",9); ok(#G.lines==0,"missing aura is safe")
ItemRefTooltip:SetHyperlink("spell:703"); ok(#ItemRefTooltip.lines==1,"spell link labelled once"); ItemRefTooltip:SetHyperlink("enchant:5005"); ok(ItemRefTooltip.lines[1]=="Spell ID:5005","recipe link"); ItemRefTooltip:SetHyperlink("item:12345:0"); ok(#ItemRefTooltip.lines==0,"item links ignored")
local C=SlashCmdList.SPELLCODE; local function last(p) return chat[#chat]:find(p,1,true) end
C("Spark"); ok(last("Spark = 703"),"lookup by name"); C("|Hspell:703|h[Spark]|h"); ok(last("Spark = 703"),"lookup by link"); C("703"); ok(last("703 = Spark (Rank 3)"),"lookup by ID"); C("nope"); local a=last("not found"); C("99"); ok(a and last("no spell has ID 99"),"unknown spells")
C("auras"); ok(last("Slow Venom = 4003") and chat[#chat-1]:find("Warm Meal = 4002"),"aura list"); target=false; buffs[1]=nil; debuffs[1]=nil; C("auras"); ok(last("player has no buffs"),"own auras without a target")
C("toggle"); ok(#hover({"Spark","Rank 3",703})==0,"toggle"); C("toggle"); C(""); print("ALL PASS")
