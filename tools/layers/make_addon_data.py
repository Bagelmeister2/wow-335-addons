"""Writes MapLayers/Layers.lua: services, trainers, dungeon doors, fishing pools, forges and chests.

    python tools/layers/make_addon_data.py path/to/data/sql/base/db_world path/to/GatherMate_Data path/to/pfQuest

The first folder is in your AzerothCore source. GatherMate_Data tells which zone a
spot near a border is in (see tools/nodes/make_addon_data.py). pfQuest (MIT) tells
which side an NPC is on; its source is at github.com/shagu/pfQuest.
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "nodes"))
from common import lua, sheet, table, write
from make_addon_data import edges, labels

SERVICES = [(0x2000, "flight"), (0x10000, "inn"), (0x20000, "bank"), (0x200000, "auction"), (0x400000, "stable"), (0x1000, "repair")]
# City: map, the box it fills, and its lowest and highest point, because some are above or below a zone.
CITIES = {"Ogrimmar": (1, 1350, 2250, -4850, -4100, -99, 999), "ThunderBluff": (1, -1520, -850, -150, 380, 80, 999),
          "Darnassis": (1, 9620, 10200, 2050, 2680, 1280, 1450), "Undercity": (0, 1390, 1860, 40, 480, -200, 20),
          "Ironforge": (0, -5070, -4570, -1350, -780, 470, 560), "Stormwind": (0, -9180, -8280, 240, 1300, 60, 200),
          "SilvermoonCity": (530, 9330, 10130, -7600, -6990, -99, 999), "TheExodar": (530, -4350, -3600, -11950, -11230, -400, 60),
          "ShattrathCity": (530, -2290, -1390, 4850, 5750, -99, 999), "Dalaran": (571, 5350, 6250, 170, 1070, 480, 999)}
CLASSES = {1: "WARRIOR", 2: "PALADIN", 3: "HUNTER", 4: "ROGUE", 5: "PRIEST", 6: "DEATHKNIGHT", 7: "SHAMAN", 8: "MAGE", 9: "WARLOCK", 11: "DRUID"}
PROFESSIONS = {129: "First Aid", 164: "Blacksmithing", 165: "Leatherworking", 171: "Alchemy", 182: "Herbalism", 185: "Cooking", 186: "Mining",
               197: "Tailoring", 202: "Engineering", 333: "Enchanting", 356: "Fishing", 393: "Skinning", 755: "Jewelcrafting", 773: "Inscription"}
CRAFT = re.compile(r"(?i)^(forge|anvil|.* (forge|anvil)|moonwell|alchemy lab|mana loom|.*loom|cauldron of .*)$")
CHEST = re.compile(r"^(?:(?:Large |Bound |Solid |Battered |Tattered |Worn |Wooden |Heavy |Fel Iron |Adamantite |Felsteel |Khorium |Mithril |Iron |Dented |Mossy |"
                   r"Waterlogged |Scarlet |Primitive |Silken |Ornate |Duskwood |Buccaneer's )+)(?:Chest|Footlocker|Strongbox)$")
SIDES = {"A": 1, "H": 2, "AH": 0}
OUTDOORS = (0, 1, 530, 571)


def sides(db, pfquest, templates):
    """Faction template -> 0 both, 1 Alliance, 2 Horde. pfQuest knows the older ones, quests tell the rest."""
    votes, current = defaultdict(Counter), None
    for name in ("units", "units-tbc"):
        for line in open(Path(pfquest) / f"db/{name}.lua", encoding="utf-8"):
            match = re.match(r"  \[(\d+)\] = \{", line)
            if match:
                current = int(match[1])
            match = re.search(r'\["fac"\] = "(\w+)"', line)
            if match and current in templates:
                votes[templates[current]["faction"]][SIDES[match[1]]] += 1
    found = {faction: count.most_common(1)[0][0] for faction, count in votes.items()}
    races = {q["ID"]: q["AllowableRaces"] or 0 for q in table(db, "quest_template")}
    quests = defaultdict(Counter)
    for name in ("creature_queststarter", "creature_questender"):
        for r in table(db, name):
            allowed, template = races.get(r["quest"], 0), templates.get(r["id"])
            if template:
                quests[template["faction"]][1 if allowed and not allowed & 690 else 2 if allowed and not allowed & 1101 else 0] += 1
    for faction, count in quests.items():
        if faction not in found:
            found[faction] = 1 if count[1] and not count[2] else 2 if count[2] and not count[1] else 0
    return found


def zone_finder(zones, known):
    """A function that names the zone map a place belongs to, or None."""
    def zone(area, x, y, z):
        inside = lambda f: zones[f][3] <= y <= zones[f][2] and zones[f][5] <= x <= zones[f][4]
        for city, (m, x1, x2, y1, y2, z1, z2) in CITIES.items():
            if m == area and x1 <= x <= x2 and y1 <= y <= y2 and z1 <= z <= z2 and inside(city):
                return city
        points, files = known[area]
        for n in np.argsort((points[:, 0] - x) ** 2 + (points[:, 1] - y) ** 2)[:40]:
            if inside(files[n]):
                return files[n]
        return None

    return zone


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    db, zones = sys.argv[1], edges()
    known = labels(sys.argv[2], zones)
    templates = {r["entry"]: r for r in table(db, "creature_template")}
    side_of = sides(db, sys.argv[3], templates)

    zone = zone_finder(zones, known)
    layers, lost = defaultdict(lambda: defaultdict(list)), Counter()

    def add(layer, area, x, y, z, name, side=0, extra="", file=None):
        file = file or zone(area, x, y, z)
        if not file:
            lost[layer] += 1
            return
        _, _, left, right, top, bottom = zones[file]
        px, py = round((left - y) / (left - right) * 1000), round((top - x) / (top - bottom) * 1000)
        for other in layers[layer][file]:
            if other[2] == name and abs(other[0] - px) < 5 and abs(other[1] - py) < 8:
                return
        layers[layer][file].append((px, py, name, side, extra))

    seasonal = {name: {r["guid"] for r in table(db, f"game_event_{name}") if r["eventEntry"] > 0} for name in ("creature", "gameobject")}
    trainers = {r["Id"]: r for r in table(db, "trainer")}
    teaches = {r["CreatureId"]: r["TrainerId"] for r in table(db, "creature_default_trainer")}
    skills = defaultdict(Counter)
    for r in table(db, "trainer_spell"):
        if r["ReqSkillLine"] in PROFESSIONS:
            skills[r["TrainerId"]][r["ReqSkillLine"]] += 1
    spawns = [r for r in table(db, "creature") if r["map"] in OUTDOORS and r["guid"] not in seasonal["creature"] and r["id"] in templates]
    placed = np.array([(r["map"], r["position_x"], r["position_y"], side_of.get(templates[r["id"]]["faction"], 0)) for r in spawns])
    guessed = {}

    def side(r):
        faction = templates[r["id"]]["faction"]
        if faction in side_of:
            return side_of[faction]
        # Nobody of this faction has a quest, so look at who stands around.
        near = placed[(placed[:, 0] == r["map"]) & (np.hypot(placed[:, 1] - r["position_x"], placed[:, 2] - r["position_y"]) < 80)][:, 3]
        a, h = int((near == 1).sum()), int((near == 2).sum())
        guessed[templates[r["id"]]["name"]] = 1 if a > 3 * h else 2 if h > 3 * a else 0
        return guessed[templates[r["id"]]["name"]]

    for r in spawns:
        t = templates[r["id"]]
        at = (r["map"], r["position_x"], r["position_y"], r["position_z"])
        flag, sub = t["npcflag"], t["subname"] or ""
        for bit, layer in SERVICES:
            if flag & bit:
                add(layer, *at, t["name"], side(r), sub)
                break
        if flag & 0x10:
            trainer = trainers.get(teaches.get(r["id"]))
            if trainer and trainer["Type"] == 0 and trainer["Requirement"] in CLASSES:
                add("class", *at, t["name"], side(r), CLASSES[trainer["Requirement"]])
            elif sub == "Weapon Master":
                add("class", *at, t["name"], side(r), "Weapon Master")
            elif "Riding" in sub or "Flying Trainer" in sub:
                add("profession", *at, t["name"], side(r), "Riding")
            elif trainer and trainer["Type"] == 2 and skills[trainer["Id"]]:
                add("profession", *at, t["name"], side(r), PROFESSIONS[skills[trainer["Id"]].most_common(1)[0][0]])
    objects = {r["entry"]: r for r in table(db, "gameobject_template")}
    pools, crafts = set(), set()
    for r in table(db, "gameobject"):
        g = objects.get(r["id"])
        if not g or r["map"] not in OUTDOORS or r["guid"] in seasonal["gameobject"]:
            continue
        at, name = (r["map"], r["position_x"], r["position_y"], r["position_z"]), g["name"].strip()
        if g["type"] == 19:
            add("mail", *at, "Mailbox")
        elif g["type"] == 25:
            add("fish", *at, name)
            pools.add(name)
        elif g["type"] == 8 and CRAFT.match(name):
            add("craft", *at, name)
            crafts.add(name)
        elif g["type"] == 3 and CHEST.match(name) and not g["Data8"]:
            add("chest", *at, name)
    places = {}
    for r in sheet("AzerothCore-Voted-Lists.xlsx", "Dungeon access"):
        old = places.get(r["Map ID"])
        places[r["Map ID"]] = (r["Dungeon or Raid"], min(r["Min Level"], old[1] if old else 99), "Raid" if r["Kind"] == "Raid" else "Dungeon")
    triggers, doors = {r["entry"]: r for r in table(db, "areatrigger")}, set()
    for r in table(db, "areatrigger_teleport"):
        t = triggers.get(r["ID"])
        if t and t["map"] in OUTDOORS and r["target_map"] in places:
            name, level, kind = places[r["target_map"]]
            # Entrances are often at a border, so they go on every zone map that covers them.
            on = [f for f, (_, area, left, right, top, bottom) in zones.items() if area == t["map"] and right < t["y"] < left and bottom < t["x"] < top
                  and (f not in CITIES or zone(area, t["x"], t["y"], t["z"]) == f)]
            x, y, note = t["x"], t["y"], f"{kind}, level {level}"
            if not on:          # past the edge of every map: put it at the edge of the nearest one
                def edge(f):
                    _, _, left, right, top, bottom = zones[f]
                    return min(max(x, bottom + 1), top - 1), min(max(y, right + 1), left - 1)
                on = [min((f for f in zones if zones[f][1] == t["map"] and f not in CITIES), key=lambda f: np.hypot(edge(f)[0] - x, edge(f)[1] - y))]
                print(f"{name}: {np.hypot(edge(on[0])[0] - x, edge(on[0])[1] - y):.0f} yards past the edge of {on[0]}")
                (x, y), note = edge(on[0]), note + ", just past the edge of this map"
            for file in on:
                add("door", t["map"], x, y, t["z"], name, 0, note, file)
            doors.add(name)

    text = ("-- Written by tools/layers/make_addon_data.py from AzerothCore's database (GPL-2.0). Do not edit by hand.\n"
            "-- layer = { map file = lines of: tenths of a percent across~down~1 Alliance 2 Horde~name~more }\nlocal _, shared = ...\nshared.layers = {\n")
    for layer in ("flight", "inn", "mail", "bank", "auction", "stable", "repair", "class", "profession", "door", "fish", "craft", "chest"):
        text += f"{layer} = {{\n"
        for file in sorted(layers[layer]):
            text += f"[{lua(file)}] = [[\n" + "\n".join(f"{x}~{y}~{s or ''}~{n}~{e}" for x, y, n, s, e in sorted(layers[layer][file])) + "\n]],\n"
        text += "},\n"
        print(layer, sum(map(len, layers[layer].values())), "in", len(layers[layer]), "zones, lost", lost[layer])
    write("MapLayers/Layers.lua", text + "}\n")
    print("crafting:", sorted(crafts), "| pools:", len(pools), "| no door:", sorted({p[0] for p in places.values()} - doors), "| sides guessed:", guessed)


if __name__ == "__main__":
    main()
