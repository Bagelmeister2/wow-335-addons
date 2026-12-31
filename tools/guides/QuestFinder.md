QuestFinder knows where quests start, what they ask for and where they end: 8,775 quests in all. It marks on the world map what you can pick up and turn in, shades the area where each quest in your log is done, and explains every quest chain.

![The quests of Dire Maul. The page at the right explains the signs until you pick a quest](in-game/questfinder)

## Getting started

1. Open the world map. A yellow **!** is a quest you can start now, a **?** is one you can turn in.
2. Colored areas show where to do the quests in your log. Point at one for the quest and your progress.
3. Type `/quests` for the list of your zone. With the quest log open, it opens at the quest you have picked there.

## On the map

![Shaded areas, one color for each quest](questfinder_areas)

**Marks** appear only for quests that you can do: your level, race and class fit, and the quest before it is done. Easy quests that give little experience are left out until you turn on "Also mark low-level quests". Point at a mark for the names.

**Areas** exist for 3,947 quests. Each quest has its own color. An area disappears when that objective is complete. A small circle is an objective at one single spot. If a quest is not in your log, pick it in the window to see its area.

**Stars** mark the objectives of the quest that is picked in the window.

## The window

![One quest, with its start, its goals and its chain](questfinder_list)

Choose a region, then a zone. The quests are sorted by level.

| Sign | Meaning |
|---|---|
| Gold ! | You can start it now |
| Gold ? | Ready to turn in |
| Gray ? | In your quest log |
| Gray name, "done" | Finished |
| Dull red name | Not for your race or class |

**Show** has All quests, Can do now, and Not done yet.

**Search** finds a quest by its name, its number or the person who gives it. Or type `/quests` and shift-click a quest link.

## One quest

The page at the right shows the level needed, the side, and any class, reputation or event that the quest asks for. Then come who starts it, what to do and where, who ends it, which quest comes first, and what it leads to. Click a place to see it on the map. Click another quest to open it, which lets you follow a chain from start to end. Turn the mouse wheel when there is more.

## For Game Masters

Right-click a place to write the command to go there into the chat line. Nothing is sent until you press Enter.

## Options

| Option | At first | What it does |
|---|---|---|
| Show quest marks on the world map | on | The same as `/quests pins` |
| Also mark low-level quests | off | The same as `/quests low` |
| Shade where to do the quests in your log | on | The same as `/quests areas` |

## With other addons

EventBoard, DungeonGuide and other addons open their quests here with a click. MapLayers has switches for the marks and the areas.

## What it saves

The options and the place of the window, for all characters of the account together. What you have finished is asked from the server each time you log in, so it is right for each character.

It can also learn the edges of a map from the quest givers you talk to. That is needed only for maps that were added to your server. `/quests forget` clears what it learned.

## Limitations

- **Some conditions are not checked.** Reputation, professions and a few unusual requirements are shown but not compared with your character, so a quest can be marked too early.
- **Event quests are never marked as available.** They are listed with the name of the event.
- **1,098 quests have no known start,** for example those that begin with an item or a script. You can still search for them.
- **Stars are the middle of an area,** with up to four places for each objective. The shaded area is more exact.
- **No areas in dungeons and battlegrounds,** and none for quests that only send you to somebody.
- **Collapsed headings hide quests.** A quest under a closed heading of your quest log is not seen as active.
- **Marks are on the world map only,** not on the minimap, and there is no arrow that leads you.
- **English names,** and quests of AzerothCore. Quests that were added to your server are not included.
