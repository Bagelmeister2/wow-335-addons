ReadyWatch writes on your action buttons how long each ability still needs. You no longer have to guess from the dark sweep or move the mouse over a button. When a longer cooldown ends, a sound tells you.

![The numbers on an action bar](in-game/readywatch)

## Getting started

There is nothing to set up. Use an ability, and the number appears on its button. `/rwatch` opens the options.

## The numbers

| Time left | Color | How it is written |
|---|---|---|
| One hour or more | White | `2h` |
| One minute or more | White | `3:20` |
| Under a minute | Gold | `45` |
| Under 5 seconds | Red | `4`, and tenths below 3 seconds, `1.8` |

The size follows the size of the button, and longer texts are smaller so that they fit. "Number size" changes it from 50 to 160 percent. Four fonts of the game are available: Arial, Skurri, Morpheus and Friz.

They appear on the bars of the game, with the pet bar, the stance bar and the totem bar, and on those of Bartender4 and Dominos. The global cooldown gets no number, and neither does the recharge of a death knight's runes.

## When something is ready

A sound plays when a cooldown ends that was at least 8 seconds long. You can change this limit between 2 and 3,600 seconds, or up to 300 with the slider. If you like, the icon of the ability also pops up in the middle of the screen with its name. Trinkets and other worn items with a use effect count as well.

## The icon row

![The pop-up and the icon row, which are off at first](readywatch_icons)
![The options page](readywatch_options)

Besides the numbers, ReadyWatch can show a separate row of icons for the longer cooldowns, soonest first. Turn it on with `/rwatch icons`.

- **Moving:** `/rwatch unlock`, drag the bar, then `/rwatch lock`.
- **Pinning:** a pinned spell or item is always in the row, in front, also when it is ready. While the row is unlocked, drop a spell or an item on it. Or type `/rwatch pin` and its name.
- **Only pins:** with "Fill the icon row automatically" off, the row holds only what you have pinned. The sound and the pop-up then also follow only your pins.

`/rwatch list` numbers the pins, and `/rwatch unpin` with the name or number removes one.

## Options

| Option | At first | Range |
|---|---|---|
| Numbers on the action buttons | on | |
| Sound when a longer cooldown is ready | on | |
| Pop-up when a longer cooldown is ready | off | |
| Separate row of cooldown icons | off | |
| Fill the icon row automatically | on | |
| Font | Arial | Arial, Skurri, Morpheus, Friz |
| Number size | 100 percent | 50 to 160 |
| Longer means at least | 8 seconds | 2 to 300 on the page, up to 3,600 by command |
| Icon size | 36 | 16 to 96 |
| Icons in a row | 8 | 1 to 24 |

**Cancel** puts back everything that you changed since the page opened. Pins are not affected.

## With other addons

TempoBars can show the same cooldowns as bars. Its options page has a switch for the sound of ReadyWatch, and `/tempo sound` turns the sounds of both on and off.

## What it saves

All settings and pins, for each character separately.

## Limitations

- **OmniCC comes first.** If it is installed, ReadyWatch adds no numbers, so that you do not see two on each button. The sound, pop-up and icon row still work.
- **Other bar addons may not work.** Only the game's own bars, Bartender4 and Dominos are recognized.
- **The abilities of your pet** get numbers on the pet bar, but no sound, pop-up or icon.
- **Items in your bags** get a sound or an icon only if you pin them.
- **Without the Arial font file,** some clients use the standard font of the game.
