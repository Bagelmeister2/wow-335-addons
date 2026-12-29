"""Works out how often each channeled player spell ticks, for TempoBars.

    python tools/tempobars/make_ticks.py Spell.dbc SkillLineAbility.dbc

Both files come from your own client. Writes TempoBars/Ticks.lua: spell IDs and
tick counts only, no names or text. Needs Python 3.8 or later.

On the server, haste shortens a channel and the time between its ticks alike
(Spell.cpp and SpellAuraEffects.cpp in AzerothCore), so the count is what stays
the same. Spells without the haste flag keep a fixed time between ticks.
"""
import argparse
import struct
from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / "TempoBars/Ticks.lua"
CHANNELED, HASTED, FIRST_AT_START = 0x44, 0x2000, 0x200      # in columns 5, 9 and 9
# Seconds for the SpellDuration rows these spells use.
SECONDS = {1: 10, 8: 15, 27: 3, 28: 5, 31: 8, 32: 6, 35: 4, 39: 2}
PET_SKILLS = {204, 205, 214, 270}
FIRST_AID = 746             # the bandage effect; bandages are items, so no skill lists it
NOT_TICKS = {1515}          # Tame Beast: one effect at the end


def table(path, fields):
    data = Path(path).read_bytes()
    magic, count, columns, size, _ = struct.unpack_from("<4s4I", data)
    if magic != b"WDBC" or columns != fields:
        raise SystemExit(f"{path} is not the 3.3.5a table expected here.")
    return [struct.unpack_from(f"<{fields}i", data, 20 + i * size) for i in range(count)], data[20 + count * size:]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("spells"); p.add_argument("skills")
    a = p.parse_args()
    spells, strings = table(a.spells, 234)
    skills, _ = table(a.skills, 14)
    known = {row[2]: row[1] for row in skills}
    text = lambda at: strings[at:strings.index(b"\0", at)].decode("utf-8", "replace")

    groups = {}
    for row in spells:
        every = max(row[98:101]) / 1000
        if not row[5] & CHANNELED or not every or row[0] in NOT_TICKS:
            continue
        if row[0] != FIRST_AID and (row[0] not in known or known[row[0]] in PET_SKILLS):
            continue
        if row[9] & HASTED:
            first = bool(row[9] & FIRST_AT_START)
            value = (f"ticks = {round(SECONDS[row[40]] / every) + first}" + (", first = true" if first else ""))
        else:
            value = f"every = {every:g}"
        groups.setdefault(text(row[136]), []).append((row[0], value))

    lines = []
    for name in sorted(groups):
        ranks = sorted(groups[name])
        usual = ranks[-1][1]
        lines += [f"    {{ id = {i}, {v}, rank = true }}," for i, v in ranks if v != usual]
        lines.append(f"    {{ id = {ranks[-1][0]}, {usual} }},")
    OUT.write_text("-- Channeled spells and their ticks. Written by tools/tempobars/make_ticks.py.\n"
                   "-- ticks: how many in a full channel. every: seconds between them, whatever your haste.\n"
                   "-- first: the first one comes at once. rank: only for this rank of the spell.\n"
                   "local _, shared = ...\nshared.ticks = {\n" + "\n".join(lines) + "\n}\n", encoding="utf-8")
    print(f"{len(groups)} spells"); print("\n".join(f"{n}: {sorted({v for _, v in g})}" for n, g in sorted(groups.items())))


if __name__ == "__main__":
    main()
