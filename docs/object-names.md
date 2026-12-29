# Object names for ObjectCode

The ObjectCode addon ships without object names, because they come from your own server. Export
them once and the addon shows object IDs by name. Without them it still finds IDs with a GM
scan or from pfQuest.

You need access to the database of an AzerothCore server. The export only reads it. It changes
nothing, and the server can stay running.

1. From this repository's folder, run this on one line:

   ```bash
   mysql -N -r -u acore -p --default-character-set=utf8mb4 acore_world < tools/objects/export_object_names.sql > ObjectCode/ObjectData.lua
   ```

   `acore` and `acore_world` are AzerothCore's default names. Change them if yours differ.
   On Windows use Command Prompt, not PowerShell, which does not support `<`
   and can save the file in an encoding the game cannot read.
2. Check that `ObjectCode/ObjectData.lua` starts with `ObjectCodeData = {` and
   ends with `}`.
3. Copy the `ObjectCode` folder into `Interface/AddOns/` and restart the game.
4. Type `/objectcode stats`. With AzerothCore's base data it should report
   about 7,900 names.

Repeat this after adding custom objects.

| Problem | Cause and fix |
|---|---|
| `Access denied` | Wrong login, or the user lacks access to that database. |

## Testing

The export was run on MySQL 8.0.46 with AzerothCore's base data. The exported file loaded in Lua
with every named object present.

---

Assisted with Claude
