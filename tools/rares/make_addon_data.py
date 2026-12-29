"""Writes RareFinder/Rares.lua from the Rare spawns sheet and spawns.txt.

    python tools/rares/make_addon_data.py

Needs openpyxl.
"""
import re
from pathlib import Path

from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REGIONS = {
    1: "Alterac Mountains|Arathi Highlands|Badlands|Blasted Lands|Burning Steppes|Deadwind Pass|Dun Morogh|Duskwood|Eastern Plaguelands|"
       "Elwynn Forest|Eversong Woods|Ghostlands|Hillsbrad Foothills|Isle of Quel'Danas|Loch Modan|Redridge Mountains|Searing Gorge|"
       "Silverpine Forest|Stranglethorn Vale|Swamp of Sorrows|The Hinterlands|Tirisfal Glades|Undercity|Western Plaguelands|Westfall|Wetlands",
    2: "Ashenvale|Azshara|Azuremyst Isle|Bloodmyst Isle|Darkshore|Desolace|Durotar|Dustwallow Marsh|Felwood|Feralas|Moonglade|Mulgore|"
       "Silithus|Stonetalon Mountains|Tanaris|Teldrassil|The Barrens|Thousand Needles|Un'Goro Crater|Winterspring",
    3: "Blade's Edge Mountains|Hellfire Peninsula|Nagrand|Netherstorm|Shadowmoon Valley|Terokkar Forest|Zangarmarsh",
    4: "Borean Tundra|Crystalsong Forest|Dalaran|Dragonblight|Grizzly Hills|Howling Fjord|Icecrown|Sholazar Basin|The Storm Peaks|Wintergrasp|Zul'Drak",
}
REGION = {zone: region for region, zones in REGIONS.items() for zone in zones.split("|")}
RENAME = {"Azuremyst": "Azuremyst Isle", "Bloodmyst": "Bloodmyst Isle", "Shadowmoon": "Shadowmoon Valley", "Icecrown Glacier": "Icecrown",
          "Storm Peaks": "The Storm Peaks", "Blade's Edge": "Blade's Edge Mountains", "Eastern Plaguelands: Acherus": "Eastern Plaguelands",
          # the nearest graveyard is an entrance, but these spawns are outdoors
          "Stormwind": "Elwynn Forest", "Stormwind City": "Elwynn Forest", "Alterac Valley": "Alterac Mountains",
          "Arathi Basin": "Arathi Highlands", "Black Temple": "Shadowmoon Valley"}
CONTINENTS = {0, 1, 530, 571}
NOWHERE = "No fixed place"


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    sheet = load_workbook(ROOT / "docs/AzerothCore-Voted-Lists.xlsx", data_only=True, read_only=True)["Rare spawns"]
    lines = sheet.iter_rows(values_only=True)
    head = next(lines)
    rares = {r["NPC ID"]: r for r in (dict(zip(head, line)) for line in lines)}
    spawns, region = {}, {NOWHERE: 6}
    for line in (HERE / "spawns.txt").read_text().splitlines():
        if line[0] == "#":
            continue
        npc, area, x, y, z, seconds, landmark = line.split("\t")
        zone, _, spot = re.sub("^near ", "", landmark).partition(", ")
        zone = RENAME.get(zone, zone)
        region[zone] = REGION.get(zone, 6 if int(area) in CONTINENTS else 5)
        spawns.setdefault(int(npc), []).append((zone, spot, int(area), x, y, z, int(seconds)))
    # Without a spawn, a level 1 rare is a leftover developer test.
    rares = {n: r for n, r in rares.items() if n in spawns or r["Min Level"] > 1}
    zones = sorted(region, key=lambda name: (region[name], name))
    out = ["-- Written by tools/rares/make_addon_data.py. Do not edit by hand.", "",
           "-- { zone, 1 Eastern Kingdoms 2 Kalimdor 3 Outland 4 Northrend 5 dungeon or battleground 6 other }", "RareFinderZones = {",
           *(f"{{ {lua(z)}, {region[z]} }}," for z in zones), "}", "",
           "-- { NPC ID, name, lowest level, highest level, elite, shortest respawn, longest respawn (seconds), places }",
           "-- places: zone; landmark; map, x, y, z; map, x, y, z ... with | between zones", "RareFinderRares = {"]
    points = 0
    for npc, r in sorted(rares.items(), key=lambda item: (item[1]["Min Level"], item[1]["Name"])):
        groups = {}
        for zone, spot, area, x, y, z, _ in spawns.get(npc, []):
            spots, where = groups.setdefault(zone, ([], []))
            where.append(f"{area},{x},{y},{z}")
            if spot and spot not in spots:
                spots.append(spot)
        points += sum(len(where) for _, where in groups.values())
        places = [";".join([str(zones.index(z) + 1), ", ".join(spots), *where]) for z, (spots, where) in groups.items()] or [f"{zones.index(NOWHERE) + 1};"]
        times = [s[6] for s in spawns.get(npc, [])] or [0]
        out.append(f'{{ {npc}, {lua(r["Name"])}, {r["Min Level"]}, {r["Max Level"]}, {"true" if "Elite" in r["Rank"] else "false"}, '
                   f'{min(times)}, {max(times)}, {lua("|".join(places))} }},')
    text = "\n".join(out + ["}", ""])
    text.encode("ascii")
    (ROOT / "RareFinder/Rares.lua").write_text(text)
    print(len(zones), "zones,", len(rares), "rares,", points, "spawn points,", len(text) // 1024, "KB")
    print("other:", [z for z in zones if region[z] == 6], "| dungeons:", [z for z in zones if region[z] == 5])


if __name__ == "__main__":
    main()
