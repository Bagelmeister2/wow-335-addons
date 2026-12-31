StepOut shows a large warning when you stand in something that hurts, such as a void zone, a fire on the ground, a poison cloud or a whirlwind. In a busy fight it is easy to miss the first hits. The warning names what is hurting you, counts the hits and the damage, and goes away as soon as you are out.

![The warning after the third hit of a void zone](stepout)

## Getting started

1. Type `/stepout test` to see and hear the warning.
2. Type `/stepout unlock`, drag it where you want it, then type `/stepout lock`.
3. That is all. It works by itself from then on.

## What happens in a fight

With the first hit, the warning appears with the icon and name of the effect and the creature it came from. The words STEP OUT! pulse, the edge of the screen glows red and an alarm sounds. The sound repeats about every 2 seconds while you stay in.

Every further hit is added up: "3 hits, 9360 damage". Hits that you absorbed, resisted or were immune to count as hits with no damage, because you are still standing in it.

StepOut learns how often each effect hits. When the next hit does not come at the expected time, plus about half a second, it takes you for safe and removes the warning.

## What it warns about

**478 known effects.** Areas that a spell leaves on the ground, creatures nobody can fight that hurt everything around them, and whirlwinds, taken from the game's spell table and AzerothCore's scripts. Among them are Blizzard, Consecration, Death and Decay, Defile, Coldflame and Legion Flame, in all their sizes. Areas wider than 40 yards are left out, since you could not step out of them.

**Lava, slime and fire** that belong to the landscape. A switch turns these off.

**Your own additions.** `/stepout add NAME` adds an attack by its name in your game's language, for example `/stepout add Shadow Fissure`. `/stepout ignore NAME` stops the warning for one. `/stepout ignore` without a name takes the last thing that it warned about. The same command again undoes it, and `/stepout list` shows both lists.

**Guesses, if you want them.** With guessing on, StepOut also warns about an attack it does not know when that attack hits you three times at the same pace, and is neither a debuff on you nor damage over time.

## Options

`/stepout` opens the page under Interface, AddOns.

| Option | At first | What it does |
|---|---|---|
| Sound | on | The alarm. The warning still shows without it |
| Red edge around the screen | on | The glow that the game uses for low health |
| Warn about lava, slime and fire, too | on | Damage from the landscape |
| Also guess | off | Unknown attacks at a steady pace |
| Size | 100 | 50 to 200 percent |
| Test, Move the warning | | The same as `/stepout test` and `/stepout unlock` |

## What it saves

The switches, size, place and your two lists, for all characters of the account together.

## Limitations

- **The first hit always lands.** The game tells an addon what hit you, not where something lies on the ground. A warning before the first hit is not possible.
- **It cannot say which way is out,** for the same reason.
- **Sometimes you have to stay in.** A tank may have to stand in a whirlwind. Ignore that attack by name.
- **It takes a moment to notice that you are out.** Until it has seen two hits of an effect it waits about 2 seconds, and later as long as the usual gap between two hits plus 0.6 seconds.
- **Guessing makes mistakes.** A creature that casts the same spell on you at a steady pace can look like something on the ground. That is why it is off at first.
- **Only your own hits count.** It does not warn about effects near you, or about other players standing in one.
- **Custom effects of your server** are unknown until you add them by name.
