# BestInSlot: stat priorities, changes and tests

## 2.0.0: one addon

GearGuide and StatSmith are part of BestInSlot. **Delete the folders `GearGuide` and `StatSmith` from your AddOns folder**, or two
addons answer `/gear` and `/stats`. BestInSlot says so at login if they are still on. Weights you set in GearGuide don't come along.

| Before | Now |
|---|---|
| GearGuide, `/gear` | The view **Upgrades**, `/gear` or `/bis upgrades`. Its filters, levels ahead, best of each slot and tooltip line are there |
| `/gear weight`, `/gear weights` | The same as `/bis weight` and `/bis weights`: one set of weights for everything |
| StatSmith, `/stats` | The page **Stats and formulas**, `/stats` or `/bis stats` |

Upgrades are better than GearGuide's in three ways: the caps count, so hit past its goal adds nothing. The number is what everything you wear
gains, not the piece alone. A one-hander is compared with your two-hander together with the best off hand.

## 2.0.4: no caster weapons for hunters

Hunters are never offered weapons with spell power or damage of one school. Before, Talon of the Tempest could win on its crit, hit and
sockets. It holds for the best set, Upgrades and the tooltip line. Armor, jewelry, gems and enchants are chosen by their other stats as
before. (2.0.3 left those out too.)

## 2.0.2: druid attack power, and crafted gear in a plan

- **Attack power in druid forms** was counted for everyone on servers with the original items. A hunter at 70 got Feral Staff of Lashing for
  754 attack power that only druids in cat, bear or moonkin form have. It now counts for cats and bears only. 26 items have it, found by the
  name of their spell, "Attack Power - Feral".
- **Plans for a later level** count your professions as if you had the skill they need. A smith on the way to 70 sees Mooncleaver.
  At your own level the skill you have counts. The addon can't see a specialty: Mooncleaver also needs a Master Axesmith.

## 2.0.1: every kind of weapon

"This slot" listed only weapons of the group that the set uses. Staffs are a group of their own, because they have their own enchants, so
with a staff in the set a hunter, priest or druid saw nothing but staffs. The set itself was always chosen from every kind.

- The list has every kind that your class and spec can use. One-handers come with the best piece for the other hand.
- Up to 25 of each kind are listed, so that daggers leave room for polearms. The same in Upgrades.
- Hunters: axes, daggers, fist weapons, polearms, staves and swords. The game doesn't let them use maces. Thrown weapons are left out,
  because their shots need a bow, gun or crossbow.

## Stat priorities

The best set follows the lists of "BiS Addon Stat Priority Lists" (`tools/bis/stat-priorities.txt`), for level 60, 70 and 80. Levels between take
the next one. The view **Priorities** shows the order for your spec. **Guide: on** or `/bis guide` switches back to the built-in weights.

A set is chosen by a sum, so an order has to become numbers. These rules are choices of the addon, not of the guide:

- **Each place counts 80% of the one before it**, for the same share of an item. An item has 2 attack power, 1.5 stamina or half a mana per 5
  seconds in the place of 1 strength, so a point of those counts less or more.
- **Goals at the top come first:** until they are reached they count 3 times. Hit in third place, as for a Survival hunter at 70, does not.
- **Past its goal** a stat counts as in its next place in the list, or else like a stat that the list leaves out.
- **Left out by the list:** at most half of the last place.
- **Talents count for hit**, as the guide asks at level 70. If the game needs less than the goal, the smaller number is the goal.

| In the guide | In the addon |
|---|---|
| Weapon skill 308 | 8 expertise, 20 rating. This client has weapon skill as expertise |
| Defense 140, 490 | 140 on top of the level: 440, 490 and 540 in the character window |
| Expertise 6.5%, 4.5% | 26 and 18 expertise |
| Health 4500, armor 7000 | Without buffs, with the usual body of the class at 60 and your talents. For a bear in bear form |
| Total avoidance 102.4% | Dodge, parry and block share the place, and block stops at 102.4% |
| Slower weapons better | Half of the damage of such a weapon counts by its speed, against 3.3 seconds for two hands and 2.4 for one |

Where the guide leaves a question open:

- **Blood death knights that deal damage** have no list. They keep the built-in weights.
- **Death knights below 71** use their level 80 list, because the guide has none.
- **Holy paladins at 80:** the list has no spell power, so it counts less than crit. **Arms at 80** has no attack power. Set either with `/bis weight`.
- **Spell hit at level 60:** the guide has 9% for mages and 5% for shadow priests. This client needs 17% before talents, so spells still miss
  at the goal. More hit counts a little up to the real cap.

## Changes before 2.0.0

## What changed

| Reported problem | Cause | Fix |
|---|---|---|
| Zul'Gurub and AQ20 gear offered for Molten Core | Items were sorted by raid difficulty, not by release | Every item has an expansion and release phase, mostly from the WoWSims databases |
| Molten Core gear offered while preparing for it | "Up to Molten Core" included Molten Core | The button now means "Getting ready for", and leaves out that raid's own loot |
| Defense and hit not given priority | Caps were weighed against every other stat | "Caps first": below its cap, defense counts 5 times, hit at least 2 times and expertise 1.2 times its weight |
| Only single stats visible | No overview of the set | New "Totals" view with every stat and the distance to each cap |
| Rare world drops missing, such as Stockade Pauldrons for a protection paladin | They are left out unless you ask for them, and the window did not say so | New button "World drops: off" beside "Caps first" (1.3.0). It does the same as `/bis world` and the tick in the options |
| "Where to go" gives every missing piece the same weight, even where you already have a good one | It only knew "have the best piece" and "miss it" | Those pieces are now under "Optional upgrades", below the places to go to (1.4.0). See below |
| Crafted pieces listed under a place called "skill 300" | The words in brackets were always taken for the place | They are listed under their profession, such as "Crafted with Blacksmithing" (1.4.0). The same for enemies with "levels 52-81" |
| The defense cap reads 210 at level 60, not 140 | It was shown in rating, as on items | Points first: "Defense 140 of 140 (210 rating)" (1.4.0). The cap is the same |
| Expertise is asked for at level 60 | The level 80 rules were scaled down | No target and no score up to level 60 (1.4.0) |
| Pieces in the sets that the character can't have | See "Gear that did not belong" below | All of them corrected (1.4.0) |
| Level 80 talents counted for a level 60 character | Each spec had one fixed number for hit and expertise from talents, and one set of weights | Read from the character's own talents, for the targets and for the worth of every stat (1.5.0). See "Your talents" in the [stats guide](stats-guide.md) |
| Dark Advisor's Pendant, which has shadow damage, first for a healer | The list has the standard 3.3.5 items, where it has 16 spell power for everything. The server has the items as they once were | A second list for such servers, which the addon picks by itself (1.6.0). See "Original items" below |
| Haste, crit and dodge count the same however much you have | Only defense, hit, expertise and armor penetration had a cap | Haste of casters and healers counts less from the limit of their spec, and so does crit for five melee specs and Balance (1.7.0). Dodge has none, because it does not lose worth. See "Limits" in the [stats guide](stats-guide.md) |
| Expertise, armor penetration and block count past the point where they do nothing | Parries, the moments of trinkets and a full table of attacks were not looked at | Tanks: a second expertise stop at 56, and while leveling one at 20. Armor penetration knows what a trinket gives while it lasts. Block stops at 102.4% with miss, dodge and parry (1.7.0) |
| The armor penetration cap of Arms is 1,400 | Battle Stance gives 10% | 1,260, and 385 and 606 at level 60 and 70 (1.7.0) |
| The defense cap reads 140 at level 60 and at 80 | Only the points on top of the level were shown | The number of the character window: 440 at level 60, 540 at 80 (1.7.0). The caps are the same |

Quests, tokens and recipes that need a raid now count as loot of that raid. "Caps by value" switches
back to the old weighing.

## Where to go: recommended and optional

A missing piece is optional if you already have one of the first 3 pieces for that slot. All other
missing pieces stay in the upper part. To check a slot, click it: "This slot" shows the order that
is used, and marks what you have.

- **Have** means worn, in your bags or in the bank, as everywhere else in the addon.
- **Rings, trinkets and one-hand weapons:** each piece counts for one slot. If you miss both of the
  best trinkets and have one other from the top 3, one trinket is optional: the one with less to gain.
- **Weapon forms:** only weapons of the kind that the plan uses count. A two-hander does not count
  for a tank whose plan has a shield.
- **Not in the list, not counted:** a rare world drop counts only with "World drops: on", and loot of
  the raid you are getting ready for does not count. Neither does a piece that adds nothing to the score.
- **The same place in both parts:** it then has different pieces in each.
- **An empty part is left out.** If the list is longer than a page, the next page repeats the heading.

## Gear that did not belong

A test of all 32 specs compared every piece in 1,028 sets with the AzerothCore database, for an Alliance
character without professions. It counts the sets with at least one such piece, before and after:

| Problem | Example | Before | After |
|---|---|---|---|
| Quest reward before the level of its quest | Devilsaur Eye | 127 | 0 |
| The same, for the quests that come before it | Talbar Mantle | 24 | 0 |
| Quest reward for another class | Blessed Prayer Beads | 152 | 0 |
| Quest reward for the other side | Kodo Hunter's Leggings | 34 | 0 |
| Gear of a reputation of the other side | Apothecary's Waistband | 20 | 0 |
| Two rewards that one quest lets you choose from | Balanced Fighting Stick | 12 | 0 |
| No quest of the server gives it | Onyxia Blood Talisman | 80 | 0 |
| Only lent for a quest that takes it back | Brilliant Gold Ring | 40 | 0 |
| Vanishes after a time | Cosmic Infuser | 41 | 0 |
| For another crafting specialty | Frozen Shadoweave Boots | 143 | 0 |
| Crafted, and bound to its maker | Smoking Heart of the Mountain | 84 | 0 |
| Thrown weapon for a hunter | Shrapnel Star | 63 | 0 |
| Enchant on an empty slot | Superior Agility on no gloves | 62 | 0 |
| Rune before a trainer teaches it | Stoneskin Gargoyle, level 72 | 9 | 0 |
| Meta gem without the gems it needs | Powerful Earthstorm Diamond | 1 | 0 |
| Empty slot in place of a tier piece | Druid, 4 pieces at level 60 | 1 | 0 |

- **Left out for everyone:** 44 items that no quest gives, that are only lent or that vanish, such as the
  weapons of Kael'thas and Quel'Serrar, whose quest nobody starts in that database. 15,147 are left.
- **Crafted gear that binds** is offered to characters with the profession and the skill. The addon cannot
  see a specialty, so a master swordsmith also sees the axes and maces.
- **Hunters:** their shots need a bow, gun or crossbow. The game's data says so for
  [Scatter Shot](https://wotlk.evowow.com/?spell=19503). That the others are the same is assumed.
- **Both sides:** where the Alliance and the Horde quest for an item have different levels, the later one
  counts.

## Original items

The server module [Individual Progression](https://github.com/ZhengPeiRu21/mod-individual-progression) gives
items of level 60 and 70 the stats, sources and quests they had before Wrath of the Lich King. `Original.lua`
has the 2,498 items that differ: 2,197 changed and 301 new. 59 others cannot be had there or have no stats left.

| | Standard | Original |
|---|---|---|
| Dark Advisor's Pendant | 7 intellect, 8 stamina, 16 spell power | 7 intellect, 8 stamina, 20 shadow damage |
| Its score for a Discipline priest at level 60 | 2,055 | 455 |
| Lady Maye's Pendant | 1,455 | 1,455 |

Scores with the weights of a full build: 7 x 65 + 16 x 100 = 2,055, 7 x 65 = 455, and 19 x 65 + 10 x 22 = 1,455.

- **Which list:** after you log in, the addon asks the server for three items whose agility or spirit differs, and
  takes the list that fits. It remembers the answer for each server. The window then says "Original level 60 and
  70 items". `/bis items original`, `standard` or `auto` sets it by hand, for example if the client still has
  old item data. Deleting the client's `Cache` folder cures that too.
- **Damage of one school** counts for the specs that use the school, and never for healers. How much is an
  estimate where a spec uses two: `SCHOOLS` in `Server.lua`.
- **Naxxramas** is the fifth raid of level 60. Onyxia's level 60 loot counts with Molten Core.
- **PvP gear that needs a rank** is left out, because a rank takes thousands of kills. `/bis ranks` adds it.
- **Defense and hit** stay ratings on these items, so the caps are the same.
- **Not counted:** more critical hits for single schools, such as holy on Benediction, and more damage against
  undead.
- **The spell data** is that of the normal client. With the module's own client patches, healing gear from
  before Wrath has more healing than damage, and the list has to be made again with that `Spell.dbc`.
- **PvP gear** under Upgrades has the standard stats.

## Tests

All ran in a simulated client with the real item list. None ran in the real game. The rows below "Stats and formulas" are with the guide off.

| Test | Result |
|---|---|
| Stat priorities | All 87 lists with 601 places are those of the PDF, in order and with their goals. 23 of 23 checks |
| Sets by the priorities, every spec at 60, 70 and 80 | 186 sets. With every raid done, the goal in first place is reached in 68 of 72, and to 97% in the others |
| Upgrades and tooltips | 33 of 33 checks. The gain is the same as after putting the piece on |
| Stats and formulas | 31 of 31 checks |
| Window, buttons, commands | 86 of 86 checks |
| Limits | 40 of 40 checks: the numbers of the guides, 240 random problems solved exactly, 32 level 80 sets without a better swap, block of a paladin worked out by hand, and what the window says |
| 1.7.0 against 1.6.0, 736 sets at 60 to 80, 384 with original items and 548 leveling sets | 64, 6 and 7 changed. Each was past a limit before, all others are the same to the last gem |
| Set building, all ten classes | 29 of 29 checks, 188 sets |
| Preparing for Molten Core, every spec | Nothing from Molten Core, Zul'Gurub, Ahn'Qiraj, Blackwing Lair or Dire Maul |
| Your own talents | 28 of 28 checks: places of all talents, targets of 32 real builds at 60 and 80 worked out by hand, weights, fallbacks, and changes while the window is open |
| Sets for 32 real builds, 1.4.0 against 1.5.0 | Other pieces for 12 specs before Molten Core, 8 before Ahn'Qiraj and 5 before the Ruby Sanctum, 1 to 5 pieces each |
| Best sets of the healing specs, every raid step | 85 of 85: slots, armor, weapons, gems and enchants fit, and no swap of one piece gains more than 0.04% |
| Leveling sets, every spec at levels 1 to 79 | 2,248 sets compared with the database: 1,644 had a piece with a problem before, none now |
| Raid sets, every spec and step | 544 sets, none with a problem |
| Defense, level 60 warrior tank preparing for Blackwing Lair | 440 of 440 (210 rating) |
| Defense, level 80 warrior tank preparing for Ulduar | 540 of 540 (691 of 689 rating) |
| Hit, damage specs at 70 and 80 | At least 93% of the cap in every tested set |
| Stockade Pauldrons, level 60 protection paladin | Not listed with world drops off. With them on, the best shoulders before every raid, and second (0.7% behind) after the last one |
| Where to go, level 60 protection paladin preparing for Molten Core | With the third best helm, Enchanted Thorium Helm is optional. With the fourth best, it is not |
| Original items: finding out what the server has | 17 of 17 checks, with a made-up server that answers late, not at all, or changes |
| Original items: every spec and raid step at 60 and 70 | 384 sets: right level and side, nothing from Naxxramas before it, no rank gear, and no healer gains from damage of one school. Every piece can be had in the module's database |
| Original against standard items, level 60 | 152 of 160 sets have at least one other piece, 23 of 25 for healers |
| Quality of the sets | 0.06 to 0.12% below the limit on average, 1.01% at worst |

"The limit" is a score that no set can pass, so the real best set lies between the two.

Not solved by the change: before Molten Core there is too little defense and spell hit gear. A warrior
or paladin tank gets 404 of 440 defense (157 of 210 rating).
