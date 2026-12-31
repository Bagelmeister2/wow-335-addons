TrainerPlan is a shopping list for your trainers. It compares what they teach with what you know, and shows what you can learn now, what comes with the next levels, what it costs, and who the nearest trainer is. So you know before the trip whether it is worth it and whether your gold is enough.

![A mage of level 55 with four spells to learn](in-game/trainerplan)

## Getting started

1. Type `/train`. The spells that your class trainer has for you right now are listed.
2. Click a trainer at the right to see the place on the map.
3. Open each of your profession windows once. The game shows your recipes to an addon only while that window is open.

## What the list shows

**Trainer** switches between your class, riding, and each profession that you have. `/train mining` does the same from the chat line.

**Show** has four settings:

| Setting | What is listed |
|---|---|
| Now | What you can learn at once |
| Next 10 levels | That, and what your next 10 levels bring. For professions, what the next 50 skill points bring |
| Everything left | All that you do not know yet |
| All | The known ones as well, in gray, and further ranks of talents that you do not have |

Each line has the price, the level, and the skill for professions. "now, after another" means that you must learn an earlier rank first, which the same trainer teaches. "needs" and a name in red marks a further rank of a talent that you have not chosen.

If you know a higher rank of a spell, the lower ones count as known. Point at a line for the spell's tooltip, or shift-click it to link it.

## What it costs

At the top right you see the number and price of everything you can learn now, your gold, the price of all that is left, and the same for each of the next six levels that bring something. A red note tells you when your gold is not enough.

## Trainers

All trainers for the chosen subject on your side, the nearest first, with the zone, the coordinates and the distance in yards. Trainers on another continent come last with "far away". Click one to open the map with a mark on it.

## At a new level

When you gain a level, a line in your chat window says how many new spells your class trainer has and what they cost.

## Options

| Option | At first | What it does |
|---|---|---|
| Tell me at a new level what I can learn | on | The same as `/train tell` |

## What it saves

The switch and the place of the window are shared by all characters. The recipes that it has seen are kept for each character.

## Limitations

- **Prices are before the discount** that a good reputation gives you.
- **Recipes need an open window.** Until you have opened a profession window once, every recipe counts as unknown. A red line reminds you.
- **Only what trainers teach.** Recipes from vendors, drops and quests are not listed. ProfessionLedger and CraftFinder have those.
- **Further ranks of talents** appear once you have the talent. The addon does not guess which ones you will choose.
- **The distance is a straight line.** It ignores mountains and water, and it needs a zone map, so inside a dungeon all trainers are "far away".
- **Professions need an English client,** because they are matched by their English name. Class spells work in any language.
- **It takes over a word.** `/train` is also an emote of the game, the train whistle. With TrainerPlan it opens this window.
- **Prices and levels match AzerothCore.** Changes on your server are not included.
