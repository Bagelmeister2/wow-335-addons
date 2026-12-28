"""Builds the GM command guide. commands.txt holds the text; levels.json holds
each command's default access level and console flag, taken from AzerothCore."""
import html, json, sys
from pathlib import Path

here = Path(__file__).parent
levels = json.loads((here / "levels.json").read_text())
WHO = {0: "Player", 1: "Mod", 2: "GM", 3: "Admin"}
PERMANENT = set("""account delete|character erase|character deleted delete|character deleted purge|npc delete|gobject delete
|bags clear|pet delete|guild delete|arena disband|arena season deleteteams|ticket delete|ticket reset|reset level|reset talents
|reset spells|reset honor|reset achievements|reset items equipped|reset items bags|reset items allbags|reset items bank
|reset items keyring|reset items currency|reset items vendor_buyback|reset items all|reset all|teleport del|npc delete item""".replace("\n", "").split("|"))
esc = html.escape

sections, reloads = [], sorted(c[7:] for c in levels if c.startswith("reload "))
for line in (here / "commands.txt").read_text().splitlines():
    if line.startswith("# "):
        sections.append((line[2:], []))
    elif line.strip():
        sections[-1][1].append(line.split("|"))
listed = {c for _, rows in sections for c, _, _ in rows} | {"reload " + r for r in reloads}
assert listed == set(levels), listed ^ set(levels)
assert PERMANENT <= listed, PERMANENT - listed

def row(cmd, args, text):
    level, console = levels[cmd]
    tag = ' <span class="perm">PERMANENT</span>' if cmd in PERMANENT else ""
    return (f'<tr><td class="c"><b>.{esc(cmd)}</b> {esc(args)}</td><td>{esc(text)}{tag}</td>'
            f'<td class="w l{level}">{WHO[level]}{" &#9642;" if console == "Y" else ""}</td></tr>')

toc = "".join(f'<li><a href="#s{i}">{esc(t)}</a> <i>{len(r)}</i></li>' for i, (t, r) in enumerate(sections))
toc += f'<li><a href="#reload">Reload database tables</a> <i>{len(reloads)}</i></li>'
body = "".join(f'<h2 id="s{i}">{esc(t)}</h2><table class="cmds"><thead><tr><th>Type this</th><th>What it does</th><th>Who</th></tr></thead>'
               f'<tbody>{"".join(row(*r) for r in rows)}</tbody></table>' for i, (t, rows) in enumerate(sections))
groups = [r for r in reloads if r == "all" or r.startswith("all ")]
tables = [r for r in reloads if r not in groups]

EXAMPLES = [
  ("Give a player an item", [".lookup item hearthstone", ".additem Bob 6948"], "Find the ID first, then give the item. 6948 is the Hearthstone."),
  ("Go to a player", [".appear Bob"], "Use .summon Bob to bring them to you instead."),
  ("Go to a city", [".teleport stormwind"], "Use .lookup teleport storm to search for place names."),
  ("Give money", [".modify money 100g"], "Select the player first. For someone offline, use .send money."),
  ("Finish a broken quest", [".lookup quest NAME", ".quest complete ID", ".quest reward ID"], "Select the player first."),
  ("Free a stuck player", [".unstuck Bob inn"], "Works while they are online."),
  ("Mute a player", [".mute Bob 30m Spamming"], "Undo it with .unmute Bob."),
  ("Ban an account", [".ban playeraccount Bob 7d Cheating"], "Use -1 as the time for a permanent ban."),
  ("Spawn an NPC", [".lookup creature NAME", ".npc add ID"], "Remove it by selecting it and typing .npc delete."),
  ("Make someone a GM", [".account set gmlevel ACCOUNT 2 -1"], "Uses the account name. They must log in again."),
]
examples = "".join(f'<tr><td>{esc(a)}</td><td class="c">{"<br>".join(f"<b>{esc(x)}</b>" for x in b)}</td><td>{esc(c)}</td></tr>' for a, b, c in EXAMPLES)

CSS = """body{font:9.5pt/1.36 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:25pt;margin:0}.lead{font-size:12pt;color:#454e57;margin:3pt 0 10pt}
h2{font-size:13.5pt;margin:15pt 0 4pt;color:#1d4566;break-after:avoid}h3{font-size:11pt;margin:11pt 0 3pt;break-after:avoid}p{margin:4pt 0}
table{border-collapse:collapse;width:100%;table-layout:fixed}td,th{text-align:left;vertical-align:top;padding:3pt 5pt;border-bottom:.6pt solid #d3dae0;overflow-wrap:break-word}
th{background:#1d4566;color:#fff;font-size:8.5pt}thead{display:table-header-group}tr{break-inside:avoid}.c{font:8.4pt/1.4 'Liberation Mono',monospace}
.cmds th:nth-child(1){width:46%}.cmds th:nth-child(3){width:11%}.w{font-size:8.5pt;font-weight:bold;white-space:nowrap}.l0{color:#2d7a3a}.l1{color:#1d6fa5}.l2{color:#8a5a00}.l3{color:#a52a2a}
.perm{font-size:7pt;font-weight:bold;color:#fff;background:#a52a2a;padding:0 3pt;border-radius:2pt;white-space:nowrap}.note{background:#fdf3e1;border-left:3pt solid #d08a1d;padding:5pt 8pt;margin:8pt 0;break-inside:avoid}
.toc{columns:2;list-style:none;padding:0;margin:4pt 0}.toc li{break-inside:avoid;padding:1.2pt 0}.toc a{color:#1d4566;text-decoration:none;font-weight:bold}.toc i{color:#77808a;font-style:normal;font-size:8.5pt}
.names{columns:3;font:7.6pt/1.5 'Liberation Mono',monospace;list-style:none;padding:0;margin:4pt 0}.names li{break-inside:avoid;overflow-wrap:anywhere}.k td:first-child{width:21%;font-weight:bold}.e td:first-child{width:23%;font-weight:bold}.e td:nth-child(2){width:39%}.src{font-size:8.5pt;color:#555e66}"""

Path(sys.argv[1]).write_text(f"""<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>GM Commands</title><style>{CSS}</style>
<h1>GM Commands</h1><p class="lead">All {len(levels)} commands in AzerothCore for WoW 3.3.5a: what to type and what each one does.</p>
<p class="note"><b>These work on AzerothCore private servers.</b> Commands belong to the server software, so TrinityCore, CMaNGOS and custom servers differ. Blizzard's own servers do not let players use GM commands.</p>
<h2>How to use a command</h2>
<p>Type it in the chat box and press Enter. Every command starts with a dot, for example <span class="c"><b>.gm on</b></span>.</p>
<table class="k">
<tr><td>WORDS IN CAPITALS</td><td>Replace with your own value. <span class="c">.appear PLAYER</span> becomes <span class="c">.appear Bob</span>.</td></tr>
<tr><td>[Square brackets]</td><td>Optional. Do not type the brackets.</td></tr>
<tr><td>A/B</td><td>Choose one. <span class="c">on/off</span> means type on or off.</td></tr>
<tr><td>"Quotes"</td><td>Type the quotation marks.</td></tr>
<tr><td>Selecting a target</td><td>Many commands act on whoever you have selected. If [PLAYER] is optional, the selected player is used, or yourself.</td></tr>
<tr><td>TIME</td><td>Combine d, h, m and s: <span class="c">1d12h</span>, <span class="c">30m</span>.</td></tr>
<tr><td>MONEY</td><td>Use g, s and c: <span class="c">10g50s</span>. A plain number is copper; 10000 is 1 gold.</td></tr>
<tr><td>IDs</td><td>Find them with the <span class="c">.lookup</span> commands. ITEM, NPC, QUEST and SPELL mean the ID. SPAWN means one placed copy, shown by <span class="c">.npc info</span> or <span class="c">.gobject near</span>.</td></tr>
<tr><td>Help in the game</td><td><span class="c">.help COMMAND</span> shows built-in help. <span class="c">.commands</span> lists what you can use.</td></tr>
</table>
<h2>Who can use what</h2>
<table class="k">
<tr><td class="l0">Player (0)</td><td>Everyone, unless the server turns off AllowPlayerCommands.</td></tr>
<tr><td class="l1">Mod (1)</td><td>Moderators: chat, mutes, bans and tickets.</td></tr>
<tr><td class="l2">GM (2)</td><td>Game masters: teleporting, items, NPCs and most tools.</td></tr>
<tr><td class="l3">Admin (3)</td><td>Administrators: accounts, resets and the server itself.</td></tr>
</table>
<p>Each level includes the ones below it. These are the defaults; an administrator can change them. A square (&#9642;) means the command also works in the server console, where you leave off the dot and must name the player.</p>
<p>To make the first administrator, type this in the server console: <span class="c"><b>account set gmlevel ACCOUNT 3 -1</b></span></p>
<p class="note"><span class="perm">PERMANENT</span> marks commands that delete or erase something for good. Check your target and back up the database first. Other commands can also have lasting effects.</p>
<h2>Common jobs</h2><table class="e">{examples}</table>
<h2>Contents</h2><p>Click a section to jump to it. The number is how many commands it has.</p><ul class="toc">{toc}</ul>
{body}
<h2 id="reload">Reload database tables</h2>
<p>These load a table again after you edit the database, so you do not need to restart the server. Type <span class="c"><b>.reload NAME</b></span>, for example <span class="c"><b>.reload smart_scripts</b></span>. All need Admin and also work in the console. Some changes appear only after players relog, or still need a restart.</p>
<p><span class="c"><b>.reload config</b></span> reloads the settings file. <span class="c"><b>.reload creature_template</b></span> needs one or more NPC IDs after it.</p>
<h3>Reload a whole group</h3><ul class="names">{"".join(f"<li>.reload {esc(r)}</li>" for r in groups)}</ul>
<h3>Reload one table</h3><ul class="names">{"".join(f"<li>{esc(r)}</li>" for r in tables)}</ul>
<h2>About this guide</h2>
<p class="src">The command names, values and default access levels come from the AzerothCore source code and permission tables, commit 3d06f4f, 28 December 2026. Newer or older versions may differ. The commands were checked against the source code, not run on a live server. Source: github.com/azerothcore/azerothcore-wotlk, src/server/scripts/Commands.</p></html>""")
