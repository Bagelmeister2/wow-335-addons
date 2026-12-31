EventBoard is a calendar for everything that comes and goes: holidays, battleground weeks, fishing contests, arena seasons and the many small events that nobody announces. It lists 182 events, says what is running now and what is next, and names the vendors and quests that each one brings.

![On now, with the time that each event has left](in-game/eventboard)
![Winter Veil, with its dates, visitors and quests](eventboard_now)

## Getting started

1. Type `/events` to see what is on now.
2. Click an event for its dates, the people it brings and its quests.
3. Right-click an event to make it a favorite. You get a message and a sound 10 minutes before it starts.

## The lists

| List | What it shows |
|---|---|
| On now | Everything that is running, with the time left |
| Coming up | Holidays, battleground weeks and contests of the next 60 days |
| Favorites | What you have marked, with a gold star |
| Holidays, Battlegrounds, Contests, Small events, Arena seasons, Story events | All events of that kind, running ones first, then the next to come |

A green text means that the event is on. A gold one starts within a day. "by GM or script" marks events without a schedule.

**Search** finds events and quests by name, or an event by its number. `/events brewfest` does the same from the chat line.

## One event

At the right you see how long it lasts and how often it returns, when it ends, and its next three starts. Under **Who comes** are the vendors and quest givers with their zones, and under **Quests** every quest that belongs to it. Turn the mouse wheel when there is more than fits. Click a quest to open it in QuestFinder, if you have that addon.

## When you log in

A few seconds after login a line in chat names the holidays and battleground weeks that are on, with the time left. `/events login` turns it off.

## For Game Masters

**Ask server** sends `.event activelist` and reads the answer. For the next 10 minutes the list follows what the server says instead of the schedule, and shows "started by hand" or "not running" where the two differ.

**Start** and **Stop** act on the picked event for everybody on the server. Each needs a second click within 4 seconds. EventBoard then asks the server again to check the result.

## Where the times come from

Times follow the server's clock and AzerothCore's schedule. The dates of the holidays were printed by AzerothCore's own calendar code and reach through 2030, so they match what the server works out itself.

## Options

| Option | At first | What it does |
|---|---|---|
| Name the holidays that are on when I log in | on | The same as `/events login` |

## What it saves

Your favorites, the switch and the place of the window, for all characters of the account together.

## Limitations

- **Holidays are shown from midnight.** The exact hour is in a file of the game that the addon does not have. A holiday can start or end some hours earlier or later.
- **Daylight saving time** can move timed events by an hour.
- **Changes on your server are unknown** until a GM asks. Events that were started by hand, switched off or given other dates still follow the schedule for everybody else.
- **Setting up counts as well.** For the Darkmoon Faire and Brewfest the days of building up follow notes in AzerothCore's code, and may differ on your server.
- **Reminders need you online.** They appear in your chat window, not outside the game.
- **The schedule is AzerothCore's as of 28 December 2026.** Older versions used fixed dates.
- **English names** for events, people and quests.
