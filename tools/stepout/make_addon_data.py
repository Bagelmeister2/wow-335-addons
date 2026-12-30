"""Writes StepOut/Ground.lua: the damage of everything that lies on the ground or goes on around a creature.

    python tools/stepout/make_addon_data.py AZEROTHCORE_SOURCE DBC_FOLDER

Three kinds count: areas that a spell leaves on the ground, creatures nobody can fight that hurt all around them (void
zones, flame patches), and whirlwinds. Areas wider than 40 yards are left out: nobody can step out of those.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

TOOLS = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(TOOLS), str(TOOLS / "dungeons")]
from boss_scripts import Scripts, smart
from common import spells, table, write
from spell_text import dbc

GROUND_AREA, APPLY, TRIGGER = 27, 6, 64
PERIODIC_DAMAGE, PERIODIC_TRIGGER = (3, 89, 53), 23
DAMAGE = (2, 9, 17, 31, 58, 121, 165)
FURNITURE = 0x2000000 | 0x100 | 0x2         # not selectable, immune to players, not attackable
WIDEST, AROUND = 40, 15
NOT_THESE = re.compile(r"\btest\b|walk of fire|\(old\)|mutated plague|^torch$|perfume|cologne|fireball|explosion$|detonation|mortar shot|trample|tympanic|thunder$|fire shield|arakkoa egg", re.I)
PLACES = re.compile(r"void zone|fissure|\bflames?\b|\bfire\b|cloud|puddle|\bpool\b|patch|\bblaze\b", re.I)
ALSO = [52212]                              # Death and Decay by a player, which the game does in its code


def main():
    source, folder = Path(sys.argv[1]), Path(sys.argv[2])
    world = source / "data/sql/base/db_world"
    rows, text = spells(folder / "Spell.dbc")
    name = lambda i: text(rows[i][136])
    radius = {i: r[1] for i, r in dbc(folder / "SpellRadius.dbc", "f").items()}
    widest = lambda r: max(radius.get(r[92 + e], 0) for e in range(3))

    def hurts(i, depth=0):
        """The spells that do the damage when this one is cast: itself, or what it sets off."""
        r, found = rows.get(i), []
        for e in range(3) if r and depth < 3 else ():
            if r[71 + e] in DAMAGE or r[71 + e] in (APPLY, GROUND_AREA) and r[95 + e] in PERIODIC_DAMAGE:
                found.append(i)
            elif r[71 + e] == TRIGGER:
                found += hurts(r[116 + e], depth + 1)
        return found

    def around(r):
        return any(r[86 + k] in (15, 22) or r[89 + k] in (15, 16) for k in range(3)) and widest(r) <= AROUND

    ground = set(ALSO)
    for i, r in rows.items():
        channeled = r[5] & 0x44 and GROUND_AREA in r[71:74]         # Blizzard: the area only slows, the caster's own aura does the damage
        for e in range(3):
            if channeled and r[95 + e] == PERIODIC_TRIGGER and max(radius.get(r[92 + n], 0) for n in range(3)) <= WIDEST:
                ground.update(hurts(r[116 + e]))
            if r[71 + e] == GROUND_AREA and radius.get(r[92 + e], 0) <= WIDEST:
                if r[95 + e] in PERIODIC_DAMAGE:
                    ground.add(i)
                elif r[95 + e] == PERIODIC_TRIGGER:
                    ground.update(hurts(r[116 + e]))
    areas = len(ground)

    creatures = {c["entry"]: c for c in table(world, "creature_template")}
    scripts, lines, known = Scripts(source / "src/server/scripts"), defaultdict(list), defaultdict(set)
    for r in table(world, "smart_scripts"):
        lines[r["entryorguid"], r["source_type"]].append(r)
    for r in table(world, "creature_template_addon"):
        known[r["entry"]].update(int(a) for a in str(r["auras"] or "").split() if a.isdigit())
    for r in table(world, "creature_template_spell"):
        known[r["CreatureID"]].add(r["Spell"])
    for i, c in creatures.items():
        casts = scripts.casts(c["ScriptName"]) if c["ScriptName"] else smart(lines, i)
        still = c["unit_flags"] & FURNITURE or PLACES.search(c["name"])
        for cast in casts or []:            # it hurts all around itself, every few seconds
            if still and cast["every"] and cast["every"][1] <= 3500:
                for spell in cast["spells"]:
                    ground.update(hit for hit in hurts(spell) if around(rows[hit]))
        for spell in known[i] | {s for cast in casts or [] for s in cast["spells"]}:
            r = rows.get(spell)
            if not r or not (c["unit_flags"] & FURNITURE or re.search(r"whirlwind|bladestorm|bone storm", name(spell), re.I)):
                continue
            for e in range(3):
                if r[71 + e] == APPLY and r[95 + e] == PERIODIC_TRIGGER and 0 < r[98 + e] <= 3000:
                    for hit in hurts(r[116 + e]):
                        if around(rows[hit]):
                            ground.add(hit)
    for r in dbc(folder / "SpellDifficulty.dbc").values():      # the other difficulties of the same spell
        if ground & set(r[1:]):
            ground.update(i for i in r[1:] if i)
    ground = sorted(i for i in ground if i in rows and not NOT_THESE.search(name(i)))
    write("StepOut/Ground.lua", "-- Written by tools/stepout/make_addon_data.py. Do not edit by hand.\nlocal _, shared = ...\nshared.ground = {}\n"
          "-- spell IDs of the damage of things you can step out of\nfor id in string.gmatch([[\n" + re.sub(r"(.{1,150})(?:,|$)", r"\1,\n", ",".join(map(str, ground)))
          + "]], \"%d+\") do shared.ground[tonumber(id)] = true end\n")
    print(len(ground), "spells,", areas, "of them areas on the ground,", len({name(i) for i in ground}), "names")
    print(", ".join(sorted({name(i) for i in ground})))


if __name__ == "__main__":
    main()
