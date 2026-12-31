ShopFinder knows what every vendor sells: 2,018 vendors in 90 zones, cities and dungeons, with 37,845 items for sale. It answers two questions. What does this vendor have? And who sells the thing I need, how far away and for how much?

![The vendor of Dire Maul, with a pattern that is limited to one](in-game/shopfinder)

## Getting started

1. Type `/shop`. It opens at the vendor you are talking to or have targeted, or else at your zone.
2. To find an item, type its name into the search box and click it in the results. You get every vendor who sells it.
3. Or type `/shop` and shift-click an item into the chat line.

## The window

**The six buttons** at the top left choose a region: Cities, East for the Eastern Kingdoms, Kalimdor, Outland, Northrend and Other. Other holds dungeons, ships and vendors who are not always there.

**The two lists** show the zones and the vendors in the chosen zone with their titles. Turn the mouse wheel over the vendors when there are more than 26.

**The goods** show icon, price and stack size, for example "25c for 5", and the level you need. An orange note means limited stock: "only 1, restocks every 2.5 hours".

**Click an item** to list everybody who sells it. Vendors in your own zone come first, in green. Then click a vendor to see the rest of the goods.

**Show** has four settings: Everything, Limited stock, Gold only, and Special currency.

**Search** finds items, vendors, titles and places. Items are listed before vendors.

Shift-click links an item in chat, Ctrl-click tries it on.

## Special prices

Some goods cost honor, arena points, emblems or tokens. The server does not store these prices, they are part of the game itself, so the built-in list says only "Special". When you open such a vendor, ShopFinder reads the prices and keeps them. One visit fills in the same price at all other vendors who use it, and all your characters can see it. `/shop forget` clears what was recorded.

## On tooltips

![A bag with a single vendor](shopfinder_tooltip)

Every item that a vendor sells gets a line with the number of vendors and the price. With three or fewer, their names and zones follow.

## Options

| Option | At first | What it does |
|---|---|---|
| Add vendor lines to item tooltips | on | The same as `/shop tips` |

## What it saves

The recorded prices, the tooltip switch and the place of the window, for all characters of the account together.

## Limitations

- **Prices are before discounts.** A good reputation makes many vendors cheaper.
- **It does not know factions.** A vendor of the other side is listed like any other.
- **The landmark is a rough guide.** "near" names the closest graveyard, not a street.
- **Some vendors come and go.** Those who appear only during an event are mostly under Other, in "Not always there". EventBoard shows when an event is on.
- **English names.** On another client the addon may not find your zone. Targeting a vendor works in every language.
- **No marks on the map.** It names the place. MapLayers marks repair vendors and other services.
- **Data of AzerothCore** as of 28 December 2026. Vendors and prices that your server has changed are not included.
