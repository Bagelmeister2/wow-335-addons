"""Writes one HTML feature sheet per addon; pdf.js turns them into PDFs."""
import html, re, sys
from pathlib import Path

root, work = map(Path, sys.argv[1:3])
log = (root / "docs/test-log.txt").read_text()
date = re.search(r"Date \(UTC\):\s+(.*)", log)[1]
suites = [re.findall(r"^   ok (\d+) (.*)$", part, re.M) for part in log.split("\n== ")[2:]]
main, dk, node, pin, code, ids, spell, obj, atlas, no_atlas, server, staff, craft, watch, watch_dk, loot, shop, rare, rare_map, rare_pins, quest, port, event, tempo, style, ticks, watch_page, t_itemgiver, t_playercard, t_eventhost, t_alttracker, t_kickwatch, t_pullcheck, t_repplanner, t_dungeonguide, t_fightmeter, t_fightmeter_more, t_fightmeter_menus, t_fightmeter_dps, t_dropdowns, t_moving, t_maplayers, t_areas, t_pins, t_bis, t_bis_guide, t_bis_guide1, t_bis_guide2, t_bis_up, t_bis_weapons, t_bis1, t_bis2, t_bis3, t_bis_talents, t_bis_limits, t_bis_heal, t_bis_rules1, t_bis_rules2, t_bis_original, t_bis_original1, t_bis_original2, t_bis_original3, t_bis_original4, t_mats, t_macros, t_stat, t_talent, t_pet, t_train, t_set, t_morph, t_step, t_ledger, t_client = [{int(n): t for n, t in s} for s in suites]
pick = lambda suite, *ids: [suite[i] for i in ids]

DOCS = {
"TempoBars": dict(
  lead="Fantasy-styled cast bars, a global cooldown bar and cooldown timer bars, with an options page.",
  shots=[("tempobars", "Target cast that cannot be interrupted (gray), player cast with its latency zone (red), global cooldown (yellow) and cooldown bars."),
    ("tempobars_ticks", "Channels with tick marks. Passed ticks fade."), ("tempobars_options", "The page under Interface, AddOns."), ("tempobars_themes", "Royal Gold, Frostforged, Felfire, Dragonfire and Moonlit Grove.")],
  features=[
    ("Themes", "Five metal and gem styles with rounded corners, plus a plain one. The art was drawn for this addon."),
    ("Options page", "Theme, size, scale and every switch under Interface, AddOns. Cancel undoes the changes of that visit, but bars that you dragged stay where they are. Reset positions puts them back."),
    ("Sounds off", "Switch off the click sounds of the options page, and ReadyWatch's sound for a ready cooldown, from the same page or with /tempo sound."),
    ("Tick marks", "Lines on channeled spells show when each tick lands. Covers 18 class spells and bandages, yours and other players'. Haste and damage pushback are taken into account."),
    ("Latency time", "In milliseconds, in the bottom right corner of your cast bar. If a cast could not be timed, the game's own reading is used."),
    ("Player cast bar", "Spell name, icon, time left and total time. Supports casts and channels."),
    ("Latency zone", "Red section sized to the measured delay between sending the cast and the server starting it."),
    ("Pushback", "Shows time added to the cast in red, for example +0.5."),
    ("Target cast bar", "Turns gray when the cast cannot be interrupted."),
    ("Global cooldown", "Thin bar under the player cast bar."),
    ("Cooldown bars", "Spells and equipped items, soonest first. Abilities with identical timers share one bar."),
    ("Death knight runes", "Rune recharges are filtered out."),
    ("Moving", "Unlock, drag, and right-click a box to lock again. Sample bars show where everything goes. Cooldown bars stack upward in the lower half of the screen and downward in the upper half, so they stay on it. You can also choose the way."),
    ("Layout", "Three movable groups; adjustable width, scale, minimum cooldown and bar count.")],
  how="Latency zone width = bar width &times; (latency &divide; cast time). With 100 ms on a 3.0 s cast: 0.100 &divide; 3.0 = 3.3% of the bar. Any cooldown of 1.5 s or less is treated as the global cooldown.",
  commands=[("/tempo", "Open the options page"), ("/tempo theme gold, frost, fel, dragon, moon, plain", "Change the look"), ("/tempo unlock, lock", "Show or hide the drag boxes"), ("/tempo test", "Show sample bars for up to 15 s"),
    ("/tempo target, gcd, cooldowns, latency, ticks", "Toggle each part"), ("/tempo sound", "All sounds on or off"), ("/tempo grow auto, down, up", "Which way the cooldown bars stack"), ("/tempo blizzard", "Toggle hiding the default cast bar"),
    ("/tempo width 100-600", "Bar width (default 275)"), ("/tempo height 16-60", "Cast bar height (default 29); the other bars follow"), ("/tempo scale 0.5-3", "Scale (default 1)"),
    ("/tempo min 2-600", "Shortest cooldown shown, seconds (default 3)"), ("/tempo max 1-30", "Most bars shown (default 8)"), ("/tempo reset", "Restore defaults")],
  limits=["Pet abilities are not tracked.", "Set bonuses that lengthen Evocation or Arcane Missiles are not known to the addon, so their marks would be slightly off.", "Restoring the default cast bar needs /tempo blizzard and then /reload."],
  tests=pick(main, *range(1, 11), 12, 17, 18, 23) + pick(dk, 1, 2) + list(tempo.values()) + list(ticks.values())),
"MapReadout": dict(
  lead="Player and cursor coordinates on the world map, and your position on the minimap.",
  shots=[("mapreadout", "Coordinate bar along the bottom of the world map, and the minimap readout. Map art is a placeholder.")],
  features=[
    ("World map: player", "Your coordinates on the displayed map."),
    ("World map: cursor", "Coordinates under the mouse pointer."),
    ("Minimap readout", "Your position, updated 10 times per second."),
    ("Browsing protection", "The minimap value is held and grayed while you view another zone."),
    ("All map sizes", "Anchored to the map art, so it is designed to follow full-screen, quest and windowed views."),
    ("Share", "Puts your zone and coordinates in the chat box. Nothing is sent until you press Enter."),
    ("Precision", "0, 1 or 2 decimals.")],
  how="Coordinates are percentages of the zone map: x runs left to right and y runs top to bottom, each from 0 to 100.",
  commands=[("/coords minimap", "Toggle the minimap readout"), ("/coords worldmap", "Toggle the world map bar"),
    ("/coords decimals 0-2", "Precision (default 1)"), ("/coords share", "Put your location in the chat box")],
  limits=["Shows --, -- where the client reports no position, which includes most instances."],
  tests=pick(main, *range(24, 31))),
"ReadyWatch": dict(
  lead="Countdown numbers on your action bar buttons.",
  shots=[("readywatch", "Numbers on the action bar. Icons are placeholders, and the font is a stand-in for the game's Arial."), ("readywatch_options", "The page under Interface, AddOns."), ("readywatch_icons", "The optional pop-up and icon row, in the frame of the game's action buttons.")],
  features=[
    ("Numbers on your buttons", "Every ability on cooldown shows its time left, right on its action button."),
    ("Arial numbers", "Uses the game's own Arial with a thick black outline. Skurri, Morpheus and Friz are one command away."),
    ("Colors", "White above a minute, gold under a minute, red under 5 seconds with tenths under 3."),
    ("Fits the button", "Text size follows the button size, and longer times use smaller text."),
    ("All your bars", "The default bars, pet bar, stance bar and totem bar, plus Bartender4 and Dominos."),
    ("Ready sound", "Plays when a longer cooldown ends."),
    ("No clutter", "The global cooldown and death knight rune recharges get no number."),
    ("Options page", "Every setting under Interface, AddOns. Cancel puts everything back."),
    ("Icon row (optional)", "A row of icons for the longer cooldowns, off at first. It fills by itself or shows only what you pinned. While it is unlocked, drop a spell or item on it to pin it.")],
  how="When the game starts the dark sweep on an action button, the addon adds a number to that button. Settings from version 1 switch to numbers only the first time you log in.",
  commands=[("/rwatch", "Open the options page"), ("/rwatch numbers", "Turn the numbers on or off"), ("/rwatch font", "Next font: Arial, Skurri, Morpheus, Friz"), ("/rwatch text 50-160", "Number size, percent (default 100)"),
    ("/rwatch sound", "Turn the ready sound on or off"), ("/rwatch alert", "Turn the ready pop-up on or off (default off)"), ("/rwatch min 2-3600", "Shortest cooldown for the sound, the pop-up and the icon row, seconds (default 8)"),
    ("/rwatch icons", "Show or hide the separate icon row"), ("/rwatch pin, unpin, list", "Pins for the icon row"), ("/rwatch unlock, lock", "Move the icon row"), ("/rwatch size 16-96, row 1-24", "Icon size and icons per row"),
    ("/rwatch auto", "Icons for every longer cooldown, or only for pinned ones"), ("/rwatch test", "Show a sample pop-up and play the sound")],
  limits=["If OmniCC is installed, ReadyWatch adds no numbers, so you do not see two.", "Bars from addons other than Bartender4 and Dominos may not be recognized.",
    "Clients without the Arial font file use the standard game font."],
  tests=pick(watch, *range(1, 27)) + pick(watch_dk, 1, 2) + list(watch_page.values())),
"LodeMap": dict(
  lead="Every ore location in the game on the world map.",
  shots=[("lodemap", "Sholazar Basin. The positions are real, the map art is a placeholder.")],
  features=[
    ("Complete", "Every ore spawn from AzerothCore's database, in Classic, Outland and Northrend. No other addon is needed."),
    ("Colored dots", "One color for each ore, or item icons if you prefer."),
    ("Shared places", "Where one of several kinds can appear, the label names them all."),
    ("Your skill", "Kinds that are too hard for you are red, with the skill they need. They can be hidden."),
    ("Legend", "Counts for the zone. Click a kind to hide or show it."),
    ("Learns as you go", "Veins you mine are added, with how often you mined them."),
    ("Find", "Lists the best zones for one kind."),
    ("Options page", "Three switches under Interface, AddOns: show ore, only for your skill, and item icons."),
    ("With MapLayers", "Its menu on the map switches ore on and off. The legend goes away while they are off.")],
  how="AzerothCore's world coordinates are turned into map coordinates with the edges of each zone map. Places closer than 0.6% of the map's width are drawn as one.",
  commands=[("/lode find NAME", "The best zones, for example /lode find titanium"), ("/lode toggle", "Show or hide everything"), ("/lode skill", "Only what your skill is high enough for"),
    ("/lode icons", "Item icons or colored dots"), ("/lode size 3-24", "Their size"), ("/lode stats", "How many places are known")],
  limits=["The marks are places where ore can appear. They do not show whether something is there now.", "If your server has custom spawns, those are learned only as you gather.",
    "Marks appear on zone maps, not on continent maps or inside dungeons."],
  tests=list(node.values())),
"BloomMap": dict(
  lead="Every herb location in the game on the world map.",
  shots=[("bloommap", "Sholazar Basin. The positions are real, the map art is a placeholder.")],
  features=[
    ("Complete", "Every herb spawn from AzerothCore's database, in Classic, Outland and Northrend. No other addon is needed."),
    ("Herb icons", "Each herb's own icon, or colored dots if you prefer."),
    ("Shared places", "Where one of several kinds can appear, the label names them all."),
    ("Your skill", "Kinds that are too hard for you are red, with the skill they need. They can be hidden."),
    ("Legend", "Counts for the zone. Click a kind to hide or show it."),
    ("Learns as you go", "Herbs you pick are added, with how often you picked them."),
    ("Find", "Lists the best zones for one kind."),
    ("Options page", "Three switches under Interface, AddOns: show herbs, only for your skill, and item icons."),
    ("With MapLayers", "Its menu on the map switches herbs on and off. The legend goes away while they are off.")],
  how="AzerothCore's world coordinates are turned into map coordinates with the edges of each zone map. Places closer than 0.6% of the map's width are drawn as one.",
  commands=[("/bloom find NAME", "The best zones, for example /bloom find frost lotus"), ("/bloom toggle", "Show or hide everything"), ("/bloom skill", "Only what your skill is high enough for"),
    ("/bloom icons", "Item icons or colored dots"), ("/bloom size 3-24", "Their size"), ("/bloom stats", "How many places are known")],
  limits=["The marks are places where herbs can appear. They do not show whether something is there now.", "If your server has custom spawns, those are learned only as you gather.",
    "Marks appear on zone maps, not on continent maps or inside dungeons."],
  tests=list(node.values())),
"DungeonPin": dict(
  lead="A movable dungeon map that pins your position.",
  shots=[("dungeonpin_exact", "Exact mode: map, your arrow and party members. Map art is a placeholder."),
         ("dungeonpin_estimated", "Estimated mode: the path walked, your arrow, and the entrance in green."),
         ("dungeonpin_atlas", "Atlas mode: your pin on a map from the Atlas addon. The art shown is a placeholder, not an Atlas map."),
         ("dungeonpin_server", "Server mode: exact position, saved trail and group members, using the AzerothCore module.")],
  features=[
    ("Exact mode", "Uses the client's own instance map and your reported position, where the client has them."),
    ("Estimated mode", "Elsewhere, draws the path you walk and your distance from the entrance."),
    ("Server positions", "With the mod-dungeon-pin module on an AzerothCore server, positions are exact in every instance."),
    ("Saved trails", "With the module, walked areas are kept and fill in over time, with overlapping floors kept apart."),
    ("Atlas maps", "If the Atlas addon is installed, estimated mode uses its detailed map as the background."),
    ("Line up and correct", "Right-click your spot twice to line up the pin on an Atlas map, and once any time to correct drift."),
    ("Direction arrow", "Turns with your character."),
    ("Party and raid", "Class-colored dots in exact mode, and in every mode with the module."),
    ("Floors", "Switches map when you change floor."),
    ("Automatic", "Opens when you enter an instance and closes when you leave."),
    ("Movable window", "Adjustable width, transparency and trail range.")],
  how="Estimated mode adds up movement each frame: &Delta;x = &minus;sin(&theta;)&middot;v&middot;&Delta;t and &Delta;y = cos(&theta;)&middot;v&middot;&Delta;t, where v is speed in yards per second and &theta; is the direction of travel, counter-clockwise from north. Strafing and backpedaling are included. Error accumulates with distance. With the server module this estimate is replaced by the server's own coordinates.",
  commands=[("/dpin", "Show or hide the map (inside instances)"), ("/dpin auto", "Toggle opening automatically"),
    ("/dpin map next", "Show the next Atlas map that fits, such as an upper floor"), ("/dpin map NAME", "Choose an Atlas map by part of its name"),
    ("/dpin map clear, on, off", "Forget the pin placement, or turn Atlas maps on or off"),
    ("/dpin reset", "Clear the trail and start from your current spot. With the module, this also clears the saved trail of that instance"), ("/dpin width 200-1000", "Map width (default 420)"),
    ("/dpin alpha 0.2-1", "Transparency (default 0.9)"), ("/dpin range 30-400", "Yards shown to each side in estimated mode (default 80)")],
  limits=["Atlas is a separate addon and is not included. Its map names were not tested with this addon; use /dpin map NAME if the wrong map opens.",
    "On Atlas maps drawn in separate pieces, right-click your spot again when you enter a new piece.",
    "Estimated mode shows where you have walked, not walls or unexplored rooms.",
    "Without the server module, knockbacks, falls, teleports and running into walls add error, and overlapping floors are drawn on top of each other.",
    "Without the server module, /reload clears the trail and restarts it from your current spot.", "Works in dungeons and raids only."],
  tests=pick(pin, *range(1, 17)) + pick(atlas, *range(1, 28)) + pick(no_atlas, 1, 2) + pick(server, *range(1, 26))),
"ItemCode": dict(
  lead="Shows the item ID when you hover over an item.",
  shots=[("itemcode", "The added line at the bottom of an item tooltip. The item is a made-up sample.")],
  features=[
    ("Hover", "Adds an Item ID line to tooltips for items in bags, on your character, at vendors, in loot and elsewhere."),
    ("Chat links", "Also works on item links you click in chat."),
    ("Comparison tooltips", "Shows the ID of the equipped item being compared."),
    ("Lookup command", "Prints an item's ID in chat."),
    ("Toggle", "Turn the tooltip line on or off. The setting is saved.")],
  how="The ID is read from the item's own link. It is the same number as the entry column of item_template on an AzerothCore server, so it can be used in SQL and in the .additem command.",
  commands=[("/itemcode ITEM", "Print an ID. Shift-click an item to insert its link"), ("/itemcode toggle", "Turn the tooltip line on or off")],
  limits=["Looking up by typed name works only for items your client has already seen. Links always work.", "Shows item IDs only, not spell, NPC or quest IDs."],
  tests=pick(code, *range(1, 11))),
"IDLens": dict(
  lead="Shows NPC IDs in unit tooltips and quest IDs in the quest log and quest windows.",
  shots=[("idlens_npc", "NPC ID in a unit tooltip. The NPC is a made-up sample."),
         ("idlens_quest", "Quest ID on hover and after the quest title. The quests are made-up samples.")],
  features=[
    ("NPC tooltips", "Adds an NPC ID line when you hover over a creature or vehicle."),
    ("Quest log", "Shows the ID when you hover over a quest, and after the title in its details."),
    ("Quest windows", "Shows the ID after the title when you accept or turn in a quest."),
    ("Chat links", "Adds the ID to quest links you click in chat."),
    ("Chat commands", "Print your target's NPC ID or every quest ID in your log."),
    ("Toggles", "NPC and quest IDs can be turned off separately.")],
  how="A 3.3.5 creature GUID is 0xTTTTEEEEEECCCCCC in hexadecimal: type, NPC ID and spawn counter. For example, 0xF1300030390004D2 has NPC ID 0x003039 = 12345. On AzerothCore these IDs match creature_template.entry and quest_template.ID.",
  commands=[("/idlens target", "Print your target's NPC ID"), ("/idlens quests", "Print the ID of every quest listed in your log"),
    ("/idlens npc, quest", "Toggle NPC IDs or quest IDs")],
  limits=["Pets have no NPC ID in their GUID, so none is shown.",
    "When a quest is first offered, its ID appears only if the client provides GetQuestID, which was not confirmed for 3.3.5. After you accept it, the ID comes from your quest log.",
    "Quests under collapsed headers are not listed by /idlens quests."],
  tests=pick(ids, *range(1, 17))),
"SpellCode": dict(
  lead="Shows the spell ID in spell, buff and debuff tooltips.",
  shots=[("spellcode_spell", "Spell ID in a spell tooltip. The spell is a made-up sample."),
         ("spellcode_buff", "Spell ID in a buff tooltip. The buff is a made-up sample.")],
  features=[
    ("Spell tooltips", "Adds a Spell ID line in the spellbook and on action bars."),
    ("Buffs and debuffs", "Works on you, your target, focus, pet and party."),
    ("Chat links", "Adds the ID to spell and profession recipe links you click in chat."),
    ("Two-way lookup", "Find an ID from a spell, or a spell from its ID."),
    ("Aura list", "Prints the ID of every buff and debuff on your target, or on you."),
    ("Toggle", "Turn the tooltip line on or off. The setting is saved.")],
  how="Each rank of a spell has its own ID, so the number shown is for the exact rank in the tooltip. For buffs and debuffs it is the ID of the aura itself, which can differ from the spell that was cast.",
  commands=[("/spellcode SPELL", "Print an ID from a spell name or shift-clicked link"), ("/spellcode NUMBER", "Print the spell that has that ID"),
    ("/spellcode auras", "List buff and debuff IDs"), ("/spellcode toggle", "Turn the tooltip line on or off")],
  limits=["Looking up by name works only for spells your character knows. Links and IDs work for any spell.",
    "Talent, glyph, pet bar, stance bar and totem tooltips may not show an ID. This was not confirmed for 3.3.5."],
  tests=pick(spell, *range(1, 19))),
"ObjectCode": dict(
  lead="Shows game object IDs in tooltips for chests, veins, doors and other world objects.",
  shots=[("objectcode_exact", "One ID uses this name. The object is a made-up sample."),
         ("objectcode_shared", "Several IDs share this name. The object is a made-up sample.")],
  features=[
    ("Object tooltips", "Adds an Object ID line when you hover over a known object."),
    ("Exact ID by scan", "On AzerothCore with a GM account, a scan of nearby objects supplies real IDs."),
    ("Database export", "Loads every object name and ID from your own server, including custom objects."),
    ("pfQuest support", "Also uses object names from pfQuest if it is installed and enabled."),
    ("Shared names", "Shows how many IDs share a name instead of guessing."),
    ("Two-way lookup", "Find an ID from a name, or a name from an ID.")],
  how="The client gives addons an object's name but not its ID, so this addon looks the name up. A scan's result is used for 60 seconds, then the full list applies again. IDs match gameobject_template.entry on AzerothCore.",
  commands=[("/objectcode near YARDS", "Scan for objects, 1 to 100 yards (default 10). GM only"), ("/objectcode target", "Get the nearest object's ID. GM only"),
    ("/objectcode NAME or ID", "Look up an object"), ("/objectcode stats", "Count known names"), ("/objectcode toggle", "Turn the tooltip line on or off")],
  limits=["No object names are included. Export them from your server (the steps are in docs/object-names.md), use the scan, or install pfQuest.",
    "Many objects share a name. Even a scan lists several IDs if different objects with that name are nearby.",
    "Without GM rights, the near and target commands do nothing useful and may be said aloud in chat.",
    "Names must match your client's language."],
  tests=pick(obj, *range(1, 20))),
"StaffPanel": dict(
  lead="A window with buttons for every AzerothCore GM command.",
  shots=[("staffpanel_buttons", "My buttons: one click for common jobs. Yours to change."),
         ("staffpanel_commands", "A category, with .additem selected and its values typed in.")],
  features=[
    ("All 665 commands", "Every AzerothCore command, in 24 categories, each with a short description."),
    ("My buttons", "28 ready-made buttons, such as Fly on, Go to target and Bring target."),
    ("Your own buttons", "Save any command, with its values, as a button. Right-click a button to remove it."),
    ("Search", "Finds commands by name or by what they do."),
    ("Fill in values", "Shows what each command needs. One click adds your target's name; shift-clicking an item, spell or quest adds its ID."),
    ("On and Off", "Commands with an on/off switch get two buttons."),
    ("Second click", "Commands that delete things or stop the server ask you to click again."),
    ("Access filter", "Hide commands above your level: Player, Mod, GM or Admin.")],
  how="The panel types the command into chat for you, so it can do nothing your account is not allowed to do. In a saved button, %t stands for the selected player's name.",
  commands=[("/staff", "Open or close the panel"), ("/staff WORDS", "Open it and search, for example /staff teleport"),
    ("/staff center", "Put the window back in the middle"), ("/staff reset", "Restore the original buttons and window position")],
  limits=["Needs an account with GM rights. The server refuses commands above your level.",
    "If the server has AllowPlayerCommands turned off, a command from an account without rights is said aloud in chat. Do not type passwords into the panel on such an account.",
    "The list matches AzerothCore as of 28 December 2026. Other versions and other server software differ.",
    "The access levels shown are the defaults. Your server may have changed them."],
  tests=pick(staff, *range(1, 35))),
"CraftFinder": dict(
  lead="Every crafting recipe, with its materials and where to learn it.",
  shots=[("craftfinder_recipe", "Searching for Arcanite Bar, with Arcanite Reaper picked. Icons are placeholders."),
         ("craftfinder_tooltip", "The two lines added to an item tooltip.")],
  features=[
    ("3,502 recipes", "All 12 crafting professions, including the ones you do not have."),
    ("Search", "Finds recipes by name, by what they make or by any material."),
    ("Materials", "How many you need and how many are in your bags."),
    ("How many you can make", "Shown beside each recipe in blue, such as x2."),
    ("Skill colors", "Orange, yellow, green or gray for your own skill. Red means your skill is too low to learn it."),
    ("Where to learn it", "Trainers, vendors, drops, quests and discoveries."),
    ("Follow the materials", "Left-click a material to see how to make it. Right-click it to see everything that uses it."),
    ("Known recipes", "Recipes you know get a green plus sign. Filter by known, not known or can make now."),
    ("Item tooltips", "Shows which profession makes an item and how many recipes use it."),
    ("Chat links", "Shift-click a recipe to link it.")],
  how="The recipes come from the game's own spell data, and the sources from AzerothCore's database. To mark what you know, the addon reads your profession window when you open it, so open each one once per character.",
  commands=[("/craft", "Open or close the window"), ("/craft WORDS", "Search, for example /craft arcanite"),
    ("/craft ITEM LINK", "Show what makes or uses an item. Shift-click the item to add it"), ("/craft tips", "Turn the item tooltip lines on or off"),
    ("/craft forget", "Clear this character's known recipes"), ("/craft center", "Move the window back to the middle")],
  limits=["Recipe, material and place names are in English.", "Counts only what is in your bags, not the bank.",
    "A search or collapsed section in the profession window hides recipes from the addon. Clear it to have them all marked.",
    "Sources match AzerothCore as of 28 December 2026. Custom recipes and vendors on your server are not included.",
    "Recipes nobody can learn in AzerothCore are left out."],
  tests=pick(craft, *range(1, 38))),
"LootLedger": dict(
  lead="What every boss drops, with the chance, for each difficulty.",
  shots=[("lootledger_boss", "Freya on 25-player, showing the extra loot for leaving elders alive. Icons are placeholders."),
         ("lootledger_search", "Searching for reins."), ("lootledger_tooltip", "Drop lines in an item tooltip.")],
  features=[
    ("512 bosses", "78 dungeons, raids and other places, from Classic to Wrath, plus world bosses."),
    ("Drop chances", "The chance that at least one drops, for each item."),
    ("Difficulties", "Normal, Heroic, 10-player and 25-player loot, one click apart."),
    ("Hard modes", "Loot that needs a hard mode is labelled in orange."),
    ("Limits", "Faction, profession and quest limits are labelled in blue."),
    ("Opens where you are", "Jumps to your targeted boss, or to the dungeon you have just entered, at its difficulty."),
    ("Search", "Finds items, bosses and dungeons. Click a result to open its boss."),
    ("Quality filter", "Everything, or only green, blue or purple and better."),
    ("Item tooltips", "Shows the three likeliest bosses that drop the item."),
    ("Links and previews", "Shift-click links an item in chat. Ctrl-click tries it on.")],
  how="The chances were calculated from AzerothCore's loot tables with its own roll rules. They are the chance of seeing the item when the boss dies, not of winning it.",
  commands=[("/bossloot", "Open or close the window"), ("/bossloot WORDS", "Search, for example /bossloot ragnaros"),
    ("/bossloot ITEM LINK", "Show which bosses drop an item. Shift-click the item to add it"), ("/bossloot tips", "Turn the item tooltip lines on or off"),
    ("/bossloot center", "Move the window back to the middle")],
  limits=["Names are in English. On other clients, opening on your dungeon may not work, but targeting a boss does.",
    "Chances assume AzerothCore as of 28 December 2026 with all drop rates at 1. Custom loot and changed rates on your server are not included.",
    "Random green, gray and cloth drops shared with ordinary enemies are left out. They are in the boss loot spreadsheet.",
    "Icons for items the client has never seen may load late."],
  tests=pick(loot, *range(1, 40))),
"ShopFinder": dict(
  lead="What every vendor sells, where they are and what it costs.",
  shots=[("shopfinder_vendor", "One vendor's stock. Icons are placeholders."), ("shopfinder_item", "Everyone who sells one item, with your own zone first in green."),
         ("shopfinder_tooltip", "Vendor lines in an item tooltip.")],
  features=[
    ("2,018 vendors", "37,845 items for sale in 90 zones, cities and dungeons."),
    ("Prices", "In gold, silver and copper, with the stack size, such as 25c for 5."),
    ("Limited stock", "Shows how many the vendor has and how often they come back."),
    ("Who sells it", "Click an item to list every vendor who has it. Your own zone comes first, in green."),
    ("Special prices", "Honor, arena points, emblems and tokens are recorded when you visit a vendor. One visit fills in the same price everywhere."),
    ("Opens where you are", "Jumps to the vendor you are talking to or have targeted, or to your zone."),
    ("Search", "Finds items, vendors, their titles and places."),
    ("Filters", "Limited stock, gold only or special currency."),
    ("Item tooltips", "Shows how many vendors sell an item and its price, and names them if there are three or fewer."),
    ("Links and previews", "Shift-click links an item in chat. Ctrl-click tries it on.")],
  how="The list comes from AzerothCore's database. Special prices are stored in the game client, so the addon reads them from the vendor window when you open it and keeps them for all your characters.",
  commands=[("/shop", "Open or close the window"), ("/shop WORDS", "Search, for example /shop recipe"), ("/shop ITEM LINK", "Show who sells an item. Shift-click the item to add it"),
    ("/shop tips", "Turn the item tooltip lines on or off"), ("/shop forget", "Clear the recorded special prices"), ("/shop center", "Move the window back to the middle")],
  limits=["Prices are before reputation discounts.", "It does not say which faction a vendor serves.",
    "The landmark shown is the nearest graveyard, so it is a rough guide.",
    "Some vendors only appear during events. Most of those are under Other, in Not always there.",
    "Names are in English. On other clients, opening on your zone may not work, but targeting a vendor does.",
    "The list matches AzerothCore as of 28 December 2026. Custom vendors and prices on your server are not included."],
  tests=pick(shop, *range(1, 47))),
"RareFinder": dict(
  lead="Rare spawns by zone, with alerts, respawn timers and map pins.",
  shots=[("rarefinder_list", "The rares of one zone. Two have a timer or a recent sighting."), ("rarefinder_map", "The Storm Peaks. The positions are real, the map art is a placeholder.")],
  features=[
    ("479 rares", "1,101 spawn points, sorted by zone and level. A gold name and a + mean elite."),
    ("Nearby alert", "A message in the middle of the screen and a sound when a rare is close, at most once in 5 minutes for the same rare."),
    ("What it watches", "Your target, your mouse, your group's targets and enemy nameplates."),
    ("Respawn timer", "Starts when a rare dies near you and shows when it can be back, across all your characters."),
    ("Details", "Level, respawn time, nearest landmark, and when you last saw or killed it."),
    ("On the map from the start", "A white skull at every place a rare can appear, 391 rares in all. Point at one to pick out the same rare's other places. Green skulls are your own sightings."),
    ("Map button", "Hide rares or Show rares, at the bottom left of the world map, with the number in the zone. With MapLayers, the switch is in its menu instead."),
    ("Meow", "The alert is a cat's meow. A switch brings back the raid warning horn."),
    ("Search and filters", "By name or zone, near your level, or not on a timer."),
    ("GM shortcut", "Clicking a spawn point types the .go command into chat. You press Enter to use it.")],
  how="The list comes from AzerothCore's creature table. To place spawn points on the map, the addon uses the edges of each zone map, which are included.",
  commands=[("/rares", "Open or close the window"), ("/rares WORDS", "Search, for example /rares proto"), ("/rares alert, sound, pins, meow", "Turn each on or off"), ("/rares test", "Hear the alert"),
    ("/rares forget", "Clear sightings and timers"), ("/rares center", "Move the window back to the middle")],
  limits=["Press V to show enemy nameplates. Without them, a rare is noticed only when someone in your group targets it or you point at it.",
    "It does not scan beyond nameplate range.", "Timers count only kills you were close enough to see. Changed respawn rates on your server are not included.",
    "The other 88 rares have no place on a zone map: they are in dungeons, or appear only through events or scripts.", "In the window, zones come from the nearest landmark, so a rare near a border may be listed next door. The map is right.",
    "Names are in English. On other clients, nameplate alerts and opening on your zone may not work."],
  tests=pick(rare, *range(1, 35)) + pick(rare_map, *range(13)) + list(rare_pins.values())),
"QuestFinder": dict(
  lead="Where every quest starts, what it needs and where to turn it in.",
  shots=[("questfinder_list", "The quests of one zone, with one picked."), ("questfinder_areas", "Elwynn Forest with eight quests in the log. The areas are real, the map art is a placeholder.")],
  features=[
    ("8,775 quests", "Sorted by zone and level, with who starts and ends each one."),
    ("Objectives", "What to kill, use or collect, and where."),
    ("Map marks", "! where you can start a quest, ? where you can turn one in, and stars for the picked quest's objectives."),
    ("Quest areas", "Shades where to do every quest in your log, each in its own color, for 3,947 quests. A finished objective disappears. Point at an area for the quest and your progress."),
    ("Knows your progress", "Uses your level, race, class, quest log and finished quests to show what you can do now."),
    ("Quest chains", "Shows which quest comes first and what it leads to. Click one to open it."),
    ("Search", "By quest, quest giver or ID, or Shift-click a quest link."),
    ("Filters", "All quests, can do now, or not done yet."),
    ("Every zone", "Marks work at once in every zone, Silvermoon City and the Exodar included."),
    ("GM shortcut", "Right-click a quest giver's place to type the .go command into chat.")],
  how="The lists come from AzerothCore's database. Marks are placed with the edges of each zone map, which are included. In a zone without them, the addon works them out as you talk to quest givers.",
  commands=[("/quests", "Open or close the window"), ("/quests WORDS", "Search, for example /quests hogger"), ("/quests QUEST LINK", "Open a quest. Shift-click it to add the link"),
    ("/quests pins", "Turn the map marks on or off"), ("/quests areas", "Turn the shaded areas on or off"), ("/quests low", "Also mark low-level quests"), ("/quests forget", "Clear the maps it has learned"), ("/quests center", "Move the window back to the middle")],
  limits=["Areas show outdoor zones and cities, not dungeons or battlegrounds. Quests that only send you to someone have none.",
    "A small circle is an objective in a single place.",
    "1,098 quests have no known starting place, for example those started by an item or a script. They can still be searched.",
    "Objective places are the middle of the area, up to four for each objective.",
    "Reputation, profession and unusual conditions are not checked, so a few quests may be marked too early.",
    "Quests in a collapsed section of your quest log are not seen as active.", "Names are in English. Custom quests on your server are not included."],
  tests=pick(quest, *range(1, 49)) + list(t_areas.values())),
"PortFinder": dict(
  lead="Teleport to any place, doorway or graveyard. For GMs.",
  shots=[("portfinder_list", "The places of one zone, with one picked. The gold star marks a favorite.")],
  features=[
    ("2,819 destinations", "1,989 saved places, 276 doorways and 554 graveyards, sorted by zone, city and dungeon."),
    ("Go there", "One button, or a double-click on the list."),
    ("Go back", "Returns you to where you were before the last teleport."),
    ("Send others", "Send the selected player, or their whole group, to a saved place."),
    ("Favorites and recent", "Right-click a place to keep it. The last 40 you used are remembered."),
    ("Your own places", "Save where you stand under a name, and delete it again later."),
    ("Search", "By name, zone or landmark."),
    ("Map coordinates", "/ports 45 60 takes you to that point on the map of the zone you are in."),
    ("Map pins (optional)", "Places on the world map that you can click, where QuestFinder or RareFinder knows the map.")],
  how="The addon types AzerothCore's own commands for you: .teleport for saved places and .go xyz for doorways and graveyards. The server still decides what your account may do.",
  commands=[("/ports", "Open or close the window"), ("/ports WORDS", "Search, for example /ports dark portal"), ("/ports 45 60", "Go to map coordinates in your zone"),
    ("/ports back", "Go back to where you were"), ("/ports pins", "Turn the map pins on or off (default off)"), ("/ports center", "Move the window back to the middle")],
  limits=["Needs an account with GM rights. Without them, the commands may be said aloud in chat.",
    "Players can be sent only to saved places, not to doorways or graveyards.",
    "Places added or removed on your server by other people are not known to the addon.",
    "Teleporting straight into a dungeon can be refused or can start a new copy. Turning on .gm on first helps.",
    "Zones come from the nearest landmark, so a place near a border may be listed next door. Names are in English."],
  tests=pick(port, *range(1, 50))),
"EventBoard": dict(
  lead="World events: what is on now, what is next and what it brings.",
  shots=[("eventboard_now", "What is on, with Winter Veil picked."), ("eventboard_soon", "What is coming up in the next 60 days.")],
  features=[
    ("182 events", "Holidays, battleground weeks, fishing contests, small events, arena seasons and story events."),
    ("On now", "Everything running, with the time left."),
    ("Coming up", "Holidays, battleground weeks and contests in the next 60 days."),
    ("Dates", "When each event ends and its next three starts, through 2030."),
    ("What it brings", "Visiting vendors and quest givers, and every quest, with its zone."),
    ("Quest links", "Click a quest to open it in QuestFinder, if you have it."),
    ("Favorites", "Right-click an event to get a reminder 10 minutes before it starts."),
    ("Message at login", "Names the holidays and battleground weeks that are on."),
    ("For GMs", "Ask the server what is running, and start or stop an event. Starting and stopping need a second click.")],
  how="Times follow AzerothCore's schedule and the server's clock. The holiday dates were printed by AzerothCore's own calendar code, so they match how the server works them out. When a GM asks the server, its answer is used for the next 10 minutes instead.",
  commands=[("/events", "Open or close the window"), ("/events WORDS", "Search events and their quests, for example /events brewfest"), ("/events ask", "Ask the server what is running. GM only"),
    ("/events login", "Turn the message at login on or off"), ("/events center", "Move the window back to the middle")],
  limits=["Holidays are shown as starting at midnight. The real hour is in a game file this addon does not have, so a start or end can be some hours off.",
    "Timed events can be an hour off during daylight saving time.",
    "Events started by hand or changed on your server are known only after asking the server.",
    "Darkmoon Faire and Brewfest setting-up times follow the notes in AzerothCore's code.",
    "The schedule matches AzerothCore as of 28 December 2026. Older versions used fixed dates, which can differ."],
  tests=pick(event, *range(1, 44))),
}

DOCS['ItemGiver'] = dict(
  lead='Find any of 39,289 items and give it to a player.',
  shots=[('itemgiver', 'A search, with one item picked. Icons are placeholders.')],
  features=[
    ('Search', 'By name, type, slot, quality or ID, for example epic plate head.'),
    ('Quality filter', 'Any quality, only orange, or green, blue or purple and better.'),
    ('Give', 'To yourself, your target or your whole group. The whole group needs a second click.'),
    ('Mail', 'Also works for players who are offline.'),
    ('Take back', 'Removes the last gift again, after a second click.'),
    ('Favorites and recent', 'Keeps what you give often.'),
    ('Links and previews', 'Shift-click links an item in chat. Ctrl-click tries it on.')],
  how='Sends .additem NAME ID COUNT or .send items. The name is always included, so an item never goes to the wrong target.',
  commands=[
    ('/give', 'Open the window'),
    ('/give WORDS or ITEM', 'Search, or open a shift-clicked item'),
    ('/give center', 'Center the window')],
  limits=[
    'Needs a GM account.',
    'Items added directly need the player online with bag space. Mail does not.',
    'From 1 to 10,000 at a time. A letter holds at most 12 stacks.'],
  tests=list(t_itemgiver.values()))
DOCS['PlayerCard'] = dict(
  lead="One player's details, with buttons to help them.",
  shots=[('playercard', 'A made-up player.')],
  features=[
    ('Card', 'Level, race, class, guild, health and average item level.'),
    ("Server's answer", 'Shows what .pinfo says. Email and IP address are left out unless you turn them on.'),
    ('Buttons', 'Go to, bring, send back, revive, repair, freeze, end combat, reset talents and more.'),
    ('Fields', 'Set level, mail gold, teleport and message.'),
    ('Second click', 'For level, gold, talents and disconnecting.'),
    ('Recent players', 'The last 8 you opened, one click away.')],
  how='Reads the system messages that follow .pinfo for 3 seconds.',
  commands=[
    ('/card', 'Open for your target'),
    ('/card NAME', 'Open by name'),
    ('/card follow', 'Follow whoever you target, while the window is open'),
    ('/card private', 'Show or hide email and IP address'),
    ('/card center', 'Move the window back to the middle')],
  limits=[
    'Needs a GM account.',
    'Clear cooldowns works only on your target.',
    'Freeze acts on a creature instead if you have one targeted.'],
  tests=list(t_playercard.values()))
DOCS['EventHost'] = dict(
  lead='Run a small event: gather, announce, roll and hand out prizes.',
  shots=[('eventhost', 'A made-up event.')],
  features=[
    ('Player list', 'Add your group or type names, and check who takes part.'),
    ('Everyone at once', 'Bring, send back, revive, repair, freeze, unfreeze, end combat and invite. Bring, send back and freeze need a second click.'),
    ('Talk', 'To the whole server, the middle of the screen or your group.'),
    ('Countdowns', 'From 5, 10, 30 or 60.'),
    ('Winners', 'A /roll contest of 20 seconds, where the first /roll of 1 to 100 counts, or a random pick.'),
    ('Prizes', 'Items and gold by mail, after a second click.')],
  how="Commands go out 0.35 seconds apart so the server's chat limit is not hit. Stop everything cancels those still waiting.",
  commands=[
    ('/host', 'Open the window'),
    ('/host stop', 'Stop countdowns, rolls and waiting commands'),
    ('/host center', 'Move the window back to the middle')],
  limits=[
    'Needs a GM account.',
    'A prize is 1 to 1,000 of an item and up to 100,000 gold.',
    'Anyone nearby who rolls can win the contest. Someone who is not in the list gets no prize by mail, so add everybody first.',
    'Freeze acts on a creature instead if you have one targeted.'],
  tests=list(t_eventhost.values()))
DOCS['AltTracker'] = dict(
  lead='Gold, items, professions and lockouts of all your characters on a realm.',
  shots=[('alttracker', 'Made-up characters.')],
  features=[
    ('Characters', 'Level, place, gold and rested experience, with a total.'),
    ('Items', 'Everything you own, searchable.'),
    ('Tooltips', 'Who has an item, in bags, bank or worn. At most 6 characters are listed.'),
    ('Professions', 'Skill of every character.'),
    ('Lockouts', 'Saved dungeons and raids, with the time left.')],
  how='Each character is recorded while you play it. Rested experience since then is worked out: 5% of a level per 8 hours in an inn or city, a quarter of that elsewhere.',
  commands=[
    ('/alts', 'Open the window'),
    ('/alts WORDS', 'Find an item'),
    ('/alts forget NAME', 'Remove a character. Type it twice within 5 seconds'),
    ('/alts tips', 'Turn tooltip lines on or off'),
    ('/alts center', 'Move the window back to the middle')],
  limits=[
    'It shows only the characters of the realm you are playing on. Those of other realms are kept and show up there.',
    'Log in to each character once, and open its bank once.',
    'Mail, auctions and guild banks are not included.',
    'Altoholic does similar things and more, so you may not need both.'],
  tests=list(t_alttracker.values()))
DOCS['StepOut'] = dict(
  lead='A large warning when you stand in something that hurts.',
  shots=[('stepout', 'The warning, with the third hit of a void zone.')],
  features=[
    ('Step out!', 'Shows what is hurting you, how often it hit and for how much, until you are out of it.'),
    ('478 known effects', 'Void zones, fire on the ground, poison clouds, Blizzard, Consecration, Death and Decay, Defile, whirlwinds and more, in all sizes.'),
    ('Lava, slime and fire', 'Also those that belong to the landscape.'),
    ('Sound', 'With the first hit, and every 2 seconds while you stay. It can be turned off, and the warning still shows.'),
    ('Red edge', 'The screen glows red around the edge. It can be turned off, too.'),
    ('Size', 'From 50 to 200 percent, with a slider on the options page.'),
    ('Your own list', 'Ignore what bothers you, or add an attack by its name.'),
    ('Guessing', 'Off at first. Also warns about unknown attacks that hit three times at the same pace without a debuff.')],
  how='The effects come from the spell table of the game and the scripts of AzerothCore: areas that a spell leaves on the ground, creatures nobody can fight that hurt all around them, and whirlwinds. Areas wider than 40 yards are left out.',
  commands=[
    ('/stepout', 'Open the options page'),
    ('/stepout test', 'Show an example'),
    ('/stepout sound', 'Sound on or off'),
    ('/stepout flash', 'Red edge on or off'),
    ('/stepout lava', 'Lava, slime and fire on or off'),
    ('/stepout guess', 'Guessing on or off'),
    ('/stepout ignore', 'No more warnings about the last one'),
    ('/stepout ignore NAME', 'The same for any attack. Again to undo it'),
    ('/stepout add NAME', 'Warn about this attack, too. Again to undo it'),
    ('/stepout list', 'What you added and ignored'),
    ('/stepout unlock, lock', 'Move the warning'),
    ('/stepout center', 'Back to where it was')],
  limits=[
    'The warning comes with the first hit. The game does not tell addons where something lies on the ground.',
    'It cannot tell which way is out.',
    'A tank sometimes has to stay in, for example in a whirlwind. Ignore it by its name then.'],
  tests=list(t_step.values()))
DOCS['KickWatch'] = dict(
  lead='Shows when to interrupt your focus or target.',
  shots=[('kickwatch', 'A test cast.')],
  features=[
    ('Large cast bar', 'For your focus, or your target if your focus is not casting.'),
    ('Colors', 'Green: now. Orange: your interrupt is not ready. Gray: cannot be interrupted.'),
    ('Your cooldown', 'Counts down to your interrupt.'),
    ('Sound', 'Once per cast you can stop in time.'),
    ('Group message', 'Optional: says what you interrupted.'),
    ('Size', 'From 50 to 200 percent, with a slider on the options page.')],
  how="Uses the interrupts your class knows, including the felhunter's Spell Lock.",
  commands=[
    ('/kw', 'Open the options page'),
    ('/kw test', 'Show a sample'),
    ('/kw unlock, lock', 'Move the bar'),
    ('/kw target, sound, announce', 'Turn each on or off'),
    ('/kw center', 'Move the bar back to the middle')],
  limits=[
    'An addon cannot cast for you. Use a macro such as /cast [@focus] Pummel.',
    'Stuns are offered for druids and paladins, but bosses are immune to them.'],
  tests=list(t_kickwatch.values()))
DOCS['PullCheck'] = dict(
  lead='Is your group ready for the boss?',
  shots=[('pullcheck', 'A made-up group.')],
  features=[
    ('Problems first', 'Dead, offline, far away, health below 85% or mana below 75%, missing buffs, and buffs that end within 2 minutes.'),
    ('Fair', 'Only misses buffs someone in the group can cast.'),
    ('Food and flasks', 'Food on, flasks off at first. For a flask, two elixirs count as well.'),
    ('Durability', 'Yours, and that of others who have PullCheck. Below 35% is a problem.'),
    ('Opens by itself', 'On a ready check, or when you target a boss. Closes when the fight starts.'),
    ('Ready check', 'Starts the game\'s ready check and shows who answered what. If you cannot start one, it says why.'),
    ('Tell the group', 'Posts the problems to the group, at most 5 lines.')],
  how='Buffs count whichever version was cast, single or group.',
  commands=[
    ('/pullcheck', 'Open or close'),
    ('/pullcheck food, flask', 'Turn each check on or off'),
    ('/pullcheck auto, boss', 'Turn opening by itself on or off'),
    ('/pullcheck ready', 'Start a ready check'),
    ('/pullcheck tell', 'Post the problems'),
    ('/pullcheck center', 'Move the window back to the middle')],
  limits=[
    'Warrior shouts and paladin auras are not checked.',
    'Only the group leader, and assistants in a raid, can start a ready check and see the answers. That is a rule of the game.'],
  tests=list(t_pullcheck.values()))
DOCS['RepPlanner'] = dict(
  lead='What gives reputation with each faction, and how much is left.',
  shots=[('repplanner', 'Made-up standings.')],
  features=[
    ('Standing', 'Every faction, with your progress.'),
    ('Goal', 'Friendly, Honored, Revered or Exalted.'),
    ('Enemies', 'How many kills you need, and where killing stops helping.'),
    ('Quests', 'Dailies and repeatables with a count, and one-time quests you have not done. Click one to open it in QuestFinder, if you have it.'),
    ("Your server's rate", 'Set it on the options page from 1 to 10, or by command up to 100.')],
  how='Kills or quests needed = reputation left &divide; reputation each, rounded up. Humans get 10% more.',
  commands=[
    ('/rep', 'Open the window'),
    ('/rep NAME', 'Find a faction'),
    ('/rep rate NUMBER', "Your server's reputation rate"),
    ('/rep known', 'List only factions you have met'),
    ('/rep center', 'Move the window back to the middle')],
  limits=[
    'Low-level enemies and quests give less than shown.',
    "Reputation shared between a side's cities is not counted.",
    'English clients only, because factions are matched by name.'],
  tests=list(t_repplanner.values()))
DOCS['DungeonGuide'] = dict(
  lead='Every boss with a picture, its spells and their timers. Plus loot, quests, entry rules and lockouts of every dungeon and raid.',
  shots=[('dungeonguide_boss', 'A boss: the creature on the left, its spells and when it casts them on the right. The game draws the creature.'), ('dungeonguide', 'Its loot. Icons are placeholders.')],
  features=[
    ('74 places', 'From Ragefire Chasm to the Ruby Sanctum.'),
    ('Boss page', 'The creature as the game draws it, which you can turn and zoom, with its level and health.'),
    ('Spells', 'What each one does, whether it can be interrupted, and if it is magic, a curse, poison or disease. Click one to fold it up, Shift-click to link it.'),
    ('Timers', 'When it comes first and how often after that, or at which health. Also who it is aimed at, where that is known.'),
    ('Adds', 'The creatures of the fight and their spells. Click one to see it.'),
    ('Difficulties', 'Health and spells change with the difficulty you choose.'),
    ('Entry rules', 'Entrance, level, item level, and quests or keys needed.'),
    ('Loot', 'Green and better gear for each boss and difficulty, with chances.'),
    ('Quests', 'For your side, marked if done or in your log.'),
    ('Lockouts', 'Marks places you are saved to, with the time left.'),
    ('Opens where you are', 'Shows the dungeon you are in, and the boss you have targeted.')],
  how='Timers are read from the scripts that run the bosses in AzerothCore, and texts and numbers from the spell table of the game. Loot and quests come from the same data as LootLedger and QuestFinder. Click a quest to open it in QuestFinder.',
  commands=[
    ('/dungeon', 'Open the window'),
    ('/dungeon NAME', 'Open a place, or search'),
    ('/dungeon center', 'Center the window')],
  limits=[
    'No tactics: it says what a boss does, not what to do about it.',
    'A timer is the earliest time. A boss that is busy casts later. No fixed time means that something else sets the spell off.',
    'Your server may differ if you changed its boss scripts or use a different version.',
    'Three events have no boss page: chess, the gunship and the tribute chest.',
    'Recipes, mounts and other non-gear loot are in LootLedger.'],
  tests=list(t_dungeonguide.values()))
DOCS["FightMeter"] = dict(
  lead="Damage, healing and damage taken for each fight and the whole instance, with a graph over time.",
  shots=[("fightmeter", "The small meter, and the spells of the player under the mouse. A made-up fight."), ("fightmeter_menu", "Right-click the meter for every measurement."), ("fightmeter_fights", "Click the Fight button for your fights."), ("fightmeter_group", "Everyone over time. The skull marks a death."),
         ("fightmeter_player", "One player, colored by spell."), ("fightmeter_both", "Damage done above the line and damage taken below it, here for the tank."), ("fightmeter_deaths", "The last seconds before a death."), ("fightmeter_uptime", "How long each effect stayed up."), ("fightmeter_instance", "The whole instance: one bar for each fight.")],
  features=[
    ("Small meter", "Everyone in your group, the most first, with the full total, and per second and share to one decimal."),
    ("Spells", "Point at a name to see which spells did it, with critical hits. Pets and totems count for their owner."),
    ("Right-click menu", "Right-click anywhere on the meter to choose from 25 measurements, everything that Recount has and more."),
    ("Fight or instance", "The Fight button lists everything since you entered, the last fight, and your earlier fights with their times."),
    ("Healing", "Real healing, with overhealing shown apart."),
    ("Damage taken", "Which enemy and attack hit each player."),
    ("Report", "To party or raid chat. Right-click the button for guild, say, a whisper to your target or only you. Shift-click a name to report that player's spells."),
    ("DPS like Recount", "Time is counted the way Recount does it, so that both show the same. You can switch back to the length of the fight. The title then says \"fight time\"."),
    ("The math", "Point at a name: damage, the seconds it is divided by, and the result."),
    ("Resize it", "Drag a bottom corner. The corner across from it stays in place. Locking the meter hides the corners."),
    ("Absorbs", "Who saved how much with shields such as Power Word: Shield."),
    ("Friendly fire, dispels, resurrections, broken crowd control, DoT and HoT uptime, power gained", "Each with what is behind it."),
    ("Options page", "The gear on the meter opens it: 3 to 15 names, the width, 60 to 180 percent in size, 3 to 15 lines in a report, and where a report goes."),
    ("Where to count", "Switch off counting outside, in dungeons or in battlegrounds, or keep only boss fights."),
    ("Graph", "Stacked bars over time, by player or by spell. Point at a bar for the details."),
    ("Done and taken", "Damage done goes up and damage taken goes down, on the same scale."),
    ("Deaths", "The hits and heals of the last 10 seconds, with health."),
    ("Activity", "How much of the fight each player was acting."),
    ("Interrupts and dispels", "Who stopped what, and which casts got through."),
    ("Avoidable damage", "Right-click an attack under Taken to mark it. It then counts for every fight and character."),
    ("Effect uptime", "How long each buff and debuff was up on at least one target."),
    ("Misses", "Missed, dodged, parried and resisted attacks, and what lowers them."),
    ("Healing taken", "Who needed healing, and from whom."),
    ("Personal bests", "Your best damage and healing on each boss you killed, by difficulty."),
    ("History", "The last 20 fights. Bosses are kept the longest.")],
  how="Per second = total &divide; active time. As in Recount, every action adds the time since the one before it, at most 3.5 seconds, and the first one adds 3.5. With /meter recount off it is total &divide; length of the fight, from the first hit to the last. Damage and healing taken always use the length. Misses, resisted ticks and useful heals are actions, too. Pets have a time of their own, and the longest one counts. A fight ends once nobody in the group is in combat. For activity, each action counts as 3 seconds, or until the cast is over.",
  commands=[("/meter", "Show or hide the small meter"), ("/meter graph", "Open the graph"), ("/meter report", "Report what the meter shows"),
    ("/meter damage, healing, taken", "Choose what to show"), ("/meter both", "Graph of damage done and taken"), ("/meter fight, instance", "Last fight or the whole instance"), ("/meter healed, avoidable, deaths, activity, interrupts, uptime, misses, bests", "The other measurements"), ("/meter dps, friendly, absorbs, overheal, dots, hots, dispels, dispelled, ress, ccbreak, mana, energy, rage, runic", "What Recount measures as well"), ("/meter recount", "Count time like Recount, or over the length of the fight"), ("/meter outside, dungeons, pvp, bossonly, askgroup", "Where to count, which fights to keep, and whether to ask about clearing in a new group"), ("/meter lock, center", "Lock it, or bring it back"), ("/meter reset", "Clear all numbers")],
  limits=["Casts that got through are only counted while someone in the group targets that enemy, because the game does not say otherwise whether a cast can be interrupted.",
    "Health before a death is the last value your game knew, so it can be one hit behind.", "Bosses that give up instead of dying set no personal best.",
    "Absorbs are estimated: the 3.3.5a combat log does not say whose shield took the damage. They are not part of healing.",
    "Power gained counts only spells and effects, not normal regeneration or rage from hits.",
    "Personal bests still use the length of the fight.",
    "Damage includes the part beyond an enemy's last health.", "Only what happens near you is in the combat log, so far-away group members can be too low.",
    "Recount drops fights shorter than 3 seconds from its list of fights. FightMeter keeps them."],
  tests=list(t_fightmeter.values()) + list(t_fightmeter_more.values()) + list(t_fightmeter_menus.values()) + list(t_fightmeter_dps.values()))
DOCS["MapLayers"] = dict(
  lead="Services, trainers, dungeon entrances and more on the world map, with one menu for every map addon.",
  shots=[("maplayers", "Tanaris with the menu open. The positions are real; the map art and icons are placeholders.")],
  features=[
    ("Services", "Flight masters, innkeepers, mailboxes, repair, banks, auctioneers and stables."),
    ("Trainers", "Class trainers and weapon masters, and profession trainers. Only those that are of use to you, unless you want all."),
    ("Dungeon entrances", "The doors of 73 dungeons and raids, with the level needed. Click one to open it in DungeonGuide."),
    ("Fishing pools, forges and anvils", "Where each kind of pool can appear, and where to craft."),
    ("Chests", "900 places where chests can appear. Those you open are ticked off."),
    ("One menu", "Also switches LodeMap, BloomMap, RareFinder, QuestFinder with its quest areas, the notes of PartyPins, PortFinder and MapReadout, if you have them."),
    ("Clear the map", "Turns everything off at once, and brings back exactly what was on."),
    ("Your side", "The other side's services are left out, unless you turn them on."),
    ("Icon size", "From 8 to 24, with a slider on the options page.")],
  how="Positions come from AzerothCore's database and the edges of each zone map. An entrance at a border is shown on every zone map that covers it.",
  commands=[("/layers", "Open the map with the menu"), ("/layers side", "Show or leave out the other side"), ("/layers mine", "Only useful trainers, or all"),
    ("/layers NAME", "Switch one layer: flight, inn, mail, repair, bank, auction, stable, class, profession, door, fish, craft or chest"), ("/layers forget", "Untick all chests")],
  limits=["Chests and pools mark places where they can appear, not whether one is there now. A chest you opened can come back.",
    "Blackwing Lair has no entrance marked, because its door is inside Blackrock Spire.", "The Ruins of Ahn'Qiraj are just past the edge of the Silithus map, so they are marked at its edge.", "Services that only exist during an event are left out.",
    "Marks appear on zone and city maps, not on continent maps."],
  tests=list(t_maplayers.values()))
DOCS["PartyPins"] = dict(
  lead="Notes on the world map that your group or guild sees too.",
  shots=[("partypins_map", "Westfall with four notes, one of them being changed. Map art and icons are placeholders."), ("partypins_list", "The list of all notes.")],
  features=[
    ("Add a note", "Ctrl-click the world map, type a few words and pick one of eight icons. Or type /pins here and your text to pin where you stand."),
    ("Your group sees it", "At once, with a message and a sound. Friends who were offline get it when you next group up."),
    ("Choose who", "Your group, your guild, or only you."),
    ("Yours stay yours", "Only you can change or remove your notes. When you do, it happens on everybody's map."),
    ("Hide", "Right-click another player's note to hide it on your own map."),
    ("All your characters", "Your other characters on the account have your notes too."),
    ("List", "Search all notes, filter them by zone or writer, and click one to see it on the map.")],
  how="The addon sends short hidden messages over the party, raid and guild channels. When you meet, both sides send their notes, so everybody ends up with the same ones.",
  commands=[("/pins", "Open or close the list"), ("/pins here TEXT", "Pin where you stand"), ("/pins sync", "Ask everybody for their notes"), ("/pins unhide", "Bring hidden notes back"),
    ("/pins clear", "Remove all notes from other players on your side"), ("/pins shown, alert, guild", "Switch notes on the map, messages, or guild notes"), ("/pins center", "Move the window back to the middle")],
  limits=["Everybody who should see notes needs the addon.", "A note for your group goes to everybody you group with who has the addon, also later on. Remove it or set it to Only me if that is not wanted.",
    "Notes only travel while both players are online together.", "Up to 60 notes for each player, with up to 120 letters each.", "Nothing is sent in battlegrounds.",
    "The server must allow addon messages. AzerothCore does, unless AddonChannel is set to 0."],
  tests=list(t_pins.values()))
DOCS["BestInSlot"] = dict(
  lead="The best whole set of gear for your class, role and level, after a guide's stat priorities. With upgrades for every slot, and what each stat does.",
  shots=[("bestinslot", "A Fury warrior getting ready for the Ruby Sanctum, with 10-player loot. Icons and the figure are placeholders."), ("bestinslot_priorities", "Priorities: the guide's order for a level 80 Fury warrior, with its goals in yellow."), ("bestinslot_upgrades", "Upgrades: better rings from outside raids, and how much everything you wear gains."), ("bestinslot_stats", "Stats and formulas, with made-up gear."), ("bestinslot_menu", "Click a button with an arrow for all choices at once."), ("bestinslot_totals", "The totals of the same set."), ("bestinslot_gems", "The gems and enchants for the same set.")],
  features=[
    ("Stat priorities", "The best set follows the order of a stat guide for your spec at level 60, 70 and 80, with its goals: for example 9% spell hit for a mage at 60, or 325 haste for a priest at 80. Goals at the top of the list come first. Priorities shows the order, what the set has and what you have."),
    ("Goals in the guide", "Weapon skill 308 counts as 8 expertise, because this client has weapon skill as expertise. Defense 140 and 490 are 440, 490 and 540 in the character window. Health and armor of tanks at 60 are without buffs. Hit from your talents counts toward the goal."),
    ("Upgrades", "The best pieces for one slot against the one you wear, or the best one for every slot. The number is how much better everything you wear gets, so hit past the cap adds nothing. Choose where the gear may come from, such as Small group without raids, and how many levels ahead."),
    ("Tooltips", "The same number on any item you point at."),
    ("Stats and formulas", "A page with every rating, main stat and chance to hit or be hit, each with its formula and your own values. Type an amount to see what that much more would give you."),
    ("Like the character screen", "Your own character wears the set, with the slots around it. Drag to turn it. A check marks pieces you already wear."),
    ("The whole set at once", "Gear, gems and enchants for all 17 slots are chosen together, because the best helmet depends on what the other pieces already give."),
    ("Gems", "Fills every socket, with the socket bonus where it pays, and gives the meta gem the colors it needs."),
    ("Enchants", "The best one for each slot, with who makes or sells it. Enchants and gems of a profession are used if you have it."),
    ("Role and spec", "Damage, healing or tank, with the stats and weapons of every spec."),
    ("Getting ready for a raid", "At level 60, 70 and 80 you choose the raid you want to enter. The set uses only what you can have before it: loot of earlier raids, and other gear that was released by then. At level 80 you also choose raid sizes."),
    ("Caps first", "Sets are built for raid bosses. Defense comes first for tanks, then hit, then expertise, and each stops counting that much at its cap. Up to level 60 expertise counts only where the guide asks for weapon skill. Switch to Caps by value to weigh them like other stats."),
    ("Limits", "Haste of casters and healers counts less once casts and the global cooldown reach 1 second, and crit once white hits can't crit more often. For tanks expertise stops once bosses can't parry, and block once every attack is avoided or blocked. Totals shows them, and what dodge and parry come to."),
    ("Original items", "On a server with the module Individual Progression, items of level 60 and 70 have the stats and sources they once had. The addon asks the server and then uses that list, with level 60 Naxxramas as a raid."),
    ("Your talents", "The hit, expertise and defense you still need, and what each stat is worth, follow the talents your character has. For another spec, or a plan for a later level, it takes the usual ones."),
    ("World drops", "Rare drops from anywhere in the world are left out at first, because you cannot plan for them. The World drops button counts them too, and shows whether they are on."),
    ("Totals", "Every stat of the whole set together, with gems, socket bonuses and enchants, and how far each cap is reached."),
    ("Leveling", "Below the level caps it uses what your level can wear, without raids. You can also plan ahead for 60, 70 or 80."),
    ("Items for a slot", "Click a slot for its other choices and what each would cost the whole set. For weapons that is every kind your class can use, one-handers with the best piece for the other hand. Hunters are never offered weapons with spell power."),
    ("Where to go", "The dungeons, raids and vendors that have the pieces you miss, most pieces first. Where you already have one of the top 3 pieces, the best one is listed below as an optional upgrade."),
    ("Tier sets", "Ask for 2 or 4 pieces of a tier set, placed where they cost the least."),
    ("Trinkets", "Effects that come and go count with their average over time. Armor penetration past the cap while one lasts is not counted."),
    ("Leave out", "Right-click a piece you do not want or cannot get, and the set is built again.")],
  how="Each stat has a weight for each spec. With Guide on, the default, it comes from the place in the guide: each place counts 80% of the one before it, for the same share of an item, and goals at the top count 3 times until they are reached. With Guide off it is the weight of Wowhead's scales for 3.3.5. A set's score is the sum. The addon proves a limit that no set can pass and then improves its own set toward it. In tests with Guide off the result was on average within 0.1% of that limit, and at worst 1.1%. With Guide on the limit is less exact where several goals pull at once: 12% above the set at worst, for a level 70 Blood tank. A wider search for that set found only 0.16% more.",
  commands=[("/bis", "Open or close the window"), ("/gear, /bis upgrades", "Better gear for each slot. All other /bis commands work with /gear too"), ("/stats, /bis stats", "Stats and formulas"), ("/stats front", "Attacks from the front or from behind"), ("/bis guide", "Follow the stat priorities of the guide, or the built-in weights"), ("/bis tips", "The line in item tooltips, on or off"), ("/bis crafted, tokens, world", "Count crafted gear, gear for emblems, or rare world drops"), ("/bis caps", "Defense, hit and expertise caps first, or by value"), ("/bis era", "At level 60 and 70: only gear of that expansion, or newer too"),
    ("/bis unskip", "Bring back pieces you left out"), ("/bis items", "Which items it uses: add auto, original or standard to change it"), ("/bis ranks", "Gear that needs a PvP rank, on or off"), ("/bis weights", "Show the stat weights"), ("/bis weight STAT NUMBER", "Change one"), ("/bis hit PERCENT", "Hit you get from talents and group, in place of what the addon reads: a whole number, at most 17"),
    ("/bis haste PERCENT, crit PERCENT", "Haste or crit that your group gives you, for their limits"),
    ("/bis weights reset", "Back to the original weights"), ("/bis center", "Move the window back to the middle")],
  limits=["It includes the former addons GearGuide and StatSmith. Delete their folders from AddOns, or two addons answer /gear and /stats. Weights set in GearGuide do not come along.",
    "An order is not a simulation. How much a place counts is a choice of this addon, and the guide has no list for a Blood death knight that deals damage. It has none for death knights below level 71 either, who use their level 80 list.",
    "The level 80 lists leave out spell power for Holy paladins and attack power for Arms warriors, so these count less than the last stat of the list. Change that with /bis weight.",
    "The guide's spell hit at level 60, 9% for mages and 5% for shadow priests, is less than the game needs. Spells still miss sometimes.",
    " A simulation of your own character can give a somewhat different order.",
    "Early at level 60 there is not enough gear for some caps. A tank gets 404 of the 440 defense (157 of 210 rating) before Molten Core, and some casters stay below the hit cap.",
    "Tanks put survival before hit, so they are often below the hit cap.",
    "Crafted gear that binds to its maker is offered only with that profession. The addon cannot see a specialty, such as swordsmith.",
    "Set bonuses and damage effects are not counted. Weapon speed counts only where the guide asks for slow weapons, at level 60.",
    "On the stats page, needed ratings are before talents, and dodge and parry count only the part from rating, defense and agility.",
    "The meta gem is the usual one for damage, healing or tanking. The other gems include the colors it needs.",
    "Death knight runes are shown but have no score. Blacksmiths\' extra sockets are not used.",
    "Effects of others in the raid, such as Misery, are not counted for hit. Add them with /bis hit. The limits of haste, crit and block do count the usual ones.",
    "What haste and crit are worth past a limit is an estimate.",
    "Talents that only work at times, or for single spells, do not change the weights.",
    "Many relics change a single spell and have no score. They are listed, but not picked.",
    "Gear with random stats or no known source is left out. PvP gear with resilience is only under Upgrades.",
    "Naxxramas and Onyxia at level 60 no longer exist in 3.3.5, so their gear is listed only with the original items of Individual Progression.",
    "Release phases are those of the re-released Classic servers, from the WoWSims databases (MIT License). A few items that they do not list go by their item number."],
  tests=list(t_bis.values()) + list(t_bis_guide.values()) + list(t_bis_guide1.values()) + list(t_bis_guide2.values()) + list(t_bis_up.values()) + list(t_bis_weapons.values()) + list(t_stat.values()) + list(t_bis1.values()) + list(t_bis2.values())[1:] + list(t_bis3.values())[1:] + list(t_bis_talents.values()) + list(t_bis_limits.values()) + list(t_bis_heal.values()) + list(t_bis_rules1.values()) + list(t_bis_rules2.values())
    + [check for part in (t_bis_original, t_bis_original1, t_bis_original2, t_bis_original3, t_bis_original4) for check in part.values()])
DOCS["TalentPlanner"] = dict(
  lead="Plan talents and glyphs for any class and for hunter pets.",
  shots=[("talentplanner", "A Fury warrior. Icons and backgrounds are placeholders.")],
  features=[
    ("Every class", "All 10 classes and the 3 kinds of hunter pets, with the game's own rules for rows and needed talents."),
    ("Glyphs", "Three major and three minor glyphs belong to a plan."),
    ("Your own talents", "Starts with what you have. One button brings it back."),
    ("Codes", "A plan is a short code. Copy it, paste it, or paste an address of Wowhead's Wrath talent calculator."),
    ("Share", "Shows the plan to your group. They type the command to open it."),
    ("Save", "Keep as many plans as you like, for all your characters."),
    ("Into the game", "Fills your real talent window as a preview. Nothing is learned until you press Learn there.")],
  how="The trees come from the game's own talent tables. Names, icons and descriptions are the ones of your client.",
  commands=[("/planner", "Open or close the window"), ("/planner me", "Your own talents"), ("/planner CODE", "Open a code"), ("/planner NAME", "Open a saved plan"), ("/planner center", "Move the window back to the middle")],
  limits=["If you already have points in other talents, reset them at a trainer before filling a plan into the game.", "Pets have 16 points. The other 4 need Beast Mastery."],
  tests=list(t_talent.values()))
DOCS["PetFinder"] = dict(
  lead="Every beast a hunter can tame, and where it is.",
  shots=[("petfinder", "Loque'nahak. The game draws the picture of the beast.")],
  features=[
    ("872 beasts", "In 32 families, with level, elite, rare and exotic marks."),
    ("Where", "The zones and dungeons it lives in, with the number of spawns, and its places on the world map."),
    ("Families", "What they eat, what they learn and which talents they use."),
    ("Filters", "By talents, family, your level or the zone you are in, or search by name, zone, rare or exotic."),
    ("Picture", "See the beast before you go. Drag to turn it.")],
  how="Beasts and places come from AzerothCore's database, families from the game's own tables.",
  commands=[("/pets", "Open or close the window"), ("/pets WORDS", "Search, for example /pets spirit beast"), ("/pets pins", "Marks on the world map on or off"), ("/pets mine", "Only beasts up to your level, or all"), ("/pets center", "Move the window back to the middle")],
  limits=["Many spawns close together share one mark, up to 10 marks for each zone.", "Beasts that only appear through a quest, a script or an event are not listed.", "The picture needs a moment, because the game asks the server for it first."],
  tests=list(t_pet.values()))
DOCS["TrainerPlan"] = dict(
  lead="What your trainers can teach you now and later, and what it costs.",
  shots=[("trainerplan", "A level 18 warrior with three spells.")],
  features=[
    ("What to learn", "Now, in the next 10 levels, or everything that is left, with level and price."),
    ("What it costs", "For everything you can learn now, for each coming level, and in all."),
    ("Professions and riding", "The same for the trainers of your professions and for riding."),
    ("Nearest trainer", "All trainers for it, sorted by distance. Click one to see it on the map."),
    ("New level", "A chat message says how many new spells your trainer has, and the price.")],
  how="Lessons and prices come from AzerothCore's database. The addon compares them with your spellbook.",
  commands=[("/train", "Open or close the window"), ("/train MINING", "A profession, or riding"), ("/train tell", "Messages at a new level on or off"), ("/train center", "Move the window back to the middle")],
  limits=["Open a profession window once, so that the addon knows your recipes.", "Prices are before the discount for a good reputation.", "Further ranks of a talent show up once you have the talent.", "Profession names are in English, so professions need an English client."],
  tests=list(t_train.values()))
DOCS["SetTracker"] = dict(
  lead="Every armor set, its bonuses, what you have of it and where to get the rest.",
  shots=[("settracker", "Bloodfang Armor with four pieces worn and one in the bags. In the game the bonuses show their real text.")],
  features=[
    ("408 sets", "From the first dungeon sets to Icecrown, for your class or all."),
    ("Your progress", "Pieces you wear, carry or have in the bank, and which bonuses are active."),
    ("Where to get it", "The boss, vendor, quest or craft for every piece."),
    ("Bonuses", "In the game's own words."),
    ("Order", "By item level, by name, or the most complete first."),
    ("Try it on", "Ctrl-click a piece to see it on your character, Shift-click to link it.")],
  how="Sets come from the game's own tables, places from AzerothCore's database and this repository's loot lists.",
  commands=[("/sets", "Open or close the window"), ("/sets WORDS", "Search, for example /sets bloodfang"), ("/sets center", "Move the window back to the middle")],
  limits=["Versions of a set with different item levels are listed together and count as one piece each.", "Bank items count after you have opened the bank once.", "Bonus text appears once the game knows an item of the set. Until then you see the name of the bonus."],
  tests=list(t_set.values()))
DOCS["MorphBox"] = dict(
  lead="Find a creature's look by name and wear it. For GMs.",
  shots=[("morphbox", "Searching for murlocs. The game draws the creature.")],
  features=[
    ("20,975 looks", "Search by name or number, or by kind: beasts, dragons, demons, mounts and more."),
    ("Picture", "See the creature before you use it. Drag to turn it."),
    ("Wear or ride it", "Changes you or your selected target, with one button back to normal."),
    ("Size", "From 0.1 to 10 times."),
    ("Favorites and recent", "Right-click a look to keep it. The last 30 you used are remembered."),
    ("Surprise me", "Picks one from the list at random.")],
  how="The addon types AzerothCore's own commands for you: .morph target, .morph reset, .modify mount, .dismount and .modify scale.",
  commands=[("/morph", "Open or close the window"), ("/morph WORDS", "Search, for example /morph murloc"), ("/morph reset", "Back to your own look"), ("/morph center", "Move the window back to the middle")],
  limits=["Your account needs the rights for these commands.", "Looks are listed under one creature that has them, although others may share them.", "Not every look can be ridden well. The kind Mount has those that are made for it."],
  tests=list(t_morph.values()))

DOCS["MatFinder"] = dict(
  lead="What every crafting material is used for.",
  shots=[("matfinder", "The materials in your bags, and what the selected one is for. Icons are placeholders."), ("matfinder_tooltip", "The same on an item's tooltip.")],
  features=[
    ("Your bags", "Opens with every material you carry, how many you have, and which professions use it."),
    ("Recipes", "All recipes that need it, with skill, amount and how many you can make. The ones you know come first, then those of your professions."),
    ("Tooltips", "Point at a material anywhere to see the first five recipes by name. You choose how many, and whether only your professions count."),
    ("Filters", "By profession, or only what you know or can make right now."),
    ("Follow a material", "Right-click a recipe to see what its result is used for, for example from ore to bar to armor. Back returns."),
    ("Details", "Materials you have and miss, where to stand, and where to learn it."),
    ("Find an item", "Search, drop an item from your bags on the square, or Shift-click one with the cursor in the search box.")],
  how="It has the same 3,502 recipes and 762 materials as CraftFinder, and does not need it. Open each of your profession windows once, so that it knows your recipes.",
  commands=[("/mats", "Open or close the window"), ("/mats NAME", "Look up a material, for example /mats thorium bar"), ("/mats [item link]", "The same with a link or an item number"),
    ("/mats tips", "Recipes on tooltips on or off"), ("/mats mine", "Tooltips: only your professions, or all"), ("/mats forget", "Forget which recipes you know"), ("/mats center", "Move the window back to the middle")],
  limits=["Only the bags you carry are checked, not the bank.", "Tools such as a blacksmith hammer are shown with the recipe, but are not listed as materials.", "Quests that need an item are not shown. QuestFinder has those."],
  tests=list(t_mats.values()))

DOCS["ProfessionLedger"] = dict(
  lead="The recipes you have not learned yet, where to get each one, and where to find every material.",
  shots=[("professionledger", "Tailoring at skill 150, with the materials window beside it. Icons are placeholders."), ("professionledger_raw", "Only the selected recipe, with bars and bolts broken down to raw materials.")],
  features=[
    ("What is left to learn", "Every recipe of your profession that you do not know, sorted by skill, with how many you know."),
    ("What it provides", "Gear with its slot, item level and stats, and what food, potions, gems and enchants do."),
    ("Where to get it", "Trainers and vendors with place and price, drops with chance and level, quests, reputation, discoveries and scripted teachers."),
    ("Materials window", "Everything the listed recipes need, added up, against what is in your bags and bank."),
    ("Where materials are", "Herb and ore zones, creatures to skin or kill, vendors, fishing, disenchanting, prospecting and milling. Places in your current zone are green, and vendors there come first."),
    ("Selected recipe only", "Counts the materials of one recipe instead of all of them."),
    ("Raw materials", "Replaces bars, bolts and other crafted parts with what they are made from, in whole batches."),
    ("Individual Progression", "Reads your progression tier from the server and lists the recipes that you can reach. Recipes of later tiers can be shown too. A source that comes later is marked in red with its tier."),
    ("Reagents of your client", "Notices the module's optional client patch and shows its vanilla reagents."),
    ("Filters", "Search by name, effect or material, only your current skill, later tiers, or recipes without a source."),
    ("Copy list", "The whole list as text, ready for Ctrl+C.")],
  how="Click Scan now once for each profession. It opens the profession window, which is where the game tells an addon what you know. The data comes from AzerothCore's world database with the changes of the module Individual Progression, and from the game's own tables.",
  commands=[("/pl", "Open or close the window"), ("/pl tier auto", "Read the progression tier from the server"), ("/pl tier 0-18", "Set the tier by hand, for example /pl tier 8"),
    ("/pl reagents auto", "Notice which reagents your client has"), ("/pl reagents stock", "Always show the reagents of the unchanged client"), ("/pl reagents patched", "Always show those of the Individual Progression patch"),
    ("/pl minimap", "Minimap button on or off"), ("/pl reset", "Move the window back to the middle")],
  limits=["Made for servers with Individual Progression. On other AzerothCore servers some sources differ; use /pl tier 18 to see all of them.",
    "Places and sources are in English. Names of items and recipes are in the language of your game once it knows them.",
    "A ~ before a skill marks an estimate, where the database names no requirement.",
    "65 recipes have no source in the database and are hidden until you tick Unobtainable.",
    "The module's optional SQL files and custom content of your server are not included."],
  tests=list(t_ledger.values()))

for name in "CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel".split():
    DOCS[name]["features"].append(("Looks like the game", "Stone border, red buttons, aged panels and the game's own fonts and sounds. "
        "A page under Interface, AddOns has its settings and an Open window button."))
    DOCS[name]["tests"] = list(DOCS[name]["tests"]) + [t for t in style.values() if t.startswith(name)]

CSS = """body{font:10.5pt/1.45 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:24pt;margin:0;line-height:1.1}h1 small{font-size:12pt;font-weight:normal;color:#555e66}
.lead{font-size:12.5pt;color:#454e57;margin:4pt 0 10pt}h2{font-size:13pt;margin:15pt 0 5pt;border-bottom:1.5pt solid #26547c;padding-bottom:2pt;break-after:avoid}
table{border-collapse:collapse;width:100%}td,th{text-align:left;vertical-align:top;padding:4pt 7pt;border-bottom:.6pt solid #cfd6dc}th{background:#eef2f5}td:first-child{width:31%;font-weight:bold}
.cmd td:first-child{font:9.5pt 'Liberation Mono',monospace;width:40%}tr,figure,li{break-inside:avoid}figure{margin:0 0 8pt}img{display:block;max-width:100%;max-height:3.5in;margin:auto}
figcaption{font-size:9pt;color:#555e66;margin-top:3pt}.two{display:flex;flex-wrap:wrap;gap:4pt 12pt}.two figure{flex:1 1 45%}.two img{max-height:2.6in}.note{background:#fdf3e1;border-left:3pt solid #d08a1d;padding:5pt 8pt;margin:8pt 0}
ul{margin:4pt 0;padding-left:16pt}.tests{columns:2;font-size:9.5pt}p{margin:4pt 0}"""

esc = html.escape


def version(name):
    return re.search(r"^## Version: *(\S+)", (root / name / f"{name}.toc").read_text(encoding="utf-8"), re.M)[1]


def other_names(name, listed):
    """{command in the list: [other commands that do the same]}, from the SLASH_ lines of the addon."""
    found = {}
    for file in sorted((root / name).glob("*.lua")):
        for key, number, command in re.findall(r'^SLASH_([A-Z]+)(\d) *= *"(/\w+)"', file.read_text(encoding="utf-8"), re.M):
            found.setdefault(key, {})[int(number)] = command
    out = {}
    for names in found.values():
        names = [names[i] for i in sorted(names)]
        first = next((n for n in names if n in listed), names[0])
        out[first] = [n for n in names if n != first]
    return out


rows = lambda items: "".join(f"<tr><td>{esc(a)}</td><td>{esc(b)}</td></tr>" for a, b in items)
for name, d in DOCS.items():
    figs = "".join(f'<figure><img src="file://{root}/docs/screenshots/{s}.png"><figcaption>{esc(c)}</figcaption></figure>' for s, c in d["shots"])
    also = " ".join(f"{', '.join(o)} {'does' if len(o) == 1 else 'do'} the same as {c}." for c, o in other_names(name, " ".join(c for c, _ in d["commands"]).replace(",", "").split()).items() if o)
    in_game = " Pictures from the game are in docs/screenshots/in-game." if list((root / "docs/screenshots/in-game").glob(f"{name.lower()}*.png")) else ""
    tests = "".join(f"<li>{esc(re.sub(r'^(latency) .*', r'latency measured', t))}</li>" for t in d["tests"])
    (work / f"doc-{name}.html").write_text(f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>{name}</title><style>{CSS}</style>
<h1>{name} <small>version {version(name)}</small></h1><p class="lead">{esc(d['lead'])}</p><div class="{'two' if len(d['shots']) > 1 else ''}">{figs}</div>
<p class="note"><b>Simulated render.</b> The addon's real code drew these pictures in a simulated client. Fonts, icons and art differ in the game.{in_game}</p>
<h2>Features</h2><table>{rows(d['features'])}</table><h2>How it works</h2><p>{d['how']}</p>
<h2>Commands</h2><table class="cmd">{rows(d['commands'])}</table>{f'<p>{esc(also)}</p>' if also else ''}
<h2>Limits</h2><ul>{''.join(f'<li>{esc(x)}</li>' for x in d['limits'])}</ul>
<h2>Install</h2><p>Copy the <b>{name}</b> folder into <b>World of Warcraft\\Interface\\AddOns\\</b> and restart the client.</p>
<h2>Test results</h2><p>{len(d['tests'])} of {len(d['tests'])} simulated checks passed on {date} UTC. Full output: docs/test-log.txt.</p><ul class="tests">{tests}</ul></html>""")
