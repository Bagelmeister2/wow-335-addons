# Macros and slash commands

How to put the addons on buttons: what a macro is, macros to copy, and every command of every addon.
For the 3.3.5a client. There is a [PDF of this guide](pdf/Macros-Guide.pdf), too.

- [Make your first macro](#make-your-first-macro)
- [The rules](#the-rules)
- [Macros to copy](#macros-to-copy)
- [On and off switches](#on-and-off-switches)
- [Every command](#every-command)
- [If a macro does not work](#if-a-macro-does-not-work)

## Make your first macro

A macro is a button that types for you. Anything you can type in chat, such as `/meter`, can go into one.

Type `/macro` to open this window. The numbers and arrows in the pictures belong to the steps below them.

![The macro window after pressing New, with the steps 1 to 5](screenshots/macros/new-macro.png)

1. Pick a tab: **General Macros** for all your characters, or the one with your character's name.
2. Press **New**. A second window opens on the right.
3. Type a name of up to 16 characters.
4. Pick an icon. The question mark takes the icon of the spell in the macro.
5. Press **Okay**. It stays gray until there is a name and an icon.

![The macro window with a macro in it, with the steps 6 and 7](screenshots/macros/macro-window.png)

6. Type the commands into the large box. The one in the picture opens Atlas. For your first own macro, type `/meter`.
7. Drag the icon from the top of the window to an action bar.

Click the button: FightMeter disappears. Click it again: it is back. It uses the key of the action bar button that it is on.

![FightMeter in the game](screenshots/in-game/fightmeter.png)

*FightMeter, which this button shows and hides.*

## The rules

| | Limit |
|---|---|
| Macros for all characters | 36 |
| Macros for one character | 18 |
| Length of a macro | 255 characters, with spaces and line breaks |
| Length of its name | 16 characters |

- **One command on each line.** They run from top to bottom, all with one click.
- **A switch turns over.** The same command turns something on and off again. Two switches in one macro only move together if they start out the same.
- **`/stopmacro` ends the macro early** if its condition is true. This is how you make an addon command wait for something:

| Line | The rest runs only |
|---|---|
| `/stopmacro [combat]` | out of combat |
| `/stopmacro [nocombat]` | in combat |
| `/stopmacro [nomod:shift]` | while you hold Shift |
| `/stopmacro [nogroup]` | in a group |

- **Conditions do not work on the addon commands themselves.** `/meter [combat] report` does not work, because only the game's own commands, such as `/cast`, read the brackets.
- **`/run` runs a line of Lua.** It can choose between commands, as in the macros below.

## Macros to copy

Copy the text into the large box. Change the names to your own.

### Several things with one click

**Before a pull.** Starts a ready check and shows the last fight, but never in combat.

```text
/stopmacro [combat]
/pullcheck ready
/meter fight
```

![PullCheck in the game](screenshots/in-game/pullcheck.png)

*PullCheck shows who is missing what. Only the group's leader, or an assistant in a raid, can start a ready check.*

**Tell the group.** Reports your meter to the party or raid, and who is not prepared.

```text
/meter report
/pullcheck tell
```

**Clean tooltips.** Turns the extra tooltip lines off, and on again.

```text
/mats tips
/craft tips
/bossloot tips
/shop tips
/gear tips
/alts tips
```

**All ID numbers.** For GMs: item, spell, object, NPC and quest IDs.

```text
/itemcode toggle
/spellcode toggle
/objectcode toggle
/idlens npc
/idlens quest
```

**Gathering.** Ore and herbs on the map, on and off.

```text
/lode toggle
/bloom toggle
```

### One button, several uses

**FightMeter.** Click to show or hide it, Shift-click to report, Ctrl-click for the graph.

```text
/run local m=IsShiftKeyDown() and "report" or IsControlKeyDown() and "graph" or "" SlashCmdList.FIGHTMETER(m)
```

**Damage or healing.** Shift-click shows healing, a normal click damage.

```text
/meter damage
/stopmacro [nomod:shift]
/meter healing
```

**Next measurement.** Each click goes on to the next one in the list.

```text
/run local t={"damage","healing","taken","deaths"} MyM=(MyM or 0)%#t+1 SlashCmdList.FIGHTMETER(t[MyM])
```

### Really on, really off

**Move the bars.** The first click unlocks TempoBars, ReadyWatch and KickWatch, the next one locks all three.

```text
/run MyU=not MyU local c=MyU and "unlock" or "lock" for _,a in ipairs{"TEMPOBARS","READYWATCH","KICKWATCH"} do if SlashCmdList[a] then SlashCmdList[a](c) end end
```

![TempoBars in the game](screenshots/in-game/tempobars.png)

*TempoBars. While unlocked, a right-click on a blue box locks them, too.*

**Quiet.** Sounds of TempoBars and ReadyWatch, on or off together.

```text
/tempo sound
```

![ReadyWatch in the game](screenshots/in-game/readywatch.png)

*ReadyWatch plays that sound. For its numbers use* `/rwatch numbers`.

### With what you point at or have targeted

**Interrupt.** Casts at your focus if you have one, or else at your target. Change the spell. KickWatch tells you when.

```text
#showtooltip Kick
/cast [target=focus,harm,nodead] Kick; Kick
```

**What is this used for?** Point at an item in your bags and press the macro's key.

```text
/run local _,l=GameTooltip:GetItem() if l then SlashCmdList.MATFINDER(l) end
```

**This boss.** Opens LootLedger with the name of your target.

```text
/run if UnitExists("target") then SlashCmdList.LOOTLEDGER(UnitName("target")) end
```

**This player** (GM). Opens PlayerCard for your target.

```text
/card
```

### The game's own switches

| What | Macro |
|---|---|
| Music | `/run Sound_ToggleMusic()` |
| Sound effects | `/run Sound_ToggleSound()` |
| Helm | `/run ShowHelm(not ShowingHelm())` |
| Cloak | `/run ShowCloak(not ShowingCloak())` |
| Reload the interface | `/reload` |

### GM commands

Commands with a dot go to the server through chat, so they need `/say` in front. Nobody hears them if your account has the rights.

```text
/say .gm on
```

**GM mode on and off** with one button:

```text
/run MyG=not MyG SendChatMessage(MyG and ".gm on" or ".gm off","SAY")
```

StaffPanel has buttons for all of them: `/staff`.

## On and off switches

Each of these turns over with every use, so a macro with only this line is an on and off button.

**Windows:** {{windows}} open their window and close it again.

{{switches}}

## Every command

Words in capitals stand for your own text: `/mats NAME` can be `/mats thorium bar`. For an item link, click into
the chat box after the command and Shift-click the item. In a macro, type the name or the item's number instead.

{{reference}}

TrainerPlan's `/train` takes the place of the game's train emote. Without TrainerPlan it whistles again.

## If a macro does not work

| What you see | Try this |
|---|---|
| "Type '/help' for a listing of a few commands" | The addon is not installed or is unticked in the AddOns list, or there is a typing mistake. |
| Nothing happens | A `/stopmacro` line may have ended it. Remove that line to find out. |
| The end is missing | It is over 255 characters. Make two macros. |
| Two switches work against each other | They started out differently. Type one of them once by hand. |
| A `/run` macro shows nothing | Type `/console scriptErrors 1`, try again and read the message. `/console scriptErrors 0` turns it off. |
| The icon is a question mark | Start the macro with `#showtooltip` and the name of a spell, or pick another icon. |

## Where the rules come from

The limits and the behavior of `/stopmacro`, `/run` and `/reload` were read in the 3.3.5a client's own interface files:
[Blizzard_MacroUI and ChatFrame.lua](https://github.com/wowgaming/3.3.5-interface-files). More on macros:
[Making a macro](https://warcraft.wiki.gg/wiki/HOWTO:_Make_a_Macro) and
[Macro conditionals](https://warcraft.wiki.gg/wiki/Macro_conditionals). Those pages also describe newer versions of the game.
