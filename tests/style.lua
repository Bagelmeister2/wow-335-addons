-- The shared WoW look and the options pages, for all seven finder windows.
local root=...; root_=root
local list={{"CraftFinder","tips"},{"LootLedger","tips"},{"ShopFinder","tips"},{"RareFinder","alert","sound","pins"},{"QuestFinder","pins","low"},{"PortFinder","pins"},{"EventBoard","greet"}}
local function read(p) local f=assert(io.open(p,"rb")); local t=f:read("*a"); f:close(); return t end
dofile(root.."/tests/mock.lua"); local M=getmetatable(UIParent).__index
for _,m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","SetMaxLetters","EnableMouseWheel","RegisterForClicks","SetFocus","ClearFocus","SetJustifyV","SetOwner","AddLine"} do M[m]=function() end end
function M:GetText() return self.text_ end; function M:SetBackdrop(b) self.bd=b end; function M:SetPoint(p,a,b,c,d) self.pt={p,a,b,c,d} end; function M:LockHighlight() self.lit=true end; function M:UnlockHighlight() self.lit=false end; function M:GetChildren() end
local make=CreateFrame; function CreateFrame(k,n,p,t) local f=make(k,n,p,t); f.template=t; return f end
GameFontHighlightSmall={}; UISpecialFrames={}; tinsert=table.insert; ChatTypeInfo={}; for _,n in ipairs{"GameTooltip","ItemRefTooltip","WorldMapTooltip","WorldFrame","GameMenuFrame"} do CreateFrame("Frame",n) end; hidden={}; function HideUIPanel(f) hidden[f]=true end
function UnitExists() end; function UnitGUID() end; function UnitLevel() return 80 end; function UnitRace() return "Human","Human" end; function GetInstanceInfo() return "x","none",1 end; function GetNumSkillLines() return 0 end; function GetItemIcon() end; function GetItemCount() return 0 end; function GetNumQuestLogEntries() return 0 end; function QueryQuestsCompleted() end; function GetQuestGreenRange() return 5 end; function GetQuestDifficultyColor() return {r=1,g=1,b=1} end; function CalendarGetDate() return 1,12,29,2026 end; function GetGameTime() return 1,1 end; function GetMapInfo() end
for _,e in ipairs(list) do local name=e[1]; for l in io.lines(root.."/"..name.."/"..name..".toc") do if l:match("%.lua$") and l~="Style.lua" and l~=name..".lua" then assert(loadfile(root.."/"..name.."/"..l))() end end; load_styled(name); fire("ADDON_LOADED",name) end
fire("PLAYER_LOGIN")
local master=read(root.."/tools/ui/Style.lua"); for _,e in ipairs(list) do assert(read(root.."/"..e[1].."/Style.lua")==master,e[1].." has an old copy of Style.lua") end; ok(true,"all seven share one style file")
ok(#options==7,"seven pages under Interface, AddOns")
for i,e in ipairs(list) do local name=e[1]; local W,O,S=_G[name.."Window"],_G[name.."Options"],SlashCmdList[name:upper()]; local db=_G[name.."DB"]
  local skin,close,panels,box,red,page=nil,nil,0,nil,0,0; for _,f in ipairs(frames) do if f.parent==W then if f.bd and f.bd.edgeFile:find("DialogBox") then skin=f elseif f.bd then panels=panels+1 end; if f.template=="UIPanelCloseButton" then close=f elseif f.template=="InputBoxTemplate" then box=f elseif f.template=="UIPanelButtonTemplate" then red=red+1 elseif f.way then page=page+1 end end end
  assert(skin and close and panels==3 and box and page==2,name); assert(skin.level<W.level and W.level==6,name); S(""); assert(W.shown); local moved; W.scripts.OnDragStart=function() moved=true end; skin.scripts.OnDragStart(skin); assert(moved,"border drags"); close.scripts.OnClick(close); assert(not W.shown)
  ok(true,name..": stone border, title plate, close button, panels, search box, "..red.." red buttons")
  O.refresh(); for k=2,#e do local c=_G[name.."Check"..k-1]; assert((c:GetChecked()==1)==(db[e[k]]==true),name..e[k]); local was=db[e[k]] or false; c.scripts.OnClick(c); assert(db[e[k]]==not was and (c:GetChecked()==1)==not was,name.." "..e[k]); c.scripts.OnClick(c); assert((db[e[k]] or false)==was) end
  local open; for _,f in ipairs(frames) do if f.parent==O and f.text_=="Open window" then open=f end end; open.scripts.OnClick(open); assert(W.shown and hidden[InterfaceOptionsFrame]); open.scripts.OnClick(open); assert(W.shown); W:Hide(); ok(true,name.." options page: "..(#e-1).." setting"..(#e>2 and "s" or "")..", open button") end
print("ALL PASS")
