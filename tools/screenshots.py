"""Keeps the README pictures and the screenshot to-do list up to date.

    python tools/screenshots.py

Put your screenshots in docs/screenshots/in-game/, named as in
docs/SCREENSHOT-TODO.md (jpg or png), then run this. It ticks them off in the
list and shows them in the README. Until then the README shows the simulated
picture. Needs Python 3.8 or later, nothing else.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SHOTS = ROOT / "docs/screenshots"
GM_ADDONS = {"EventHost", "ItemGiver", "MorphBox", "PlayerCard", "PortFinder", "StaffPanel"}
START, END = "<!-- screenshots start: written by tools/screenshots.py -->", "<!-- screenshots end -->"

# file name, addon, picture caption, steps, what must be in the picture, simulated stand-in
GROUPS = [
    ("Anywhere, a few minutes", [
        ("tempobars", "TempoBars", "Cast bars and cooldown bars", "Type `/tempo test`, close chat, and take it within 10 seconds", "Your bar with the latency time, the channel bar with tick marks, and the cooldown bars", "tempobars"),
        ("tempobars_options", "TempoBars", "Options page", "Type `/tempo`", "The whole page, and TempoBars in the list on the left", "tempobars_options"),
        ("readywatch", "ReadyWatch", "Numbers on the action bar", "Use three or four abilities with cooldowns of 10 seconds or more", "Numbers on several buttons", "readywatch"),
        ("itemcode", "ItemCode", "Item ID", "Point at an item in your bag", "The Item ID line at the bottom of the tooltip", "itemcode"),
        ("spellcode", "SpellCode", "Spell ID", "Open the spellbook with P and point at a spell", "The Spell ID line", "spellcode_spell"),
        ("craftfinder", "CraftFinder", "Recipes and materials", "Type `/craft arcanite reaper` and click the recipe", "The recipe's materials on the right", "craftfinder_recipe"),
        ("matfinder", "MatFinder", "What a material is used for", "Type `/mats` with some materials in your bags and click one", "Your materials on the left, recipes on the right", "matfinder"),
        ("professionledger", "ProfessionLedger", "Recipes left to learn", "Type `/pl`, pick a profession, click **Scan now**, then click a recipe", "Both windows, with sources and materials", "professionledger"),
        ("lootledger", "LootLedger", "Boss loot", "Type `/bossloot`, then click Wrath, Ulduar and Freya", "Item icons loaded. If some are blank, wait a moment", "lootledger_boss"),
        ("eventboard", "EventBoard", "World events", "Type `/events` and click an event", "The event's details on the right", "eventboard_now"),
        ("dungeonguide", "DungeonGuide", "One dungeon", "Type `/dungeon utgarde keep`", "Entry rules, bosses and loot", "dungeonguide"),
        ("alttracker", "AltTracker", "All characters", "Log in to two characters once, then type `/alts`", "Both characters and the gold total", "alttracker"),
        ("repplanner", "RepPlanner", "Reputation", "Type `/rep` and click a faction", "Your standing and what gives reputation", "repplanner"),
        ("stepout", "StepOut", "Step out of it", "Type `/stepout test`", "The warning in the middle of the screen", "stepout"),
        ("kickwatch", "KickWatch", "When to interrupt", "Type `/kw test`", "The bar in the middle of the screen", "kickwatch"),
    ]),
    ("In a city or out in the world", [
        ("fightmeter", "FightMeter", "Damage by spell", "Fight something, then point at a name on the small meter", "The meter and the list of spells", "fightmeter"),
        ("fightmeter_graph", "FightMeter", "Damage over time", "After a longer fight, type `/meter graph`", "The graph. Check that the bars line up with the colors below", "fightmeter_group"),
        ("maplayers", "MapLayers", "Map menu and services", "Open the map in a city and click **Map layers**", "The menu, and icons where the NPCs really stand", "maplayers"),
        ("partypins", "PartyPins", "Notes for your group", "Leave a few notes with Ctrl-click, then click one of yours", "Icons on the map and the note box", "partypins_map"),
        ("bestinslot", "BestInSlot", "Best set for your spec", "Type `/bis` and choose your raid step", "The set, caps and choices for one slot", "bestinslot"),
        ("bestinslot_upgrades", "BestInSlot", "Upgrades for one slot", "Type `/gear` and click a slot", "Upgrades with percentages. Check that the spec at the top left is yours", "bestinslot_upgrades"),
        ("bestinslot_priorities", "BestInSlot", "What comes first", "Type `/bis` and click Priorities", "The guide's order, with goals in yellow", "bestinslot_priorities"),
        ("bestinslot_stats", "BestInSlot", "Stats and formulas", "Type `/stats` and click Melee hit", "Your rating, the formula and what is missing", "bestinslot_stats"),
        ("talentplanner", "TalentPlanner", "A talent plan", "Type `/planner` on a character with talents", "All three trees with your points", "talentplanner"),
        ("petfinder", "PetFinder", "Tameable beasts", "Type `/pets loque` and click the beast", "The picture, food and places", "petfinder"),
        ("trainerplan", "TrainerPlan", "Trainer spells", "Type `/train` on a leveling character", "Spells, cost and nearest trainers", "trainerplan"),
        ("settracker", "SetTracker", "An armor set", "Type `/sets` and click a set you have pieces of", "Bonuses, pieces and where they drop", "settracker"),
        ("mapreadout", "MapReadout", "Coordinates", "Open the map with M and put the mouse on it", "Both coordinates along the bottom of the map", "mapreadout"),
        ("lodemap", "LodeMap", "Ore locations", "Open the map of a zone with ore. Best: stand on a vein you can see", "Your arrow on a dot, and the list on the left", "lodemap"),
        ("bloommap", "BloomMap", "Herb locations", "Open the map of a zone with herbs. Best: stand on a herb you can see", "Your arrow on a herb icon, and the list on the right", "bloommap"),
        ("idlens", "IDLens", "NPC ID", "Point at any NPC", "The NPC ID line", "idlens_npc"),
        ("shopfinder", "ShopFinder", "Vendor stock and prices", "In a city, type `/shop` and click a vendor", "Items with prices", "shopfinder_vendor"),
        ("rarefinder", "RareFinder", "Rare spawns", "Type `/rares`, then click Northrend, The Storm Peaks and Time-Lost Proto Drake", "Details and spawn points on the right", "rarefinder_list"),
        ("questfinder", "QuestFinder", "Quest places", "Type `/quests` in a questing zone and click a quest", "Start, objectives and turn-in on the right", "questfinder_list"),
    ]),
    ("Needs a GM account", [
        ("morphbox", "MorphBox", "Creature looks (GM)", "Type `/morph murloc` and click a look", "The list and the picture", "morphbox"),
        ("staffpanel", "StaffPanel", "GM buttons", "Type `/staff`", "The My buttons page. Check that all button text fits", "staffpanel_buttons"),
        ("portfinder", "PortFinder", "Teleport list", "Type `/ports` and click a place", "The Go there button on the right", "portfinder_list"),
        ("objectcode", "ObjectCode", "Object ID", "Stand next to a mailbox or chest, type `/objectcode near 10`, then point at it within a minute", "The Object ID line", "objectcode_exact"),
        ("itemgiver", "ItemGiver", "Give items", "Type `/give epic plate head` and click an item", "The item and the give buttons on the right", "itemgiver"),
        ("playercard", "PlayerCard", "One player", "Target a player and type `/card`", "The server's answer. No email or IP address should be in it", "playercard"),
        ("eventhost", "EventHost", "Run an event", "Type `/host` and add a few names", "The list and the buttons", "eventhost"),
    ]),
    ("Needs some preparation", [
        ("pullcheck", "PullCheck", "Ready for the boss", "Join a group and type `/pullcheck`", "Everyone with what they are missing", "pullcheck"),
        ("dungeonpin", "DungeonPin", "Dungeon map", "Enter a dungeon and walk through a few rooms. Type `/dpin` if the map is closed", "Your arrow, and the map or trail", "dungeonpin_server"),
    ]),
]
INTRO = """# Screenshot to-do list

{done} of {total} done. This page is written by `python tools/screenshots.py`; it ticks a
line once the picture is in the folder.

## Before you start

1. Install the newest addons and restart WoW.
2. In the game, type `/console screenshotQuality 10` for the sharpest pictures.
3. Take pictures with **Print Screen**. They land in `World of Warcraft\\Screenshots\\`.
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
"""


def by_addon(shots):
    """Alphabetical by addon. Pictures of the same addon keep the order they have in GROUPS."""
    return sorted(shots, key=lambda shot: shot[1].lower())


def find(name):
    for path in sorted((SHOTS / "in-game").iterdir()):
        if path.stem.lower() == name and path.suffix.lower() in (".jpg", ".jpeg", ".png"):
            return path
    return None


def main():
    shots = [shot for _, group in GROUPS for shot in group]
    real = {shot[0]: find(shot[0]) for shot in shots}
    strays = [p.name for p in sorted((SHOTS / "in-game").iterdir())
              if p.name != ".gitkeep" and p not in real.values()]
    done = sum(path is not None for path in real.values())

    todo = INTRO.format(done=done, total=len(shots))
    for title, group in GROUPS:
        todo += f"\n## {title}\n\n"
        for name, addon, _, steps, visible, _ in by_addon(group):
            todo += f"- [{'x' if real[name] else ' '}] **{addon}**, save as `{name}.jpg`\n"
            todo += f"  - Do: {steps}.\n  - Show: {visible}.\n"
    (ROOT / "docs/SCREENSHOT-TODO.md").write_text(todo, encoding="utf-8", newline="\n")

    def cell(shot):
        name, addon, caption, _, _, stand_in = shot
        path = real[name] or SHOTS / f"{stand_in}.png"
        note = "" if real[name] else "<br><sub>Simulated picture, not in-game</sub>"
        link = path.relative_to(ROOT).as_posix().replace(" ", "%20")
        return f'<td width="50%" valign="top"><b>{addon}</b>: {caption}{note}<br><img src="{link}" alt="{addon}: {caption}"></td>'

    def table(title, shots):
        rows = [shots[i:i + 2] for i in range(0, len(shots), 2)]
        body = "".join("<tr>\n" + "\n".join(map(cell, row)) + "\n</tr>\n" for row in rows)
        return f"### {title}\n\n<table>\n{body}</table>"

    ordered = by_addon(shots)
    tables = (table("Player addon pictures", [shot for shot in ordered if shot[1] not in GM_ADDONS]) + "\n\n"
              + table("GM addon pictures", [shot for shot in ordered if shot[1] in GM_ADDONS]))
    left = len(shots) - done
    note = f"{left} of {len(shots)} pictures are still simulated. See the [to-do list](docs/SCREENSHOT-TODO.md).\n\n" if left else ""
    readme = ROOT / "README.md"
    text = readme.read_text(encoding="utf-8")
    if text.count(START) != 1 or text.count(END) != 1:
        sys.exit("README.md has lost the two screenshot marker lines.")
    before, after = text.split(START)[0], text.split(END)[1]
    readme.write_text(f"{before}{START}\n{note}{tables}\n{END}{after}", encoding="utf-8", newline="\n")

    print(f"{done} of {len(shots)} in-game pictures found. README.md and docs/SCREENSHOT-TODO.md updated.")
    for name in strays:
        print(f"Not used, the name is not on the list: {name}")


if __name__ == "__main__":
    main()
