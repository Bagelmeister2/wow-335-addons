"""Writes one HTML page per addon from tools/guides; pdf.js turns them into PDFs.

DOCS holds the commands, which make_macros_guide.py reads too, and the tests of each addon."""
import html, re, struct, sys
from pathlib import Path

root, work = map(Path, sys.argv[1:3])
log = (root / "docs/test-log.txt").read_text()
date = re.search(r"Date \(UTC\):\s+(.*)", log)[1]
suites = [re.findall(r"^   ok (\d+) (.*)$", part, re.M) for part in log.split("\n== ")[2:]]
main, dk, node, pin, code, ids, spell, obj, atlas, no_atlas, server, staff, craft, watch, watch_dk, loot, shop, rare, rare_map, rare_pins, quest, port, event, tempo, style, ticks, watch_page, t_itemgiver, t_playercard, t_eventhost, t_alttracker, t_kickwatch, t_pullcheck, t_repplanner, t_dungeonguide, t_fightmeter, t_fightmeter_more, t_fightmeter_menus, t_fightmeter_dps, t_dropdowns, t_moving, t_maplayers, t_areas, t_pins, t_bis, t_bis_guide, t_bis_guide1, t_bis_guide2, t_bis_up, t_bis_weapons, t_bis1, t_bis2, t_bis3, t_bis_talents, t_bis_limits, t_bis_heal, t_bis_rules1, t_bis_rules2, t_bis_original, t_bis_original1, t_bis_original2, t_bis_original3, t_bis_original4, t_mats, t_macros, t_stat, t_talent, t_pet, t_train, t_set, t_morph, t_step, t_ledger, t_client = [{int(n): t for n, t in s} for s in suites]
pick = lambda suite, *ids: [suite[i] for i in ids]

DOCS = {
"TempoBars": dict(
  commands=[("/tempo", "Open the options page"), ("/tempo theme gold, frost, fel, dragon, moon, plain", "Change the look"), ("/tempo unlock, lock", "Show or hide the drag boxes"), ("/tempo test", "Show sample bars for up to 15 s"),
    ("/tempo target, gcd, cooldowns, latency, ticks", "Toggle each part"), ("/tempo sound", "All sounds on or off"), ("/tempo grow auto, down, up", "Which way the cooldown bars stack"), ("/tempo blizzard", "Toggle hiding the default cast bar"),
    ("/tempo width 100-600", "Bar width (default 275)"), ("/tempo height 16-60", "Cast bar height (default 29); the other bars follow"), ("/tempo scale 0.5-3", "Scale (default 1)"),
    ("/tempo min 2-600", "Shortest cooldown shown, seconds (default 3)"), ("/tempo max 1-30", "Most bars shown (default 8)"), ("/tempo reset", "Restore defaults")],
  tests=pick(main, *range(1, 11), 12, 17, 18, 23) + pick(dk, 1, 2) + list(tempo.values()) + list(ticks.values())),
"MapReadout": dict(
  commands=[("/coords minimap", "Toggle the minimap readout"), ("/coords worldmap", "Toggle the world map bar"),
    ("/coords decimals 0-2", "Precision (default 1)"), ("/coords share", "Put your location in the chat box")],
  tests=pick(main, *range(24, 31))),
"ReadyWatch": dict(
  commands=[("/rwatch", "Open the options page"), ("/rwatch numbers", "Turn the numbers on or off"), ("/rwatch font", "Next font: Arial, Skurri, Morpheus, Friz"), ("/rwatch text 50-160", "Number size, percent (default 100)"),
    ("/rwatch sound", "Turn the ready sound on or off"), ("/rwatch alert", "Turn the ready pop-up on or off (default off)"), ("/rwatch min 2-3600", "Shortest cooldown for the sound, the pop-up and the icon row, seconds (default 8)"),
    ("/rwatch icons", "Show or hide the separate icon row"), ("/rwatch pin, unpin, list", "Pins for the icon row"), ("/rwatch unlock, lock", "Move the icon row"), ("/rwatch size 16-96, row 1-24", "Icon size and icons per row"),
    ("/rwatch auto", "Icons for every longer cooldown, or only for pinned ones"), ("/rwatch test", "Show a sample pop-up and play the sound")],
  tests=pick(watch, *range(1, 27)) + pick(watch_dk, 1, 2) + list(watch_page.values())),
"LodeMap": dict(
  commands=[("/lode find NAME", "The best zones, for example /lode find titanium"), ("/lode toggle", "Show or hide everything"), ("/lode skill", "Only what your skill is high enough for"),
    ("/lode icons", "Item icons or colored dots"), ("/lode size 3-24", "Their size"), ("/lode stats", "How many places are known")],
  tests=list(node.values())),
"BloomMap": dict(
  commands=[("/bloom find NAME", "The best zones, for example /bloom find frost lotus"), ("/bloom toggle", "Show or hide everything"), ("/bloom skill", "Only what your skill is high enough for"),
    ("/bloom icons", "Item icons or colored dots"), ("/bloom size 3-24", "Their size"), ("/bloom stats", "How many places are known")],
  tests=list(node.values())),
"DungeonPin": dict(
  commands=[("/dpin", "Show or hide the map (inside instances)"), ("/dpin auto", "Toggle opening automatically"),
    ("/dpin map next", "Show the next Atlas map that fits, such as an upper floor"), ("/dpin map NAME", "Choose an Atlas map by part of its name"),
    ("/dpin map clear, on, off", "Forget the pin placement, or turn Atlas maps on or off"),
    ("/dpin reset", "Clear the trail and start from your current spot. With the module, this also clears the saved trail of that instance"), ("/dpin width 200-1000", "Map width (default 420)"),
    ("/dpin alpha 0.2-1", "Transparency (default 0.9)"), ("/dpin range 30-400", "Yards shown to each side in estimated mode (default 80)")],
  tests=pick(pin, *range(1, 17)) + pick(atlas, *range(1, 28)) + pick(no_atlas, 1, 2) + pick(server, *range(1, 26))),
"ItemCode": dict(
  commands=[("/itemcode ITEM", "Print an ID. Shift-click an item to insert its link"), ("/itemcode toggle", "Turn the tooltip line on or off")],
  tests=pick(code, *range(1, 11))),
"IDLens": dict(
  commands=[("/idlens target", "Print your target's NPC ID"), ("/idlens quests", "Print the ID of every quest listed in your log"),
    ("/idlens npc, quest", "Toggle NPC IDs or quest IDs")],
  tests=pick(ids, *range(1, 17))),
"SpellCode": dict(
  commands=[("/spellcode SPELL", "Print an ID from a spell name or shift-clicked link"), ("/spellcode NUMBER", "Print the spell that has that ID"),
    ("/spellcode auras", "List buff and debuff IDs"), ("/spellcode toggle", "Turn the tooltip line on or off")],
  tests=pick(spell, *range(1, 19))),
"ObjectCode": dict(
  commands=[("/objectcode near YARDS", "Scan for objects, 1 to 100 yards (default 10). GM only"), ("/objectcode target", "Get the nearest object's ID. GM only"),
    ("/objectcode NAME or ID", "Look up an object"), ("/objectcode stats", "Count known names"), ("/objectcode toggle", "Turn the tooltip line on or off")],
  tests=pick(obj, *range(1, 20))),
"StaffPanel": dict(
  commands=[("/staff", "Open or close the panel"), ("/staff WORDS", "Open it and search, for example /staff teleport"),
    ("/staff center", "Put the window back in the middle"), ("/staff reset", "Restore the original buttons and window position")],
  tests=pick(staff, *range(1, 35))),
"CraftFinder": dict(
  commands=[("/craft", "Open or close the window"), ("/craft WORDS", "Search, for example /craft arcanite"),
    ("/craft ITEM LINK", "Show what makes or uses an item. Shift-click the item to add it"), ("/craft tips", "Turn the item tooltip lines on or off"),
    ("/craft forget", "Clear this character's known recipes"), ("/craft center", "Move the window back to the middle")],
  tests=pick(craft, *range(1, 38))),
"LootLedger": dict(
  commands=[("/bossloot", "Open or close the window"), ("/bossloot WORDS", "Search, for example /bossloot ragnaros"),
    ("/bossloot ITEM LINK", "Show which bosses drop an item. Shift-click the item to add it"), ("/bossloot tips", "Turn the item tooltip lines on or off"),
    ("/bossloot center", "Move the window back to the middle")],
  tests=pick(loot, *range(1, 40))),
"ShopFinder": dict(
  commands=[("/shop", "Open or close the window"), ("/shop WORDS", "Search, for example /shop recipe"), ("/shop ITEM LINK", "Show who sells an item. Shift-click the item to add it"),
    ("/shop tips", "Turn the item tooltip lines on or off"), ("/shop forget", "Clear the recorded special prices"), ("/shop center", "Move the window back to the middle")],
  tests=pick(shop, *range(1, 47))),
"RareFinder": dict(
  commands=[("/rares", "Open or close the window"), ("/rares WORDS", "Search, for example /rares proto"), ("/rares alert, sound, pins, meow", "Turn each on or off"), ("/rares test", "Hear the alert"),
    ("/rares forget", "Clear sightings and timers"), ("/rares center", "Move the window back to the middle")],
  tests=pick(rare, *range(1, 35)) + pick(rare_map, *range(13)) + list(rare_pins.values())),
"QuestFinder": dict(
  commands=[("/quests", "Open or close the window"), ("/quests WORDS", "Search, for example /quests hogger"), ("/quests QUEST LINK", "Open a quest. Shift-click it to add the link"),
    ("/quests pins", "Turn the map marks on or off"), ("/quests areas", "Turn the shaded areas on or off"), ("/quests low", "Also mark low-level quests"), ("/quests forget", "Clear the maps it has learned"), ("/quests center", "Move the window back to the middle")],
  tests=pick(quest, *range(1, 49)) + list(t_areas.values())),
"PortFinder": dict(
  commands=[("/ports", "Open or close the window"), ("/ports WORDS", "Search, for example /ports dark portal"), ("/ports 45 60", "Go to map coordinates in your zone"),
    ("/ports back", "Go back to where you were"), ("/ports pins", "Turn the map pins on or off (default off)"), ("/ports center", "Move the window back to the middle")],
  tests=pick(port, *range(1, 50))),
"EventBoard": dict(
  commands=[("/events", "Open or close the window"), ("/events WORDS", "Search events and their quests, for example /events brewfest"), ("/events ask", "Ask the server what is running. GM only"),
    ("/events login", "Turn the message at login on or off"), ("/events center", "Move the window back to the middle")],
  tests=pick(event, *range(1, 44))),
}

DOCS['ItemGiver'] = dict(
  commands=[
    ('/give', 'Open the window'),
    ('/give WORDS or ITEM', 'Search, or open a shift-clicked item'),
    ('/give center', 'Center the window')],
  tests=list(t_itemgiver.values()))
DOCS['PlayerCard'] = dict(
  commands=[
    ('/card', 'Open for your target'),
    ('/card NAME', 'Open by name'),
    ('/card follow', 'Follow whoever you target, while the window is open'),
    ('/card private', 'Show or hide email and IP address'),
    ('/card center', 'Move the window back to the middle')],
  tests=list(t_playercard.values()))
DOCS['EventHost'] = dict(
  commands=[
    ('/host', 'Open the window'),
    ('/host stop', 'Stop countdowns, rolls and waiting commands'),
    ('/host center', 'Move the window back to the middle')],
  tests=list(t_eventhost.values()))
DOCS['AltTracker'] = dict(
  commands=[
    ('/alts', 'Open the window'),
    ('/alts WORDS', 'Find an item'),
    ('/alts forget NAME', 'Remove a character. Type it twice within 5 seconds'),
    ('/alts tips', 'Turn tooltip lines on or off'),
    ('/alts center', 'Move the window back to the middle')],
  tests=list(t_alttracker.values()))
DOCS['StepOut'] = dict(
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
  tests=list(t_step.values()))
DOCS['KickWatch'] = dict(
  commands=[
    ('/kw', 'Open the options page'),
    ('/kw test', 'Show a sample'),
    ('/kw unlock, lock', 'Move the bar'),
    ('/kw target, sound, announce', 'Turn each on or off'),
    ('/kw center', 'Move the bar back to the middle')],
  tests=list(t_kickwatch.values()))
DOCS['PullCheck'] = dict(
  commands=[
    ('/pullcheck', 'Open or close'),
    ('/pullcheck food, flask', 'Turn each check on or off'),
    ('/pullcheck auto, boss', 'Turn opening by itself on or off'),
    ('/pullcheck ready', 'Start a ready check'),
    ('/pullcheck tell', 'Post the problems'),
    ('/pullcheck center', 'Move the window back to the middle')],
  tests=list(t_pullcheck.values()))
DOCS['RepPlanner'] = dict(
  commands=[
    ('/rep', 'Open the window'),
    ('/rep NAME', 'Find a faction'),
    ('/rep rate NUMBER', "Your server's reputation rate"),
    ('/rep known', 'List only factions you have met'),
    ('/rep center', 'Move the window back to the middle')],
  tests=list(t_repplanner.values()))
DOCS['DungeonGuide'] = dict(
  commands=[
    ('/dungeon', 'Open the window'),
    ('/dungeon NAME', 'Open a place, or search'),
    ('/dungeon center', 'Center the window')],
  tests=list(t_dungeonguide.values()))
DOCS["FightMeter"] = dict(
  commands=[("/meter", "Show or hide the small meter"), ("/meter graph", "Open the graph"), ("/meter report", "Report what the meter shows"),
    ("/meter damage, healing, taken", "Choose what to show"), ("/meter both", "Graph of damage done and taken"), ("/meter fight, instance", "Last fight or the whole instance"), ("/meter healed, avoidable, deaths, activity, interrupts, uptime, misses, bests", "The other measurements"), ("/meter dps, friendly, absorbs, overheal, dots, hots, dispels, dispelled, ress, ccbreak, mana, energy, rage, runic", "What Recount measures as well"), ("/meter recount", "Count time like Recount, or over the length of the fight"), ("/meter outside, dungeons, pvp, bossonly, askgroup", "Where to count, which fights to keep, and whether to ask about clearing in a new group"), ("/meter lock, center", "Lock it, or bring it back"), ("/meter reset", "Clear all numbers")],
  tests=list(t_fightmeter.values()) + list(t_fightmeter_more.values()) + list(t_fightmeter_menus.values()) + list(t_fightmeter_dps.values()))
DOCS["MapLayers"] = dict(
  commands=[("/layers", "Open the map with the menu"), ("/layers side", "Show or leave out the other side"), ("/layers mine", "Only useful trainers, or all"),
    ("/layers NAME", "Switch one layer: flight, inn, mail, repair, bank, auction, stable, class, profession, door, fish, craft or chest"), ("/layers forget", "Untick all chests. Type it twice within 5 seconds")],
  tests=list(t_maplayers.values()))
DOCS["PartyPins"] = dict(
  commands=[("/pins", "Open or close the list"), ("/pins here TEXT", "Pin where you stand"), ("/pins sync", "Ask everybody for their notes"), ("/pins unhide", "Bring hidden notes back"),
    ("/pins clear", "Remove all notes from other players on your side. Type it twice within 5 seconds"), ("/pins shown, alert, guild", "Switch notes on the map, messages, or guild notes"), ("/pins center", "Move the window back to the middle")],
  tests=list(t_pins.values()))
DOCS["BestInSlot"] = dict(
  commands=[("/bis", "Open or close the window"), ("/gear, /bis upgrades", "Better gear for each slot. All other /bis commands work with /gear too"), ("/stats, /bis stats", "Stats and formulas"), ("/stats front", "Attacks from the front or from behind"), ("/bis guide", "Follow the stat priorities of the guide, or the built-in weights"), ("/bis tips", "The line in item tooltips, on or off"), ("/bis crafted, tokens, world", "Count crafted gear, gear for emblems, or rare world drops"), ("/bis caps", "Defense, hit and expertise caps first, or by value"), ("/bis era", "At level 60 and 70: only gear of that expansion, or newer too"),
    ("/bis unskip", "Bring back pieces you left out"), ("/bis items", "Which items it uses: add auto, original or standard to change it"), ("/bis ranks", "Gear that needs a PvP rank, on or off"), ("/bis weights", "Show the stat weights"), ("/bis weight STAT NUMBER", "Change one"), ("/bis hit PERCENT", "Hit you get from talents and group, in place of what the addon reads: a whole number, at most 17"),
    ("/bis haste PERCENT, crit PERCENT", "Haste or crit that your group gives you, for their limits"),
    ("/bis weights reset", "Back to the original weights"), ("/bis center", "Move the window back to the middle")],
  tests=list(t_bis.values()) + list(t_bis_guide.values()) + list(t_bis_guide1.values()) + list(t_bis_guide2.values()) + list(t_bis_up.values()) + list(t_bis_weapons.values()) + list(t_stat.values()) + list(t_bis1.values()) + list(t_bis2.values())[1:] + list(t_bis3.values())[1:] + list(t_bis_talents.values()) + list(t_bis_limits.values()) + list(t_bis_heal.values()) + list(t_bis_rules1.values()) + list(t_bis_rules2.values())
    + [check for part in (t_bis_original, t_bis_original1, t_bis_original2, t_bis_original3, t_bis_original4) for check in part.values()])
DOCS["TalentPlanner"] = dict(
  commands=[("/planner", "Open or close the window"), ("/planner me", "Your own talents"), ("/planner CODE", "Open a code"), ("/planner NAME", "Open a saved plan"), ("/planner center", "Move the window back to the middle")],
  tests=list(t_talent.values()))
DOCS["PetFinder"] = dict(
  commands=[("/pets", "Open or close the window"), ("/pets WORDS", "Search, for example /pets spirit beast"), ("/pets pins", "Marks on the world map on or off"), ("/pets mine", "Only beasts up to your level, or all"), ("/pets center", "Move the window back to the middle")],
  tests=list(t_pet.values()))
DOCS["TrainerPlan"] = dict(
  commands=[("/train", "Open or close the window"), ("/train MINING", "A profession, or riding"), ("/train tell", "Messages at a new level on or off"), ("/train center", "Move the window back to the middle")],
  tests=list(t_train.values()))
DOCS["SetTracker"] = dict(
  commands=[("/sets", "Open or close the window"), ("/sets WORDS", "Search, for example /sets bloodfang"), ("/sets center", "Move the window back to the middle")],
  tests=list(t_set.values()))
DOCS["MorphBox"] = dict(
  commands=[("/morph", "Open or close the window"), ("/morph WORDS", "Search, for example /morph murloc"), ("/morph reset", "Back to your own look"), ("/morph center", "Move the window back to the middle")],
  tests=list(t_morph.values()))

DOCS["MatFinder"] = dict(
  commands=[("/mats", "Open or close the window"), ("/mats NAME", "Look up a material, for example /mats thorium bar"), ("/mats [item link]", "The same with a link or an item number"),
    ("/mats tips", "Recipes on tooltips on or off"), ("/mats mine", "Tooltips: only your professions, or all"), ("/mats forget", "Forget which recipes you know"), ("/mats center", "Move the window back to the middle")],
  tests=list(t_mats.values()))

DOCS["ProfessionLedger"] = dict(
  commands=[("/pl", "Open or close the window"), ("/pl tier auto", "Read the progression tier from the server"), ("/pl tier 0-18", "Set the tier by hand, for example /pl tier 8"),
    ("/pl reagents auto", "Notice which reagents your client has"), ("/pl reagents stock", "Always show the reagents of the unchanged client"), ("/pl reagents patched", "Always show those of the Individual Progression patch"),
    ("/pl minimap", "Minimap button on or off"), ("/pl reset", "Move the window back to the middle")],
  tests=list(t_ledger.values()))

for name in "CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel".split():
    DOCS[name]["tests"] = list(DOCS[name]["tests"]) + [t for t in style.values() if t.startswith(name)]

CSS = """body{font:10.5pt/1.45 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:24pt;margin:0;line-height:1.1}h1 small{font-size:12pt;font-weight:normal;color:#555e66}
.lead{font-size:11.5pt;color:#39424b;margin:5pt 0 9pt}h2{font-size:13.5pt;margin:15pt 0 5pt;border-bottom:1.5pt solid #26547c;padding-bottom:2pt;break-after:avoid}h3{font-size:11pt;margin:10pt 0 3pt;color:#26547c;break-after:avoid}
p{margin:5pt 0;orphans:3;widows:3}ul,ol{margin:4pt 0;padding-left:17pt}li{margin:2.5pt 0;break-inside:avoid}code{white-space:nowrap;font:9.3pt 'Liberation Mono',monospace;background:#eef2f5;padding:0 2pt;border-radius:2pt}
table{border-collapse:collapse;width:100%;margin:6pt 0}td,th{text-align:left;vertical-align:top;padding:3.5pt 7pt;border-bottom:.6pt solid #cfd6dc}th{background:#eef2f5;font-size:9.5pt}td:first-child{font-weight:bold}
.cmd td:first-child{width:38%;font-weight:normal}.cmd code{background:none;padding:0;white-space:normal}tr,figure,.two,.short{break-inside:avoid}tr:nth-child(-n+2){break-after:avoid}tr:nth-last-child(-n+2){break-before:avoid}figure{margin:8pt 0}img{display:block;max-width:100%;margin:auto;border:.6pt solid #cfd6dc;box-sizing:border-box}
figcaption{font-size:9pt;color:#555e66;margin-top:3pt;text-align:center}.two{display:flex;gap:0 12pt;align-items:flex-end}.two figure{flex:1 1 45%;min-width:0}.about{font-size:9.5pt;color:#454e57}"""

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


# The guides are Markdown files in tools/guides, one for each addon. Only what they use is understood here:
# ## and ### headings, paragraphs, "- " and "1. " lists, | tables |, `code`, **bold**, *italic* and ![caption](picture).
# A picture is a file in docs/screenshots without its ending. Pictures in lines right after each other stand side by side.
def words(text):
    codes = []
    text = re.sub(r"`([^`]+)`", lambda m: codes.append(m[1]) or f"\0{len(codes) - 1}\0", text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", esc(text, quote=False))
    text = re.sub(r"(?<![*\w])\*(?![*\s])(.+?)(?<![*\s])\*(?![*\w])", r"<em>\1</em>", text)
    return re.sub("\0(\\d+)\0", lambda m: f"<code>{esc(codes[int(m[1])], quote=False)}</code>", text)


def figure(caption, picture, two):
    file = root / "docs/screenshots" / f"{picture}.png"
    wide, tall = struct.unpack(">II", file.read_bytes()[16:24])
    # Small pictures are not blown up, and tall ones stay below half a page.
    width = min(3.4 if two else 7, wide / (100 if picture.startswith("in-game/") else 150), (3.4 if two else 3.9) * wide / tall)
    return f'<figure><img src="file://{file}" style="width:{width:.2f}in" alt=""><figcaption>{words(caption)}</figcaption></figure>'


def guide(text):
    out = []
    for block in re.split(r"\n\s*\n", text.strip()):
        lines = block.split("\n")
        pictures = [re.fullmatch(r"!\[(.*)\]\((.+)\)", line) for line in lines]
        if all(pictures):
            figures = "".join(figure(m[1], m[2], len(pictures) > 1) for m in pictures)
            out.append(f'<div class="two">{figures}</div>' if len(pictures) > 1 else figures)
        elif block.startswith("### "): out.append(f"<h3>{words(block[4:])}</h3>")
        elif block.startswith("## "): out.append(f"<h2>{words(block[3:])}</h2>")
        elif block.startswith("|"):
            cells = [[words(cell.strip().replace("\1", "|")) for cell in line.replace("\\|", "\1").strip().strip("|").split("|")] for line in lines]
            out.append("<table" + (' class="short"' if len(cells) < 12 else "") + "><thead><tr>" + "".join(f"<th>{c}</th>" for c in cells[0]) + "</tr></thead>" + "".join("<tr>" + "".join(f"<td>{c}</td>" for c in row) + "</tr>" for row in cells[2:]) + "</table>")
        elif re.match(r"- |\d+\. ", block):
            tag = "ul" if block[0] == "-" else "ol"
            out.append(f"<{tag}>" + "".join(f"<li>{words(re.sub(r'^(- |[0-9]+[.] )', '', line))}</li>" for line in lines) + f"</{tag}>")
        else: out.append(f"<p>{words(' '.join(lines))}</p>")
    return out


for name, d in DOCS.items():
    if not (root / "tools/guides" / f"{name}.md").exists(): continue       # no guide yet, so its PDF stays as it is
    text = (root / "tools/guides" / f"{name}.md").read_text(encoding="utf-8")
    parts = guide(text)
    parts[0] = parts[0].replace("<p>", '<p class="lead">', 1)
    also = " ".join(f"`{'`, `'.join(o)}` {'does' if len(o) == 1 else 'do'} the same as `{c}`." for c, o in other_names(name, " ".join(c for c, _ in d["commands"]).replace(",", "").split()).items() if o)
    commands = '<h2>Commands</h2><table class="cmd">' + "".join(f"<tr><td><code>{esc(a)}</code></td><td>{esc(b)}</td></tr>" for a, b in d["commands"]) + f"</table><p>{words(also)}</p>"
    parts.insert(parts.index("<h2>Limitations</h2>"), commands)
    pictures = re.findall(r"^!\[.*\]\((.+)\)$", text, re.M)
    drawn = [p for p in pictures if not p.startswith("in-game/")]
    about = "All pictures are from the game." if not drawn else ("The pictures were" if len(drawn) == len(pictures) else "Some of the pictures are from the game. The others were") + " drawn by the addon's own code in a simulated game, so fonts, icons and map art look different there."
    (work / f"doc-{name}.html").write_text(f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>{name}</title><style>{CSS}</style>
<h1>{name} <small>version {version(name)}</small></h1>
{"".join(parts)}
<h2>Installing and testing</h2><p>Copy the folder <b>{name}</b> into <b>World of Warcraft\\Interface\\AddOns</b> and start the game again. It is made for version 3.3.5a.</p>
<p class="about">{about if pictures else ""} The addon passed all {len(d['tests'])} of its automatic tests in the simulated game on {date} UTC. The full list is in docs/test-log.txt.</p></html>""", encoding="utf-8")
