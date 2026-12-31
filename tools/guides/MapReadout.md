MapReadout shows coordinates, which the game leaves out. Guides, quest websites and friends say "it is at 44, 67", and without an addon you cannot tell where that is. With MapReadout the world map shows where you are and where your mouse points, and the minimap shows your position while you walk.

![The bar along the bottom of the world map and the small readout on the minimap. The map art is a placeholder](mapreadout)

## How to use it

Nothing has to be set up. Coordinates are percentages of the zone map: the first number runs from left to right and the second from top to bottom, each from 0 to 100. So 50, 50 is the center of the map.

**To find a place** that someone told you, open the world map and move the mouse until **Cursor** shows those numbers.

**To tell someone where you are,** type `/coords share`. The chat line opens with your zone and coordinates, such as "Westfall 44.2, 67.8". Nothing is sent until you press Enter, so you can still choose the channel or change the text.

## On the world map

A dark bar along the bottom edge shows **Player** at the left and **Cursor** at the right, 20 times a second. It is fixed to the map picture, so it follows the full-screen map, the small window and the map with the quest list. If you look at another zone, Player shows dashes, because you are not on that map. Cursor works on every map.

## On the minimap

The small readout shows your position 10 times a second. The game can only give your position relative to the map that is open. While you browse another zone, the readout therefore keeps your last position and turns gray until you close the map or return to your zone.

## Options

| Command | At first | What it does |
|---|---|---|
| `/coords minimap` | on | The readout on the minimap |
| `/coords worldmap` | on | The bar on the world map |
| `/coords decimals 1` | 1 | 0, 1 or 2 digits after the point. With 1 digit a step is 3 to 6 yards in most zones, and about 1 yard in cities |

There is no options page. The settings are the same for all characters of the account.

## With other addons

MapLayers has a switch for the bar on the world map in its menu. Marks of the other map addons are not affected.

## Limitations

- **No position, no numbers.** In most dungeons and raids the game reports no position. The readout then shows "--, --".
- **It does not point the way.** There is no arrow and no mark on the map. PartyPins can put a mark at a place that you click.
- **The readouts cannot be moved.** Both have a fixed place on the map and the minimap.
- **Coordinates belong to a zone map.** The same place has other numbers on the map of the continent.
