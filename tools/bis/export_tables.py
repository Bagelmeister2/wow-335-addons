"""Saves the tables that original.py reads from your own world database.

    python tools/bis/export_tables.py path/to/folder [--database acore_world] [options for mysqldump, such as -u acore -p]

Needs mysqldump, which comes with the MySQL server. It only reads. With -p it asks for the password once for each table.
"""
import subprocess
import sys
from pathlib import Path

TABLES = ("item_template", "creature", "creature_template", "creature_loot_template", "reference_loot_template", "gameobject", "gameobject_template",
          "gameobject_loot_template", "npc_vendor", "quest_template", "quest_template_addon", "creature_queststarter", "gameobject_queststarter",
          "game_event_creature_quest", "game_event_gameobject_quest", "disables", "spell_proc")


def main():
    options = sys.argv[1:]
    if not options or options[0].startswith("-"):
        sys.exit(__doc__)
    folder, database = Path(options.pop(0)), "acore_world"
    if "--database" in options:
        at = options.index("--database")
        database = options[at + 1]
        del options[at:at + 2]
    folder.mkdir(parents=True, exist_ok=True)
    for name in TABLES:
        with open(folder / f"{name}.sql", "wb") as file:
            subprocess.run(["mysqldump", *options, "--skip-extended-insert", "--skip-triggers", "--no-tablespaces", database, name], stdout=file, check=True)
        print(name)


if __name__ == "__main__":
    main()
