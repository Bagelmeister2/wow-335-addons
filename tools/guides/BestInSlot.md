BestInSlot answers one question: what is the best gear that you can get right now? It puts together a whole set for your class, role and level, with every gem and enchant, tells you where each piece comes from, and shows how far you are from it. It also finds the next upgrade for each slot, adds a line to item tooltips, and explains what every stat does for you.

![A Fury warrior getting ready for the Ruby Sanctum](bestinslot)

## Getting started

1. Type `/bis`. Your specialization is recognized from your talents. After a moment your character wears the best set.
2. Check the buttons at the top: role, spec, level, and the raid you are getting ready for.
3. Click a slot to see its other choices, or press **Where to go** for the places to visit first.
4. `/gear` opens the upgrades: the next step from what you wear today.

## Reading the window

At the left your own character wears the set. Drag to turn it. The slots around it show the item level, and a green check marks a piece that you already wear. The lines below compare the set with your gear:

- **Best set 5210, yours 4480: 86%:** the score of both. It has no meaning by itself, only the comparison counts.
- **Hit, defense and other goals:** green if reached, red if not, first for the set and then for you.
- **Item level,** and the raid for which yours is usual.
- Whether your own talents were counted or the usual ones of the spec.

Point at a slot for the item, its gems and enchant, and its source. Shift-click links it, Ctrl-click tries it on. **Right-click leaves it out,** and the set is built again without it. Use this for a piece that you cannot get or do not want. `/bis unskip` brings everything back.

## The choices at the top

![A click on a button opens all its choices](bestinslot_menu)

| Button | What it does |
|---|---|
| Role | Damage, Healing or Tank |
| Spec | The specializations of that role |
| Level | Your level, or a plan for 60, 70 or 80 |
| Getting ready for | At level 60, 70 and 80: the raid you want to enter. The set uses only what you can have before it, which is loot of earlier raids and other gear that was released by then |
| Raid size | At level 80: 10-player at first, with heroic or 25-player if you go there |
| Tier set | Any, or at least 2 or 4 pieces of a tier set, placed where they cost the least |
| Caps first | Reaches defense, hit and expertise before anything else. "Caps by value" weighs them like other stats |
| World drops | Rare items that any enemy can drop. Off at first, because you cannot plan for them |
| Guide | Follows the order of a stat guide. Off: uses built-in weights for each stat |

## The views at the right

**This slot** lists the choices for the picked slot, best first. The number says how much worse the whole set gets with that piece. Weapons of all kinds are compared, one-handers together with the best off hand.

**Whole set** lists all pieces with their sources.

**Totals** adds up every stat of the set, with gems, socket bonuses and enchants, and how far each goal or limit is reached. Point at a line for the reason behind it.

**Gems, enchants** names what to put on each piece and who sells or makes it. Those of a profession are used if you have it.

![The gems and enchants of a set](bestinslot_gems)

**Where to go** lists the dungeons, raids and vendors with the pieces that you miss, most pieces first. If you already have one of the three best pieces for a slot, the best one is listed below, under Optional upgrades.

**Upgrades** compares single pieces with what you wear, always at your own level. The percentage is what everything you wear gains together, so hit past the cap adds nothing. Choose the source (Small group at first, which leaves out raids) and how many levels ahead you want to look (Usable now at first). **Every slot** shows the best upgrade for each slot, the largest gain first.

![The best upgrade for each slot](bestinslot_upgrades)

**Priorities** shows the order of the guide for your spec and level, the goals in yellow, what the set reaches and what you have.

![The guide's order for a level 80 Fury warrior](bestinslot_priorities)

## On tooltips

Every item you point at gets a line with your spec and the change to what you wear, for example "+1.8%" in green. `/bis tips` switches it off.

## Stats and formulas

![The page with every rating, stat and chance](bestinslot_stats)

`/stats` opens a second page. It has four parts: **Ratings**, **Main stats**, **Your attacks** and **Attacks on you**. Each line has your own values and the formula behind them. Type a number into **If I add** to see what that much more would bring. You can choose another level, the enemy (from your own level to a raid boss), and whether you attack from behind or from the front.

## How a set is chosen

Each stat has a weight, and the score of a set is the sum. With the guide on, the weight follows from the order: each place counts 80% of the one before, and goals at the top count three times until they are reached. All slots are chosen together, because the best helmet depends on what the other pieces already give.

- **Your talents count.** Hit, expertise and defense from your own talents lower what you need from gear. For another spec, or a plan for later, the usual talents are taken.
- **Limits.** Haste and crit count less once more of them brings little, and block stops when every attack is avoided or blocked. Totals shows these limits.
- **Goals as this client has them.** The weapon skill of 308 that the guide asks for at level 60 counts as 8 expertise, because this client has weapon skill as expertise. Otherwise expertise does not count up to level 60. The health and armor goals of tanks at 60 are without buffs.
- **Gems** fill every socket, with the socket bonus where it pays. The meta gem is the usual one for damage, healing or tanking, and the other gems include the colors that it needs.
- **Hunters** are never offered weapons with spell power.
- **Trinkets** with an effect that comes and goes count with their average.
- **Original items.** With the module Individual Progression, items of level 60 and 70 have their old stats and sources. The addon asks the server and uses the right list. The window then says "Original level 60 and 70 items", and Naxxramas at level 60 is one of the raids.

**How good is the result?** The addon works out a score that no set can pass, and improves its own set toward it. In its tests with the guide off, the sets were on average within 0.1% of that limit, and 1.1% below it at worst. With the guide on the limit is less exact where several goals pull at once, and the worst case was 12.1% below it.

*Example: a priest at 80 needs 325 haste as a goal in the guide. Until the set has it, each point counts three times. After that it counts as in its next place on the list.*

## Options

| Option | At first | Command |
|---|---|---|
| Use crafted gear | on | `/bis crafted` |
| Use gear bought with emblems and tokens | on | `/bis tokens` |
| Use rare world drops | off | `/bis world` |
| Use gear that needs a PvP rank | off | `/bis ranks` |
| At level 60 and 70, only gear of that expansion | on | `/bis era` |
| Reach the caps first | on | `/bis caps` |
| Follow the stat priorities of the guide | on | `/bis guide` |
| Add how much better it is to item tooltips | on | `/bis tips` |

**For your own numbers:** `/bis weights` lists what each stat is worth. `/bis weight haste 90` changes one, and `/bis weights reset` takes it back. `/bis hit 3` sets the hit that comes from talents and group in place of what the addon reads. `/bis haste` and `/bis crit` do the same for the limits.

## With other addons

- **GearGuide and StatSmith** are part of BestInSlot now. Delete their folders, or two addons answer `/gear` and `/stats`. Weights that you set in GearGuide do not come along.
- **TalentPlanner** plans the talents, **LootLedger** has the full loot of each boss, and **DungeonGuide** its spells.

## What it saves

For each character: the spec, level, raid, raid size, tier choice, your own weights and the pieces you left out. For the account: the options and the place of the window.

## Limitations

- **It is not a simulation.** An order of stats is an estimate. A simulation of your own character can come to a somewhat different result.
- **Set bonuses and damage effects are not counted.** Force tier pieces with the button if a bonus matters to you. Many relics change a single spell and have no score.
- **Weapon speed** counts only where the guide asks for slow weapons, at level 60.
- **Some lists are missing.** The guide has none for a Blood death knight who deals damage. Death knights below 71 use the list for 80.
- **Two lists have gaps.** The one for Holy paladins at 80 leaves out spell power, and the one for Arms leaves out attack power, so these count less than you may want. Change that with `/bis weight`.
- **Spell hit at level 60:** the guide asks for 9% for mages and 5% for shadow priests. The game needs more, so some spells will miss.
- **Early at a level cap some goals are out of reach.** A tank at 60 gets 404 of the 440 defense before Molten Core. Tanks also often stay below the hit cap, because survival comes first.
- **Help from others** that lowers the hit you need, such as Misery, is not counted. Add it with `/bis hit`. The limits of haste, crit and block do count the usual help of a raid.
- **Talents that work only at times,** or for a single spell, do not change what a stat is worth.
- **Past a limit it is an estimate** what more haste or crit is worth.
- **On the page with the formulas,** the ratings needed are before talents, and dodge and parry count only the part from rating, defense and agility.
- **Specialties are unknown,** such as swordsmith. Crafted gear that binds to its maker is offered only if you have the profession.
- **Left out:** items with random stats or no known source, and the extra sockets of blacksmiths. PvP gear with resilience appears only under Upgrades.
- **Runes of death knights** are shown but have no score.
- **Release dates** come from the Classic servers of the last years. A few items that are not listed there go by their number.
