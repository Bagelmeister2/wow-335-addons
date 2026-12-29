"""Writes EventBoard/Events.lua from your AzerothCore source and holiday_starts.txt.

    python tools/events/make_addon_data.py path/to/azerothcore/data/sql/base/db_world

Needs openpyxl.
"""
import importlib.util
import re
import sys
from collections import defaultdict
from datetime import date, datetime
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
if len(sys.argv) != 2:
    sys.exit(__doc__)
spec = importlib.util.spec_from_file_location("quest_data", ROOT / "tools/quests/make_addon_data.py")
shared = importlib.util.module_from_spec(spec)      # its SQL reader and zone finder are used here too
spec.loader.exec_module(shared)
table, lua = shared.table, shared.lua

EPOCH = date(2000, 1, 1)
# A holiday in two parts: days from its date to the main part. The first part, setting up, fills those days.
MAIN_PART = {374: 2, 375: 2, 376: 2, 372: 7}
CROWD = re.compile(r"Commoner|Reveler|Battlemaster$|Emissary|Barrel|\bSpirit$|Frog$|Trainer$")
VENDOR, QUEST_GIVER = 0x80 | 0x100 | 0x200 | 0x400 | 0x800, 0x2
MOST_PEOPLE = 14


def group_of(e):
    name = e["description"]
    if name.startswith("Call to Arms"):
        return 2
    if re.search(r"Fishing (Extravaganza|Derby)", name):
        return 3
    if (e["holiday"] and e["holidayStage"]) or re.search(r"Winter Veil|New Year|Brew of the Month", name):
        return 1
    if re.search(r"^Arena|Season \d", name):
        return 5
    if e["world_event"] == 5 or re.search(r"War Effort|Scourge Invasion|Elemental Invasions|Zalazane|Terokk|Spirit of Competition|BlizzCon", name):
        return 6
    return 4


def minutes(when):
    d = datetime.fromisoformat(when)
    return (d.date() - EPOCH).days * 1440 + d.hour * 60 + d.minute


def main():
    starts = defaultdict(list)
    for line in (HERE / "holiday_starts.txt").read_text().splitlines():
        if line[0] != "#":
            holiday, day = line.split("\t")
            starts[int(holiday)].append((date.fromisoformat(day) - EPOCH).days)
    places = shared.Places()
    creatures = {c["entry"]: c for c in table("creature_template")}
    titles = {q["ID"]: (q["LogTitle"] or "").strip() for q in table("quest_template")}
    spawns, first = {}, {}
    for s in table("creature"):
        spawns[s["guid"]] = s
        first.setdefault(s["id"], s)

    def zone(s):
        return places.find(s["map"], s["position_x"], s["position_y"], s["position_z"])[0] if s else ""

    people = defaultdict(dict)
    for r in table("game_event_creature"):
        s = spawns.get(r["guid"])
        if s and r["eventEntry"] > 0:
            c = creatures[s["id"]]
            if c["npcflag"] & (VENDOR | QUEST_GIVER) and not CROWD.search(c["name"] or "") and not CROWD.search(c["subname"] or ""):
                kind = "v" if c["npcflag"] & VENDOR else "q"
                people[r["eventEntry"]].setdefault((kind, c["name"].strip(), (c["subname"] or "").strip()), []).append(zone(s))
    quests, giver = defaultdict(set), {}
    for r in table("creature_queststarter"):
        giver.setdefault(r["quest"], r["id"])
    for r in table("game_event_creature_quest"):
        quests[r["eventEntry"]].add(r["quest"])
        giver.setdefault(r["quest"], r["id"])
    for r in table("game_event_gameobject_quest"):
        quests[r["eventEntry"]].add(r["quest"])
    for r in table("game_event_seasonal_questrelation"):
        quests[r["eventEntry"]].add(r["questId"])

    out, counts = [], defaultdict(int)
    for e in sorted(table("game_event"), key=lambda e: e["eventEntry"]):
        entry, length, every = e["eventEntry"], e["length"], e["occurence"]
        if e["holiday"] in starts and e["holidayStage"]:
            shift = MAIN_PART.get(e["holiday"], 0)
            if shift and e["holidayStage"] == 1:
                length, shift = shift * 1440, 0
            when = "h;" + str(length) + ";" + ",".join(str(day + shift) for day in starts[e["holiday"]])
        elif e["start_time"] and (e["end_time"] is None or e["end_time"] > "2026") and every < 5184000 and e["world_event"] == 0:
            when = f't;{length};{minutes(e["start_time"])};{every};{minutes(e["end_time"]) if e["end_time"] else ""}'
        else:
            when = "m"
        counts[when[0]] += 1
        who = []
        for (kind, name, title), zones in sorted(people[entry].items()):
            where = zones[0] if len(set(zones)) == 1 else f"{len(set(zones))} zones"
            who.append("`".join([kind, name, title, where]))
        extra = len(who) - MOST_PEOPLE
        who = who[:MOST_PEOPLE] + ([f"m`{extra}"] if extra > 0 else [])
        tasks = sorted(((titles[q], q) for q in quests[entry] if titles.get(q)), key=lambda t: (t[0].lower(), t[1]))
        tasks = ["`".join([str(q), title, zone(first.get(giver.get(q)))]) for title, q in tasks]
        fields = [str(entry), e["description"].strip(), str(group_of(e)), when, "^".join(who), "^".join(tasks)]
        assert not any("~" in f or "|" in f for f in fields), fields
        out.append(lua("~".join(fields).rstrip("~")) + ",")
    text = "\n".join([
        "-- Written by tools/events/make_addon_data.py. Do not edit by hand.", "",
        "-- event ID ~ name ~ group ~ when ~ who comes: v vendor or q quest giver ` name ` title ` place ^ ... ~ quests: ID ` name ` place ^ ...",
        "-- when: h;length;start days  |  t;length;start;every;end  |  m (started by a GM or a script). Minutes and days count from 1 January 2000.",
        "EventBoardEvents = {", *out, "}", ""])
    text.encode("ascii")
    (ROOT / "EventBoard/Events.lua").write_text(text)
    print(len(out), "events:", dict(counts), len(text) // 1024, "KB")


if __name__ == "__main__":
    main()
