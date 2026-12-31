PortFinder is a travel agency for Game Masters. AzerothCore knows 1,989 named places for its command `.teleport`, but you have to know how each one is spelled. PortFinder lists them all by zone, adds 276 doorways and 554 graveyards, and takes you there with a double-click.

![The places of one zone. The gold star marks a favorite](portfinder_list)

## Getting started

1. Type `/ports`. It opens at the zone you are in.
2. Double-click a place to go there. A single click only picks it and shows the details.
3. Press **Go back to where I was** to return.

To find a place, type for example `/ports dark portal`.

## Finding a place

**The six buttons** choose a region: Cities, East for the Eastern Kingdoms, Kalimdor, Outland, Northrend and Dungeons. Below them are the zones, which scroll with the mouse wheel.

**Show** chooses the kind of place. Places is chosen at first.

| Kind | Color | What it is |
|---|---|---|
| Places | White | Saved by name on the server |
| Doorways | Blue | Where a portal or dungeon door leads |
| Graveyards | Gray | Where the dead come back |
| Everything | | All of them |

**Search** looks at names, zones and nearby landmarks. It respects the kind chosen under Show. `/ports WORDS` searches all kinds.

**Favorites, Recent, Mine:** right-click a place to make it a favorite, which gives it a gold star. Recent holds the last 40 places that you went to.

## Going and sending

| Button | What it does |
|---|---|
| Go there | Takes you to the picked place |
| Send target | Sends the player you have selected there |
| Send target's group | Sends that player's whole group |
| Go back to where I was | Returns you to where you stood before the last teleport. The same as `/ports back` |

`/ports 45 60` takes you to those coordinates on the map of the zone you are in.

## Your own places

Type a name under **Save where I stand as** and press **Save**. The server stores the spot under that name, for every GM. Letters and digits are kept, spaces and signs are left out. Your places are listed under Mine, and **Delete** removes one from the server after a second click within 4 seconds. Places that you did not save yourself cannot be deleted here.

## On the world map

With `/ports pins` the places appear as blue dots on the world map, favorites in gold. Click a dot to go there at once. It works on zone maps that QuestFinder or RareFinder knows, so one of these two addons is needed.

## Options

| Option | At first | What it does |
|---|---|---|
| Show places on the world map | off | The same as `/ports pins`, and a switch in the menu of MapLayers |

## What it saves

Favorites, recent places, the list of places that you saved, the map switch and the place of the window, for all characters of the account together.

## Limitations

- **Your account needs GM rights.** Without them the server may treat the command as ordinary text, and players near you can read it.
- **Players can be sent to saved places only,** not to doorways and graveyards. The server's command for other players takes a name, not coordinates.
- **A click on the map teleports at once.** There is no question. Switch the dots off if that happens by accident.
- **Dungeons can refuse you,** or start a new copy of the instance. Turning on GM mode first helps.
- **Places that other people saved** on your server are not in the list, because the addon cannot ask for them.
- **Zones are named after the nearest landmark.** A place close to a border can be listed next door.
- **English names,** as they are stored on the server.
