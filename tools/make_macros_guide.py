"""Writes docs/macros-guide.md and docs/pdf/Macros-Guide.pdf.

    python tools/make_macros_guide.py

The command tables come from tools/make_pdfs.py, so they stay in step with the addons.
The text is in tools/macros-guide-text.md. Needs the markdown package, and Node with Playwright for the PDF.
"""
import ast
import re
import subprocess
import tempfile
from pathlib import Path

import markdown

ROOT = Path(__file__).resolve().parents[1]
GM = ["EventHost", "ItemGiver", "MorphBox", "PlayerCard", "PortFinder", "StaffPanel"]
OTHER_NAMES = {"/alts": "/alttracker", "/bis": "/bestinslot", "/kw": "/kickwatch", "/meter": "/fightmeter", "/pullcheck": "/pch", "/pl": "/proledger"}
# Commands that the feature PDFs leave out.
MORE = {"ReadyWatch": [("/rwatch auto", "Icons for every longer cooldown, or only for pinned ones"), ("/rwatch test", "Show a sample pop-up and play the sound")],
        "AltTracker": [("/alts center", "Move the window back to the middle")],
        "EventHost": [("/host center", "Move the window back to the middle")], "KickWatch": [("/kw center", "Move the bar back to the middle")],
        "PullCheck": [("/pullcheck center", "Move the window back to the middle")], "PlayerCard": [("/card center", "Move the window back to the middle")]}

# addon, what the switch does, command
SWITCHES = [
    ("Bars and alerts", [
        ("ReadyWatch", "Countdown numbers on the action bars", "/rwatch numbers"), ("ReadyWatch", "Separate row of icons", "/rwatch icons"),
        ("ReadyWatch", "Sound when a cooldown is ready", "/rwatch sound"), ("ReadyWatch", "Pop-up when a cooldown is ready", "/rwatch alert"),
        ("TempoBars", "Target cast bar", "/tempo target"), ("TempoBars", "Global cooldown bar", "/tempo gcd"), ("TempoBars", "Cooldown bars", "/tempo cooldowns"),
        ("TempoBars", "Latency time", "/tempo latency"), ("TempoBars", "Tick marks on channels", "/tempo ticks"), ("TempoBars", "Its sounds and ReadyWatch's together", "/tempo sound"),
        ("KickWatch", "Your target, or only your focus", "/kw target"), ("KickWatch", "Sound", "/kw sound"), ("KickWatch", "Tell the group about your interrupts", "/kw announce"),
        ("StepOut", "Sound", "/stepout sound"), ("StepOut", "Red edge around the screen", "/stepout flash"), ("StepOut", "Lava, slime and fire", "/stepout lava"),
        ("RareFinder", "Alert when a rare is near", "/rares alert"), ("RareFinder", "Sound of that alert", "/rares sound"), ("RareFinder", "Meow instead of the usual sound", "/rares meow")]),
    ("Fights and groups", [
        ("FightMeter", "The small meter", "/meter"), ("FightMeter", "Lock it in place", "/meter lock"), ("FightMeter", "Time like Recount, or the length of the fight", "/meter recount"),
        ("FightMeter", "Count outside, in dungeons, in battlegrounds", "/meter outside|/meter dungeons|/meter pvp"), ("FightMeter", "Keep only boss fights", "/meter bossonly"),
        ("PullCheck", "Look for food, look for flasks", "/pullcheck food|/pullcheck flask"), ("PullCheck", "Open on a ready check, open for a boss", "/pullcheck auto|/pullcheck boss"),
        ("PartyPins", "Notes on the map, messages, guild notes", "/pins shown|/pins alert|/pins guild")]),
    ("Maps", [
        ("LodeMap", "All ore marks", "/lode toggle"), ("LodeMap", "Only ore for your skill", "/lode skill"), ("BloomMap", "All herb marks", "/bloom toggle"), ("BloomMap", "Only herbs for your skill", "/bloom skill"),
        ("MapReadout", "Coordinates at the minimap, on the map", "/coords minimap|/coords worldmap"), ("QuestFinder", "Quest marks, shaded areas", "/quests pins|/quests areas"),
        ("RareFinder", "Rares on the map", "/rares pins"), ("PetFinder", "Beasts on the map", "/pets pins"), ("MapLayers", "Mailboxes, inns, flight masters", "/layers mail|/layers inn|/layers flight"),
        ("DungeonPin", "Open the dungeon map by itself", "/dpin auto")]),
    ("Tooltip lines", [
        ("MatFinder", "What a material is used for", "/mats tips"), ("CraftFinder", "Crafting", "/craft tips"), ("LootLedger", "Which boss drops it", "/bossloot tips"), ("ShopFinder", "Who sells it", "/shop tips"),
        ("BestInSlot", "How much better it is", "/bis tips"), ("AltTracker", "Which character has one", "/alts tips"), ("ItemCode", "Item ID", "/itemcode toggle"), ("SpellCode", "Spell ID", "/spellcode toggle"),
        ("ObjectCode", "Object ID", "/objectcode toggle"), ("IDLens", "NPC ID, quest ID", "/idlens npc|/idlens quest")]),
    ("Gear planning", [
        ("BestInSlot", "Crafted gear, gear for emblems, world drops", "/bis crafted|/bis tokens|/bis world"), ("BestInSlot", "Reach caps first, or by value", "/bis caps"), ("BestInSlot", "Follow the stat priorities of the guide", "/bis guide"), ("BestInSlot", "Gear that needs a PvP rank", "/bis ranks")]),
]
WINDOWS = ["/alts", "/bis", "/craft", "/dungeon", "/events", "/gear", "/bossloot", "/mats", "/pets", "/pins", "/pl", "/planner", "/pullcheck", "/quests", "/rares", "/rep", "/sets", "/shop", "/stats", "/train"]


def commands():
    """Addon -> [(command, what it does)] from the feature PDFs."""
    text, found = (ROOT / "tools/make_pdfs.py").read_text(encoding="utf-8"), {}
    for match in re.finditer(r"^(?:\"(\w+)\": |DOCS\[['\"](\w+)['\"]\] = )dict\(", text, re.M):
        i = j = text.index("commands=[", match.end()) + 9
        depth, quote = 0, None
        while True:
            c = text[j]
            if quote:
                j += c == "\\"
                quote = None if c == quote else quote
            elif c in "\"'":
                quote = c
            elif c in "[]":
                depth += 1 if c == "[" else -1
                if not depth:
                    break
            j += 1
        name = match[1] or match[2]
        found[name] = [(each, what) for command, what in ast.literal_eval(text[i:j + 1]) for each in [split(command)]] + [([c], w) for c, w in MORE.get(name, [])]
    return found


def split(command):
    """"/kw unlock, lock" is two commands, and "/tempo theme gold, frost" as well."""
    first, *rest = command.split(", ")
    words = first.split()
    before = " ".join(words[:2]) if len(words) > 2 and rest and all(" " not in r for r in rest) else words[0]
    return [first] + [r if r[0] == "/" else f"{before} {r}" for r in rest]


code = lambda c: f"`{c}`"


def switches():
    out = ""
    for title, rows in SWITCHES:
        out += f"\n### {title}\n\n| Addon | What it switches | Command |\n|---|---|---|\n"
        for addon, what, command in rows:
            out += f"| {addon} | {what} | {', '.join(map(code, command.split('|')))} |\n"
    return out


def reference():
    found, out = commands(), ""
    for title, names in (("Player addons", [n for n in found if n not in GM]), ("GM addons", GM)):
        out += f"\n### {title}\n"
        for name in sorted(names, key=str.lower):
            short = found[name][0][0][0].split()[0]
            out += f"\n#### {name}\n\n" + (f"`{OTHER_NAMES[short]}` does the same as `{short}`.\n\n" if short in OTHER_NAMES else "") + "| Command | What it does |\n|---|---|\n"
            for each, what in found[name]:
                out += f"| {', '.join(map(code, each))} | {what} |\n"
    return out


STYLE = """body{font:10.5pt/1.45 'Liberation Sans',Arial,sans-serif;color:#1c2126;margin:0}h1{font-size:24pt;margin:0 0 6pt;line-height:1.1}h2{font-size:15pt;margin:18pt 0 6pt;border-bottom:1.5pt solid #26547c;padding-bottom:2pt;break-after:avoid}
h3{font-size:12pt;margin:13pt 0 5pt;break-after:avoid}h4{font-size:11pt;margin:11pt 0 4pt;color:#26547c;break-after:avoid}table{border-collapse:collapse;width:100%;margin:5pt 0}td,th{text-align:left;vertical-align:top;padding:3.5pt 7pt;border-bottom:.6pt solid #cfd6dc}
th{background:#eef2f5}code{font:9.3pt 'Liberation Mono',monospace;background:#eef2f5;padding:.5pt 2.5pt;border-radius:2pt}td code{white-space:nowrap}pre{background:#eef2f5;border-left:3pt solid #26547c;padding:6pt 9pt;margin:5pt 0;break-inside:avoid;white-space:pre-wrap;overflow-wrap:anywhere}pre code{background:none;padding:0}
tr,li,img{break-inside:avoid}img{max-width:100%;max-height:3.6in;display:block;margin:6pt 0 2pt}em{color:#555e66}ul,ol{padding-left:18pt;margin:4pt 0}p{margin:5pt 0}a{color:#26547c}"""


def main():
    text = (ROOT / "tools/macros-guide-text.md").read_text(encoding="utf-8")
    windows = ", ".join(map(code, WINDOWS))
    for mark, value in (("{{switches}}", switches()), ("{{windows}}", windows), ("{{reference}}", reference())):
        assert mark in text, mark
        text = text.replace(mark, value.strip())
    (ROOT / "docs/macros-guide.md").write_text(text, encoding="utf-8", newline="\n")
    with tempfile.TemporaryDirectory() as folder:
        work = Path(folder)
        (work / "pages").mkdir()
        body = markdown.markdown(text.replace(" There is a [PDF of this guide](pdf/Macros-Guide.pdf), too.", ""), extensions=["tables", "fenced_code", "sane_lists", "toc"])
        body = re.sub(r'src="([^"]+)"', lambda m: f'src="file://{ROOT}/docs/{m[1]}"', body)
        body = re.sub(r'href="(?!#|http)([^"]+)"', "", body)
        (work / "pages/doc-Macros-Guide.html").write_text(f'<!DOCTYPE html><html lang="en"><meta charset="utf-8"><title>Macros and slash commands</title><style>{STYLE}</style>{body}</html>', encoding="utf-8")
        subprocess.run(["node", str(ROOT / "tools/pdf.js"), str(work / "pages"), str(ROOT / "docs/pdf")], check=True)
    print("docs/macros-guide.md and docs/pdf/Macros-Guide.pdf written,", len(commands()), "addons")


if __name__ == "__main__":
    main()
