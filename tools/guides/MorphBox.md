MorphBox lets a Game Master look like any creature in the game. It holds 20,975 looks with the names of the creatures that wear them, shows a picture of each, and types the command for you. Without it you need the display number of a creature, which the game shows nowhere.

![All looks, sorted by name](in-game/morphbox)

## Getting started

1. Type `/morph murloc` to search for murlocs, or `/morph` to browse.
2. Click a line. The picture at the right shows the creature. Drag it to turn it.
3. Press **Change the look**. **Back to normal** ends it, and so does `/morph reset`.

## Finding a look

- **Search:** each word has to be part of the name. A number finds a look or a creature with that number.
- **Kind:** Beast, Critter, Demon, Dragonkin, Elemental, Gas cloud, Giant, Humanoid, Mechanical, Mount, Undead or Other.
- **All looks, Favorites, Recent:** what the list shows. Right-click a line to make it a favorite, which marks it with a star. Recent keeps the last 30 that you used.
- **Surprise me:** picks one at random from whatever is listed now, so it respects your search and kind.

## Using a look

The line **Changes** says who will change: you, or your target if you have one selected.

| Button | What it does |
|---|---|
| Change the look | Gives you or your target the look of the creature |
| Back to normal | Restores the real look |
| Ride it | Puts you or your target on the creature as a mount |
| Get off | Ends the ride |
| Set size | From 0.1 to 10 times the normal size. Type 1 to go back |

## What it saves

Favorites, recent looks and the place of the window, for all characters of the account together.

## Limitations

- **Your account needs GM rights** for `.morph`, `.modify mount`, `.modify scale` and `.dismount`. The server refuses them otherwise.
- **Built for AzerothCore.** Other server software may name its commands differently.
- **One name for each look.** Many creatures share a look. It is listed under one of them, so search for a similar creature when a name brings nothing.
- **Not every look can be ridden well.** The rider can float or vanish inside the creature. The kind Mount holds those that were made for riding.
- **The picture takes a moment.** The game can only draw a creature it has data for, so the server is asked first. The addon tries four times within about 2 seconds. A creature that the server does not know stays empty.
- **Size stays when the look goes.** Back to normal does not reset the size. Set it to 1.
