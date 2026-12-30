"""Writes tools/gear/Gear.lua and ItemGiver/Items.lua.

    python tools/gear/make_addon_data.py path/to/data/sql/base/db_world path/to/Spell.dbc

The first folder is in your AzerothCore source, Spell.dbc comes from your client.
Needs openpyxl. Item descriptions are not copied.
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import lua, sheet, spells, table, write

STATS = {3: "A", 4: "S", 5: "I", 6: "P", 7: "T", 12: "D", 13: "O", 14: "Y", 15: "B", 18: "H", 20: "C", 21: "C", 30: "F", 31: "H", 32: "C",
         35: "L", 36: "F", 37: "X", 38: "K", 39: "R", 42: "W", 43: "M", 44: "Z", 45: "W", 47: "N", 48: "V"}
RATINGS = {1 << 1: "D", 1 << 2: "O", 1 << 3: "Y", 1 << 4: "B", 224: "H", 1792: "C", 7 << 17: "F", 1 << 23: "X", 1 << 24: "Z", 7 << 14: "L"}
SLOTS = {1: "Head", 2: "Neck", 3: "Shoulder", 5: "Chest", 6: "Waist", 7: "Legs", 8: "Feet", 9: "Wrist", 10: "Hands", 11: "Finger", 12: "Trinket",
         13: "One-Hand", 14: "Shield", 15: "Ranged", 16: "Back", 17: "Two-Hand", 20: "Chest", 21: "Main Hand", 22: "Off Hand", 23: "Held", 25: "Ranged",
         26: "Ranged", 28: "Relic"}
WEAPONS = {0: "Axe", 1: "Axe", 2: "Bow", 3: "Gun", 4: "Mace", 5: "Mace", 6: "Polearm", 7: "Sword", 8: "Sword", 10: "Staff", 13: "Fist", 15: "Dagger",
           16: "Thrown", 18: "Crossbow", 19: "Wand", 20: "Fishing Pole"}
ARMOR = {0: "Other", 1: "Cloth", 2: "Leather", 3: "Mail", 4: "Plate", 6: "Shield", 7: "Libram", 8: "Idol", 9: "Totem", 10: "Sigil"}
KINDS = ["Weapon", "Armor", "Container", "Consumable", "Trade Goods", "Gem", "Recipe", "Quest", "Other"]
CLASS_KIND = {0: "Consumable", 1: "Container", 2: "Weapon", 3: "Gem", 4: "Armor", 5: "Trade Goods", 6: "Consumable", 7: "Trade Goods", 9: "Recipe",
              11: "Container", 12: "Quest", 16: "Consumable"}
ALLIANCE, HORDE = 1101, 690
JUNK = re.compile(r"(?i)\btest\b|\bdeprecated\b|\bunused\b|\bmonster - |\[ph\]|\bdnd\b|^old |\bplaceholder\b|\bQA|^zz|\bNPC equip")


def side(row):
    races = row["AllowableRace"]
    if row["FlagsExtra"] & 3 == 1 or races > 0 and not races & ALLIANCE:
        return 2
    if row["FlagsExtra"] & 3 == 2 or races > 0 and not races & HORDE:
        return 1
    return 0


def stats(row, dbc):
    total = Counter()
    for i in range(1, 11):
        code = STATS.get(row[f"stat_type{i}"])
        if code:
            total[code] += row[f"stat_value{i}"]
    for i in range(1, 6):
        spell = dbc.get(row[f"spellid_{i}"])
        if not spell or row[f"spelltrigger_{i}"] != 1:     # 1: always on while worn
            continue
        power = Counter()
        for e in range(3):
            aura, value, misc = spell[95 + e], spell[80 + e] + 1, spell[110 + e]
            if spell[71 + e] != 6:
                continue
            if aura == 99:
                total["K"] += value
            elif aura == 124:
                power["ranged"] += value
            elif aura == 13 and misc == 126 or aura == 135:
                power["spell"] = max(power["spell"], value)
            elif aura == 85 and misc == 0:
                total["M"] += value
            elif aura == 158:
                total["V"] += value
            elif aura == 123:
                total["N"] += abs(value)
            elif aura == 189 and misc in RATINGS:
                total[RATINGS[misc]] += value
        total["W"] += power["spell"]
        if power["ranged"] and not any(spell[95 + e] == 99 for e in range(3)):
            total["R"] += power["ranged"]
    total["J"] = row["armor"]
    if row["class"] == 2 and row["delay"]:
        total["G"] = round((row["dmg_min1"] + row["dmg_max1"] + row["dmg_min2"] + row["dmg_max2"]) / 2 / (row["delay"] / 1000), 1)
    for i in range(1, 4):
        if row[f"socketColor_{i}"]:
            total["U" if row[f"socketColor_{i}"] == 1 else "Q"] += 1
    return "".join(f"{code}{value:g}" for code, value in sorted(total.items()) if value)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    dbc, _ = spells(sys.argv[2])
    rows = list(table(sys.argv[1], "item_template"))
    listed = {r["Item ID"]: r for r in sheet("WoW-335-Item-List.xlsx", "Items")}
    raids = {r["Dungeon or Raid"] for r in sheet("AzerothCore-Voted-Lists.xlsx", "Dungeon access") if r["Kind"] == "Raid"}
    by_id, rewards = {q["Quest ID"]: q for q in sheet("WoW-335-Quest-List.xlsx", "Quests")}, defaultdict(set)
    for q in table(sys.argv[1], "quest_template"):
        for column in [f"RewardItem{n}" for n in range(1, 5)] + [f"RewardChoiceItemID{n}" for n in range(1, 7)]:
            if q[column] and q["ID"] in by_id:
                rewards[q[column]].add(q["ID"])

    # The boss loot list knows exactly which boss or chest has an item. World bosses count as raids.
    bosses = defaultdict(list)
    for r in sheet("WoW-335-Boss-Loot.xlsx", "Boss loot"):
        raid = r["Dungeon or Raid"] in raids or r["Difficulty"] == "World boss"
        bosses[r["Item ID"]].append((raid, -r["Drop Chance"], f'{r["Boss"]} ({r["Dungeon or Raid"]}' + (f', {r["Difficulty"]})' if r["Difficulty"] not in ("Normal", "World boss") else ")")))

    def source(where, main):
        """1 dungeon 2 raid 3 vendor for gold 4 vendor for currency 5 crafted 6 quest 7 world"""
        if main == "Dungeon or raid drop":
            return 2 if any(r in where for r in raids) else 1
        if main == "Vendor":
            return 4 if "special currency" in where.split(";")[0] else 3
        return {"Crafted": 5, "Crafted or created": 5, "Quest reward": 6, "Given for a quest": 6}.get(main, 7)

    # The builder of BestInSlot knows what the quests behind an item ask for: some are only for one class.
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    from bis.make_addon_data import limits, quest_rules, unusable
    rules, choices, lent = quest_rules(sys.argv[1], {r["entry"]: r for r in rows}, by_id)

    places, gear, slots = {}, defaultdict(list), Counter()
    for r in rows:
        info = listed.get(r["entry"])
        slot = SLOTS.get(r["InventoryType"])
        if not info or not slot or r["class"] not in (2, 4) or info["Main Source"] == "Not found":
            continue
        if r["RandomProperty"] or r["RandomSuffix"] or r["ScalingStatDistribution"] or r["subclass"] == 20 and r["class"] == 2:
            continue
        values = stats(r, dbc)
        if not re.search(r"[^JG\d.]", values) and "G" not in values:       # nothing but armor
            continue
        team, level, where = side(r), r["RequiredLevel"], info["Where to Get It"]
        kind_of_source = source(where, info["Main Source"])
        drops = sorted(bosses.get(r["entry"], ()))
        if drops and kind_of_source in (1, 2, 7):
            kind_of_source = 2 if drops[0][0] else 1
            where = "; ".join(dict.fromkeys(d[2] for d in drops))
        elif kind_of_source == 7 and any(name in where for name in raids):
            kind_of_source = 2
        if info["Main Source"] in ("Quest reward", "Given for a quest") and rewards.get(r["entry"]):
            # By quest ID, because different quests can have the same name.
            named = [by_id[q] for q in rewards[r["entry"]]]
            teams = {q["Side"] for q in named}
            team = team or (1 if teams == {"Alliance"} else 2 if teams == {"Horde"} else 0)
            level = max(level, min(q["Min Level"] or max(q["Quest Level"] - 5, 1) for q in named))
            if all(str(q["Type"]).startswith("Raid") or q["Zone or Category"] in raids for q in named):
                kind_of_source = 2
        where = re.sub(r"\(near ([^()]*)\)", r"(\1)", where.split(" | ")[0])
        parts = where.split("; ")
        where = "; ".join(parts[:2]) + (" and more" if len(parts) > 2 and "more)" not in parts[1] else "")
        kind = (WEAPONS if r["class"] == 2 else ARMOR).get(r["subclass"], "Other")
        classes = r["AllowableClass"] if r["AllowableClass"] > 0 and r["AllowableClass"] & 1535 != 1535 else ""
        if unusable(r, info, rules, lent):      # it vanishes, or its quest takes it back or cannot be started
            continue
        level, classes, team, _ = limits(r, info, "", level, classes, team, rules, choices)
        gear[slot].append("~".join(map(str, [r["entry"], r["name"].strip().replace("~", "-"), r["Quality"], kind, r["ItemLevel"], level or "", classes,
                                            team or "", values, kind_of_source,
                                            places.setdefault(where, len(places) + 1)])))
    text = ("-- Written by tools/gear/make_addon_data.py. Do not edit by hand.\n"
            "-- id~name~quality~kind~item level~level needed~classes~side~stats~source~place\nlocal _, shared = ...\nshared.gear = {\n")
    for slot, lines in gear.items():
        text += f"[{lua(slot)}] = {{\n" + ",\n".join(lua(l) for l in lines) + "\n},\n"
    write("tools/gear/Gear.lua", text + "}\nshared.places = {\n" + ",\n".join(map(lua, places)) + "\n}\n")
    print({s: len(l) for s, l in gear.items()}, sum(map(len, gear.values())), "items,", len(places), "places")

    unused = {r["Item ID"] for r in sheet("WoW-335-Item-List.xlsx", "Test and unused")}
    groups, seen = defaultdict(list), 0
    for r in sorted(rows, key=lambda r: (r["name"].lower(), r["entry"])):
        name = r["name"].strip()
        if not name or r["entry"] in unused or JUNK.search(name) or r["Quality"] > 7:
            continue
        kind = CLASS_KIND.get(r["class"], "Other")
        sub = {2: WEAPONS, 4: ARMOR}.get(r["class"], {}).get(r["subclass"], "")
        slot = SLOTS.get(r["InventoryType"], "") if kind in ("Weapon", "Armor") else ""
        groups[kind].append("~".join(map(str, [r["entry"], name.replace("~", "-"), r["Quality"], sub if sub != slot else "", slot, r["ItemLevel"],
                                              r["RequiredLevel"] or "", max(1, r["stackable"]) if r["stackable"] != 2147483647 else 1000])))
        seen += 1
    text = ("-- Written by tools/gear/make_addon_data.py. Do not edit by hand.\n"
            "-- One long text per kind, one item per line: id~name~quality~type~slot~item level~level needed~stack\nlocal _, shared = ...\n"
            "shared.kinds = { " + ", ".join(map(lua, KINDS)) + " }\nshared.items = {\n")
    for kind in KINDS:
        assert not any("]]" in l for l in groups[kind])
        text += "[[\n" + "\n".join(groups[kind]) + "\n]],\n"
    write("ItemGiver/Items.lua", text + "}\n")
    print({k: len(v) for k, v in groups.items()}, seen, "items")


if __name__ == "__main__":
    main()
