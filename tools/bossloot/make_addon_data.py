"""Writes LootLedger/Loot.lua from the boss loot and dungeon access spreadsheets.

    python tools/bossloot/make_addon_data.py

Needs openpyxl. boss_order.txt holds the order the bosses are listed in.
"""
from pathlib import Path

from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CLASSIC = {33, 34, 36, 43, 47, 48, 70, 90, 109, 129, 189, 209, 229, 230, 289, 309, 329, 349, 389, 409, 429, 469, 509, 531}
BURNING_CRUSADE = {269, 532, 534, *range(540, 559), 560, 564, 565, 568, 580, 585}
DIFFICULTY = ["Normal", "10-player", "25-player", "Heroic", "10-player Heroic", "25-player Heroic"]


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"') + '"'


def rows(file, sheet):
    lines = load_workbook(ROOT / "docs" / file, data_only=True, read_only=True)[sheet].iter_rows(values_only=True)
    head = next(lines)
    return [dict(zip(head, line)) for line in lines]


def number(value):
    return f"{value:.5f}".rstrip("0").rstrip(".")


def main():
    loot, bosses = rows("WoW-335-Boss-Loot.xlsx", "Boss loot"), rows("WoW-335-Boss-Loot.xlsx", "Bosses")
    access = {}
    for r in rows("AzerothCore-Voted-Lists.xlsx", "Dungeon access"):
        level = access.get(r["Dungeon or Raid"], (99,))[0]
        access[r["Dungeon or Raid"]] = (min(level, r["Min Level"]), r["Kind"], r["Map ID"])
    order = {tuple(line.split("\t")): i for i, line in enumerate((HERE / "boss_order.txt").read_text().splitlines())}

    items, notes, groups = {}, {}, {}
    for r in loot:
        items[r["Item ID"]] = r
        note = lambda text: notes.setdefault(text, len(notes) + 1) if text else ""
        key = (r["Dungeon or Raid"], r["Boss"])
        entry = [r["Item ID"], number(r["Drop Chance"]), number(r["Average per Kill"]) if r["Average per Kill"] / r["Drop Chance"] > 1.05 else "",
                 note(r["Only When"]), note(r["Who or What It Needs"])]
        while entry[-1] == "":
            entry.pop()
        groups.setdefault(key, {}).setdefault(r["Difficulty"], []).append(",".join(map(str, entry)))
    npcs, gold = {}, {}
    for r in bosses:
        key = (r["Dungeon or Raid"], r["Boss"])
        kind, ids = r["Dropped By"].split(" ", 1)
        if kind == "NPC":
            npcs.setdefault(key, []).append(ids)
        if r["Most Gold"]:
            gold[key + (r["Difficulty"],)] = f'{number(r["Least Gold"])}-{number(r["Most Gold"])}'

    def place(name):
        level, kind, area = access.get(name, (0, "World", None))
        era = 4 if area is None else 1 if area in CLASSIC else 2 if area in BURNING_CRUSADE else 3
        return era, kind == "Raid", level, name

    places = sorted({key[0] for key in groups}, key=place)
    rank = lambda d: next((i for i, name in enumerate(DIFFICULTY) if d.split(" and ")[0] == name), 9)
    out = ["-- Written by tools/bossloot/make_addon_data.py. Do not edit by hand.", "",
           "-- { name, 1 Classic 2 Burning Crusade 3 Wrath 4 World, raid }", "LootLedgerPlaces = {"]
    out += [f"{{ {lua(p)}, {place(p)[0]}, {'true' if place(p)[1] else 'false'} }}," for p in places]
    out += ["}", "", "LootLedgerNotes = {", *(f"{lua(n)}," for n in notes), "}", "",
            "-- item ID = name ~ quality ~ type ~ slot ~ item level ~ level to equip", "LootLedgerItems = {"]
    for i, r in sorted(items.items()):
        fields = [r["Item"], r["Quality"], r["Type"], r["Slot"] if r["Slot"] != r["Type"] else None, r["Item Level"], r["Level to Equip"] or None]
        fields = ["" if f is None else str(f) for f in fields]
        assert not any("~" in f or "|" in f for f in fields), fields
        out.append(f'[{i}]={lua("~".join(fields))},')
    out += ["}", "", "-- { place, boss, NPC IDs, difficulty, gold, loot, difficulty, gold, loot, ... }",
            "-- loot: item ID, chance, average if more than one, only-when note, needs note; ...", "LootLedgerBosses = {"]
    for key in sorted(groups, key=lambda k: (places.index(k[0]), order[k])):
        parts = [str(places.index(key[0]) + 1), lua(key[1]), lua(",".join(npcs.get(key, [])))]
        for difficulty in sorted(groups[key], key=lambda d: (rank(d), d)):
            parts += [lua(difficulty), lua(gold.get(key + (difficulty,), "")), lua(";".join(groups[key][difficulty]))]
        out.append("{ " + ", ".join(parts) + " },")
    text = "\n".join(out + ["}", ""])
    text.encode("ascii")
    (ROOT / "LootLedger/Loot.lua").write_text(text)
    print(len(places), "places,", len(groups), "bosses,", len(loot), "drops,", len(items), "items,", len(text) // 1024, "KB")


if __name__ == "__main__":
    main()
