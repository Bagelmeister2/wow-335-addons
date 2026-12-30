"""The most armor that a tank could have with gear of the list, against the armor that takes 75% off a raid boss's hits.

usage: python3 -I tools/bis/armor_most.py assets/database/db.json

db.json is from the WoWSims simulator for 3.3.5 (github.com/wowsims/wotlk, MIT License). It has the armor that form and
talents multiply (base) apart from bonus armor. An item it lacks counts as all base, which is never too little. Every slot
takes the piece with the most armor, whatever else it has, with the best agility gems and armor or agility enchants.
Beside the gear: level, Devotion Aura, Gift of the Wild, Blessing of Kings, agility totem, the meta gem and an elixir.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ADDON = Path(__file__).resolve().parents[2] / "BestInSlot"
SLOTS = {"Head": 1, "Neck": 1, "Shoulder": 1, "Back": 1, "Chest": 1, "Wrist": 1, "Hands": 1, "Waist": 1, "Legs": 1, "Feet": 1, "Finger": 2, "Trinket": 2}
PLATE, LEATHER = {"Plate", "Mail", "Leather", "Cloth"}, {"Leather", "Cloth"}
# class: bit, armor kinds, base armor multiplied by form or presence and talents, agility multiplied by talents
TANKS = {"WARRIOR": (1, PLATE, 1.1, 1), "PALADIN": (2, PLATE, 1.1, 1), "DEATHKNIGHT": (32, PLATE, 1.6 * 1.1, 1),
         "DRUID": (1024, LEATHER, 4.7 * 1.33 * 1.1, 1.08 * 1.06)}
# level: agility of a gem, of level and group, armor of the group and an elixir
LEVELS = {60: (0, 200, 735 + 384 + 450), 70: (10, 220, 861 + 455 + 550), 80: (20, 307, 1807 + 1050 + 800)}


def lines(name, part):
    text = (ADDON / name).read_text(encoding="utf-8")
    place = None
    for line in text[text.index(part):].splitlines():
        if found := re.match(r'\["(.+)"\] = {', line):
            place = found[1]
        elif line.startswith('"'):
            yield place, line.rstrip(',').strip('"').split("~")


def amount(stats, code):
    found = re.search(rf"{code}(-?[\d.]+)", stats)
    return float(found[1]) if found else 0


def main():
    base = {item["id"]: item["stats"] for item in json.loads(Path(sys.argv[1]).read_text())["items"]}
    items = [(place, f) for place, f in lines("Items.lua", "shared.items") if len(f) > 15]
    enchants = [f for _, f in lines("Extras.lua", "shared.enchants") if len(f) > 5]
    for name, (bit, kinds, times, more) in TANKS.items():
        for level, (gem, agility, other) in LEVELS.items():
            each = 2 * 1.1 * more       # armor for a point of agility
            best = defaultdict(list)
            for place, f in items:
                if f[5] and int(f[5]) > level or f[6] and not int(f[6]) & bit or place == "Shield" and bit > 2:
                    continue
                if place in SLOTS and place not in ("Neck", "Finger", "Trinket", "Back") and f[3] not in kinds:
                    continue
                armor, known = amount(f[8], "J"), base.get(int(f[0]))
                bonus = min(known[34], armor) if known else armor if place not in SLOTS and place != "Shield" or place in ("Neck", "Finger", "Trinket") else 0
                sockets = len(f[17]) + (place == "Waist")
                best[place].append((armor - bonus) * times * 1.02 + bonus + amount(f[9], "J") + each * (amount(f[8], "A") + amount(f[9], "A") + sockets * gem))
            most = sum(sum(sorted(best[place], reverse=True)[:count]) for place, count in SLOTS.items())
            top = {place: max(values) for place, values in best.items()}
            most += max(top["Two-Hand"], max(top["One-Hand"], top["Main Hand"]) + max(top.get("Shield", 0), top["Off Hand"], top["Held"], top["One-Hand"]))
            most += max(top.get("Ranged", 0), top.get("Relic", 0))
            for slot in ("1", "3", "15", "5", "9", "10", "7", "8", "1H", "2H"):
                most += max([amount(f[3], "J") + each * amount(f[3], "A") for f in enchants if slot in f[2].split(",") and (not f[5] or int(f[5]) <= level)] + [0])
            most += each * agility + other
            stop = 3 * (85 * (level + 3 + 4.5 * (level + 3 - 59)) + 400)
            print(f"{name:12} level {level}: at most {most:6.0f} of {stop:.0f} armor")
            if most >= stop:
                print("             reached, but only by a set chosen for nothing but armor, and with unknown armor taken as base")


main()
