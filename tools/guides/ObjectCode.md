ObjectCode shows the ID of game objects: chests, ore veins, herbs, doors, levers, signs and mailboxes. The other ID addons read the number from the game. For objects that is not possible, because the game tells an addon only the object's name. ObjectCode therefore looks the name up in a list, or asks the server when you are a Game Master.

![One ID belongs to this name](objectcode_exact)
![Five objects share this name](objectcode_shared)

## Getting started

The addon comes without a list of names, since that belongs to your server. Choose one of three ways to fill it:

1. **Export the names from your server.** This is the most complete way and includes custom objects. The steps are in `docs/object-names.md` in the repository: one query against the table `gameobject_template`, saved as `ObjectData.lua` in the addon's folder.
2. **Scan while you play.** With a GM account, type `/objectcode near`. Every object that the server names in its answer is learned and kept.
3. **Install pfQuest.** If that addon is present, its list of object names is used as well.

After that, point at an object. The tooltip gets a line **Object ID**.

## Exact or by name

Many objects share a name. There are dozens of different ones called "Chest", for example. When the name fits several, the line reads "Object ID (1 of 5)" and lists the first three numbers and how many more there are.

A scan narrows it down. For 60 seconds after `/objectcode near`, the tooltip uses only the objects that the server has just found around you. If only one of them has that name, you see its exact ID. After that the full list counts again.

`/objectcode target` asks the server for the nearest object and is the surest way to get one number.

## Commands in detail

- `/objectcode near 30` scans 30 yards around you. Without a number it is 10, and 100 is the most.
- `/objectcode Solid Chest` or `/objectcode 2850` looks up a name or a number.
- `/objectcode stats` says how many names are known, and how many of them came from scans.
- `/objectcode toggle` switches the tooltip line off and on. It is on at first.

## What it saves

The switch and the names learned from scans, for all characters of the account together. There is no options page.

## Limitations

- **No list, no numbers.** Until you have done one of the three steps above, tooltips stay as they are.
- **Scans need a GM account.** Without the rights the server does not run `.gobject near`. It may then appear as ordinary text that players near you can read.
- **Names must match.** An export in English does not help a German client, and the other way round. Lookups by name need the whole name.
- **Several IDs can remain,** even after a scan, when different objects with the same name stand close together.
- **Built for AzerothCore.** Scans read the wording of its answers. Other server software may write them differently.
