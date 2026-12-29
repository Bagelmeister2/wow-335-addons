"""Writes PullCheck/Elixirs.lua: the flask and elixir buffs, by spell ID.

    python tools/buffs/make_addon_data.py path/to/data/sql/base/db_world path/to/Spell.dbc

AzerothCore's spell_group table says which buffs are battle elixirs (group 1),
guardian elixirs (group 2) or flasks (in both).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import spells, table, write


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    dbc, text = spells(sys.argv[2])
    groups = {1: set(), 2: set()}
    for r in table(sys.argv[1], "spell_group"):
        if r["id"] in groups and r["spell_id"] in dbc:
            groups[r["id"]].add(r["spell_id"])
    flasks = groups[1] & groups[2]
    line = lambda name, ids: f"shared.{name} = {{ " + ", ".join(f"[{i}] = true" for i in sorted(ids)) + " }\n"
    write("PullCheck/Elixirs.lua", "-- Written by tools/buffs/make_addon_data.py. Do not edit by hand.\nlocal _, shared = ...\n"
          + line("flasks", flasks) + line("battle", groups[1] - flasks) + line("guardian", groups[2] - flasks))
    print("flasks:", sorted({text(dbc[i][136]) for i in flasks}))


if __name__ == "__main__":
    main()
