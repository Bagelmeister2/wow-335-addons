# Dungeon maps from Atlas

DungeonPin can show detailed maps from the Atlas addon in dungeons and raids
where the 3.3.5 client has no map of its own.

## Why the maps are not in this repository

Atlas's readme says its maps are based on the data the minimap uses, which is
Blizzard's artwork. Atlas's code is under the GPL, version 2 or later, but no
statement was found that gives permission to redistribute the pictures. So
DungeonPin reads them from your own Atlas installation and contains none of them.

## The version for 3.3.5

| Checked | Result |
|---|---|
| Copy | `Atlas` folder in [wowgaming/addon-archive](https://github.com/wowgaming/addon-archive/tree/master/Atlas) |
| Version | 1.17.0, August 2010 |
| Interface number | 30300, which is the 3.3.5 client |
| Map images | 104, covering Classic, Burning Crusade and Wrath |
| Image size | 512 x 512 |

This is an archive, not the author's own download page.

## Install

1. Download the archive and copy its `Atlas` folder into
   `World of Warcraft/Interface/AddOns/`.
2. On the character screen, open **AddOns** and tick **Atlas**. It is off by
   default.
3. Install DungeonPin 1.1.0 or later.

## Line up the pin

Atlas maps carry no coordinates, so show DungeonPin where you are:

1. Enter the dungeon and stay at the entrance.
2. Right-click your spot on the map.
3. Walk at least 20 yards; 50 or more is better. Right-click your new spot.

The placement is saved for the next visit. The position is still estimated, so
right-click your spot whenever the pin drifts.

If your server runs the module `mod-dungeon-pin`, there is no drift: line each map up once
and the pin stays exact. The module is not in this repository. Ask whoever runs your server.
Placements made without the module are not reused, so line the map up again.

## Commands

| Command | What it does |
|---|---|
| `/dpin map next` | Next matching map, such as another wing or floor |
| `/dpin map <name>` | Choose a map by part of its name |
| `/dpin map clear` | Forget the pin placement for this map |
| `/dpin map off` | Go back to the walked trail (`on` to return) |

## Not yet tested

DungeonPin was tested with made-up map tables in Atlas's format, not with Atlas
itself and not in the game. Check that the right map opens in each dungeon.
