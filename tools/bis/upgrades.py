"""Writes BestInSlot/More.lua: the PvP gear that only the Upgrades view lists, and the speed of weapons.

    python tools/bis/upgrades.py path/to/data/sql/base/db_world

Run it after tools/gear/make_addon_data.py and tools/bis/make_addon_data.py. PvP gear has resilience, so the best sets
leave it out. The speeds are for the specs whose first priority in the guide is a slow weapon with much damage
(BestInSlot/Guide.lua). The guide asks for that only at level 60.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import ROOT, lua, table, write

LETTERS = {"1": "D", "2": "R", "3": "V", "4": "T", "5": "C", "6": "Q", "7": "W", "8": "P"}
TWO_HANDED, ONE_HANDED = {17}, {13, 21, 22}


def main():
    rows = {r["entry"]: r for r in table(sys.argv[1], "item_template")}
    known = set(map(int, re.findall(r'^"(\d+)~', (ROOT / "BestInSlot/Items.lua").read_text(encoding="utf-8"), re.M)))
    text = (ROOT / "tools/gear/Gear.lua").read_text(encoding="utf-8")
    at = text.index("shared.places")
    where = re.findall(r'^"(.*)",?$', text[at:], re.M)
    gear, places, slot = defaultdict(list), {}, None
    for line in text[:at].splitlines():
        head = re.match(r'\["([\w -]+)"\] = \{', line)
        slot = head[1] if head else slot
        if not re.match(r'"\d+~', line):
            continue
        id_, name, quality, kind, item_level, level, classes, team, stats, source, place = line.rstrip(",")[1:-1].replace('\\"', '"').split("~")
        if int(id_) in known or "L" not in re.sub(r"[^A-Z]", "", stats):
            continue
        r = rows[int(id_)]
        sockets = "".join({1: "M", 2: "R", 4: "Y", 8: "B"}.get(r[f"socketColor_{n}"], "") for n in range(1, 4))
        stats = re.sub(r"[QU]\d+", "", stats)
        need = int(level or 0)
        era = 1 if need <= 60 else 2 if need <= 70 else 3
        number = places.setdefault(where[int(place) - 1].replace('\\"', '"'), len(places) + 1)
        gear[slot].append("~".join(map(str, [id_, name, quality, kind, item_level, level, classes, team, stats, "", f"{LETTERS[source]}{era}001", era, "", "", "u",
                                            "", "", sockets, "", -number])))
    speeds = {"two": [], "one": []}
    for r in sorted(rows.values(), key=lambda r: r["entry"]):
        if r["class"] == 2 and r["RequiredLevel"] <= 60 and r["delay"] > 0 and r["Quality"] > 1:
            group = "two" if r["InventoryType"] in TWO_HANDED else "one" if r["InventoryType"] in ONE_HANDED else None
            if group:
                speeds[group].append(f'{r["entry"]}:{r["delay"] / 1000:g}')
    out = ["-- Written by tools/bis/upgrades.py. Do not edit by hand.\n-- PvP gear, as in Items.lua. Its places have numbers below 0.\n"
           "local _, shared = ...\nshared.pvp = { items = {\n"]
    for slot, lines in gear.items():
        out.append(f"[{lua(slot)}] = {{\n" + ",\n".join(map(lua, lines)) + "\n},\n")
    out.append("}, places = {\n" + ",\n".join(map(lua, places)) + "\n} }\n-- item:seconds between two attacks, for weapons up to level 60\nshared.speeds = {\n")
    for group, parts in speeds.items():
        out.append(f'{group} = "' + " ".join(parts) + '",\n')
    write("BestInSlot/More.lua", "".join(out) + "}\n")
    print(sum(map(len, gear.values())), "pieces of PvP gear,", len(places), "places,", {k: len(v) for k, v in speeds.items()}, "speeds")


if __name__ == "__main__":
    main()
