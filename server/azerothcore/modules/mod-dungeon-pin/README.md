# mod-dungeon-pin

An AzerothCore module that sends exact dungeon positions to the DungeonPin
addon, version 1.2.0 or later. It changes no core files and no database tables.

## Install

Run these from this repository's folder. Replace the path with your own.

```bash
cp -r server/azerothcore/modules/mod-dungeon-pin /path/to/azerothcore-wotlk/modules/
cd /path/to/azerothcore-wotlk/build
cmake ..
```

Then build and install as you normally do. Two things matter:

- Run `cmake` again before building, or the new module is not picked up. Its
  output should list `mod-dungeon-pin`.
- Keep the folder name `mod-dungeon-pin`. AzerothCore derives the name of the
  startup function from it.

Restart the world server. Players need DungeonPin 1.2.0; there is no client patch.

## Settings

In the server's `etc/modules` folder, copy `mod_dungeon_pin.conf.dist` to
`mod_dungeon_pin.conf`. Without that file the defaults still apply, but the
server log fills with "Missing property" warnings.

| Setting | Default | Meaning |
|---|---|---|
| `DungeonPin.Enable` | 1 | Turn the module on or off |
| `DungeonPin.UpdateInterval` | 200 | Milliseconds between a moving player's updates (minimum 100) |
| `DungeonPin.ShowGroup` | 1 | Also send group members in the same instance |
| `DungeonPin.GroupInterval` | 1000 | Milliseconds between group updates (minimum 500) |

`AddonChannel` in `worldserver.conf` must stay at 1, its default.

## Check that it works

Enter a dungeon the client has no map for. The DungeonPin window should say
**Exact** instead of **Estimated** within a second or two.

| Problem | Likely cause |
|---|---|
| Still says Estimated | The module is not compiled in, is disabled, or `AddonChannel` is 0 |
| No `mod-dungeon-pin` in the `cmake` output | The folder is not directly inside `modules/` |
| Linker error about `Addmod_dungeon_pinScripts` | The module folder was renamed |

## How it works

On entering an instance the addon whispers `DPIN<tab>HELLO` to its own
character as an addon message. The module intercepts it and replies with addon
messages:

| Message | Content |
|---|---|
| `P;map;x;y;z` | The player's own position, when moving, or once a second otherwise |
| `G;name,x,y,z;...` | Group members in the same instance |

Players without the addon never subscribe and are sent nothing. Positions of
players outside the group are never sent. At the defaults, a moving player
receives up to five small messages a second, plus the group message.

## Testing

Compiled and linked into a full `worldserver` with Clang 18 on Ubuntu 24.04,
without warnings from the module, against AzerothCore commit `3d06f4f`
(28 December 2026). The build left out the optional game scripts. The addon's
side of the exchange passed 25 simulated checks.
It has not been run on a live server.
