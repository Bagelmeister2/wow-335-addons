# WoW 3.3.5a stats, and how Best in Slot uses them

A short guide for testing the BestInSlot addon (`/bis`), version 1.6.0.

## Do healers need hit?

**No.** Heals on friendly players can't miss. For every healing spec the addon counts hit as zero
and has no hit cap. You may still see some hit on a healer:

- **It comes along with good healing gear.** Many caster items carry hit next to spell power and
  intellect, such as Neltharion's Tear with 16 hit. If the item is still the best choice, its hit
  shows up in the **Totals** tab. In 85 healer sets, 35 had at least one item like that.
  Those are the best sets of all five healing specs at every raid step of level 60, 70 and 80, with the
  default settings. `tests/bis_healers.lua` counts them again.
- **The spec isn't a healing one.** Shadow, Balance, Elemental and Retribution do use hit. If there
  is a line like "Hit 80 of 80" under the character, check that the button says **Role: Healing**.

## What each stat does

| Stat | What it does | Who wants it |
|---|---|---|
| Strength | Attack power, and block value for shield users | Warriors, paladins, death knights |
| Agility | Crit, dodge and armor; attack power for some classes | Rogues, hunters, cats, bears |
| Stamina | 10 health per point | Everyone, tanks most |
| Intellect | 15 mana per point, and spell crit | Healers and casters |
| Spirit | Mana and health regeneration | Priests, druids, mages, warlocks |
| Spell power | Stronger spells and heals | Healers and casters |
| Mana per 5 sec | Steady mana, even while casting | Healers |
| Attack power | Stronger weapon attacks | Physical damage |
| Crit | Chance for a much bigger hit or heal | Damage and healers |
| Haste | Faster attacks and casts | Damage and healers |
| Hit | Fewer misses against enemies | Damage; tanks for threat |
| Expertise | Enemies dodge and parry you less | Melee and tanks |
| Armor penetration | Ignores part of the enemy's armor | Physical damage |
| Defense | Fewer crits and hits against you | Tanks |
| Dodge, parry | Avoids an attack completely | Tanks |
| Block, block value | Chance to block, and how much it stops | Shield tanks |
| Resilience | Less damage and fewer crits from players | PvP |

## Rating needed for 1%

| Rating | Level 60 | Level 70 | Level 80 |
|---|---|---|---|
| Melee and ranged hit | 10 | 15.8 | 32.8 |
| Spell hit | 8 | 12.6 | 26.2 |
| Crit | 14 | 22.1 | 45.9 |
| Haste, except as below | 10 | 15.8 | 32.8 |
| Melee haste of paladins, death knights, shamans and druids | 7.7 | 12.1 | 25.2 |
| Dodge or parry | 13.8 | 21.8 | 45.3 |
| Block | 5 | 7.9 | 16.4 |
| Expertise (per point, not per 1%) | 2.5 | 3.9 | 8.2 |
| Defense (per point, not per 1%) | 1.5 | 2.4 | 4.9 |

Source: the game's own tables, `gtCombatRatings.dbc` and, for the four classes with cheaper melee
haste, `gtOCTClassCombatRatingScalar.dbc`.

## Caps against raid bosses

| Cap | Needed, before talents | Rating at 60 / 70 / 80 |
|---|---|---|
| Melee and ranged hit | 8% | 80 / 127 / 263 |
| Spell hit | 17% | 136 / 215 / 446 |
| Expertise, so bosses can't dodge | 26 points | not used / 103 / 214 |
| Defense, so bosses can't crit a tank (bears: see "Your talents") | 140 points above the normal maximum | 210 / 332 / 689 |
| Armor penetration, more has no effect | 100% | 427 / 674 / 1400 |

**Defense** is shown in points, with the rating in brackets: "Defense 140 of 140 (210 rating)" at level
60. Both are the same cap. Items carry rating, and at level 60 a point takes 1.5 rating: 140 × 1.5 = 210.

**Expertise** has no target and no score up to level 60. That is a choice, not a rule of the game: bosses
of that level can dodge too, and the cap would be 26 × 2.5 = 65 rating. But only 19 items in the list for
those levels have any, such as Edgemaster's Handguards and Maladath. `/bis weight expertise 100` counts
it again, with that weight at every level, until `/bis weights reset`.

The addon takes off what your talents give, so its numbers can be lower: see "Your talents". With
**Caps first** it goes for defense, then hit, then expertise. Tanks put survival before hit, and
before Molten Core there isn't enough gear for every cap.

Bears with 3 of 3 ranks of Survival of the Fittest have no defense cap in the addon, because that talent
already stops boss crits. Armor penetration isn't part of **Caps first**: it only stops counting at its cap.

## Your talents

Since 1.5.0 the addon reads your character's talents. They change two things: how much hit, expertise,
armor penetration and defense you still need from gear, and what a point of each stat is worth to you.

**Whose talents count.** The last line under the character says it.

| Case | Talents used |
|---|---|
| Your own level, and a spec of the tree that has most of your points, or as many as another | Your own, of the active talent group |
| Another spec, no points spent, or planning for level 60, 70 or 80 ahead | The usual level 80 build of the spec, without talents that the points of that level can't reach |

Cat and bear share a tree, and so do the two Blood specs, so your own talents count for both. A change of
talents or of the talent group counts at once, also while the window is open. In **Totals**, point at a stat
to see its target, the talents taken off, and its weight.

### Targets

Needed from gear = the cap in the table above, less your talents. These count, for each rank:

| Talent | Effect |
|---|---|
| Precision (Fury), Focused Aim, Precision (mage), Suppression, Shadow Focus, Misery, Elemental Precision, Improved Faerie Fire, Precision (rogue) | 1% hit |
| Balance of Power | 2% hit |
| Arcane Focus, for Arcane only, because it helps arcane spells alone | 1% hit |
| Nerves of Cold Steel, for Frost with two one-hand weapons | 1% hit |
| Strength of Arms, Vitality (warrior), Combat Expertise, Veteran of the Third War | 2 expertise |
| Weapon Mastery (Arms): 1% fewer dodges, which is what 4 expertise do | 4 expertise |
| Weapon Expertise, Primal Precision | 5 expertise |
| Unleashed Rage | 3 expertise |
| Tundra Stalker, Rage of Rivendare | 1 expertise |
| Serrated Blades / Blood Gorged | 3% / 2% armor penetration |
| Survival of the Fittest, for bears | 50 points of defense, because it takes 2% off the boss's crit chance and a point takes 0.04% |

- **Raid effects of others don't count**, for any spec. The addon can't see who will be in the raid. Misery and
  Improved Faerie Fire are counted only if they are your own. Before 1.5.0 the Enhancement target had 3% of
  that kind in it. If your raid has one of the two, a spec with the spell hit cap needs 3% less.
- **`/bis hit N` wins.** It sets the percent from talents and group together, for the spec you have chosen.
  An Enhancement shaman with a shadow priest in the raid types `/bis hit 3`, an arcane mage with 6% from
  talents types `/bis hit 9`.

### What a point is worth

Most talents don't add hit. They raise a stat by a percentage, such as Divine Strength, or turn one stat into
another, such as Careful Aim (intellect into ranged attack power). A point of gear is then worth more.

The addon's weights were made for a full level 80 build, so these talents are already in them. Adding yours on
top would count them twice. So the addon first takes the usual build out of a weight, then puts yours in:

    yours = f x (w / F - sum(C x t) + sum(c x T))

| Symbol | Meaning |
|---|---|
| w | The weight for a full level 80 build, as in the lists below |
| F, f | The factor on the stat: usual build, and yours. 5 ranks of Divine Strength are 1.15 |
| C, c | How much of another stat a point gives: usual build, and yours. 3 ranks of Careful Aim are 1.00 |
| t, T | The weight of that other stat: usual build, and yours |

- **Retribution without Divine Strength:** 1 x 80 / 1.15 = 69.6 for strength, instead of 80.
- **Survival without Careful Aim:** 1 x (35 / 1 - 1.00 x 29 + 0) = 6 for intellect, instead of 35.

**Why the weights must hold a full build.** They are the numbers of Wowhead's scales in the Pawn addon for
3.3.5. For ten specs all of them were compared, and they are the same. Pawn does not say which level or build
they are for, but the numbers do: a point of strength gives 2 attack power, times the talents.

| Spec | Weight of attack power | x 2 x talents | Weight of strength |
|---|---|---|---|
| Retribution | 34 | x 1.15 = 78.2 | 80 |
| Arms | 45 | x 1.04 = 93.6 | 100 |
| Fury | 31 | x 1.20 = 74.4 | 82 |

Without the talents that would be 68, 90 and 62. Shadow priests fit too: Twisted Faith turns 20% of spirit into
spell power, 0.20 x 76 = 15.2, and the weight of spirit is 16.

**Counted:**

| Stat | Talents |
|---|---|
| Strength | Strength of Arms, Improved Berserker Stance (Fury), Vitality, Divine Strength, Veteran of the Third War, Abomination's Might, Endless Winter, Ravenous Dead, Survival of the Fittest, Improved Mark of the Wild |
| Agility | Combat Experience, Lightning Reflexes (hunter), Hunting Party, Sinister Calling, Survival of the Fittest, Improved Mark of the Wild |
| Intellect | Divine Intellect, Holy Guidance, Combat Experience, Careful Aim, Mental Strength, Ancestral Knowledge, Mental Dexterity, Nature's Blessing, Unrelenting Storm, Arcane Mind, Mind Mastery, Lunar Guidance, Dreamstate, Furor (Balance), Heart of the Wild, Survival of the Fittest, Improved Mark of the Wild |
| Spirit | Meditation, Enlightenment, Spirit of Redemption, Spiritual Guidance, Twisted Faith, Student of the Mind, Demonic Aegis, Improved Moonkin Form, Intensity, Living Spirit, Improved Tree of Life, Survival of the Fittest, Improved Mark of the Wild |
| Stamina, tanks only | Strength of Arms, Vitality, Sacred Duty, Combat Expertise, Veteran of the Third War, Heart of the Wild (bear), Survival of the Fittest, Improved Mark of the Wild |
| Attack power | Sheath of Light, Trueshot Aura, Savage Combat, Deadliness, Abomination's Might, Unleashed Rage, Mental Quickness, Heart of the Wild (cat), Protector of the Pack |
| Armor | Armored to the Teeth, Bladed Armor, Toughness, Thick Hide (druid), Survival of the Fittest (bear) |
| Block value | Shield Mastery, Redoubt |

**Not counted:**

- **Procs and cooldowns**, such as Improved Spirit Tap or Unbreakable Armor. They have no fixed amount.
- **More damage or crit for single spells**, and more damage in general. They change how good you are, not
  which stat a talent raises. They do shift the order of the stats a little, which only a simulation can tell.
- **Flat crit, haste, dodge, parry and block**, such as 5% crit from Malice. A point of crit rating gives the
  same with and without it.
- **Weapon specialties**, such as Mace Specialization, because the best weapon is what the addon looks for.
- **Stamina** for anyone but tanks. The weights give it no value there.

**Assumptions:**

- A weight you set with `/bis weight` stays as you set it.
- Factors multiply. Where the usual conversions alone would be worth more than the weight, they are scaled down
  to it, so that a full level 80 build always gives exactly the weights below.
- Meditation and Intensity turn spirit into mana while casting. The game's formula depends on intellect:
  5 x 0.003345 x sqrt(intellect) mana per 5 sec for a point of spirit at level 80. It is worked out once, at
  1,200 intellect: 0.58, and half of that with 3 ranks.
- The usual builds are the presets of the WoWSims simulator. Hit and expertise talents that it leaves to
  others in the raid are filled up to what 1.4.0 counted, except for the two changes below.

### Before and after

Real builds: the WoWSims presets for level 80. For level 60 and 70 they are cut to 51 and 61 points, all from
the main tree first and from the top down. Your own character can differ, and that is the point of the change.

| Target from gear, level 60 / 70 / 80 | 1.4.0 | 1.5.0, own talents | Why |
|---|---|---|---|
| Beast Mastery, hit | 50 / 79 / 164 | 80 / 95 / 197 | Focused Aim is in another tree. This build has 2 of 3 ranks |
| Survival, hit | 50 / 79 / 164 | 80 / 127 / 263 | No Focused Aim in this build |
| Assassination, hit | 96 / 152 / 315 | 136 / 152 / 315 | No Precision yet at 60 |
| Subtlety, hit | 96 / 152 / 315 | 136 / 215 / 446 | No Precision in this build |
| Arcane, hit | 112 / 177 / 368 | 112 / 177 / 289 | Arcane Focus at 60, and Precision too at 80 |
| Fire, hit | 112 / 177 / 368 | 136 / 215 / 446 | This build has Arcane Focus, which does not help fire spells |
| Enhancement, hit | 112 / 177 / 368 | 136 / 215 / 446 | The 3% came from others in the raid |
| Arms, expertise | none / 87 / 181 | none / 71 / 148 | One rank of Weapon Mastery |
| Subtlety, armor penetration | 427 / 674 / 1400 | 389 / 613 / 1274 | Serrated Blades |
| Blood (damage), armor penetration | 427 / 674 / 1400 | 385 / 606 / 1260 | Blood Gorged |
| Bear with 0, 1, 2 or 3 ranks of Survival of the Fittest at 60, defense | none | 210, 135, 60, none | Each rank takes off 75 rating |

| Weight, level 60 / 70 / 80 | 1.4.0 | 1.5.0, own talents | Missing below 80 |
|---|---|---|---|
| Retribution, strength | 80 | 69.6 / 69.6 / 80 | Divine Strength |
| Survival, intellect | 35 | 6 / 6 / 35 | Careful Aim |
| Survival, agility | 76 | 73.8 / 76 / 76 | Hunting Party |
| Beast Mastery, intellect | 37 | 7 / 7 / 37 | Careful Aim |
| Holy priest, spirit | 52 | 21.6 / 21.6 / 52 | Meditation |
| Shadow priest, spirit | 16 | 0.8 / 16 / 16 | Twisted Faith |
| Restoration shaman, intellect | 85 | 81.7 / 85 / 85 | Ancestral Knowledge |
| Unholy, strength | 100 | 96.2 / 96.2 / 100 | Endless Winter |
| Bear, stamina | 75 | 73.5 / 74.3 / 75 | Improved Mark of the Wild |

With the usual talents, five targets differ from 1.4.0 at level 80: the four of Enhancement, Arms, Subtlety and
Blood (damage) above, and Arcane, which now counts 6% hit (Arcane Focus and Precision): 289 instead of 368.

Every rank was also compared with the game's own spell table, in the version that comes with
[mod-individual-progression](https://github.com/ZhengPeiRu21/mod-individual-progression): the effects are the
same. That server module restores original items for level 60, but changes neither talents nor how much rating
1% takes.

Sources: [talent texts, effects and builds](https://github.com/wowsims/wotlk) (WoWSims, MIT License),
[the weights](https://github.com/Road-block/Pawn/blob/master/Wowhead.lua) (Pawn for 3.3.5),
[Weapon Mastery as 8 expertise](https://www.icy-veins.com/wotlk-classic/arms-warrior-dps-pve-stat-priority),
[289 hit rating for arcane mages](https://www.icy-veins.com/wotlk-classic/arcane-mage-dps-pve-stat-priority),
[Misery and Improved Faerie Fire for Enhancement](https://www.icy-veins.com/wotlk-classic/enhancement-shaman-dps-pve-stat-priority),
[bears and Survival of the Fittest](https://www.icy-veins.com/wotlk-classic/feral-druid-tank-pve-stat-priority).

## What each spec wants

In the order the addon ranks the stats with a full level 80 build, for one point of each. Your own talents can
change it, as above. Up to level 60, leave out expertise. The weights are approximate. Stats
joined by "=" count the same, and stats worth less than a tenth of the spec's best one are left out.
`/bis weights` prints the numbers for the spec you have chosen, with your talents.

### Healing

| Spec | Order |
|---|---|
| Holy paladin | Intellect, mana per 5, spell power, crit, haste |
| Discipline priest | Spell power, mana per 5, intellect, haste, crit, spirit |
| Holy priest | Mana per 5, intellect, spell power, spirit, crit, haste |
| Restoration shaman | Mana per 5, intellect, spell power, crit, haste |
| Restoration druid | Spell power, mana per 5, haste, intellect, spirit, crit |

### Damage

| Spec | Order |
|---|---|
| Arms warrior | Strength, hit, expertise, crit, agility = armor penetration, haste, attack power |
| Fury warrior | Expertise, strength, crit, agility, armor penetration, hit, haste, attack power |
| Retribution paladin | Hit, strength, expertise, crit, attack power, agility, haste, armor penetration |
| Beast Mastery hunter | Hit, agility, crit, intellect, attack power, armor penetration, haste |
| Marksmanship hunter | Hit, agility, crit, armor penetration, intellect, attack power, haste |
| Survival hunter | Hit, agility, crit, intellect, haste, attack power, armor penetration |
| Assassination rogue | Agility, expertise, hit, crit, armor penetration = attack power, haste, strength |
| Combat rogue | Agility = armor penetration, expertise, hit, crit, haste, strength, attack power |
| Subtlety rogue | Agility = expertise, hit, armor penetration = crit = haste, strength, attack power |
| Shadow priest | Hit, spell power, crit, haste, intellect = spirit |
| Blood death knight (damage) | Armor penetration, strength, hit, expertise, crit, haste, attack power |
| Frost death knight | Hit, strength, expertise, armor penetration, crit, attack power, haste |
| Unholy death knight | Strength, hit, expertise, haste, crit, attack power, armor penetration |
| Elemental shaman | Hit, spell power, haste, crit, intellect |
| Enhancement shaman | Hit, expertise, agility = crit = intellect, haste, strength, attack power, spell power, armor penetration |
| Arcane mage | Hit, haste, spell power, crit, intellect, spirit |
| Fire mage | Hit, haste, spell power, crit, intellect |
| Frost mage | Hit, haste, spell power, crit |
| Affliction warlock | Hit, spell power, haste, crit, spirit, intellect |
| Demonology warlock | Hit, haste, spell power, crit, spirit, intellect |
| Destruction warlock | Hit, spell power, haste, spirit, crit, intellect |
| Balance druid | Hit, spell power, haste, crit, intellect = spirit |
| Feral druid (cat) | Agility, armor penetration, strength, crit, expertise = hit, attack power, haste |

For hunters, attack power includes ranged attack power.

### Tank

| Spec | Order |
|---|---|
| Protection warrior | Stamina, dodge, defense, block value, agility = parry, block = strength, expertise, armor penetration = hit |
| Protection paladin | Stamina, agility, expertise, dodge, defense, parry, strength |
| Blood death knight (tank) | Stamina, defense, agility, dodge, parry, expertise, strength, armor penetration, crit, haste = hit |
| Feral druid (bear) | Agility, stamina, dodge, defense, expertise, strength |

### Reading the damage and tank lists

- **Below a cap:** the lists show the plain weights. With **Caps first**, hit comes first for every
  damage spec until its cap, except that Fury puts expertise before it. Expertise counts a fifth
  more until its cap. For tanks other than bears, defense comes before everything until its cap.
- **Above a cap:** more armor penetration counts for nothing. More expertise counts for nothing
  either, except half for tanks. More hit still counts for a fifth to half of its weight for Fury,
  rogues, Frost and Unholy death knights and Enhancement, and nothing for the others. Defense drops
  to its place in the list.
- **Which hit cap:** rogues and Enhancement shamans go for the spell hit cap, the others in the
  damage list for the cap of their own attacks. Protection paladins have no hit cap in the addon.
- **Weapon damage per second:** it has a weight too, but on another scale, so it isn't in the lists.
  For damage specs one point counts more than a point of any other stat, and half as much in the off
  hand. For hunters only the ranged weapon's counts. For cats and bears it counts as the attack power
  that the weapon gives in their forms.
- **Armor:** a point is worth little, but one piece can have hundreds or thousands. It counts for all
  tanks, and slightly for damage warriors and death knights.
- **Attack power:** an item holds about twice as much of it as of strength or agility, so it matters
  more than its place suggests.

## Which gear counts

- **Bound gear stays bound.** Crafted gear that binds to its maker is offered only if your character has
  the profession and the skill. The lists assume that the server has not
  changed bind on pickup gear to bind on equip, which would make such gear tradeable.
- **Quest rewards** count from the level at which the whole quest chain can be done, for the classes and
  the side that can take the quest. Of the rewards that one quest lets you choose from, a set has one.
- **Specialties can't be seen.** Gear for one kind of blacksmith, tailor or leatherworker is offered to
  everyone with the profession and the skill. Right-click a piece to leave it out.

## If something looks wrong

First check that the AddOns list shows BestInSlot **1.6.0**. On a server with the
module Individual Progression, the window says "Original level 60 and 70 items" at the bottom. Then send:

1. Class, level, talents, and the **Role**, **Spec** and **Getting ready for** buttons
2. The name of the item, and what you expected instead
3. A screenshot of the window, with the **Totals** tab if it is about stats
