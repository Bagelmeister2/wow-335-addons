TempoBars replaces the plain cast bar of the game with a set of framed bars. They show your own cast with the delay to the server, the cast of your target, the global cooldown, and a bar for each ability that is on cooldown. Use it to time your next spell, to interrupt at the right moment, and to see at a glance what comes back when.

![The bars in the game](in-game/tempobars)

![Target cast (gray, cannot be interrupted), your cast with its red delay zone, the global cooldown and the cooldowns](tempobars)

## Getting started

1. The bars work from the first login. `/tempo` opens the options.
2. Press **Show sample bars** to see all of them for up to 15 seconds.
3. Tick **Unlock to move the bars** and drag the three blue boxes. Right-click a box to lock them again.

## Your cast bar

It shows the icon and name of the spell and the time left, for example "1.2 / 2.5". Casts fill up, channeled spells run down. When a cast is done the bar turns green, and red when it fails or is interrupted.

**The red zone at the end** is the delay between you and the server, measured for this cast. The server is already done when the bar reaches it, so that is when you can start the next spell. The delay in milliseconds is below the time. With 100 ms on a cast of 3 seconds the zone is 3.3% of the bar. If a cast could not be timed, the game's own reading is used.

**When you are hit** while casting, the time that was added is shown in red, for example "+0.5".

## Tick marks

![Channeled spells with a line for each tick](tempobars_ticks)

Lines on channeled spells show when each tick lands, so that you do not cut off the last one. Passed ticks fade. They work for 18 class spells, such as Mind Flay, Blizzard, Arcane Missiles, Drain Soul and Tranquility, and for bandages. Haste, and the time that you lose when you are hit, are taken into account. They also appear for a player that you have targeted.

## The cast of your target

The second bar shows what your target is casting. It turns gray when the cast cannot be interrupted.

## The global cooldown

A thin bar under your cast bar runs for as long as the global cooldown lasts. A cooldown of 1.5 seconds or less is taken for it.

## Cooldown bars

Each ability and each worn item that is on cooldown gets a bar, soonest first. The color goes from red to green as it comes back. Abilities that share a cooldown, such as the shocks of a shaman, share one bar. Rune recharges of death knights are left out.

The bars stack downward when they are in the upper half of the screen and upward in the lower half, so that all of them fit. You can also choose the direction.

## Themes

![Royal Gold, Frostforged, Felfire, Dragonfire and Moonlit Grove](tempobars_themes)

There are five themes with metal frames and gems, and a plain one. The art was drawn for this addon.

## Options

| Option | At first | Range |
|---|---|---|
| Theme | Royal Gold | 6 themes |
| Width | 275 | 100 to 600 |
| Height of your cast bar | 29 | 16 to 60, the other bars follow |
| Scale | 1 | 0.5 to 3 |
| Most cooldown bars | 8 | 1 to 30 |
| Shortest cooldown shown | 3 seconds | 2 to 120 on the page, up to 600 by command |
| Cooldown bars stack | Auto | Auto, Down, Up |
| Target cast bar, global cooldown bar, cooldown bars | on | |
| Latency time | on | |
| Tick marks on channeled spells | on | |
| Hide the default cast bar | on | |
| Click sounds on this page | on | |

**Reset positions** puts the bars back in their places. **Cancel** undoes the changes of this visit, except for bars that you have dragged.

## With other addons

If ReadyWatch is installed, its sound for a ready cooldown can be switched here too. `/tempo sound` turns all sounds of both on or off.

## What it saves

Everything on the options page and the places of the bars, for all characters of the account together.

## Limitations

- **Your target only.** There is no bar for your focus, your party or your pet.
- **Pet abilities and items in your bags** get no cooldown bar. Only spells from your book and worn items do.
- **Tick marks need a known spell.** A few set bonuses make Evocation or Arcane Missiles longer, and the addon does not know them, so those marks can be slightly off. Channels of enemies that are not players have no marks.
- **The game's cast bar** comes back only after `/tempo blizzard` and `/reload`.
- **The delay is a measurement of the past.** It says how long the server took to answer this time, not how long it will take next time.
