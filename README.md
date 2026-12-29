# WoW 3.3.5a addons

Seventeen independent addons for the 3.3.5a client (build 12340, interface 30300).

| Addon | Purpose | Command |
|---|---|---|
| TempoBars | Themed cast bars with latency time, global cooldown bar, cooldown timer bars | `/tempo` |
| MapReadout | Player and cursor coordinates on the world map and minimap | `/coords` |
| ReadyWatch | Countdown numbers on the action bars, with a ready sound | `/rwatch` |
| LodeMap | Ore locations on the world map | `/lode` |
| DungeonPin | Movable dungeon map with your position | `/dpin` |
| ItemCode | Item ID in item tooltips | `/itemcode` |
| IDLens | NPC and quest IDs | `/idlens` |
| SpellCode | Spell IDs in spell, buff and debuff tooltips | `/spellcode` |
| ObjectCode | Game object IDs in tooltips | `/objectcode` |
| StaffPanel | Buttons for every AzerothCore GM command | `/staff` |
| CraftFinder | Every crafting recipe, its materials and where to learn it | `/craft` |
| LootLedger | What every boss drops, with chances | `/bossloot` |
| ShopFinder | What every vendor sells, where and for how much | `/shop` |
| RareFinder | Rare spawns with alerts, respawn timers and map pins | `/rares` |
| QuestFinder | Where every quest starts, what it needs and where it ends | `/quests` |
| PortFinder | Teleport to any place, doorway or graveyard (GM) | `/ports` |
| EventBoard | World events: what is on, what is next and what it brings | `/events` |

## Install

Copy the seventeen addon folders into
`World of Warcraft/Interface/AddOns/`, then restart the client.
Type a command with no arguments to list its options.

## Notes

- **LodeMap** ships without ore data. It records each node you mine, and shows
  ore locations from [pfQuest](https://github.com/shagu/pfQuest) if that addon
  is installed and enabled.
- **DungeonPin** shows an exact position where the client has a map for the
  instance. Elsewhere it estimates your position from speed and facing, so
  error builds up, unless the server runs `mod-dungeon-pin` (see Server SQL
  and module below). `/dpin reset` restarts the trail.

- **TempoBars** has an options page under Interface, AddOns (or `/tempo`), with six
  themes. Its textures are drawn by `python tools/tempobars/make_art.py`, and the
  ticks of channeled spells come from `python tools/tempobars/make_ticks.py`.
- **ReadyWatch** has an options page too (`/rwatch`).
- StaffPanel and the seven finder windows (CraftFinder, LootLedger, ShopFinder, RareFinder,
  QuestFinder, PortFinder and EventBoard) use the game's own borders, buttons and
  fonts, and each has a page under Interface, AddOns. Their shared look is
  `tools/ui/Style.lua`; run `tools/ui/copy_style.sh` after changing it.

- **ObjectCode** ships without object names. Export them from your own server
  with [these steps](docs/azerothcore-sql-guide.md#object-names-for-objectcode).

- **DungeonPin** can also use the detailed maps of the Atlas addon in instances
  without a client map. Atlas is not included; install it separately. See
  [Dungeon maps from Atlas](docs/dungeon-maps.md).

- **CraftFinder** marks the recipes you know after you open each profession window
  once. Its data comes from `docs/WoW-335-Recipe-List.xlsx`; rebuild it with
  `python tools/recipes/make_addon_data.py`.

- **LootLedger** gets its data from `docs/WoW-335-Boss-Loot.xlsx`; rebuild it with
  `python tools/bossloot/make_addon_data.py`.

- **ShopFinder** gets its data from the Vendors sheet in
  `docs/AzerothCore-Voted-Lists.xlsx`; rebuild it with
  `python tools/vendors/make_addon_data.py`. It records honor, emblem and token
  prices from the vendors you visit.

- **RareFinder** and **QuestFinder** mark exact places on the world map once you give
  them the zone map edges from your own server's `WorldMapArea.dbc`:

      python tools/rares/make_map_data.py path/to/dbc/WorldMapArea.dbc

  Without that file, RareFinder pins only the places where you saw rares, and
  QuestFinder learns each zone's map as you talk to quest givers. The quest list
  is rebuilt with `python tools/quests/make_addon_data.py path/to/db_world`, using
  the `data/sql/base/db_world` folder of your AzerothCore source. The rare list
  is rebuilt with `python tools/rares/make_addon_data.py`.

- **PortFinder** gets its places from `docs/WoW-335-Teleport-List.xlsx`; rebuild it
  with `python tools/ports/make_addon_data.py`.

- **EventBoard** gets its schedule from your AzerothCore source; rebuild it with
  `python tools/events/make_addon_data.py path/to/db_world`. The holiday dates in
  `tools/events/holiday_starts.txt` run through 2030.

## Tests

The tests run the addons against a simulated client. They do not replace
testing in the game.

    lua5.1 tests/run.lua "$PWD"
    CLASS=DEATHKNIGHT lua5.1 tests/run.lua "$PWD"
    lua5.1 tests/lodemap.lua "$PWD"
    PF=0 lua5.1 tests/lodemap.lua "$PWD"
    lua5.1 tests/dungeonpin.lua "$PWD"
    lua5.1 tests/dungeonpin_atlas.lua "$PWD"
    ATLAS=0 lua5.1 tests/dungeonpin_atlas.lua "$PWD"
    lua5.1 tests/dungeonpin_server.lua "$PWD"
    lua5.1 tests/staffpanel.lua "$PWD"
    lua5.1 tests/craftfinder.lua "$PWD"
    lua5.1 tests/lootledger.lua "$PWD"
    lua5.1 tests/shopfinder.lua "$PWD"
    lua5.1 tests/rarefinder.lua "$PWD"
    python tests/test_rare_maps.py
    lua5.1 tests/questfinder.lua "$PWD"
    lua5.1 tests/portfinder.lua "$PWD"
    lua5.1 tests/eventboard.lua "$PWD"
    lua5.1 tests/readywatch_bars.lua "$PWD"
    CLASS=DEATHKNIGHT lua5.1 tests/readywatch_bars.lua "$PWD"
    lua5.1 tests/itemcode.lua "$PWD"
    lua5.1 tests/idlens.lua "$PWD"
    lua5.1 tests/spellcode.lua "$PWD"
    lua5.1 tests/objectcode.lua "$PWD"

`tests/run_all.sh` runs everything and writes `docs/test-log.txt`.

## Server SQL and module

`server/azerothcore/` has SQL for an AzerothCore server that turns bind on
pickup into bind on equip. See [the guide](docs/azerothcore-sql-guide.md).

`server/azerothcore/modules/mod-dungeon-pin/` is a server module that gives
DungeonPin exact positions. See [its guide](server/azerothcore/modules/mod-dungeon-pin/README.md).

`server/azerothcore/install/` has a script that installs five community modules
for a small group. See [its guide](server/azerothcore/install/README.md).

## Documentation

[docs/pdf/GM-Commands.pdf](docs/pdf/GM-Commands.pdf) lists every AzerothCore GM
command, what to type and what it does. Its text is in
`tools/gm/commands.txt`, which also feeds StaffPanel through
`tools/gm/make_addon_data.py`.

[docs/WoW-335-Item-List.xlsx](docs/WoW-335-Item-List.xlsx) lists every green,
blue, purple and orange item with its ID, required level and where to get it.
[docs/WoW-335-NPC-List.xlsx](docs/WoW-335-NPC-List.xlsx) lists every NPC with its
ID, title, level, role and location.
[docs/WoW-335-Quest-List.xlsx](docs/WoW-335-Quest-List.xlsx) lists every quest
with its ID, level, side, zone and who starts and ends it.
[docs/WoW-335-Object-List.xlsx](docs/WoW-335-Object-List.xlsx) lists every object
with its ID, type, location and quests.
[docs/WoW-335-Teleport-List.xlsx](docs/WoW-335-Teleport-List.xlsx) lists every
teleport place, doorway and graveyard with the GM command to go there. The data
for all five comes from AzerothCore's world database (GPL-2.0).

### Server settings

[docs/AzerothCore-Server-Settings.xlsx](docs/AzerothCore-Server-Settings.xlsx)
explains all 645 worldserver and authserver settings, with a column for your own
values. Rebuild it with `tools/settings/make_settings.py`.

### All lists in one workbook

[docs/WoW-335-All-Lists.xlsx](docs/WoW-335-All-Lists.xlsx) holds all 21 lists,
with a Start page and a Lookup page for items, NPCs, quests and recipes. It is
about 14 MB. The separate workbooks remain the originals. After changing one, rebuild
this file with `python tools/combined/build_combined.py`.

### Boss loot

[docs/WoW-335-Boss-Loot.xlsx](docs/WoW-335-Boss-Loot.xlsx) lists what each boss
drops, by difficulty and hard mode, with the drop chance and boss gold. The data
comes from AzerothCore (GPL-2.0).

### Lists chosen in the review

[docs/AzerothCore-Voted-Lists.xlsx](docs/AzerothCore-Voted-Lists.xlsx) has world
events, dungeon access, vendors, profession discoveries, reputation and rare
spawns, one sheet each. The data comes from AzerothCore (GPL-2.0).

### Crafting recipes

[docs/WoW-335-Recipe-List.xlsx](docs/WoW-335-Recipe-List.xlsx) lists 3,502
recipes with their skill, materials, result and where to learn them. It uses
`Spell.dbc`, `SkillLineAbility.dbc` and three related game files. Those files
belong to Blizzard and are not in this repository.

### Spell list

The full spell list is in the game client, not in AzerothCore's database, so it is
made from your own copy of `Spell.dbc`. AzerothCore's map extractor puts that file
in the `dbc` folder of the server's data directory.

    pip install openpyxl
    python tools/spells/make_spell_list.py path/to/dbc/Spell.dbc

This writes `WoW-335-Spell-List.xlsx`.
[docs/WoW-335-Spell-List.xlsx](docs/WoW-335-Spell-List.xlsx) is the complete
list, with AzerothCore's `spell_dbc` additions. Test the tool with `python tests/test_spell_list.py`.

[docs/pdf/Spreadsheet-Ideas-For-Review.pdf](docs/pdf/Spreadsheet-Ideas-For-Review.pdf)
lists 40 more AzerothCore spreadsheets that could be made, for others to vote on.

`docs/pdf/` also has a feature sheet for each addon. The images in it and in
`docs/screenshots/` are simulated renders with placeholder art, not in-game
screenshots. Rebuild both with `tools/make_docs.sh`.
