"""Writes DungeonGuide/Journal.lua: what every boss casts, when, and how much health it has.

    python tools/dungeons/make_journal.py AZEROTHCORE_SOURCE DBC_FOLDER

Run make_addon_data.py first. Timers come from the C++ scripts and smart_scripts, text and numbers from Spell.dbc.
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from boss_scripts import SMART_IGNORED, Scripts, cast, smart
from common import ROOT, lua, spells, table, write
from spell_text import Spells, dbc, seconds

# Fights that have no creature of the same name.
GROUPS = {
    "The Four Horsemen": [16064, 16065, 30549, 16063], "Vazruden and Nazan": [17537, 17536], "Gatewatcher Gyro-Kill and Iron-Hand": [19218, 19710],
    "Jarien and Sothos": [16101, 16102], "The Seven": [9034, 9035, 9036, 9037, 9038, 9039, 9040], "Theldren and his team": [16059],
    "Tribunal of Ages": [27983, 27984, 27985], "Balnazzar": [10813], "Svala Sorrowgrave": [26668],
    "Grand Champions": [34705, 34702, 34701, 34657, 34703, 35572, 35569, 35571, 35570, 35617],
    "Faction Champions": [34460, 34461, 34463, 34465, 34466, 34467, 34468, 34469, 34470, 34471, 34472, 34473, 34474, 34475],
    "Escape from Arthas": [36954],
}
JUNK = re.compile(r"visual|dummy|trigger|emote|timer\b|marker|clearall|dual wield|deactivat|\btest|^zz|hit chance|cosmetic|credit|controller|periodic check|^death$|"
                  r"invisib|(?<!frost )beam channel|despawn|spawn effect|\bspawn$|transform \d|ride vehicle|plague cloud$|taunt immun|hover|submerge$|feign|"
                  r"^(self )?root|^teleport|birth|sleep visual|reset|^kill |hardcoded|script effect|instant possess|\bcam\b|camera|unused|dnd|serverside|\bintro\b|"
                  r"\bsit\b|stand state|^clear|^cancel|^remove|summon .*(trigger|target|visual)|strip aura|no attack|pacify|\(copy|link(ed)? credit|damage immunity|^immun", re.I)
WHO = {"tank": "the tank", "random": "a random player", "far": "the player farthest away", "near": "the nearest player"}
WHEN = {"pull": "at the start", "kill": "when it kills someone", "interrupt": "when someone casts", "heal": "when an ally is hurt", "behind": "at someone behind it", "always": "all the time"}
TYPES = {1: "Beast", 2: "Dragonkin", 3: "Demon", 4: "Elemental", 5: "Giant", 6: "Undead", 7: "Humanoid", 8: "Critter", 9: "Mechanical"}


def span(t):
    low, high = (round(x / 500) * 500 for x in t)
    if high < 1000: return "1 sec"
    if low == high: return seconds(high)
    if low < 1000: return f"up to {seconds(high)}"
    if high % 60000 == 0 and low % 60000 == 0: return f"{low // 60000}-{seconds(high)}"
    return f"{low / 1000:g}-{high / 1000:g} sec"


def moment(c):
    """When it is cast, in words."""
    if c["health"]:
        points = sorted({p for p in c["health"] if p < 100}, reverse=True)
        said = f"at {', '.join(map(str, points[:-1]))}{' and ' if len(points) > 1 else ''}{points[-1]}% health" if points else ""
        if points and c["every"] and c["every"][1] >= 1500: said = f"below {points[0]}% health, every {span(c['every'])}"
        if said: return said
    first, every = c["first"], c["every"]
    if every and every[1] > 3600000: every = None
    if first and first[1] < 1500 and not (every and every[1] < 1500): first, soon = None, True
    else: soon = False
    if first and every:
        return f"every {span(every)}" if span(first) == span(every) else f"first after {span(first)}, then every {span(every)}"
    if every: return ("at the start, then " if soon else "") + f"every {span(every)}"
    if first: return f"after {span(first)}"
    if soon: return "at the start"
    return WHEN.get(c["when"], "")


def main():
    source, folder = Path(sys.argv[1]), Path(sys.argv[2])
    world = source / "data/sql/base/db_world"
    creatures = {c["entry"]: c for c in table(world, "creature_template")}
    rows, text = spells(folder / "Spell.dbc")
    book = Spells(folder, rows, text, {i: c["name"] for i, c in creatures.items()})
    scripts = Scripts(source / "src/server/scripts")
    versions = {}
    for r in dbc(folder / "SpellDifficulty.dbc").values():
        for i in r[1:]:
            if i: versions.setdefault(i, r[1:])
    lines = defaultdict(list)
    for r in table(world, "smart_scripts"):
        lines[r["entryorguid"], r["source_type"]].append(r)
    own = defaultdict(list)
    for r in table(world, "creature_template_spell"):
        own[r["CreatureID"]].append(r["Spell"])
    stats = {(r["level"], r["class"]): r for r in table(world, "creature_classlevelstats")}
    steady = {r["ID"] for r in table(world, "creature_immunities") if (r["MechanicsMask"] or 0) & 1 << 25}
    by_name, by_script = defaultdict(list), defaultdict(list)
    lesser = {c[f"difficulty_entry_{n}"] for c in creatures.values() for n in (1, 2, 3)}
    for i, c in creatures.items():
        if i in lesser: continue
        by_name[c["name"].lower()].append(i)
        if c["ScriptName"]: by_script[c["ScriptName"]].append(i)
    script_file = {}
    for name in by_script:
        place = scripts.classes.get(name) or (scripts.structs.get(name) or [None])[0]
        if place: script_file[name] = place[0]
    in_file = defaultdict(list)
    for name, file in script_file.items():
        in_file[file.path].append(name)

    def casts(i):
        c = creatures[i]
        found = scripts.casts(c["ScriptName"]) if c["ScriptName"] else None
        if found is None or not found and not c["ScriptName"]: found = smart(lines, i)
        return found or [cast([s]) for s in own[i] if s]

    def health(i, modes):
        c, said = creatures[i], []
        for n in range(modes):
            other = c[f"difficulty_entry_{n}"] if n else i
            e = creatures.get(other) or c
            base = stats.get((e["maxlevel"], e["unit_class"]))
            said.append(str(round(base[f"basehp{max(e['exp'], 0)}"] * e["HealthModifier"])) if base else "0")
        return ",".join(said if len(set(said)) > 1 else said[:1])

    used, dropped = {}, Counter()

    def abilities(i, modes):
        """name -> its best row"""
        found = {}
        for order, c in enumerate(casts(i)):
            first = c["spells"][0]
            if first not in rows: continue
            name = book.name(first)
            says = book.describe(first)
            timed = c["every"] or c["first"] or c["health"]
            if not name or JUNK.search(name) or "NPC" in says or re.search(r"[a-z]\dn?$|^[a-z]", name): dropped[name] += 1; continue
            if not says and not timed: dropped[name] += 1; continue
            if c["when"] == "always" and not says: continue
            ids = list(c["spells"])
            if len(ids) == 1 and modes > 1:
                all_ = versions.get(first)
                if all_: ids = [x if x and x in rows else first for x in all_[:modes]]
            elif len(ids) == 2 and modes == 4: ids = [ids[0], ids[1], ids[0], ids[1]]
            ids = ids[:modes] or [first]
            if len(set(ids)) == 1: ids = ids[:1]
            row = dict(ids=ids, when=moment(c), who=WHO.get(c["who"], ""), only={True: "H", False: "N", None: ""}[c["heroic"]] if modes > 1 else "", order=order, c=c, says=says)
            old = found.get(name)
            if not old: found[name] = row; continue
            worth = lambda r: (bool(r["c"]["every"]) * 2 + bool(r["c"]["first"]) + bool(r["c"]["health"]) + bool(r["when"]) * 0.5)
            best = row if worth(row) > worth(old) else old
            other = old if best is row else row
            if len(other["says"]) > len(best["says"]) and not best["says"]: best["ids"], best["says"] = other["ids"], other["says"]
            if best["only"] != other["only"]: best["only"] = ""
            best["who"] = best["who"] or other["who"]
            best["order"] = min(old["order"], row["order"])
            found[name] = best
        for name, r in found.items():
            for x in r["ids"]:
                if x not in used:
                    flags = book.flags(x)
                    if creatures[i]["CreatureImmunitiesId"] in steady: pass
                    used[x] = f"{flags}~{book.extra(x)}~{book.describe(x)}"
        late = lambda n: n in ("Berserk", "Enrage") or n.startswith("Enrage")
        return sorted(found.items(), key=lambda e: (late(e[0]), not (e[1]["c"]["every"] or e[1]["c"]["first"] or e[1]["c"]["health"]), e[1]["order"]))

    guide = (ROOT / "DungeonGuide/Guide.lua").read_text(encoding="utf-8")
    out, counts, empty = [], Counter(), []
    for place, era, raid, bosses in re.findall(r'\n\{ "([^"]+)", (\d), (\w+), "[^"]*", \[\[.*?\]\], \{\n(.*?)\}, \[\[', guide, re.S):
        names = [n.replace('\\"', '"') for n in re.findall(r'^\{ "((?:[^"\\]|\\.)+)"', bosses, re.M)]
        modes = (4 if era == "3" else 1) if raid == "true" else 1 if era == "1" else 2
        main_of, listed = {}, set()
        for name in names:
            options = GROUPS.get(name) or by_name.get(name.lower(), [])
            if options and name not in GROUPS:
                options = [max(options, key=lambda i: (bool(creatures[i]["ScriptName"]), (i, 0) in lines, creatures[i]["lootid"] > 0, creatures[i]["HealthModifier"]))]
            main_of[name] = [i for i in options if i in creatures]
            listed |= set(main_of[name])
        for name in names:
            chosen = main_of[name]
            if not chosen: empty.append((place, name)); continue
            helpers = []
            for i in chosen:
                script = creatures[i]["ScriptName"]
                if script in script_file:
                    for other in in_file[script_file[script].path]:
                        for x in by_script[other][:2]:
                            if x not in listed and x not in helpers: helpers.append(x)
                for group in [(i, 0)] + [(r["action_param1"], 9) for r in lines.get((i, 0), []) if r["action_type"] == 80]:
                    for r in lines.get(group, []):
                        x = r["action_param1"]
                        if r["action_type"] == 12 and x in creatures and x not in listed and x not in helpers: helpers.append(x)
            blocks, seen = [], set()
            for i, adds in [(i, False) for i in chosen] + [(i, True) for i in helpers]:
                known = abilities(i, modes)
                if adds and (not known or creatures[i]["name"] in seen or len(seen) > 9 or JUNK.search(creatures[i]["name"])): continue
                seen.add(creatures[i]["name"])
                c = creatures[i]
                level = "??" if c["rank"] == 3 else c["minlevel"] if c["minlevel"] == c["maxlevel"] else f"{c['minlevel']}-{c['maxlevel']}"
                block = [f"{'+' if adds else '='}{i}~{c['name']}~{level}~{TYPES.get(c['type'], '')}~{health(i, modes)}"]
                for ability, r in known:
                    counts["spells"] += 1
                    counts["timed"] += bool(r["c"]["every"] or r["c"]["first"] or r["c"]["health"])
                    block.append(f"{','.join(map(str, r['ids']))}~{r['when']}~{r['who']}~{r['only']}")
                blocks.append("\n".join(block))
            counts["bosses"] += 1
            if len(blocks[0].split("\n")) == 1 and len(blocks) == 1: empty.append((place, name, "no spells"))
            out.append(f"[{lua(place + '~' + name)}]=[[\n" + "\n".join(blocks) + "\n]],\n")
    result = ("-- Written by tools/dungeons/make_journal.py. Do not edit by hand.\nlocal _, shared = ...\n"
              "-- spell ID = flags~cast time~what it does. I can be interrupted, M magic, C curse, P poison, D disease, E enrage, B bleed\nshared.spells = {\n"
              + "".join(f"[{i}]={lua(t)},\n" for i, t in sorted(used.items()))
              + "}\n-- place~boss = creatures: \"=\" boss or \"+\" add, ID~name~level~type~health for each difficulty\n"
                "-- and below each its spells: IDs for each difficulty~when~at whom~H heroic only, N normal only\nshared.journal = {\n" + "".join(out) + "}\n")
    write("DungeonGuide/Journal.lua", result)
    print(dict(counts), len(used), "spell texts,", sum(1 for t in used.values() if not t.split("~", 2)[2]), "without text")
    print("nothing for", empty)
    return dropped


if __name__ == "__main__":
    lost = main()
    if "-v" in sys.argv: print(lost.most_common(400))
