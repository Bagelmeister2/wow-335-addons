"""Writes ShopFinder/Shops.lua from the Vendors sheet.

    python tools/vendors/make_addon_data.py

Needs openpyxl. city_vendors.txt says which vendors stand inside a capital city.
"""
import re
from pathlib import Path

from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REGIONS = {
    1: "Orgrimmar|Undercity|Thunder Bluff|Silvermoon City|Stormwind|Ironforge|Darnassus|The Exodar|Shattrath City|Dalaran",
    2: "Alterac Mountains|Arathi Highlands|Badlands|Burning Steppes|Deadwind Pass|Dun Morogh|Duskwood|Eastern Plaguelands|Elwynn Forest|"
       "Eversong Woods|Ghostlands|Hillsbrad Foothills|Isle of Quel'Danas|Loch Modan|Redridge Mountains|Searing Gorge|Silverpine Forest|"
       "Stranglethorn Vale|Swamp of Sorrows|The Hinterlands|Tirisfal Glades|Western Plaguelands|Westfall|Wetlands",
    3: "Ashenvale|Azshara|Azuremyst Isle|Bloodmyst Isle|Darkshore|Desolace|Durotar|Dustwallow Marsh|Felwood|Feralas|Moonglade|Mulgore|"
       "Silithus|Stonetalon Mountains|Tanaris|Teldrassil|The Barrens|Thousand Needles|Un'Goro Crater|Winterspring",
    4: "Blade's Edge Mountains|Hellfire Peninsula|Nagrand|Netherstorm|Shadowmoon Valley|Terokkar Forest|Zangarmarsh",
    5: "Borean Tundra|Crystalsong Forest|Dragonblight|Grizzly Hills|Howling Fjord|Icecrown|Sholazar Basin|The Storm Peaks|Wintergrasp|Zul'Drak",
}
REGION = {zone: region for region, zones in REGIONS.items() for zone in zones.split("|")}
RENAME = {"Azuremyst": "Azuremyst Isle", "Bloodmyst": "Bloodmyst Isle", "Stormwind City": "Stormwind", "Shadowmoon": "Shadowmoon Valley",
          "Icecrown Glacier": "Icecrown", "Storm Peaks": "The Storm Peaks", "Blade's Edge": "Blade's Edge Mountains",
          "No fixed spawn": "Not always there", "Eastern Plaguelands: Acherus": "Ebon Hold", "Ebon Hold (death knight start)": "Ebon Hold",
          "Aboard a ship or zeppelin": "Ships and airships", "Alliance airship over Icecrown": "Ships and airships",
          "Horde airship over Icecrown": "Ships and airships", "The Great Sea": "Ships and airships",
          "Programmer Isle (unused)": "Not always there", "many places": "Several places", "Eastern Kingdoms": "Several places"}


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    lines = load_workbook(ROOT / "docs/AzerothCore-Voted-Lists.xlsx", data_only=True, read_only=True)["Vendors"].iter_rows(values_only=True)
    head = next(lines)
    rows = [dict(zip(head, line)) for line in lines]
    city = dict(line.split("\t") for line in (HERE / "city_vendors.txt").read_text().splitlines() if line[0] != "#")

    items, vendors, restock = {}, {}, {}
    for r in rows:
        if r["Item ID"] not in items or r["Price (gold)"] is not None:
            items[r["Item ID"]] = r
        cost = re.search(r"\[cost (\d+)\]", r["Special Currency"])
        fields = [r["Item ID"], r["Stock Limit"] or "", restock.setdefault(r["Restock Time"], len(restock) + 1) if r["Restock Time"] else "",
                  cost[1] if cost else "", "g" if cost and r["Price (gold)"] is not None else ""]
        while fields[-1] == "":
            fields.pop()
        vendors.setdefault(r["Vendor ID"], (r, []))[1].append(",".join(map(str, fields)))

    def where(vendor, location):
        if str(vendor) in city:
            return city[str(vendor)], ""
        zone, _, spot = re.sub("^near ", "", location).partition(", ")
        if " and " in location and location not in REGION:
            return "Several places", location
        return RENAME.get(zone, zone), spot or (location if zone in ("Eastern Kingdoms", "many places") else "")

    placed = {v: where(v, r["Location"]) for v, (r, _) in vendors.items()}
    zones = sorted({z for z, _ in placed.values()}, key=lambda z: (REGION.get(z, 6), z))
    lists = {}
    for _, sales in vendors.values():
        lists.setdefault(";".join(sales), len(lists) + 1)
    out = ["-- Written by tools/vendors/make_addon_data.py. Do not edit by hand.", "",
           "-- { zone, 1 city 2 Eastern Kingdoms 3 Kalimdor 4 Outland 5 Northrend 6 other }", "ShopFinderZones = {",
           *(f"{{ {lua(z)}, {REGION.get(z, 6)} }}," for z in zones), "}", "",
           "ShopFinderRestock = { " + ", ".join(map(lua, restock)) + " }", "",
           "-- item ID = name ~ quality ~ level ~ price in copper ~ for how many", "ShopFinderItems = {"]
    for i, r in sorted(items.items()):
        copper = "" if r["Price (gold)"] is None else round(r["Price (gold)"] * 10000)
        fields = [r["Item"], r["Quality"], r["Level"] or "", copper, r["For How Many"] if r["For How Many"] > 1 else ""]
        assert not any("~" in str(f) or "|" in str(f) for f in fields), fields
        out.append(f'[{i}]={lua("~".join(map(str, fields)))},')
    out += ["}", "", "-- What is sold: item ID, stock limit, restock time, special cost, g if it costs gold too; ...",
            "ShopFinderLists = {", *(f"{lua(text)}," for text in lists), "}", "",
            "-- { zone, name, title, nearest landmark, vendor ID, list }", "ShopFinderVendors = {"]
    key = lambda v: (zones.index(placed[v][0]), vendors[v][0]["Vendor"].lower(), v)
    for v in sorted(vendors, key=key):
        r, sales = vendors[v]
        zone, spot = placed[v]
        out.append(f'{{ {zones.index(zone) + 1}, {lua(r["Vendor"])}, {lua(r["Vendor Title"] or "")}, {lua(spot)}, {v}, {lists[";".join(sales)]} }},')
    text = "\n".join(out + ["}", ""])
    text.encode("ascii")
    (ROOT / "ShopFinder/Shops.lua").write_text(text)
    print(len(zones), "zones,", len(vendors), "vendors,", len(items), "items,", len(rows), "sales in", len(lists), "lists,", len(text) // 1024, "KB")
    print("other:", [z for z in zones if z not in REGION], "| no vendors:", [z for z in REGION if z not in zones])


if __name__ == "__main__":
    main()
