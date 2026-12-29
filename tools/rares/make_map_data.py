"""Turns on RareFinder's map pins, using WorldMapArea.dbc from your own server.

    python make_map_data.py path/to/dbc/WorldMapArea.dbc
    python make_map_data.py path/to/dbc/WorldMapArea.dbc --out path/to/AddOns/RareFinder/Maps.lua

WorldMapArea.dbc is in the "dbc" folder of the server's data directory. Only the
edges of each zone map are copied. Needs Python 3.8 or later and nothing else.
"""
import argparse
import struct
import sys
from pathlib import Path

DEFAULT = Path(__file__).resolve().parents[2] / "RareFinder/Maps.lua"


def main():
    p = argparse.ArgumentParser(description="Write the zone map edges RareFinder needs for its pins.")
    p.add_argument("dbc", help="WorldMapArea.dbc from a 3.3.5a server or client")
    p.add_argument("--out", default=str(DEFAULT), help="where to write Maps.lua")
    a = p.parse_args()
    data = Path(a.dbc).read_bytes()
    if data[:4] != b"WDBC":
        sys.exit(f"{a.dbc} is not a DBC file.")
    count, fields, size, string_size = struct.unpack_from("<4I", data, 4)
    if fields != 11 or size != 44 or len(data) != 20 + count * size + string_size:
        sys.exit(f"{a.dbc} is not a complete 3.3.5a WorldMapArea.dbc.")
    strings = data[20 + count * size:]
    out = ["-- Written by tools/rares/make_map_data.py: map file = { map, left, right, top, bottom }", "RareFinderMaps = {"]
    zones = 0
    for n in range(count):
        _, area, zone, name = struct.unpack_from("<4i", data, 20 + n * size)
        left, right, top, bottom = struct.unpack_from("<4f", data, 36 + n * size)
        name = strings[name:strings.index(b"\0", name)].decode("utf-8")
        if zone and left > right and top > bottom:      # zone 0 is a whole continent
            out.append(f'["{name}"] = {{ {area}, {left:.2f}, {right:.2f}, {top:.2f}, {bottom:.2f} }},')
            zones += 1
    if not zones:
        sys.exit(f"No zone maps were found in {a.dbc}.")
    Path(a.out).write_text("\n".join(out + ["}", ""]))
    print(f"{zones} zone maps written to {a.out}. Restart the game to use them.")


if __name__ == "__main__":
    main()
