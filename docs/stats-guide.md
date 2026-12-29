# WoW 3.3.5a stats, and how Best in Slot uses them

A short guide for testing the BestInSlot addon (`/bis`), version 1.4.0.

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
| Defense, so bosses can't crit a tank (not needed by bears) | 140 points above the normal maximum | 210 / 332 / 689 |
| Armor penetration, more has no effect | 100% | 427 / 674 / 1400 |

**Defense** is shown in points, with the rating in brackets: "Defense 140 of 140 (210 rating)" at level
60. Both are the same cap. Items carry rating, and at level 60 a point takes 1.5 rating: 140 × 1.5 = 210.

**Expertise** has no target and no score up to level 60. That is a choice, not a rule of the game: bosses
of that level can dodge too, and the cap would be 26 × 2.5 = 65 rating. But only 19 items in the list for
those levels have any, such as Edgemaster's Handguards and Maladath. `/bis weight expertise 100` counts
it again, with that weight at every level, until `/bis weights reset`.

The addon takes off what each spec usually gets from talents, so its numbers can be lower. With
**Caps first** it goes for defense, then hit, then expertise. Tanks put survival before hit, and
before Molten Core there isn't enough gear for every cap.

Bears have no defense cap in the addon, because their talents already stop boss crits. Armor
penetration isn't part of **Caps first**: it only stops counting at its cap.

## What each spec wants

In the order the addon ranks the stats, for one point of each. Up to level 60, leave out expertise. The weights are approximate. Stats
joined by "=" count the same, and stats worth less than a tenth of the spec's best one are left out.
`/bis weights` prints the numbers for the spec you have chosen.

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
  the profession and the skill. The lists assume that the server does not use
  `server/azerothcore/apply/bop_to_boe.sql`, which makes such gear tradeable.
- **Quest rewards** count from the level at which the whole quest chain can be done, for the classes and
  the side that can take the quest. Of the rewards that one quest lets you choose from, a set has one.
- **Specialties can't be seen.** Gear for one kind of blacksmith, tailor or leatherworker is offered to
  everyone with the profession and the skill. Right-click a piece to leave it out.

## If something looks wrong

First check that the AddOns list shows BestInSlot **1.4.0**. Then send:

1. Class, level, and the **Role**, **Spec** and **Getting ready for** buttons
2. The name of the item, and what you expected instead
3. A screenshot of the window, with the **Totals** tab if it is about stats
