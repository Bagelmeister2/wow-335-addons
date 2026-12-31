DungeonPin is a small map for dungeons and raids that stays on your screen while you play and shows where you are. Many old dungeons have no map in this version of the game. There DungeonPin draws the path that you walk, or puts your position on a map from the Atlas addon.

![A dungeon with a map in the game: your arrow and your group](dungeonpin_exact)

## Getting started

1. Enter a dungeon or raid. The map opens by itself and closes when you leave.
2. Drag it where you like. The cross at its corner closes it, `/dpin` opens it again.
3. If it is too large or too small, type for example `/dpin width 300`.

## Which map you get

DungeonPin takes the best source that it finds. The line at the top right says which one is in use.

### The game has a map

The dungeons of Wrath and some others have maps of their own. Your arrow, your coordinates and the members of your group, in their class colors, are placed exactly. When you change floors the map changes too. While you look at another map in the world map window, it pauses.

### The game has no map

![The path you walked. The green square is the entrance](dungeonpin_estimated)

DungeonPin works out your position from your speed and direction, and draws where you have been. The green square is the entrance, and the text says how far away it is. You are always in the middle. `/dpin range` sets how many yards are shown to each side.

### With the Atlas addon

![Your arrow on a map from the Atlas addon. The art here is a stand-in](dungeonpin_atlas)

If Atlas is installed, its map becomes the background. These maps hold no coordinates, so you show DungeonPin once where you are:

1. Right-click your own position on the map, best at the entrance.
2. Walk at least 20 yards. More makes it more exact.
3. Right-click your new position.

The result is saved for your next visit. If the arrow drifts away later, right-click your real position once to correct it. If the wrong map or floor opens, use `/dpin map next`, or `/dpin map` with a part of its name.

### With the server module

![Exact position, the saved trail and the group](dungeonpin_server)

If your server runs the module mod-dungeon-pin, it sends your exact position in every instance. There is no drift, your group is shown everywhere, floors are kept apart, and the paths you have walked are saved and fill in over time.

## How the position is worked out

Without a map or module, every frame adds *speed × time* in the direction you move, including strafing and walking backward. Small errors add up, so the arrow is less exact the longer you walk.

## Settings

| Setting | At first | Range |
|---|---|---|
| Open by itself in an instance | on | on or off, `/dpin auto` |
| Width of the map | 420 | 200 to 1000 |
| Transparency | 0.9 | 0.2 to 1, where 1 is solid |
| Yards to each side, for the walked path | 80 | 30 to 400 |
| Maps from Atlas | on | `/dpin map on` or `off` |

DungeonPin has no page under Interface, AddOns. Everything is set with commands.

## What it saves

The settings, the place of the window, which Atlas map you chose and where it was lined up, and with the server module the walked paths, for all characters of the account together. Without the module the path is forgotten when you leave, or after `/reload`.

## Limitations

- **Dungeons and raids only.** Use the world map and MapReadout outdoors.
- **The walked path is not a floor plan.** It shows where you have been, not walls or rooms that you have not entered.
- **Estimates go wrong** when you fall, get knocked back, teleport or run against a wall. Floors above each other are drawn on top of each other. Only the server module avoids this.
- **Your group is not shown** on a walked path or an Atlas map without the server module.
- **Atlas is not included.** It is a separate addon, because its maps belong to somebody else. Reading its maps was tested with made-up files, not with Atlas itself.
- **Atlas maps in several pieces** need a new right-click when you enter the next piece.
- **After `/reload`** without the module, the path starts again at the place where you stand.
