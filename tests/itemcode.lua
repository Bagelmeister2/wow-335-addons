local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
function M:GetItem() if self.link then return "x",self.link end end
function M:AddDoubleLine(a,b) self.lines=self.lines or {}; table.insert(self.lines,a..":"..b) end
for _,n in ipairs{"GameTooltip","ItemRefTooltip","ShoppingTooltip1","ShoppingTooltip2","ShoppingTooltip3","ItemRefShoppingTooltip1","ItemRefShoppingTooltip2","ItemRefShoppingTooltip3"} do CreateFrame("GameTooltip",n) end
assert(loadfile(root.."/ItemCode/ItemCode.lua"))(); fire("ADDON_LOADED","ItemCode"); fire("PLAYER_LOGIN")
local function hover(t,link,times) t.scripts.OnTooltipCleared(t); t.lines={}; t.link=link; for _=1,times or 1 do t.scripts.OnTooltipSetItem(t) end return t.lines end
local L="|cffffffff|Hitem:12345:0:0:0:0:0:0:0:80|h[Sample]|h|r"
local l=hover(GameTooltip,L); ok(#l==1 and l[1]=="Item ID:12345","hover shows item ID")
ok(#hover(GameTooltip,L,2)==1,"recipe tooltip labelled once"); ok(hover(GameTooltip,(L:gsub("12345","678")))[1]=="Item ID:678","updates for next item")
ok(#hover(GameTooltip,nil)==0,"no line without an item"); ok(#hover(ItemRefTooltip,L)==1 and #hover(ShoppingTooltip2,L)==1,"chat link and comparison tooltips")
local C=SlashCmdList.ITEMCODE; C(L); ok(chat[#chat]:find("= 12345",1,true),"lookup by link"); C("Potion"); ok(chat[#chat]:find("= 777",1,true),"lookup by name"); C("nothing"); ok(chat[#chat]:find("not found"),"unknown name")
C("toggle"); ok(#hover(GameTooltip,L)==0,"toggle off"); C("toggle"); ok(#hover(GameTooltip,L)==1,"toggle on"); C(""); print("ALL PASS")
