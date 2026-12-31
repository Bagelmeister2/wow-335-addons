KickWatch puts a large cast bar in the middle of your screen whenever the enemy you watch starts to cast, and tells you whether you can stop that cast right now. The game's own bars are small and do not know whether your interrupt is ready. This one does the comparing for you: green means press it, orange means wait, gray means do not try.

![The bar during /kw test, on a mage](in-game/kickwatch)

## Getting started

1. Type `/kw test` to see the bar for 4 seconds.
2. Type `/kw unlock`, drag it to where you look during a fight, then type `/kw lock`.
3. Set the enemy caster as your focus with `/focus`. KickWatch then watches it while you target something else.
4. Make a macro that interrupts your focus, for example `/cast [target=focus,harm,nodead] Kick; Kick`. The addon cannot press the button for you.

## What the bar shows

- **Top line:** who is casting, and what.
- **Bar:** how far the cast has come, with the seconds that are left. A cast fills the bar, a channel empties it.
- **Bottom line:** what you can do about it, in the same color as the bar.

| Color | Text | Meaning |
|---|---|---|
| Green | Kick now! | Your interrupt is ready |
| Green | Bash (stun) now! | Ready, but it is a stun and works only on enemies that can be stunned |
| Green | Can be interrupted | Your character knows no interrupt, but someone else can stop it |
| Orange | Kick in 1.4 | It will be ready before the cast ends |
| Orange | Kick not ready (6 s) | It will not be ready in time |
| Gray | Cannot be interrupted | The enemy is immune to interrupts during this cast |

## Which enemy it watches

Your focus comes first. When it is casting, the bar belongs to it. When it is not, or when you have no focus, the bar shows the cast of your target. Friendly units are ignored. Turn off the target with `/kw target` when you only want to see the focus.

## Which interrupts it knows

It looks through the ones of your class that your character has learned, and shows the one that is ready first. The global cooldown is not counted.

| Class | Interrupts |
|---|---|
| Death knight | Mind Freeze, Strangulate |
| Druid | Feral Charge (bear), Bash (stun) |
| Hunter | Silencing Shot |
| Mage | Counterspell |
| Paladin | Hammer of Justice (stun) |
| Priest | Silence |
| Rogue | Kick |
| Shaman | Wind Shear |
| Warlock | Spell Lock of the felhunter |
| Warrior | Pummel, Shield Bash |

## Sound and group message

A raid warning sound plays once at the start of each cast that you could stop in time. It stays silent when the cast is immune or your interrupt comes too late.

With the group message on, your party or raid reads a line such as "Interrupted Defias Pillager's Fireball" after each interrupt by you or your pet. It is off at first.

## Options

`/kw` opens the page under Interface, AddOns.

| Option | At first | What it does |
|---|---|---|
| Watch my target when I have no focus casting | on | Off: only the focus is watched |
| Sound when I can interrupt | on | The sound described above |
| Tell my group what I interrupted | off | The message in party or raid chat |
| Size | 100 | 50 to 200 percent |
| Test, Move the bar | | The same as `/kw test` and `/kw unlock` |

## What it saves

The switches, the size and the place of the bar, for all characters of the account together.

## Limitations

- **It cannot interrupt for you.** The game does not let an addon cast. Use a key or a macro.
- **It knows the cooldown, not the rest.** Range, line of sight, rage, energy, mana, stance and form are not checked. Pummel can read "now!" while you stand too far away.
- **Stuns do not work on bosses.** Bash and Hammer of Justice are offered to druids and paladins because they stop ordinary enemies. Bosses are immune to them.
- **Racial abilities and items are not included,** such as Arcane Torrent and War Stomp. Neither are the interrupts of other players.
- **Two enemies, one bar.** A cast of your target is not shown while your focus is casting. Other enemies are not watched at all.
