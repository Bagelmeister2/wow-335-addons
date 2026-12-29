"""Writes one HTML feature sheet per addon; pdf.js turns them into PDFs."""
import html, re, sys
from pathlib import Path

root, work = map(Path, sys.argv[1:3])
log = (root / "docs/test-log.txt").read_text()
date = re.search(r"Date \(UTC\):\s+(.*)", log)[1]
suites = [re.findall(r"^   ok (\d+) (.*)$", part, re.M) for part in log.split("\n== ")[2:]]
main, dk, node, pin, code, ids, spell, obj, atlas, no_atlas, server, staff, craft, watch, watch_dk, loot, shop, rare, rare_map, rare_pins, quest, port, event, tempo, style, ticks, watch_page, t_gearguide, t_itemgiver, t_playercard, t_eventhost, t_alttracker, t_kickwatch, t_pullcheck, t_repplanner, t_dungeonguide, t_fightmeter, t_fightmeter_more, t_maplayers = [{int(n): t for n, t in s} for s in suites]
pick = lambda suite, *ids: [suite[i] for i in ids]

DOCS = {
"TempoBars": dict(
  lead="Fantasy-styled cast bars, a global cooldown bar and cooldown timer bars, with an options page.",
  shots=[("tempobars", "Target cast that cannot be interrupted (gray), player cast with its latency zone (red), global cooldown (yellow) and cooldown bars."),
    ("tempobars_ticks", "Channels with tick marks. Passed ticks fade."), ("tempobars_options", "The page under Interface, AddOns."), ("tempobars_themes", "Royal Gold, Frostforged, Felfire, Dragonfire and Moonlit Grove.")],
  features=[
    ("Themes", "Five metal and gem styles with rounded corners, plus a plain one. The art was drawn for this addon."),
    ("Options page", "Theme, size, scale and every switch under Interface, AddOns. Cancel puts everything back."),
    ("Tick marks", "Lines on channeled spells show when each tick lands. Covers 18 class spells and bandages, yours and other players'. Haste and damage pushback are taken into account."),
    ("Latency time", "In milliseconds, in the bottom right corner of your cast bar. If a cast could not be timed, the game's own reading is used."),
    ("Player cast bar", "Spell name, icon, time left and total time. Supports casts and channels."),
    ("Latency zone", "Red section sized to the measured delay between sending the cast and the server starting it."),
    ("Pushback", "Shows time added to the cast in red, for example +0.5."),
    ("Target cast bar", "Turns gray when the cast cannot be interrupted."),
    ("Global cooldown", "Thin bar under the player cast bar."),
    ("Cooldown bars", "Spells and equipped items, soonest first. Abilities with identical timers share one bar."),
    ("Death knight runes", "Rune recharges are filtered out."),
    ("Layout", "Three movable groups; adjustable width, scale, minimum cooldown and bar count.")],
  how="Latency zone width = bar width &times; (latency &divide; cast time). With 100 ms on a 3.0 s cast: 0.100 &divide; 3.0 = 3.3% of the bar. Any cooldown of 1.5 s or less is treated as the global cooldown.",
  commands=[("/tempo", "Open the options page"), ("/tempo theme gold, frost, fel, dragon, moon, plain", "Change the look"), ("/tempo unlock, lock", "Show or hide the drag boxes"), ("/tempo test", "Show sample bars for up to 15 s"),
    ("/tempo target, gcd, cooldowns, latency, ticks", "Toggle each part"), ("/tempo blizzard", "Toggle hiding the default cast bar"),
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
    ("Icon row (optional)", "The separate icons and pins from version 1 are still there, turned off.")],
  how="When the game starts the dark sweep on an action button, the addon adds a number to that button. Settings from version 1 switch to numbers only the first time you log in.",
  commands=[("/rwatch", "Open the options page"), ("/rwatch numbers", "Turn the numbers on or off"), ("/rwatch font", "Next font: Arial, Skurri, Morpheus, Friz"), ("/rwatch text 50-160", "Number size, percent (default 100)"),
    ("/rwatch sound", "Turn the ready sound on or off"), ("/rwatch alert", "Turn the ready pop-up on or off (default off)"), ("/rwatch min 2-3600", "Shortest cooldown that plays the sound, seconds (default 8)"),
    ("/rwatch icons", "Show or hide the separate icon row"), ("/rwatch pin, unpin, list", "Pins for the icon row"), ("/rwatch unlock, lock", "Move the icon row"), ("/rwatch size 16-96, row 1-24", "Icon size and icons per row")],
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
    ("Find", "Lists the best zones for one kind.")],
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
    ("Find", "Lists the best zones for one kind.")],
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
    ("/dpin reset", "Clear the trail and start from your current spot"), ("/dpin width 200-1000", "Map width (default 420)"),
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
  limits=["No object names are included. Export them from your server, use the scan, or install pfQuest.",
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
    ("Nearby alert", "A message in the middle of the screen and a sound when a rare is close."),
    ("What it watches", "Your target, your mouse, your group's targets and enemy nameplates."),
    ("Respawn timer", "Starts when a rare dies near you and shows when it can be back, across all your characters."),
    ("Details", "Level, respawn time, nearest landmark, and when you last saw or killed it."),
    ("On the map from the start", "A white skull at every place a rare can appear, 391 rares in all. Point at one to pick out the same rare's other places. Green skulls are your own sightings."),
    ("Map button", "Hide rares or Show rares, at the bottom left of the world map, with the number in the zone."),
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
  shots=[("questfinder_list", "The quests of one zone, with one picked."), ("questfinder_map", "Marks on the world map. The map and its edges are placeholders.")],
  features=[
    ("8,775 quests", "Sorted by zone and level, with who starts and ends each one."),
    ("Objectives", "What to kill, use or collect, and where."),
    ("Map marks", "! where you can start a quest, ? where you can turn one in, and stars for the picked quest's objectives."),
    ("Knows your progress", "Uses your level, race, class, quest log and finished quests to show what you can do now."),
    ("Quest chains", "Shows which quest comes first and what it leads to. Click one to open it."),
    ("Search", "By quest, quest giver or ID, or Shift-click a quest link."),
    ("Filters", "All quests, can do now, or not done yet."),
    ("Every zone", "Marks work at once in every zone except Silvermoon City and the Exodar, which it learns as you talk to quest givers there."),
    ("GM shortcut", "Right-click a quest giver's place to type the .go command into chat.")],
  how="The lists come from AzerothCore's database. Marks are placed with the edges of each zone map, which are included. In a zone without them, the addon works them out as you talk to quest givers.",
  commands=[("/quests", "Open or close the window"), ("/quests WORDS", "Search, for example /quests hogger"), ("/quests QUEST LINK", "Open a quest. Shift-click it to add the link"),
    ("/quests pins", "Turn the map marks on or off"), ("/quests low", "Also mark low-level quests"), ("/quests forget", "Clear the maps it has learned"), ("/quests center", "Move the window back to the middle")],
  limits=["In Silvermoon City and the Exodar, marks can be off by about 1% of the map.",
    "1,098 quests have no known starting place, for example those started by an item or a script. They can still be searched.",
    "Objective places are the middle of the area, up to four for each objective.",
    "Reputation, profession and unusual conditions are not checked, so a few quests may be marked too early.",
    "Quests in a collapsed section of your quest log are not seen as active.", "Names are in English. Custom quests on your server are not included."],
  tests=pick(quest, *range(1, 49))),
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

DOCS['GearGuide'] = dict(
  lead='Better gear for every slot, and where to get it.',
  shots=[('gearguide', 'Upgrades for one slot. Icons are placeholders.')],
  features=[
    ('Upgrades by slot', 'The best 100 items for each slot, with how much better they are than yours.'),
    ('Where to get it', 'The boss, vendor, quest or recipe.'),
    ('Small group filter', 'Leaves out raids and token vendors. Seven other filters.'),
    ('Your spec', 'Found from your talents; one click changes it.'),
    ('Tooltips', 'Shows the gain on any item you point at.'),
    ('Your weights', 'Change how much each stat counts.')],
  how='Score = sum of (stat &times; weight) &divide; 100. A socket counts as a typical gem.',
  commands=[
    ('/gear', 'Open the window'),
    ('/gear weights', 'List the weights'),
    ('/gear weight STAT NUMBER', 'Change one, for example /gear weight hit 80'),
    ('/gear weights reset', 'Back to the originals'),
    ('/gear tips', 'Turn the tooltip line on or off')],
  limits=[
    'The weights are approximate and written from memory of common guides.',
    'Hit, expertise and defense are not capped: an item can look better than it is once you have enough.',
    'Set bonuses, procs, gems, enchants and use effects are not counted, so trinkets are the least reliable.',
    'Items with random stats and heirlooms are not listed.'],
  tests=list(t_gearguide.values()))
DOCS['ItemGiver'] = dict(
  lead='Find any of 39,289 items and give it to a player.',
  shots=[('itemgiver', 'A search, with one item picked. Icons are placeholders.')],
  features=[
    ('Search', 'By name, type, slot, quality or ID, for example epic plate head.'),
    ('Give', 'To yourself, your target or your whole group.'),
    ('Mail', 'Also works for players who are offline.'),
    ('Take back', 'Removes the last gift again, after a second click.'),
    ('Favorites and recent', 'Keeps what you give often.')],
  how='Sends .additem NAME ID COUNT or .send items. The name is always included, so an item never goes to the wrong target.',
  commands=[
    ('/give', 'Open the window'),
    ('/give WORDS or ITEM', 'Search, or open a shift-clicked item'),
    ('/give center', 'Center the window')],
  limits=[
    'Needs a GM account.',
    'Items added directly need the player online with bag space. Mail does not.'],
  tests=list(t_itemgiver.values()))
DOCS['PlayerCard'] = dict(
  lead="One player's details, with buttons to help them.",
  shots=[('playercard', 'A made-up player.')],
  features=[
    ('Card', 'Level, race, class, guild, health and average item level.'),
    ("Server's answer", 'Shows what .pinfo says. Email and IP address are left out unless you turn them on.'),
    ('Buttons', 'Go to, bring, send back, revive, repair, freeze, end combat, reset talents and more.'),
    ('Fields', 'Set level, mail gold, teleport and message.'),
    ('Second click', 'For level, gold, talents and disconnecting.')],
  how='Reads the system messages that follow .pinfo for 3 seconds.',
  commands=[
    ('/card', 'Open for your target'),
    ('/card NAME', 'Open by name'),
    ('/card follow', 'Follow whoever you target'),
    ('/card private', 'Show or hide email and IP address')],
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
    ('Everyone at once', 'Bring, send back, revive, repair, freeze, unfreeze.'),
    ('Talk', 'To the whole server, the middle of the screen or your group.'),
    ('Countdowns', 'From 5, 10, 30 or 60.'),
    ('Winners', 'A /roll contest or a random pick.'),
    ('Prizes', 'Items and gold by mail, after a second click.')],
  how="Commands go out 0.35 seconds apart so the server's chat limit is not hit. Stop everything cancels those still waiting.",
  commands=[
    ('/host', 'Open the window'),
    ('/host stop', 'Stop countdowns, rolls and waiting commands')],
  limits=[
    'Needs a GM account.',
    'Freeze acts on a creature instead if you have one targeted.'],
  tests=list(t_eventhost.values()))
DOCS['AltTracker'] = dict(
  lead='Gold, items, professions and lockouts of all your characters.',
  shots=[('alttracker', 'Made-up characters.')],
  features=[
    ('Characters', 'Level, place, gold and rested experience, with a total.'),
    ('Items', 'Everything you own, searchable.'),
    ('Tooltips', 'Who has an item, in bags, bank or worn.'),
    ('Professions', 'Skill of every character.'),
    ('Lockouts', 'Saved dungeons and raids, with the time left.')],
  how='Each character is recorded while you play it. Rested experience since then is worked out: 5% of a level per 8 hours in an inn or city, a quarter of that elsewhere.',
  commands=[
    ('/alts', 'Open the window'),
    ('/alts WORDS', 'Find an item'),
    ('/alts forget NAME', 'Remove a character'),
    ('/alts tips', 'Turn tooltip lines on or off')],
  limits=[
    'Log in to each character once, and open its bank once.',
    'Mail, auctions and guild banks are not included.',
    'Altoholic does similar things and more, so you may not need both.'],
  tests=list(t_alttracker.values()))
DOCS['KickWatch'] = dict(
  lead='Shows when to interrupt your focus or target.',
  shots=[('kickwatch', 'A test cast.')],
  features=[
    ('Large cast bar', 'For your focus, or your target if your focus is not casting.'),
    ('Colors', 'Green: now. Orange: your interrupt is not ready. Gray: cannot be interrupted.'),
    ('Your cooldown', 'Counts down to your interrupt.'),
    ('Sound', 'Once per cast you can stop in time.'),
    ('Group message', 'Optional: says what you interrupted.')],
  how="Uses the interrupts your class knows, including the felhunter's Spell Lock.",
  commands=[
    ('/kw', 'Open the options page'),
    ('/kw test', 'Show a sample'),
    ('/kw unlock, lock', 'Move the bar'),
    ('/kw target, sound, announce', 'Turn each on or off')],
  limits=[
    'An addon cannot cast for you. Use a macro such as /cast [@focus] Pummel.',
    'Stuns are offered for druids and paladins, but bosses are immune to them.'],
  tests=list(t_kickwatch.values()))
DOCS['PullCheck'] = dict(
  lead='Is your group ready for the boss?',
  shots=[('pullcheck', 'A made-up group.')],
  features=[
    ('Problems first', 'Dead, offline, far away, low health or mana, missing buffs.'),
    ('Fair', 'Only misses buffs someone in the group can cast.'),
    ('Food and flasks', 'Food on, flasks off at first.'),
    ('Durability', 'Yours, and that of others who have PullCheck.'),
    ('Opens by itself', 'On a ready check, or when you target a boss. Closes when the fight starts.'),
    ('Tell the group', 'Posts the problems to the group.')],
  how='Buffs count whichever version was cast, single or group.',
  commands=[
    ('/pullcheck', 'Open or close'),
    ('/pullcheck food, flask', 'Turn each check on or off'),
    ('/pullcheck auto, boss', 'Turn opening by itself on or off'),
    ('/pullcheck tell', 'Post the problems')],
  limits=[
    'Warrior shouts and paladin auras are not checked.'],
  tests=list(t_pullcheck.values()))
DOCS['RepPlanner'] = dict(
  lead='What gives reputation with each faction, and how much is left.',
  shots=[('repplanner', 'Made-up standings.')],
  features=[
    ('Standing', 'Every faction, with your progress.'),
    ('Goal', 'Friendly, Honored, Revered or Exalted.'),
    ('Enemies', 'How many kills you need, and where killing stops helping.'),
    ('Quests', 'Dailies and repeatables with a count, and one-time quests you have not done.'),
    ("Your server's rate", 'Set it on the options page.')],
  how='Kills or quests needed = reputation left &divide; reputation each, rounded up. Humans get 10% more.',
  commands=[
    ('/rep', 'Open the window'),
    ('/rep NAME', 'Find a faction'),
    ('/rep rate NUMBER', "Your server's reputation rate"),
    ('/rep known', 'List only factions you have met')],
  limits=[
    'Low-level enemies and quests give less than shown.',
    "Reputation shared between a side's cities is not counted.",
    'English clients only, because factions are matched by name.'],
  tests=list(t_repplanner.values()))
DOCS['DungeonGuide'] = dict(
  lead='Bosses, loot, quests, entry rules and lockouts of every dungeon and raid.',
  shots=[('dungeonguide', 'One dungeon. Icons are placeholders.')],
  features=[
    ('74 places', 'From Ragefire Chasm to the Ruby Sanctum.'),
    ('Entry rules', 'Entrance, level, item level, and quests or keys needed.'),
    ('Loot', 'Green and better gear for each boss and difficulty, with chances.'),
    ('Quests', 'For your side, marked if done or in your log.'),
    ('Lockouts', 'Marks places you are saved to, with the time left.'),
    ('Opens where you are', 'Shows the dungeon you are in.')],
  how='Built from the same AzerothCore data as LootLedger and QuestFinder. Click a quest to open it in QuestFinder.',
  commands=[
    ('/dungeon', 'Open the window'),
    ('/dungeon NAME', 'Open a place, or search'),
    ('/dungeon center', 'Center the window')],
  limits=[
    'No boss tactics.',
    'Recipes, mounts and other non-gear loot are in LootLedger.'],
  tests=list(t_dungeonguide.values()))
DOCS["FightMeter"] = dict(
  lead="Damage, healing and damage taken for each fight and the whole instance, with a graph over time.",
  shots=[("fightmeter", "The small meter, and the spells of the player under the mouse. A made-up fight."), ("fightmeter_group", "Everyone over time. The skull marks a death."),
         ("fightmeter_player", "One player, colored by spell."), ("fightmeter_both", "Damage done above the line and damage taken below it, here for the tank."), ("fightmeter_deaths", "The last seconds before a death."), ("fightmeter_uptime", "How long each effect stayed up."), ("fightmeter_instance", "The whole instance: one bar for each fight.")],
  features=[
    ("Small meter", "Everyone in your group, the most first, with total, per second and share."),
    ("Spells", "Point at a name to see which spells did it, with critical hits. Pets and totems count for their owner."),
    ("Fight or instance", "One click switches between the last fight and everything since you entered."),
    ("Healing", "Real healing, with overhealing shown apart."),
    ("Damage taken", "Which enemy and attack hit each player."),
    ("Report", "To party or raid chat. Shift-click a name to report that player's spells."),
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
  how="Per second = total &divide; length of the fight, from the first hit to the last, the same length for everyone. A fight ends 3 seconds after nobody in the group is fighting. For activity, each action counts as 3 seconds, or until the cast is over.",
  commands=[("/meter", "Show or hide the small meter"), ("/meter graph", "Open the graph"), ("/meter report", "Report what the meter shows"),
    ("/meter damage, healing, taken", "Choose what to show"), ("/meter both", "Graph of damage done and taken"), ("/meter fight, instance", "Last fight or the whole instance"), ("/meter healed, avoidable, deaths, activity, interrupts, uptime, misses, bests", "The other measurements"), ("/meter lock, center", "Lock it, or bring it back"), ("/meter reset", "Clear all numbers")],
  limits=["Casts that got through are only counted while someone in the group targets that enemy, because the game does not say otherwise whether a cast can be interrupted.",
    "Health before a death is the last value your game knew, so it can be one hit behind.", "Bosses that give up instead of dying set no personal best.",
    "Shields such as Power Word: Shield are not counted as healing: the 3.3.5a combat log does not say whose shield took the damage.",
    "Damage includes the part beyond an enemy's last health.", "Only what happens near you is in the combat log, so far-away group members can be too low.",
    "Recount measures time differently, so its rates can be higher. Totals should be close."],
  tests=list(t_fightmeter.values()) + list(t_fightmeter_more.values()))
DOCS["MapLayers"] = dict(
  lead="Services, trainers, dungeon entrances and more on the world map, with one menu for every map addon.",
  shots=[("maplayers", "Tanaris with the menu open. The positions are real; the map art and icons are placeholders.")],
  features=[
    ("Services", "Flight masters, innkeepers, mailboxes, repair, banks, auctioneers and stables."),
    ("Trainers", "Class trainers and weapon masters, and profession trainers. Only those that are of use to you, unless you want all."),
    ("Dungeon entrances", "The doors of 73 dungeons and raids, with the level needed. Click one to open it in DungeonGuide."),
    ("Fishing pools, forges and anvils", "Where each kind of pool can appear, and where to craft."),
    ("Chests", "900 places where chests can appear. Those you open are ticked off."),
    ("One menu", "Also switches LodeMap, BloomMap, RareFinder, QuestFinder, PortFinder and MapReadout, if you have them."),
    ("Clear the map", "Turns everything off at once, and brings back exactly what was on."),
    ("Your side", "The other side's services are left out, unless you turn them on.")],
  how="Positions come from AzerothCore's database and the edges of each zone map. An entrance at a border is shown on every zone map that covers it.",
  commands=[("/layers", "Open the map with the menu"), ("/layers side", "Show or leave out the other side"), ("/layers mine", "Only useful trainers, or all"),
    ("/layers NAME", "Switch one layer: flight, inn, mail, repair, bank, auction, stable, class, profession, door, fish, craft or chest"), ("/layers forget", "Untick all chests")],
  limits=["Chests and pools mark places where they can appear, not whether one is there now. A chest you opened can come back.",
    "Blackwing Lair has no entrance marked, because its door is inside Blackrock Spire.", "The Ruins of Ahn'Qiraj are just past the edge of the Silithus map, so they are marked at its edge.", "Services that only exist during an event are left out.",
    "Marks appear on zone and city maps, not on continent maps."],
  tests=list(t_maplayers.values()))

for name in "CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel".split():
    DOCS[name]["features"].append(("Looks like the game", "Stone border, red buttons, aged panels and the game's own fonts and sounds. "
        "A page under Interface, AddOns has its settings and an Open window button."))
    DOCS[name]["tests"] = list(DOCS[name]["tests"]) + [t for t in style.values() if t.startswith(name)]

CSS = """body{font:10.5pt/1.45 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:24pt;margin:0;line-height:1.1}
.lead{font-size:12.5pt;color:#454e57;margin:4pt 0 10pt}h2{font-size:13pt;margin:15pt 0 5pt;border-bottom:1.5pt solid #26547c;padding-bottom:2pt;break-after:avoid}
table{border-collapse:collapse;width:100%}td,th{text-align:left;vertical-align:top;padding:4pt 7pt;border-bottom:.6pt solid #cfd6dc}th{background:#eef2f5}td:first-child{width:31%;font-weight:bold}
.cmd td:first-child{font:9.5pt 'Liberation Mono',monospace;width:40%}tr,figure,li{break-inside:avoid}figure{margin:0 0 8pt}img{display:block;max-width:100%;max-height:3.5in;margin:auto}
figcaption{font-size:9pt;color:#555e66;margin-top:3pt}.two{display:flex;flex-wrap:wrap;gap:4pt 12pt}.two figure{flex:1 1 45%}.two img{max-height:2.6in}.note{background:#fdf3e1;border-left:3pt solid #d08a1d;padding:5pt 8pt;margin:8pt 0}
ul{margin:4pt 0;padding-left:16pt}.tests{columns:2;font-size:9.5pt}p{margin:4pt 0}"""

esc = html.escape
rows = lambda items: "".join(f"<tr><td>{esc(a)}</td><td>{esc(b)}</td></tr>" for a, b in items)
for name, d in DOCS.items():
    figs = "".join(f'<figure><img src="file://{root}/docs/screenshots/{s}.png"><figcaption>{esc(c)}</figcaption></figure>' for s, c in d["shots"])
    tests = "".join(f"<li>{esc(re.sub(r'^(latency) .*', r'latency measured', t))}</li>" for t in d["tests"])
    (work / f"doc-{name}.html").write_text(f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>{name}</title><style>{CSS}</style>
<h1>{name}</h1><p class="lead">{esc(d['lead'])}</p><div class="{'two' if len(d['shots']) > 1 else ''}">{figs}</div>
<p class="note"><b>Simulated render.</b> The addon's real code ran in a simulated client. It has not been tested in the WoW client, where fonts, icons and art will differ.</p>
<h2>Features</h2><table>{rows(d['features'])}</table><h2>How it works</h2><p>{d['how']}</p>
<h2>Commands</h2><table class="cmd">{rows(d['commands'])}</table>
<h2>Limits</h2><ul>{''.join(f'<li>{esc(x)}</li>' for x in d['limits'])}</ul>
<h2>Install</h2><p>Copy the <b>{name}</b> folder into <b>World of Warcraft\\Interface\\AddOns\\</b> and restart the client.</p>
<h2>Test results</h2><p>{len(d['tests'])} of {len(d['tests'])} simulated checks passed on {date} UTC. Full output: docs/test-log.txt.</p><ul class="tests">{tests}</ul></html>""")
