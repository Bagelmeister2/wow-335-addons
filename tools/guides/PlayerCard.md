PlayerCard shows a Game Master one player at a time: who they are, what they wear, what the server knows about them, and the commands that are needed most often, each on a button. It is made for the moment when a player asks for help and you do not want to look up commands.

![The card of a made-up player](playercard)

## Getting started

1. Select a player and type `/card`. For someone who is not near you, type `/card NAME`.
2. Read the card at the left.
3. Press what is needed at the right. The buttons work by name, so the player can be anywhere on the server.

## The card

At the top left are the name in the class color, level, race, class, guild with rank, health, and the average item level of the gear. This part needs the player as your target. Without that it says so, and the buttons still work.

**The server says** shows the answer to AzerothCore's command `.pinfo`: the account and what else the server tells about the character, one line each. Turn the mouse wheel when there are more than 13 lines, and point at a line that is cut off. **Refresh** asks again.

That answer holds the player's email and IP address. PlayerCard leaves those lines out, so that you can stream or share your screen. `/card private` shows them.

## The buttons

| Button | What it does |
|---|---|
| Go to | Takes you to the player |
| Bring here | Summons the player to you |
| Send back | Returns the player to where they were |
| Revive | Brings a dead player back to life |
| Repair gear | Repairs everything they wear |
| Clear cooldowns | Works only on your target, because the server's command takes no name |
| End combat | Takes the player out of combat |
| Freeze, Unfreeze | Holds the player in place, or lets them go |
| To their inn | Teleports the player to where their hearthstone is set |
| Reset talents | Gives all talent points back. Asks for a second click |
| Disconnect | Throws the player off the server. Asks for a second click |

## The fields

- **Level:** 1 to 80. Asks for a second click.
- **Gold:** 1 to 200,000, sent by mail with the title "A gift". Asks for a second click.
- **Place:** the name of a teleport without spaces, such as Dalaran. PortFinder lists all of them.
- **Message:** up to 200 letters, shown to that player alone.

Press Enter or the button next to the field. A second click has to come within 5 seconds.

## Recent players

The last 8 cards that you opened. Click a name to open it again. The box at the bottom left opens a card by name.

## Options

The page under Interface, AddOns has two switches and the buttons to open and center the window.

| Option | At first | What it does |
|---|---|---|
| Show email and IP address in the server's answer | off | The same as `/card private` |
| Open for the player I select, while the window is open | off | Each player that you target gets the card. The same as `/card follow` |

## What it saves

The recent players, the two switches and the place of the window, for all characters of the account together.

## Limitations

- **Your account needs GM rights,** and the server decides which commands it may use. Refusals appear in your chat window.
- **Built for AzerothCore.** The text of `.pinfo` comes from the server and is shown as it is.
- **Item level needs you close by.** The game lets you inspect a player only within a few steps. Further away the card says "too far away to inspect".
- **Items load one by one.** Until your game knows all items, the average says "still loading". Press Refresh a moment later.
- **It listens for 3 seconds.** Every system message in that time lands in the list, also one that has nothing to do with the player.
- **Freeze looks at your target first.** If you have a creature targeted, the server may freeze that instead.
- **Most buttons ask nothing.** Only level, gold, talents and disconnecting need a second click. Go to and Bring here act at once.
