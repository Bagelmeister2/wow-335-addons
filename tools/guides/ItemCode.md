ItemCode adds the item's ID to every item tooltip. The ID is the number that the server's database and commands use. You need it to give an item with a GM command, to change the item in the database, or to look it up on a website when several items share a name.

![The added line at the bottom of an item tooltip. The item is a made-up sample](itemcode)

## How to use it

Point at an item. The last line of the tooltip says **Item ID** and the number. This works in your bags and bank, on your character, at vendors, in the loot window, at the auction house and on quest rewards. It also works for links that you click in chat, and for the tooltips of your own gear that the game shows next to an item for comparison.

To get the ID as text, type `/itemcode` followed by a space, shift-click the item and press Enter. The answer appears in your chat window.

## With the server

The ID is the column `entry` of the table `item_template` in an AzerothCore database, and the number after the name in `.additem`. For example `.additem 6948` gives a Hearthstone.

ItemGiver lists all items with their IDs and gives them out without typing. IDLens, SpellCode and ObjectCode do the same as ItemCode for creatures, quests, spells and objects.

## Options

`/itemcode toggle` switches the tooltip line off and on. It is on at first. There is no options page. The setting is the same for all characters of the account.

## Limitations

- **Typed names work only for items your game has seen** since it last cleared its cache. Links and shift-clicked items always work.
- **Items only.** Spells, creatures, quests and objects need the other three addons.
- **The tooltip can grow long.** Other addons add lines of their own, and the ID stands wherever ItemCode's turn comes.
