MatFinder answers "can I throw this away?" and "what do I do with it?" for every crafting material. Point at one and the tooltip names the recipes that need it. Open the window and you see all of them, with what you are missing, what you can make right now and where to learn the rest.

![The materials in your bags at the left, the recipes for Thorium Bar at the right, and the details of one recipe below](matfinder)

## Getting started

1. Open each of your profession windows once. The game shows your recipes to an addon only then. Do this once for each character.
2. Point at a material in your bags, or type `/mats`.

## On tooltips

![The recipes for a material on its tooltip](matfinder_tooltip)

Under **Used for** you find how many recipes need the item, and the first five by name with their profession and skill. A green plus marks those that you know. They come first, then those of your professions, then the rest. You choose how many are listed, from 1 to 15.

The skill number has the color that the recipe would have for you: red means too high, orange, yellow and green are the usual chances to gain skill, gray gives none.

## The window

**In my bags** lists the materials that you carry, with their number and the professions that use them. **All materials** lists all 762. The search box looks through all of them by name.

Pick a material to see its recipes. There are three more ways: drop an item from your bags on the square at the top, shift-click an item while the cursor is in the search box, or type `/mats` and a shift-clicked item.

**The two buttons** narrow the list down to one profession, or to:

| Show | What is listed |
|---|---|
| All recipes | Everything that needs the material |
| My professions | Recipes of professions that this character has |
| Recipes I know | Those seen in your profession windows |
| I can make it now | Those you know and have all materials for |

Each line shows the profession and skill, how many of the material it takes, "known", and in blue how often your materials would be enough, such as "x3".

**Click** a recipe for its details below: every material with what you have and need, the forge or other place to stand at, the tool, the cooldown, and where to learn it.

**Right-click** a recipe to see what its result is used for in turn. That way you can follow Thorium Ore to Thorium Bar to the armor made from it. Such recipes say "used further". **Back** returns step by step.

**Shift-click** a recipe to link it in chat.

## Options

| Option | At first | What it does |
|---|---|---|
| Show the recipes on item tooltips | on | The same as `/mats tips` |
| On tooltips, only recipes of my professions | off | The same as `/mats mine` |
| Recipes on a tooltip | 5 | 1 to 15 |

## With other addons

MatFinder has the same 3,502 recipes as CraftFinder and does not need it. CraftFinder starts from a recipe, MatFinder from a material. ProfessionLedger shows where to collect a material.

## What it saves

The options and the place of the window are shared by all characters. Known recipes are kept for each character. `/mats forget` clears them.

## Limitations

- **Bags only.** What is in your bank is not counted.
- **Known recipes need an open window.** Until you have opened a profession window once, none of its recipes counts as known. Another player's linked window is ignored.
- **Tools are not materials.** A Blacksmith Hammer is named with the recipes that need it, but you cannot look up what it is used for.
- **Crafting only.** Quests, vendors and reputations that want an item are not shown. QuestFinder and RepPlanner have those.
- **English names.** Recipes, materials and places are in English in every client.
- **Data of AzerothCore.** Custom recipes of your server are not included.
