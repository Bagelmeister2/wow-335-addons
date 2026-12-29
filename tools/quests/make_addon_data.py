"""Writes QuestFinder/Quests.lua from your AzerothCore source and the quest list.

    python tools/quests/make_addon_data.py path/to/azerothcore/data/sql/base/db_world

Needs openpyxl. Quest text is not copied, only names, numbers and places.
"""
import math
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[2]
DB = Path(sys.argv[1] if len(sys.argv) == 2 else ".")
CONTINENTS = {0, 1, 530, 571}
ALLIANCE, HORDE = 1101, 690
REGIONS = {
    2: "Alterac Mountains|Arathi Highlands|Badlands|Blasted Lands|Burning Steppes|Deadwind Pass|Dun Morogh|Duskwood|Eastern Plaguelands|"
       "Elwynn Forest|Eversong Woods|Ghostlands|Hillsbrad Foothills|Isle of Quel'Danas|Loch Modan|Redridge Mountains|Searing Gorge|"
       "Silverpine Forest|Stranglethorn Vale|Swamp of Sorrows|The Hinterlands|Tirisfal Glades|Western Plaguelands|Westfall|Wetlands",
    3: "Ashenvale|Azshara|Azuremyst Isle|Bloodmyst Isle|Darkshore|Desolace|Durotar|Dustwallow Marsh|Felwood|Feralas|Moonglade|Mulgore|"
       "Silithus|Stonetalon Mountains|Tanaris|Teldrassil|The Barrens|Thousand Needles|Un'Goro Crater|Winterspring",
    4: "Blade's Edge Mountains|Hellfire Peninsula|Nagrand|Netherstorm|Shadowmoon Valley|Terokkar Forest|Zangarmarsh",
    5: "Borean Tundra|Crystalsong Forest|Dragonblight|Grizzly Hills|Howling Fjord|Icecrown|Sholazar Basin|The Storm Peaks|Wintergrasp|Zul'Drak",
}
REGION = {zone: region for region, zones in REGIONS.items() for zone in zones.split("|")}
# Capital cities: map, then the box and height they fill.
CITIES = {
    "Orgrimmar": (1, 1350, 2250, -4850, -4100, -99, 999), "Thunder Bluff": (1, -1520, -850, -150, 380, 80, 999),
    "Darnassus": (1, 9620, 10200, 2050, 2680, 1280, 1450), "Undercity": (0, 1390, 1860, 40, 480, -200, 20),
    "Ironforge": (0, -5070, -4570, -1350, -780, 470, 560), "Stormwind City": (0, -9180, -8280, 240, 1300, 60, 200),
    "Silvermoon City": (530, 9330, 10130, -7600, -6990, -99, 999), "The Exodar": (530, -4350, -3600, -11950, -11230, -400, 60),
    "Shattrath City": (530, -2290, -1390, 4850, 5750, -99, 999), "Dalaran": (571, 5350, 6250, 170, 1070, 480, 999),
}
RENAME = {"Azuremyst": "Azuremyst Isle", "Bloodmyst": "Bloodmyst Isle", "Shadowmoon": "Shadowmoon Valley", "Icecrown Glacier": "Icecrown",
          "Storm Peaks": "The Storm Peaks", "Blade's Edge": "Blade's Edge Mountains", "Stormwind": "Elwynn Forest", "Stormwind City": "Elwynn Forest",
          "Alterac Valley": "Alterac Mountains", "Arathi Basin": "Arathi Highlands", "Black Temple": "Shadowmoon Valley", "Undercity": "Tirisfal Glades",
          "Sunken Temple": "Swamp of Sorrows", "The Great Sea": "Stranglethorn Vale", "Dalaran": "Crystalsong Forest", "Warsong Gulch": "Ashenvale",
          "AAA": "Stranglethorn Vale", "Eastern Plaguelands: Acherus": "Eastern Plaguelands"}
# Zone maps whose number is not clear from the landmarks, mostly because a capital is inside the zone.
MAPS = {(0, 30): "Elwynn Forest", (0, 21): "Silverpine Forest", (0, 27): "Dun Morogh", (0, 382): "Undercity", (1, 4): "Durotar", (1, 41): "Teldrassil",
        (1, 182): "Felwood", (1, 362): "Thunder Bluff", (530, 464): "Azuremyst Isle", (571, 504): "Dalaran"}
OTHER_MAPS = {609: "Ebon Hold", 30: "Alterac Valley", 489: "Warsong Gulch", 529: "Arathi Basin", 566: "Eye of the Storm", 607: "Strand of the Ancients",
              628: "Isle of Conquest", 369: "Deeprun Tram"}
HOLLOW = re.compile(r"(?i)\bdnd\b|bunny|credit|trigger|\[ph\]|dummy|\btest\b|invisible|marker")
SKILLS = {129: "First Aid", 164: "Blacksmithing", 165: "Leatherworking", 171: "Alchemy", 182: "Herbalism", 185: "Cooking", 186: "Mining",
          197: "Tailoring", 202: "Engineering", 333: "Enchanting", 356: "Fishing", 393: "Skinning", 755: "Jewelcrafting", 773: "Inscription", 762: "Riding"}
VALUE = re.compile(r"'((?:[^'\\]|\\.|'')*)'|([^,()']+)")
SPAWNS, AREAS = 6, 4        # the most places kept for one quest giver, and for one objective


def table(name):
    """Rows of an AzerothCore SQL file as dictionaries."""
    columns, found = None, []
    with open(DB / f"{name}.sql", encoding="utf-8") as lines:
        for line in lines:
            if columns is None:
                column = re.match(r"  `(\w+)`", line)
                if column:
                    found.append(column[1])
                if line.startswith(") ENGINE"):
                    columns = found
            elif line.startswith("("):
                values = []
                for text, plain in VALUE.findall(line.rstrip().rstrip(",;")[1:-1]):
                    if not plain:
                        values.append(re.sub(r"\\(.)", r"\1", text).replace("''", "'"))
                    else:
                        values.append(None if plain == "NULL" else float(plain) if "." in plain or "e" in plain.lower() else int(plain))
                yield dict(zip(columns, values))


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"') + '"'


class Places:
    """Names the zone and nearest landmark of a position."""

    def __init__(self):
        self.graves = defaultdict(list)
        for g in table("game_graveyard"):
            name = str(list(g.values())[-1] or "")
            name = re.sub(r"\s*\((A|H|Alliance|Horde)\)", "", name)
            name = re.sub(r"\b(GY|Graveyard|Corpse Location)\b.*$", "", name)
            name = re.sub(r" - (Horde|Alliance|Exit|Entrance).*$", "", name).strip(" ,-")
            name = re.sub(r"\W*Corpse Catcher.*$", "", name).replace(" - ", ", ")
            values = list(g.values())
            if values[1] in CONTINENTS and name:
                self.graves[values[1]].append((values[2], values[3], name))
        access = load_workbook(ROOT / "docs/AzerothCore-Voted-Lists.xlsx", read_only=True)["Dungeon access"].iter_rows(min_row=2, values_only=True)
        self.maps = {**{r[7]: r[0] for r in access}, **OTHER_MAPS}
        self.zones, self.spots = {}, {}

    def find(self, area, x, y, z=None):
        if area not in CONTINENTS:
            return self.maps.get(area, "Other places"), ""
        for city, (m, x1, x2, y1, y2, z1, z2) in CITIES.items():
            # Objective areas have no height, so cities above or below a zone are left out for them.
            if m == area and x1 <= x <= x2 and y1 <= y <= y2 and (z1 <= z <= z2 if z is not None else city not in ("Undercity", "Dalaran", "Thunder Bluff")):
                return city, ""
        name = min(self.graves[area], key=lambda g: math.hypot(g[0] - x, g[1] - y))[2]
        zone, _, spot = name.partition(", ")
        return RENAME.get(zone, zone), spot

    def pack(self, area, x, y, z=None, known=None):
        zone, spot = self.find(area, x, y, z)
        if known and known != zone:     # the nearest landmark is across the border
            zone, spot = known, ""
        self.zones.setdefault(zone, len(self.zones) + 1)
        text = [str(self.zones[zone]), str(self.spots.setdefault(spot, len(self.spots) + 1)) if spot else "", str(area), f"{x:.0f}", f"{y:.0f}"]
        return ",".join(text + ([f"{z:.0f}"] if z is not None else []))


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    lines = load_workbook(ROOT / "docs/WoW-335-Quest-List.xlsx", read_only=True, data_only=True)["Quests"].iter_rows(values_only=True)
    head = next(lines)
    listed = {r["Quest ID"]: r for r in (dict(zip(head, line)) for line in lines)}
    quests = {q["ID"]: q for q in table("quest_template") if q["ID"] in listed}
    extra = {q["ID"]: q for q in table("quest_template_addon")}
    creatures = {c["entry"]: c for c in table("creature_template")}
    objects = {g["entry"]: g["name"] for g in table("gameobject_template")}
    items = {i["entry"]: i for i in table("item_template")}
    places = Places()

    starts, ends, event_of = defaultdict(list), defaultdict(list), {}
    for kind, name in (("n", "creature"), ("o", "gameobject")):
        for end, target in (("starter", starts), ("ender", ends)):
            for r in table(f"{name}_quest{end}"):
                target[r["quest"]].append((kind, r["id"]))
    events = {e["eventEntry"]: e["description"] for e in table("game_event")}
    for kind, name in (("n", "creature"), ("o", "gameobject")):
        for r in table(f"game_event_{name}_quest"):
            event_of[r["quest"]] = events.get(r["eventEntry"])
            if (kind, r["id"]) not in starts[r["quest"]]:
                starts[r["quest"]].append((kind, r["id"]))
    for r in table("game_event_seasonal_questrelation"):
        event_of[r["questId"]] = events.get(r["eventEntry"])
    for i in items.values():
        if i["startquest"] in quests:
            starts[i["startquest"]].append(("i", i["entry"]))

    # Which side a quest giver is on is not in the database. The race limits of the quests they give show it.
    votes = defaultdict(Counter)
    for links in (starts, ends):
        for quest, givers in links.items():
            races = quests[quest]["AllowableRaces"] if quest in quests else 0
            side = "A" if races and not races & HORDE else "H" if races and not races & ALLIANCE else None
            for kind, entry in givers:
                if side and kind == "n" and entry in creatures:
                    votes[creatures[entry]["faction"]][side] += 1
    side_of = {}
    for faction, count in votes.items():
        side, most = count.most_common(1)[0]
        if most >= 3 and most >= 0.95 * sum(count.values()):
            side_of[faction] = side

    wanted = {giver for links in (starts, ends) for quest in links if quest in quests for giver in links[quest]}
    spawns, still = defaultdict(list), {}
    visits = defaultdict(set)       # giver -> the events its spawns belong to, or None for always there
    for kind, name in (("n", "creature"), ("o", "gameobject")):
        during = {e["guid"]: e["eventEntry"] for e in table(f"game_event_{name}") if e["eventEntry"] > 0}
        for s in table(name):
            if (kind, s["id"]) in wanted:
                visits[kind, s["id"]].add(during.get(s["guid"]))
                spawns[kind, s["id"]].append((s["map"], s["position_x"], s["position_y"], s["position_z"]))
                still[kind, s["id"]] = kind == "o" or s["MovementType"] == 0
    number, givers = {}, []
    for kind, entry in sorted(wanted):
        name = {"n": lambda: creatures[entry]["name"] if entry in creatures else None, "o": lambda: objects.get(entry),
                "i": lambda: items[entry]["name"]}[kind]()
        if name:
            at = spawns[kind, entry]
            number[kind, entry] = len(givers) + 1
            # f: one spawn that never moves, so it can be used to work out a map's edges
            fixed = "f" if kind == "n" and len(at) == 1 and still[kind, entry] and at[0][0] in CONTINENTS else ""
            givers.append("~".join([kind, str(entry), name.strip(), fixed, ";".join(places.pack(*p) for p in at[:SPAWNS])]))

    for quest, links in starts.items():     # a quest whose givers only appear during an event
        found = {e for g in links for e in visits.get(g, {None})}
        if quest not in event_of and found and None not in found:
            event_of[quest] = events[min(found)]

    corners, areas = defaultdict(list), defaultdict(lambda: defaultdict(list))
    for p in table("quest_poi_points"):
        corners[p["QuestID"], p["Idx1"]].append((p["X"], p["Y"]))
    shapes, zone_votes = [], defaultdict(Counter)
    for p in table("quest_poi"):
        shape = corners.get((p["QuestID"], p["id"]))
        if shape:
            x, y = sum(x for x, _ in shape) / len(shape), sum(y for _, y in shape) / len(shape)
            shapes.append((p, x, y))
            zone_votes[p["MapID"], p["WorldMapAreaId"]][places.find(p["MapID"], x, y)[0]] += 1
    # Every area says which zone map it is on, by number. The zone most of a map's areas are nearest to is its name.
    map_zone = {(m, n): zone for (m, n), zone in MAPS.items()}
    for key, count in zone_votes.items():
        zone, most = count.most_common(1)[0]
        if key not in map_zone and key[0] in CONTINENTS and key[1] and most >= 5 and most >= 0.6 * sum(count.values()):
            map_zone[key] = zone
    for p, x, y in shapes:
        if p["QuestID"] in quests:
            spot = places.pack(p["MapID"], x, y, known=map_zone.get((p["MapID"], p["WorldMapAreaId"])))
            if spot not in areas[p["QuestID"]][p["ObjectiveIndex"]]:
                areas[p["QuestID"]][p["ObjectiveIndex"]].append(spot)

    before = defaultdict(list)
    for quest, a in extra.items():
        if a["PrevQuestID"] and a["PrevQuestID"] not in before[quest]:
            before[quest].append(a["PrevQuestID"])
        if a["NextQuestID"] and quest not in before[a["NextQuestID"]]:
            before[a["NextQuestID"]].append(quest)

    out, unplaced = [], 0
    for quest, q in sorted(quests.items()):
        a, row, goals = extra.get(quest, {}), listed[quest], []
        for k in range(4):
            target, count = q[f"RequiredNpcOrGo{k + 1}"], q[f"RequiredNpcOrGoCount{k + 1}"]
            if target:
                name = creatures[target]["name"] if target in creatures else objects.get(-target)
                goals.append(((f"{count} x {name.strip()}" if count > 1 else name.strip()) if name and not HOLLOW.search(name) else f"Objective {k + 1}", k))
        for k in range(6):
            item, count = q[f"RequiredItemId{k + 1}"], q[f"RequiredItemCount{k + 1}"]
            if item in items:
                goals.append((f"Collect {count} x {items[item]['name'].strip()}", 4 + k))
        if q.get("RequiredPlayerKills"):
            goals.append((f"Defeat {q['RequiredPlayerKills']} players", None))
        known = {k for _, k in goals}
        spare = [s for k, found in areas[quest].items() if k >= 0 and k not in known for s in found]
        if spare:
            goals.append(("Objective area", spare))
        packed = "^".join("`".join([text, *(k if isinstance(k, list) else areas[quest].get(k, []))[:AREAS]]) for text, k in goals)
        races = q["AllowableRaces"] or 0
        if not races:
            sides = {side_of.get(creatures[e]["faction"]) if k == "n" and e in creatures else None for k, e in starts[quest]}
            races = {"A": ALLIANCE, "H": HORDE}.get(sides.pop(), 0) if len(sides) == 1 else 0
        link = lambda links: ",".join(str(number[g]) for g in links[quest] if g in number)
        needs = [SKILLS.get(a.get("RequiredSkillID"), "a class skill") + (f" {a['RequiredSkillPoints']}" if a.get("RequiredSkillPoints") else "")] if a.get("RequiredSkillID") else []
        if a.get("RequiredMinRepFaction"):
            needs.append("reputation")
        fields = [row["Quest Name"], q["QuestLevel"], q["MinLevel"], races or "", a.get("AllowableClasses") or "",
                  row["Type"] if row["Type"] != "Normal" else "", row["Repeats"] if row["Repeats"] != "Once" else "",
                  ",".join(map(str, before[quest])), a.get("ExclusiveGroup") or "", link(starts), link(ends), packed, " and ".join(needs), event_of.get(quest) or ""]
        fields = [str(f) for f in fields]
        assert not any("~" in f or "|" in f or "\n" in f for f in fields), fields
        while fields[-1] == "":
            fields.pop()
        unplaced += not any(spawns[g] for g in starts[quest])
        out.append(f'[{quest}]={lua("~".join(fields))},')

    region = lambda z: 1 if z in CITIES else REGION.get(z, 6)
    text = "\n".join([
        "-- Written by tools/quests/make_addon_data.py. Do not edit by hand.", "",
        "-- { zone, 1 city 2 Eastern Kingdoms 3 Kalimdor 4 Outland 5 Northrend 6 dungeon or other }", "QuestFinderZones = {",
        *(f"{{ {lua(z)}, {region(z)} }}," for z in places.zones), "}", "", "QuestFinderSpots = {", *(f"{lua(s)}," for s in places.spots), "}", "",
        "-- quest givers: n NPC, o object, i item ~ ID ~ name ~ f if it never moves ~ zone, landmark, map, x, y, z; ...",
        "QuestFinderGivers = {", *(f"{lua(g)}," for g in givers), "}", "",
        "-- name ~ level ~ lowest level ~ races ~ classes ~ type ~ repeats ~ quests before it ~ choice group ~ starts ~ ends",
        "-- ~ objectives: text ` place ` place ^ text ... ~ also needs ~ event", "QuestFinderQuests = {", *out, "}", ""])
    text.encode("ascii")
    (ROOT / "QuestFinder/Quests.lua").write_text(text)
    print(len(quests), "quests,", len(givers), "givers,", len(places.zones), "zones,", len(text) // 1024, "KB; no known start:", unplaced)
    print("sides worked out for", len(side_of), "factions; other zones:", [z for z in places.zones if region(z) == 6])


if __name__ == "__main__":
    main()
