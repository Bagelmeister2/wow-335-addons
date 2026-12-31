StaffPanel puts every GM command of AzerothCore on a button: 665 commands in 24 categories, each with a short explanation. You do not have to remember how a command is spelled or in which order its values go. Pick it, fill in what it asks for, and press Run.

![My buttons: one click for the most common jobs](in-game/staffpanel)

## Getting started

1. Type `/staff`. **My buttons** opens with 28 ready-made ones.
2. Try one, for example **Fly on** or **My position**.
3. For anything else, choose a category at the left or type what you want into the search box, such as "teleport" or "repair".

## My buttons

They cover the common jobs: GM mode, flying, hiding, god mode, speed, going to the target or bringing it here, reviving, repairing, freezing, information about players, NPCs and objects nearby, tickets, and saving.

Buttons that act on a player use the one you have selected. Right-click a button to remove it. `/staff reset` brings back the original 28 and puts the window in the middle.

## Running any command

Pick a command in a category or from a search. The panel at the bottom shows its form and what it does.

![A category with one command picked and its values filled in](staffpanel_commands)

- **No values:** the command runs as soon as you click it.
- **On or off:** two buttons appear.
- **Values:** type them into the box and press Enter or **Run**. Values in brackets can be left out. **Target name** inserts the name of your target. Shift-click an item, spell or quest to insert its ID.

**Save button** adds the command with its values to My buttons. Write `%t` where the name of the selected player should go. `send money %t "Thanks" "Enjoy" 10g`, for example, becomes a button that works for anyone you select.

## Safety

Commands that delete something, or that stop or restart the server, ask first. A line in chat repeats what would be sent, and you have 4 seconds to click again. In the list they have the note "Asks for a second click". Canceling a restart never asks.

## Access levels

Each command shows who may use it by default: Player, Mod, GM or Admin. **Show up to** hides commands above your own level, so that the lists hold only what you can use. It also applies to searches.

## Options

The page under Interface, AddOns has buttons to open and center the window and to change **Show commands up to**. At first everything up to Admin is shown.

## What it saves

Your buttons, the access level and the place of the window, for all characters of the account together.

## Limitations

- **Your account decides.** The addon types the command, and the server refuses what your account may not do. It cannot give you rights.
- **Commands without rights can be heard.** If the server has `AllowPlayerCommands` turned off, a command from an account without rights is said aloud. Never type a password into the panel on such an account.
- **The levels are AzerothCore's defaults.** Your server may have changed them.
- **The list matches AzerothCore as of 28 December 2026.** Commands of modules and of other server software are missing. You can still type those in chat.
- **Answers appear in chat.** The panel does not read them. PlayerCard shows the answer about a player in a window.
- **255 letters** is the longest command that the game can send.
