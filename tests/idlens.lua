local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
function M:AddDoubleLine(a,b) table.insert(self.lines,a..":"..b) end
function M:GetText() return self.text_ end
function M:GetUnit() return "x",self.unit end
function M:IsOwned(o) return self.owner==o end
for _,n in ipairs{"GameTooltip","ItemRefTooltip","QuestFrameProgressPanel"} do CreateFrame("Frame",n).lines={} end
GameTooltip.SetHyperlink=function() end; ItemRefTooltip.SetHyperlink=function() end
QuestInfoTitleHeader=UIParent:CreateFontString(); QuestProgressTitleText=UIParent:CreateFontString()
local guid={}; function UnitGUID(u) return guid[u] end; function UnitName() return "Guard" end
local log={{"Zone",nil,true},{"First",101},{"Second",202}}; local sel,title=2,"Second"
function GetNumQuestLogEntries() return #log end; function GetQuestLogSelection() return sel end; function GetTitleText() return title end
function GetQuestLogTitle(i) local q=log[i]; if q then return q[1],80,nil,nil,q[3],nil,nil,nil,q[2] end end
function GameTooltip_SetDefaultAnchor(t,o) t.owner=o; t.lines={} end
function QuestInfo_ShowTitle() end; local function other() end
function QuestInfo_Display(t) if t.elements[1]==QuestInfo_ShowTitle then QuestInfoTitleHeader:SetText(t.questLog and log[sel][1] or title) end end
function QuestLog_UpdatePartyInfoTooltip() end
assert(loadfile(root.."/IDLens/IDLens.lua"))(); fire("ADDON_LOADED","IDLens"); fire("PLAYER_LOGIN")
local G=GameTooltip
local function hover(g,times) G.scripts.OnTooltipCleared(G); G.lines={}; G.unit="mouseover"; guid.mouseover=g; for _=1,times or 1 do G.scripts.OnTooltipSetUnit(G) end return G.lines end
ok(hover("0xF1300030390004D2")[1]=="NPC ID:12345","creature ID"); ok(hover("0xF150008F5C000001")[1]=="NPC ID:36700","vehicle ID"); ok(#hover("0xF1300030390004D2",2)==1,"labelled once")
ok(#hover("0x0000000000ABCDEF")==0,"players skipped"); ok(#hover("0xF140000012000001")==0,"pets skipped"); ok(#hover(nil)==0,"missing GUID is safe")
local LOG={questLog=true,elements={QuestInfo_ShowTitle}}; local OFFER={elements={QuestInfo_ShowTitle}}; local REST={questLog=true,elements={other}}
QuestInfo_Display(LOG); ok(QuestInfoTitleHeader.text_=="First [101]","quest log title"); QuestInfo_Display(REST); ok(QuestInfoTitleHeader.text_=="First [101]","suffix not repeated")
QuestInfo_Display(OFFER); ok(QuestInfoTitleHeader.text_=="Second [202]","turn-in matched by title"); title="Brand New"; QuestInfo_Display(OFFER); ok(QuestInfoTitleHeader.text_=="Brand New","unknown offer left alone")
rawset(_G,"GetQuestID",function() return 303 end); QuestInfo_Display(OFFER); ok(QuestInfoTitleHeader.text_=="Brand New [303]","GetQuestID used when present")
QuestProgressTitleText:SetText("Brand New"); QuestFrameProgressPanel.scripts.OnShow(); ok(QuestProgressTitleText.text_=="Brand New [303]","progress window")
G.shown=false; local b={GetID=function() return 3 end}; QuestLog_UpdatePartyInfoTooltip(b); ok(G.shown and G.lines[1]=="Quest ID:202","quest log hover")
ItemRefTooltip:SetHyperlink("quest:555:80"); ok(ItemRefTooltip.lines[1]=="Quest ID:555","chat quest link")
local C=SlashCmdList.IDLENS; guid.target="0xF1300030390004D2"; C("target"); local t=chat[#chat]:find("Guard = 12345",1,true); C("quests"); ok(t and chat[#chat]:find("Second = 202",1,true) and chat[#chat-1]:find("First = 101",1,true),"chat commands")
C("npc"); C("quest"); QuestInfo_Display(LOG); ok(#hover("0xF1300030390004D2")==0 and QuestInfoTitleHeader.text_=="First","toggles"); C(""); print("ALL PASS")
