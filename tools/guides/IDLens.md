IDLens shows the numbers of creatures and quests. A server's database, its commands and most websites know a creature by its NPC ID and a quest by its quest ID, while the game shows only names. IDLens puts both where you already look: the tooltip of the creature and the title of the quest.

![In the game: the tooltip of a creature with its NPC ID](in-game/idlens)

![Quest IDs when you point at a quest and in the quest's title. The quests are made-up samples](idlens_quest)

## NPC IDs

Point at a creature, vehicle or vendor. The tooltip gets a line **NPC ID**. Corpses work too. To get the number as text, target the creature and type `/idlens target`.

The ID is part of the number that the game gives to every creature. It is `0xTTTTEEEEEECCCCCC` in hexadecimal: the type, then the NPC ID, then a counter for the single creature. In `0xF1300030390004D2` the middle part is `003039`, which is 12345. On AzerothCore this is the column `entry` of the table `creature_template`.

Players have no NPC ID. Pets carry their own pet number in that place, so no line is shown for them.

## Quest IDs

- **Quest log:** point at a quest in the list for its title and ID. The title on the right side ends with the ID in brackets.
- **Talking to a quest giver:** the title ends with the ID while you accept a quest, while you are asked for the items, and when you turn it in.
- **Chat:** click a quest link and the tooltip shows the ID.
- **All at once:** `/idlens quests` prints every quest in your log with its ID.

On AzerothCore the ID is the column `ID` of the table `quest_template`, and the number for `.quest add` and `.quest complete`.

## Options

`/idlens npc` and `/idlens quest` switch the two parts off and on. Both are on at first. There is no options page. The settings are the same for all characters of the account.

## Limitations

- **Quests that are offered for the first time may show no ID.** Whether the 3.3.5 client tells an addon that number has not been confirmed. If it does not, the ID appears once the quest is in your log.
- **Two quests with the same title** in your log can be mixed up while you turn one of them in, because the title is all there is to go by.
- **Closed headers hide quests.** `/idlens quests` lists only what is visible in the log. Open the headers first.
- **Creatures and quests only.** ItemCode, SpellCode and ObjectCode do the same for items, spells and objects.
