FightMeter counts what happens in a fight and shows it: damage, healing, damage taken, and 22 further measurements such as deaths, interrupts, avoidable damage and how long effects were up. It covers you, your group and everybody's pets. A small meter shows the ranking while you fight, and a large window with a graph helps you to understand a fight afterwards.

![The small meter after a dungeon, sorted by healing](in-game/fightmeter)

## Getting started

1. Fight something. The small meter appears at login and fills by itself.
2. Point at a name for the spells behind the number. Click it for the graph.
3. Right-click the meter to measure something else.

The cross hides the meter, but it goes on counting. `/meter` brings it back.

## The small meter

Each bar shows the amount, the amount per second and the share of the group, in the color of the class. The line at the top names the fight, its length, and what the group does per second. Turn the mouse wheel when there are more names than fit.

| Part | What it does |
|---|---|
| First button | Chooses what to measure |
| Second button | Chooses the fight: the current one, one of the last 20, or everything in this instance. **Clear all numbers** is here too |
| Report | Writes the ranking to chat. Right-click to choose who gets it: party or raid, guild, say, your target by whisper, or only you |
| Graph | Opens the large window |
| Gear | Opens the options |
| Dotted corners | Drag to make the meter wider or longer |

Shift-click a name to report the spells of that player. Drag the meter anywhere, and lock it on the options page.

![A right-click opens the menu with everything it can measure](fightmeter_menu)

## The graph

![One player, by spell](fightmeter_player)

**Fights** at the left lists everything in this instance, everything outside, and the last 20 fights. Bosses are orange if they were killed and red if not. The boss fights are kept the longest.

**The graph** shows the amount per second over the fight, with one color for each of the five largest and gray for the rest. A skull marks a death. Point at a bar for the details. **Finer bars** shows single hits, **Wider bars** the shape of the fight. For a whole instance there is one bar for each fight.

**Done + taken** shows damage done upward and damage taken downward on the same scale.

![Damage done and taken in one graph](fightmeter_both)

**The two lists** below hold the players and what is behind the picked name. Click a player for that player's own graph, and **Show everyone** to go back. Point at a spell for hits, average, largest hit and critical hits.

## What it can measure

| Measurement | What it tells you |
|---|---|
| Damage, DPS | Amount, and amount per second |
| Damage taken | With the attacks and who made them |
| Avoidable damage | Only attacks that you have marked as avoidable. Right-click an attack under Taken to mark it, for all fights and characters |
| Friendly fire | Damage to your own group |
| Healing, Healing taken | Without what was wasted |
| Overhealing | Healing that landed on full health |
| Absorbs | What shields such as Power Word: Shield took |
| Deaths | The last 10 seconds before each death, with every hit and heal and the health |
| DoT, HoT and effect uptime | For how much of the fight an effect was up on at least one target |
| Activity | For how much of the fight a player was doing something. An action counts as 3 seconds, or until its cast is over |
| Interrupts and dispels | Also the enemy casts that got through |
| Dispels, Dispelled | What a player removed, and what was removed from that player |
| Crowd control broken | Who broke it, and with what |
| Resurrections | Who brought back whom |
| Misses | Missed, dodged, parried and more, in percent of the attacks, with a hint on which rating helps |
| Mana, energy, rage and runic power gained | From spells and effects |
| Personal bests | Your best damage and healing on each boss you killed in an instance, for each character |

![What hit a player before a death](fightmeter_deaths)
![How long each effect was up](fightmeter_uptime)

## How DPS is worked out

There are two ways, and `/meter recount` switches between them.

- **Like Recount (at first):** the total is divided by the time that the player was active. Each action adds the time since the one before, but at most 3.5 seconds. Someone who stops hitting keeps a high number. Pets have a time of their own, and the longest one counts.
- **Fight time:** the total is divided by the length of the fight, the same for everyone. This is lower, and better for comparing players. The meter then says "fight time" in orange.

Damage and healing taken always use the length of the fight. Point at a name for the math: the total, the seconds it is divided by, and the result. A fight ends when nobody in the group is in combat.

*Example: 60,000 damage in a fight of 60 seconds, 40 of them active, is 1,500 per second like Recount and 1,000 by fight time.*

## Options

| Option | At first | Range or command |
|---|---|---|
| Show the small meter | on | `/meter` |
| Lock the small meter in place | off | `/meter lock` |
| Count time like Recount | on | `/meter recount` |
| Count outside of dungeons | on | `/meter outside` |
| Count in dungeons and raids | on | `/meter dungeons` |
| Count in battlegrounds and arenas | on | `/meter pvp` |
| Keep only boss fights in the list | off | `/meter bossonly` |
| Ask to clear the numbers when you join a group | off | `/meter askgroup` |
| Players shown | 6 | 3 to 15 |
| Width | 260 | 220 to 600 |
| Size | 100 percent | 60 to 180 |
| Lines in a report | 5 | 3 to 15 |
| Report to | party or raid | also party, guild, say |

## What it saves

The numbers, fights and options, for each character. Which attacks are avoidable and your personal bests are kept for the whole account. A `/reload` in the middle of a fight keeps what was counted up to then, as one fight.

## Limitations

- **It counts what your game hears.** The combat log reaches only a certain distance. Players far away from you are counted too low.
- **Other meters differ a little,** because each decides for itself when a fight begins and ends. For numbers like Recount's, leave "Count time like Recount" on. Recount drops fights shorter than 3 seconds from its list, FightMeter keeps them.
- **Absorbs are an estimate.** The log says how much was absorbed, but not by whose shield. Absorbs are not part of healing.
- **A cast that got through** is counted only if someone in the group had that enemy targeted. Otherwise the game does not say whether it could have been interrupted.
- **The health before a death** is what your game last knew, which can be a moment old.
- **Power gained leaves out** normal regeneration, and rage from hitting and being hit.
- **A boss is recognized** when somebody in your group targets it. If nobody does, the fight is named after the enemy that took the most damage.
- **An instance keeps no timeline.** Its graph has one bar for each fight, for the last 60 fights.
- **Overkill counts.** Damage includes the part that went beyond an enemy's last health.
- **Personal bests** always use the length of the fight. Bosses that give up instead of dying set none.
- **Only one instance is kept.** Entering another one starts new numbers.

## Known problem

The list **More measurements** in the graph window is longer than the window. Its lower part hangs over the bottom edge. All measurements can also be chosen by right-clicking the small meter or with a command.
