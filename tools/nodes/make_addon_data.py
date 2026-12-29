"""Writes BloomMap/Nodes.lua and LodeMap/Nodes.lua: every herb and ore spawn of AzerothCore.

    python tools/nodes/make_addon_data.py path/to/data/sql/base/db_world path/to/GatherMate_Data

The first folder is in your AzerothCore source. The second one is only used to
tell which zone a spot near a border belongs to; its copy for 3.3.5a is at
github.com/stevemcqueenz/gathermate-and-database-3.3.5a (GPL).
Map edges come from tools/maps/zone_edges.txt.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import ROOT, lua, table, write

MERGE = 0.006       # spots closer than this part of the map's width are drawn as one
# name, skill needed. The name is also the item's, unless ITEMS says otherwise.
HERBS = [("Peacebloom", 1), ("Silverleaf", 1), ("Bloodthistle", 1), ("Earthroot", 15), ("Mageroyal", 50), ("Briarthorn", 70), ("Stranglekelp", 85),
         ("Bruiseweed", 100), ("Wild Steelbloom", 115), ("Grave Moss", 120), ("Kingsblood", 125), ("Liferoot", 150), ("Fadeleaf", 160), ("Goldthorn", 170),
         ("Khadgar's Whisker", 185), ("Wintersbite", 195), ("Firebloom", 205), ("Purple Lotus", 210), ("Arthas' Tears", 220), ("Sungrass", 230),
         ("Blindweed", 235), ("Ghost Mushroom", 245), ("Gromsblood", 250), ("Golden Sansam", 260), ("Dreamfoil", 270), ("Mountain Silversage", 280),
         ("Plaguebloom", 285), ("Icecap", 290), ("Black Lotus", 300), ("Felweed", 300), ("Dreaming Glory", 315), ("Ragveil", 325), ("Terocone", 325),
         ("Flame Cap", 335), ("Netherbloom", 350), ("Netherdust Bush", 350), ("Nightmare Vine", 365), ("Mana Thistle", 375), ("Goldclover", 350),
         ("Firethorn", 360), ("Tiger Lily", 375), ("Talandra's Rose", 385), ("Adder's Tongue", 400), ("Frozen Herb", 400), ("Lichbloom", 425),
         ("Icethorn", 435), ("Frost Lotus", 450)]
ORES = [("Copper", 1), ("Tin", 65), ("Silver", 75), ("Iron", 125), ("Gold", 155), ("Mithril", 175), ("Truesilver", 230), ("Dark Iron", 230),
        ("Thorium", 245), ("Fel Iron", 300), ("Adamantite", 325), ("Khorium", 375), ("Cobalt", 350), ("Saronite", 400), ("Titanium", 450)]
ORE_NAME = re.compile(r"^(?:Ooze Covered |Small |Rich )*(.+?) (?:Vein|Deposit)$")
ITEMS = {"Netherdust Bush": "Netherdust Pollen", "Firethorn": "Fire Leaf", "Frozen Herb": "Icethorn", "Plaguebloom": "Plaguebloom"}
GATHERMATE = re.compile(r"\[(\d+)\] = (\{|\d+)")


def edges():
    found = {}
    for line in (ROOT / "tools/maps/zone_edges.txt").read_text().splitlines():
        if line and not line.startswith("#"):
            file, name, area, *numbers = line.split("\t")
            found[file] = (name, int(area), *map(float, numbers))
    return found


def labels(folder, zones):
    """Spots whose zone is known, in world coordinates, for each continent."""
    spots = defaultdict(list)
    numbers = {}
    for line in (ROOT / "tools/maps/gathermate_zones.txt").read_text().splitlines():
        number, file = line.split("\t")
        numbers[int(number)] = file
    for name in ("HerbalismData.lua", "MiningData.lua"):
        file = None
        for line in open(Path(folder) / name, encoding="utf-8"):
            match = GATHERMATE.match(line)
            if match and match[2] == "{":
                file = numbers.get(int(match[1]))
            elif match and file:
                x, y = int(match[1]) // 10000 / 10000, int(match[1]) % 10000 / 10000
                _, area, left, right, top, bottom = zones[file]
                spots[area].append((top - y * (top - bottom), left - x * (left - right), file))
    for line in (ROOT / "tools/maps/extra_spots.txt").read_text().splitlines():
        if not line.startswith("#"):
            file, x, y = line.split("\t")
            _, area, left, right, top, bottom = zones[file]
            spots[area].append((top - int(y) / 100 * (top - bottom), left - int(x) / 100 * (left - right), file))
    return {area: (np.array([s[:2] for s in rows]), [s[2] for s in rows]) for area, rows in spots.items()}


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    zones, known = edges(), None
    known = labels(sys.argv[2], zones)
    names = {t["entry"]: t["name"] for t in table(sys.argv[1], "gameobject_template") if t["type"] == 3}
    items = {}
    for i in table(sys.argv[1], "item_template"):
        items.setdefault(i["name"], i["entry"])
    herbs, ores = {h for h, _ in HERBS}, {o for o, _ in ORES}
    kinds = {}
    for entry, name in names.items():
        ore = ORE_NAME.match(name)
        if name in herbs:
            kinds[entry] = ("BloomMap", name)
        elif ore and ore[1] in ores:
            kinds[entry] = ("LodeMap", ore[1])
    spots = {"BloomMap": defaultdict(lambda: defaultdict(list)), "LodeMap": defaultdict(lambda: defaultdict(list))}
    lost, total = 0, 0
    for g in table(sys.argv[1], "gameobject"):
        if g["id"] not in kinds or g["map"] not in known:
            continue
        total += 1
        x, y = g["position_x"], g["position_y"]
        points, files = known[g["map"]]
        near = np.argsort((points[:, 0] - x) ** 2 + (points[:, 1] - y) ** 2)[:15]
        inside = lambda f: zones[f][3] <= y <= zones[f][2] and zones[f][5] <= x <= zones[f][4]
        file = next((files[n] for n in near if inside(files[n])), None)
        if not file:
            lost += 1
            continue
        _, _, left, right, top, bottom = zones[file]
        addon, kind = kinds[g["id"]]
        spots[addon][file][kind].append(((left - y) / (left - right), (top - x) / (top - bottom)))
    print(total, "spawns,", lost, "outside every zone map")
    for addon, listed in (("BloomMap", HERBS), ("LodeMap", ORES)):
        text = ("-- Written by tools/nodes/make_addon_data.py from AzerothCore's spawns (GPL-2.0). Do not edit by hand.\nlocal _, shared = ...\n"
                "-- { name, skill needed, item }\nshared.kinds = {\n")
        for name, skill in listed:
            item = items.get(ITEMS.get(name, name)) or items.get(name + " Ore")
            assert item, name
            text += f"{{ {lua(name)}, {skill}, {item} }},\n"
        text += "}\n-- map file = { zone, kind = spots }, each spot is three digits across and three down, in tenths of a percent\nshared.zones = {\n"
        drawn = 0
        for file in sorted(spots[addon]):
            text += f"[{lua(file)}] = {{ {lua(zones[file][0])}, {{\n"
            for name, _ in listed:
                kept = []
                for x, y in sorted(spots[addon][file].get(name, ())):
                    if all((x - a) ** 2 + ((y - b) * 2 / 3) ** 2 >= MERGE ** 2 for a, b in kept):
                        kept.append((x, y))
                if kept:
                    drawn += len(kept)
                    text += f"[{lua(name)}] = \"" + "".join(f"{min(999, round(x * 1000)):03d}{min(999, round(y * 1000)):03d}" for x, y in kept) + "\",\n"
            text += "} },\n"
        write(f"{addon}/Nodes.lua", text + "}\n")
        print(addon, len(spots[addon]), "zones,", drawn, "spots")


if __name__ == "__main__":
    main()
