PullCheck looks over your group before a boss fight and lists what is not ready: who is dead, away or low on mana, who misses a buff that someone in the group could cast, who has not eaten, and whose gear is about to break. It opens by itself when you need it and closes when the fight starts.

![A dungeon group in the game. The red reasons are serious, the orange ones are small](in-game/pullcheck)

## Getting started

1. Join a group and type `/pullcheck`, or simply target the boss.
2. Read the list from the top. The players with the most problems come first.
3. Press **Tell the group** to post the serious ones, and **Ready check** when they are fixed.

## The window

The line at the top says how many players are ready. A player counts as ready when nothing red is listed. Below it is one line for each player, refreshed once a second. Point at a line to read all reasons in a tooltip when they do not fit. The window shows 10 players. In a raid, turn the mouse wheel over the list for the rest.

### Serious problems, in red

| Text | When it appears |
|---|---|
| offline, dead | The player is disconnected or dead. Nothing else is checked then |
| far away | Out of the range that the game reports for group members, about 40 yards |
| health 60% | Below 85% |
| mana 50% | Below 75%, for classes with mana while they show a mana bar |
| no Fortitude, no Mark of the Wild | Missed by everybody |
| no Intellect, no Spirit | Missed by classes with mana only |
| no a blessing | Not one of Kings, Might, Wisdom or Sanctuary |
| gear at 20% | The lowest item is below 35% durability |

### Small problems, in orange

- **Intellect ends soon:** a buff of the table above ends within 2 minutes.
- **no food:** the buff Well Fed is missing.
- **no flask, only one elixir:** no flask, and not a battle elixir together with a guardian elixir. This check is off at first.

A buff is only missed when someone in the group can cast it: a living, connected player of the right class and level. Without a priest nobody is told that Fortitude is missing. It does not matter whether the single or the group version of a buff was cast.

## Ready check

The button starts the game's own ready check. While it runs, the top line counts the answers and the seconds, and each player has "ready", "not ready" or "waiting" at the right. The result is written to your chat window at the end, with the names of those who said no or did not answer.

If you may not start one, the window says why: you are alone, you are not the party leader, or you are neither raid leader nor assistant. If the server does not react within 3 seconds, it says that too. Some servers switch ready checks off in battlegrounds.

## Tell the group

Posts one line in party or raid chat for each player with a serious problem, such as "PullCheck: Misha: no Mark of the Wild". After 5 lines it only says how many more there are. Small problems are not posted. If everybody is ready, it says that.

## Options

| Option | At first | What it does |
|---|---|---|
| Open on a ready check | on | Whoever starts it |
| Open when I target a boss | on | A raid boss or an enemy whose level shows as a skull. Once for each boss, and not in combat |
| Look for food buffs | on | |
| Look for flasks and elixirs | off | |

They are on the page under Interface, AddOns, which also has buttons to open and center the window.

## What it saves

The four switches and the place of the window, for all characters of the account together.

## Limitations

- **Durability of others needs PullCheck on their side.** The game does not show it to you. Copies of the addon tell each other over a hidden group message, at most every 10 seconds. Players without the addon get no durability line.
- **Players out of sight cannot be checked.** For someone in another part of the dungeon you only see "far away". Buffs, health and mana are left out.
- **Shouts, auras, totems, seals and poisons are not checked.** Neither are class buffs that you cast only on yourself.
- **Any blessing will do.** It does not check whether a player has the best one.
- **Answers to a ready check are shown only to the leader and to raid assistants.** That is a rule of the game.
- **Talents are not read.** A priest of level 30 is expected to know Divine Spirit.
