"""Writes DungeonGuide/Guide.lua from the boss loot, dungeon access and quest spreadsheets.

    python tools/dungeons/make_addon_data.py

Needs openpyxl. Entrances were added by hand.
"""
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import ROOT, lua, sheet, write

CLASSIC = {33, 34, 36, 43, 47, 48, 70, 90, 109, 129, 189, 209, 229, 230, 289, 309, 329, 349, 389, 409, 429, 469, 509, 531}
WRATH_FROM = 574
BURNING_CRUSADE = {269, 532, 534, *range(540, 559), 560, 564, 565, 568, 580, 585}
DIFFICULTY = ["Normal", "10-player", "25-player", "Heroic", "10-player Heroic", "25-player Heroic"]
ENTRANCES = {
    "Dragonblight": ["Ahn'kahet: The Old Kingdom", "Azjol-Nerub", "Naxxramas", "The Obsidian Sanctum", "The Ruby Sanctum"],
    "Auchindoun, Terokkar Forest": ["Auchenai Crypts", "Mana-Tombs", "Sethekk Halls", "Shadow Labyrinth"],
    "Shadowmoon Valley": ["Black Temple"], "Zoram Strand, Ashenvale": ["Blackfathom Deeps"],
    "Blackrock Mountain, between Searing Gorge and Burning Steppes": ["Blackrock Depths", "Blackrock Spire", "Blackwing Lair", "Molten Core"],
    "Moonbrook, Westfall": ["Deadmines"], "Feralas": ["Dire Maul"], "Between Grizzly Hills and Zul'Drak": ["Drak'Tharon Keep"], "Dun Morogh": ["Gnomeregan"],
    "Blade's Edge Mountains": ["Gruul's Lair"], "Zul'Drak": ["Gundrak"],
    "The Storm Peaks": ["Halls of Lightning", "Halls of Stone", "Ulduar"],
    "Icecrown Citadel, Icecrown": ["Halls of Reflection", "Pit of Saron", "The Forge of Souls", "Icecrown Citadel"],
    "Hellfire Citadel, Hellfire Peninsula": ["Hellfire Ramparts", "The Blood Furnace", "The Shattered Halls", "Magtheridon's Lair"],
    "Caverns of Time, Tanaris": ["Hyjal Summit", "Old Hillsbrad Foothills", "The Black Morass", "The Culling of Stratholme"],
    "Deadwind Pass": ["Karazhan"], "Isle of Quel'Danas": ["Magisters' Terrace", "Sunwell Plateau"], "Desolace": ["Maraudon"],
    "Dustwallow Marsh": ["Onyxia's Lair"], "Orgrimmar": ["Ragefire Chasm"], "Southern Barrens": ["Razorfen Downs", "Razorfen Kraul"],
    "Silithus": ["Ruins of Ahn'Qiraj", "Temple of Ahn'Qiraj"], "Tirisfal Glades": ["Scarlet Monastery"], "Western Plaguelands": ["Scholomance"],
    "Coilfang Reservoir, Zangarmarsh": ["Serpentshrine Cavern", "The Slave Pens", "The Steamvault", "The Underbog"], "Silverpine Forest": ["Shadowfang Keep"],
    "Eastern Plaguelands": ["Stratholme"], "Swamp of Sorrows": ["Sunken Temple"],
    "Tempest Keep, Netherstorm": ["Tempest Keep (The Eye)", "The Arcatraz", "The Botanica", "The Mechanar"],
    "Coldarra, Borean Tundra": ["The Eye of Eternity", "The Nexus", "The Oculus"], "Stormwind City": ["The Stockade"],
    "Argent Tournament, Icecrown": ["Trial of the Champion", "Trial of the Crusader"], "Badlands": ["Uldaman"],
    "Howling Fjord": ["Utgarde Keep", "Utgarde Pinnacle"], "Wintergrasp": ["Vault of Archavon"], "Dalaran": ["Violet Hold"],
    "Wailing Caverns, The Barrens": ["Wailing Caverns"], "Ghostlands": ["Zul'Aman"], "Tanaris": ["Zul'Farrak"], "Stranglethorn Vale": ["Zul'Gurub"],
}
ENTRANCE = {name: zone for zone, names in ENTRANCES.items() for name in names}
# What the quest list calls these places. A hub's quests go to each of its wings.
QUEST_ZONES = {"The Deadmines": ["Deadmines"], "Ahn'Qiraj": ["Temple of Ahn'Qiraj"], "Mana Tombs": ["Mana-Tombs"], "Magisters Terrace": ["Magisters' Terrace"],
               "Magtheridons Lair": ["Magtheridon's Lair"], "Tempest Keep": ["The Arcatraz", "The Botanica", "The Mechanar", "Tempest Keep (The Eye)"],
               "The Violet Hold": ["Violet Hold"], "Gruuls Lair": ["Gruul's Lair"], "Onyxias Lair": ["Onyxia's Lair"],
               "Hellfire Citadel": ["Hellfire Ramparts", "The Blood Furnace", "The Shattered Halls"], "Auchindoun": ENTRANCES["Auchindoun, Terokkar Forest"],
               "Coilfang Reservoir": ["The Slave Pens", "The Steamvault", "The Underbog"],
               "Caverns of Time": ["Old Hillsbrad Foothills", "The Black Morass"], "Blackrock Mountain": ["Blackrock Depths", "Blackrock Spire"]}
QUALITY = {"Green": 2, "Blue": 3, "Purple": 4, "Orange": 5}
SIDES = {"Alliance": 1, "Horde": 2}


def main():
    access, area, kind = defaultdict(list), {}, {}
    for r in sheet("AzerothCore-Voted-Lists.xlsx", "Dungeon access"):
        name = r["Dungeon or Raid"]
        access[name].append(r)
        area[name], kind[name] = r["Map ID"], r["Kind"]
    order = {tuple(line.split("\t")): i for i, line in enumerate((ROOT / "tools/bossloot/boss_order.txt").read_text().splitlines())}
    rank = lambda d: next((i for i, n in enumerate(DIFFICULTY) if d.split(" and ")[0] == n), 9)
    items, loot = {}, defaultdict(lambda: defaultdict(lambda: defaultdict(list)))
    for r in sheet("WoW-335-Boss-Loot.xlsx", "Boss loot"):
        if r["Dungeon or Raid"] not in access:
            continue
        found = loot[r["Dungeon or Raid"]][r["Boss"]][r["Difficulty"]]
        if r["Quality"] in QUALITY and r["Slot"]:
            items[r["Item ID"]] = r
            found.append((r["Item ID"], r["Drop Chance"]))
    quests, lost = defaultdict(list), 0
    for q in sheet("WoW-335-Quest-List.xlsx", "Quests"):
        zone = q["Zone or Category"]
        names = QUEST_ZONES.get(zone, [zone])
        if not any(n in access for n in names):
            continue
        for name in names:
            giver = (q["Starts With"] or "").split(";")[0]
            quests[name].append((q["Min Level"], q["Quest Name"], "~".join(map(str, [
                q["Quest ID"], q["Quest Name"].replace("~", "-"), q["Quest Level"], q["Min Level"], SIDES.get(q["Side"], ""), giver.replace("~", "-"),
                "" if q["Repeats"] == "Once" else q["Repeats"], zone if len(names) > 1 else ""]))))
    era = lambda n: 1 if area[n] in CLASSIC else 2 if area[n] in BURNING_CRUSADE else 3
    names = sorted(access, key=lambda n: (era(n), kind[n] == "Raid", min(r["Min Level"] for r in access[n]), n))
    text = ("-- Written by tools/dungeons/make_addon_data.py. Do not edit by hand.\nlocal _, shared = ...\n"
            "-- item ID = name~quality~type~slot~item level\nshared.items = {\n")
    for i, r in sorted(items.items()):
        text += f'[{i}]={lua("~".join(map(str, [r["Item"], QUALITY[r["Quality"]], r["Type"], r["Slot"], r["Item Level"]])))},\n'
    text += ("}\n-- { name, 1 Classic 2 Burning Crusade 3 Wrath, raid, entrance, access, bosses, quests }\n"
             "-- access: difficulty~level~item level~also needed. bosses: { name, difficulty, loot, ... }, loot: item,chance;...\n"
             "-- quests: id~name~level~level needed~side~giver~repeats~shared hub\nshared.places = {\n")
    for name in names:
        lines = [f'{r["Difficulty"]}~{r["Min Level"]}~{r["Min Item Level"] or ""}~{"" if r["Also Needed"] == "None" else r["Also Needed"]}'
                 for r in sorted(access[name], key=lambda r: rank(r["Difficulty"]))]
        text += f'{{ {lua(name)}, {era(name)}, {"true" if kind[name] == "Raid" else "false"}, {lua(ENTRANCE[name])}, [[\n' + "\n".join(lines) + "\n]], {\n"
        for boss in sorted(loot[name], key=lambda b: order[(name, b)]):
            parts = [lua(boss)]
            for d in sorted(loot[name][boss], key=lambda d: (rank(d), d)):
                drops = sorted(loot[name][boss][d], key=lambda e: (-e[1], e[0]))
                parts += [lua(d), lua(";".join(f"{i},{c:.4f}".rstrip("0").rstrip(".") for i, c in drops))]
            text += "{ " + ", ".join(parts) + " },\n"
        text += "}, [[\n" + "\n".join(e[2] for e in sorted(quests[name], key=lambda e: e[:2])) + "\n]] },\n"
    write("DungeonGuide/Guide.lua", text + "}\n")
    print(len(names), "places,", sum(len(b) for b in loot.values()), "bosses,", len(items), "items,", sum(map(len, quests.values())), "quest lines")
    print("no bosses:", [n for n in names if not loot[n]], "no quests:", [n for n in names if not quests[n]])


if __name__ == "__main__":
    main()
