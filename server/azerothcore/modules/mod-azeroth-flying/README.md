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

At its next start the world server applies the five files in `data/sql/db-world`: one for the
eight special mounts, one that adds the trainers below, one that adds the mount vendors,
one that lets level 60 characters use fast flying mounts, and one for druids. If you have
turned automatic updates off, run all five yourself.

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

## Riding trainers in the cities

| Trainer | Where | Side |
|---|---|---|
| Torvin Cloudhammer | Stormwind, beside the flight master Dungar Longdrink | Alliance |
| Wind Rider Krugha | Orgrimmar, beside the flight master Doras | Horde |

They teach what the Outland trainers teach, at the same prices, but fast flying 10 levels earlier:

| Riding | Level | Price |
|---|---|---|
| Apprentice | 20 | 4 gold |
| Journeyman | 40 | 50 gold |
| Expert (flying) | 60 | 250 gold |
| Artisan (fast flying) | 60 | 5,000 gold |

All 59 mounts that need Artisan Riding can be used from level 60 as well, on every continent
that allows flying. **After this change every player should delete the `Cache` folder in the game folder
once**, because the game remembers the old "Requires Level 70". Every druid
trainer teaches Swift Flight Form from level 60 as well, for 20 gold. It needs Artisan Riding
and Flight Form. The riding trainers in Outland and Northrend still ask for level 70.

To go back, set `@ARTISAN_LEVEL` to 70 in the trainers file, and run this:

```sql
UPDATE `trainer_spell` SET `ReqLevel` = 71 WHERE `SpellId` = 40120;
UPDATE `item_template` SET `RequiredLevel` = 70
WHERE `class` = 15 AND `subclass` = 5 AND `RequiredSkill` = 762 AND `RequiredSkillRank` = 300 AND `RequiredLevel` = 60;
```

## Mount vendors in the cities

| Vendor | Where | Sells |
|---|---|---|
| Marda Cloudhammer | Stormwind, beside the flight master | Gryphons |
| Sharga Windmane | Orgrimmar, beside the flight master | Wind riders |

| Mounts | Riding | Price |
|---|---|---|
| 4 swift ones | Artisan | 100 gold each |
| 1 armored one | Artisan | 2,000 gold |
| 3 normal ones | Expert | 50 gold each |

## Numbers and places

The trainers use the creature numbers 910001 and 910002, and the trainer number 910001. The
vendors use the creature numbers 910003 and 910004. If you use those already, change the two
`SET` lines at the top of the trainers or vendors file first. To move someone, stand
where you want it, type `.gps`, and put the numbers in the last lines of that file.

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
DELETE FROM `creature` WHERE `id` BETWEEN 910001 AND 910004;
DELETE FROM `npc_vendor` WHERE `entry` IN (910003, 910004);
DELETE FROM `creature_default_trainer` WHERE `CreatureId` IN (910001, 910002);
DELETE FROM `trainer_spell` WHERE `TrainerId` = 910001;
DELETE FROM `trainer` WHERE `Id` = 910001;
DELETE FROM `creature_template_model` WHERE `CreatureID` BETWEEN 910001 AND 910004;
DELETE FROM `creature_template` WHERE `entry` BETWEEN 910001 AND 910004;
UPDATE `trainer_spell` SET `ReqLevel` = 71 WHERE `SpellId` = 40120;
UPDATE `item_template` SET `RequiredLevel` = 70
WHERE `class` = 15 AND `subclass` = 5 AND `RequiredSkill` = 762 AND `RequiredSkillRank` = 300 AND `RequiredLevel` = 60;
```
