local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
function M:AddDoubleLine(a,b) table.insert(self.lines,a..":"..b) end
function M:GetText() return self.text_ end
local G=CreateFrame("Frame","GameTooltip"); G.lines={}; GameTooltipTextLeft1=G:CreateFontString()
local owner,unit,item,spell=UIParent; function G:GetOwner() return owner end; function G:GetUnit() return unit end; function G:GetItem() return item end; function G:GetSpell() return spell end
sent=nil; function SendChatMessage(t,c) sent=t..":"..c end
assert(loadfile(root.."/ObjectCode/ObjectData.lua"))(); ok(next(ObjectCodeData)==nil,"ships without object names")
ObjectCodeData={["Old Chest"]={9001},["Plain Chair"]={9010,9011,9012,9013,9014}}; pfDB={objects={loc={[9001]="Old Chest",[9020]="Tall Mushroom"}}}
assert(loadfile(root.."/ObjectCode/ObjectCode.lua"))(); fire("ADDON_LOADED","ObjectCode"); fire("PLAYER_LOGIN")
local function hover(name) G.scripts.OnTooltipCleared(G); G.lines={}; G.shown=true; GameTooltipTextLeft1:SetText(name); tick(.1); return G.lines end
ok(#hover("Old Chest")==1 and G.lines[1]=="Object ID:9001","exported name, labelled once"); ok(hover("Tall Mushroom")[1]=="Object ID:9020","pfQuest name")
ok(hover("Plain Chair")[1]=="Object ID (1 of 5):9010, 9011, 9012 +2 more","shared name says so"); ok(#hover("Mystery Door")==0,"unknown object left alone")
unit="Guard"; ok(#hover("Old Chest")==0,"units ignored"); unit=nil; item="Sword"; ok(#hover("Old Chest")==0,"items ignored"); item=nil; owner=G; ok(#hover("Old Chest")==0,"interface tooltips ignored"); owner=Minimap; ok(#hover("Old Chest")==1,"minimap tooltips"); owner=UIParent
local C=SlashCmdList.OBJECTCODE; C("near"); ok(sent==".gobject near 10:SAY","scan command"); C("near 500"); ok(sent==".gobject near 100:SAY","scan range capped"); C("target"); ok(sent==".gobject target:SAY","target command")
fire("CHAT_MSG_SYSTEM","55 (Entry: 9012) - |cffffffff|Hgameobject:55|h[Plain Chair X:-12.5 Y:33.1 Z:4 MapId:0]|h|r ")
ok(hover("Plain Chair")[1]=="Object ID:9012","scan gives the exact ID"); tick(61); ok(hover("Plain Chair")[1]:find("1 of 5",1,true),"old scan expires")
fire("CHAT_MSG_SYSTEM","|cffffffff|Hgameobject:77|h[Mystery Door]|h|r GUID: 77 ID: 9099"); ok(hover("Mystery Door")[1]=="Object ID:9099" and ObjectCodeDB.learned["Mystery Door"][9099],"target reply learned and saved")
fire("CHAT_MSG_SYSTEM","Your roll is 55 (1-100)"); ok(#hover("Your roll")==0,"other messages ignored")
C("plain chair"); local a=chat[#chat]:find("Plain Chair = 9010",1,true); C("9020"); ok(a and chat[#chat]:find("9020 = Tall Mushroom",1,true),"lookup by name and ID"); C("zzz"); ok(chat[#chat]:find("not known"),"unknown lookup")
C("toggle"); ok(#hover("Old Chest")==0,"toggle"); C("toggle"); C("stats"); C(""); print("ALL PASS")
