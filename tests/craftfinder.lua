local root=...
dofile(root.."/tests/mock.lua")
local M=getmetatable(UIParent).__index
for _,m in ipairs{"SetFontObject","SetAutoFocus","SetTextInsets","EnableMouseWheel","RegisterForClicks","ClearFocus","SetJustifyV"} do M[m]=function() end end
function M:GetText() return self.text_ end; function M:SetText(t) local c=self.text_~=t; self.text_=t; if c and self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end end
function M:SetOwner() end; function M:SetHyperlink(l) self.link_=l end; function M:AddDoubleLine(a,b) self.lines=self.lines or {}; self.lines[#self.lines+1]=a..": "..b end
CreateFrame("Frame","GameTooltip",UIParent); CreateFrame("Frame","ItemRefTooltip",UIParent)
GameFontHighlightSmall={}; UISpecialFrames={}; tinsert=table.insert
local shift,linked=false,nil; function IsShiftKeyDown() return shift end; function ChatEdit_InsertLink(l) linked=l end; function GetSpellLink(i) return "|Henchant:"..i.."|h" end
bags={}; function GetItemCount(i) return bags[i] or 0 end; function GetItemIcon(i) return "icon"..i end
local prof={[2018]="Schmiedekunst"}; function GetSpellInfo(i) return prof[i],"","spellicon"..i end   -- a client in another language
skills={{"Professions",true},{"Schmiedekunst",false,300}}; function GetNumSkillLines() return #skills end; function GetSkillLineInfo(i) local s=skills[i]; return s[1],s[2],true,s[3] or 0 end
trade={}; local other=false; function GetNumTradeSkills() return #trade end; function GetTradeSkillRecipeLink(i) return trade[i]~=0 and "|cffffd000|Henchant:"..trade[i].."|h[x]|h|r" or nil end; function IsTradeSkillLinked() return other end
assert(loadfile(root.."/CraftFinder/Recipes.lua"))(); local raw=#CraftFinderRecipes
assert(loadfile(root.."/CraftFinder/CraftFinder.lua"))(); fire("BAG_UPDATE"); fire("ADDON_LOADED","CraftFinder"); fire("PLAYER_LOGIN")
local W,S=CraftFinderWindow,SlashCmdList.CRAFTFINDER; local function plain(t) return (t or ""):gsub("|cff%x%x%x%x%x%x",""):gsub("|r","") end
local function rec() local r={} for _,f in ipairs(frames) do if f.recipe and vis(f) then r[#r+1]=f end end return r end
local function mat() local r={} for _,f in ipairs(frames) do if f.material and vis(f) then r[#r+1]=f end end return r end
local function btn(t) for _,f in ipairs(frames) do if f.kind=="Button" and vis(f) and f.label and f.label.text_==t then return f end end end
local function click(f,m) f.scripts.OnClick(assert(f),m or "LeftButton") end
local function up(n) for i=1,60 do local a,b=debug.getupvalue(S,i); if a==n then return b end end; local R; for i=1,60 do local a,b=debug.getupvalue(S,i); if a=="Refresh" then R=b end end; for i=1,60 do local a,b=debug.getupvalue(R,i); if a==n then return b end; if a=="ShowDetails" then for j=1,60 do local c,d=debug.getupvalue(b,j); if c==n then return d end end end end end
local function page() return up("pageText").text_ end; local function detail() return plain(up("infoText").text_) end; local function title() return plain(up("titleText").text_) end
ok(raw==3502,"holds all 3,502 recipes"); ok(not W.shown and CraftFinderRecipes~=nil,"starts closed, with nothing unpacked yet")
S(""); ok(W.shown and page()=="1-19 of 3502","/craft opens the full list"); ok(rawget(_G,"CraftFinderRecipes")==nil,"packed copy is freed")
click(btn("Blacksmithing")); ok(page()=="1-19 of 500" and title()=="Blacksmithing","profession buttons filter")
W.scripts.OnMouseWheel(W,-1); ok(page()=="20-38 of 500","wheel turns the page"); click(btn("<")); ok(page()=="1-19 of 500","page buttons")
S("arcanite reaper"); ok(#rec()==1 and rec()[1].recipe.spell==16994,"/craft searches by name"); click(rec()[1]); local d=detail()
ok(#mat()==3 and plain(mat()[1].right.text_)=="0/20","materials show how many you have"); ok(d:find("Skill needed: 300") and d:find("320  330  340") and d:find("Stand at: Anvil") and d:find("Tool: Blacksmith Hammer"),"skill, colors, place and tool")
ok(d:find("Plans: Arcanite Reaper [12838]",1,true) and d:find("Bannok Grimaxe"),"where to learn it"); ok(d:find("yours: 300"),"your skill, in any client language")
bags={[12360]=45,[12655]=0,[12810]=20,[12644]=9}; fire("BAG_UPDATE"); tick(.5); ok(plain(mat()[1].right.text_)=="45/20" and rec()[1].name.text_:find("x2"),"counts what you can make as bags change")
S("arcanite bar mongoose"); ok(#rec()==0 and page()=="Nothing found","all words must match"); S("void crystal mongoose"); ok(#rec()==1,"search reads materials")
click(rec()[1]); ok(#mat()==4 and detail():find("Moroes"),"enchant recipe"); for _,m in ipairs(mat()) do if m.material.id==22450 then click(m,"RightButton") break end end; ok(title()=="Uses Void Crystal" and #rec()>5,"right-click lists what uses a material")
S("arcanite reaper"); click(rec()[1]); click(mat()[1]); ok(title()=="Makes Arcanite Bar" and rec()[1].recipe.name=="Transmute: Arcanite","left-click shows how to make a material"); tick(.5); ok(title()=="Makes Arcanite Bar","the item list stays after the search box clears")
S("|cffffffff|Hitem:12359:0:0|h[Thorium Bar]|h|r"); ok(title()=="Makes or uses Thorium Bar" and page()=="1-19 of 70","/craft with an item link"); click(btn("Mining")); ok(title()=="Mining","a profession button leaves the item")
S("dense grinding stone arcanite reaper"); click(rec()[1]); for _,m in ipairs(mat()) do if m.material.id==12810 then chat={}; click(m) end end; ok(#chat==1 or title():find("Makes"),"a material nobody makes is explained")
S("arcanite reaper"); shift=true; click(rec()[1]); shift=false; ok(linked=="|Henchant:16994|h","Shift-click links the recipe")
trade={0,16994,17187,0}; fire("TRADE_SKILL_SHOW"); tick(.5); ok(CraftFinderCharDB.known[16994] and CraftFinderCharDB.known[17187] and chat[#chat]:find("2 known"),"profession window marks known recipes")
other=true; trade={27984}; fire("TRADE_SKILL_UPDATE"); tick(.5); ok(not CraftFinderCharDB.known[27984],"another player's window is ignored"); click(rec()[1]); ok(rec()[1].name.text_:find("+ ",1,true) and detail():find("You know it: Yes"),"known mark is shown")
local function each(f) for _,r in ipairs(rec()) do if not f(r) then return false end end return #rec()>0 end; S("arcanite"); click(btn("Show: All")); ok(each(function(r) return r.name.text_:find("  x%d") end),"filter: can make now"); click(btn("Show: Can make now")); ok(#rec()==2 and each(function(r) return CraftFinderCharDB.known[r.recipe.spell] end),"filter: known"); click(btn("Show: Known")); ok(each(function(r) return not CraftFinderCharDB.known[r.recipe.spell] end),"filter: not known"); click(btn("Show: Not known"))
local r=rec()[1]; r.scripts.OnEnter(r); ok(GameTooltip.link_=="enchant:"..r.recipe.spell,"hover shows the recipe tooltip")
local function tip(id) GameTooltip.lines=nil; GameTooltip.scripts.OnTooltipCleared(GameTooltip); GameTooltip.GetItem=function() return "x","|Hitem:"..id..":0|h" end; GameTooltip.scripts.OnTooltipSetItem(GameTooltip); GameTooltip.scripts.OnTooltipSetItem(GameTooltip); return GameTooltip.lines end
local t=tip(12359); ok(#t==2 and t[1]=="Crafted with: Mining 230" and t[2]=="Used in: 69 recipes","item tooltip, once only"); ok(tip(6948)==nil,"other items are left alone"); S("tips"); ok(tip(12359)==nil,"/craft tips turns it off")
skills={}; fire("SKILL_LINES_CHANGED"); tick(.5); S("arcanite reaper"); click(rec()[1]); ok(not detail():find("yours"),"a dropped profession is noticed"); S("forget"); ok(not next(CraftFinderCharDB.known),"/craft forget")
local seen,most=0,0; up("searchBox"):SetText(""); click(btn("All")); for p=1,185 do for _,f in ipairs(rec()) do click(f); seen=seen+1; most=math.max(most,#mat()); assert(#mat()==#f.recipe.materials and #detail()>40,f.recipe.name) end; W.scripts.OnMouseWheel(W,-1) end
ok(seen==3502 and most<=8,"every recipe on the list opens ("..seen..")"); S(""); ok(not W.shown and UISpecialFrames[1]=="CraftFinderWindow","closes, also with Escape"); print("ALL PASS")
