ItemGiver finds any of the game's 39,289 items and gives it to a player. A Game Master normally needs the item's number, a website to look it up, and a long command. Here you type part of the name, pick the item from a list with icons and tooltips, and press a button.

![The list of weapons, with nothing picked yet](in-game/itemgiver)

## Getting started

1. Type `/give`, then a few words into the box at the top right, for example "epic plate head".
2. Click the item you want. Its details appear at the right.
3. Set **How many**, then press **Give to me**, **Give to target** or **Give to group**.

You can also type `/give` and shift-click an item into the chat line. The window then opens with that item picked.

## Finding items

**Search** looks through all items, whatever is chosen at the left. Each word has to be part of the name, the type or the slot. "sword two-hand" finds two-handed swords. A number finds the item with that ID.

These words stand for a quality: poor or gray, common or white, uncommon or green, rare or blue, epic or purple, legendary or orange, and heirloom. Items whose name starts with your first word are listed first.

**The list at the left** shows one kind at a time: Weapon, Armor, Container, Consumable, Trade Goods, Gem, Recipe, Quest and Other. Above them are your favorites and the last 40 items that you gave.

**The button above the list** hides lower qualities: Any quality, Green and better, Blue and better, Purple and better, or only Orange. It applies to searches as well.

Each line shows the item's ID, type, slot, item level and needed level. Point at it for the full tooltip. Shift-click links it in chat and Ctrl-click tries it on.

## Giving items

| Button | What it does |
|---|---|
| 1 stack | Sets the number to a full stack of the picked item |
| Give to me | Puts the items into your own bags |
| Give to target | The same for the player you have selected |
| Give to group | The same for you and every connected member of your party or raid. Asks for a second click |
| Take the last gift back | Removes what you gave last, from everybody who got it. Asks for a second click |
| Mail | Sends the item by letter to the name in the box, even when that player is offline |
| Add favorite | Keeps the item under Favorites. The same button removes it |
| Link in chat | Puts a link into the open chat line |

The commands always name the player. So a gift never lands with someone else because your target has changed.

## What it saves

Favorites, recent items, the quality filter and the place of the window, for all characters of the account together.

## Limitations

- **Your account needs GM rights.** The addon types the commands `.additem` and `.send items`, and the server decides whether your account may use them.
- **Built for AzerothCore.** Custom items of your server are not in the list. For those, type the command yourself.
- **Direct gifts need space.** The player has to be online and have room in the bags. Mail needs neither.
- **1 to 10,000 at a time,** and no more than 12 stacks in a letter. The addon tells you when it is too much for one.
- **At most 2,000 items are listed.** Weapon and Armor have more, so their last ones are missing until you search or filter by quality.
- **Only the last gift can be taken back,** only if it went into the bags and not by mail, and only until you log out or reload.
- **Taking back does not look inside.** If the player has used or sold the items, there is nothing left to remove.
- **English names.** The list is in English whatever language your game has.
