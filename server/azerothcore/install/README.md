# Install five modules for a small group

`install_modules.py` downloads five AzerothCore modules, rebuilds your server
with them, backs up your databases and installs the result.

| Module | What it does |
|---|---|
| [mod-autobalance](https://github.com/azerothcore/mod-autobalance) | Scales dungeons and raids to your group size |
| [mod-solo-lfg](https://github.com/azerothcore/mod-solo-lfg) | Dungeon finder for one to four players |
| [mod-ah-bot](https://github.com/azerothcore/mod-ah-bot) | Keeps the auction house stocked |
| [mod-aoe-loot](https://github.com/azerothcore/mod-aoe-loot) | Loots all nearby bodies at once |
| [mod-individual-xp](https://github.com/azerothcore/mod-individual-xp) | Each player picks their own XP rate |

## Before you start

- You have already built AzerothCore from source at least once.
- Python 3.8 or later, git and cmake work in your terminal.
- Your AzerothCore source is up to date. The newest modules may not build with
  an old version.

## Steps

Replace the two paths with your own. On Windows, use the terminal you normally
build in, and put paths that contain spaces in quotation marks.

1. **Preview.** This changes nothing:

   ```
   python install_modules.py --source /path/to/azerothcore-wotlk --build /path/to/build --dry-run
   ```

2. **Download and build.** The server can stay running:

   ```
   python install_modules.py --source /path/to/azerothcore-wotlk --build /path/to/build
   ```

3. **Stop the world server.**
4. **Back up and install:**

   ```
   python install_modules.py --source /path/to/azerothcore-wotlk --build /path/to/build --install
   ```

5. **Start the server.** It creates the modules' database tables itself.

If installing needs administrator rights on your system, run step 4 with them.

## Options

| Option | Use it when |
|---|---|
| `--etc FOLDER` | The script cannot find `worldserver.conf` |
| `--backup FOLDER` | You want the backups in a certain place |
| `--skip-backup` | You already have a backup |
| `--mysqldump PATH` | `mysqldump` is not on your PATH, which is common on Windows |
| `--config NAME` | You build with Visual Studio and do not use RelWithDebInfo |
| `--jobs NUMBER` | The build uses too much memory. Try 2 |

## Set up the auction house bot

The bot stays off until it has its own account and character.

1. Create an account in the server console: `account create ahbot PASSWORD`
2. Log in with it, make one character, and log out. Never play this character.
3. Find its numbers in the characters database:

   ```sql
   SELECT account, guid, name FROM characters WHERE name = 'YourBotName';
   ```

4. In `etc/modules/mod_ahbot.conf`, set these, then restart the server:

   ```
   AuctionHouseBot.Account = ACCOUNT
   AuctionHouseBot.GUID = GUID
   AuctionHouseBot.EnableSeller = 1
   AuctionHouseBot.EnableBuyer = 1
   ```

If you know the numbers before you install, add
`--ahbot-account ACCOUNT --ahbot-character GUID` to step 4 instead.

## Good settings to know

These are in the `modules` folder beside `worldserver.conf`.

| File | Setting | Meaning |
|---|---|---|
| `AutoBalance.conf` | `AutoBalance.MinPlayers` | Treats the group as at least this big. Raise it for harder dungeons |
| `SoloLfg.conf` | `SoloLFG.FixedXPRate` | Dungeon XP share for each player. The default, 0.2, is what a full group gets |
| `mod_aoe_loot.conf` | `AOELoot.Range` | How far looting reaches, in yards |
| `individual_xp.conf` | `IndividualXp.MaxXPRate` | Highest rate a player can choose with `.xp set` |

mod-aoe-loot suggests setting `Rate.Corpse.Decay.Looted = 0.01` in
`worldserver.conf`, so looted bodies vanish quickly.

## What the script will not do

- Change or delete settings files you already have.
- Replace modules you have edited, or that were not downloaded with git.
- Install if a backup fails.

Backups contain account data. Keep them private.

## Undo

1. Stop the server.
2. Delete the module's folder from `modules/`, then run cmake, build and install
   as usual.
3. Start the server. The module's leftover tables do no harm. To go back
   completely, restore the three backup files instead.

## Testing

Tested on Ubuntu 24.04 with Clang 18 and MySQL 8.0 against AzerothCore commit
`3d06f4f` (28 December 2026). The script downloaded and built all five modules,
backed up three databases, and installed. The server then started, loaded every
module's settings and created their tables, and stopped only because the test
machine has no game map files. The modules were not tried in the game, and the
script was not tested on Windows.
