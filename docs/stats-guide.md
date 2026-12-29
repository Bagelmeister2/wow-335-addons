# WoW 3.3.5a stats, and how Best in Slot uses them

A short guide for testing the BestInSlot addon (`/bis`), version 1.2.0.

## Do healers need hit?

**No.** Heals on friendly players can't miss. For every healing spec the addon counts hit as zero
and has no hit cap. You may still see some hit on a healer:

- **It comes along with good healing gear.** Many caster items carry hit next to spell power and
  intellect, such as Neltharion's Tear with 16 hit. If the item is still the best choice, its hit
  shows up in the **Totals** tab. In 95 healer sets, 38 had at least one item like that.
- **The spec isn't a healing one.** Shadow, Balance, Elemental and Protection do use hit. If there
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
| Haste | 10 | 15.8 | 32.8 |
| Dodge or parry | 13.8 | 21.8 | 45.3 |
| Block | 5 | 7.9 | 16.4 |
| Expertise (per point, not per 1%) | 2.5 | 3.9 | 8.2 |
| Defense (per point, not per 1%) | 1.5 | 2.4 | 4.9 |

Source: the game's own table, `gtCombatRatings.dbc`.

## Caps against raid bosses

| Cap | Needed, before talents | Rating at 60 / 70 / 80 |
|---|---|---|
| Melee and ranged hit | 8% | 80 / 127 / 263 |
| Spell hit | 17% | 136 / 215 / 446 |
| Expertise, so bosses can't dodge | 26 points | 65 / 103 / 214 |
| Defense, so bosses can't crit a tank | 140 points above the normal maximum | 210 / 332 / 689 |

The addon takes off what each spec usually gets from talents, so its numbers can be lower. With
**Caps first** it goes for defense, then hit, then expertise. Tanks put survival before hit, and
before Molten Core there isn't enough gear for every cap.

## What each healer wants

In the order the addon ranks the stats. The weights are approximate.

| Spec | Order |
|---|---|
| Holy paladin | Intellect, mana per 5, spell power, crit, haste |
| Discipline priest | Spell power, mana per 5, intellect, haste, crit, spirit |
| Holy priest | Mana per 5, intellect, spell power, spirit, crit, haste |
| Restoration shaman | Mana per 5, intellect, spell power, crit, haste |
| Restoration druid | Spell power, mana per 5, haste, intellect, spirit, crit |

## If something looks wrong

First check that the AddOns list shows BestInSlot **1.2.0**. Then send:

1. Class, level, and the **Role**, **Spec** and **Getting ready for** buttons
2. The name of the item, and what you expected instead
3. A screenshot of the window, with the **Totals** tab if it is about stats
