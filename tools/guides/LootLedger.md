LootLedger tells you what every boss can drop and how likely each item is. It covers 512 bosses in 78 dungeons, raids and other places from Classic to Wrath, with every difficulty kept apart. Use it to decide which dungeon is worth another run, to see before the pull what is at stake, or to find out where an item comes from.

![Zevrim Thornhoof in Dire Maul, with the drops and their chances](in-game/lootledger)

## Getting started

1. Type `/bossloot`. In a dungeon it opens at that place and difficulty. With a boss targeted it opens at that boss.
2. Otherwise choose Classic, TBC, Wrath or World at the top left, then a place, then a boss.
3. To find an item, type its name into the search box, or type `/bossloot` and shift-click the item.

## The window

**Places and bosses** are in the two lists at the left. Dungeons come first, then raids. World holds bosses that stand outside and other sources that belong to no dungeon.

**Difficulty** buttons appear above the drops when a boss has more than one: Normal, Heroic, 10, 25, 10 Heroic or 25 Heroic. Your choice is kept when you go to the next boss.

**The drops** are listed with icon, type, slot, item level and needed level. The percentage at the right is the chance to see at least one of the item when the boss dies. "x2.5" after a name is the average number when it drops in larger amounts. The gold of the boss is at the bottom right.

Two kinds of notes can follow:

- **Orange:** a condition for the drop, such as a hard mode or extra loot for leaving some enemies alive.
- **Blue:** who can use or loot it, such as one faction, a profession, or players on a quest.

**Show** hides lower qualities: Everything, Green and better, Blue and better, or Purple and better. Green and better is chosen at first, so white and gray items are hidden until you change it.

**Search** looks at items, bosses and places. You can type several words, for example an item together with its boss. Click a result to open that boss at the right difficulty.

Shift-click links an item in chat, Ctrl-click tries it on.

## On tooltips

![The likeliest source of an item, on its tooltip](lootledger_tooltip)

Every item that a boss drops gets up to three lines with the likeliest bosses, the difficulty and the chance. If there are more, a line says how many.

## Where the chances come from

They are worked out from AzerothCore's loot tables with the server's own rules for groups of items. A boss that drops two of ten items at equal odds shows 20% for each. It is the chance that the item appears, not the chance that you win it.

## Options

| Option | At first | What it does |
|---|---|---|
| Add drop lines to item tooltips | on | The same as `/bossloot tips` |

The page under Interface, AddOns also has buttons to open and center the window.

## With other addons

DungeonGuide shows green and better gear from the same data next to each boss's spells. BestInSlot tells you which of these items are upgrades for you.

## What it saves

The tooltip switch, the quality filter and the place of the window, for all characters of the account together.

## Limitations

- **Drop rates of 1 are assumed.** If your server has raised or changed its rates or loot tables, the chances differ. The data matches AzerothCore as of 28 December 2026.
- **Shared drops are left out.** Random green items, gray items and cloth that any enemy of that level can drop are not listed. The boss loot spreadsheet in the repository has them.
- **English names.** On another client the addon may not find the dungeon you are in. Targeting a boss works in every language.
- **Not who else drops it.** Items from ordinary enemies, vendors and quests are not covered. ShopFinder knows the vendors.
- **Icons can load late** for items that your game has never seen.
