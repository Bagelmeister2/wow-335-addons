"""Writes QuestFinder/Areas.lua: where each objective of a quest can be done, as areas on the zone maps.

    python tools/quests/make_areas.py path/to/data/sql/base/db_world

The folder is in your AzerothCore source. Run make_addon_data.py first: only quests in Quests.lua are kept.
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "nodes"))
from common import ROOT, table, write
from make_addon_data import edges

# The game's number for each zone map (WorldMapArea). main() checks them: the areas must lie on the map they name.
MAPS = dict(item.split(":") for item in """
4:Durotar 9:Mulgore 11:Barrens 15:Alterac 16:Arathi 17:Badlands 19:BlastedLands 20:Tirisfal 21:Silverpine 22:WesternPlaguelands
23:EasternPlaguelands 24:Hilsbrad 26:Hinterlands 27:DunMorogh 28:SearingGorge 29:BurningSteppes 30:Elwynn 32:DeadwindPass 34:Duskwood
35:LochModan 36:Redridge 37:Stranglethorn 38:SwampOfSorrows 39:Westfall 40:Wetlands 41:Teldrassil 42:Darkshore 43:Ashenvale
61:ThousandNeedles 81:StonetalonMountains 101:Desolace 121:Feralas 141:Dustwallow 161:Tanaris 181:Aszhara 182:Felwood 201:UngoroCrater
241:Moonglade 261:Silithus 281:Winterspring 301:Stormwind 321:Ogrimmar 341:Ironforge 362:ThunderBluff 381:Darnassis 382:Undercity
462:EversongWoods 463:Ghostlands 464:AzuremystIsle 465:Hellfire 467:Zangarmarsh 471:TheExodar 473:ShadowmoonValley 475:BladesEdgeMountains
476:BloodmystIsle 477:Nagrand 478:TerokkarForest 479:Netherstorm 480:SilvermoonCity 481:ShattrathCity 486:BoreanTundra 488:Dragonblight
490:GrizzlyHills 491:HowlingFjord 492:IcecrownGlacier 493:SholazarBasin 495:TheStormPeaks 496:ZulDrak 499:Sunwell 501:LakeWintergrasp
502:ScarletEnclave 504:Dalaran 510:CrystalsongForest 541:HrothgarsLanding""".split())
SMALL = 10          # areas smaller than this many tenths of a percent become a single place


def hull(points):
    """The corners around some points, in order."""
    points = sorted(set(points))
    if len(points) < 3:
        return points

    def half(points):
        side = []
        for p in points:
            while len(side) > 1 and (side[-1][0] - side[-2][0]) * (p[1] - side[-2][1]) <= (side[-1][1] - side[-2][1]) * (p[0] - side[-2][0]):
                side.pop()
            side.append(p)
        return side[:-1]
    return half(points) + half(points[::-1])


def objective(quest, index):
    """'m2' is the second creature or object to kill or use, 'i1' the first item to collect, 'e' an event, 'x' anything else."""
    if index < 4:
        slots, kind, at = [quest[f"RequiredNpcOrGo{n}"] for n in range(1, 5)], "m", index
    elif index < 10:
        slots, kind, at = [quest[f"RequiredItemId{n}"] for n in range(1, 7)], "i", index - 4
    else:
        return "e" if index == 16 else "x"
    return kind + str(sum(1 for s in slots[:at + 1] if s)) if slots[at] else "x"


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    db, zones = sys.argv[1], edges()
    listed = {int(n) for n in re.findall(r"^\[(\d+)\] ?=", (ROOT / "QuestFinder/Quests.lua").read_text(encoding="utf-8"), re.M)}
    quests = {q["ID"]: q for q in table(db, "quest_template")}
    corners = defaultdict(list)
    for r in table(db, "quest_poi_points"):
        corners[r["QuestID"], r["Idx1"]].append((r["X"], r["Y"]))
    areas, on, off, skipped = defaultdict(list), Counter(), Counter(), Counter()
    for r in table(db, "quest_poi"):
        if r["ObjectiveIndex"] < 0 or r["QuestID"] not in listed or r["QuestID"] not in quests:
            continue            # -1 is where to turn it in, which QuestFinder marks already
        file = MAPS.get(str(r["WorldMapAreaId"]))
        if not file or zones[file][1] != r["MapID"]:
            skipped[r["MapID"]] += 1
            continue
        _, _, left, right, top, bottom = zones[file]
        points = [((left - y) / (left - right) * 1000, (top - x) / (top - bottom) * 1000) for x, y in corners[r["QuestID"], r["id"]]]
        for x, y in points:
            (on if 0 <= x <= 1000 and 0 <= y <= 1000 else off)[file] += 1
        points = hull([(min(max(round(x), 0), 1000), min(max(round(y), 0), 1000)) for x, y in points])
        if points and max(max(p[i] for p in points) - min(p[i] for p in points) for i in (0, 1)) < SMALL:
            points = [tuple(round(sum(p[i] for p in points) / len(points)) for i in (0, 1))]
        area = f"{file};{objective(quests[r['QuestID']], r['ObjectiveIndex'])};" + ",".join(f"{x}:{y}" for x, y in points)
        if points and area not in areas[r["QuestID"]]:
            areas[r["QuestID"]].append(area)
    for file in on:
        assert off[file] <= max(2, 0.05 * on[file]), f"{file} is not the right map"
    write("QuestFinder/Areas.lua", "-- Written by tools/quests/make_areas.py from AzerothCore's database (GPL-2.0). Do not edit by hand.\n"
          "-- [quest] = map file;objective;corners in tenths of a percent|...\nlocal _, shared = ...\nshared.areas = {\n"
          + "".join(f'[{q}]="{"|".join(a)}",\n' for q, a in sorted(areas.items()) if a) + "}\n")
    single = sum(a.count(",") == 0 for v in areas.values() for a in v)
    print(sum(map(len, areas.values())), "areas,", single, "of them a single place, for", sum(1 for a in areas.values() if a), "of", len(listed),
          "quests; corners on their map:", sum(on.values()), "off:", sum(off.values()), "| not on a zone map:", dict(skipped))


if __name__ == "__main__":
    main()
