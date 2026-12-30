# BestInSlot 1.7.0: changes, tests, and how it differs from GearGuide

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

## Telling the server your set

From 1.9.0, for servers with the module `mod-rift-invaders`: a boss from one of its rifts can drop a piece of your best set.
The addon says hello to the server after each loading screen, and answers when the server asks for the set. You see nothing of it.

- It is the set for **your own level**, with your talents and switches, also if the window plans for a higher level.
- "Getting ready for" counts, unless the server has a tier of its own. Your choice in the window stays as it is.
- It works while the window is closed, a little in each frame. An open window comes first.
- Only the server gets it. The addon whispers to your own character, and the module keeps the message.
- Without the module nobody asks, so nothing is worked out. `/bis share` turns it off.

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
- **GearGuide** still has the standard items.

## Tests

All ran in a simulated client with the real item list. None ran in the real game.

| Test | Result |
|---|---|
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

## BestInSlot and GearGuide

| | GearGuide `/gear` | BestInSlot `/bis` |
|---|---|---|
| Question it answers | What is an upgrade for this slot? | What is the best whole set I can wear? |
| Works on | One slot at a time | All 17 slots together |
| Your own talents | Not counted | Counted, for the caps and the weights |
| Compared with | The piece you wear | The best possible set |
| Hit, expertise and defense caps | Not counted | Counted, and reached first |
| Limits of haste, crit, expertise, armor penetration and block | Not counted | Counted |
| Gems, enchants, socket bonuses | A socket counts as a typical gem | Chosen for you |
| Raid progress | Filters, such as "small group" or "raids only" | Only what you can have before the raid you pick |
| Release phases | No | Yes |
| Tooltips | Shows the gain on any item you point at | Only in its own window |
| Tier sets | No | Can ask for 2 or 4 pieces |
| Speed | At once | Works for a moment in the background |
| Best for | Leveling and deciding on a drop | Planning for a raid at 60, 70 or 80 |

Both use approximate stat weights, and neither counts set bonuses. They can disagree: GearGuide may
call an item better because it has more hit, while BestInSlot knows that you are at the cap.
