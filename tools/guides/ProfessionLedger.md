ProfessionLedger answers the question every crafter has: which recipes am I still missing, and where do I get them? It compares what you know with every recipe of your profession, tells you the trainer, vendor, drop or quest for each one, and adds up all the materials. It covers eight crafting professions, smelting, cooking and first aid.

It was made for servers with the module Individual Progression, where the game is opened step by step. It knows which step you have reached and leaves out what you cannot get yet.

![Tailoring at skill 150, with the materials beside it](professionledger)

## Getting started

1. Type `/pl`, or click the book at the minimap.
2. Press **Scan now**, once for each profession. It opens the profession window for a moment, because that is the only place where the game tells an addon what you know.
3. Click a recipe in the list to read where it comes from and what it needs.

From then on new recipes are noticed as you learn them. **Rescan** reads everything again.

## The recipe window

Your professions are the icons at the top. The line below says, for example, "Tailoring 150/225, 48 known of 96 available, 48 listed". The recipes that you do not know follow, sorted by skill, with the best source of each.

The number at the right is the skill needed. Red means too hard for you. Then come orange, yellow, green and gray, as in the game. A `~` marks an estimate, where the database names no skill.

The page for the picked recipe has:

- **Provides:** what it makes, with slot, item level and stats, or what the food, potion, gem or enchant does.
- **Where to get it:** trainers and vendors with place and price, drops with their chance, quests, reputation, discoveries. Places in your zone are green, and people there are listed first.
- **Materials:** what you have and what you need, counting bags and bank.
- Special tools and the specialization, if one is needed.

Shift-click links the item, Ctrl-click tries it on.

## Filters

| Filter | At first | What it does |
|---|---|---|
| Search | empty | Finds a recipe by its name, its effect or a material |
| My skill only | off | Hides recipes that need more skill than you have |
| Later tiers | off | Also lists recipes that open later on your server, with the tier in red |
| Unobtainable | off | Also lists recipes without any source for your character |

## The materials window

**Materials** at the bottom right opens and closes it. It adds up what is needed for one of each recipe in the list, and shows what you have in bags and bank. What you miss comes first. Click a material for its sources: zones for herbs and ore, creatures to skin or kill, vendors, fishing, disenchanting, prospecting and milling, and the recipes that use it.

- **Selected recipe only:** counts the picked recipe instead of the whole list.
- **Raw materials:** replaces bars, bolts and other crafted parts with what they are made from, in whole batches.

![One recipe, broken down to raw materials](professionledger_raw)

**Copy list** opens the whole list as text, with sources and materials. Press Ctrl+C to copy it.

## Progression tiers

Individual Progression has 18 tiers, from Molten Core to the end of Wrath. The addon reads yours from the quests that the server has marked as done. At level 61 and higher it assumes at least tier 8, and at 71 and higher tier 13. The tier is shown at the top right. `/pl tier 8` sets it by hand for this character, and `/pl tier auto` goes back.

The module also has an optional patch for the game that brings back the old materials of some recipes. The addon notices it. `/pl reagents stock` or `patched` overrides that.

## What it saves

Known recipes and a tier set by hand are kept for each character. Filters, window places, the reagent choice and the minimap button are kept for the account. Drag the button around the minimap to move it.

## Limitations

- **Made for Individual Progression.** On another AzerothCore server some sources differ. Use `/pl tier 18` there to see all of them.
- **A scan is needed** for each profession, or the list also shows recipes that you already know.
- **65 recipes have no source** in the database. They are hidden until you tick Unobtainable. Some may be taught by a script.
- **Your server's own changes** are not known, and neither are the optional SQL files of the module.
- **Herbalism, skinning and fishing** have no page, because they have no recipes. Mining is there for smelting.
- **Places are in English.** Names of items and recipes appear in the language of your game once it knows them. The green mark for your zone needs an English client.
- **It has its own look** and no page under Interface, AddOns. All settings are in the window or are commands.
