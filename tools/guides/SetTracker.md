SetTracker lists every armor set of the game, 408 in all, with what you own of each, which bonuses are active and where the missing pieces come from. It answers both "what is my next set?" and "where did the gloves drop again?" without leaving the game.

![A mage's sets at the left, the pieces of the chosen one at the right](in-game/settracker)

## Getting started

1. Type `/sets`. The sets of your class are listed, the highest item level first.
2. Click a set. Its bonuses and pieces appear at the right.
3. Open your bank once, so that pieces in there count as well.

To find a set by name, type for example `/sets bloodfang`. That searches the sets of all classes.

## The list of sets

Each line shows the name in its quality color, item level, needed level and your progress. "3/5" is yellow while the set is incomplete and green once it is complete.

**Show** chooses which sets are listed: those of your class, those you have started, or all. **Order** sorts them by highest or lowest item level, by name, or with the most complete first. The box at the top right searches by the name of the set.

## The chosen set

**Bonuses.** A green number means that the bonus is active, because you wear enough pieces. A few sets need a profession for their bonuses, and a line says so.

**Pieces.** For each one you see the slot and where it comes from: the boss and dungeon, the vendor and place, the quest, or the profession that makes it. A green H marks pieces from heroic difficulty. At the right is "worn", "yours" for a piece in your bags or bank, or the item level if you do not have it.

Point at a piece for its tooltip. Shift-click links it in chat and Ctrl-click tries it on.

## How pieces are counted

Many sets exist in several versions, for example item level 251, 264 and 277. They are listed together, and any version counts for its slot. Two versions of the same helmet count as one piece, just as the game counts them for the bonus.

## What it saves

Only the place of the window. Your progress is read from your gear and bags whenever the window is open.

## Limitations

- **This character only.** Pieces that your other characters own are not counted. AltTracker shows those.
- **The bank counts after you have opened it.** Before that the game does not know what is in it.
- **Bonus texts load late.** They are part of an item's tooltip, which the game asks the server for. Until then you see the name of the bonus. It tries again for about 4 seconds, and clicking the set starts over.
- **English names and places.** The texts of the bonuses are in your game's language.
- **Your side only.** Pieces for the other faction are left out.
- **Places match AzerothCore** and this repository's loot lists. Custom loot of your server is not included.
