# mod-azeroth-flying

An AzerothCore module that lets players use their flying mounts and flight forms in
Kalimdor and the Eastern Kingdoms. By default they need level 60 and Expert Riding.
Outland and Northrend keep their own rules. It changes no core files.

It has two parts, and both are needed:

| Part | Where | Why |
|---|---|---|
| This module | Server | Opens the areas and decides who may fly |
| `patch-enUS-4.MPQ` | Every player's client | The client checks its own area table first and would refuse the mount |

## Install the server part

Run these from this repository's folder. Replace the path with your own.

```bash
cp -r server/azerothcore/modules/mod-azeroth-flying /path/to/azerothcore-wotlk/modules/
cd /path/to/azerothcore-wotlk/build
cmake ..
```

Then build and install as you normally do. Run `cmake` again before building, or the
new module is not picked up. Keep the folder name, because AzerothCore derives the
name of the startup function from it.

The world server adds eight rows to `spell_script_names` at its next start. If you have
turned automatic updates off, run `data/sql/db-world/mod_azeroth_flying.sql` yourself.

The log then shows:

```
>> mod-azeroth-flying: 972 areas of Kalimdor and the Eastern Kingdoms are open to flying
```

## Make the client part

```bash
python tools/flying/make_client_patch.py /path/to/data/dbc/AreaTable.dbc
```

`AreaTable.dbc` is in the `dbc` folder of the server's `DataDir`. The script only reads it
and writes `patch-enUS-4.MPQ`. Every player does this:

1. Close the game.
2. Copy the file into the game's `Data\enUS` folder. In another language, rename it to
   match: `Data\deDE\patch-deDE-4.MPQ`.
3. Start the game.

If there is a patch 4 already, use the next free number: `--out patch-enUS-5.MPQ`. If that
other patch also changes `AreaTable.dbc`, make this one from its table, because only the
patch with the highest number counts.

To remove it, delete the file. The patch is not in this repository, because it is
made from the game's own table.

## Settings

Copy `mod_azeroth_flying.conf.dist` to `mod_azeroth_flying.conf` in the server's
`etc/modules` folder. `.reload config` applies changes without a restart.

| Setting | Default | Meaning |
|---|---|---|
| `AzerothFlying.Enable` | 1 | Turn it on or off |
| `AzerothFlying.EasternKingdoms` | 1 | Allow it there |
| `AzerothFlying.Kalimdor` | 1 | Allow it there |
| `AzerothFlying.MinLevel` | 60 | Lowest level |
| `AzerothFlying.RequireExpertRiding` | 1 | Needs Expert or Artisan Riding |

## Good to know

- The Blood Elf and Draenei starting zones, their cities and the Isle of Quel'Danas are
  on Outland's map in the game's data. They stay closed.
- A player who loses permission in the air, for example by `.reload config`, is dismounted
  at the next area border and falls.
- The old world was not made to be seen from above. Expect flat areas and buildings
  without a back.
- Eight mounts choose between walking and flying themselves, such as Invincible and
  Celestial Steed. The module makes them fly here too.

## Remove

Delete the module folder, run `cmake` and build again. Then:

```sql
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azeroth_flying_mount';
```
