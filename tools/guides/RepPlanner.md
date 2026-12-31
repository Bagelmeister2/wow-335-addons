RepPlanner tells you how to reach the next rank with a faction. The game shows a bar and leaves the rest to websites. RepPlanner lists everything that raises your standing, enemies and quests, and works out how many kills or turn-ins are left at your server's rate.

![The Exodar: every quest that still gives reputation, and how often it is needed](in-game/repplanner)

## Getting started

1. Type `/rep` and click a faction at the left, or type `/rep argent dawn`.
2. Press the **Goal** button until it shows the rank you want.
3. Read the list from the top. "+250 x 153" means 250 reputation each, 153 times until the goal.

If your server gives more reputation than the original game, set the rate once with `/rep rate 3` or on the options page.

## The window

**At the left** are all factions of your side and the neutral ones, those you have met first, with your rank in its color. Factions that you have not met are gray. The box at the top right searches them by name.

**At the top right** are the bar with your exact standing, the goal, how much is left, and how much the one-time quests give together that you have not done.

The **Goal** button goes through Friendly, Honored, Revered and Exalted. It applies to all factions.

**The list** shows what helps, in this order and with the largest gain first:

| Color | What it is | What the line says |
|---|---|---|
| White | Enemies to kill | Where they are, the reputation for each, and how many you need |
| Blue | Quests you can repeat | Daily, weekly, monthly or repeatable, the zone, the level, and how often |
| Yellow | Quests you can do once | The zone and the level. Those you have done are left out |

Many enemies stop giving reputation at a certain rank. The line says so, for example "stops at the end of Honored", and the number of kills counts only up to there.

If a faction has a tabard, a line tells you that wearing it in level 80 dungeons makes every kill there count.

Click a quest to open it in QuestFinder, if you have that addon.

## Options

| Option | At first | What it does |
|---|---|---|
| Only list factions I have met | off | Hides the gray ones. The same as `/rep known` |
| My server's reputation rate | 1 | 1 to 10 with the slider. `/rep rate` takes any number up to 100, such as 1.5 |

## How the numbers are made

Times needed = reputation left divided by the reputation of each, rounded up. The reputation of each is AzerothCore's value times your server's rate, and 10% more for humans because of their racial bonus Diplomacy.

## What it saves

The goal, the rate, the switch and the place of the window, for all characters of the account together. Your standing is read afresh each time you open the window.

## Limitations

- **Low levels give less.** Enemies and quests far below your level give less reputation than shown. The addon shows the full value.
- **Shared reputation is not counted.** Some quests raise a city by 250 and the other cities of your side a little. Only the main gain is listed.
- **English clients only.** Factions are matched by their English name. In another language your standing stays empty.
- **One rate for everything.** Servers with different rates for quests and kills need you to choose one of them.
- **Items that you hand in are listed as quests.** It does not know how many of them you carry.
- **Completed quests come from the server.** The list is asked for when you open the window. Until the answer arrives, finished quests are still shown.
- **Custom factions and changed values** of your server are not included.
