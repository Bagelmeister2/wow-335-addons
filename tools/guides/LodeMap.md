LodeMap marks every place in the game where ore can appear on the world map: 12,725 spots on 59 maps of Classic, Outland and Northrend. You do not have to find them yourself first, and no other addon is needed. Use it to plan a route, or to see which zone is best for the ore you want.

![Azuremyst Isle has 87 places for copper and no other ore](in-game/lodemap)

## Getting started

1. Open the world map and choose a zone.
2. The marks appear by themselves. Point at one for its name, coordinates and the skill you need.
3. To find a good zone, type `/lode find` and a name, for example `/lode find titanium`. Up to eight zones with the most spots are listed in chat.

## On the map

Each ore has its own color, which the list explains. If you prefer, item icons are shown instead of dots.

Some spots can hold one of several kinds. They show the kind that needs the least skill, and the label names the others as well: "Cobalt or Saronite".

**The list** in the top left corner names the kinds found in this zone, with the number of spots of each. Click a kind to hide it, and again to bring it back. Click the first line to hide or show everything.

Kinds that need more skill than you have are red in the list, with the skill they need. The option "Only what my skill is high enough for" takes them off the map.

## It learns as you go

When you mine a vein, LodeMap remembers the place and counts how often you have been there. The label then says, for example, "(mined 3x)". Places that were not in the built-in data are added. This way it also learns spots that exist only on your server.

## Options

| Option | At first | What it does |
|---|---|---|
| Show ore on the world map | on | The same as `/lode toggle` |
| Only what my skill is high enough for | off | The same as `/lode skill` |
| Use item icons instead of colored dots | off | The same as `/lode icons` |

`/lode size` sets the size of the marks, from 3 to 24. It starts at 6.

## With other addons

- **MapLayers:** its menu on the map has a switch for ore. While they are off, the list goes away too.
- **BloomMap:** does the same for herbs. Its list is at the right, so both fit on one map.

## What it saves

The places you found, what you have hidden, and the options, for all characters of the account together. `/lode stats` tells how many places you have recorded.

## Limitations

- **A mark is a possible place.** The addon cannot know whether something is there at this moment. The server moves spawns around and other players take them.
- **The map has to show a zone.** There are no marks on the maps of continents or in dungeons, and none on the minimap.
- **Close spots are one.** Places closer together than 0.6% of the map's width are drawn as a single mark.
- **Server changes are not known** until you find them. The data is AzerothCore's.
- **Without Mining** every kind that needs skill counts as too hard, so the option for your skill leaves the map almost empty.
