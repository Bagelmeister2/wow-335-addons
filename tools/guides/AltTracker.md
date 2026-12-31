AltTracker answers questions about characters you are not playing. How much gold do they have together? Who holds the Wool Cloth? Which of them is already locked to Naxxramas this week? The game shows this only for the character you are logged in to. AltTracker writes it down while you play each character, and shows it on all the others.

## Getting started

1. Log in to every character once. Its gold, bags, worn items, professions and lockouts are recorded within a second.
2. Open the bank of each character once. The bank can be read only while it is open, and until then the character is listed with "Bank not seen yet".
3. Type `/alts` on any character of the realm.

## The window

![The Characters tab, with four made-up characters](alttracker)

Four tabs switch what the list shows. The line at the bottom right always adds up the gold of all characters on the realm. Turn long lists with the arrow buttons or the mouse wheel.

### Characters

Every character of the realm, the one you are playing first and the others by level. Each line has the class icon, name in the class color, level, race, guild and gold. Below that you see when and where the character was last seen, how far it is to the next level and how much rested experience it has now.

Rested experience goes on growing while you are away, so AltTracker works it out: 5% of a level for every 8 hours in an inn or a city, a quarter of that anywhere else, and one and a half levels at most. Characters of level 80 have no such line.

### Items

Everything that all characters own together, best quality first. Each line shows the total and who has how many. Bags, bank and worn gear are counted. Shift-click an item to link it in chat, or Ctrl-click to try it on.

The box at the top right searches this list by name from whichever tab you are on. Every word must be part of the name, so "wool ban" finds the Wool Bandage.

### Professions

One line for each character with its professions in yellow, followed by Cooking, First Aid and Fishing. Each has the current skill and the highest one that the character's rank allows.

### Lockouts

Every dungeon and raid that a character is saved to, with the difficulty, the lockout ID and the time until the reset. A dragon marks raids and a key marks dungeons. Lockouts disappear from the list once they have run out.

## Item tooltips

Point at any item, in a bag, at a vendor or in a chat link, and its tooltip gets a line for each character that has it: "12 (bags 4, bank 8)". With two or more owners there is a line with the total as well. At most 6 characters are listed, but the total counts everybody.

## Options

The page under Interface, AddOns has buttons to open and center the window, and one switch.

| Option | At first | What it does |
|---|---|---|
| Show who owns an item in its tooltip | on | The tooltip lines described above. The same as `/alts tips` |

## What it saves

All characters of the account share one record, sorted by realm. It is updated half a second after your bags, gold, level, skills or zone change, and once more when you log out. `/alts forget NAME` removes a character that you deleted or renamed.

## Limitations

- **One realm at a time.** The window and the tooltips show the characters of the realm you are playing on. Characters of other realms are kept and show up when you play there.
- **Only what has been seen.** A character appears after its first login with the addon. Its bank appears after you opened it once, and shows what was in it at that time.
- **No mail, auctions or guild bank.** Items and gold on the way or in the guild bank are not counted. The game does not tell an addon about them unless you stand at the mailbox or bank.
- **Both factions are listed together.** They share the gold total, although gold cannot simply be moved between them.
- **Item names can be missing.** An item that your game has not loaded since the last start is listed as "Item" and its number, and cannot be found by name. Point at it once to load it.
- **It shows skills, not recipes.** CraftFinder marks the recipes of a character that you have played with it.

## Known problems

- The question before `/alts forget` removes a character says "Click again within 5 seconds", but you have to type the command again.
