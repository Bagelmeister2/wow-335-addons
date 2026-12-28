"""Builds the review document listing spreadsheets that can be made. Usage: make_plan.py out.html"""
import html, sys
esc = html.escape
DONE = [("Items", "Green, blue, purple and orange items: level, slot and where to get them", "27,147"),
        ("NPCs", "Every NPC: title, level, role and location", "29,945"),
        ("Quests", "Every quest: level, side, zone, who starts and ends it", "9,464"),
        ("Objects", "Every object: type, location and quests", "21,580"),
        ("Teleports", "Places, doorways and graveyards, with the command for each", "2,950"),
        ("Spells (partial)", "Only the spells in AzerothCore's own database. See D1 for the full list", "4,490"),
        ("GM commands (PDF)", "What to type, what it does and who can use it", "665")]
GROUPS = [
 ("A", "Running the server", "For owners and administrators.", [
  ("Server settings", "Every option in worldserver.conf, its default and a plain explanation", "608 settings"),
  ("World events", "Event IDs, how often they repeat and how long they last", "182 events"),
  ("Dungeon and raid access", "Level, item level, quest and key needed for each difficulty", "121 entries"),
  ("GM commands", "The PDF guide as a sortable spreadsheet", "665 commands"),
  ("Staff permissions", "Which account levels can do what by default", "Not counted"),
  ("Battleground settings", "Player counts, level ranges and start places", "13 battlegrounds"),
  ("Turned-off content", "Quests, spells and maps AzerothCore disables, with its reason", "Not counted"),
  ("Database map", "Every table and column, and what each table is for", "447 tables")]),
 ("B", "Loot and money", "For players, and for balancing the economy.", [
  ("Boss loot", "Each boss's drops with drop chances, by dungeon and difficulty", "93,004 creature loot entries"),
  ("Vendors", "Who sells what, where, the price and limited stock", "37,776 entries"),
  ("Chests and containers", "What is inside each chest, lockbox and bag, with chances", "21,237 entries"),
  ("Ore and herbs", "Every node with its zone area and coordinates", "29,581 spawns"),
  ("Fishing", "What can be caught, the skill needed and where schools appear", "251 catches, 1,883 schools"),
  ("Gathering and processing", "Results of skinning, milling, prospecting and disenchanting", "2,156 entries"),
  ("Pickpocketing", "What rogues can steal from each enemy", "13,525 entries"),
  ("Profession discoveries", "Recipes learned by chance, and chances to make extra items. Recipe names need the D1 file", "574 entries")]),
 ("C", "Playing and world building", "For players, quest designers and developers.", [
  ("Leveling", "Experience needed for each level and earned by exploring", "159 entries"),
  ("Class and pet stats", "Base health, mana and stats at every level", "3,546 entries"),
  ("Reputation", "Which enemies give reputation, how much and up to what rank", "2,223 enemies"),
  ("Rare spawns", "Rare NPCs with level, place and respawn time", "505 NPCs"),
  ("City services", "Trainers, innkeepers, flight masters, banks, mailboxes and stables", "Over 1,000 places"),
  ("Boss list", "Every dungeon and raid boss with its IDs, for scripts and encounters", "612 encounter entries"),
  ("Quest chains", "Quests laid out in order, step by step", "9,464 quests"),
  ("Spawn list", "Every placed NPC with coordinates and respawn time", "150,852 spawns"),
  ("NPC weapons", "Which items each NPC visibly holds", "10,864 sets"),
  ("Faction change swaps", "Which items, quests and titles are exchanged in a faction change", "1,395 items, plus others"),
  ("Weather", "Chance of rain, snow and storms by zone and season", "35 zones")])]
NEEDS = [
 ("D1", "Full spell list", "Name, ID, rank, level, class and school. The tool to make it is ready"),
 ("D2", "Trainers", "Who teaches what, the cost and level. AzerothCore has 6,463 entries, but no spell names"),
 ("D3", "Crafting recipes", "Materials and results. This would also fill gaps in the item list"),
 ("D4", "Talents and glyphs", "Every talent and glyph, by class"),
 ("D5", "Achievements and titles", "Names, points and rewards"),
 ("D6", "Mounts and companion pets", "How to get each one"),
 ("D7", "Item sets, gems and enchants", "Set pieces, gem stats and enchant effects"),
 ("D8", "Flight paths", "Every route, its cost and connections")]
OWN = [
 ("E1", "Population report", "Characters by level, class, race and faction"),
 ("E2", "Economy report", "Gold in circulation, auction prices and rare items owned"),
 ("E3", "Guild and arena report", "Members, ranks and ratings"),
 ("E4", "Staff report", "Bans, mutes, tickets and GM command logs"),
 ("E5", "Your changes", "Custom items, NPCs and quests that differ from standard AzerothCore")]
box = '<span class="b"></span>'
vote = f'<td class="v">{box}{box}{box}</td>'
total = sum(len(g[3]) for g in GROUPS) + len(NEEDS) + len(OWN)
done = "".join(f"<tr><td><b>{esc(a)}</b></td><td>{esc(b)}</td><td class='n'>{c}</td></tr>" for a, b, c in DONE)
main = ""
for letter, title, who, rows in GROUPS:
    main += f'<h2>{letter}. {esc(title)}</h2><p>{esc(who)}</p><table class="t"><thead><tr><th>Code</th><th>Spreadsheet</th><th>What it would show</th><th>Size</th><th>High / Med / Low</th></tr></thead><tbody>'
    main += "".join(f"<tr><td><b>{letter}{i}</b></td><td><b>{esc(a)}</b></td><td>{esc(b)}</td><td>{esc(c)}</td>{vote}</tr>" for i, (a, b, c) in enumerate(rows, 1)) + "</tbody></table>"
short = lambda rows: '<table class="s"><thead><tr><th>Code</th><th>Spreadsheet</th><th>What it would show</th><th>High / Med / Low</th></tr></thead><tbody>' + "".join(
    f"<tr><td><b>{a}</b></td><td><b>{esc(b)}</b></td><td>{esc(c)}</td>{vote}</tr>" for a, b, c in rows) + "</tbody></table>"
CSS = """body{font:10pt/1.42 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:23pt;margin:0;line-height:1.15}.lead{font-size:12pt;color:#454e57;margin:4pt 0 12pt}
h2{font-size:14pt;color:#1d4566;margin:18pt 0 3pt;break-after:avoid}p{margin:3pt 0 6pt}table{border-collapse:collapse;width:100%;table-layout:fixed}td,th{text-align:left;vertical-align:top;padding:4.5pt 6pt;border-bottom:.6pt solid #d3dae0}
th{background:#1d4566;color:#fff;font-size:8.5pt}thead{display:table-header-group}tr{break-inside:avoid}h2+p{break-after:avoid}h2.new{break-before:page}.t th:nth-child(1),.s th:nth-child(1){width:7%}.t th:nth-child(2){width:21%}.t th:nth-child(4){width:16%}.t th:nth-child(5),.s th:nth-child(4){width:14%}.s th:nth-child(2){width:26%}
.d th:nth-child(1){width:24%}.d th:nth-child(3){width:14%}.n{text-align:right}.v{white-space:nowrap;text-align:center}.b{display:inline-block;width:10pt;height:10pt;border:1pt solid #56616b;margin:1pt 5pt 0}
.note{background:#fdf3e1;border-left:3pt solid #d08a1d;padding:6pt 9pt;margin:9pt 0;break-inside:avoid}ol,ul{margin:4pt 0;padding-left:17pt}li{margin:2pt 0}.w{height:19pt;border-bottom:.8pt solid #8a949d}.keep{break-inside:avoid}.src{font-size:8.8pt;color:#555e66}"""
open(sys.argv[1], "w").write(f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>AzerothCore spreadsheets: what to make next</title><style>{CSS}</style>
<h1>AzerothCore spreadsheets: what to make next</h1><p class="lead">For review. World of Warcraft 3.3.5a private server.</p>
<p>AzerothCore is free, open-source software for running a WoW 3.3.5a server. Its database can be turned into searchable spreadsheets. Seven references are already made. This document lists {total} more that could be made, so you can say which would help most.</p>
<div class="note"><b>What we need from you:</b> mark each idea High, Medium or Low, or leave it blank to skip it. You can also just reply with your top five codes, such as A1, B1 and C4.</div>
<h2>Our suggestion</h2><ol><li><b>A1, Server settings.</b> Puts every option in one searchable place.</li><li><b>B1, Boss loot.</b> Adds drop chances, which the item list does not have.</li><li><b>D1, Full spell list.</b> The tool is ready and needs only one file.</li></ol>
<h2>Already made</h2><table class="d"><thead><tr><th>Reference</th><th>What it shows</th><th>Entries</th></tr></thead><tbody>{done}</tbody></table>
<p>These show standard AzerothCore data. Anything custom on your server is not in them. The spells and some item sources are incomplete.</p>
<h2 class="new">Ready to make now</h2><p>Groups A, B and C use AzerothCore's open data, so nothing else is needed.</p>{main}
<h2>D. Needs game files from the server</h2><p>The names in these lists are in the WoW client's data files, not in AzerothCore's database. The server owner can supply the "dbc" folder from the server's data directory.</p>{short(NEEDS)}
<h2>E. Needs a copy of your server's database</h2><p>These describe your own server and its players.</p>{short(OWN)}
<div class="note"><b>Protect player privacy.</b> The account database holds email addresses, IP addresses and login data. Leave those columns out before sharing a copy, and share E2 to E4 with staff only.</div>
<h2>Not suggested</h2><ul><li><b>Story text.</b> NPC dialogue, quest text and in-game books are Blizzard's writing. The lists use names and facts only.</li><li><b>Artwork.</b> Icons, maps and models also belong to Blizzard.</li><li><b>Internal tables.</b> Creature AI steps, movement paths and script links are hard to read outside the database. The database map (A8) says what they are for.</li></ul>
<div class="keep"><h2>Your feedback</h2><table><tr><td style="width:50%">Name</td><td>Date</td></tr></table><p style="margin-top:9pt">Top five codes, in order:</p><div class="w"></div><p style="margin-top:9pt">Anything missing, or changes you would like:</p><div class="w"></div><div class="w"></div><div class="w"></div><div class="w"></div></div>
<h2>About the numbers</h2><p class="src">Sizes were counted on 28 December 2026 from AzerothCore's standard database files (GPL-2.0), commit 3d06f4f: github.com/azerothcore/azerothcore-wotlk. They show how much source data exists. A finished spreadsheet may have fewer rows after duplicates and test entries are removed. "Not counted" means the data exists but was not measured.</p></html>""")
print(total)
