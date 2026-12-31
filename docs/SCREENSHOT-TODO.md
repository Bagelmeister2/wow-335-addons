# Screenshot to-do list

35 of 43 done. This page is written by `python tools/screenshots.py`; it ticks a
line once the picture is in the folder.

## Before you start

1. Install the newest addons and restart WoW.
2. In the game, type `/console screenshotQuality 10` for the sharpest pictures.
3. Take pictures with **Print Screen**. They land in `World of Warcraft\Screenshots\`.
   Keep the interface visible (not Alt+Z).
4. Check for things you do not want to share: character names, guild name and chat.
   The README is private only as long as the repository is.

## Add the pictures

1. Crop each picture to the addon.
2. Name it as in the list, for example `tempobars.jpg`. PNG works too.
3. Put it in `docs/screenshots/in-game/`.
4. Run `python tools/screenshots.py`, then commit and push:

       git add README.md docs
       git commit -m "Add in-game screenshots"
       git push

If a picture shows something wrong, take it anyway and keep a note. It is the
quickest way to get it fixed.

## Anywhere, a few minutes

- [x] **AltTracker**, save as `alttracker.jpg`
  - Do: Log in to two characters once, then type `/alts`.
  - Show: Both characters and the gold total.
- [x] **CraftFinder**, save as `craftfinder.jpg`
  - Do: Type `/craft arcanite reaper` and click the recipe.
  - Show: The recipe's materials on the right.
- [x] **DungeonGuide**, save as `dungeonguide.jpg`
  - Do: Type `/dungeon utgarde keep`.
  - Show: Entry rules, bosses and loot.
- [x] **EventBoard**, save as `eventboard.jpg`
  - Do: Type `/events` and click an event.
  - Show: The event's details on the right.
- [x] **ItemCode**, save as `itemcode.jpg`
  - Do: Point at an item in your bag.
  - Show: The Item ID line at the bottom of the tooltip.
- [x] **KickWatch**, save as `kickwatch.jpg`
  - Do: Type `/kw test`.
  - Show: The bar in the middle of the screen.
- [x] **LootLedger**, save as `lootledger.jpg`
  - Do: Type `/bossloot`, then click Wrath, Ulduar and Freya.
  - Show: Item icons loaded. If some are blank, wait a moment.
- [ ] **MatFinder**, save as `matfinder.jpg`
  - Do: Type `/mats` with some materials in your bags and click one.
  - Show: Your materials on the left, recipes on the right.
- [ ] **ProfessionLedger**, save as `professionledger.jpg`
  - Do: Type `/pl`, pick a profession, click **Scan now**, then click a recipe.
  - Show: Both windows, with sources and materials.
- [x] **ReadyWatch**, save as `readywatch.jpg`
  - Do: Use three or four abilities with cooldowns of 10 seconds or more.
  - Show: Numbers on several buttons.
- [x] **RepPlanner**, save as `repplanner.jpg`
  - Do: Type `/rep` and click a faction.
  - Show: Your standing and what gives reputation.
- [x] **SpellCode**, save as `spellcode.jpg`
  - Do: Open the spellbook with P and point at a spell.
  - Show: The Spell ID line.
- [ ] **StepOut**, save as `stepout.jpg`
  - Do: Type `/stepout test`.
  - Show: The warning in the middle of the screen.
- [x] **TempoBars**, save as `tempobars.jpg`
  - Do: Type `/tempo test`, close chat, and take it within 10 seconds.
  - Show: Your bar with the latency time, the channel bar with tick marks, and the cooldown bars.
- [x] **TempoBars**, save as `tempobars_options.jpg`
  - Do: Type `/tempo`.
  - Show: The whole page, and TempoBars in the list on the left.

## In a city or out in the world

- [x] **BestInSlot**, save as `bestinslot.jpg`
  - Do: Type `/bis` and choose your raid step.
  - Show: The set, caps and choices for one slot.
- [ ] **BestInSlot**, save as `bestinslot_upgrades.jpg`
  - Do: Type `/gear` and click a slot.
  - Show: Upgrades with percentages. Check that the spec at the top left is yours.
- [ ] **BestInSlot**, save as `bestinslot_priorities.jpg`
  - Do: Type `/bis` and click Priorities.
  - Show: The guide's order, with goals in yellow.
- [ ] **BestInSlot**, save as `bestinslot_stats.jpg`
  - Do: Type `/stats` and click Melee hit.
  - Show: Your rating, the formula and what is missing.
- [x] **BloomMap**, save as `bloommap.jpg`
  - Do: Open the map of a zone with herbs. Best: stand on a herb you can see.
  - Show: Your arrow on a herb icon, and the list on the right.
- [x] **FightMeter**, save as `fightmeter.jpg`
  - Do: Fight something, then point at a name on the small meter.
  - Show: The meter and the list of spells.
- [x] **FightMeter**, save as `fightmeter_graph.jpg`
  - Do: After a longer fight, type `/meter graph`.
  - Show: The graph. Check that the bars line up with the colors below.
- [x] **IDLens**, save as `idlens.jpg`
  - Do: Point at any NPC.
  - Show: The NPC ID line.
- [x] **LodeMap**, save as `lodemap.jpg`
  - Do: Open the map of a zone with ore. Best: stand on a vein you can see.
  - Show: Your arrow on a dot, and the list on the left.
- [x] **MapLayers**, save as `maplayers.jpg`
  - Do: Open the map in a city and click **Map layers**.
  - Show: The menu, and icons where the NPCs really stand.
- [ ] **MapReadout**, save as `mapreadout.jpg`
  - Do: Open the map with M and put the mouse on it.
  - Show: Both coordinates along the bottom of the map.
- [x] **PartyPins**, save as `partypins.jpg`
  - Do: Leave a few notes with Ctrl-click, then click one of yours.
  - Show: Icons on the map and the note box.
- [x] **PetFinder**, save as `petfinder.jpg`
  - Do: Type `/pets loque` and click the beast.
  - Show: The picture, food and places.
- [x] **QuestFinder**, save as `questfinder.jpg`
  - Do: Type `/quests` in a questing zone and click a quest.
  - Show: Start, objectives and turn-in on the right.
- [x] **RareFinder**, save as `rarefinder.jpg`
  - Do: Type `/rares`, then click Northrend, The Storm Peaks and Time-Lost Proto Drake.
  - Show: Details and spawn points on the right.
- [x] **SetTracker**, save as `settracker.jpg`
  - Do: Type `/sets` and click a set you have pieces of.
  - Show: Bonuses, pieces and where they drop.
- [x] **ShopFinder**, save as `shopfinder.jpg`
  - Do: In a city, type `/shop` and click a vendor.
  - Show: Items with prices.
- [x] **TalentPlanner**, save as `talentplanner.jpg`
  - Do: Type `/planner` on a character with talents.
  - Show: All three trees with your points.
- [x] **TrainerPlan**, save as `trainerplan.jpg`
  - Do: Type `/train` on a leveling character.
  - Show: Spells, cost and nearest trainers.

## Needs a GM account

- [x] **EventHost**, save as `eventhost.jpg`
  - Do: Type `/host` and add a few names.
  - Show: The list and the buttons.
- [x] **ItemGiver**, save as `itemgiver.jpg`
  - Do: Type `/give epic plate head` and click an item.
  - Show: The item and the give buttons on the right.
- [x] **MorphBox**, save as `morphbox.jpg`
  - Do: Type `/morph murloc` and click a look.
  - Show: The list and the picture.
- [ ] **ObjectCode**, save as `objectcode.jpg`
  - Do: Stand next to a mailbox or chest, type `/objectcode near 10`, then point at it within a minute.
  - Show: The Object ID line.
- [x] **PlayerCard**, save as `playercard.jpg`
  - Do: Target a player and type `/card`.
  - Show: The server's answer. No email or IP address should be in it.
- [x] **PortFinder**, save as `portfinder.jpg`
  - Do: Type `/ports` and click a place.
  - Show: The Go there button on the right.
- [x] **StaffPanel**, save as `staffpanel.jpg`
  - Do: Type `/staff`.
  - Show: The My buttons page. Check that all button text fits.

## Needs some preparation

- [x] **DungeonPin**, save as `dungeonpin.jpg`
  - Do: Enter a dungeon and walk through a few rooms. Type `/dpin` if the map is closed.
  - Show: Your arrow, and the map or trail.
- [x] **PullCheck**, save as `pullcheck.jpg`
  - Do: Join a group and type `/pullcheck`.
  - Show: Everyone with what they are missing.
