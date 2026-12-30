# WoW 3.3.5a stats, and how Best in Slot uses them

A short guide for testing the BestInSlot addon (`/bis`), version 1.7.0.

**From 2.0.0** the best set follows the [stat priorities](bestinslot.md#stat-priorities) of a guide. The caps and limits here still
hold. The weights here, and the sets counted with them, are those with **Guide: off**.

## Do healers need hit?

**No.** Heals on friendly players can't miss. For every healing spec the addon counts hit as zero
and has no hit cap. You may still see some hit on a healer:

- **It comes along with good healing gear.** Many caster items carry hit next to spell power and
  intellect, such as Neltharion's Tear with 16 hit. If the item is still the best choice, its hit
  shows up in the **Totals** tab. In 85 healer sets, 40 had at least one item like that.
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
| Armor penetration, more has no effect | 100%, for Arms 90% because Battle Stance gives 10% | 427 / 674 / 1400, Arms 385 / 606 / 1260 |

**Defense** is shown as the character window has it, with the rating from gear in brackets. A level gives 5
points, and the cap is 140 on top of that at every level. Only the rating for a point changes:

| Level | From the level | Cap | Shown as |
|---|---|---|---|
| 60 | 300 | 440 | Defense 440 of 440 (210 rating) |
| 70 | 350 | 490 | Defense 490 of 490 (332 rating) |
| 80 | 400 | 540 | Defense 540 of 540 (689 rating) |
| 80, death knight | 400 + 25 from the Rune of the Stoneskin Gargoyle | 540 | Defense 540 of 540 (566 rating) |

A boss 3 levels above has 5% + 15 x 0.04% = 5.6% crit against a tank without defense from gear, and 140 x 0.04% = 5.6%.

**Expertise** has no target and no score up to level 60. That is a choice, not a rule of the game: bosses
of that level can dodge too, and the cap would be 26 × 2.5 = 65 rating. But only 19 items in the list for
those levels have any, such as Edgemaster's Handguards and Maladath. `/bis weight expertise 100` counts
it again, with that weight at every level, until `/bis weights reset`.

The addon takes off what your talents give, so its numbers can be lower: see "Your talents". With
**Caps first** it goes for defense, then hit, then expertise. Tanks put survival before hit, and
before Molten Core there isn't enough gear for every cap.

Bears with 3 of 3 ranks of Survival of the Fittest have no defense cap in the addon, because that talent
already stops boss crits. Armor penetration isn't part of **Caps first**: it only stops counting at its cap.

## Limits: where a point is worth less

Since 1.7.0 the stats below have limits. A limit is not a cap: nothing to reach. Past it a point counts for less, or
for nothing. In **Totals**, point at a stat to see its limit. Once the best set is past one, there is a line for it
under the character.

| Stat | Limit in the addon | Why |
|---|---|---|
| Haste | Casters and healers, except arcane mages | Casts and the global cooldown can't get shorter than 1 second |
| Crit | Fury, rogues, Enhancement and Balance, at level 80 | Part of the attacks can't crit more often |
| Expertise, tanks | A second stop at 56 points, 459 rating at 80 less your talents | A boss can't parry any more either |
| Armor penetration | The cap, less what a trinket gives while its effect lasts | Points past that are wasted for that moment |
| Block, warrior and paladin tanks | 102.4% together with miss, dodge and parry | Every attack of a boss is avoided or blocked |
| Armor, tanks | 75% less damage. Shown, but not in the score | The best sets stay below it |
| Dodge, parry | None. The Totals tab shows what they come to | See below |
| Defense, hit, expertise, armor penetration | The caps above | |

### Haste

A cast takes its time divided by the speed. For casts of 1.5 seconds and the global cooldown the limit is

    rating = (1.5 / (talents x raid x proc) - 1) x 100 x rating for 1%

The rating for 1% is 32.79 at level 80 and 15.77 at level 70. "Raid" is 1.05 x 1.03 = 1.0815: Wrath of Air
Totem, and Swift Retribution or Improved Moonkin Form. The last column is what a point still counts past the limit.

| Spec | Talents x proc | Limit at 80 | At 70 | Past it |
|---|---|---|---|---|
| Discipline priest | Enlightenment 1.06 x Borrowed Time 1.25 | 154 | 74 | 25% |
| | Without Borrowed Time | 1,012 | 487 | 10% |
| Balance druid | Celestial Focus 1.03 x Nature's Grace 1.2 | 401 | 193 | 55% |
| | Without Nature's Grace | 1,137 | 547 | 45% |
| Restoration druid | Gift of the Earthmother 1.10 x Celestial Focus 1.03 | 735 | 354 | 10% |
| Holy paladin | Judgements of the Pure 1.15 | 676 | 325 | 80% |
| Holy priest | | 1,269 | 611 | 50% |
| Restoration shaman | | 1,269 | 611 | 70% |
| Affliction / Demonology / Destruction | | 1,269 | 611 | 80 / 90 / 60% |
| Fire / Frost mage | | 1,269 | 611 | 80 / 90% |
| Elemental shaman | | 1,269 | 611 | 85% |
| Shadow priest | | 1,269 | 611 | 70% |

- **They agree with the guides** where those have a number: 154, 257, 325 and 434 for Discipline with both, one or no
  raid effect, 401 for Balance, and 735 or 856 with and without Celestial Focus for Restoration druids.
- **What is left past a limit** is the share of the time in longer casts, which still get faster. For damage specs it
  comes from a small model of each rotation, `tools/bis/haste_model.c`, rounded to 5%. For healers it is an **estimate**
  from the usual mix of their spells, because what they cast depends on the raid.
- **No haste limit:** arcane mages, whose Arcane Blast takes 2.5 seconds. Melee specs and tanks, whose global cooldown haste
  doesn't change: they gain faster swings, and those have no limit. Hunters: from 523 rating Steady Shot is no longer than
  the global cooldown for Marksmanship and Survival, but no tested set has more than 407. With a raid's 3% it is 412.
- **Cooldowns** such as Bloodlust or Icy Veins push more casts to 1 second for a moment. They aren't counted.
- **Procs of trinkets** count with their average, as everywhere in the addon.

**Raid effects of others count here,** though they don't for hit. The guides' limits have them, and a mistake costs less
this way. For a Restoration druid the limit is 735 with them and 1,063 without. If the addon left them out, up to 328
rating would count in full in a raid and be worth 10%. If it counts them and they are missing, those 328 are
other stats instead, which are worth nearly as much. While leveling they never count.

`/bis haste N` sets the percent from your group for the spec you have chosen: `/bis haste 0` for none, `/bis haste 3` or `5` for
one of the two. A shaman's own totem and a moonkin's own aura always count. `/bis weights reset` takes it back.

### Crit

**White hits.** Of the hits on a boss 24% are glancing blows, which can't crit, some miss, and the boss takes 4.8% off
your chance. When crit fills all the rest, more of it only helps special attacks:

    limit = 100% - 24% - miss + 4.8%
    miss with two weapons = 27% - hit from gear and talents

| Spec | Miss | Limit | Level, talents, stance and raid | Left for gear | Past it |
|---|---|---|---|---|---|
| Fury | 19.0% | 61.8% | 24.6% | 37.2% | 70% |
| Assassination | 12.4% | 68.4% | 17.7% | 50.7% | 55% |
| Combat | 12.4% | 68.4% | 17.7% | 50.7% | 45% |
| Subtlety | 12.4% | 68.4% | 17.7% | 50.7% | 50% |
| Enhancement | 7.4% | 73.4% | 19.5% | 53.9% | 70% |

- **Left for gear** is crit rating (45.9 for 1%) and agility (83.3 for 1%, for Fury 62.5) with Blessing of Kings.
- **Raid:** 5% from Leader of the Pack or Rampage, 3% from Heart of the Crusader or Master Poisoner, and the agility of
  Strength of Earth Totem and Mark of the Wild. `/bis crit N` sets the percent that others give you.
- **Past it** is an estimate: one less the share of white hits in what crit adds.
- **Balance:** with Lunar Eclipse (40%), talents and raid effects a moonkin has 66.6%, so Starfire always crits from 33.4%
  more. Past that a point counts 60%, from the same model.
- **Not reached,** and so not in the addon: with one two-hander the limit is 80.8%. The highest tested sets have
  69% (Arms), 61% (Retribution), 48% (Blood and Unholy) and 77% (cat), with raid effects. A Frost death knight
  with two weapons comes to 45%, where white hits stop at 65%.
- **Below level 80** there is no crit limit. By a rough estimate with generous raid effects, the sets for the raids of 60
  and 70 reach 59% at most (Fury), below its 61.8%.

### Expertise against parries

A raid boss parries 14% of attacks from the front, and each point of expertise takes off 0.25%. So parries end at
14 / 0.25 = 56 points, as dodges end at 26. For tanks a point counts half between the two, and nothing past 56:

| Level | 26 points | 56 points | With 6 points from talents |
|---|---|---|---|
| 70 | 103 | 221 | 79 and 198 |
| 80 | 214 | 459 | 164 and 410 |

No tested set gets there: the most is 253 rating, for a Protection paladin. **While leveling** it is different. Enemies of your own
level parry 5%, no more than they dodge, so both end at 20 points. Until now a point past 20 still counted half for tanks.
That was wrong, and it changed 4 of 548 leveling sets. Up to level 60 expertise has no score. Damage specs attack from
behind, where nothing parries.

### Armor penetration and trinkets

Some trinkets give a lot of it for a moment. The addon counts the average, but while the effect lasts, less from the rest of
the gear reaches the cap:

| Item | Gives | Share of the time | Wasted from, with a cap of 1,400 |
|---|---|---|---|
| Needle-Encrusted Scorpion | 678 | 11% | 722 |
| Mjolnir Runestone | 665 | 18% | 735 |
| Grim Toll | 612 | 18% | 788 |
| Incisor Fragment (use it) | 291 | 17% | 1,109 |
| Warp-Spring Coil | 142 | 42% | 1,258 |
| Enchant Weapon - Executioner | 120 | 22% | 1,280 |

Icon of Unyielding Courage, Madness of the Betrayer and Badge of the Swarmguard work the same way with less. Two at once are
counted too: each alone, both together, and neither. Point at Armor penetration in **Totals** for the number of your set.

**None of 820 tested sets that use the stat gets there.** The closest is a Blood death knight before Trial of the Crusader with all
raids: 573 + 665 = 1,238 of 1,260. So this changed no set yet. It matters if you give the stat more weight. *Deathbringer's
Will* is not in the list: the addon counts it as strength or agility.

### Block

Miss, dodge, parry and block share one table. Against a boss 3 levels above you each is 0.6% lower, so 100% + 4 x 0.6% = 102.4%
fills it. Then every attack is avoided or blocked. More block does nothing, and more dodge or parry only takes the place of a block:

    miss 5 + 16 x d / (d + 15.3)      d = defense points above the normal maximum x 0.04
    dodge 5 + talents + after(rating + d + agility)      after() is the curve of the next section
    parry 5 + talents + after(rating + d)
    block 5 + talents + d + rating

- **Talents:** Anticipation, Deflection and Shield Specialization 5% each, and Holy Shield 30%, which a paladin can keep up all
  the time. Shield Block and Redoubt come and go, and are not in it: while Shield Block is up, a warrior's table is full anyway.
- **Paladins** get there without any block rating: 110.7% with the best gear of all raids. Two of their sets changed, only in gems.
- **Warriors** don't: 88% with the same gear.
- **In Icecrown** bosses take 20% off dodge, so a paladin going there has 85%.
- **It isn't needed.** Raid bosses can't land crushing blows in this version, so this is a point where block stops, not a goal.

### Armor

Armor takes off armor / (armor + C) of a hit, but never more than 75%, so it stops at 3 x C:

| Boss | C = 85 x (level + 4.5 x (level - 59)) + 400 | Armor for 75% |
|---|---|---|
| 63 | 7,285 | 21,855 |
| 73 | 11,960 | 35,880 |
| 83 | 16,635 | 49,905 |

The tested tanks have at most 43,800 of 49,905 at level 80 (Blood death knight) and 42,600 (bear), with form or presence, talents,
Devotion Aura and Gift of the Wild. Even a set chosen for nothing but armor stays below it at 70 and 80
(`tools/bis/armor_most.py`): 49,600 at most. So the addon shows the number for tanks in **Totals**, and it changes no score.
A trinket or potion for armor can pass it for some seconds in such a set.

### Dodge and parry

The game gives less for each point, by its own formula (x = percent before, C = 88.13 for dodge and 47.00 for parry, k = 0.956;
bears have C = 116.89 and k = 0.972):

    after = x * C / (x + k * C)

That is no reason to lower the score, because a tank who avoids more also gains more from the next percent. Going from
50% to 51% of attacks avoided takes away 2% of the damage, from 0% to 1% only 1%. Both together, for a protection
warrior in the best sets of 25-player and heroic raids:

| Getting ready for | Avoided | 100 dodge rating against 100 stamina, for the time until death | The addon's weights |
|---|---|---|---|
| Naxxramas | 47% | 84% | 90% |
| Ulduar | 48% | 92% | 90% |
| Trial of the Crusader | 50% | 113% | 90% |
| Icecrown Citadel, with its 20% less dodge | 37% | 104% | 90% |
| Icecrown Citadel in its own gear | 44% | 102% | 90% |

A point of dodge does not lose worth against stamina, even in Icecrown. A curve was tried as well. The warrior's last two sets then
died 2 to 4% sooner. Some earlier sets lived 1 to 3% longer, but because the curve valued dodge and parry higher there, not
because it limited them. So the score stays as it was, and **Totals** says what your dodge and parry
come to. This looks at physical hits only, and leaves out block and armor.

**Icecrown** takes 20% off dodge after everything else. A tank who shows less than 20.6% gets nothing from dodge there,
which can happen to a Blood tank.

### Before and after

Of 736 sets for level 60, 70 and 80 (10-player, and all raids at level 80), 64 changed: 62 through haste and crit, two through
block. All of them were past a limit.
Haste of the best set, compared with the lists that come with the WoWSims simulator:

| Spec, getting ready for | 1.6.0 | 1.7.0 | WoWSims |
|---|---|---|---|
| Discipline, Ulduar | 486 | 183 | 164 |
| Discipline, Trial of the Crusader | 534 | 185 | 183 |
| Discipline, Icecrown Citadel | 717 | 330 | 226 |
| Discipline, Ruby Sanctum | 1,271 | 541 | 188 |
| Balance, Ulduar | 722 | 448 | 503 |
| Balance, Trial of the Crusader | 692 | 433 | 369 |
| Balance, Icecrown Citadel | 900 | 587 | 599 |
| Balance, Ruby Sanctum | 1,296 | 1,150 | 1,173 |
| Restoration druid, Icecrown Citadel | 915 | 714 | 845 |
| Restoration druid, Ruby Sanctum | 1,245 | 772 | 850 |
| Fire, Ruby Sanctum | 1,546 | 1,302 | 953 |
| Affliction, Ruby Sanctum | 1,449 | 1,344 | 1,243 |

Their lists also count set bonuses, which this addon doesn't. The most pieces changed for Discipline, up to 11 of 17.

Sources: [Discipline](https://www.icy-veins.com/wotlk-classic/discipline-priest-healer-pve-stat-priority),
[Balance](https://icy-veins.com/wotlk-classic/balance-druid-dps-pve-stat-priority),
[Restoration druid](https://www.icy-veins.com/wotlk-classic/restoration-druid-healer-pve-stat-priority),
[hunters](https://www.engadget.com/2010/03/08/scattered-shots-hunter-stat-caps-hit-crit-haste-and-armor-p/),
[white hits and crit](https://www.engadget.com/2009/11/11/encrypted-text-armor-penetration-and-the-crit-cap-demystified/),
[Chill of the Throne](https://warcraft.wiki.gg/wiki/Chill_of_the_Throne),
[dodge and parry](https://github.com/azerothcore/azerothcore-wotlk/blob/master/src/server/game/Entities/Unit/StatSystem.cpp) (AzerothCore),
[parry, the table of a boss's attacks and armor](https://github.com/azerothcore/azerothcore-wotlk/blob/master/src/server/game/Entities/Unit/Unit.cpp) (AzerothCore),
[26 and 56 expertise, and Holy Shield](https://warcrafttavern.com/wotlk/guides/pve-protection-paladin-stat-priority),
[spells, raid effects and gear lists](https://github.com/wowsims/wotlk) (WoWSims, MIT License).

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

- **Raid effects of others don't count** for these targets, for any spec. For the limits of haste, crit and block they do. The addon can't see who will be in the raid. Misery and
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
  same with and without it. Crit and haste talents only move the limits.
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
  either, except half for tanks in raids, until 56 points. More hit still counts for a fifth to half of its weight for Fury,
  rogues, Frost and Unholy death knights and Enhancement, and nothing for the others. Defense drops
  to its place in the list.
- **Which hit cap:** rogues and Enhancement shamans go for the spell hit cap, the others in the
  damage list for the cap of their own attacks. Protection paladins have no hit cap in the addon.
- **Above a limit:** haste, crit and block count for less or nothing, see "Limits".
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

First check that the AddOns list shows BestInSlot **1.7.0**. On a server with the
module Individual Progression, the window says "Original level 60 and 70 items" at the bottom. New in 1.7.0 and worth a look:

- A level 80 Discipline priest or Balance druid: the line "Haste ..., limit ..." under the character, and Haste in **Totals**
- The real cast time of Wrath, or the global cooldown of a shield, near the limit, with and without the totem
- A tank at 60 and 80: "Defense ... of 440" and "of 540", the same as in the character window. For a death knight with the Rune of
  the Stoneskin Gargoyle too
- A Protection paladin in gear of the last raids: the line "Avoid or block ..., limit 102.4%", with Holy Shield up

Then send:

1. Class, level, talents, and the **Role**, **Spec** and **Getting ready for** buttons
2. The name of the item, and what you expected instead
3. A screenshot of the window, with the **Totals** tab if it is about stats

Assisted with Claude
