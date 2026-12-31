# Macros and slash commands

How to put the addons on buttons: what a macro is, macros to copy, and every command of every addon.
For the 3.3.5a client. There is a [PDF of this guide](pdf/Macros-Guide.pdf), too.

- [Make your first macro](#make-your-first-macro)
- [The rules](#the-rules)
- [Macros to copy](#macros-to-copy)
- [On and off switches](#on-and-off-switches)
- [Every command](#every-command)
- [If a macro does not work](#if-a-macro-does-not-work)

## Make your first macro

A macro is a button that types for you. Anything you can type in chat, such as `/meter`, can go into one.

Type `/macro` to open this window. The numbers and arrows in the pictures belong to the steps below them.

![The macro window after pressing New, with the steps 1 to 5](screenshots/macros/new-macro.png)

1. Pick a tab: **General Macros** for all your characters, or the one with your character's name.
2. Press **New**. A second window opens on the right.
3. Type a name of up to 16 characters.
4. Pick an icon. The question mark takes the icon of the spell in the macro.
5. Press **Okay**. It stays gray until there is a name and an icon.

![The macro window with a macro in it, with the steps 6 and 7](screenshots/macros/macro-window.png)

6. Type the commands into the large box. The one in the picture opens Atlas. For your first own macro, type `/meter`.
7. Drag the icon from the top of the window to an action bar.

Click the button: FightMeter disappears. Click it again: it is back. It uses the key of the action bar button that it is on.

![FightMeter in the game](screenshots/in-game/fightmeter.png)

*FightMeter, which this button shows and hides.*

## The rules

| | Limit |
|---|---|
| Macros for all characters | 36 |
| Macros for one character | 18 |
| Length of a macro | 255 characters, with spaces and line breaks |
| Length of its name | 16 characters |

- **One command on each line.** They run from top to bottom, all with one click.
- **A switch turns over.** The same command turns something on and off again. Two switches in one macro only move together if they start out the same.
- **`/stopmacro` ends the macro early** if its condition is true. This is how you make an addon command wait for something:

| Line | The rest runs only |
|---|---|
| `/stopmacro [combat]` | out of combat |
| `/stopmacro [nocombat]` | in combat |
| `/stopmacro [nomod:shift]` | while you hold Shift |
| `/stopmacro [nogroup]` | in a group |

- **Conditions do not work on the addon commands themselves.** `/meter [combat] report` does not work, because only the game's own commands, such as `/cast`, read the brackets.
- **`/run` runs a line of Lua.** It can choose between commands, as in the macros below.

## Macros to copy

Copy the text into the large box. Change the names to your own.

### Several things with one click

**Before a pull.** Starts a ready check and shows the last fight, but never in combat.

```text
/stopmacro [combat]
/pullcheck ready
/meter fight
```

![PullCheck in the game](screenshots/in-game/pullcheck.png)

*PullCheck shows who is missing what. Only the group's leader, or an assistant in a raid, can start a ready check.*

**Tell the group.** Reports your meter to the party or raid, and who is not prepared.

```text
/meter report
/pullcheck tell
```

**Clean tooltips.** Turns the extra tooltip lines off, and on again.

```text
/mats tips
/craft tips
/bossloot tips
/shop tips
/bis tips
/alts tips
```

**All ID numbers.** For GMs: item, spell, object, NPC and quest IDs.

```text
/itemcode toggle
/spellcode toggle
/objectcode toggle
/idlens npc
/idlens quest
```

**Gathering.** Ore and herbs on the map, on and off.

```text
/lode toggle
/bloom toggle
```

### One button, several uses

**FightMeter.** Click to show or hide it, Shift-click to report, Ctrl-click for the graph.

```text
/run local m=IsShiftKeyDown() and "report" or IsControlKeyDown() and "graph" or "" SlashCmdList.FIGHTMETER(m)
```

**Damage or healing.** Shift-click shows healing, a normal click damage.

```text
/meter damage
/stopmacro [nomod:shift]
/meter healing
```

**Next measurement.** Each click goes on to the next one in the list.

```text
/run local t={"damage","healing","taken","deaths"} MyM=(MyM or 0)%#t+1 SlashCmdList.FIGHTMETER(t[MyM])
```

### Really on, really off

**Move the bars.** The first click unlocks TempoBars, ReadyWatch and KickWatch, the next one locks all three.

```text
/run MyU=not MyU local c=MyU and "unlock" or "lock" for _,a in ipairs{"TEMPOBARS","READYWATCH","KICKWATCH"} do if SlashCmdList[a] then SlashCmdList[a](c) end end
```

![TempoBars in the game](screenshots/in-game/tempobars.png)

*TempoBars. While unlocked, a right-click on a blue box locks them, too.*

**Quiet.** Sounds of TempoBars and ReadyWatch, on or off together.

```text
/tempo sound
```

![ReadyWatch in the game](screenshots/in-game/readywatch.png)

*ReadyWatch plays that sound. For its numbers use* `/rwatch numbers`.

### With what you point at or have targeted

**Interrupt.** Casts at your focus if you have one, or else at your target. Change the spell. KickWatch tells you when.

```text
#showtooltip Kick
/cast [target=focus,harm,nodead] Kick; Kick
```

**What is this used for?** Point at an item in your bags and press the macro's key.

```text
/run local _,l=GameTooltip:GetItem() if l then SlashCmdList.MATFINDER(l) end
```

**This boss.** Opens LootLedger with the name of your target.

```text
/run if UnitExists("target") then SlashCmdList.LOOTLEDGER(UnitName("target")) end
```

**This player** (GM). Opens PlayerCard for your target.

```text
/card
```

### The game's own switches

| What | Macro |
|---|---|
| Music | `/run Sound_ToggleMusic()` |
| Sound effects | `/run Sound_ToggleSound()` |
| Helm | `/run ShowHelm(not ShowingHelm())` |
| Cloak | `/run ShowCloak(not ShowingCloak())` |
| Reload the interface | `/reload` |

### GM commands

Commands with a dot go to the server through chat, so they need `/say` in front. Nobody hears them if your account has the rights.

```text
/say .gm on
```

**GM mode on and off** with one button:

```text
/run MyG=not MyG SendChatMessage(MyG and ".gm on" or ".gm off","SAY")
```

StaffPanel has buttons for all of them: `/staff`.

## On and off switches

Each of these turns over with every use, so a macro with only this line is an on and off button.

**Windows:** `/alts`, `/bis`, `/craft`, `/dungeon`, `/events`, `/gear`, `/bossloot`, `/mats`, `/pets`, `/pins`, `/pl`, `/planner`, `/pullcheck`, `/quests`, `/rares`, `/rep`, `/sets`, `/shop`, `/stats`, `/train` open their window and close it again.

### Bars and alerts

| Addon | What it switches | Command |
|---|---|---|
| ReadyWatch | Countdown numbers on the action bars | `/rwatch numbers` |
| ReadyWatch | Separate row of icons | `/rwatch icons` |
| ReadyWatch | Sound when a cooldown is ready | `/rwatch sound` |
| ReadyWatch | Pop-up when a cooldown is ready | `/rwatch alert` |
| TempoBars | Target cast bar | `/tempo target` |
| TempoBars | Global cooldown bar | `/tempo gcd` |
| TempoBars | Cooldown bars | `/tempo cooldowns` |
| TempoBars | Latency time | `/tempo latency` |
| TempoBars | Tick marks on channels | `/tempo ticks` |
| TempoBars | Its sounds and ReadyWatch's together | `/tempo sound` |
| KickWatch | Your target, or only your focus | `/kw target` |
| KickWatch | Sound | `/kw sound` |
| KickWatch | Tell the group about your interrupts | `/kw announce` |
| StepOut | Sound | `/stepout sound` |
| StepOut | Red edge around the screen | `/stepout flash` |
| StepOut | Lava, slime and fire | `/stepout lava` |
| RareFinder | Alert when a rare is near | `/rares alert` |
| RareFinder | Sound of that alert | `/rares sound` |
| RareFinder | Meow instead of the usual sound | `/rares meow` |

### Fights and groups

| Addon | What it switches | Command |
|---|---|---|
| FightMeter | The small meter | `/meter` |
| FightMeter | Lock it in place | `/meter lock` |
| FightMeter | Time like Recount, or the length of the fight | `/meter recount` |
| FightMeter | Count outside, in dungeons, in battlegrounds | `/meter outside`, `/meter dungeons`, `/meter pvp` |
| FightMeter | Keep only boss fights | `/meter bossonly` |
| PullCheck | Look for food, look for flasks | `/pullcheck food`, `/pullcheck flask` |
| PullCheck | Open on a ready check, open for a boss | `/pullcheck auto`, `/pullcheck boss` |
| PartyPins | Notes on the map, messages, guild notes | `/pins shown`, `/pins alert`, `/pins guild` |

### Maps

| Addon | What it switches | Command |
|---|---|---|
| LodeMap | All ore marks | `/lode toggle` |
| LodeMap | Only ore for your skill | `/lode skill` |
| BloomMap | All herb marks | `/bloom toggle` |
| BloomMap | Only herbs for your skill | `/bloom skill` |
| MapReadout | Coordinates at the minimap, on the map | `/coords minimap`, `/coords worldmap` |
| QuestFinder | Quest marks, shaded areas | `/quests pins`, `/quests areas` |
| RareFinder | Rares on the map | `/rares pins` |
| PetFinder | Beasts on the map | `/pets pins` |
| MapLayers | Mailboxes, inns, flight masters | `/layers mail`, `/layers inn`, `/layers flight` |
| DungeonPin | Open the dungeon map by itself | `/dpin auto` |

### Tooltip lines

| Addon | What it switches | Command |
|---|---|---|
| MatFinder | What a material is used for | `/mats tips` |
| CraftFinder | Crafting | `/craft tips` |
| LootLedger | Which boss drops it | `/bossloot tips` |
| ShopFinder | Who sells it | `/shop tips` |
| BestInSlot | How much better it is | `/bis tips` |
| AltTracker | Which character has one | `/alts tips` |
| ItemCode | Item ID | `/itemcode toggle` |
| SpellCode | Spell ID | `/spellcode toggle` |
| ObjectCode | Object ID | `/objectcode toggle` |
| IDLens | NPC ID, quest ID | `/idlens npc`, `/idlens quest` |

### Gear planning

| Addon | What it switches | Command |
|---|---|---|
| BestInSlot | Crafted gear, gear for emblems, world drops | `/bis crafted`, `/bis tokens`, `/bis world` |
| BestInSlot | Reach caps first, or by value | `/bis caps` |
| BestInSlot | Follow the stat priorities of the guide | `/bis guide` |
| BestInSlot | Gear that needs a PvP rank | `/bis ranks` |

## Every command

Words in capitals stand for your own text: `/mats NAME` can be `/mats thorium bar`. For an item link, click into
the chat box after the command and Shift-click the item. In a macro, type the name or the item's number instead.

### Player addons

#### AltTracker

`/alttracker` does the same as `/alts`.

| Command | What it does |
|---|---|
| `/alts` | Open the window |
| `/alts WORDS` | Find an item |
| `/alts forget NAME` | Remove a character. Type it twice within 5 seconds |
| `/alts tips` | Turn tooltip lines on or off |
| `/alts center` | Move the window back to the middle |

#### BestInSlot

`/bestinslot` does the same as `/bis`. `/gearguide` does the same as `/gear`. `/statsmith` does the same as `/stats`.

| Command | What it does |
|---|---|
| `/bis` | Open or close the window |
| `/gear`, `/bis upgrades` | Better gear for each slot. All other /bis commands work with /gear too |
| `/stats`, `/bis stats` | Stats and formulas |
| `/stats front` | Attacks from the front or from behind |
| `/bis guide` | Follow the stat priorities of the guide, or the built-in weights |
| `/bis tips` | The line in item tooltips, on or off |
| `/bis crafted`, `/bis tokens`, `/bis world` | Count crafted gear, gear for emblems, or rare world drops |
| `/bis caps` | Defense, hit and expertise caps first, or by value |
| `/bis era` | At level 60 and 70: only gear of that expansion, or newer too |
| `/bis unskip` | Bring back pieces you left out |
| `/bis items` | Which items it uses: add auto, original or standard to change it |
| `/bis ranks` | Gear that needs a PvP rank, on or off |
| `/bis weights` | Show the stat weights |
| `/bis weight STAT NUMBER` | Change one |
| `/bis hit PERCENT` | Hit you get from talents and group, in place of what the addon reads: a whole number, at most 17 |
| `/bis haste PERCENT`, `/bis crit PERCENT` | Haste or crit that your group gives you, for their limits |
| `/bis weights reset` | Back to the original weights |
| `/bis center` | Move the window back to the middle |

#### BloomMap

`/bloommap` does the same as `/bloom`.

| Command | What it does |
|---|---|
| `/bloom find NAME` | The best zones, for example /bloom find frost lotus |
| `/bloom toggle` | Show or hide everything |
| `/bloom skill` | Only what your skill is high enough for |
| `/bloom icons` | Item icons or colored dots |
| `/bloom size 3-24` | Their size |
| `/bloom stats` | How many places are known |

#### CraftFinder

| Command | What it does |
|---|---|
| `/craft` | Open or close the window |
| `/craft WORDS` | Search, for example /craft arcanite |
| `/craft ITEM LINK` | Show what makes or uses an item. Shift-click the item to add it |
| `/craft tips` | Turn the item tooltip lines on or off |
| `/craft forget` | Clear this character's known recipes |
| `/craft center` | Move the window back to the middle |

#### DungeonGuide

`/dungeonguide` does the same as `/dungeon`.

| Command | What it does |
|---|---|
| `/dungeon` | Open the window |
| `/dungeon NAME` | Open a place, or search |
| `/dungeon center` | Center the window |

#### DungeonPin

| Command | What it does |
|---|---|
| `/dpin` | Show or hide the map (inside instances) |
| `/dpin auto` | Toggle opening automatically |
| `/dpin map next` | Show the next Atlas map that fits, such as an upper floor |
| `/dpin map NAME` | Choose an Atlas map by part of its name |
| `/dpin map clear`, `/dpin map on`, `/dpin map off` | Forget the pin placement, or turn Atlas maps on or off |
| `/dpin reset` | Clear the trail and start from your current spot. With the module, this also clears the saved trail of that instance |
| `/dpin width 200-1000` | Map width (default 420) |
| `/dpin alpha 0.2-1` | Transparency (default 0.9) |
| `/dpin range 30-400` | Yards shown to each side in estimated mode (default 80) |

#### EventBoard

| Command | What it does |
|---|---|
| `/events` | Open or close the window |
| `/events WORDS` | Search events and their quests, for example /events brewfest |
| `/events ask` | Ask the server what is running. GM only |
| `/events login` | Turn the message at login on or off |
| `/events center` | Move the window back to the middle |

#### FightMeter

`/fightmeter` does the same as `/meter`.

| Command | What it does |
|---|---|
| `/meter` | Show or hide the small meter |
| `/meter graph` | Open the graph |
| `/meter report` | Report what the meter shows |
| `/meter damage`, `/meter healing`, `/meter taken` | Choose what to show |
| `/meter both` | Graph of damage done and taken |
| `/meter fight`, `/meter instance` | Last fight or the whole instance |
| `/meter healed`, `/meter avoidable`, `/meter deaths`, `/meter activity`, `/meter interrupts`, `/meter uptime`, `/meter misses`, `/meter bests` | The other measurements |
| `/meter dps`, `/meter friendly`, `/meter absorbs`, `/meter overheal`, `/meter dots`, `/meter hots`, `/meter dispels`, `/meter dispelled`, `/meter ress`, `/meter ccbreak`, `/meter mana`, `/meter energy`, `/meter rage`, `/meter runic` | What Recount measures as well |
| `/meter recount` | Count time like Recount, or over the length of the fight |
| `/meter outside`, `/meter dungeons`, `/meter pvp`, `/meter bossonly`, `/meter askgroup` | Where to count, which fights to keep, and whether to ask about clearing in a new group |
| `/meter lock`, `/meter center` | Lock it, or bring it back |
| `/meter reset` | Clear all numbers |

#### IDLens

| Command | What it does |
|---|---|
| `/idlens target` | Print your target's NPC ID |
| `/idlens quests` | Print the ID of every quest listed in your log |
| `/idlens npc`, `/idlens quest` | Toggle NPC IDs or quest IDs |

#### ItemCode

| Command | What it does |
|---|---|
| `/itemcode ITEM` | Print an ID. Shift-click an item to insert its link |
| `/itemcode toggle` | Turn the tooltip line on or off |

#### KickWatch

`/kickwatch` does the same as `/kw`.

| Command | What it does |
|---|---|
| `/kw` | Open the options page |
| `/kw test` | Show a sample |
| `/kw unlock`, `/kw lock` | Move the bar |
| `/kw target`, `/kw sound`, `/kw announce` | Turn each on or off |
| `/kw center` | Move the bar back to the middle |

#### LodeMap

| Command | What it does |
|---|---|
| `/lode find NAME` | The best zones, for example /lode find titanium |
| `/lode toggle` | Show or hide everything |
| `/lode skill` | Only what your skill is high enough for |
| `/lode icons` | Item icons or colored dots |
| `/lode size 3-24` | Their size |
| `/lode stats` | How many places are known |

#### LootLedger

| Command | What it does |
|---|---|
| `/bossloot` | Open or close the window |
| `/bossloot WORDS` | Search, for example /bossloot ragnaros |
| `/bossloot ITEM LINK` | Show which bosses drop an item. Shift-click the item to add it |
| `/bossloot tips` | Turn the item tooltip lines on or off |
| `/bossloot center` | Move the window back to the middle |

#### MapLayers

`/maplayers` does the same as `/layers`.

| Command | What it does |
|---|---|
| `/layers` | Open the map with the menu |
| `/layers side` | Show or leave out the other side |
| `/layers mine` | Only useful trainers, or all |
| `/layers NAME` | Switch one layer: flight, inn, mail, repair, bank, auction, stable, class, profession, door, fish, craft or chest |
| `/layers forget` | Untick all chests. Type it twice within 5 seconds |

#### MapReadout

| Command | What it does |
|---|---|
| `/coords minimap` | Toggle the minimap readout |
| `/coords worldmap` | Toggle the world map bar |
| `/coords decimals 0-2` | Precision (default 1) |
| `/coords share` | Put your location in the chat box |

#### MatFinder

`/matfinder` does the same as `/mats`.

| Command | What it does |
|---|---|
| `/mats` | Open or close the window |
| `/mats NAME` | Look up a material, for example /mats thorium bar |
| `/mats [item link]` | The same with a link or an item number |
| `/mats tips` | Recipes on tooltips on or off |
| `/mats mine` | Tooltips: only your professions, or all |
| `/mats forget` | Forget which recipes you know |
| `/mats center` | Move the window back to the middle |

#### ObjectCode

| Command | What it does |
|---|---|
| `/objectcode near YARDS` | Scan for objects, 1 to 100 yards (default 10). GM only |
| `/objectcode target` | Get the nearest object's ID. GM only |
| `/objectcode NAME or ID` | Look up an object |
| `/objectcode stats` | Count known names |
| `/objectcode toggle` | Turn the tooltip line on or off |

#### PartyPins

`/partypins` does the same as `/pins`.

| Command | What it does |
|---|---|
| `/pins` | Open or close the list |
| `/pins here TEXT` | Pin where you stand |
| `/pins sync` | Ask everybody for their notes |
| `/pins unhide` | Bring hidden notes back |
| `/pins clear` | Remove all notes from other players on your side. Type it twice within 5 seconds |
| `/pins shown`, `/pins alert`, `/pins guild` | Switch notes on the map, messages, or guild notes |
| `/pins center` | Move the window back to the middle |

#### PetFinder

`/petfinder` does the same as `/pets`.

| Command | What it does |
|---|---|
| `/pets` | Open or close the window |
| `/pets WORDS` | Search, for example /pets spirit beast |
| `/pets pins` | Marks on the world map on or off |
| `/pets mine` | Only beasts up to your level, or all |
| `/pets center` | Move the window back to the middle |

#### ProfessionLedger

`/proledger` does the same as `/pl`.

| Command | What it does |
|---|---|
| `/pl` | Open or close the window |
| `/pl tier auto` | Read the progression tier from the server |
| `/pl tier 0-18` | Set the tier by hand, for example /pl tier 8 |
| `/pl reagents auto` | Notice which reagents your client has |
| `/pl reagents stock` | Always show the reagents of the unchanged client |
| `/pl reagents patched` | Always show those of the Individual Progression patch |
| `/pl minimap` | Minimap button on or off |
| `/pl reset` | Move the window back to the middle |

#### PullCheck

`/pch` does the same as `/pullcheck`.

| Command | What it does |
|---|---|
| `/pullcheck` | Open or close |
| `/pullcheck food`, `/pullcheck flask` | Turn each check on or off |
| `/pullcheck auto`, `/pullcheck boss` | Turn opening by itself on or off |
| `/pullcheck ready` | Start a ready check |
| `/pullcheck tell` | Post the problems |
| `/pullcheck center` | Move the window back to the middle |

#### QuestFinder

| Command | What it does |
|---|---|
| `/quests` | Open or close the window |
| `/quests WORDS` | Search, for example /quests hogger |
| `/quests QUEST LINK` | Open a quest. Shift-click it to add the link |
| `/quests pins` | Turn the map marks on or off |
| `/quests areas` | Turn the shaded areas on or off |
| `/quests low` | Also mark low-level quests |
| `/quests forget` | Clear the maps it has learned |
| `/quests center` | Move the window back to the middle |

#### RareFinder

| Command | What it does |
|---|---|
| `/rares` | Open or close the window |
| `/rares WORDS` | Search, for example /rares proto |
| `/rares alert`, `/rares sound`, `/rares pins`, `/rares meow` | Turn each on or off |
| `/rares test` | Hear the alert |
| `/rares forget` | Clear sightings and timers |
| `/rares center` | Move the window back to the middle |

#### ReadyWatch

| Command | What it does |
|---|---|
| `/rwatch` | Open the options page |
| `/rwatch numbers` | Turn the numbers on or off |
| `/rwatch font` | Next font: Arial, Skurri, Morpheus, Friz |
| `/rwatch text 50-160` | Number size, percent (default 100) |
| `/rwatch sound` | Turn the ready sound on or off |
| `/rwatch alert` | Turn the ready pop-up on or off (default off) |
| `/rwatch min 2-3600` | Shortest cooldown for the sound, the pop-up and the icon row, seconds (default 8) |
| `/rwatch icons` | Show or hide the separate icon row |
| `/rwatch pin`, `/rwatch unpin`, `/rwatch list` | Pins for the icon row |
| `/rwatch unlock`, `/rwatch lock` | Move the icon row |
| `/rwatch size 16-96`, `/rwatch row 1-24` | Icon size and icons per row |
| `/rwatch auto` | Icons for every longer cooldown, or only for pinned ones |
| `/rwatch test` | Show a sample pop-up and play the sound |

#### RepPlanner

`/repplanner` does the same as `/rep`.

| Command | What it does |
|---|---|
| `/rep` | Open the window |
| `/rep NAME` | Find a faction |
| `/rep rate NUMBER` | Your server's reputation rate |
| `/rep known` | List only factions you have met |
| `/rep center` | Move the window back to the middle |

#### SetTracker

`/settracker` does the same as `/sets`.

| Command | What it does |
|---|---|
| `/sets` | Open or close the window |
| `/sets WORDS` | Search, for example /sets bloodfang |
| `/sets center` | Move the window back to the middle |

#### ShopFinder

| Command | What it does |
|---|---|
| `/shop` | Open or close the window |
| `/shop WORDS` | Search, for example /shop recipe |
| `/shop ITEM LINK` | Show who sells an item. Shift-click the item to add it |
| `/shop tips` | Turn the item tooltip lines on or off |
| `/shop forget` | Clear the recorded special prices |
| `/shop center` | Move the window back to the middle |

#### SpellCode

| Command | What it does |
|---|---|
| `/spellcode SPELL` | Print an ID from a spell name or shift-clicked link |
| `/spellcode NUMBER` | Print the spell that has that ID |
| `/spellcode auras` | List buff and debuff IDs |
| `/spellcode toggle` | Turn the tooltip line on or off |

#### StepOut

| Command | What it does |
|---|---|
| `/stepout` | Open the options page |
| `/stepout test` | Show an example |
| `/stepout sound` | Sound on or off |
| `/stepout flash` | Red edge on or off |
| `/stepout lava` | Lava, slime and fire on or off |
| `/stepout guess` | Guessing on or off |
| `/stepout ignore` | No more warnings about the last one |
| `/stepout ignore NAME` | The same for any attack. Again to undo it |
| `/stepout add NAME` | Warn about this attack, too. Again to undo it |
| `/stepout list` | What you added and ignored |
| `/stepout unlock`, `/stepout lock` | Move the warning |
| `/stepout center` | Back to where it was |

#### TalentPlanner

`/talentplanner` does the same as `/planner`.

| Command | What it does |
|---|---|
| `/planner` | Open or close the window |
| `/planner me` | Your own talents |
| `/planner CODE` | Open a code |
| `/planner NAME` | Open a saved plan |
| `/planner center` | Move the window back to the middle |

#### TempoBars

| Command | What it does |
|---|---|
| `/tempo` | Open the options page |
| `/tempo theme gold`, `/tempo theme frost`, `/tempo theme fel`, `/tempo theme dragon`, `/tempo theme moon`, `/tempo theme plain` | Change the look |
| `/tempo unlock`, `/tempo lock` | Show or hide the drag boxes |
| `/tempo test` | Show sample bars for up to 15 s |
| `/tempo target`, `/tempo gcd`, `/tempo cooldowns`, `/tempo latency`, `/tempo ticks` | Toggle each part |
| `/tempo sound` | All sounds on or off |
| `/tempo grow auto`, `/tempo grow down`, `/tempo grow up` | Which way the cooldown bars stack |
| `/tempo blizzard` | Toggle hiding the default cast bar |
| `/tempo width 100-600` | Bar width (default 275) |
| `/tempo height 16-60` | Cast bar height (default 29); the other bars follow |
| `/tempo scale 0.5-3` | Scale (default 1) |
| `/tempo min 2-600` | Shortest cooldown shown, seconds (default 3) |
| `/tempo max 1-30` | Most bars shown (default 8) |
| `/tempo reset` | Restore defaults |

#### TrainerPlan

`/trainerplan` does the same as `/train`.

| Command | What it does |
|---|---|
| `/train` | Open or close the window |
| `/train MINING` | A profession, or riding |
| `/train tell` | Messages at a new level on or off |
| `/train center` | Move the window back to the middle |

### GM addons

#### EventHost

`/eventhost` does the same as `/host`.

| Command | What it does |
|---|---|
| `/host` | Open the window |
| `/host stop` | Stop countdowns, rolls and waiting commands |
| `/host center` | Move the window back to the middle |

#### ItemGiver

`/itemgiver` does the same as `/give`.

| Command | What it does |
|---|---|
| `/give` | Open the window |
| `/give WORDS or ITEM` | Search, or open a shift-clicked item |
| `/give center` | Center the window |

#### MorphBox

`/morphbox` does the same as `/morph`.

| Command | What it does |
|---|---|
| `/morph` | Open or close the window |
| `/morph WORDS` | Search, for example /morph murloc |
| `/morph reset` | Back to your own look |
| `/morph center` | Move the window back to the middle |

#### PlayerCard

`/playercard` does the same as `/card`.

| Command | What it does |
|---|---|
| `/card` | Open for your target |
| `/card NAME` | Open by name |
| `/card follow` | Follow whoever you target, while the window is open |
| `/card private` | Show or hide email and IP address |
| `/card center` | Move the window back to the middle |

#### PortFinder

| Command | What it does |
|---|---|
| `/ports` | Open or close the window |
| `/ports WORDS` | Search, for example /ports dark portal |
| `/ports 45 60` | Go to map coordinates in your zone |
| `/ports back` | Go back to where you were |
| `/ports pins` | Turn the map pins on or off (default off) |
| `/ports center` | Move the window back to the middle |

#### StaffPanel

| Command | What it does |
|---|---|
| `/staff` | Open or close the panel |
| `/staff WORDS` | Open it and search, for example /staff teleport |
| `/staff center` | Put the window back in the middle |
| `/staff reset` | Restore the original buttons and window position |

TrainerPlan's `/train` takes the place of the game's train emote. Without TrainerPlan it whistles again.

## If a macro does not work

| What you see | Try this |
|---|---|
| "Type '/help' for a listing of a few commands" | The addon is not installed or is unticked in the AddOns list, or there is a typing mistake. |
| Nothing happens | A `/stopmacro` line may have ended it. Remove that line to find out. |
| The end is missing | It is over 255 characters. Make two macros. |
| Two switches work against each other | They started out differently. Type one of them once by hand. |
| A `/run` macro shows nothing | Type `/console scriptErrors 1`, try again and read the message. `/console scriptErrors 0` turns it off. |
| The icon is a question mark | Start the macro with `#showtooltip` and the name of a spell, or pick another icon. |

## Where the rules come from

The limits and the behavior of `/stopmacro`, `/run` and `/reload` were read in the 3.3.5a client's own interface files:
[Blizzard_MacroUI and ChatFrame.lua](https://github.com/wowgaming/3.3.5-interface-files). More on macros:
[Making a macro](https://warcraft.wiki.gg/wiki/HOWTO:_Make_a_Macro) and
[Macro conditionals](https://warcraft.wiki.gg/wiki/Macro_conditionals). Those pages also describe newer versions of the game.
