BloomMap marks every place in the game where herbs can appear on the world map: 13,004 spots on 59 maps of Classic, Outland and Northrend. You do not have to find them yourself first, and no other addon is needed. Use it to plan a route, or to see which zone is best for the herb you want.

![Elwynn Forest, with the marks of other map addons between the herbs](in-game/bloommap)

## Getting started

1. Open the world map and choose a zone.
2. The marks appear by themselves. Point at one for its name, coordinates and the skill you need.
3. To find a good zone, type `/bloom find` and a name, for example `/bloom find frost lotus`. Up to eight zones with the most spots are listed in chat.

## On the map

Each herb is shown with its own icon. If you prefer, colored dots are shown instead.

Some spots can hold one of several kinds. They show the kind that needs the least skill, and the label names the others as well: "Tiger Lily or Icethorn".

**The list** in the top right corner names the kinds found in this zone, with the number of spots of each. Click a kind to hide it, and again to bring it back. Click the first line to hide or show everything.

Kinds that need more skill than you have are red in the list, with the skill they need. The option "Only what my skill is high enough for" takes them off the map.

## It learns as you go

When you pick a herb, BloomMap remembers the place and counts how often you have been there. The label then says, for example, "(picked 3x)". Places that were not in the built-in data are added. This way it also learns spots that exist only on your server.

## Options

| Option | At first | What it does |
|---|---|---|
| Show herbs on the world map | on | The same as `/bloom toggle` |
| Only what my skill is high enough for | off | The same as `/bloom skill` |
| Use item icons instead of colored dots | on | The same as `/bloom icons` |

`/bloom size` sets the size of the marks, from 3 to 24. It starts at 11.

## With other addons

- **MapLayers:** its menu on the map has a switch for herbs. While they are off, the list goes away too.
- **LodeMap:** does the same for ore. Its list is at the left, so both fit on one map.

## What it saves

The places you found, what you have hidden, and the options, for all characters of the account together. `/bloom stats` tells how many places you have recorded.

## Limitations

- **A mark is a possible place.** The addon cannot know whether something is there at this moment. The server moves spawns around and other players take them.
- **The map has to show a zone.** There are no marks on the maps of continents or in dungeons, and none on the minimap.
- **Close spots are one.** Places closer together than 0.6% of the map's width are drawn as a single mark.
- **Server changes are not known** until you find them. The data is AzerothCore's.
- **Without Herbalism** every kind that needs skill counts as too hard, so the option for your skill leaves the map almost empty.
