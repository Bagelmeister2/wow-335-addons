SpellCode adds the spell's ID to the tooltips of spells, buffs and debuffs. The game shows only names, yet each rank of a spell and each effect that it leaves behind has a number of its own. You need that number for GM commands such as `.aura` and `.learn`, for the database, and to find out what exactly has hit you.

![In the game: the ID of a buff](in-game/spellcode)

## How to use it

Point at a spell. The tooltip gets a line **Spell ID**. It works in these places:

- your spellbook and action bars
- buffs and debuffs on you, your target, your focus, your pet and your group
- spell and recipe links that you click in chat

For text that you can read off or copy, there are three commands:

| Command | Answer |
|---|---|
| `/spellcode Frostbolt` | The ID of a spell that you know. A shift-clicked link works for any spell |
| `/spellcode 116` | The name and rank of the spell with that number |
| `/spellcode auras` | Every buff and debuff on your target with its ID, or on you when you have no target |

## Which ID you see

For a spell it is the ID of the exact rank in the tooltip. For a buff or debuff it is the ID of the effect itself. That can differ from the spell that was cast, since many spells leave their effect through a second spell. When you want to remove an effect with `.unaura`, the number on the buff is the right one.

## Options

`/spellcode toggle` switches the tooltip line off and on. It is on at first. There is no options page. The setting is the same for all characters of the account.

## Limitations

- **Typed names work only for spells that your character knows.** Use a link or the number for any other.
- **Some tooltips may stay without the line.** Talents, glyphs, the pet bar, the stance bar and totems use other functions of the game. Whether they show the ID was not confirmed for 3.3.5.
- **40 effects of each kind.** `/spellcode auras` reads up to 40 buffs and 40 debuffs, which is the game's own limit.
- **Spells only.** ItemCode, IDLens and ObjectCode do the same for items, creatures, quests and objects.
