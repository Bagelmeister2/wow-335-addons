"""Writes BestInSlot/Original.lua: the gear as it is on a server with the module Individual Progression
(github.com/ZhengPeiRu21/mod-individual-progression), where it differs from Items.lua.

    python tools/bis/export_tables.py path/to/tables -u acore -p
    python tools/bis/original.py path/to/tables path/to/dbc

The first line saves the tables of a world database that has the module. The second reads them, Spell.dbc,
SpellItemEnchantment.dbc and SkillLineAbility.dbc from your client, and Items.lua. Run it again after
make_addon_data.py. Needs openpyxl.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import lua, sheet, spells, table, write
import importlib.util

spec = importlib.util.spec_from_file_location("bis", Path(__file__).with_name("make_addon_data.py"))
bis = importlib.util.module_from_spec(spec)
spec.loader.exec_module(bis)
gear, ROOT = bis.gear, bis.ROOT

FORTY = 4           # the module's level 60 raids are the third difficulty of a map
RAIDS = {533: ("Naxxramas, level 60", 5), 249: ("Onyxia's Lair, level 60", 1)}     # map -> name, raid step at level 60
EVENT, OWN = "Scourge Invasion", 600000      # the creatures that the module adds to the open world have numbers from here on
SCHOOLS = {2: "h", 4: "f", 8: "n", 16: "i", 32: "s", 64: "c"}       # holy, fire, nature, ice, shadow, arcane


def school_stats(spell):
    """Damage of single schools that a spell gives while it is on: {code: amount}."""
    total = defaultdict(int)
    for e in range(3):
        aura, value, misc = spell[95 + e], spell[80 + e] + 1, spell[110 + e]
        if spell[71 + e] == 6 and aura == 13 and misc & 126 != 126:
            for bit, code in SCHOOLS.items():
                if misc & bit:
                    total[code] += value
    return total


def add_schools(text_of):
    """make_addon_data.py knows only spell power for everything. Here damage of one school counts too, under its own letter.
    Attack power for druids in cat and bear form is E, not K: nobody else can use it. Its spells are named "Attack Power - Feral (+0829)"."""
    plain, given = gear.stats, bis.given

    def stats(row, dbc):
        total = defaultdict(int)
        for i in range(1, 6):
            spell = dbc.get(row[f"spellid_{i}"])
            if spell and row[f"spelltrigger_{i}"] == 1:
                for code, value in school_stats(spell).items():
                    total[code] += value
        text, feral = plain(row, dbc), 0
        for i in range(1, 6):
            spell = dbc.get(row[f"spellid_{i}"])
            if spell and row[f"spelltrigger_{i}"] == 1 and "Attack Power - Feral" in text_of(spell[136]):
                feral += sum(spell[80 + e] + 1 for e in range(3) if spell[71 + e] == 6 and spell[95 + e] == 99)
        if feral:
            parts = dict(re.findall(r"([A-Z])(-?[\d.]+)", text))
            parts["K"], parts["E"] = float(parts.get("K", 0)) - feral, feral
            text = "".join(f"{c}{float(v):g}" for c, v in sorted(parts.items()) if float(v))
        return text + "".join(f"{c}{v}" for c, v in sorted(total.items()) if v)

    def buff(spell):
        total = given(spell)
        total.update(school_stats(spell))
        return total

    gear.stats, bis.given = stats, buff


def items_lua():
    """Items.lua by item: slot and line, with the place in words."""
    text = (ROOT / "BestInSlot/Items.lua").read_text(encoding="utf-8")
    head, tail = text.split("shared.places = {")
    unquote = lambda t: t.replace('\\"', '"').replace("\\\\", "\\")
    places = [unquote(p) for p in re.findall(r'^"(.*)",?$', tail, re.M)]
    found, slot = {}, None
    for line in head.splitlines():
        name = re.match(r'\["([\w -]+)"\] = \{', line)
        slot = name[1] if name else slot
        if re.match(r'"\d+~', line):
            row, _, place = unquote(line.rstrip(",")[1:-1]).rpartition("~")
            found[int(row.split("~")[0])] = slot, f"{row}~{places[int(place) - 1]}"
    return found


def loot(db, rows):
    """item -> creatures and chests that have it, as (table, id)."""
    lists, had = defaultdict(list), defaultdict(set)
    for r in table(db, "reference_loot_template"):
        lists[r["Entry"]].append((r["Item"], abs(r["Reference"])))
    owners = {"creature": defaultdict(set), "gameobject": defaultdict(set)}
    for r in table(db, "creature_template"):
        owners["creature"][r["lootid"]].add(r["entry"])
    for r in table(db, "gameobject_template"):
        if r["type"] in (3, 25):
            owners["gameobject"][r["Data1"]].add(r["entry"])

    def inside(entry, seen=()):
        for item, other in lists[entry]:
            if not other:
                yield item
            elif other not in seen:
                yield from inside(other, seen + (entry,))

    flat = {}
    for kind in owners:
        for r in table(db, f"{kind}_loot_template"):
            owner, other = owners[kind].get(r["Entry"]), abs(r["Reference"])
            if owner:
                if other and other not in flat:
                    flat[other] = set(inside(other))
                for item in flat[other] if other else (r["Item"],):
                    had[item] |= {(kind, o) for o in owner}
    return had


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    db, folder = sys.argv[1], Path(sys.argv[2])
    dbc, text_of = spells(folder / "Spell.dbc")
    add_schools(text_of)
    rows = {r["entry"]: r for r in table(db, "item_template")}
    procs = {r["SpellId"]: r for r in table(db, "spell_proc")}
    listed = {r["Item ID"]: dict(r) for r in sheet("WoW-335-Item-List.xlsx", "Items")}
    unused = {r["Item ID"] for r in sheet("WoW-335-Item-List.xlsx", "Test and unused")}
    standard = items_lua()
    enchants, _ = bis.read_dbc(folder / "SpellItemEnchantment.dbc", 38)
    bonuses = {e[0]: bis.packed({c: float(v) for c, v in re.findall(r"([A-Za-z])(-?[\d.]+)", bis.worth_of(e, dbc, procs, {}, text_of)[0])}) for e in enchants}
    base, where, drops = bis.gear_lists()

    # The quests as the module has them. Its own are not in the quest list.
    known = {q["Quest ID"]: dict(q) for q in sheet("WoW-335-Quest-List.xlsx", "Quests")}
    never = {q["Quest ID"] for q in sheet("WoW-335-Quest-List.xlsx", "Test and disabled") if q["Starts With"] != "None listed"}
    off = {r["entry"] for r in table(db, "disables") if r["sourceType"] == 1}
    started = {r["quest"] for name in ("creature_queststarter", "gameobject_queststarter", "game_event_creature_quest", "game_event_gameobject_quest") for r in table(db, name)}
    started |= {r["startquest"] for r in rows.values()}
    rewards, needs = defaultdict(list), {}
    for q in table(db, "quest_template"):
        if q["ID"] in never:
            continue
        info = known.setdefault(q["ID"], {"Repeats": "Once"})
        info["Min Level"], info["Quest Level"] = q["MinLevel"], q["QuestLevel"] if q["QuestLevel"] > 0 else q["MinLevel"]
        needs[q["ID"]] = {q[f"RequiredItemId{n}"] for n in range(1, 7)} - {0}
        if q["ID"] in off:
            del known[q["ID"]]
        elif q["ID"] in started and q["MinLevel"] <= 80:
            for column in [f"RewardItem{n}" for n in range(1, 5)] + [f"RewardChoiceItemID{n}" for n in range(1, 7)]:
                rewards[q[column]].append((q["ID"], q["LogTitle"]))

    # Who has it: the level 60 raids, creatures of the module elsewhere, vendors.
    raid = {}
    for kind in ("creature", "gameobject"):
        for r in table(db, kind):
            if r["map"] in RAIDS and r["spawnMask"] == FORTY:
                raid[kind, r.get("id") or r["id1"]] = r["map"]
    names = {("creature", r["entry"]): r["name"] for r in table(db, "creature_template")}
    names.update({("gameobject", r["entry"]): r["name"] for r in table(db, "gameobject_template")})
    had, sold = loot(db, rows), defaultdict(list)
    for r in table(db, "npc_vendor"):
        sold[abs(r["item"])].append((r["entry"], r["ExtendedCost"]))
    # Things that only those raids have, and what is made of them.
    only_raid = {item: max(RAIDS[raid[o]][1] for o in owners) for item, owners in had.items() if all(o in raid for o in owners)}
    made = defaultdict(set)
    for spell in dbc.values():
        for e in range(3):
            if spell[71 + e] == 24:
                made[spell[107 + e]] |= {only_raid[item] for item in spell[52:60] if item in only_raid}

    before = {q["ID"]: q["PrevQuestID"] or 0 for q in table(db, "quest_template_addon")}

    def raid_step(quest):
        """The raid that has what a quest, or a quest before it, asks for."""
        step, seen = 0, set()
        while quest > 0 and quest not in seen:
            seen.add(quest)
            step = max([step] + [only_raid.get(i, 0) for i in needs.get(quest, ())])
            quest = before.get(quest, 0)
        return step

    fixed, extra = {}, {}
    for item, r in rows.items():
        slot, info = gear.SLOTS.get(r["InventoryType"]), listed.get(item)
        if not slot or r["class"] not in (2, 4) or item in unused or gear.JUNK.search(r["name"]) or r["Quality"] < 2 or r["RandomProperty"] or r["RandomSuffix"] or r["ScalingStatDistribution"]:
            continue
        lost, owners = not info or info["Main Source"] == "Not found", had.get(item, set())
        place = source = None
        if owners and all(o in raid for o in owners):
            forty = sorted(owners, key=lambda o: names[o])
            name, step = RAIDS[raid[forty[0]]]
            place = (names[forty[0]] if len({names[o] for o in forty}) == 1 else "Several enemies") + f" ({name})"
            source, fixed[item] = "2", ("R", 1, step, 0)
        elif r["requiredhonorrank"] and item in sold:
            place, source = f"PvP rank {r['requiredhonorrank'] - 4}, sold by {names['creature', sold[item][0][0]]}", "8"
            fixed[item] = "P", bis.release(r)[0], 0, 0
        elif rewards[item] and (lost or info["Main Source"] in ("Quest reward", "Given for a quest")):
            steps = [raid_step(q) for q, _ in rewards[item]]
            if lost:
                place, source = "Quest: " + rewards[item][0][1], "6"
            if min(steps) > 0:
                fixed[item] = "Q", 1, min(steps), 0
        elif lost and owners and all(id_ >= OWN for _, id_ in owners):
            place, source = f"{min(names[o] for o in owners)} ({EVENT})", "1"
            fixed[item] = "D", 1, 0, 0
        elif made.get(item) and info and str(info["Main Source"]).startswith("Crafted"):
            fixed[item] = "C", 1, max(made[item]), 0
        if source:
            main_source = {"1": "Dungeon or raid drop", "2": "Dungeon or raid drop", "6": "Quest reward", "8": "Vendor"}[source]
            listed[item] = {"Item ID": item, "Main Source": main_source, "Where to Get It": place}
            extra[item] = slot, source, place

    # The same list as the standard one is made of, with the module's numbers.
    lists = defaultdict(list)
    seen = set()

    def add(item, slot, source, place):
        r = rows.get(item)
        values = gear.stats(r, dbc) if r else ""
        if not re.search(r"[^JG\d.]", values) and "G" not in values:       # nothing but armor
            return
        seen.add(item)
        where.append(place)
        lists[slot].append((item, r["name"], r["Quality"], (gear.WEAPONS if r["class"] == 2 else gear.ARMOR).get(r["subclass"], "Other"), r["ItemLevel"], r["RequiredLevel"] or "",
                            r["AllowableClass"] if r["AllowableClass"] > 0 and r["AllowableClass"] & 1535 != 1535 else "", gear.side(r) or "", values, source, len(where)))

    for slot, lines in base.items():
        for line in lines:
            item = int(line[0])
            add(item, *(extra[item] if item in extra else (slot, line[9], where[int(line[10]) - 1])))
    for item, (slot, source, place) in extra.items():
        if item not in seen:
            add(item, slot, source, place)
    out, _, _ = bis.collect(db, rows, listed, lists, where, drops, bonuses, dbc, text_of, procs, known, fixed)

    changed, have = defaultdict(list), set()
    for slot, lines in out.items():
        for line in lines:
            item = int(line.split("~")[0])
            have.add(item)
            if standard.get(item) != (slot, line):
                changed[slot].append(line)
    gone = sorted(set(standard) - have)
    # Items by which the addon can tell the two apart: one main stat that is clearly different.
    tests = []
    for lines in changed.values():
        for line in lines:
            part = line.split("~")
            if int(part[0]) in standard and int(part[2]) >= 3 and int(part[5] or 0) <= 60 and part[9] == "":
                old, new = (dict(re.findall(r"([SAIPT])(\d+)", t)) for t in (standard[int(part[0])][1].split("~")[8], part[8]))
                for code in "SAIPT":
                    if code in old and code in new and abs(int(old[code]) - int(new[code])) >= 3:
                        tests.append((-abs(int(old[code]) - int(new[code])), int(part[0]), code, old[code], new[code]))
    tests = sorted(tests)[:3]
    places = {}
    text = ("-- Written by tools/bis/original.py. Do not edit by hand.\n"
            "-- The gear that is different on a server with the module Individual Progression, which gives items of level 60 and 70 the\n"
            "-- stats, sources and quests they had before Wrath of the Lich King. Lines as in Items.lua, with places of their own.\n"
            "-- Damage of one school: h holy, f fire, n nature, i frost, s shadow, c arcane. P in the sources: needs a PvP rank.\n"
            "local _, shared = ...\nshared.original = {\n"
            "-- to tell which stats a server uses: item, stat, standard and original amount\n"
            f"tests = {{ {', '.join('{ %d, %s, %s, %s }' % (i, lua(c), o, n) for _, i, c, o, n in tests)} }},\n"
            f"-- cannot be had\ngone = {{ {', '.join(map(str, gone))} }},\nitems = {{\n")
    write("BestInSlot/Original.lua", text + bis.blocks(changed, places) + "},\nplaces = {\n" + ",\n".join(map(lua, places)) + "\n} }\n")
    new = [l for lines in changed.values() for l in lines if int(l.split("~")[0]) not in standard]
    print(sum(map(len, changed.values())), "lines,", len(new), "of them new,", len(gone), "gone;", tests)


if __name__ == "__main__":
    main()
