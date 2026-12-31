CraftFinder is a book of all 3,502 crafting recipes of the game. For each one it shows the materials, the skill, the place where you have to stand and, above all, where to learn it: from which trainer, vendor, enemy or quest. It works for professions that you do not have as well, so you can see what a profession offers before you take it.

![All professions, before a recipe is picked](in-game/craftfinder)
![A search for Arcanite Bar, with the Arcanite Reaper picked](craftfinder_recipe)

## Getting started

1. Open each of your profession windows once, on each character. The game shows your recipes to an addon only then. A line in chat says how many were added.
2. Type `/craft`, or `/craft arcanite` to search.
3. Click a recipe. Materials and sources appear at the right.

## Finding a recipe

**The search box** looks at the names of recipes, of what they make and of their materials. All words must fit. So "arcanite" finds Arcanite Reaper as well as every recipe that needs an Arcanite Bar.

**The list at the left** limits it to one profession: Alchemy, Blacksmithing, Cooking, Enchanting, Engineering, First Aid, Inscription, Jewelcrafting, Leatherworking, Mining, Runeforging or Tailoring.

**Show** has four settings: All, Can make now, Known, and Not known.

In the list, a green plus marks a recipe that you know. A blue number such as "x2" says how often the materials in your bags are enough for it. The number at the right is the skill it needs, in the color it would have for you: red for too high, then orange, yellow, green and gray.

Shift-click a recipe to link it in chat.

## The details

- **Materials** with an icon, and how many you have and need. Green is enough, red is not.
- **Profession and skill,** with the skill at which the recipe turns yellow, green and gray.
- **Stand at, Tool, Cooldown and Also needs,** where they apply: an anvil, a hammer, a day of waiting, a reputation.
- **Trainer cost,** and whether you know it already.
- **Where to learn it:** trainers, vendors with place and price, enemies with their chance, quests, and discoveries.

**Follow the materials.** Left-click a material to see how to make it, right-click to see everything that uses it. The list at the left then shows only those recipes until you search or choose a profession.

## On tooltips

![The two lines that CraftFinder adds](craftfinder_tooltip)

**Crafted with** names the profession and skill if the item can be made. **Used in** says how many recipes need it. MatFinder lists those recipes by name.

## Options

| Option | At first | What it does |
|---|---|---|
| Add crafting lines to item tooltips | on | The same as `/craft tips` |

The page under Interface, AddOns also has buttons to open and center the window.

## What it saves

The option and the place of the window are shared by all characters. Known recipes are kept for each character. `/craft forget` clears them, for example after you have given up a profession.

## Limitations

- **Can make now looks at materials only.** It lists every recipe that your bags are enough for, whether you know it or not. MatFinder has a filter that asks for both.
- **Bags only.** What is in your bank is not counted.
- **A filtered profession window hides recipes.** If you search in the game's profession window or have closed one of its sections, CraftFinder does not see the rest. Clear the search and open all sections once.
- **Known recipes stay known.** If you unlearn a profession, use `/craft forget`.
- **English names.** Recipes, materials and places are in English in every client.
- **Sources match AzerothCore** as of 28 December 2026. Custom recipes, vendors and drops of your server are not included. Recipes that nobody can learn there are left out.
