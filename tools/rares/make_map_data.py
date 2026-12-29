"""Gives RareFinder and QuestFinder the zone map edges for their pins, from your own server.

    python make_map_data.py path/to/dbc/WorldMapArea.dbc
    python make_map_data.py path/to/dbc/WorldMapArea.dbc --addons path/to/Interface/AddOns

WorldMapArea.dbc is in the "dbc" folder of the server's data directory. Only the
edges of each zone map are copied. Needs Python 3.8 or later and nothing else.
"""
import argparse
import struct
import sys
from pathlib import Path

ADDONS = ("RareFinder", "QuestFinder")
# Dalaran has two floors, so WorldMapArea.dbc leaves its edges empty. These are the first floor in DungeonMap.dbc.
FLOORS = {"Dalaran": (1052.51, 222.49, 6066.67, 5513.33)}
DEFAULT = Path(__file__).resolve().parents[2]


def main():
    p = argparse.ArgumentParser(description="Write the zone map edges RareFinder and QuestFinder need for their pins.")
    p.add_argument("dbc", help="WorldMapArea.dbc from a 3.3.5a server or client")
    p.add_argument("--addons", default=str(DEFAULT), help="folder that holds the addon folders (default: this repository)")
    p.add_argument("--out", help="write only this Maps.lua, inside an addon's folder")
    a = p.parse_args()
    outputs = [Path(a.out)] if a.out else [Path(a.addons) / name / "Maps.lua" for name in ADDONS if (Path(a.addons) / name).is_dir()]
    if not outputs:
        sys.exit(f"Neither RareFinder nor QuestFinder is in {a.addons}.")
    data = Path(a.dbc).read_bytes()
    if data[:4] != b"WDBC":
        sys.exit(f"{a.dbc} is not a DBC file.")
    count, fields, size, string_size = struct.unpack_from("<4I", data, 4)
    if fields != 11 or size != 44 or len(data) != 20 + count * size + string_size:
        sys.exit(f"{a.dbc} is not a complete 3.3.5a WorldMapArea.dbc.")
    strings = data[20 + count * size:]
    out = []
    zones = 0
    for n in range(count):
        _, area, zone, name = struct.unpack_from("<4i", data, 20 + n * size)
        left, right, top, bottom = struct.unpack_from("<4f", data, 36 + n * size)
        name = strings[name:strings.index(b"\0", name)].decode("utf-8")
        if name in FLOORS and not (left or right or top or bottom):
            left, right, top, bottom = FLOORS[name]
        if zone and left > right and top > bottom:      # zone 0 is a whole continent
            out.append(f'["{name}"] = {{ {area}, {left:.2f}, {right:.2f}, {top:.2f}, {bottom:.2f} }},')
            zones += 1
    if not zones:
        sys.exit(f"No zone maps were found in {a.dbc}.")
    for path in outputs:
        name = path.resolve().parent.name if path.resolve().parent.name in ADDONS else ADDONS[0]
        path.write_text("\n".join(["-- Written by tools/rares/make_map_data.py: map file = { map, left, right, top, bottom }", f"{name}Maps = {{", *out, "}", ""]))
        print(f"{zones} zone maps written to {path}")
    print("Restart the game to use them.")


if __name__ == "__main__":
    main()
