EventHost is a control panel for a Game Master who runs a small event: a race, a boss for fun, a quiz or a raffle. Without it you type the same command again and again, once for each player. With it you check the players in a list, press one button, and the addon types the commands. It also makes announcements, counts down, picks winners and mails the prizes.

![A made-up event with five players](eventhost)

## Getting started

1. Type `/host`.
2. Fill the list at the left with **Add my group**, or type names into the box below it. Several names can be separated by spaces or commas.
3. Choose under **Talk to** who should read your messages.
4. Bring everybody over, talk, count down, and give out the prizes at the end.

## The list of players

Everybody you add is checked at first, which shows as a green plus. The buttons on the right act on the players who are checked.

- **Click** a name to check or uncheck it.
- **Right-click** to make a player a winner, or to take that away.
- **Shift-click** to remove a player from the list.
- **Clear list** empties it after a second click.

The list stays until you clear it, also after you log out.

## Everyone who is checked

| Button | What it does to each of them |
|---|---|
| Bring here | Summons the player to you. Asks for a second click |
| Send back | Returns the player to where they were. Asks for a second click |
| Revive | Brings a dead player back to life |
| Repair gear | Repairs everything they wear |
| Freeze, Unfreeze | Holds a player in place, or lets them go. Freeze asks for a second click |
| End combat | Takes the player out of combat |
| Invite | Invites the player to your group. This is the game's own invitation, not a GM command |

A second click has to come within 5 seconds. The question appears in your chat window and says how many players are meant.

## Talking and counting down

The box takes up to 200 letters. Press Enter or **Say** to send it. **Talk to** decides where your text, the countdown and the winner appear:

- **Whole server:** a line in everybody's chat window.
- **Middle of the screen:** large text on everybody's screen.
- **My group:** party chat, or a raid warning if you lead the raid or are an assistant. This is chosen at first.

**Count from 5, 10, 30 or 60** starts a countdown. To keep the chat readable it speaks only at 60, 30, 10, 5, 4, 3, 2 and 1, and ends with "Go!".

## Picking a winner

**Roll-off** asks everybody to type `/roll` and listens for 20 seconds. Only rolls from 1 to 100 count, and only the first one of each player. The highest wins. With a tie, all of them are announced and marked.

Only players who are checked can win, and with nobody checked the roll-off does not start. If somebody else rolls, your chat window says who it was. That roll counts if you add or check the player before the time is up. If nobody on the list rolled, there is no winner.

**Random winner** draws one of the checked players at once.

The winner is announced, and marked in the list with "Winner".

## Prizes

Shift-click an item into the box, or type its ID, and say how many. You can add gold, or send gold alone. **To the winner** mails it to everybody marked as a winner, **To everyone** to all who are checked. Both ask for a second click that repeats what goes to whom.

Prizes go by mail, titled "Event prize", so that full bags and players who are offline are no problem. You can send up to 100,000 gold at a time, and from 1 to 1,000 of an item, but no more than 12 stacks, because a letter holds no more. That is 12 swords, or 240 of something that stacks to 20. For more, EventHost tells you the highest number that fits and sends nothing.

For an item that your game has not seen yet, up to 12 always go. For more, EventHost asks the server about the item and tells you to try again in a few seconds.

## Stop everything

This button, or `/host stop`, ends a countdown or roll-off and throws away the commands that are still waiting. Commands go out one every 0.35 seconds, because the server blocks a chat that is too fast. For 40 players that takes 14 seconds.

## What it saves

The list of players, the channel and the place of the window, for all characters of the account together.

## Limitations

- **Your account needs GM rights.** The addon only types commands. The server decides what each account may do, and refuses the rest.
- **Built for AzerothCore.** Other server software may name its commands differently.
- **Names only, no checks.** It does not know whether a player exists or is online. The server's answer appears in your chat window.
- **Freeze looks at your target first.** If you have a creature targeted, the server may freeze that instead. Clear your target.
- **Rolls are read from your own chat.** You see the rolls of your group and of players near you, not those of the whole server.
- **Unique items can be refused.** The server sends nobody more of a unique item than a player may own, and EventHost does not check this. The server's answer appears in your chat window.
