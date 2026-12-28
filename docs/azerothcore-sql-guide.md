# Adding and using AzerothCore SQL in this repository

This guide covers two separate jobs:

1. **Add an SQL file to this repository**, so it is stored and versioned.
2. **Apply it to your server.** Pushing to GitHub does not change the server.

The bind on equip files are already in the repository, so for those you can go
straight to [Part 2](#part-2-apply-the-bind-on-equip-change).

## What is included

| File in `server/azerothcore/` | Database | Purpose | How it runs |
|---|---|---|---|
| `apply/bop_to_boe.sql` | `acore_world` | Makes bind on pickup gear bind on equip | Automatic or by hand |
| `optional/unbind_existing_items.sql` | `acore_characters` | Unbinds copies players already own | By hand only |
| `undo/undo_bop_to_boe.sql` | `acore_world` | Restores the original binding | By hand only |

With AzerothCore's current base data, the change affects **17,038 items, of
which 9,250 are epics**. It leaves alone 3,556 bind on pickup items that cannot
be equipped (such as tokens) and 62 heirlooms.

## Part 1: Add an SQL file to the repository

### Option A: GitHub website

1. Open the repository and go to `server/azerothcore/apply`.
2. Select **Add file > Upload files** and drop in the `.sql` file. To type it
   instead, select **Add file > Create new file**.
3. Enter a short message, such as `Add vendor price changes`.
4. Choose **Commit directly to the `main` branch**, then commit.

### Option B: Git command line

```bash
git clone https://github.com/Bagelmeister2/wow-335-addons.git
cd wow-335-addons
cp /path/to/my_change.sql server/azerothcore/apply/
git add server/azerothcore/apply/my_change.sql
git commit -m "Add my_change.sql"
git push origin main
```

If you already have a clone, run `git pull` in it instead of cloning again.

### Rules for files in `apply/`

- **Safe to run twice.** Use `CREATE TABLE IF NOT EXISTS`, `DELETE` followed by
  `INSERT`, or `UPDATE` with fixed values.
- **One database per file.** Everything in `apply/` is for `acore_world`.
- **Unique file name.** AzerothCore tracks applied files by name.
- **No passwords.** Never commit `worldserver.conf` or database logins.
- Put undo scripts in `undo/`, never in `apply/`.

## Part 2: Apply the bind on equip change

The commands use AzerothCore's default names: user `acore`, databases
`acore_world` and `acore_characters`. Change them if yours differ.

### Step 1: Stop the world server and back up

```bash
mysqldump -u acore -p acore_world > acore_world_backup.sql
mysqldump -u acore -p acore_characters > acore_characters_backup.sql
```

Check that both files exist and are not empty before continuing.

### Step 2: Apply the file

**Method A, automatic.** Copy it into AzerothCore's custom folder and start the
server:

```bash
cp server/azerothcore/apply/bop_to_boe.sql \
   /path/to/azerothcore-wotlk/data/sql/custom/db_world/
```

The server applies new files from that folder at startup. This needs automatic
updates to be on for the world database, which is the default
(`Updates.EnableDatabases = 7` in `worldserver.conf`), and the server must have
access to its source folder. If yours does not, as with many repacks, use
Method B.

**Method B, by hand.** With the server stopped:

```bash
mysql -u acore -p acore_world < server/azerothcore/apply/bop_to_boe.sql
```

In HeidiSQL or MySQL Workbench, select `acore_world`, open the file and run it.

### Step 3: Unbind items players already have (optional)

Items that are already soulbound stay soulbound unless you run this. It also
unbinds gear that characters are wearing, and **only your backup can reverse
it**. Do it after Step 2, with the server stopped. If you used Method A, start
the server once so the file is applied, then stop it again.

```bash
mysql -u acore -p acore_characters < server/azerothcore/optional/unbind_existing_items.sql
```

The `acore` user needs access to both databases for this step.

### Step 4: Clear the client cache

Close the game and delete the `Cache` folder in each player's
`World of Warcraft` folder. Otherwise tooltips may still say
"Binds when picked up".

### Step 5: Check the result

```sql
SELECT COUNT(*) FROM acore_world.item_template
WHERE bonding = 1 AND InventoryType > 0 AND Quality <> 7;   -- expect 0

SELECT COUNT(*) FROM acore_world.wow335_bop_backup;          -- about 17,038
```

In the game, loot or buy an epic that used to bind on pickup. The tooltip
should say "Binds when equipped".

## Undo

1. Stop the world server.
2. Delete `bop_to_boe.sql` from `data/sql/custom/db_world/` if you used Method A.
3. Run the undo script:

   ```bash
   mysql -u acore -p acore_world < server/azerothcore/undo/undo_bop_to_boe.sql
   ```

4. Start the server and clear client caches again.

Items unbound by the optional script stay unbound.

## Object names for ObjectCode

The ObjectCode addon needs your server's object names. This export only reads
the database; it changes nothing, and the server can stay running.

1. From the repository folder, run this on one line:

   ```bash
   mysql -N -r -u acore -p --default-character-set=utf8mb4 acore_world < server/azerothcore/export/export_object_names.sql > ObjectCode/ObjectData.lua
   ```

   On Windows use Command Prompt, not PowerShell, which does not support `<`
   and can save the file in an encoding the game cannot read.
2. Check that `ObjectCode/ObjectData.lua` starts with `ObjectCodeData = {` and
   ends with `}`.
3. Copy the `ObjectCode` folder into `Interface/AddOns/` and restart the game.
4. Type `/objectcode stats`. With AzerothCore's base data it should report
   about 7,900 names.

Repeat this after adding custom objects.

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| Tooltip still says "Binds when picked up" | Delete the client `Cache` folder and restart the world server. |
| A looted item is still soulbound | It was looted before the change. See Step 3. |
| Nothing changed with Method A | Automatic updates are off or the source folder was not found. Use Method B. |
| Some items are bind on pickup again after a server update | An AzerothCore update rewrote them. Run `bop_to_boe.sql` again by hand. |
| `Table 'wow335_bop_backup' doesn't exist` | `bop_to_boe.sql` has not been applied, or was already undone. |
| `Access denied` | Wrong login, or the user lacks access to that database. |

## Testing

The three binding scripts and the object name export were run on MySQL 8.0.46 with AzerothCore's base
`item_template`. Applying twice gave the same result as once, and the undo
restored every item's original binding. The exported file loaded in Lua with
every named object present. They were not tested on a running world
server.

## References

- AzerothCore: [custom SQL folder rules](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/custom/README.md)
- AzerothCore: [folders applied at startup](https://github.com/azerothcore/azerothcore-wotlk/blob/master/data/sql/base/db_world/updates_include.sql)
- AzerothCore: [binding values](https://github.com/azerothcore/azerothcore-wotlk/blob/master/src/server/game/Entities/Item/ItemTemplate.h)
