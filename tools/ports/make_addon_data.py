"""Writes PortFinder/Ports.lua from docs/WoW-335-Teleport-List.xlsx.

    python tools/ports/make_addon_data.py

Needs openpyxl. The numbered "Corpse Catcher" helper graveyards are left out.
"""
import importlib.util
import re
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("quest_data", ROOT / "tools/quests/make_addon_data.py")
shared = importlib.util.module_from_spec(spec)      # zone names and city boxes are the same as QuestFinder's
spec.loader.exec_module(shared)
lua = shared.lua


def zone_of(area, x, y, z, where, landmark):
    for city, (m, x1, x2, y1, y2, z1, z2) in shared.CITIES.items():
        if m == area and x1 <= x <= x2 and y1 <= y <= y2 and z1 <= z <= z2:
            return city, 1, ""
    if area not in shared.CONTINENTS:
        return re.sub(r" \(.*\)$", "", where), 6, ""
    zone, _, spot = re.sub("^near ", "", (landmark or where).replace(" - ", ", ")).partition(", ")
    zone = shared.RENAME.get(zone.strip(" ,"), zone.strip(" ,"))
    return zone, shared.REGION.get(zone, 6), spot


def main():
    book = load_workbook(ROOT / "docs/WoW-335-Teleport-List.xlsx", data_only=True, read_only=True)
    rows = []
    for sheet, kind in (("Teleports", "p"), ("Doorways and portals", "d"), ("Graveyards", "g")):
        lines = book[sheet].iter_rows(values_only=True)
        head = next(lines)
        for r in (dict(zip(head, line)) for line in lines):
            command = r.get("Type This") or ""
            x, y, z, area = (float(v) for v in (r.get("Or Use Coordinates") or r.get("Go Where It Leads")).split()[2:])
            name = r.get("Place") or r.get("Doorway or Portal") or r["Graveyard"]
            landmark = r.get("Landmark") or (re.sub(r"\s*\b(GY|Graveyard)\b.*$", "", r["Graveyard"]) if kind == "g" else None)
            if "Corpse Catcher" in name:
                continue
            zone, region, spot = zone_of(int(area), x, y, z, r.get("Map") or r.get("Map It Leads To"), landmark)
            saved = ""
            if kind == "p" and command.startswith(".teleport ") and not r["Note"]:
                saved = command[10:]
                if saved == name.replace(" ", ""):
                    saved = "="         # the name without its spaces
            rows.append((region, zone, name, kind, saved, x, y, z, int(area), spot if kind != "g" else ""))
    # Outdoors, a label that is not a zone (a test name, say) takes the zone of the nearest good one.
    good = [r for r in rows if r[0] in (2, 3, 4, 5) and r[3] == "p"]
    for i, r in enumerate(rows):
        if r[0] == 6 and r[8] in shared.CONTINENTS and r[1] not in ("GM Island",):
            near = min((g for g in good if g[8] == r[8]), key=lambda g: (g[5] - r[5]) ** 2 + (g[6] - r[6]) ** 2)
            rows[i] = (near[0], near[1], *r[2:9], "")
    zones = sorted({(region, zone) for region, zone, *_ in rows})
    names = [z for _, z in zones]
    assert len(names) == len(set(names)), "one zone is in two regions"
    spots = {}
    out = []
    for region, zone, name, kind, saved, x, y, z, area, spot in sorted(rows, key=lambda r: (names.index(r[1]), r[2].lower(), r[3])):
        fields = [kind, names.index(zone) + 1, name, saved, f"{x:g},{y:g},{z:g},{area}", spots.setdefault(spot, len(spots) + 1) if spot else ""]
        fields = [str(f) for f in fields]
        assert not any("~" in f or "|" in f for f in fields), fields
        out.append(lua("~".join(fields).rstrip("~")) + ",")
    text = "\n".join([
        "-- Written by tools/ports/make_addon_data.py. Do not edit by hand.", "",
        "-- { zone, 1 city 2 Eastern Kingdoms 3 Kalimdor 4 Outland 5 Northrend 6 dungeon, raid or other }",
        "PortFinderZones = {", *(f"{{ {lua(z)}, {r} }}," for r, z in zones), "}", "", "PortFinderSpots = {", *(f"{lua(s)}," for s in spots), "}", "",
        "-- p place, d doorway, g graveyard ~ zone ~ name ~ .teleport name (= means the name without spaces) ~ x, y, z, map ~ landmark",
        "PortFinderPorts = {", *out, "}", ""])
    text.encode("ascii")
    (ROOT / "PortFinder/Ports.lua").write_text(text)
    print(len(rows), "ports,", len(zones), "zones,", len(text) // 1024, "KB; other:", [z for r, z in zones if r == 6])


if __name__ == "__main__":
    main()
