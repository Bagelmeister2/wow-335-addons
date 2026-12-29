# BestInSlot 1.4.0: changes, tests, and how it differs from GearGuide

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

## Tests

All ran in a simulated client with the real item list. None ran in the real game.

| Test | Result |
|---|---|
| Window, buttons, commands | 79 of 79 checks |
| Set building, all ten classes | 29 of 29 checks, 188 sets |
| Preparing for Molten Core, every spec | Nothing from Molten Core, Zul'Gurub, Ahn'Qiraj, Blackwing Lair or Dire Maul |
| Defense, level 60 warrior tank preparing for Blackwing Lair | 211 of 210 rating (206 before the change) |
| Defense, level 80 warrior tank preparing for Ulduar | 691 of 689 rating |
| Hit, damage specs at 70 and 80 | At least 93% of the cap in every tested set |
| Stockade Pauldrons, level 60 protection paladin | Not listed with world drops off. With them on, the best shoulders before every raid, and second (0.7% behind) after the last one |
| Where to go, level 60 protection paladin preparing for Molten Core | With the third best helm, Enchanted Thorium Helm is optional. With the fourth best, it is not |
| Quality of the sets | 0.06 to 0.11% below the limit on average, 0.76% at worst |

"The limit" is a score that no set can pass, so the real best set lies between the two.

Not solved by the change: before Molten Core there is too little defense and spell hit gear. A warrior
or paladin tank gets 157 of 210 defense rating.

## BestInSlot and GearGuide

| | GearGuide `/gear` | BestInSlot `/bis` |
|---|---|---|
| Question it answers | What is an upgrade for this slot? | What is the best whole set I can wear? |
| Works on | One slot at a time | All 17 slots together |
| Compared with | The piece you wear | The best possible set |
| Hit, expertise and defense caps | Not counted | Counted, and reached first |
| Gems, enchants, socket bonuses | A socket counts as a typical gem | Chosen for you |
| Raid progress | Filters, such as "small group" or "raids only" | Only what you can have before the raid you pick |
| Release phases | No | Yes |
| Tooltips | Shows the gain on any item you point at | Only in its own window |
| Tier sets | No | Can ask for 2 or 4 pieces |
| Speed | At once | Works for a moment in the background |
| Best for | Leveling and deciding on a drop | Planning for a raid at 60, 70 or 80 |

Both use approximate stat weights, and neither counts set bonuses. They can disagree: GearGuide may
call an item better because it has more hit, while BestInSlot knows that you are at the cap.
