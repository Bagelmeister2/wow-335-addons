"""Writes RareFinder/Pins.lua: the zone and map position of every rare's spawn point.

    python tools/rares/make_pins.py path/to/GatherMate_Data

Zone maps overlap, so a spot near a border is on several of them. The zone comes
from the nearest known herb or ore spot, as in tools/nodes/make_addon_data.py.
"""
import re
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "nodes"))
from common import ROOT, lua, write
from make_addon_data import edges, labels

RARE = re.compile(r'\{ (\d+), ".*?", \d+, \d+, \w+, \d+, \d+, "(.*)" \}')
POINT = re.compile(r"(\d+),([\d.\-]+),([\d.\-]+),([\d.\-]+)")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    zones = edges()
    known = labels(sys.argv[1], zones)
    out, rares, shown, spots = [], 0, 0, 0
    for npc, places in RARE.findall((ROOT / "RareFinder/Rares.lua").read_text(encoding="utf-8")):
        rares += 1
        parts = []
        for area, x, y, _ in POINT.findall(places):
            area, x, y, file = int(area), float(x), float(y), None
            if area in known:
                points, files = known[area]
                inside = lambda f: zones[f][3] <= y <= zones[f][2] and zones[f][5] <= x <= zones[f][4]
                for n in np.argsort((points[:, 0] - x) ** 2 + (points[:, 1] - y) ** 2)[:30]:
                    if inside(files[n]):
                        file = files[n]
                        break
            if file:
                _, _, left, right, top, bottom = zones[file]
                parts.append(f"{file}:{round((left - y) / (left - right) * 1000)}:{round((top - x) / (top - bottom) * 1000)}")
                spots += 1
            else:
                parts.append("-")
        if any(p != "-" for p in parts):
            shown += 1
            out.append(f"[{npc}] = {lua(';'.join(parts))},")
    write("RareFinder/Pins.lua", "-- Written by tools/rares/make_pins.py. Do not edit by hand.\n"
          "-- NPC = map file:tenths of a percent across:down, one for each spawn point in Rares.lua, - without a zone map\nRareFinderPins = {\n" + "\n".join(out) + "\n}\n")
    print(rares, "rares,", shown, "with a place on a zone map,", spots, "spawn points")


if __name__ == "__main__":
    main()
