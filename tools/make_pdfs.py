"""Writes one HTML feature sheet per addon; pdf.js turns them into PDFs."""
import html, re, sys
from pathlib import Path

root, work = map(Path, sys.argv[1:3])
log = (root / "docs/test-log.txt").read_text()
date = re.search(r"Date \(UTC\):\s+(.*)", log)[1]
suites = [re.findall(r"^   ok (\d+) (.*)$", part, re.M) for part in log.split("\n== ")[2:]]
main, dk, lode, lode_no_pf, pin, code, ids, spell, obj, atlas, no_atlas, server, staff, craft, watch, watch_dk, loot, shop = [{int(n): t for n, t in s} for s in suites]
pick = lambda suite, *ids: [suite[i] for i in ids]

DOCS = {
"TempoBars": dict(
  lead="Cast bars, a global cooldown bar and cooldown timer bars.",
  shots=[("tempobars", "Target cast that cannot be interrupted (gray), player cast with its latency zone (red), global cooldown (yellow) and cooldown bars.")],
  features=[
    ("Player cast bar", "Spell name, icon, time left and total time. Supports casts and channels."),
    ("Latency zone", "Red section sized to the measured delay between sending the cast and the server starting it."),
    ("Pushback", "Shows time added to the cast in red, for example +0.5."),
    ("Target cast bar", "Turns gray when the cast cannot be interrupted."),
    ("Global cooldown", "Thin bar under the player cast bar."),
    ("Cooldown bars", "Spells and equipped items, soonest first. Abilities with identical timers share one bar."),
    ("Death knight runes", "Rune recharges are filtered out."),
    ("Layout", "Three movable groups; adjustable width, scale, minimum cooldown and bar count.")],
  how="Latency zone width = bar width &times; (latency &divide; cast time). With 100 ms on a 3.0 s cast: 0.100 &divide; 3.0 = 3.3% of the bar. Any cooldown of 1.5 s or less is treated as the global cooldown.",
  commands=[("/tempo unlock, lock", "Show or hide the drag boxes"), ("/tempo test", "Show sample cooldown bars for 15 s"),
    ("/tempo target, gcd, cooldowns", "Toggle each part"), ("/tempo blizzard", "Toggle hiding the default cast bar"),
    ("/tempo width 100-600", "Bar width (default 240)"), ("/tempo scale 0.5-3", "Scale (default 1)"),
    ("/tempo min 2-600", "Shortest cooldown shown, seconds (default 3)"), ("/tempo max 1-30", "Most bars shown (default 8)"), ("/tempo reset", "Restore defaults")],
  limits=["Pet abilities are not tracked.", "Restoring the default cast bar needs /tempo blizzard and then /reload."],
  tests=pick(main, *range(1, 11), 12, 17, 18, 23) + pick(dk, 1, 2)),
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
  shots=[("readywatch", "Numbers on the action bar. Icons and the font are placeholders; the game uses its own Skurri font.")],
  features=[
    ("Numbers on your buttons", "Every ability on cooldown shows its time left, right on its action button."),
    ("Bold fantasy font", "Uses Skurri, the game's bold combat font, with a thick outline. Morpheus and Friz are one command away."),
    ("Colors", "White above a minute, gold under a minute, red under 5 seconds with tenths under 3."),
    ("Fits the button", "Text size follows the button size, and longer times use smaller text."),
    ("All your bars", "The default bars, pet bar, stance bar and totem bar, plus Bartender4 and Dominos."),
    ("Ready sound", "Plays when a longer cooldown ends."),
    ("No clutter", "The global cooldown and death knight rune recharges get no number."),
    ("Icon row (optional)", "The separate icons and pins from version 1 are still there, turned off.")],
  how="When the game starts the dark sweep on an action button, the addon adds a number to that button. Settings from version 1 switch to numbers only the first time you log in.",
  commands=[("/rwatch numbers", "Turn the numbers on or off"), ("/rwatch font", "Next font: Skurri, Morpheus, Friz"), ("/rwatch text 50-160", "Number size, percent (default 100)"),
    ("/rwatch sound", "Turn the ready sound on or off"), ("/rwatch alert", "Turn the ready pop-up on or off (default off)"), ("/rwatch min 2-3600", "Shortest cooldown that plays the sound, seconds (default 8)"),
    ("/rwatch icons", "Show or hide the separate icon row"), ("/rwatch pin, unpin, list", "Pins for the icon row"), ("/rwatch unlock, lock", "Move the icon row"), ("/rwatch size 16-96, row 1-24", "Icon size and icons per row")],
  limits=["If OmniCC is installed, ReadyWatch adds no numbers, so you do not see two.", "Bars from addons other than Bartender4 and Dominos may not be recognized.",
    "Clients without the Skurri font file use the standard game font."],
  tests=pick(watch, *range(1, 27)) + pick(watch_dk, 1, 2)),
"LodeMap": dict(
  lead="Ore locations on the world map, color-coded by ore.",
  shots=[("lodemap", "Ore dots, clickable legend and hover label. Map art and ore positions are made-up samples, not real locations.")],
  features=[
    ("Ore dots", "One colored dot per known node on the zone map."),
    ("Learns as you mine", "Each node you mine is saved and shared by all your characters on the account."),
    ("pfQuest support", "Reads ore locations from pfQuest if it is installed and enabled."),
    ("Legend", "Counts per ore. Click an ore to hide or show it."),
    ("Hover label", "Node name, coordinates and how many times you mined it."),
    ("Find", "Lists the zones with the most known nodes of an ore."),
    ("Coverage", "Fifteen ore types from Copper to Titanium, plus Other.")],
  how="Nodes of the same ore within 0.6% of the map width are treated as one node, so repeat visits raise its count instead of adding dots.",
  commands=[("/lode find ORE", "Zones with the most known nodes, for example /lode find iron"), ("/lode toggle", "Show or hide dots"),
    ("/lode size 3-16", "Dot size (default 6)"), ("/lode stats", "Nodes recorded by you and read from pfQuest")],
  limits=["No ore data is included. Without pfQuest the map starts empty and fills as you mine.",
    "Coverage from pfQuest depends on the version you install; Northrend coverage was not verified.",
    "Dots mark known spawn points. They do not show whether a node is up now.", "Dots appear on zone maps, not on continent maps."],
  tests=pick(lode, *range(1, 11)) + pick(lode_no_pf, 1, 2, 3)),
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
    ("/staff reset", "Restore the original buttons and window position")],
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
}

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
