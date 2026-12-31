PartyPins lets you write notes on the world map that your group or guild can read. Mark where to meet, where the rare was, or where the quest item hides, and everyone with the addon sees the same mark on their own map.

![Westfall with four notes, one of them being changed](partypins_map)

## Getting started

1. Open the world map on a zone, hold Ctrl and click the spot.
2. Type a few words, choose one of the eight icons, and pick who should see it.
3. Press Enter or **Save**. Your group gets a line in chat and a sound.

To mark the place where you stand, type `/pins here` and your text. It uses the icon and the readers that you chose last.

## Who sees a note

| Setting | Who gets it |
|---|---|
| My group | Everybody in your party or raid who has the addon |
| My guild | Every guild member who has the addon |
| Only me | Nobody else |

People who were not there get the note later. When you join a group or log in with your guild online, both sides exchange their notes, so that everybody has the same ones. Removed notes disappear for the others too.

Only you can change or remove your own notes, from any character on your account.

## On the map

Point at a mark to read the note, who wrote it, when, and its coordinates. Click one of your own to change or remove it. Right-click somebody else's to hide it from your map. `/pins unhide` brings hidden notes back the next time their owners are online with you.

## The list

![All notes, newest first](partypins_list)

`/pins` lists every note, newest first. Click one to see it on the map. Right-click your own to remove it, with a second click within 5 seconds, or somebody else's to hide it. **Show** has All notes, This zone, My notes and From others. The search box looks at text, writer and zone. **Pin where I am** starts a note at your position.

## Options

| Option | At first | What it does |
|---|---|---|
| Show notes on the world map | on | The same as `/pins shown`, and "Group notes" in the menu of MapLayers |
| Tell me when somebody leaves a note | on | The line in chat and the sound. The same as `/pins alert` |
| Also take notes from my guild | on | Turn it off if your guild writes too many. The same as `/pins guild` |

## What it saves

All notes, yours and those you received, are kept for each realm and shared by your characters. `/pins clear` removes the notes of other players from your side. It asks first: type the command again within 5 seconds. The options, and the icon and readers you used last, are kept for the account.

## Limitations

- **Everybody needs the addon.** Others see nothing at all, not even a message in chat.
- **A group note goes to every group.** It is not tied to the people of today. Anybody you group with later gets it as well. Remove it, or set it to "Only me", when that is not what you want.
- **Notes travel only while both are online** in the same group or guild. There is no mailbox in between.
- **60 notes for each player** with up to 120 letters, and 600 from everybody together.
- **Nothing is sent in battlegrounds,** because your group there consists of strangers.
- **Players on your ignore list** cannot send you notes.
- **Zone maps and dungeon floors only.** You cannot mark a spot on the map of a continent. A dungeon's map opens only while you are inside.
- **Servers can block it.** AzerothCore passes on addon messages unless `AddonChannel` is set to 0.
