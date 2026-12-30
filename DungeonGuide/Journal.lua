-- Written by tools/dungeons/make_journal.py. Do not edit by hand.
local _, shared = ...
-- spell ID = flags~cast time~what it does. I can be interrupted, M magic, C curse, P poison, D disease, E enrage, B bleed
shared.spells = {
[96]="~~Increases the damage of your next melee swing by 100 and causes the target to bleed Damage: 1,248.",
[246]="M~~Slows the enemy's movement by 150% and their attack speed by 35% for 10 sec.",
[421]="I~2 sec cast~Hurls a lightning bolt at the enemy, dealing 191-217 Nature damage and then jumping to additional nearby enemies. Each jump reduces the damage by 30%. Affects 3 total targets.",
[518]="~~Summons a Spawn of Fankriss from the depths of Ahn'Qiraj.",
[568]="~~Deals 4,050-4,950 Arcane damage to all enemies within 10 yards, reducing their movement speed by 70% and knocking them back.",
[747]="~~Summons 2 copies of the caster.",
[785]="~0.5 sec cast~Converted by the powers of the Prophet Skeram, the target is converted and filled with divine power. While converted, the target's spells are cast instantly, damage is increased by 300%, all resistances increased by 50 and movement speed is increased by 40%.Lasts 20 sec.",
[799]="~~",
[802]="~~Increases the health and damage of a nearby scarab.",
[804]="~~Infuses a scarab with energy, causing it to explode after 3 sec.",
[865]="M~~33-37 Frost damage to all enemies within 10 yards. Roots all enemies within 10 yards for 8 sec.",
[1026]="I~2.5 sec cast~Heals a friendly target for 397-455.",
[1467]="~~",
[1557]="~~Increase movement speed by 300",
[1604]="~~A concussive strike dismounts the target and reduces movement speed by 50%.",
[1834]="~~Increases movement speed",
[1881]="~~Summons Hive'Zara Hatchling.",
[1953]="~~Teleports the caster 20 yards forward, unless something is in the way. Also frees the caster from stuns and bonds.",
[2148]="~~Periodically casts Shadow Storm.",
[2767]="M~~A word of darkness that causes 330 Shadow damage over 18 sec.",
[2818]="P~~6 Nature damage every 3 sec to the target for 12 sec. Stacks up to 5 times.",
[2834]="~~Periodically casts Thunderclap.",
[3242]="~~Inflicts normal damage plus 3 to an enemy, stunning it for 2 sec.",
[3356]="IM~1 sec cast~Burns an enemy for 28-32 damage and reduces its Fire resistance by 10 for 45 sec.",
[3391]="~~Gives the caster 2 extra attacks.",
[3417]="~~Adds a chance to do two additional attacks",
[3419]="~~Increases the caster's chance to block by 75% for 6 sec.",
[3490]="~~Increases the caster's attack speed by 75% for 5 sec., but reduces the Physical damage dealt by 15.",
[3609]="P~~Stuns an enemy, rendering it unable to move or attack for 8 sec.",
[3616]="~~15% chance: 12 Nature damage every 3 sec to the target for 30 sec.",
[3815]="IP~1 sec cast~Inflicts 50 Nature damage to nearby enemies every 5 sec. for 45 sec.",
[4962]="~2 sec cast~Immobilizes an enemy and increases the time between its attacks by 100% for 6 sec.",
[5115]="M~~Increases the attack speed of nearby allies by 50% for 6 sec.",
[5174]="I~2 sec cast~Heals the caster for 111-129.",
[5187]="I~2.5 sec cast~Heals the target for 195-243.",
[5200]="~~Summons Defias Blackguard.",
[5208]="IP~2 sec cast~Inflicts normal damage plus 30 to an enemy, then an additional 45 Nature damage every 10 sec. for 1 min.",
[5213]="~2 sec cast~Inflicts Fire damage every 3 sec. to an enemy, increasing the time between its attacks by 54% and its movement by 50% for 15 sec.",
[5568]="~~Inflicts normal damage plus additional damage to nearby enemies.",
[5588]="M~~Stuns the target for 4 sec and interrupts non-player spellcasting for 3 sec.",
[6016]="~~Reduces an enemy's armor by 50% for 20 sec.",
[6077]="M~~Heals the target for 63 every 3 sec for 15 sec.",
[6254]="I~1.8 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing 28-32 Nature damage to each.",
[6304]="~~Inflicts 64-86 damage to an enemy, stunning it for 3 sec.",
[6306]="P~1 sec cast~Inflicts Nature damage to nearby enemies every 5 sec. for 30 sec. Damage: 50.",
[6432]="~~Stuns all enemies within 45 yards for 10 sec.",
[6435]="~~Inflicts 50 damage to an enemy, stunning it for 3 sec.",
[6524]="~~Stuns nearby enemies, rendering them unable to move or attack for 2 sec.",
[6533]="~~Immobilizes an enemy for 2 sec.",
[6607]="~~Stuns an enemy for 1 sec. and has a chance to disarm.",
[6660]="~~Shoots at an enemy, inflicting Physical damage. Damage: 36-48.",
[6713]="~~Disarms an enemy, forcing it to stop wielding its weapon for 5 sec.",
[6742]="M~~Increases an ally's attack speed by 30% for 30 sec.",
[6778]="I~3 sec cast~Heals the target for 636-766.",
[7068]="IC~1.5 sec cast~Reduces healing effects for an enemy by 75% for 15 sec.",
[7121]="~2 sec cast~Creates an anti-magic shell around the caster, giving it magic immunity for 10 sec.",
[7125]="IP~1.5 sec cast~Inflicts 17 Nature damage to an enemy every 6 sec. Also drains 20 mana every 6 sec., transferring it to the caster. Lasts 2 min.",
[7136]="~0.2 sec cast~Roots itself for 10 sec.",
[7160]="~~Attempts to finish off a wounded enemy, inflicting normal damage plus additional damage. Execute can only be used on enemies that have 20% or less health.",
[7164]="~~Assumes a defensive stance. Lasts 3 min.",
[7289]="IC~3 sec cast~Reduces an enemy's Strength and Stamina for 2 min.",
[7295]="IM~2 sec cast~Immobilizes an enemy for 10 sec. and drains 35 health, transferring it to the caster.",
[7366]="~~Assumes an aggressive stance that generates rage when the warrior strikes an opponent. Lasts 4 min.",
[7393]="~~Heal the target for 30,000",
[7399]="M~~Terrifies an enemy, causing it to flee in fear for 4 sec. Only 1 target can be terrified at a time.",
[7481]="~5 sec cast~Its allies within 10 yards: deals 10 more damage with each hit for 5 min.",
[7485]="~~Drains mana from the target.",
[7487]="~1.3 sec cast~Summons Bleak Worg.",
[7489]="~1.3 sec cast~Summons Lupine Horror.",
[7588]="I~3 sec cast~Sends a bolt of dark magic at an enemy, inflicting 222-258 Shadow damage.",
[7621]="C~~Transforms an enemy into a Shadowfang Glutton, enslaving it to the caster's will for 10 sec.",
[7645]="IM~2 sec cast~Takes control of a humanoid enemy up to level 25 for 10 sec., but increases the time between its attacks by 100%.",
[7803]="~~Inflicts 64-86 Nature damage to nearby enemies, stunning them for 5 sec.",
[7948]="IM~3 sec cast~Heals the caster for 38-62 damage every 2 sec. for 20 sec.",
[7964]="M~~Casts a smoke bomb, stunning nearby enemies for 4 sec.",
[7965]="~~Shapeshifts into a serpent for 5 min., increasing attack damage by 50, and increasing the time between attacks by 43%.",
[7967]="IM~2 sec cast~Puts the enemy target to sleep for up to 15 sec. Any hostile action will awaken the target. Only one target can be slept at a time.",
[8040]="IM~2.5 sec cast~Puts the enemy target to sleep for up to 15 sec. Any hostile action will awaken the target. Only one target can be slept at a time.",
[8053]="M~~Instantly sears the target with fire, causing 86 Fire damage immediately and 144 Fire damage over 18 sec. This periodic damage may critically strike and will occur more rapidly based on the caster's spell haste.",
[8142]="M~1 sec cast~Inflicts Physical damage to nearby enemies, knocking them down and immobilizing them for 10 sec. Damage: 150-250.",
[8143]="~~Summons a Tremor Totem with 5 health at the feet of the caster that shakes the ground around it, removing Fear, Charm and Sleep effects from party members within 30 yards. Lasts 5 min.",
[8147]="M~~Inflicts Nature damage to nearby enemies, increasing the time between their attacks by 43% and slowing their movement by 40% for 10 sec.",
[8148]="~~Causes 20 Nature damage to any creature that strikes a nearby party member. Players may only have one aura on them per paladin at any one time. The aura lasts 1 min.",
[8150]="M~~Inflicts 94-106 Nature damage to nearby enemies, stunning them for 2.5 sec.",
[8242]="~~Inflicts damage to an enemy, stunning it for 2 sec. Damage: 20.",
[8245]="IM~1.5 sec cast~Reduces the armor of nearby enemies by 16 for 5 min.",
[8258]="~~Gives additional armor to nearby party members for 4 min.",
[8269]="~~Increases the caster's attack speed and the Physical damage it deals for 2 min.",
[8282]="IC~2 sec cast~Increases the Physical damage taken by an enemy by 1 for 2 min.",
[8285]="~~Inflicts normal damage plus 7 to nearby enemies, stunning them for 2.5 sec.",
[8286]="~1.5 sec cast~Summons Boar Spirit.",
[8292]="~2.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing 138-156 Nature damage to each.",
[8358]="~~Restores the caster's mana.",
[8361]="~~Makes the caster immune to all attacks and spells for 2 sec.",
[8362]="IM~2 sec cast~Heals an ally every 3 sec. for 20 sec.",
[8374]="~~Lashes out in a vicious arc, inflicting damage to enemies in a cone in front of the caster.",
[8376]="~0.5 sec cast~Summons an Earthgrab Totem that lasts 30 sec. and periodically immobilizes nearby enemies.",
[8379]="~~Disarms an enemy, forcing it to stop wielding its weapon for 10 sec.",
[8398]="IM~2 sec cast~Inflicts 226-240 Frost damage to nearby enemies, reducing their movement speed by 50% for 8 sec.",
[8399]="IM~1.3 sec cast~Puts nearby enemies to sleep for up to 10 sec. Any damage caused will awaken them.",
[8435]="~2 sec cast~Inflicts Nature damage to enemies in a cone in front of the caster. Damage: 5.",
[8515]="~~Itself: attacks 16% faster.",
[8555]="~~Inflicts 200 damage to an enemy and forces it to feign death for up to 5 min.",
[8599]="E~~Enrages, increasing physical damage and attack speed for 2 min.",
[8600]="ID~4.5 sec cast~Inflicts 250 Nature damage to an enemy, then an additional 11 damage every 5 sec. for 3 min.",
[8814]="I~3 sec cast~Calls down a pillar of flame, burning all enemies in a selected area for 93-107 Fire damage and an additional 50 damage every 3 sec. for 9 sec.",
[8876]="~~Adds a chance to do two additional attacks",
[8988]="IM~1.5 sec cast~Silences nearby enemies, preventing them from casting spells for 10 sec.",
[8989]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 10 sec., inflicting weapon damage plus 1 every 2 sec. Grants the caster temporary magic immunity.",
[8994]="IM~1 sec cast~Banishes an enemy, preventing all action but making it invulnerable for up to 15 sec. Only one target can be banished at a time.",
[9080]="~~Inflicts 20% weapon damage to an enemy, reducing its movement speed for 10 sec.",
[9128]="~~Increases the melee attack power of nearby party members for 2 min.",
[9143]="~2 sec cast~Bombs all enemies in a selected area, inflicting Fire damage.",
[9256]="~~Puts nearby enemies to sleep for up to 10 sec. Any damage caused will awaken them.",
[9433]="M~~Sends out a blast wave of magic, inflicting 186-198 Arcane damage to nearby enemies.",
[9435]="~5 sec cast~638-862 Fire damage to all enemies within 30 yards.",
[9438]="~~Immune to all attacks and spells. Cannot attack. Lasts 8 sec.",
[9459]="M~~Reduces the physical damage dealt by the target.",
[9481]="I~2.5 sec cast~Smites an enemy, inflicting Holy damage. Damage: 135-165.",
[9482]="IM~1 sec cast~Increases the Fire damage taken by an enemy by 100 for 30 sec.",
[9532]="I~3 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 64-86.",
[9573]="I~2 sec cast~Inflicts 10 Fire damage to enemies in a cone in front of the caster.",
[9613]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 64-86.",
[10101]="~~Inflicts normal damage plus 30 to an enemy and knocks it back.",
[10132]="~~Summons Sand Storm.",
[10180]="IM~3 sec cast~Slows the target by 40% for 9 sec. 353-383 Frost damage to the target. The target: is healed for 0% more for 9 sec.",
[10252]="~channeled~",
[10258]="~5 sec cast~",
[10259]="~channeled~",
[10310]="~~Heals a friendly target for an amount equal to the Paladin's maximum health and restores 550 of their mana. If used on self, the Paladin cannot be targeted by Divine Shield, Divine Protection, Hand of Protection, or self-targeted Lay on Hands again for 2 min. Also cannot be used on self within 30 sec of using Avenging Wrath.",
[10341]="~~Deals Nature damage to nearby enemies. Damage: 50.",
[10405]="~~Itself: 640 more armor.",
[10461]="~~",
[10887]="~~Pummels nearby enemies for normal damage plus 10 and interrupts any spell being cast 75% of the time for 5 sec.",
[10966]="~~Inflicts normal damage plus 50 to an enemy, knocking it back.",
[11082]="~2 sec cast~Inflicts 5 Nature damage to enemies in a cone in front of the caster.",
[11084]="~~Instantly throws a bolt of lightning at an enemy, inflicting 261-277 Nature damage.",
[11085]="~2.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing 138-156 Nature damage to each.",
[11086]="~~Casts a Ward of Zum'rah totem, which lasts 20 sec. and periodically summons a Skeleton of Zum'rah. Each Skeleton lasts 20 sec.",
[11089]="~~Immune to Physical damage for 30 sec. Immune to Shadow damage for 30 sec.",
[11130]="~~Inflicts normal damage plus 30 to nearby enemies and knocks them back.",
[11131]="I~1.5 sec cast~Shoots a bolt of ice, inflicting 350-400 Frost damage to an enemy and slowing its movement by 50% for 10 sec.",
[11307]="~~Causes the shaman's active Fire totem to emit a wave of flames, inflicting 396-442 Fire damage to enemies within 10 yards of the totem.",
[11428]="~~Inflicts 32-48 damage to an enemy, stunning it for 2 sec.",
[11443]="IM~3 sec cast~Increases the time between an enemies attacks by 100% and slows its movement by 50%, in addition to reducing its Strength by 50%. Lasts 15 sec.",
[11511]="~~",
[11647]="~~Wraps the caster in a shield that lasts up to 30 sec., absorbing a maximum of 781 Physical or magical damage. While the shield holds, spells will not be interrupted by Physical attacks.",
[11836]="IM~2.5 sec cast~Stuns an enemy and inflicts Frost damage every 3 sec. for 10 sec. Damage: 93-107.",
[11876]="~~Inflicts normal damage plus 23 to nearby enemies, knocking them back and stunning them for 5 sec.",
[11892]="IC~3 sec cast~Reduces nearby enemies' Strength by 1 and Stamina by 1 for 2 min.",
[11894]="~~Summons a Servant of Antu'sul to assist you.",
[11895]="I~1 sec cast~Heal your target for 2,220-2,580.",
[11899]="I~2 sec cast~Summons a ward that lasts 30 sec. and periodically heals allies in an area around it.",
[11902]="~~Inflicts normal damage plus 50 to nearby enemies and knocks them back.",
[11969]="~2 sec cast~Inflicts Fire damage to nearby enemies. Damage: 100-112.",
[11970]="~2 sec cast~Inflicts Fire damage to nearby enemies. Damage: 100-112.",
[11971]="~~Hacks at an enemy's armor, reducing it per Sunder Armor. Can be applied up to 5 times. Lasts 30 sec.",
[11972]="~~Bashes an enemy with the caster's shield, inflicting Physical damage and interrupting the spell being cast. Damage: 10.",
[11974]="M~~Wraps an ally in a shield that lasts up to 30 sec., absorbing damage. While the shield holds, spell channeling will not be affected by damage taken.",
[11976]="~~Strikes at an enemy, inflicting weapon damage plus additional damage.",
[11978]="~~Kicks an enemy dealing damage, interrupting the spell being cast for 6 sec. Damage: 2.",
[12020]="C~~Inflicts 10 Shadow damage to nearby enemies after 60 sec.",
[12024]="~~Immobilizes an enemy for 5 sec.",
[12039]="I~3 sec cast~Calls upon Holy magic to heal an ally.",
[12040]="M~~Surrounds the caster with a shield woven of Shadow magic. The shield lasts 30 sec., absorbs Physical or magical damage, and inflicts Shadow damage to melee attackers. Damage: 10.",
[12096]="IM~1.5 sec cast~Strikes fear in an enemy, causing it to flee in terror for up to 8 sec. Only 1 target can be feared at a time.",
[12097]="~~Reduces an enemy's armor by 75% for 20 sec.",
[12098]="IM~1 sec cast~Puts an enemy to sleep for up to 20 sec. Any damage caused will awaken the target. Only one target can be asleep at a time.",
[12167]="I~3 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 96-128.",
[12169]="~~Increases the caster's chance to block by 75% for 5 sec., but will only block 1 attack.",
[12252]="~~Immobilizes enemies in a cone in front of the caster for 10 sec.",
[12255]="C~~Reduces the casting speed of nearby enemies by 15%, and increases the time between their attacks by 18%. Lasts 15 min.",
[12466]="I~3 sec cast~Inflicts Fire damage to an enemy. Damage: 128-172.",
[12468]="I~3 sec cast~Calls down a pillar of flame, burning all enemies in a selected area and inflicting additional damage every 2 sec. for 8 sec. Damage: 114-132.",
[12470]="~2 sec cast~Inflicts Fire damage to nearby enemies. Damage: 148-170.",
[12471]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 96-128.",
[12479]="~~",
[12491]="I~3 sec cast~Calls upon Nature magic to heal an ally.",
[12492]="I~3 sec cast~Calls upon Nature magic to heal an ally.",
[12493]="C~~Reduces the Physical damage dealt by an enemy for 2 min.",
[12540]="~~Inflicts 20 damage to an enemy and incapacitates it for up to 4 sec. You will automatically stop attacking. Target must be facing you. Any damage received by the stunned target will revive it.",
[12542]="IM~1.5 sec cast~Strikes fear in an enemy, causing it to flee in terror for 4 sec. Only 1 target can be feared at a time.",
[12548]="M~~Inflicts Frost damage to an enemy and reduces its movement speed for 8 sec. Damage: 89-95.",
[12555]="~~Pummels an enemy for 15 damage and interrupts the spell being cast for 5 sec.",
[12611]="M~~Inflicts Frost damage to enemies in a cone in front of the caster, reducing their movement speed for 8 sec. Damage: 98-126.",
[12642]="~~Summons a Frost Spectre.",
[12674]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 8 sec. Damage: 98-112.",
[12675]="IM~3 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 143-193.",
[12734]="~~Inflicts Physical damage to nearby enemies, stunning them for 2 sec. Damage: 96-128.",
[12739]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 128-172.",
[12742]="IM~2 sec cast~Burns an enemy, then inflicts additional Fire damage every 3 sec. for 21 sec. Damage: 28.",
[12747]="M~1.5 sec cast~Entangles an enemy in roots, inflicting Nature damage every 3 sec. and immobilizing it for up to 10 sec. Damage: 10.",
[12787]="~~Adds a chance to do two additional attacks.",
[12795]="~~The caster enrages, increasing damage and attack speed for 2 min.",
[12882]="~~Strikes enemies in a cone in front of the caster, knocking them back.",
[12884]="~~Inflicts 10 Nature damage and an additional 2 damage every 5 sec. to enemies in a cone in front of the caster. Lasts 45 sec.",
[12887]="~~Inflicts normal damage plus 50 to enemies in a cone in front of the caster, knocking them back.",
[12888]="M~~Drives an enemy target temporarily insane, speeding its attacks by 50% and its movement by 80%, as well as causing it to attack its own allies for 6 sec.",
[12889]="C~~Forces nearby enemies to speak in Demonic, reducing their casting speed by 50% for 15 sec. Only one curse per warlock can be active on any one target.",
[12890]="IM~1 sec cast~Lulls an enemy into a deep sleep for 15 sec., rendering it unable to act, but also making it invulnerable.",
[13005]="M~~Stuns an enemy, rendering it unable to move or attack for 6 sec.",
[13009]="~~Knocks an enemy back.",
[13022]="~~Reflect fire and arcane spells back at the caster",
[13323]="IM~1.5 sec cast~Transforms an enemy into a sheep, forcing it to wander around for up to 8 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[13338]="C~~Forces an enemy to speak in Demonic, reducing its casting speed by 50% for 15 sec. Only one curse per warlock can be active on any one target.",
[13342]="~~Inflicts Fire damage to an enemy. Damage: 165-195.",
[13376]="~~Deals Fire damage to all nearby enemies.",
[13704]="M~~Lets out a psychic scream, causing up to 5 nearby enemies to flee for 6 sec.",
[13728]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 2 sec. Damage: 110-120.",
[13729]="M~~Instantly burns an enemy, then inflicts additional Fire damage every 3 sec. for 12 sec. Damage: 48.",
[13730]="~~Reduces the melee attack power of nearby enemies for 30 sec.",
[13736]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 2 sec. and inflicts normal damage plus a bonus.",
[13738]="B~~Inflicts Physical damage to an enemy every 3 sec. for 15 sec. Damage: 26.",
[13745]="IM~1.5 sec cast~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 138-150.",
[13747]="M~~Increases the time between nearby enemies' attacks and casting time by 54% and slows their movement by 60% for 10 sec.",
[13748]="I~1 sec cast~Hurls a magical bolt at an enemy, inflicting Arcane damage. Damage: 92-124.",
[13787]="M~~Protects the caster, increasing armor, Shadow resistance and health regeneration for 30 min.",
[13879]="~~25% chance: 93-107 Fire damage to the target. 25% chance: 50 Fire damage every 3 sec to the target for 30 sec. 25% chance: the target: 250 less armor for 30 sec.",
[13880]="~~Splashes the target with Magma, melting its armor, dealing Fire damage and additional Fire damage for 30 sec. Damage: 93-107.",
[13895]="~4 sec cast~1,388-1,612 Fire damage to all enemies within 5 yards. Summons Spawn of Bael'Gar.",
[13899]="I~2 sec cast~Calls down a pillar of flame, burning all enemies in a selected area for 324-376 Fire damage and an additional 185-215 damage every 3 sec. for 30 sec.",
[13900]="I~1.5 sec cast~Inflicts Fire damage to all enemies in a selected area. Damage: 510-690.",
[13953]="~~Consecrates the caster's weapon, inflicting additional damage on its next attack. All damage inflicted is based on Holy magic.",
[14032]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 36.",
[14033]="I~3 sec cast~Burns 272-300 mana of the target.",
[14099]="~~Inflicts normal damage plus a bonus to an enemy, knocking it back.",
[14100]="~~Causes nearby enemies to flee in fear for 5 sec.",
[14331]="B~~Inflicts Physical damage to an enemy every 3 sec. for 15 sec. Damage: 34.",
[14443]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 3 targets for normal damage plus 50.",
[14514]="~~Teleports the caster 20 yd. forward unless something is in the way. Also frees the caster from any bonds.",
[14515]="IM~2 sec cast~Takes control of a humanoid enemy up to level 25 for 15 sec.",
[14516]="~~Strikes at an enemy, inflicting increased melee damage.",
[14744]="~~Increases the damage dealt by the caster by 30 for 3 min.",
[14872]="~~Increases the caster's attack speed by 50% and increases the Physical damage it deals by 50 for 15 sec.",
[14873]="~~Inflicts normal damage plus 1 to an enemy.",
[14875]="C~~Curses an enemy with agony, inflicting Shadow damage every 3 sec. over 30 sec. Only one curse per warlock can be active on any one target. Damage: 34.",
[14887]="I~3 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 96-128.",
[14907]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 8 sec. Damage: 28-32.",
[15038]="~~Summons a Scorching Totem at the caster's feet. Totem lasts 35 sec. and attacks a nearby enemy every 2 sec.",
[15039]="M~~Instantly burns an enemy, then inflicts additional Fire damage every 3 sec. for 12 sec. Damage: 48.",
[15041]="M~~Surrounds the caster with a shield that lasts 1 min. and can absorb a fixed amount of Fire damage.",
[15043]="IM~3 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 96-128.",
[15044]="M~~Surrounds the caster with a shield that lasts 1 min. and can absorb a fixed amount of Frost damage.",
[15062]="~~Reduces the Physical and magical damage taken by the caster by 75% for 10 sec.",
[15087]="~~Increases the rogue's chance to dodge by 50% for 15 sec.",
[15089]="M~~Inflicts Frost damage to an enemy and reduces its movement speed for 8 sec. Damage: 89-95.",
[15090]="M~~Dispels magic on the target, removing 1 harmful spell from an ally or 1 beneficial spell from an enemy.",
[15092]="~~Summons Voidwalker Minions.",
[15095]="I~2 sec cast~Burns an enemy, inflicting Fire damage. Damage: 121-139.",
[15232]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 192-258.",
[15244]="M~~Inflicts Frost damage to enemies in a cone in front of the caster, reducing their movement speed for 8 sec. Damage: 132-168.",
[15245]="I~3 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 128-172.",
[15282]="~~",
[15284]="~~Inflicts 110% of normal melee damage to an enemy and its nearest allies, affecting up to 3 targets.",
[15285]="~~Inflicts Fire damage to nearby enemies. Damage: 128-172.",
[15305]="I~3 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 278-322.",
[15346]="M~~Surrounds an ally with a seal that lasts 30 sec. Every time the sealed character strikes an enemy, the sealed character gains health.",
[15453]="IM~1.5 sec cast~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 275-300.",
[15470]="C~~Forces nearby enemies to speak in Demonic, reducing their casting speed by 50% for 15 sec. Only one curse per warlock can be active on any one target.",
[15471]="~~Immobilizes an enemy, increases the time between its attacks by 100%, and prevents it from casting spells for 8 sec.",
[15472]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 255-345.",
[15474]="~~Immobilizes nearby enemies for 10 sec.",
[15475]="P~~Inflicts 510-690 Nature damage and additional Nature damage every 5 sec. to nearby enemies for 2 min.",
[15487]="M~~Silences the target, preventing them from casting spells for 5 sec. Non-player victim spellcasting is also interrupted for 3 sec.",
[15493]="I~2.5 sec cast~Calls upon Holy magic to heal an ally.",
[15496]="~~Inflicts 110% of normal melee damage to an enemy and its nearest ally.",
[15501]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 2 sec. Damage: 164-180.",
[15503]="~~Uses a Holy elixir to heal the caster.",
[15504]="~~Uses a Holy elixir to heal the caster.",
[15507]="M~~Surrounds the caster with 3 balls of lightning that have a 50% chance of striking melee or ranged attackers for Nature damage. Each time the lightning shield strikes, a ball of lightning dissipates. Thus, the shield expires after 10 min. or after it has struck 3 times.",
[15530]="IM~3 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 167-225.",
[15531]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 8 sec. Damage: 111-129.",
[15534]="IM~1.5 sec cast~Transforms an enemy into a sheep, forcing it to wander around for up to 20 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[15537]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 160-216.",
[15548]="M~~Inflicts Nature damage to nearby enemies, increasing the time between their attacks and slowing their movement for 10 sec. Damage: 35-39.",
[15550]="~~Inflicts Physical damage to nearby enemies.",
[15570]="M~~Burns an enemy, then inflicts additional Fire damage every 3 sec. for 21 sec. Damage: 42.",
[15572]="~~Hacks at an enemy's armor, reducing it more per Sunder Armor. Can be applied up to 5 times. Lasts 30 sec.",
[15577]="~~Attacks nearby enemies in a whirlwind of steel that inflicts normal damage plus 200.",
[15578]="~~Attacks nearby enemies in a whirlwind of steel that inflicts normal damage plus 100.",
[15580]="~~Strikes at an enemy, inflicting increased melee damage.",
[15581]="~~Inflicts normal damage plus a bonus to an enemy.",
[15582]="~~Inflicts normal damage plus 30 to an enemy, but only if attacking from behind.",
[15583]="B~~Inflicts Physical damage to an enemy every 2 sec. for 10 sec. Damage: 30.",
[15585]="I~3 sec cast~Invokes Holy magic to heal nearby party members.",
[15586]="I~3.5 sec cast~Calls upon Holy magic to heal an ally.",
[15587]="I~1.5 sec cast~Inflicts Shadow damage to an enemy. Damage: 139-161.",
[15588]="M~~Inflicts Nature damage to nearby enemies, increasing the time between their attacks and slowing their movement for 10 sec. Damage: 71-79.",
[15589]="~~Attacks nearby enemies in a whirlwind of steel that inflicts normal damage plus a bonus.",
[15593]="~~Inflicts Physical damage to nearby enemies, knocking them back and stunning them for 8 sec.",
[15605]="~~Instantly throws a bolt of lightning at an enemy, inflicting Nature damage. Damage: 273-293.",
[15609]="~0.5 sec cast~Immobilizes nearby enemies for 6 sec. and inflicts Physical damage. Damage: 139-161.",
[15614]="~~Kicks an enemy dealing damage, interrupting the spell being cast for 6 sec. Damage: 4.",
[15615]="~~Pummels an enemy for 45 damage and interrupts the spell being cast for 5 sec.",
[15616]="M~~Instantly burns an enemy, then inflicts additional Fire damage every 3 sec. for 12 sec. Damage: 96.",
[15618]="~~Inflicts 4 damage to an enemy, stunning it for 2 sec.",
[15620]="~~Shoots at an enemy, inflicting Physical damage. Damage: 72-96.",
[15636]="~~Surrounds the caster in flames for 10 sec., giving the caster magic immunity and the ability to inflict 170-230 Fire damage to an enemy on attack.",
[15654]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 48.",
[15655]="~~Inflicts damage to an enemy, stunning it for 2 sec. Damage: 40.",
[15657]="~~Inflicts normal damage plus 20 to an enemy, but only if attacking from behind.",
[15659]="I~3 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing Nature damage to each. Damage: 139-161.",
[15668]="I~2 sec cast~Inflicts Fire damage to all enemies in a selected area. Damage: 255-345.",
[15708]="~~Inflicts 300% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[15716]="E~~Increases the caster's attack speed by 30% and Physical damage dealt for 2 min.",
[15746]="~1 sec cast~Hatches a black dragon egg.",
[15749]="~~Charges an enemy, knocking it back and inflicting normal damage plus 150.",
[15786]="~~Summons an Earthbind Totem that lasts 45 sec. and periodically reduces the movement speed of nearby enemies to 50% of normal.",
[15790]="I~channeled~Launches magical missiles at an enemy, inflicting Arcane damage each second for 5 sec. Damage: 50.",
[15801]="I~3 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 128-172.",
[15847]="~~Inflicts 925-1,075 damage on enemies in a cone behind the caster, knocking them back.",
[15982]="I~3 sec cast~Calls upon Nature magic to heal an ally.",
[16006]="I~3 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing Nature damage to each. Damage: 185-215.",
[16075]="~1 sec cast~Hurls a massive axe at a random enemy, dealing 1,750 damage and stunning them for 2 sec.",
[16097]="M~~Transforms nearby enemies into frogs, rendering them unable to attack or cast spells for 10 sec.",
[16098]="IC~2 sec cast~Increases the Physical damage taken by nearby enemies by 2 for 10 min.",
[16099]="~2 sec cast~Inflicts Frost damage to enemies in a cone in front of the caster, stealing their mana and reducing their movement speed for 10 sec. Damage: 128-172.",
[16100]="~~Shoots at an enemy, inflicting Physical damage. Damage: 143-193.",
[16104]="M~~Stuns enemies in a cone in front of the caster, rendering them unable to move or attack for 6 sec.",
[16128]="D~~Inflicts Nature damage to an enemy every 10 seconds and increases the Physical damage it takes for 3 min. Damage: 45.",
[16144]="~~Inflicts Fire damage to an enemy. Damage: 360.",
[16170]="M~~Increases an ally's attack speed by 60% for 30 sec.",
[16172]="~~Reduces an enemy's Stamina for 20 sec.",
[16244]="~~Reduces the melee attack power of nearby enemies for 30 sec.",
[16245]="~~",
[16247]="IC~2 sec cast~Curses an enemy for 3 min., giving it 50% chance to take 38-82 damage on attack.",
[16328]="~~Summons Warchief Rend Blackhand.",
[16337]="M~~Increasing the hit chance of Gyth and Rend by 20% and reduces their damage taken by 25% for 5 min.",
[16350]="M~~Sends out an ice blast that stuns and damages enemies in a cone in front of the caster, then inflicts additional Frost damage every 3 sec. for 10 sec. Damage: 139-161.",
[16359]="~~Shoots a cloud of acidic breath at enemies in a cone in front of the caster, reducing their armor and inflicting Nature damage every 5 sec. for 30 sec. Damage: 15.",
[16373]="~~Increases Fire resistance by 75 for 30 sec.",
[16390]="I~2 sec cast~Inflicts 20 Fire damage to enemies in a cone in front of the caster.",
[16391]="~~The target: 75 more resistance for 30 sec.",
[16392]="~~The target: 75 more resistance for 30 sec.",
[16419]="I~2.5 sec cast~Calls down a pillar of flame, burning all enemies in a selected area and inflicting additional damage every 2 sec. for 8 sec. Damage: 342-396.",
[16467]="~~Transforms Kirtonos into the form of a vampire.",
[16468]="P~~Poisons nearby enemies. Until the poison is entirely removed from the bloodstream by a knowledgeable medical professional, it will periodically immobilize a poisoned individual and any nearby allies.",
[16495]="~~Drains 100 health from an enemy, healing the caster for up to twice that amount.",
[16496]="~~Shoots at an enemy, inflicting Physical damage. Damage: 215-289.",
[16497]="~2 sec cast~Hurls a stun bomb, inflicting normal damage plus 1 to all enemies in a selected area and stunning them for 5 sec.",
[16508]="~~Roars at an enemy, paralyzing it with terror for 8 sec. and causing all other nearby enemies to flee in fear.",
[16509]="B~~Inflicts Physical damage to an enemy every 3 sec. for 15 sec. Damage: 27.",
[16565]="I~1.5 sec cast~Wails with anguish, inflicting Shadow damage to an enemy. Damage: 213-287.",
[16583]="~~Instantly lashes an enemy with dark magic, inflicting Shadow damage. Damage: 47-53.",
[16636]="~~Charges at an enemy, knocking it back and inflicting normal damage plus 300.",
[16727]="~~Inflicts normal damage plus 50 to nearby enemies, stunning them for 5 sec.",
[16740]="~~Knocks back all enemies within 5 yards.",
[16785]="~~Inflicts Fire damage to nearby enemies, knocking them back. Damage: 232-268.",
[16788]="~3 sec cast~Inflicts Fire damage to an enemy. Damage: 193-259.",
[16789]="~~Increases the Physical damage dealt by the caster by 50 and speeds its attack by 50% for 15 sec.",
[16791]="~~Physical damage dealt is increased by 15. Attack speed increased by 4%. Lasts 1 min.",
[16793]="~~Drains 250 health from an enemy, transferring it to the caster.",
[16798]="IM~1 sec cast~Lulls an enemy to sleep for up to 10 sec. Any damage caused will awaken the target. Only one target can be asleep at a time.",
[16805]="~~Sets an enemy aflame, inflicting 3,000 Fire damage over 10 sec. and sending it into a state of panic. While the target is affected, the flames periodically scorch its nearby allies for 300 damage as well.",
[16856]="~~Inflicts 200% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[16867]="C~~Reduces nearby enemies' chance to hit by 10% for 12 sec.",
[16869]="I~1.5 sec cast~Stuns an enemy, rendering it unable to move or attack for 10 sec.",
[17139]="M~~Wraps an ally in a shield that lasts up to 30 sec, absorbing Physical or magical damage. While the shield holds, spells will not be interrupted by Physical attacks.",
[17172]="M~~Transforms an enemy into a frog, rendering it unable to attack or cast spells for 5 sec.",
[17207]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 2 sec. and inflicts normal damage plus 50.",
[17228]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 128-172.",
[17235]="~1 sec cast~Summons an Undead Scarab.",
[17238]="IM~channeled~Drains health from an enemy over 5 sec, transferring it to the caster.",
[17274]="I~6 sec cast~Inflicts Fire damage to an enemy, then additional damage every 3 sec. for 12 sec. Damage: 637-739.",
[17277]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 6 sec. Damage: 81-93.",
[17279]="~~Calls for the Crimson Riflemen to assist Cannon Master Willey.",
[17287]="I~1.5 sec cast~Inflicts Shadow damage to an enemy, but causes a high amount of threat. Damage: 370-430.",
[17293]="IM~1 sec cast~Stuns an enemy and inflicts 1,600 Fire damage over 8 sec.",
[17307]="~~Inflicts normal damage plus 300 to an enemy, knocking it back and stunning it for 6 sec.",
[17313]="I~channeled~Slows the target by 50% for 3 sec.",
[17366]="~~Inflicts Fire damage to nearby enemies. Damage: 197-227.",
[17399]="~~Instantly lashes nearby enemies with dark magic, inflicting Shadow damage. Damage: 210-242.",
[17430]="~~Summons Anubisath Swarmguard.",
[17431]="~~Calls an Anubisath Warrior to assist you for 40 sec.",
[17470]="~~Drains 925-1,075 health from an enemy, transferring it to the caster.",
[17492]="~~Inflicts Fire damage to an enemy, stunning it for 5 sec. Damage: 240.",
[17503]="IM~2 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 167-225.",
[17695]="~~Surrounds the caster with an aura that periodically reduces the Shadow resistance of nearby enemies by 100. The aura lasts until cancelled.",
[17773]="~~Summons 15 illusions to aid the caster in combat and distract the enemy. Illusions last 30 sec.",
[17820]="IC~1.5 sec cast~Reduces healing effects for nearby enemies by 75% for 15 sec.",
[17843]="I~1.5 sec cast~Calls upon Holy magic to heal an ally.",
[17950]="~1 sec cast~Teleports an enemy to one of 6 locations within Scholomance.",
[18072]="~~Inflicts normal damage plus 50 to an enemy, knocking it back.",
[18099]="M~~Blasts nearby enemies for Frost damage, knocking them back and reducing their movement speed for up to 10 sec. Damage: 139-161.",
[18103]="~~Backhands an enemy, stunning it for 2 sec.",
[18144]="~~Inflicts normal damage plus 54 to enemies in a cone in front of the caster, stunning them for 2 sec.",
[18149]="ID~2 sec cast~Infects an enemy for 2 min., causing it to inflict 9 Nature damage to its nearby allies every 15 sec.",
[18151]="D~~Reduces an enemy's Nature resistance by 6 for 2 min.",
[18173]="~~Damage done increased by 100%. Spells cast are all instant. Reduces max health by 5% every second. Deals 4,376-5,624 damage to surrounding allies on death.",
[18266]="C~~Curses an enemy with agony, inflicting Shadow damage every 3 sec. over 15 sec. Only one curse per warlock can be active on any one target. Damage: 17.",
[18267]="C~~Reduces the Physical damage dealt by an enemy for 30 sec. Only one curse per warlock can be active on any one target.",
[18327]="IM~1.5 sec cast~Silences nearby enemies, preventing them from casting spells for 10 sec.",
[18368]="~~Strikes at an enemy, inflicting increased melee damage.",
[18376]="IM~2 sec cast~Corrupts nearby enemies, inflicting Shadow damage every 3 sec. for 24 sec. Damage: 60.",
[18392]="I~3 sec cast~Inflicts 4,713-5,287 Fire damage to all enemies in a selected area.",
[18399]="I~3 sec cast~Calls down a pillar of flame, burning all enemies in a selected area and inflicting additional damage every 2 sec. for 8 sec. Damage: 152-176.",
[18431]="I~2.5 sec cast~Releases a bellowing roar, which fears all enemies for 3 sec.",
[18435]="I~2 sec cast~Inflicts 18,850-21,150 Fire damage to enemies in a cone in front of the caster.",
[18500]="~0.5 sec cast~Inflicts 21,678-24,322 damage to enemies in a cone in front of the caster, knocking them back. This effect ignores armor.",
[18670]="~~Inflicts normal damage plus 30 to an enemy and knocks it back.",
[18702]="IC~2 sec cast~Reduces an enemy's Strength by 50 and Stamina by 50 for 1 min.",
[18763]="IM~3.5 sec cast~Stuns an enemy and inflicts Frost damage every 3 sec. for 15 sec. Damage: 139-161.",
[18765]="~~Causes the caster's next 5 melee attacks to strike an additional nearby enemy. This battle frenzy is tiring, however, and lasts 20 sec. at most.",
[18813]="~~Inflicts normal damage plus 30 to an enemy and knocks it back.",
[18943]="~~Gives the caster 1 extra attack.",
[19128]="~~Inflicts 60-80 damage to an enemy and its nearest allies, stunning them for 2 sec. Affects up to 5 targets.",
[19130]="~~Instantly counterattack an enemy for 77-103 damage. Revenge must follow a block, dodge, or parry.",
[19134]="~~Shouts at nearby enemies causing them to flee in fear for 6 sec.",
[19137]="M~~Increases the time between nearby enemies' attacks by 54% and slows their movement by 60% for 20 sec.",
[19319]="~~Bites an enemy, inflicting Physical damage.",
[19408]="M~~Panics nearby enemies, causing them to flee in fear for 8 sec.",
[19411]="~~Throws a Lava Bomb at an enemy, inflicting 3,200 Fire damage over 8 sec.",
[19451]="E~~Decreases the time between your attacks by 150% for 8 sec.",
[19460]="~~Instantly lashes an enemy with dark magic, inflicting Shadow damage. Damage: 419-485.",
[19471]="~~Charges at an enemy, knocking it back and inflicting normal damage plus 150.",
[19492]="~~Dispels magic on nearby enemies, removing 1 beneficial spell effect.",
[19496]="M~~Reduces the movement speed of nearby enemies by 60% for 15 sec.",
[19497]="~~Deals 1,850-2,150 Fire damage to all nearby enemies, knocking them back.",
[19516]="~~Increases the caster's attack speed.",
[19593]="~~Explode, hurting all nearby enemies for damage proportional to distance.",
[19595]="~~Reflect Shadow and Frost spells back at their caster",
[19632]="~~Inflicts normal damage plus 50 to an enemy and its nearest allies, affecting up to 10 targets.",
[19659]="M~~Burns 400 mana from nearby enemies every 3 sec. for 5 min. Each point of mana that is destroyed also damages the target from which it is consumed.",
[19695]="~~Surrounds the caster with an inferno that periodically inflicts Fire damage to nearby enemies for 8 sec. While the caster is aflame, he/she cannot move or use his/her abilities.",
[19702]="M~~Inflicts 2,000 Shadow damage to nearby enemies after 10 sec.",
[19703]="C~~Curses nearby enemies, increasing the costs of their spells and abilities by 100% for 5 min. This cost increase applies to all spells and abilities, whether they cost mana, rage, or energy.",
[19712]="IM~0.5 sec cast~Sends out a blast wave of magic, inflicting 925-1,075 Arcane damage to nearby enemies.",
[19713]="C~~Increases the magical damage taken by nearby enemies by 100% for 5 min.",
[19714]="M~~Reduces the magical damage taken by the caster by 50% for 30 sec.",
[19715]="~~Counters the spellcasting of nearby enemies, preventing any spell from that school of magic from being cast for 10 sec. Generates a high amount of threat.",
[19716]="C~~Reduces healing effects for nearby enemies by 75% for 5 min.",
[19717]="~~Calls down a molten rain, burning all enemies in a selected area for 925-1,075 Fire damage every 2 sec. for 6 sec.",
[19728]="I~0.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 2,250-2,750 Shadow damage.",
[19773]="~0.5 sec cast~Sears the soul of your bound subject, instantly forfeiting his life to empower you.",
[19774]="~10 sec cast~Beckoned from his slumber deep beneath the molten core, Ragnaros, the Fire Lord, will be awakened.",
[19775]="I~2 sec cast~Uses dark magic to heal an ally for 27,750-32,250 damage.",
[19776]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 120.",
[19777]="~~Consecrates the caster's weapon, inflicting 570-630 additional damage on its next attack. All damage caused is considered Shadow damage.",
[19778]="~~Reduces the melee and ranged attack power of nearby enemies by 300 for 30 sec.",
[19779]="~~Increases the Physical damage dealt by an ally by 25% and speeds its attacks by 100% for 10 sec.",
[19780]="~~Inflicts 300-400 Fire damage to nearby enemies, knocking them back and stunning them for 2 sec.",
[19781]="~~Tosses a spear of flame, inflicting 850-1,150 Fire damage to an enemy, as well as scorching any other enemies in the vicinity of the target.",
[19798]="~~Inflicts 1 damage to nearby enemies.",
[19820]="~~Inflicts 300 damage to an enemy every 2 sec. and slows its movement by 50% for 20 sec.",
[19983]="~~Inflicts normal damage plus 50 to an enemy and its nearest allies, affecting up to 10 targets.",
[20038]="~~Kills all enemies within 45 yards.",
[20228]="~~Inflicts 1,388-1,612 Fire damage to an enemy and scorches the target for an additional 200 damage every 3 sec. for 12 sec.",
[20294]="M~~Inflicts 760-840 Fire damage to an enemy and scorches it for an additional 380-420 damage every 3 sec. for 21 sec.",
[20475]="~~Throws a bomb at an enemy. After 8 sec., the bomb explodes, inflicting 3,200 Fire damage to the target and its nearby allies.",
[20478]="~~Unable to move, attack, or cast spells.",
[20512]="~~70 Nature damage every 2 sec to all enemies for 20 sec. Stacks up to 20 times.",
[20537]="~~Counters an enemy's spell, preventing the enemy from casting that spell again for 15 sec. Generates a high amount of threat.",
[20545]="M~~Surrounds the caster with 20 balls of lightning that have a 25% chance of striking melee or ranged attackers for Nature damage. Each time the lightning shield strikes, a ball of lightning dissipates. Thus, the shield expires after 10 min. or after it has struck 20 times.",
[20565]="I~1 sec cast~Inflicts 6,000 Fire damage to an enemy.",
[20566]="~~Inflicts 1,000 Fire damage to nearby enemies, knocking them back.",
[20603]="~~Instantly lashes nearby enemies with dark magic, inflicting Shadow damage. Damage: 740-860.",
[20619]="~~Causes all nearby allies to reflect 50% of harmful spells for 10 sec.",
[20620]="~~Surrounds the caster with a shield woven of Shadow magic. The shield lasts 5 min., absorbs up to 30,000 Physical or magical damage, and inflicts 250 damage to melee attackers.",
[20663]="M~~Puts an enemy to sleep for up to 10 sec. Any damage caused will awaken the target. Only one target can be asleep at a time.",
[20691]="~~Inflicts normal damage to an enemy and its nearest allies, affecting up to 5 targets.",
[20735]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 10 targets for normal damage plus 225.",
[20741]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 255-345.",
[20787]="IM~2 sec cast~Burns an enemy, then inflicts additional Fire damage every 3 sec. for 21 sec. Damage: 21.",
[20800]="IM~2 sec cast~Burns an enemy, then inflicts additional Fire damage every 3 sec. for 21 sec. Damage: 16.",
[20812]="M~~Increased the time between an enemy's attacks by 100% and its movement by 50%, in addition to reducing its Strength by 50%. Lasts 15 sec.",
[21049]="M~~Increases an ally's attack speed by 30% for 30 sec.",
[21060]="~~Blinds the target, causing it to wander confused for up to 10 sec. Any damage caused will remove the effect.",
[21075]="~~Causes 100 arcane damage to any creature that strikes a nearby minion.",
[21086]="~~All enemies: deals 8% more damage for 30 min. Stacks up to 10 times.",
[21095]="~~Itself: deals 200% more damage for 5 sec.",
[21107]="~~Turns invisible.",
[21154]="I~0.5 sec cast~Summons Flame of Ragnaros.",
[21155]="~~2,000 Fire damage to all enemies within 20 yards. Knocks back all enemies within 20 yards.",
[21158]="~~Explodes, dealing 925-1,075 Fire damage to all enemies within 35 yards.",
[21390]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 5 targets for normal damage plus 100.",
[21401]="M~~Inflicts Frost damage to an enemy and reduces its movement speed for 8 sec. Damage: 178-190.",
[21655]="~~Teleports the caster 20 yd. forward unless something is in the way. Also frees the caster from any bonds.",
[21687]="P~~Inflicts Nature damage to an enemy. Damage: 75-125.",
[21707]="~~Summons 5 Noxxion Spawns.",
[21793]="I~channeled~Deals nature damage to enemies in an area over 10 sec, slowing their movement by 70% and increasing the time between their attacks by 300%.",
[21807]="I~2 sec cast~Hurls a bolt of lightning at an enemy, inflicting Nature damage. Damage: 85-115.",
[21808]="~channeled~Summons Theradrim Shardlings every 2 seconds and stuns enemies in an area for 8 sec.",
[21832]="~2 sec cast~Hurls a boulder at an enemy.",
[21833]="~channeled~Deals 61-69 fire damage for 8 sec to all targets in a cone in front of the engineer using the weapon. That is unless it explodes.....",
[21869]="~~Roars at an enemy, paralyzing it with terror for 8 sec. and causing all other nearby enemies to flee in fear.",
[21909]="~~Shake the ground nearby, damaging nearby enemies and knocking them back.",
[21968]="~~Summons Corrupt Force of Nature.",
[22120]="~~Charges an enemy, inflicting normal damage plus a bonus.",
[22128]="M~~Thorns sprout from the friendly target causing 20 Nature damage to attackers when hit. Lasts 10 min.",
[22187]="M~~Wraps an ally in a shield that lasts up to 30 sec., absorbing a maximum of 206 Physical or magical damage. While the shield holds, spells will not be interrupted by Physical attacks.",
[22191]="~~Deals 4,125-5,875 Fire damage every second to all enemies near the heated ground for 4 sec.",
[22247]="~~Movement speed reduced by 80%. Time between attacks increased by 400%. Casting speed reduced by 80%.",
[22419]="M~~85-115 Frost damage to all enemies within 10 yards. Knocks back all enemies within 10 yards. Disarms all enemies within 10 yards for 4 sec.",
[22420]="M~~Reduces the Stamina of nearby enemies by 10 for 1 min.",
[22421]="I~1.5 sec cast~Summons a massive geyser.",
[22425]="~2 sec cast~Inflicts Fire damage to nearby enemies. Damage: 255-345.",
[22478]="M~1 sec cast~Inflicts 200 Shadow damage to nearby enemies every 3 sec. for 15 sec.",
[22518]="~~",
[22539]="~2 sec cast~Inflicts 3,938-5,062 Shadow damage to enemies in a cone in front of the caster.",
[22575]="~~Instantly lashes an enemy with dark magic, inflicting Shadow damage. Damage: 210-242.",
[22591]="~~Strikes at an enemy, inflicting increased melee damage.",
[22644]="~~Drains 30 health from nearby enemies, healing the caster for up to three times the amount stolen.",
[22651]="I~1 sec cast~Stuns the target for 8 sec. Drains 300 health every 1 sec from the target for 8 sec.",
[22660]="~~Itself: attacks 75% faster for 30 sec. Itself: deals 50% more damage for 30 sec.",
[22661]="IP~1.5 sec cast~",
[22662]="D~1.5 sec cast~740-860 Nature damage to the target. 139-161 Nature damage every 3 sec to the target for 21 sec. The target: 100 less strength for 21 sec.",
[22663]="~~Immune to all damage.",
[22664]="~0.5 sec cast~",
[22665]="~2 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 255-345.",
[22666]="M~~Silences an enemy, preventing it from casting spells for 6 sec.",
[22667]="~~Uses the guile of Deathwing to charm the target, increasing its damage by 300% and attacking Nefarian's enemies for 15 sec.",
[22677]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 255-345.",
[22678]="IM~1.5 sec cast~Strikes fear in an enemy, causing it to flee in terror for 6 sec. Only 1 target can be feared at a time.",
[22680]="~~Summons Chromatic Drakonid.",
[22686]="I~1.5 sec cast~A massive roar frightens all enemies within 35 yds. of the caster, fearing them for 4 sec.",
[22687]="C~~Reduces healing effects for an enemy by 75% for 6 sec.",
[22688]="~~Itself: 3,000 more armor for 30 sec. Itself: deals 25% more damage for 30 sec.",
[22689]="~~Inflicts 200 damage to an enemy every 2 sec. and slows its movement by 50% for 20 sec.",
[22691]="~~Disarms an enemy, forcing it to stop wielding its weapon for 6 sec.",
[22709]="I~4 sec cast~Sends a bolt of dark magic at an enemy, inflicting 925-1,075 Shadow damage.",
[22710]="M~2 sec cast~The target: deals 6 more damage with each hit for 30 sec. The target: casts 100% faster for 30 sec.",
[22714]="~~Summons Hydroling.",
[22766]="~~Puts the caster in stealth mode, but slows its movement by 50%. Lasts until cancelled.",
[22833]="~~Everyone in front of it: 75% less chance to hit for 10 sec.",
[22835]="~~Itself: moves 100% faster for 1 min.",
[22856]="~~Stuns the target.",
[22857]="~~Instantly counterattack any enemy that strikes you in melee for 15 sec. Melee attacks made from behind cannot be counterattacked.",
[22859]="~~Inflicts 150% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[22860]="~~Summons Gordok Reaver.",
[22884]="M~~Lets out a psychic scream, causing up to 5 nearby enemies to flee for 4 sec.",
[22886]="~~Charges at an enemy, knocking it back and inflicting normal damage plus 300.",
[22899]="~~Summons Eye of Immol'thar.",
[22907]="~~Shoots at an enemy, inflicting Physical damage. Damage: 215-289.",
[22908]="~channeled~Continuously fires a volley of ammo at the target area, causing 300 Arcane damage to enemy targets within 8 yards every second for 6 sec.",
[22910]="~~Place a fire trap that will burn the first enemy to approach for 690 Fire damage over 15 sec. Trap will exist for 1 min. Traps can only be placed when out of combat. Only one trap can be active at a time.",
[22911]="~~Charges an enemy, inflicting normal damage plus 75 and stuns the opponent for 2 sec.",
[22914]="M~~Dazes an enemy, reducing its movement speed by 50% for 3 sec.",
[22917]="~~Assumes a Shadowform, increasing Shadow damage dealt by 40% and reducing melee damage taken by 40%. Shadowform lasts until cancelled.",
[22919]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 240.",
[22920]="~~Blasts an enemy with Arcane magic, inflicting normal damage plus 875-1,125 and knocking the enemy back. Damage: 875-1,125.",
[22924]="M~1 sec cast~Inflicts Physical damage to nearby enemies, knocking them down and immobilizing them for 10 sec. Damage: 525-675.",
[22950]="~~",
[22994]="~~Entangles an enemy in roots, inflicting Nature damage every 3 sec. and immobilizing it for up to 10 sec. Damage: 25.",
[22997]="~~504-616 Nature damage to its allies within 5 yards every 3 sec.",
[23023]="~~Sets an enemy aflame, inflicting 3,000 Fire damage over 10 sec. and sending it into a state of panic. While the target is affected, the flames periodically scorch its nearby allies for 300 damage as well.",
[23113]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 6 sec. Damage: 122-140.",
[23128]="E~~Decreases the time between your attacks by 150% for 8 sec.",
[23138]="~~Teleports the caster instantly to a visible enemy.",
[23153]="M~~Burns 50 mana every 1 sec. Casting speed reduced by 50%. Movement speed reduced by 30%.",
[23154]="C~~Increases the Fire damage taken by the target by 100%.",
[23155]="D~~Deals Fire damage to the target every 3 sec for 10 min. On death, Chromaggus is healed. Damage: 50.",
[23169]="P~~Deals 250 damage every 5 sec to the target, reducing their healing effects by 50%. Lasts 10 min.",
[23170]="~~Periodically stuns the target for 4 sec.",
[23174]="~~The combination of draconian magics have transformed the target into a Chromatic Drakonid.",
[23187]="~2 sec cast~Deals 1,750-2,250 Frost damage to all enemies, drains 1,750-2,250 mana and increases the time between attacks by 400% for 15 sec.",
[23308]="~2 sec cast~Deals 3,675-4,725 Fire damage to all enemies.",
[23310]="~2 sec cast~Frozen in time! Health reduced by 50%. Lasts 8 sec.",
[23313]="~2 sec cast~Deals 875-1,125 damage every 3 sec. Armor reduced by 3,938. Lasts 15 sec.",
[23315]="~2 sec cast~Deals 657-843 damage every 3 sec.",
[23331]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 8 sec. Damage: 2,625-3,375.",
[23339]="~1 sec cast~Inflicts 563-937 damage to enemies in a cone in front of the caster, knocking them back.",
[23340]="~~When the target is melee damaged, heals Ebonroc for 25,000.",
[23341]="~~Inflicts 139-161 Fire damage to an enemy and increases the Fire damage it takes by 150 for 20 sec.",
[23342]="E~~Decreases the time between your attacks by 150% for 10 sec.",
[23364]="~~A sweeping tail strike hits all enemies behind the caster, taking 1,094-1,406 damage, causing them to drop their weapon and stunning them for 2 sec.",
[23397]="~~Forces all warriors near the caster into Berserker stance for 30 sec, increasing their damage taken by 30%.",
[23398]="~~Forces the target to remain transformed for 30 sec.",
[23401]="~~Causes the target's direct healing spells to deal a damage over time spell.",
[23410]="~~You have lost control of some of your magic. Lasts 30 sec.",
[23414]="~~Roots all rogues within range of the caster for 30 sec.",
[23418]="~~Forces all Paladins within range of the caster to cast Blessing of Protection on Nefarian.",
[23461]="I~2 sec cast~Inflicts 3,500-4,500 Fire damage to enemies in a cone in front of the caster.",
[23462]="~~Inflicts Fire damage to nearby enemies. Damage: 555-645.",
[23492]="~~Itself: deals 300% more damage for 5 sec.",
[23511]="~~Reduces the melee attack power of nearby enemies for 30 sec.",
[23513]="~~The blessing of Alexstrasza is applied to all allies nearby. Restores 500 Mana per second. Restores 50 Energy per second. Generates 20 Rage per second. Generates 20 Runic Power per second.",
[23537]="~~Increases the caster's attack speed by 50% and the Physical damage it deals by 219-281 for 10 min.",
[23600]="~~Causes all enemies near the warrior to be dazed for 6 sec.",
[23849]="~~Itself: deals 75% more damage.",
[23858]="M~~875-1,125 Holy damage to all enemies within 15 yards. Heals its allies within 15 yards for 1,750-2,250.",
[23859]="M~~Dispels magic on an ally, removing 1 harmful spell.",
[23860]="IM~3.5 sec cast~Consumes an enemy in flames, burning it and inflicting additional Fire damage every 2 sec. over 8 sec. Damage: 2,203-2,797.",
[23861]="~~Inflicts 500 Nature damage to nearby enemies every 1 sec. for 10 sec.",
[23862]="P~1.5 sec cast~Spits poison at an enemy, inflicting Nature damage, then additional damage every 2 sec. for 10 sec. Damage: 1,500-2,500.",
[23866]="~~Summons Parasitic Serpent.",
[23895]="M~~Heals an ally every 3 sec. for 15 sec.",
[23918]="M~~Inflicts normal damage plus 1,750-2,250 on nearby enemies, preventing them from spellcasting for 10 sec. Damage: 1,750-2,250.",
[23919]="~~Inflicts normal damage plus 500 to enemies in a cone in front of the caster, stunning them for 2 sec.",
[23952]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 422-478.",
[23953]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 10 sec. Damage: 325.",
[23954]="I~4 sec cast~Calls upon Holy magic to heal an ally.",
[23970]="~~Deals 875-1,125 Fire damage to nearby enemies.",
[23979]="~~300 Holy damage to the target and up to 49 more.",
[24024]="~3 sec cast~Deals 4,375-5,625 Fire damage to all enemies within 10 yards.",
[24083]="~~",
[24088]="~~Itself: attacks 50% faster.",
[24099]="P~~Shoots poison at an enemy, inflicting Nature damage, then additional damage every 2 sec. for 10 sec. Damage: 375-625.",
[24109]="M~~Increases the Physical damage dealt by an ally by 50 for 1 min.",
[24110]="~~Immobilizes an enemy, increases the time between its attacks by 100%, and prevents it from casting spells for 8 sec.",
[24111]="P~~Reduces an enemy's armor by 5,000 and inflicts 657-843 Nature damage every 5 sec. for 30 sec.",
[24112]="~~875-1,125 Nature damage to all enemies within 10 yards.",
[24169]="~~Itself: attacks 100% faster.",
[24183]="~~Summons a Zulian Guardian.",
[24185]="M~~Increases an ally's attack speed by 75% for 30 sec.",
[24189]="~1 sec cast~Deals 70 damage all enemies nearby, knocking them back.",
[24190]="~~",
[24193]="~~Charges an enemy, inflicting normal damage plus 75 and stuns the opponent for 2 sec.",
[24208]="I~4 sec cast~Calls upon Holy magic to heal an ally.",
[24210]="~~",
[24212]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 704-796.",
[24213]="~~Inflicts normal damage plus 500 to an enemy, stunning it for 2 sec.",
[24223]="~~Immune to all damage for 10 sec.",
[24261]="~channeled~Charms a target, placing it under the control of the totem.",
[24262]="~~Summons a Brain Wash Totem to control a nearby enemy.",
[24300]="IM~channeled~Drains 3,500 health from an enemy over 7 sec., transferring it to the caster.",
[24306]="C~~Grants the ability to see the Delusions of Jin'do. Deals 175-225 damage every 2 sec. Your eyes tingle...",
[24307]="~~Turns invisible.",
[24309]="~~Summons a ward that lasts 4 min. and periodically heals allies in an area around it.",
[24311]="~~Heals the target for 10,000.",
[24312]="~~Itself: deals 10% more damage. Stacks up to 99 times.",
[24314]="~2 sec cast~Bloodlord Mandokir is watching you closely...",
[24317]="~~Hacks at an enemy's armor, reducing it by 1,000 per Sunder Armor. Can be applied up to 5 times. Lasts 20 sec.",
[24318]="~~Increases the caster's attack speed by 65% and the Physical damage it deals by 50 for 90 sec.",
[24324]="~~Siphoning the blood from nearby enemies.",
[24326]="~~Inflicts normal damage plus 250 to nearby enemies and knocks them back.",
[24327]="~~Drives an enemy target temporarily insane, speeding its attacks by 100% and its movement by 150%, as well as causing it to attack its own allies for 10 sec.",
[24328]="~~Deals 875-1,125 damage and 200 damage every second to the target and all nearby enemies for 10 sec.",
[24337]="~~Ambush the target, causing 128-192 damage.",
[24340]="~~13,300-14,700 Fire damage to all enemies within 8 yards.",
[24375]="~~Inflicts normal damage plus 500 to nearby enemies, knocking them back and stunning them for 5 sec.",
[24407]="~~Instantly overpowers an enemy, causing weapon damage plus 750. Can only be used after the target dodges. Overpower cannot be blocked, dodged, or parried.",
[24408]="~~Charges the target. Weapon damage plus 75 to the target. Stuns the target for 2 sec.",
[24466]="~~",
[24573]="~~Inflicts 500% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[24646]="~~Increases damage done by 500%, but reduces movement speed by 75% for 15 sec.",
[24648]="M~~Entangles an enemy in roots, inflicting Nature damage every 3 sec. and immobilizing it for up to 10 sec. Damage: 219-281.",
[24649]="~0.2 sec cast~Deals 1,094-1,406 damage to the target.",
[24664]="~~Puts nearby enemies to sleep for up to 6 sec. Any damage caused will awaken them.",
[24680]="I~1.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 10 targets, inflicting greater Nature damage to each successive target. Damage: 875-1,125.",
[24681]="~~Summons a Nightmare.",
[24682]="~~Inflicts 1,157-1,343 Nature damage to enemies in a cone in front of the caster.",
[24683]="~~Creates a cloud of lightning that lasts 15 sec., blasting all enemies in a selected area for 463-537 Nature damage and inflicting 875-1,125 additional damage every 5 sec.",
[24684]="~~Burns 1,313-1,687 mana of the target and up to 2 more.",
[24685]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 4 sec. Damage: 1,094-1,406.",
[24686]="~~Stuns the target for 6 sec.",
[24687]="M~~Inflicts normal damage plus 1,313-1,687 on nearby enemies, preventing them from spellcasting for 5 sec. Damage: 1,313-1,687.",
[24688]="P~~Spits poison at nearby enemies, inflicting Nature damage, then additional damage every 2 sec. for 10 sec. Damage: 438-562.",
[24689]="E~~Itself: attacks 150% faster for 8 sec.",
[24690]="~~Stuns the target for 2 sec. Turns invisible for 2 sec.",
[24698]="~~Inflicts 20 damage to an enemy and stuns it for up to 4 sec. You will automatically stop attacking. Target must be facing you. Any damage received by the stunned target will revive it.",
[24699]="~~Vanish from sight.",
[24721]="~~",
[25033]="~~Creates a cloud of lightning that lasts 14 sec., blasting all enemies in a selected area for 1,575-2,025 Nature damage and inflicting 1,838-2,362 additional damage every 2 sec.",
[25104]="~~Summons an enemy player.",
[25174]="~~Inflicts normal damage plus 30 to an enemy and its nearest allies, affecting up to 3 targets. Hits also reduce armor by 240.",
[25176]="~~Itself: deals 300% more damage.",
[25177]="~5 sec cast~All enemies within 30 yards: 100% less resistance for 45 sec. All enemies within 30 yards: takes 100% more damage for 45 sec.",
[25178]="~5 sec cast~All enemies within 30 yards: 100% less resistance for 45 sec. All enemies within 30 yards: takes 100% more damage for 45 sec.",
[25180]="~5 sec cast~All enemies within 30 yards: 100% less resistance for 45 sec. All enemies within 30 yards: takes 100% more damage for 45 sec.",
[25181]="~5 sec cast~All enemies within 30 yards: 100% less resistance for 45 sec. All enemies within 30 yards: takes 100% more damage for 45 sec.",
[25183]="~5 sec cast~All enemies within 30 yards: 100% less resistance for 45 sec. All enemies within 30 yards: takes 100% more damage for 45 sec.",
[25188]="~~Knocks nearby enemies back.",
[25189]="~~Surrounds an enemy with a cyclone for up to 10 sec. If the target takes any damage, it will break free of the imprisoning winds.",
[25195]="C~~Forces nearby enemies to speak in Demonic, reducing their casting speed by 75% for 15 sec. Only one curse per warlock can be active on any one target.",
[25515]="~~Stuns an enemy, rendering it unable to move or attack for 5 sec.",
[25516]="~~Heals its allies for 200 every 3 sec for 30 sec. Its allies: attacks 10% faster for 30 sec. Its allies: casts 11% faster for 30 sec.",
[25599]="~~Knocks back all enemies.",
[25640]="~~40 Nature damage to anyone who hits itself.",
[25646]="~~A punshing blow strikes the target, reducing the effectiveness of healing spells by 10%.",
[25648]="~~",
[25653]="~~Inflicts 450 damage on enemies in a cone behind the caster, knocking them back.",
[25671]="~~Drains 500 mana from the target.",
[25672]="~~3,063-3,937 Arcane damage to all enemies within 45 yards. Knocks back all enemies within 45 yards.",
[25698]="~~Sacrifices the caster's life in order to inflict Fire damage to nearby enemies. Damage: 4,688-5,312.",
[25721]="~~Kills the target. Summons Hive'Zara Hornet. Kills itself.",
[25725]="~~Stuns the target for 10 sec.",
[25748]="~2 sec cast~Stings an enemy, inflicting 875-1,125 Nature damage and an additional 25 damage per 1 second for each application.",
[25749]="~~875-1,125 Nature damage to all enemies.",
[25770]="~~Kills itself.",
[25778]="~~Inflicts normal damage plus 30 to an enemy and knocks it back.",
[25790]="~~Attack speed increased by 150%. Physical damage increased by 100%.",
[25807]="I~2 sec cast~Calls upon Holy magic to heal an ally.",
[25808]="M~1 sec cast~Dispels magic on an ally, removing 5 harmful spells.",
[25812]="P~~Inflicts Nature damage to an enemy. Damage: 450-750.",
[25814]="~~Inflicts normal damage plus 500 to enemies in a cone in front of the caster.",
[25852]="~~Stuns an enemy for 2 sec. and has a chance to disarm.",
[25991]="P~~Shoots poison at an enemy, inflicting Nature damage, then additional damage every 2 sec. for 10 sec. Damage: 1,313-1,687.",
[25993]="~~Splashes all targets in front of the caster with poison, dealing 1,050-1,350 Nature damage.",
[26006]="I~1 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 3,600-4,400.",
[26007]="~~Inflicts normal damage plus 950-1,050 to an enemy, knocking it back.",
[26027]="~~Knocks back all enemies within 10 yards.",
[26029]="~~Deals 43,750-56,250 Shadow damage to all enemies in front of the caster.",
[26034]="~~Itself: attacks 18% slower. Slows itself by 15%.",
[26036]="~~Itself: attacks 43% slower. Slows itself by 30%.",
[26038]="~~Attacks nearby enemies in a whirlwind of steel that lasts 8 sec. and inflicts normal damage plus 1,080-1,320. Damage: 1,080-1,320.",
[26050]="~~Inflicts Nature damage to an enemy every 2 sec. for 30 sec. Damage: 219-281.",
[26051]="E~~Decreases the time between your attacks by 150% for 8 sec.",
[26052]="P~~Shoots poison at all enemies, inflicting Nature damage. Damage: 1,500-2,500.",
[26053]="~~750 Nature damage every 2 sec to all enemies within 15 yards for 8 sec. Silences all enemies within 15 yards for 8 sec. Stacks up to 5 times.",
[26058]="~~Ouro's submersion creates 5 aftershocks.",
[26060]="~~Summons Ouro Scarab.",
[26061]="~~Summons Ouro. Stuns itself.",
[26068]="~~Itself: attacks 200% faster. 1,500-2,500 Nature damage to up to 15 enemies every 2 sec.",
[26083]="~~Attacks nearby enemies in a whirlwind of steel that lasts 15 sec. and inflicts normal damage plus 50.",
[26093]="~~The ground quakes dealing 675-825 Nature damage to targets caught in the aftermath.",
[26100]="~~The ground beneath the target ruptures, dealing 2,250-2,750 damage and knocking the target back.",
[26102]="~2 sec cast~Spews sand at any targets in a hemisphere around Ouro, dealing 3,400-4,600 Nature damage and stunning them for 5 sec. Targets hit by Sand Blast are ignored.",
[26103]="~1.5 sec cast~2,625-3,375 Physical damage to all enemies within 30 yards. Knocks back all enemies within 30 yards.",
[26134]="I~2 sec cast~Deals 2,625-3,375 Nature damage to the target and up to 60 additional targets.",
[26139]="~~Deals 1,350-1,650 damage to all enemies within 10 yards.",
[26141]="~~Inflicts weapon damage plus 263-337 to an enemy, reducing its movement speed by 70% for 10 sec.",
[26143]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 10 sec. Damage: 750.",
[26180]="P~~A stinging shot that puts the target to sleep for 12 sec. Any damage will cancel the effect.",
[26192]="IM~1 sec cast~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 388-474.",
[26194]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 2 sec. Damage: 654-722.",
[26211]="~~Inflicts weapon damage plus 657-843 to an enemy, reducing its movement speed by 70% for 10 sec.",
[26350]="~~Inflicts weapon damage plus 200 to an enemy and its nearest allies, affecting up to 3 targets.",
[26476]="~~Deals 150 damage every 5 sec.",
[26478]="~~2,250-2,750 Nature damage to all enemies within 15 yards. Knocks back all enemies within 15 yards.",
[26527]="~~Increases the caster's attack speed by 75% and the Physical damage it deals by 250 for 2 min.",
[26561]="~~Charges at an enemy, knocking it back and inflicting normal damage plus 300.",
[26575]="~~1,313-1,687 Nature damage every 2 sec to enemies who stay in the area for 9 sec. Slows enemies who stay in the area by 40% for 9 sec every 10 sec.",
[26580]="M~~Strikes fear in an enemy, causing it to flee in terror for up to 8 sec. Only 1 target can be feared at a time.",
[26584]="~~",
[26590]="~~Inflicts Nature damage to nearby enemies for 2 min.",
[26607]="~~Ice shards pelt the target area doing 6,940-8,060 Frost damage over 10 sec.",
[26613]="~~Inflicts 350% weapon damage and leaves the target unbalanced, reducing their defense skill by 100 for 6 sec.",
[26615]="~~The caster goes berserk, becoming unstoppable. Increases attack speed by 150.",
[26616]="~2 sec cast~Hurls a boulder at an enemy, inflicting Physical damage. Damage: 6,000.",
[26642]="~~Summons Ouro every 30 sec. Stuns itself every 30 sec.",
[26662]="~~Increases the caster's attack and movement speeds by 150% and all damage it deals by 500% for 5 min. Also grants immunity to Taunt effects.",
[26977]="C~~Reduces the Fire Resistance of all enemies within range for 1 min.",
[27249]="~~Summons 2 Spectral Assassins.",
[27286]="~~Deals 500 Shadow damage to the target.",
[27382]="~~128-172 Shadow damage to all enemies within 30 yards every 2 sec.",
[27543]="~~Shapeshifts into a bear for 10 sec., increasing armor and hit points, as well as allowing the use of various bear abilities.",
[27545]="~~Shapeshifts into cat form, increasing attack speed by 100% for 10 sec.",
[27546]="~~Shapeshifts into a Faerie Dragon, reducing magic damage taken.",
[27577]="~~Charge an enemy, causing 65 damage and stunning it for 3 sec.",
[27578]="~~The warrior shouts, increasing the attack power of all party members within 20 yards by 185. Lasts 2 min.",
[27579]="~~Reduces the attack power of all enemies within 10 yards by 140 for 30 sec.",
[27580]="~~A vicious strike that deals weapon damage plus 160 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[27581]="~~Disarm the enemy's weapon for 5 sec.",
[27584]="~~Maims the enemy, causing 45 damage and slowing the enemy's movement by 50% for 15 sec.",
[27609]="~~Dispels magic on the target, removing 2 harmful spells from a friend or 2 beneficial spells from an enemy.",
[27611]="~~195 Physical damage to the target.",
[27613]="~~Kicks an enemy for 2 damage, interrupting the spell being cast for 4 sec.",
[27615]="~~Finishing move that stuns the target.",
[27619]="~~You become encased in a block of ice, protecting you from all physical attacks and spells for 10 sec, but during that time you cannot attack, move or cast spells.",
[27621]="~~Summons Windfury Totem III.",
[27626]="~~Purges the enemy target, removing 2 beneficial magic effects.",
[27634]="M~~Dazes an enemy, reducing its movement speed by 50% for 3 sec.",
[27636]="I~channeled~Rains starshards down on the enemy target's head, causing 3,000 Arcane damage over 6 sec.",
[27637]="IM~2 sec cast~Heals an ally for a fixed amount, then heals additional damage every 3 sec. for 21 sec.",
[27639]="~~Summons Empyrean.",
[27641]="IM~1 sec cast~Strikes fear in an enemy, causing it to flee in terror for 6 sec.",
[27646]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 595-805.",
[27650]="~~Physical damage increased by 100% Magic damage increased by 50% Movement speed increased by 75%.",
[27680]="~~Increases the caster's movement speed by 150% and the damage it deals by 500% for 10 min.",
[27687]="~~",
[27688]="M~~Absorbs 2,500 damage for 5 min. 100 Shadow damage to anyone who hits itself for 5 min.",
[27695]="~~",
[27696]="~~Summons Bone Mage.",
[27808]="~~Stuns the target, dealing 26% of the target's maximum health in Frost damage every second for 4 sec.",
[27810]="~~Summons a Shadow Fissure on a nearby enemy player.",
[27819]="~~Destroys a portion of the target's mana, causing damage to enemies around the target based upon the amount of mana destroyed.",
[27825]="~~In a whirlwind of steel you attack nearby enemies within 8 yards, causing weapon damage to each enemy.",
[27831]="~1.5 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 3,800-4,200.",
[27897]="~~Periodically cast a powerful Arcane Explosion",
[27989]="M~~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 523-577.",
[27993]="~~Inflicts 2,313-2,687 Physical damage to nearby enemies in front of the caster, reducing movement speed for 8 sec.",
[27994]="IM~channeled~Drains 6,000 health from an enemy over 5 sec., transferring it to the caster.",
[28089]="~3 sec cast~Places either a Negative Charge or Positive Charge to all nearby enemy targets. Players near other players with the same Charge type increases each their damage dealt. Players near other players with the opposite Charge type deal damage to nearby raid members.",
[28096]="~channeled~",
[28099]="~1 sec cast~Inflicts 6,563-8,437 Nature damage to the enemy target.",
[28111]="~channeled~",
[28131]="~~Increases the caster's attack speed by 40% and the Physical damage it deals by 25% for 5 min.",
[28135]="~~Deals 2,500 Nature damage to all nearby enemy targets.",
[28157]="~~Slime sprays out, dealing 6,300-7,700 Nature damage to enemies in front of Grobbulus. Enemies hit by Slime Spray summon a Fallout Slime.",
[28158]="~~Inflicts 2,775-3,225 Nature damage to nearby enemies every 1 sec. for 1 min.",
[28167]="~~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 4,163-4,837.",
[28169]="D~~Injects a target with a mutagen that creates a poison cloud after 10 sec.",
[28240]="~~A poison cloud appears which grows in area over 75 sec.",
[28280]="~1 sec cast~Bombards the area below with a Sewage Slime.",
[28299]="~1 sec cast~Inflicts 17,500-22,500 Nature damage to the enemy target.",
[28308]="~~Deals 19,975-27,025 damage to a threatening target with the highest health within melee range.",
[28337]="~~Pulls the target in.",
[28371]="E~~Decreases the time between your attacks by 25% for 8 sec.",
[28374]="~~Reduce the current health of all nearby units to 5% of their maximum health.",
[28404]="~~Kills all enemies within 10 yards.",
[28410]="~~Dominates the target's mind, charming them for 20 sec. In addition, the target's damage is increased by 200% and their health is increased by 500%.",
[28467]="~~Inflicts 150% weapon damage and reduces healing received by 10% for 15 sec.",
[28468]="~~Itself: deals 150% more damage.",
[28470]="~~Deals 125% weapon damage, and increases damage dealt by 15%.",
[28478]="IM~2 sec cast~Inflicts 10,063-12,937 Frost damage to an enemy and reduces its movement speed by 50% for 4 sec.",
[28498]="~~Increases damage dealt by 500%.",
[28522]="~~Encases the target in a solid block of ice, stunning the target and dealing 7,125-7,875 Frost damage to the target and nearby enemies.",
[28524]="~~Inflicts 112,500-187,500 Frost damage to all nearby enemies.",
[28531]="~~Deals 1,200 frost damage every 2 sec.",
[28542]="C~~Drains 2,188-2,812 health and heals Sapphiron for 4,376-5,624 every 3 sec for 12 sec.",
[28599]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 1,619-1,881.",
[28622]="~~A web tightly wraps around the target, stunning and dealing 2,925-3,575 Nature damage every 2 sec. until the web wrap is destroyed.",
[28679]="~~Reduce all stats by 10% for 1 min. Stacks up to 9 times.",
[28741]="~~Inflicts 3,500-4,500 Nature damage to nearby enemies in front of the caster.",
[28747]="~~Increases the caster's attack speed by 50% and the Physical damage it deals by 100% for 10 min.",
[28783]="~1 sec cast~Spikes pierce the floor and then rise up, dealing 4,813-6,187 Physical damage and knocking up enemy targets in a line away from the caster.",
[28785]="~3 sec cast~Anub'Rekhan releases a locust swarm, slowing his movement by 40% and damaging all nearby enemies. Nearby enemies are unable to attack or cast spells.",
[28794]="~~Calls down a molten rain, burning all enemies in a selected area for 2,313-2,687 Fire damage every 2 sec. for 6 sec.",
[28796]="P~~Shoots poison at all enemies, inflicting 2,625-3,375 Nature damage, then additional damage every 2 sec. for 8 sec.",
[28798]="~~Increases the caster's attack speed by 50% and the Physical damage it deals by 150 for 30 min.",
[28832]="~~Inflicts damage on all nearby enemies, and leaves a mark. The damage inflicted is increased by the number of mark stacks on the enemy.",
[28833]="~~Inflicts damage on all nearby enemies, and leaves a mark. The damage inflicted is increased by the number of mark stacks on the enemy.",
[28834]="~~Inflicts damage on all nearby enemies, and leaves a mark. The damage inflicted is increased by the number of mark stacks on the enemy.",
[28835]="~~Inflicts damage on all nearby enemies, and leaves a mark. The damage inflicted is increased by the number of mark stacks on the enemy.",
[28863]="~~Summon a Void Zone that deals Shadow damage to enemies that stand within it.",
[28864]="~~Summons Corpse Scarab.",
[28873]="~~Slaps the target with a cold hand, dealing 875-1,125 Shadow damage and knocking them back.",
[28882]="~~Shadowy energy lashes out, inflicting 2,160-2,640 Shadow damage and a further 600 damage every 1 sec. for 8 sec.",
[28883]="~~Sends bolts of holy power in all directions, causing 900-1,100 Holy damage to the target and other nearby enemy targets, increasing by 50% between each jump.",
[28884]="~1.5 sec cast~Deals 13,775-15,225 Fire damage, split between all enemies within 8 yards of the impact crater.",
[29060]="~~Taunts the target to attack you.",
[29061]="~~Reduces the Physical and magical damage taken by the caster by 75% for 20 sec.",
[29105]="~~Summons Corpse Scarab.",
[29204]="~~Inflicts 4,000 Shadow damage to nearby enemies after 10 sec.",
[29208]="~~Teleports the caster 20 yd. forward unless something is in the way. Also frees the caster from any bonds.",
[29212]="M~~Increases the time between an enemy's attacks by 100% and its movement by 50%, in addition to reducing its Strength by 50%. Lasts 15 sec.",
[29213]="C~~Curses the target with the Curse of the Plaguebringer. If the target is not dispelled of the curse, the target will become infected along with all nearby allies in a selected area with the Wrath of the Plaguebringer.",
[29234]="~~Summons a Spore that lasts for 90 sec.",
[29237]="~~Summons Plagued Warrior.",
[29310]="~~Hits nearby enemies with a magic disruption effect, decreasing the casting speed of the targets by 300%.",
[29317]="I~1 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 2,880-3,520.",
[29321]="M~~Strikes fear in nearby enemies, causing them to flee in terror for 4 sec.",
[29380]="~~Cleanses a friendly target, removing 1 poison effect, 1 disease effect, and 1 magic effect.",
[29419]="~~Causes all Beasts in a 5 yard radius to run away for 10 sec.",
[29425]="~~Inflicts 950-1,050 damage to an enemy and stuns it for up to 6 sec. You will automatically stop attacking. Target must be facing you. Any damage received by the stunned target will revive it.",
[29427]="I~2.5 sec cast~Calls upon Holy magic to heal an ally.",
[29436]="~0.2 sec cast~An instant shot that drains 3,150 health and mana from its target over 12 sec.",
[29448]="~~Puts the caster in stealth mode for 12 sec.",
[29484]="~~Web sprays out everywhere, stunning all nearby enemites for 4 sec and dealing 1,750-2,250 Nature damage.",
[29511]="~0.6 sec cast~Puts all nearby enemy targets in a state of meditation, incapacitating them for 12 sec. Breaks on damage. Damage: 1,750-2,250.",
[29522]="IM~1 sec cast~Consumes an enemy in flames, burning it and inflicting additional Fire damage every 2 sec. over 12 sec. Damage: 3,238-3,762.",
[29711]="~~Deals 1,500 damage to current enemy target, knocking them down for 3 sec.",
[29714]="~~Call Attumen to assist you.",
[29770]="~~Mount Midnight",
[29799]="~~Mount Midnight with Attumen to assist you.",
[29832]="~~Inflicts weapon damage minus 1,500 Shadow damage to an enemy and its nearest allies, affecting up to 3 targets.",
[29833]="C~~Reduces an enemy's chance to hit by 50%. Reduces an enemy's chance to hit with spells by 50%.",
[29847]="~~Charges the target. Weapon damage plus 75 to the target. Itself: attacks 50% faster for 2 sec.",
[29865]="~~Inflicts 200 Nature damage every 1 sec. for 6 sec, followed by an additional 1,200 Nature damage.",
[29896]="M~~Stuns an enemy for 10 sec.",
[29901]="P~~500 Nature damage every 2 sec to the target for 30 sec. Weapon damage to the target. The target: 1,000 less armor for 30 sec. Stacks up to 7 times.",
[29903]="~~Charges a distant enemy, inflicting normal damage plus 1, then fears all nearby targets.",
[29904]="M~~Inflicts normal damage plus 2,188-2,812 on nearby enemies, preventing them from spellcasting for 5 sec. Damage: 2,188-2,812.",
[29905]="~1 sec cast~Inflicts 1,050-1,350 damage to enemies in a cone in front of the caster, knocking them back.",
[29906]="B~~Inflicts normal damage plus 500 to an enemy, causing it to bleed for 2,550-3,450 damage over 10 sec.",
[29949]="~~Boom.",
[29953]="I~2 sec cast~Inflicts 3,910-5,290 Fire damage to an enemy.",
[29954]="IM~2 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 3,500-4,500.",
[29955]="I~1 sec cast~Launches magical missiles at an enemy, inflicting Arcane damage each second for 5 sec. Damage: 1,260-1,540.",
[29961]="~~Counters the spellcasting of nearby enemies, preventing any spell from that school of magic from being cast for 10 sec. Generates a high amount of threat.",
[29962]="~~Summons Water Elementals to protect the caster.",
[29963]="M~2 sec cast~Transforms all nearby enemies into sheep, forcing them to wander around for up to 10 sec, quickly regenerating their health. Any damage will transform the target back into its normal form. Only works on beasts, dragons, giants, humanoids, and critters.",
[29967]="~~Teleports the caster into the center of the Karazhan library.",
[29973]="~10 sec cast~Explodes with arcane power, dealing 9,000-11,000 arcane damage.",
[29975]="I~2 sec cast~Conjures 1 skin of astral water, providing the mage and his/her allies with something to drink. Conjured items disappear if logged out for more than 15 minutes.",
[29978]="~0.5 sec cast~Inflicts Fire damage to nearby enemies. Damage: 6,800.",
[29991]="M~~Forms icy chains around the enemy, locking the target in place for 10 sec.",
[29998]="D~~Inflicts 3,000 Nature damage every 3 sec. and reduces the maximum health of all nearby targets by 50% for 21 sec.",
[30004]="~5 sec cast~",
[30024]="~~Restores 20% of your mana per second for 5 sec. Must remain seated while drinking.",
[30035]="M~~Reduces the attack speed of all enemies within 13 by 35% and slows its movement by 60% for 10 sec.",
[30053]="I~1 sec cast~Increases the Fire damage taken by an enemy by 500 for 25 sec.",
[30055]="I~1.5 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 3,188-4,312.",
[30065]="~~All damage taken increased by 25%.",
[30066]="~~Summons an Imp to accompany the caster until dismissed.",
[30115]="I~1 sec cast~Sacrifices the target to the old gods, stunning it and leeching 1,500 health every 1 sec for 30 sec.",
[30120]="~~Summons demonic chains that maintain the ritual of sacrifice.",
[30129]="IM~1 sec cast~Chars the ground, setting it flame, dealing 21,880-28,120 to the inflamed area over 30 sec.",
[30130]="IM~1 sec cast~Reduces the chance to hit with spells and abilities by 30%.",
[30131]="~~Inflicts normal damage plus 50 to an enemy and its nearest allies, affecting up to 2 targets.",
[30170]="~~Summons Restless Skeleton.",
[30171]="~2 sec cast~Summons Fiendish Portal.",
[30206]="~~Visual Effect",
[30210]="I~2 sec cast~Inflicts 3,700-4,300 Fire damage to enemies in a cone in front of the caster.",
[30225]="~~Silences nearby enemies, preventing them from casting spells for 4 sec.",
[30231]="~~Banishes the target, preventing all action but making it invulnerable.",
[30254]="~channeled~Regenerate 5% mana per second for 20 sec. Damage taken while Evocating is increased by 200%.",
[30282]="~~Throws fireballs at any enemies farther than 40 yards away.",
[30383]="~1 sec cast~Deals 4,435-5,999 Arcane damage to a very threatening target with high health.",
[30403]="~1 sec cast~Imbues the caster with Arcane damage, causing 1,500-2,500 Arcane damage to targets hit by melee swings.",
[30407]="~~Increases Arcane damage taken by all enemy targets by 500%. Game over.",
[30410]="~channeled~Shadowy forces writhe out of the Mantricon Cube, entangling the soul of the caster with its target.",
[30485]="E~~Enrages, increasing physical damage and attack speed for 1 min.",
[30495]="~~Inflicts weapon damage plus 275 to an enemy and its nearest allies, affecting up to 3 targets.",
[30496]="~~Summon a Void Zone that deals shadow damage to creatures that stand within it",
[30500]="~~Causes the enemy target to run in horror for 4 sec and causes 1,260 Shadow damage. The caster gains 100% of the damage caused in health.",
[30502]="~channeled~1,063-1,437 Shadow damage to the target every 1 sec. Weapon damage plus 275 to all enemies within 5 yards every 1 sec.",
[30522]="~~Causes the caster to automatically inflict 150 Shadow damage every 5 sec. to nearby enemies. The aura lasts until cancelled.",
[30541]="~~",
[30584]="M~~Strikes fear into all nearby enemies, causing them to flee in terror for 3 sec.",
[30598]="~~When it is triggered: 833-1,017 Fire damage to all enemies within 3 yards.",
[30600]="I~1 sec cast~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 6 sec. Damage: 2,544-2,956.",
[30616]="~2 sec cast~Deals Fire damage to all enemies within range. Damage: 2,188-2,812.",
[30618]="~1 sec cast~",
[30619]="~~Deals 150% weapon damage to up to three nearby targets.",
[30631]="~~87,500-112,500 Physical damage to all enemies within 8 yards.",
[30633]="IM~1 sec cast~Inflicts 938-1,062 Nature damage to nearby enemies, reducing their attack speed by 35% and slowing their movement by 35% for 10 sec.",
[30641]="~~Inflicts 150% weapon damage to an enemy and leaves it wounded, reducing the effectiveness of any healing by 5% for 20 sec.",
[30657]="~~Stuns all enemies for 7 sec.",
[30686]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 1,488-2,012.",
[30695]="IC~2 sec cast~Causes the target to automatically inflict 360-440 Shadow damage every 1 sec. to nearby friends. Lasts 15 sec.",
[30707]="~1 sec cast~Summons a Fiending Hound.",
[30738]="~~Allows the caster to move at extremely high speeds and perform devastating weapon attacks for a short time.",
[30739]="~~Deals weapon damage to all enemy targets within 15 yards.",
[30751]="~~Charges a Blade Dance target.",
[30752]="M~~Causes nearby enemies to flee in fear for 3 sec.",
[30755]="~~Attracts the Big Bad Wolf to Little Red Riding Hood.",
[30761]="~~Stuns all enemes in front of the caster for 4 sec.",
[30768]="~~Causes the target to turn into Little Red Riding Hood.",
[30815]="~~Strikes at an enemy behind the caster, inflicting 1,900-2,100 Physical damage and knocking the enemy away.",
[30817]="~~Strikes at nearby enemies in front of the caster, inflicting weapon damage plus 110.",
[30822]="P~~Deals weapon damage + 100 and reduces the targets stats by 10% for 1 min.",
[30834]="~~",
[30841]="M~~Increases the Physical damage dealt by the caster by 35% and the caster's attack speed by 35% for 8 sec.",
[30843]="~~Healing effects reduced by 100%. Health regeneration reduced by 100%.",
[30852]="~2 sec cast~Dark magic is unleashed, causing 3,000 Shadow damage and knocking back all enemies within 30 yds.",
[30854]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 1,500.",
[30859]="I~channeled~875-1,125 Fire damage to all enemies within 20 yards every 1 sec.",
[30878]="I~2.5 sec cast~Calls upon Holy magic to heal an ally.",
[30887]="M~~Increases the Physical damage dealt by the caster by 50% and the caster's attack speed by 50% for 10 sec.",
[30889]="~1.5 sec cast~Dazzles the target, filling it with intense attraction, stunning them for 6 sec.",
[30890]="I~2 sec cast~Purifies the enemy for 1,500 Holy damage and then an additional 3,000 Holy damage over 4 sec.",
[30891]="~~Summons Prince Malchezaar's Axes.",
[30901]="~~Hacks at an enemy's armor, reducing it by 1,000 per Sunder Armor. Can be applied up to 5 times. Lasts 20 sec.",
[30907]="~2 sec cast~Causes Julianne to die of unnatural causes.",
[30913]="~~Deals 700-900 Nature damage to enemies in front of the caster.",
[30914]="~~Inflicts Nature damage to nearby enemies every 1 sec. for 1 min. Damage: 602-698.",
[30916]="~~Creates a poison cloud beneath Broggok.",
[30917]="P~~Shoots poison at an enemy, inflicting Nature damage, then additional damage every 3 sec. for 9 sec. Damage: 496-704.",
[30923]="~~Takes control of a humanoid enemy up to level 70 for 10 sec.",
[30925]="~~875-1,125 Nature damage to all enemies within 8 yards. Knocks back all enemies within 8 yards.",
[30926]="~~Inflicts 1,388-1,612 Fire damage to enemies in a cone in front of the caster.",
[30935]="~channeled~Channels the blood of Magtheridon.",
[30938]="M~~Corrupts nearby enemies, inflicting Shadow damage every 3 sec. for 24 sec. Damage: 463-537.",
[30940]="M~~Banishes self, preventing all action but making it invulnerable for up to 5 sec.",
[30952]="~2 sec cast~",
[31249]="~~Fires a bolt of ice at the target, stunning them and causing 4,250-5,750 Frost damage immediately and 10,000 Frost damage over 4 sec.",
[31250]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 10 sec. Damage: 2,775-3,225.",
[31256]="~~Encases the caster in a layer of frost that lasts 10 sec. The thick ice increases armor by 3,000, slows melee attackers' movement to 50%, and increases the time between their attacks by 25%.",
[31258]="I~1 sec cast~Invokes the malignant power of death and decay, inflicting Shadow damage to all enemies in a selected area for 15 sec.",
[31285]="~~Melee attacks heal you for 300% of the damage dealt.",
[31298]="~~Puts enemies in a small area to sleep for up to 10 sec. Any damage caused will awaken sleeping targets.",
[31299]="~3.5 sec cast~Summons a Towering Infernal for 5 min.",
[31302]="~~Deals 2,500 Fire damage and stuns all enemies within 10 yards of the target for 2 sec.",
[31306]="~~A cresting wave of chaotic magic splashes over enemies in front of the caster, dealing 1 Shadow damage and reducing their healing done by 75%.",
[31340]="~~Calls down a molten rain, burning all enemies in a selected area for 1,619-1,881 Fire damage every 2 sec. for 10 sec.",
[31344]="~~Silences nearby enemies for 5 sec.",
[31345]="~~Inflicts weapon damage plus 1,750 to an enemy and its nearest allies, affecting up to 5 targets and knocking them back.",
[31347]="~1 sec cast~Curses a target, causing it to die after 20 sec, spawning a Lesser Doomguard.",
[31403]="~~Increases the melee attack power of nearby friendly targets for 2 min.",
[31422]="~~Stops time in a 50 yard sphere for 4 sec.",
[31436]="~~Do damage divided up evenly among all affected targets. Damage: 22,800-25,200.",
[31447]="~1 sec cast~Periodically drains 600 mana from all enemy targets. Lasts 5 sec. Targets without sufficient mana to drain detonate, dealing 10,213-11,287 damage in an area.",
[31457]="~~Blasts an enemy with Arcane magic, inflicting normal damage plus 3,063-3,937 and knocking the enemy back. Damage: 3,063-3,937.",
[31458]="M~~Melee and movement speed increased by 200% for 10 sec.",
[31464]="~~Healing reduced by 10% for 15 sec.",
[31467]="M~~Increases the time between an enemy's attacks by 60% and slows its movement by 60% for 10 sec.",
[31472]="~2 sec cast~Inflicts 2,313-2,687 Arcane damage to enemies in an area around the caster.",
[31473]="~2 sec cast~Inflicts Arcane damage to enemies in a cone in front of the caster, reducing their movement and increasing the time between their attacks for 10 sec. Damage: 3,063-3,937.",
[31475]="~~Deals 750-1,250 damage to all enemies within 15 yards, knocking them back.",
[31477]="~~Increased the time between an enemy's attacks by 75% and its movement by 75%, in addition to reducing its Strength by 75%. Lasts 12 sec.",
[31480]="~~Inflicts normal damage plus 2,250 to nearby enemies, stunning them for 5 sec. Damage: 2,250.",
[31481]="M~~Compresses the target's lungs, dealing 602-698 damage every 2 sec for 10 sec.",
[31485]="~~Everyone in front of it: deals 35% less damage for 15 sec.",
[31486]="~0.2 sec cast~Deals 2,188-2,812 damage to the target.",
[31534]="~~Encases you in magic, causing spells to be reflected back upon their target 100% of the time for 8 sec.",
[31543]="~channeled~The target: deals 18% more damage every 3 sec. The target: attacks 17% faster every 3 sec. Stacks up to 10 times.",
[31602]="~1.5 sec cast~Summons several crypt scarabs to attack the caster's target.",
[31615]="M~~Places the Hunter's Mark on the target, increasing the ranged attack power of all attackers against that target by 1,500. In addition, the target of this ability can always be seen by the hunter whether it stealths or turns invisible. The target also appears on the mini-map. Lasts for 20 sec.",
[31623]="~5 sec cast~An aimed shot that increases ranged damage by 200.",
[31673]="M~channeled~Drains 400-600 health from all enemies within 15 yards every 1 sec. Roots itself for 11 sec.",
[31698]="~~",
[31703]="~~Pull somebody towards you. This spell is meant for general use on creature scripts.",
[31704]="~channeled~Psychic forces levitates the target in the air, leaving them helplessly suspended.",
[31715]="~~Charges an enemy with energy, inflicting 4,500 Nature damage over 12 sec. While the target is affected, the static periodically zaps its nearby allies with Nature damage as well.",
[31717]="I~3 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 278-322.",
[31718]="M~~Surrounds an enemy with a cyclone for up to 6 sec.",
[31901]="~~Physical and magical damage taken is reduced by 75%.",
[31904]="~~Increases chance to block by 75% for 8 sec and deals 463-537 Holy damage for each attack blocked while active.",
[31909]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 4 sec. and inflicts normal damage plus 300.",
[31911]="~~Inflicts 150% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[31914]="~2 sec cast~Inflicts Arcane damage to enemies in a cone in front of the caster, reducing their movement and increasing the time between their attacks for 10 sec. Damage: 1,700-2,300.",
[31916]="~~750 Shadow damage inflicted every 3 sec for 24 sec.",
[31942]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 3 targets for normal damage plus a bonus.",
[31945]="~~2,400 Fire damage to itself every 1 sec.",
[31946]="~~Throws a Proximity Bomb.",
[31948]="~1 sec cast~Encumbers the target with moss, slowing attack and casting speed by 50%.",
[31956]="B~~A vicious attack that causes the target to bleed profusely until fully healed. Deals 685-815 damage every 2 seconds until healed.",
[31970]="IM~1.5 sec cast~Frightens all enemies within 99 yards for 8 sec.",
[31972]="C~~Grip an enemy tightly in the fist of the legion, inflicting 375,000 Shadow damage over 5 min.",
[31981]="~~Summons an Earthgrab Totem that lasts 30 sec. and periodically immobilizes nearby enemies.",
[31985]="~~Summons a Stoneskin Totem with 5 health at the feet of the caster. The totem protects party members within 30 yards, reducing melee damage taken by 640. Lasts 1 min.",
[31991]="~~Summons a Tainted Nova Totem at the caster's feet.",
[32014]="~1.7 sec cast~Inflicts 3,000 Nature damage to nearby enemies and knocks them high in the air.",
[32052]="~~Your soul is captured.",
[32055]="~~Inflicts normal damage plus 200 to an enemy, knocking it back.",
[32111]="~1 sec cast~Strikes an enemy with the finger of death, inflicting 20,000 shadow damage upon them, their children, and their children's children.",
[32124]="~~Kills all enemies.",
[32264]="~~All enemies within 55 yards: casts 50% slower for 4 sec. Stacks up to 4 times.",
[32265]="~~Pulls all enemies within 50 yds. toward the caster.",
[32300]="~~",
[32302]="~~Inflicts Fire damage to nearby enemies. Damage: 1,585-1,665.",
[32309]="P~~Shoots poison at an enemy, inflicting Nature damage, then additional damage every 3 sec. for 6 sec. Damage: 8,325-9,675.",
[32323]="~~Charges an enemy, inflicting normal damage plus 75 and stuns the opponent for 2 sec.",
[32325]="~0.5 sec cast~Deals 1,663-2,137 Shadow damage to the target, knocking it back.",
[32337]="I~2 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 2,775-3,225.",
[32346]="~1 sec cast~Rips the target's soul from its body. The dark side of the soul forms a ghostly being bound to the caster's will. Lasts 2 min.",
[32358]="~1 sec cast~Reflects spells back to caster. Deals 750 shadow damage to melee attackers. Lasts 6 sec.",
[32361]="~~Imprisions the target in crystal, dealing 10% of their maximum health as Nature damage and stunning them for 5 sec.",
[32363]="I~1 sec cast~Inflicts Fire damage to an enemy. Damage: 1,403-1,897.",
[32364]="IM~1 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 1,233-1,667.",
[32365]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 5 sec. Damage: 744-956.",
[32371]="~~Summons Ethereal Beacon.",
[32421]="~~Lets out a soul scream, disorienting nearby enemies for 2 sec.",
[32422]="~1.5 sec cast~Inflicts 999-1,351 Shadow damage to an enemy.",
[32424]="~2 sec cast~Summons a Draenei spirit.",
[32445]="~~1,950-2,050 Holy damage to the target and up to 9 more.",
[32453]="I~0.5 sec cast~Uses a Holy elixir to heal the caster for 32,000.",
[32965]="~~Itself: attacks 75% faster for 10 min. 1,488-2,012 Shadow damage to all enemies within 60 yards every 2 sec.",
[33009]="~~Inflicts 1 Arcane damage to an enemy.",
[33031]="I~channeled~Launches magical missiles at an enemy, inflicting Arcane damage each second for 3 sec. Damage: 3,000.",
[33051]="~3 sec cast~Inflicts Fire damage to an enemy. Damage: 8,550-9,450.",
[33054]="M~~Reduces magic damage taken by 75% for 30 sec.",
[33061]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 6 sec. Damage: 6,013-6,987.",
[33129]="~~Deals 500 Shadow damage every 2 sec.",
[33130]="~~Causes the enemy target to run in horror for 3 sec and causes 1,750-2,250 Shadow damage. The caster gains 100% of the damage caused in health.",
[33131]="~3 sec cast~Summons a Wild Fel Stalker to assist the caster.",
[33132]="~~Inflicts Fire damage to nearby enemies. Damage: 2,313-2,687.",
[33144]="I~1.5 sec cast~Calls upon Holy magic to heal an ally.",
[33147]="~~Shielded against Physical and magical damage. Immune to Spell Interrupt. Immune to Stun.",
[33152]="I~4 sec cast~Invokes Holy magic to heal nearby party members.",
[33173]="~~Transforms an enemy into a sheep, forcing it to wander around for up to 10 sec. While wandering, the sheep cannot attack or cast spells, but regenerates very quickly. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[33175]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 5 sec. Damage: 657-843.",
[33230]="~~Inflicts normal damage plus 139-161 to an enemy, knocking it back.",
[33232]="~~Itself: attacks 200% faster. Itself: deals 50% less damage.",
[33237]="M~~Sends out a blast wave of magic, inflicting 1,750-2,250 Arcane damage to nearby enemies.",
[33238]="~~Attacks nearby enemies in a whirlwind of steel that lasts 15 sec. and inflicts normal damage plus 50.",
[33331]="~~Murmur instantly Kills the target.",
[33332]="~~Knocks down up to five targets.",
[33365]="~~",
[33390]="M~~Silence all enemies within 8 yards for 2 sec. In addition, you gain 33,483 Mana for each Mana Tap charge currently affecting you.",
[33525]="~1 sec cast~Snares all nearby enemies, turning them to stone.",
[33534]="M~~Shocks an enemy with concussive force, then inflicts additional Arcane damage every 3 sec. for 12 sec. Damage: 48.",
[33537]="~~Summons Syth Fire Elemental.",
[33538]="~~Summons Syth Arcane Elemental.",
[33539]="~~Summons Syth Frost Elemental.",
[33540]="~~Summons Syth Shadow Elemental.",
[33547]="M~~Strikes fear all enemies within 45 yards, causing them to flee in terror for up to 6 sec.",
[33551]="~2 sec cast~A spray of corrosive acid hits enemies in front of the caster, dealing 1,094-1,406 Nature damage every 3 sec and reducing their armor by 3,938 for 15 sec.",
[33563]="~~Draws all enemies to the caster.",
[33581]="~~Protects the caster from all attacks and spells for 10 sec., but also increases the time between attacks by 100% during that time.",
[33587]="~~",
[33617]="I~channeled~Calls down a molten rain, burning all enemies in a selected area for 903-997 Fire damage every 1 sec. for 6 sec.",
[33620]="M~~Shocks an enemy with concussive force, then inflicts additional Shadow damage every 3 sec. for 12 sec. Damage: 48.",
[33654]="~1 sec cast~Shatters all enemies turned to stone, dealing damage to their allies based on proximity.",
[33657]="~~A pulse of channeled sonic energy that deals 2,000 Nature damage and increases Nature damage taken by 2,000 for 45 sec.",
[33661]="~~Reduces an enemy's armor by 10% for 30 sec. Effect stacks up to 10 times.",
[33676]="~~Incites chaos in the minds of all enemies, causing them to randomly attack each other.",
[33689]="~~Pulls an enemy towards you.",
[33707]="~~Knocks nearby enemies back.",
[33709]="~~Charges the target. Weapon damage plus 75 to the target. Stuns the target for 2 sec.",
[33711]="I~1 sec cast~The air around you pulses with sonic energy...",
[33783]="~~Increases Shadow damage done by up to 60 for 45 sec. Stacks 25 times.",
[33789]="~~Shouts at nearby enemies causing them to flee in fear for 6 sec.",
[33792]="~~Shoots at an enemy, inflicting Physical damage and stunning the target for 6 sec. Damage: 2,125-2,875.",
[33793]="I~3 sec cast~Inflicts Fire damage to an enemy. Damage: 128-172.",
[33813]="~~Deals 12,350-13,650 damage to the target with the second highest threat within melee range.",
[33814]="~~150 Physical damage to all enemies within 20 yards. Stuns all enemies within 20 yards for 5 sec.",
[33834]="M~~Periodically removes magic effects from nearby enemies for 15 sec.",
[33841]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 850-1,150.",
[33846]="~~Inflicts Shadow damage to nearby enemies. Damage: 1,157-1,343.",
[33919]="~1 sec cast~Inflicts 919-1,181 physical damage to nearby enemies, stunning them for 3 sec.",
[33923]="~5 sec cast~Releases a massive burst of sonic energy that blasts nearby enemies with Nature damage, then inflicts additional Nature damage every 3 sec for 9 sec. While affected by Sonic Boom, enemy movement speed is reduced by 90%.",
[34121]="I~2 sec cast~Inflicts Fire damage to an enemy. Damage: 1,750-2,250.",
[34162]="~channeled~Pounds the ground, damaging nearby enemies",
[34168]="~~A cloud of foul spores blankets the area, dealing 1,080-1,320 Nature damage and dealing additional nature damage every 3 sec.",
[34172]="~~Deals 4,675-6,325 Arcane damage to any enemies in the target area.",
[34189]="~~Puts the caster in stealth mode. Lasts until cancelled.",
[34229]="~~Deals Fire damage to all enemies on the upper ledge.",
[34267]="~~Inflicts 600-1,000 damage on enemies in a cone behind the caster, knocking them back.",
[34268]="~~Inflicts 200 Nature damage and an additional 20 damage every 3 sec. to enemies in a cone in front of the caster. Lasts 20 sec.",
[34290]="~~Inflicts Nature damage to an enemy. Damage: 1,870-2,530.",
[34322]="~~Lets out a psychic scream, causing up to 5 nearby enemies to flee for 4 sec.",
[34341]="~~8,750-11,250 Fire damage to all enemies within 8 yards. Knocks back all enemies within 8 yards. Turns invisible.",
[34550]="~channeled~Regenerates all nearby friendly targets for 925-1,075 every 2 seconds for 45 sec. Channeled.",
[34551]="~~Turns the caster into a tree for 45 sec. While in this form the caster is immune to damage.",
[34557]="~~Summons Frayer Protector.",
[34605]="~~Teleports the caster 20 yd. forward unless something is in the way. Also frees the caster from any bonds.",
[34645]="~~Charges an enemy, inflicting damage to the target and any of its nearby allies, as well as knocking them all back. Damage: 90-110.",
[34659]="I~channeled~1,182-1,518 Fire damage to all enemies within 15 yards every 1 sec.",
[34661]="~1 sec cast~Sacrifices the current target, stunning it and leeching health every 1 sec for 8 sec.",
[34670]="E~~Increases the caster's attack speed by 75% and the Physical damage it deals by 75% for 10 sec.",
[34681]="~~Summons Thorn Lasher.",
[34682]="~~Summons Thorn Flayer.",
[34694]="P~~Blinds the target, causing it to wander confused for up to 10 sec. Any damage caused will remove the effect.",
[34697]="ID~1.5 sec cast~The target: takes 500 more damage from each hit for 18 sec. 903-997 Nature damage every 3 sec to the target for 18 sec. When it is triggered: the target: takes 500 more damage from each hit for 18 sec. When it is triggered: 903-997 Nature damage every 3 sec to the target for 18 sec. When it is triggered: when it is triggered: the target: takes 500 more damage from each hit for 18 sec. When it is triggered: when it is triggered: 903-997 Nature damage every 3 sec to the target for 18 sec.",
[34716]="~~Inflicts 2,375-2,625 Physical damage to nearby enemies, stunning them for 5 sec. and increasing the Physical damage they take by 550.",
[34741]="~1 sec cast~Attempts to raise a sapling life to aid the caster in battle. After 25 sec., if the servant still lives, it will sacrifice itself to heal the caster.",
[34759]="~0.2 sec cast~Summons a seedling to accompany the caster for 3 min.",
[34761]="~0.2 sec cast~Summons a seedling to accompany the caster for 3 min.",
[34762]="~0.2 sec cast~Summons a seedling to accompany the caster for 3 min.",
[34763]="~0.2 sec cast~Summons a seedling to accompany the caster for 3 min.",
[34780]="P~~Shoots poison at an enemy, inflicting Nature damage, then additional damage every 2 sec. for 6 sec. Damage: 1,444-1,856.",
[34794]="M~~Increase the Arcane damage the target takes by 1,200 for 30 sec.",
[34799]="~~An instant weapon attack that causes 50% of weapon damage plus an additional 1,200 damage for each application of Arcane Resonance on the target.",
[34803]="I~1.5 sec cast~Summon in reinforcements.",
[34941]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 18 sec. Damage: 96.",
[34970]="~~Increases the caster's attack speed by 60% and the Physical damage it deals for 2 min.",
[34974]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 3 targets for normal damage plus 200.",
[34980]="~~Summons a ward that lasts 30 sec. and periodically heals allies in an area around it.",
[35008]="I~1.5 sec cast~Hurls a watery bolt at all nearby enemies within 45, inflicting 1,619-1,881 Frost damage.",
[35010]="I~3 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 255-345.",
[35032]="M~~Increases the time between nearby enemies' attacks by 60% and slows their movement by 60% for 8 sec.",
[35054]="~~Inflicts 250% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[35059]="~~Hurl magical bolts at nearby enemies, inflicting Arcane damage. Damage: 1,619-1,881.",
[35107]="~0.5 sec cast~Immobilizes an enemy for 6 sec. and shocks it with electricity, inflicting Nature damage. Damage: 602-698.",
[35158]="~1.6 sec cast~Surrounds the caster with a protective shield that reflects 100% of harmful spells for 10 sec.",
[35159]="~1.6 sec cast~Surrounds the caster with a protective shield that inflicts 750 Arcane damage to melee attackers when hit.",
[35161]="~~Reduces an enemy's Stamina by 200 for 15 sec.",
[35181]="~~Do damage divided up evenly among all affected targets Damage: 5,700-6,300.",
[35250]="M~~Targets in a cone in front of the caster take 680-790 Fire damage and are Disoriented for 3 sec. Any direct damaging attack will revive targets.",
[35268]="~~Surrounds the caster with an inferno that periodically inflicts Fire damage to nearby enemies for 8 sec. While the caster is aflame, he/she cannot move or use his/her abilities.",
[35275]="~~Summons two Raging Flames.",
[35280]="~~Takes control of a humanoid enemy up to level 70 for 10 sec.",
[35285]="~~Summons Nether Wraith.",
[35289]="~~Increases the target's attack speed by 60% and the Physical damage it deals by 75 for 5 min.",
[35311]="P~~Reduces an enemy's attack speed by 35% for 10 sec. Reduces an enemy's armor by 35% for 10 sec.",
[35314]="~~Blasts an enemy with Arcane magic, inflicting normal damage plus 875-1,125 and knocking the enemy back. Damage: 875-1,125.",
[35318]="B~~1,758-1,942 Physical damage to the target and up to 4 more. 523-577 Physical damage every 2 sec to the target and up to 4 more for 8 sec.",
[35322]="M~2 sec cast~Itself: attacks 100% faster for 15 sec.",
[35327]="~1.5 sec cast~Pounds the ground, inflicting damage to nearby enemies and reduces an enemy's attack speed by 1%.",
[35354]="~~Instantly kills all enemies.",
[35410]="~~Melts the target's armor, reducing it by 1% for 1 min.",
[35412]="~~Charges an enemy, inflicting normal damage plus 4,500-5,500 and stuns the opponent for 3 sec. Damage: 4,500-5,500.",
[35754]="~~Charges an enemy, inflicting weapon damage to nearby enemies.",
[35759]="M~2.5 sec cast~Instantly burns an enemy, then inflicts additional Fire damage every 3 sec. for 12 sec. Damage: 1,520-1,680.",
[35769]="~~1,045-1,155 Fire damage to itself every 1 sec.",
[35865]="~3 sec cast~",
[35869]="~3 sec cast~",
[35941]="~2 sec cast~",
[36021]="M~~Drains 35 mana from your target and charges you with Arcane energy for 10 min. This effect stacks up to 3 times.",
[36022]="M~~Silence all enemies within 25 yards for 4 sec. In addition, you gain 1 Mana for each Mana Tap charge currently affecting you.",
[36051]="~~Burns nearby enemies for 414-456 fire damage every 3 seconds.",
[36096]="M~~Reflects the next magic spell back at its caster.",
[36119]="~~Summon a Void Zone that deals shadow damage to enemies that stand within it",
[36123]="I~2 sec cast~Imbeds a demon seed in the enemy target, causing 2,400 Shadow damage over 18 sec. When the target takes 2,500 total damage, the seed will detonate, inflicting Shadow damage to all enemies within 10 yards of the target.",
[36127]="~1.5 sec cast~Deals 1,850-2,150 Shadow damage to all enemies within 40 yards, knocking them back.",
[36142]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 6 sec. and inflicts normal damage plus 300.",
[36144]="I~2.5 sec cast~Calls upon Holy magic to heal an ally.",
[36152]="I~2 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 1,488-2,012.",
[36173]="I~1.5 sec cast~Curses an enemy for 10 sec., giving it 100% chance to heal its target by 2,313-2,687 on heal.",
[36176]="I~2.5 sec cast~Smites an enemy, inflicting Holy damage. Damage: 170-230.",
[36240]="~~Cause a shower of rocks and debris to pelt the targetted area",
[36297]="~~Silences nearby enemies, preventing them from casting spells for 4 sec.",
[36300]="~~Damage increased by 15%.",
[36383]="B~~Inflicts Physical damage to an enemy every 3 sec. for 20 sec. Damage: 453.",
[36405]="~~Stomps the ground, inflicting normal damage to nearby enemies and knocking them back.",
[36449]="~~The roof of Magtheridon's Lair collapses, dealing 5,250-6,750 damage and stunning everyone beneath for 2 sec.",
[36450]="~4 sec cast~All enemies: 100% more health.",
[36459]="~~Summons Tainted Water Elemental.",
[36461]="~~Hydross the Unstable purifies the target.",
[36512]="~~Inflicts normal damage to nearby enemies and knocks them back.",
[36705]="I~1 sec cast~Hurls a magical bolt at an enemy, inflicting Arcane damage. Damage: 1,850-2,150.",
[36723]="~~Summons a Phoenix to assist the caster.",
[36735]="~~Summons Flame Strike Trigger (Kael).",
[36797]="~~All enemies: deals 100% more damage for 30 sec.",
[36805]="I~2 sec cast~Inflicts Fire damage to an enemy. Damage: 18,000-22,000.",
[36815]="~~A shield of arcane power surrounds the caster, making him immune to interrupts. The barrier absorbs 80,000 damage and lasts for 10 sec.",
[36819]="I~4 sec cast~Inflicts Fire damage to an enemy. Damage: 45,000-55,000.",
[36834]="~~Causes an explosion of arcane magic around the caster, causing 1,750-2,250 Arcane damage and disorienting all targets.",
[36922]="I~2.5 sec cast~A bellowing roar terrifies all enemies within 35 yards for 4 sec.",
[36924]="I~channeled~Stuns the target's mind, dealing 3,750 Shadow damage over 3 sec.",
[36931]="~~Summons 1 illusions to aid the caster in combat and distract the enemy. Illusions last 1 min.",
[36932]="~~Summons 1 illusions to aid the caster in combat and distract the enemy. Illusions last 1 min.",
[36965]="B~~Inflicts Physical damage to an enemy every 3 sec. for 15 sec. Damage: 2,250.",
[36966]="~~Inflicts normal damage plus 4,375-5,625 to an enemy, knocking it back. Damage: 4,375-5,625.",
[36970]="~1 sec cast~Deals 4,050-4,950 Arcane damage to all enemies, knocking them back and slowing their movement speed for 8 sec.",
[36971]="I~2 sec cast~Inflicts Fire damage to an enemy. Damage: 5,525-7,475.",
[36992]="~~Increases the caster's attack speed by 60% and the Physical damage it deals by 75 for 10 min.",
[37018]="~~Sets an enemy aflame, inflicting 9,000 Fire damage over 10 sec. and sending it into a state of panic. While the target is affected, the flames periodically scorch its nearby allies for 300 damage as well.",
[37023]="~~Physical damage dealt is increased by 20% for 5 min.",
[37036]="~1.5 sec cast~Bombs all enemies in a selected area, inflicting Fire damage.",
[37057]="M~~Deals 1,850-2,150 physical damage to the target and additional fire damage over time.",
[37063]="~~Summon a Void Zone that deals shadow damage to enemies that stand within it",
[37098]="~channeled~Bombards the target and nearby allies with bone fragments, summoning 3 skeletons in the process.",
[37138]="~1 sec cast~Hurls a watery bolt at an enemy, inflicting 8,750-11,250 Frost damage.",
[37162]="I~1 sec cast~Takes control of a humanoid enemy up to level 25 for 6 sec.",
[37328]="M~~Burns the enemy for Arcane damage and inflicts additional damage over 12 sec. Damage: 195.",
[37329]="I~3 sec cast~Inflicts Fire damage to an enemy. Damage: 1,275-1,725.",
[37330]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 525.",
[37331]="~~Deals weapon damage plus 125 and increases the Physical damage taken by an enemy by 150 for 10 sec.",
[37332]="M~~Inflicts Frost damage to an enemy and reduces its movement speed for 8 sec. Damage: 950-1,050.",
[37334]="C~~Curses an enemy with agony, inflicting Shadow damage every 3 sec. over 30 sec. Only one curse per warlock can be active on any one target. Damage: 235.",
[37335]="~~Inflicts 200% weapon damage and leaves the target wounded, reducing the effectiveness of any healing by 50% for 5 sec.",
[37368]="~~Place a frost trap that freezes the first enemy that approaches, preventing all action for up to 20 sec. Any damage caused will break the ice. Trap will exist for 1 min.",
[37369]="M~~Stuns an enemy, rendering it unable to move or attack for 4 sec.",
[37370]="~~Draw all enemies to you.",
[37429]="~~A spout of water spews forth, dealing 1 Frost damage and knocking back any enemies in a cone in front of the caster.",
[37478]="~~Spit a geyser of water at a group of enemies within a 10 yd radius, dealing 3,238-3,762 Frost damage and knocking them back.",
[37548]="~~Taunts the target to attack you, but has no effect if the target is already attacking you.",
[37605]="E~~Decreases the time between your attacks by 50% for 8 sec.",
[37640]="~~Attacks nearby enemies in a whirlwind of steel that lasts 12 sec. and inflicts normal damage plus 50. Damage: 3,000.",
[37660]="~~Whirls around, dealing damage to nearby enemies and knocking them back. Damage: 4,375-5,625.",
[37674]="~2 sec cast~Chaotic magics coalesce, inflicting Fire damage to an enemy.",
[37676]="~2.5 sec cast~The very sound of insanity.",
[37730]="~2 sec cast~A frozen crest of water splashes over targets in front of the caster, dealing 3,938-5,062 Frost damage and increasing the time between attacks by 400%.",
[37752]="~~",
[37764]="~~Inflicts 1 damage to nearby enemies.",
[37770]="~~Shoots at an enemy, inflicting Physical damage.",
[38017]="~~",
[38028]="~~Entombs the target in a grave of water, causing them to take damage when the watery tomb implodes.",
[38112]="~channeled~Immune to all damage.",
[38145]="~2 sec cast~Inflicts 2,313-2,687 Nature damage to enemies in a cone in front of the caster.",
[38151]="M~~Absorbs 10,000 damage for 1 min.",
[38153]="~channeled~Deals 1 Nature to the target and all nearby enemies.",
[38194]="~~Teleports the caster to an enemy target. Also frees the caster from any bonds.",
[38197]="IM~5 sec cast~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 5,088-5,912.",
[38209]="I~3 sec cast~Calls upon Holy magic to heal an ally.",
[38234]="~~Inflicts Frost damage to an enemy and reduces its movement speed for 8 sec. Damage: 5,400-6,600.",
[38235]="~~Encases the target and any of its nearby enemies in a tomb of water, stunning them and dealing 900 Frost damage every 1 sec for 4 sec.",
[38236]="~~Summons a Searing Totem with 25,000 health at your feet for 1 min that repeatedly attacks an enemy within 40 yards for 2,550-3,450 Fire damage.",
[38245]="IM~2 sec cast~Transforms an enemy into a sheep, forcing it to wander around for up to 6 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[38246]="~~Coats the target in a slick coat of sludge, reducing damage and healing done by that target by 50% and dealing 500 Nature damage every 3 for 24 sec.",
[38280]="~~Charges an enemy with energy, inflicting 10 Nature damage over 20 sec. While the target is affected, the static periodically zaps its nearby allies with Nature damage as well.",
[38304]="~~Summons an Earthbind Totem that lasts 45 sec. and periodically reduces the movement speed of nearby enemies to 50% of normal.",
[38306]="~~Summons Greater Poison Cleansing Totem.",
[38310]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 5 targets for normal damage plus 6,475-7,525. Damage: 6,475-7,525.",
[38313]="~~Pummels an enemy for 15 damage and interrupts the spell being cast for 5 sec.",
[38316]="~~Entangles an enemy in roots, inflicting Nature damage every 2 sec. and immobilizing it for up to 10 sec. Damage: 500.",
[38330]="I~0.9 sec cast~Calls upon Nature magic to heal an ally.",
[38335]="~~Hurls a watery bolt at all nearby enemies within 45, inflicting 2,775-3,225 Frost damage.",
[38358]="~~Unleashes the power of the tides on nearby enemies, knocking them up in the air and encasing them in ice for 3 sec.",
[38361]="I~2.3 sec cast~Inflicts Fire damage to enemies in a cone in front of the caster. Damage: 150.",
[38366]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 3 targets.",
[38371]="~~Send your pet into a rage causing 50% additional damage for 18 sec. While enraged, the beast does not feel pity or remorse or fear and it cannot be stopped unless killed.",
[38373]="~~Go into a rage, increasing your damage by 30%. Your pet also goes into a rage, causing 50% additional damage for 18 sec. While enraged, the beast does not feel pity or remorse or fear and it cannot be stopped unless killed.",
[38374]="~~Shoots at an enemy, inflicting Physical damage. Damage: 3,600-5,400.",
[38385]="~~Consecrates the land beneath Paladin, doing 15,000 Holy damage over 20 sec to enemies who enter the area.",
[38431]="~~Summons a Fathom Sporebat to accompany the caster until dismissed.",
[38433]="~~Summons a Fathom Lurker to accompany the caster until dismissed.",
[38441]="~~Blasts an enemy target with shadow, dealing damage equal to half their total health.",
[38445]="~2 sec cast~Inflicts Fire damage to nearby enemies. Damage: 2,850-3,150.",
[38449]="~~Increases damage dealt by 65% and reduces time between attacks by 65% for 10 min. Stacks up to 3 times.",
[38509]="~~Instantly throws a bolt of lightning at an enemy, inflicting Nature damage. Damage: 8,325-9,675.",
[38523]="I~2.5 sec cast~Inflicts 1 Arcane damage to enemies in a cone in front of the caster.",
[38528]="~~Grants protection from attacks.",
[38540]="~~Pulls all enemies within 50 yards in.",
[38549]="~3 sec cast~Damage done is increased by 200%.",
[38574]="~~Summons Spore Drop Trigger.",
[38592]="~~Encases the caster in a magical shield, causing spells to be reflected back upon their target 100% of the time.",
[38595]="IM~1.5 sec cast~Strikes fear in an enemy, causing it to flee in terror for 4 sec. Only 1 target can be feared at a time.",
[38618]="~2 sec cast~200% weapon damage to all enemies within 8 yards.",
[38684]="~5 sec cast~",
[38688]="~~Itself: deals 500% more damage.",
[38739]="~~Deals 2,188-2,812 Nature to the target and all nearby players.",
[38755]="~~Summons Spore Strider.",
[38791]="M~~Banishes an enemy, preventing all action but making it invulnerable for up to 8 sec. Only one target can be banished at a time.",
[38797]="M~~1,875-3,125 Arcane damage to the target.",
[39016]="I~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 2,250-2,750 Shadow damage.",
[39020]="I~2 sec cast~Burns 1,425-1,575 mana of the target.",
[39061]="~~Inflicts Physical damage to an enemy every 3 sec. for 12 sec. Damage: 750.",
[39088]="~~2,000 Nature damage to its allies within 10 yards every 5 sec.",
[39091]="~~2,000 Nature damage to its allies within 10 yards every 5 sec.",
[39095]="~~Increases all forms of damage taken by an enemy by 100% for 10 sec.",
[39096]="~3 sec cast~",
[39117]="~~Visual transform for High Astromancer Solarian.",
[39144]="~~Lashes out in a vicious arc, inflicting normal damage plus 125 to enemies in a cone in front of the caster.",
[39199]="~~",
[39215]="B~~Inflicts Physical damage to an enemy every 5 sec. for 25 sec. Removed by any healing effect. Damage: 40.",
[39309]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 3,375-4,125.",
[39329]="I~3 sec cast~Sends a bolt of dark magic at an enemy, inflicting 4,394-5,106 Shadow damage.",
[39349]="I~2 sec cast~Shocks an enemy, inflicting Nature damage. Damage: 300-500.",
[39365]="~~Throws sonic bolts at any enemies between 25 and 100 feet",
[39415]="IM~1.5 sec cast~Strikes fear in an enemy, causing it to flee in terror for 4 sec. Only 1 target can be feared at a time.",
[39427]="I~1.5 sec cast~Frightens all enemies within 35 yards for 4 sec.",
[39635]="~~Throws the glaives of Azzinoth.",
[39813]="~~Summons Tidewalker Lurker.",
[39833]="~~",
[39835]="~~Fires a needle spine at an enemy target, dealing 2,890-3,910 damage to the target and an additional 2,280-2,520 damage to nearby enemies.",
[39837]="~~Fires a massive spine, impaling the target.",
[39855]="~~Summons a Flame of Azzinoth.",
[39869]="~~Separated from the blade, the spirits of Azzinoth enrage, dealing 500% additional damage and increase their movement speed by 200%.",
[39872]="~~Protects the caster from most attacks and spells. In addition, the caster regenerates health.",
[39878]="~~Deals massive damage to enemies. Damage: 8,500.",
[39945]="I~3 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 555-645.",
[39992]="~~Picks targets for Needle Spine.",
[40126]="~~Summons Supremus Punch Invis Stalker.",
[40157]="M~~Fires a burst of spirit energy at a single target, dealing 6,175-6,825 damage and halting its movement briefly. Targets hit by Spirit Lance will gradually regain mobility as the effect fades. Only usable on shadowy beings.",
[40175]="M~~Shackles nearby targets in chains of spirit energy, preventing all action for 5 sec. Any damage caused will break the effect. Only usable on shadowy beings. Damage: 1,900-2,100.",
[40184]="~5 sec cast~Stuns all nearby enemies for 6 sec.",
[40188]="~~Summons Doom Blossom.",
[40237]="~~Its allies within 30 yards: takes 500 less damage from each hit for 6 sec.",
[40239]="M~~Deals 2,775-3,225 Fire damage on impact and an additional 8,325-9,675 damage over 3 sec.",
[40240]="~~300 Fire damage every 1 sec to all enemies within 30 yards for 6 sec. 300 Fire damage every 3 sec to all enemies within 30 yards for 6 sec.",
[40241]="~~Its allies within 30 yards: attacks 25% faster for 6 sec.",
[40243]="~~Afflicts enemy targets, increasing Shadow damage dealt to them by 60% for 15 sec.",
[40251]="~1.5 sec cast~The shadow of death looms. Kills the target after 55 sec.",
[40266]="~~Summons Vengeful Spirit.",
[40268]="~channeled~Your spirit seeks vengeance.",
[40270]="~~Summons Shadowy Construct.",
[40276]="~~Summons a volcanic eruption to harm nearby enemies.",
[40303]="C~~Curses a target, causing them to lose mana and take damage when they cast spells.",
[40308]="~~",
[40314]="~~Fires a concentrated volley of spirit energy, dealing 9,900-12,100 damage to all targets within 12 yards. Only usable on shadowy beings.",
[40321]="M~2.5 sec cast~Immune to all damage for 6 sec. Stuns the target for 6 sec.",
[40322]="M~~Protects a friendly target with a barrier of spirit, absorbing 11,400-12,600 Shadow damage. Lasts 30 sec.",
[40325]="M~~A powerful strike that weakens the target, reducing the damage it deals by 10% for 5 sec.",
[40401]="~channeled~Slows the target by 30%.",
[40403]="~~Summons Maiev Shadowsong.",
[40409]="~~Heals itself for 5% of its health every 1 sec for 20 sec. Stuns itself for 20 sec.",
[40474]="~~Summons Ashtongue Defender.",
[40476]="~~Summons Ashtongue Sorcerer.",
[40484]="~~When it is triggered: 300 Nature damage every 3 sec to the target for 1 min. When it is triggered: the target: 500 less armor for 1 min.",
[40491]="~~A powerful blow that deals damage and confuses the target for 8 sec.",
[40504]="~~Inflicts 110% of normal melee damage to an enemy and its nearest allies, affecting up to 3 targets.",
[40505]="~~Inflicts 110% of normal melee damage to an enemy and its nearest ally.",
[40506]="~~Itself: deals 500% more damage. 1,000 Shadow damage to all enemies within 15 yards every 2 sec. All enemies within 15 yards: takes 30% more damage for 10 sec every 2 sec.",
[40535]="~~Uses a Holy elixir to heal the caster.",
[40536]="I~1.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 6,938-8,062.",
[40569]="~~Roots the target for 2 sec. Summons Fel Geyser.",
[40583]="~~Applies a mark of power to all nearby enemies, increasing Nature damage taken by 500%.",
[40584]="~~Applies a mark of power to all nearby enemies, increasing Frost damage taken by 500%.",
[40585]="I~3 sec cast~A barrage of demonic magic deals 3,000 Shadow damage to the target every 1 sec for 10 sec.",
[40594]="~~Itself: deals 85% more damage for 28 sec. 25% chance: itself: attacks 8% faster for 10 sec.",
[40595]="~~Inflicts 2,850-3,150 Nature damage and an additional 2,750 damage every 1 sec. to enemies in a cone in front of the caster. Lasts 5 sec.",
[40597]="~~Inflicts normal damage plus 1,000 to an enemy and knocks it down. Damage: 1,000.",
[40598]="I~2 sec cast~Inflicts Fire damage to an enemy. Damage: 2,550-3,450.",
[40599]="~~Lashes out in a vicious arc, inflicting normal damage plus 125 to enemies in a cone in front of the caster. Also reduces healing effects by 50%.",
[40602]="~~Charges an enemy.",
[40603]="~~The target: 100% less critical chance for 30 sec.",
[40607]="~~Causes an enemy to fixate upon the caster. While the target is fixated upon the caster, the target is very reluctant to attack anything else.",
[40616]="~~The target: deals 300% more damage for 30 sec.",
[40618]="~~",
[40631]="~~Deals 7,000-9,000 Fire damage to all enemies in front of the caster.",
[40637]="~~Summons Blaze.",
[40647]="~~Using the magic of Karabor, all enemies within the Black Temple are stunned for 30 sec.",
[40652]="~~Inflicts 20% normal melee damage and reduces the enemy target's movement speed by 30% for 10 sec.",
[40683]="~1.3 sec cast~Itself: deals 50% more damage for 20 sec. Itself: attacks 30% faster for 20 sec.",
[40685]="~~4,375-5,625 Shadow damage every 3 sec to the target for 12 sec.",
[40693]="~~",
[40694]="~1.3 sec cast~Summons Cage Trap Disturb Trigger.",
[40810]="~~Deals damage to up to 3 enemies, divided up evenly among all those affected. Damage: 76,000-84,000.",
[40823]="~~A shout of command that silences all nearby enemies for 10 sec.",
[40832]="~1.3 sec cast~Deals 925-1,075 Fire damage to the target and leaves a blaze upon the ground.",
[40834]="~~",
[40869]="~~Deals shadow damage to nearby targets.",
[40874]="~~The target: takes 5% more damage for 5 min. Stacks up to 99 times.",
[40880]="~~Reduces damage done by Shadow spells and effects by 25%, but increases damage done by Holy spells and effects by 25%.",
[40882]="~~Reduces damage done by Fire spells and effects by 25%, but increases damage done by Frost spells and effects by 25%.",
[40883]="~~Reduces damage done by Nature spells and effects by 25%, but increases damage done by Arcane spells and effects by 25%.",
[40891]="~~Reduces damage done by Arcane spells and effects by 25%, but increases damage done by Nature spells and effects by 25%.",
[40896]="~~Reduces damage done by Frost spells and effects by 25%, but increases damage done by Fire spells and effects by 25%.",
[40897]="~~Reduces damage done by Holy spells and effects by 25%, but increases damage done by Shadow spells and effects by 25%.",
[40903]="~~Heals the target for 100,000.",
[40904]="~1.5 sec cast~Deals 4,500-5,500 Shadow damage to any targets in front of the caster, healing for a portion of the damage dealt.",
[40980]="~~3,325-3,675 Fire damage to itself every 1 sec.",
[41078]="~2 sec cast~8,750-11,250 Shadow damage to all enemies within 20 yards.",
[41080]="~~Consumes the soul of the target, killing it instantly.",
[41105]="~~Decreases damage taken from all sources by 25%.",
[41106]="~~Increases attack speed by 25%.",
[41107]="~~Increases damage done by 25%.",
[41117]="~1.3 sec cast~Summons a Shadow Demon. The Shadow Demon will stun a target, then pursue it until death.",
[41126]="~~Deals Fire damage to nearby enemies.",
[41152]="~1 sec cast~5,400-6,600 Physical damage to the target.",
[41292]="~~Healing effects reduced by 100%. Regeneration effects reduced by 100%. Armor reduced by 100%. Defense reduced by 500.",
[41296]="~~Itself: 100% less critical chance.",
[41303]="M~1 sec cast~Deals 2,625-3,375 damage every 3 sec. Drains 2,625-3,375 mana every 3 sec.",
[41305]="~3 sec cast~Physical damage dealt is increased by 25%. Attack speed increased by 50%.",
[41333]="~~Ensures the balance of power between the members of the Illidari Council. Equalizes health between all council members.",
[41337]="~~Deals shadow damage over time. Increases damage dealt. Effects increase over time. Damage: 100.",
[41350]="~~Damage taken when damage dealt. Healing increased by 100%. Decreases maximum mana over time.",
[41364]="E~~Itself: attacks 100% faster for 10 sec.",
[41376]="~~Focuses upon the target, making the target immune to damage for 6 sec, but dealing a large amount of damage after 6 sec.",
[41410]="~1 sec cast~Increase the damage taken by the target by 100% for 10 sec.",
[41426]="~1 sec cast~Deals 9,250-10,750 Shadow damage to the target, confusing them for 5 sec.",
[41431]="M~~Absorbs 50,000 damage. Immune to spell interrupt effects. Increases attack speed by 100%. Increases casting speed by 100%.",
[41450]="~~A targeted party member is protected from all physical attacks for 15 sec.",
[41451]="~~A targeted party member is protected from all magical attacks for 15 sec.",
[41452]="~~Gives 20% additional armor to nearby party members for 30 sec. Players may only have one aura on them per paladin at any one time.",
[41453]="~~Increases the resistance of nearby group members to all schools of magic by 250 for 30 sec.",
[41455]="I~2.5 sec cast~Invokes Holy magic to heal nearby party members.",
[41459]="~~All melee attacks deal additional Holy damage equal to normal weapon damage. Unleashing this Seal's energy will judge an enemy, periodically causing Holy damage. Damage: 800.",
[41466]="~~Summons Blade of Azzinoth.",
[41467]="~2 sec cast~Unleashes the energy of a Seal spell upon an enemy. Refer to individual Seals for Judgement effect.",
[41468]="M~~Stuns an enemy, rendering it unable to move or attack for 6 sec.",
[41469]="~~Gives the caster a chance to deal additional Holy damage equal to 36% of normal weapon damage. Lasts 30 sec. Judging this command deals 6,175-6,825 Holy damage.",
[41471]="I~2 sec cast~Smites an enemy, inflicting 5,463-6,037 Holy damage.",
[41472]="I~2 sec cast~Consumes an enemy in flames, burning it and inflicting additional Fire damage every 2 sec. over 8 sec. Damage: 5,000.",
[41475]="~~Wraps the caster in a shield that lasts up to 20 sec., absorbing a maximum of 25,000 damage and reflecting half of any absorbed damage back onto the attacker.",
[41476]="~~Puts the caster in stealth mode for 30 sec.",
[41478]="M~~Dampens magic used against the targeted party member, decreasing damage taken from spells by up to 75% and healing spells by up to 500. Lasts 5 min.",
[41480]="~~1,000 Nature damage every 1 sec to the target for 4 sec. Summons Veras Vanish Effect every 5 sec.",
[41481]="I~1.5 sec cast~Calls down a pillar of flame, burning all enemies in a selected area and inflicting additional damage every 2 sec. for 12 sec. Damage: 4,625-5,375.",
[41482]="~~Calls down a blizzard that lasts 12 sec., inflicting 4,375-5,625 Frost damage every 2 sec. to all enemies in a selected area.",
[41483]="I~2 sec cast~Hurls a magical bolt at an enemy, inflicting Arcane damage. Damage: 12,950-15,050.",
[41488]="~~Summons Essence of Suffering.",
[41493]="~~Summons Essence of Desire.",
[41496]="~~Summons Essence of Anger.",
[41499]="~~Ensures the balance of power between the members of the Illidari Council. Equalizes health between all council members.",
[41524]="~~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 8,550-9,450.",
[41541]="~~Consecrates the land beneath Paladin, doing 13,500 Holy damage over 20 sec to enemies who enter the area.",
[41545]="~~Deals 2,625-3,375 Shadow damage to enemies in front of the caster.",
[41581]="~~Charges a target, knocking them back.",
[41602]="~~Adds a large amount of threat to the target.",
[41625]="~~Cannot be made invulnerable by Divine Shield, Divine Protection, Blessing of Protection, or Ice Block.",
[41915]="~~Summons Parasitic Shadowfiend.",
[41917]="~~A parasitic shadowfiend burrows its way through the target, dealing 3,000 Shadow damage every 2 sec for 10 sec. When the shadowfiend is finished, it leaves the target and seeks new prey.",
[41922]="~~Slows Supremus, reducing his movement speed by 70%.",
[41924]="~~Increases the caster's attack speed by 100% and all damage it deals by 100% for 5 min.",
[41926]="~~Deals 27,750-32,250 damage to a threatening target with the highest health within melee range.",
[42003]="~~Charges the target.",
[42005]="~~Causes the target's blood to boil, dealing 600 damage every 1 sec for 24 sec.",
[42035]="~~Summons Ashtongue Elementalist. Summons Ashtongue Rogue. Summons Ashtongue Spiritbinder.",
[42354]="~~Banishes an enemy, preventing all action but making it invulnerable for up to 45 sec. Only one target can be banished at a time.",
[42377]="~~Shapeshift into a bear for 30 sec, increasing damage but decreasing attack speed by 25%.",
[42380]="~~Sets an enemy aflame, inflicting 16 Fire damage over 4 sec. and sending it into a state of panic. While the target is affected, the flames periodically scorch its nearby allies for 300 damage as well.",
[42384]="~~Do damage divided up evenly among all affected targets. Damage: 28,500-31,500.",
[42389]="~~Deals 60% weapon damage and causes the target to take 100% additional damage from bleed effects for 1 min.",
[42395]="B~~Deals 1,735 damage every 2 sec.",
[42397]="B~~Deals 5,850-7,150 physical damage and causes the target to bleed for 2,335 damage every 1 sec.",
[42398]="~~Deals 1,235-1,365 physical damage and silences enemies for 2 sec.",
[42402]="~~Charges an enemy, inflicting 3,700-4,300 damage to the target and any of its nearby allies, as well as knocking them all back.",
[42403]="~~Heals itself for 4% of its health every 1 sec.",
[42405]="~~",
[42471]="~1.5 sec cast~",
[42552]="~~Summons Pulsing Pumpkin.",
[42556]="~~Immune to all damage. When it is triggered: 120% weapon damage to the target and up to 2 more.",
[42583]="~~Charges a target, stunning them and dealing a flurry of rapid attacks.",
[42587]="~~120% weapon damage to the target and up to 2 more.",
[42630]="~~6,125-7,875 Fire damage to all enemies within 4 yards.",
[42669]="~3 sec cast~Deals 13,125-16,875 Physical damage to all enemies within a 10 yard cone in front of the caster.",
[42672]="~~Encases the target in a block of ice.",
[42702]="D~~Decrepifies the target, reducing Strength by 100 and slowing movement by 30%.",
[42705]="E~~Increases attack speed by 5% and size by 5% per cast. Stacks up to 50 times.",
[42708]="~2 sec cast~Deals 2,188-2,812 damage to enemies within 60 yards, interrupting any spells being cast for 6 sec.",
[42714]="~~Summons Frost Tomb.",
[42723]="~3 sec cast~Deals 8,750-11,250 Shadow damage to all enemies within a 10 yard cone in front of the caster. In addition, deals 1,750-2,250 Shadow damage to all enemies, knocking them down.",
[42724]="~~Inflicts 150% of normal melee damage to an enemy and its nearest ally.",
[42729]="~2 sec cast~Deals 3,063-3,937 Shadow damage to enemies within 60 yards, interrupting any spells being cast for 8 sec. In addition, targets will take 5% more shadow damage. This effect can stack up to 40 times.",
[42730]="C~~Deals 200% of normal melee damage to an enemy and inflicts the target with Woe Strike. Any healing the target receives while afflicted with Woe Strike deals 875-1,125 Shadow damage to the healer.",
[42749]="~~Summons Ingvar Throw Dummy.",
[42783]="~~Infuses an enemy with Arcane power, causing them to harm nearby allies for 5,400-6,600 Arcane damage after 6 sec.",
[42912]="~~Summons Annhylde the Caller.",
[43093]="B~~A vicious attack that causes the target to bleed profusely until fully healed. Deals 2,375 damage every 2 seconds until healed.",
[43095]="M~~Affect all nearby players with a slow paralysis that stuns if not removed within 6 sec.",
[43096]="~~",
[43105]="~~Confuses itself.",
[43113]="~~3,063-3,937 Fire damage every 1 sec to all enemies within 3 yards for 15 sec.",
[43116]="~~40% weapon damage to all enemies within 8 yards every 1 sec.",
[43137]="~~1,250 Nature damage to the target.",
[43139]="E~~Decreases the time between your attacks by 100% for 6 sec.",
[43140]="~1 sec cast~Inflicts 4,375-5,625 Fire damage to enemies in a cone in front of the caster.",
[43143]="~~Summons Spirit of the Lynx.",
[43144]="~2 sec cast~",
[43152]="~~Itself: attacks 6,000% slower for 4 sec.",
[43213]="~channeled~Whirl around, spitting flame at all nearby enemies, increasing their vulnerability to Fire magic.",
[43215]="~~Inflicts 1,913-2,587 Fire damage to enemies in a cone in front of the caster.",
[43216]="~~Summons Column of Fire.",
[43267]="~~Do damage divided up evenly among all affected targets. Damage: 47,500-52,500.",
[43302]="~0.5 sec cast~Summons an Lightning Totem that lasts 1 min. and periodically damages nearby enemies.",
[43303]="M~~Instantly burns an enemy, then inflicts additional Fire damage every 3 sec. for 12 sec. Damage: 3,800-4,200.",
[43305]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 4 sec. Damage: 4,370-4,830.",
[43383]="~channeled~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 450.",
[43456]="~~Instantly overpowers an enemy, causing weapon damage plus 125. Can only be used after the target dodges. Overpower cannot be blocked, dodged, or parried.",
[43501]="~channeled~Draws the soul of the target into you, granting you their powers for 30 sec.",
[43575]="I~2 sec cast~Calls upon Holy magic to heal an ally.",
[43577]="M~~Dispels magic on the target, removing 1 harmful spell from an ally or 1 beneficial spell from an enemy.",
[43621]="~~A gust of wind carries the target high into the sky.",
[43622]="~1 sec cast~3,500 Nature damage to all enemies within 12 yards. All enemies within 12 yards: takes 25% more damage for 20 sec. Stacks up to 10 times.",
[43648]="I~channeled~An electrical storm surrounds the target, harming any allies of the target who are outside the eye of the storm. Damage increases over time. Damage: 800.",
[43649]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 2,700-3,300 Shadow damage.",
[43650]="~~Debilitates the target, lowering melee attack, spell casting, movement, and ranged attack speeds by 50%. Deals 750 Shadow damage every 2 sec. for 8 sec.",
[43651]="~~Charges an enemy, inflicting 35% of the caster's normal damage and stuns the opponent for 2 sec.",
[43661]="~~Deals 3,800-4,200 Nature damage.",
[43667]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 2,975-4,025.",
[43983]="~~Creates a fierce energy storm that reacts to nearby enemy players, zapping them with electricity when they cast spells.",
[44032]="~~The mental exhaustion of the Manticron Cube wearies even the most powerful of sorcerers.",
[44054]="~~Transforms the caster, unleashing the powers of nature upon all nearby enemies, dealing 9,999,999 Nature damage.",
[44120]="~~Charges your melee attacks with arcane power.",
[44131]="~~Drains the power out of all nearby enemies, reducing their damage done by 1% and increasing your damage done by 1%.",
[44136]="~~Place a frost trap that freezes the first enemy that approaches, preventing all action for up to 20 sec. Any damage caused will break the ice. Trap will exist for 1 min. Only one trap can be active at a time.",
[44137]="~3.5 sec cast~960-1,440 Fire damage to the target. Stuns the target for 3 sec. Stuns itself for 2 sec.",
[44141]="IM~2 sec cast~Imbeds a demon seed in the enemy target, causing 1,500 Shadow damage over 18 sec. When the target takes 2,500 total damage, the seed will detonate, inflicting Shadow damage to all enemies within 10 yards of the target.",
[44163]="I~5 sec cast~Summons an Imp under the command of the Warlock.",
[44174]="M~~Heals the target of 2,160 damage over 15 sec.",
[44176]="~~Deals 438-562 Frost damage to an enemy target. Causes triple damage against Frozen targets.",
[44178]="I~channeled~Ice shards pelt the target area doing 2,672 Frost damage over 8 sec.",
[44189]="I~2 sec cast~Inflicts Fire damage to an enemy. Damage: 2,700-3,300.",
[44192]="~~Summons Flame Strike Trigger (Kael - 5Man).",
[44194]="~~Summons a phoenix to assist the caster.",
[44218]="~~",
[44224]="~2 sec cast~Reverses gravity within the area of effect.",
[44256]="I~1.5 sec cast~Heals a friendly target for 2,590-3,010.",
[44257]="~~Summons Fire Nova Totem VII.",
[44265]="~~Summons Arcane Sphere.",
[44267]="IM~2 sec cast~Burns the enemy for 490 Fire damage and then an additional 925 Fire damage over 15 sec.",
[44268]="~~A vicious strike that deals weapon damage plus 320 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[44271]="~3 sec cast~Weapon damage to the target.",
[44272]="~channeled~Deals 158-192 fire damage for 8 sec to all targets in a cone in front of the engineer using the weapon. That is unless it explodes.....",
[44274]="~~Dispels Polymorph effects on a friendly target. Also restores 1,125-1,875 health and mana.",
[44276]="~2 sec cast~Creates 1 Explosive Sheep that charges the nearest enemy and explodes. Explosive Sheep are unstable and will self-destruct after 1 min.",
[44286]="~~Inflicts 50 damage and reduces the enemy target's movement speed by 60% for 10 sec.",
[44290]="~~Allows the rogue to vanish from sight, entering an improved stealth mode for 10 sec. Also breaks movement impairing effects. More effective than Vanish (Rank 1).",
[44291]="M~~Draws on the soul of the party member to shield them, absorbing 1,455 damage. Lasts 30 sec. While the shield holds, spellcasting will not be interrupted by damage. Once shielded, the target cannot be shielded again for 15 sec.",
[44294]="IM~channeled~Drains 4,500 health from an enemy over 3 sec., transferring it to the caster.",
[44314]="~~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 975-1,025.",
[44318]="~~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, inflicting greater Nature damage to each successive target. Damage: 1,850-2,150.",
[44319]="M~~Shocks an enemy with concussive force, then inflicts additional Arcane damage every 3 sec. for 12 sec. Damage: 2,357-2,643.",
[44320]="~channeled~Empowers the caster with fel energy, restoring their mana for 10 sec.",
[44352]="~~1,000 Arcane damage to all enemies every 2 sec. All enemies: takes 10% more damage for 10 sec every 2 sec. Stuns itself.",
[44732]="~~Swoop down from a distant height to attack your target, dealing 1,721-1,999 damage to it.",
[44779]="~~Increases the caster's attack speed by 50% and the Physical damage it deals by 50 for 10 min.",
[44799]="M~1 sec cast~Inflicts Frost damage to enemies in a cone in front of the caster, slowing their attack speed by 75% for 12 sec.",
[44807]="~~Itself: deals 10% more damage for 10 min every 5 sec. Itself: attacks 10% faster for 10 min every 5 sec.",
[44843]="I~1 sec cast~340,000-460,000 Frost damage to the target.",
[44844]="I~4 sec cast~Inflicts Fire damage to an enemy. Damage: 85,000-115,000.",
[44863]="I~1.5 sec cast~A howling roar terrifies all targets within 35 yards, causing them to flee for 4 sec.",
[44869]="~~",
[44872]="~1 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 1 min.",
[44883]="~channeled~Surrounds the target in an arcane bubble, suspending them.",
[44884]="~~Charges the target. Itself: attacks 99,999% slower for 5 sec.",
[45018]="~~Inflicts 463-537 Arcane damage to an enemy and increases the Arcane damage it takes by 500 for 40 sec.",
[45026]="~~A strong attack that increases melee damage by 58-74 and causes a high amount of threat.",
[45027]="M~1.5 sec cast~Restores health and mana to an ally over time.",
[45029]="~~A powerful strike that damages and corrupts the enemy, stunning it and dealing additional damage over time. Damage: 9,500-10,500.",
[45031]="~1 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 4,250-5,750.",
[45032]="C~~Curses the target with agony, causing periodic Shadow damage. This damage is dealt slowly at first, and builds up as the Curse reaches its full duration. When removed this Curse jumps to a nearby target. Lasts 30 sec. Damage: 100.",
[45065]="M~1 sec cast~Inflicts Frost damage to enemies in a cone in front of the caster, slowing their attack speed by 75% for 4 sec.",
[45069]="~~Summons Felmyst.",
[45078]="~~Itself: deals 500% more damage. Itself: attacks 150% faster.",
[45122]="~~Deals 1 damage to all enemies behind the dragon, stunning them for 2 sec.",
[45150]="~1 sec cast~Deals 20,000 Fire damage split between enemy targets within 65 yards in front of the caster. Increases Fire damage taken to all targets affected by 75%.",
[45185]="~~Deals 18,850-21,150 damage and reduces the target's armor by 50%. This effect removes the Burn effect.",
[45230]="M~~Itself: deals 35% more damage for 15 sec.",
[45232]="~~Inflicts Fire damage to nearby enemies. Damage: 13,125-16,875.",
[45235]="~2.5 sec cast~5,525-7,475 Fire damage to the target.",
[45248]="~1.5 sec cast~2,550-3,450 Shadow damage to all enemies within 20 yards.",
[45256]="~~Confounds the target, dealing Shadow damage and causing it to wander confused for up to 6 sec. Damage: 7,353-9,947.",
[45329]="~3.5 sec cast~Inflicts Shadow damage to enemies in an area. Damage: 3,238-3,762.",
[45342]="~3.5 sec cast~Sets an enemy aflame, inflicting 16,000 Fire damage over 10 sec. and sending it into a state of panic. While the target is affected, the flames periodically scorch its nearby allies for 300 damage as well.",
[45366]="~~Heals itself for 6,000,000.",
[45399]="~~2,000 Nature damage to all enemies within 3 yards every 1 sec. 2,000 Nature damage every 1 sec to all enemies within 3 yards for 10 sec.",
[45400]="~~Summons Unyielding Dead.",
[45411]="~~A corrupting mist blankets the target, dealing Nature damage. Damage: 4,000.",
[45442]="~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 3,000.",
[45495]="~~Itself: moves 200% faster.",
[45641]="~1 sec cast~Deals 1,619-1,881 damage to surrounding allies every 2 sec.",
[45661]="~1 sec cast~Encapsulates the target in an orb of energy for 7 sec.",
[45664]="~1.5 sec cast~Strikes an enemy with Legion Lightning that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting diminishing Shadow damage to each successive target. Damage: 3,007-3,493.",
[45737]="~1 sec cast~Launches magical fiery darts at enemies, dealing Fire damage. Damage: 1,663-1,837.",
[45746]="M~~475-525 Fire damage to its allies within 5 yards.",
[45800]="~~",
[45825]="~~A Blue Flame Ring",
[45836]="~~Summons Power of the Blue Flight.",
[45839]="~channeled~The power of the Blue Flight courses through you.",
[45855]="M~1 sec cast~A blast of fel-infused gas eminates from the caster, dealing 1,885-2,115 Nature damage and draining 3,000 health and 1,000 mana every 2 sec.",
[45866]="~0.8 sec cast~Deals 9,425-10,575 Nature damage and increases Physical damage taken by 100%.",
[45884]="~~Summons Brutallus Death Cloud.",
[45891]="~~Summons Sinister Reflection.",
[45892]="~~",
[45921]="~1 sec cast~Summons Armageddon Target every 2 sec.",
[45934]="M~~Conjures a creature of pure magic.",
[45954]="~~A shield of glacial ice reduces damage to the caster by 75%.",
[45998]="~~3,000 Shadow damage every 1 sec to enemies who stay in the area for 20 sec. All enemies within 15 yards: is healed for 100% less for 20 sec every 3 sec.",
[46009]="~~943-1,057 Shadow damage to all enemies every 1 sec.",
[46024]="~1 sec cast~Inflicts 330-770 Fire damage and stuns targets in a 5 yard radius for 2 sec. Any damage will break the effect. Unreliable against targets higher than level 76.",
[46026]="~0.5 sec cast~Stuns up to 5 enemies within 8 yds for 2 sec.",
[46143]="~~Summons Ahunite Coldwave.",
[46145]="~~30 Frost damage to the target.",
[46146]="~~",
[46153]="IM~channeled~Drains up to 2,500 mana from an enemy over 5 sec. and transfers it to the caster.",
[46154]="~~Summons Pure Energy. Stacks up to 99 times.",
[46165]="~~Absorbs 10,000 damage for 10 sec.",
[46176]="~~Summons Ahunite Hailstone.",
[46177]="~~Opens a vast array of portals to the nether, unleashing all manner of voidspawn into the area.",
[46182]="~~Kicks an enemy for 10% weapon damage, interrupting the spell being cast for 2 sec.",
[46217]="~2 sec cast~Summons Entropius.",
[46227]="~~Removes all movement impairing effects and all effects which cause loss of control of your character.",
[46228]="~~Pulls all enemies within 7 yards in every 0.3 sec. 500 Shadow damage to all enemies within 3 yards every 0.3 sec.",
[46269]="~~Summons a massive void zone around Entropius.",
[46282]="~~Summons a singularity that draws in all nearby matter.",
[46360]="~~10 Frost damage to all enemies within 3 yards. Knocks back all enemies within 3 yards.",
[46382]="~~Summons Ahunite Frostwind.",
[46394]="~~Deals increasing Fire damage over time. Spreads to nearby allies. Damage: 100.",
[46396]="~~5 Physical damage to all enemies within 20 yards.",
[46402]="~~1,000 Physical damage to all enemies within 20 yards. Knocks back all enemies within 20 yards.",
[46410]="~~Anveena's powers are being drained into the Sunwell.",
[46430]="~~",
[46474]="~~Anveena sacrifices herself, causing Kil'jaeden to take 25% increased Holy damage.",
[46548]="~~When it is triggered: knocks back the target.",
[46587]="~~Increases the caster's attack speed by 150% and all damage it deals by 500% for 5 min.",
[46605]="~0.8 sec cast~Ultimate ability.",
[46680]="~0.8 sec cast~5,100-6,900 Shadow damage to all enemies within 8 yards every 3 sec. All enemies within 8 yards: is healed for 50% less for 10 sec every 3 sec.",
[46707]="~~Destroys all of Kalecgos' blue drake helpers.",
[46763]="~~Increases the damage of nearby party members by 60% and attack speed by 20% for 30 sec.",
[46771]="~~Inflicts Fire damage to enemies. Damage: 650.",
[46878]="~~",
[47002]="~~Deals 1,000 damage every 3 sec.",
[47008]="~~Increases the caster's attack speed by 150% and all damage it deals by 900% for 30 min.",
[47113]="~~Knocks back all enemies within 9 yards every 1 sec.",
[47346]="~channeled~A field of arcane magic surrounds the caster, inflicting Arcane Damage and slowing enemies by 50%.",
[47707]="~~Summons Grand Magus Telestra.",
[47708]="~~Summons Grand Magus Telestra.",
[47709]="~~Summons Grand Magus Telestra.",
[47710]="~2 sec cast~",
[47743]="~~Tears the fabric of space, opening a Chaotic Rift near Anomalus.",
[47745]="~~Kills all enemies within 40 yards.",
[47747]="~channeled~Anomalus channels his chaotic energy into nearby rifts, increasing their attack range and the rate at which they create Chaotic Wraiths.",
[47748]="~~Channels energy from the caster to nearby Chaotic Rifts, charging them with energy. The caster is immune to damage while channeling.",
[47751]="~~Hurls a magical bolt at an enemy, inflicting Arcane damage. Damage: 2,025-2,475.",
[47756]="~channeled~Continuously pulls all players within 60 yards to the caster, rapidly dealing 75 Shadow damage for 6 sec.",
[47772]="~2 sec cast~Deals 2,357-2,643 Frost damage to all enemies within 60 yards, stunning them for 3 sec.",
[47773]="I~1.5 sec cast~Inflicts Fire damage to an enemy and enemies nearby. Damage: 1,700-2,300.",
[47944]="~0.2 sec cast~Deals 3,770-4,230 damage and knocks the targets up in the air.",
[47958]="~~Summons a series of crystal spikes that radiate out in all directions from the caster. After a short time, they will erupt from the ground, dealing 3,770-4,230 damage to all nearby enemies and knocking them into the air.",
[47981]="~2 sec cast~Magical spells will be reflected. 4 charges.",
[48016]="~~Inflicts 2,357-2,643 Physical damage to nearby enemies.",
[48017]="~~Increases the caster's Physical damage by 100%.",
[48020]="~~Teleports you to your Demonic Circle and removes all snare effects.",
[48094]="~~Deals periodic damage and slows the attack and casting speeds of nearby enemies over time. Movement breaks the effect. Damage: 100.",
[48096]="M~1 sec cast~Inflicts Frostfire damage to enemies in a cone in front of the caster, slowing their movement speed and dealing damage over time. Damage: 2,763-3,737.",
[48105]="~~Charges an enemy, inflicting 750 damage per sec for 15 sec. This effect is removed if the target reaches full health.",
[48130]="B~~Deals 6,598-7,402 damage and an additional 1,000 damage per sec. Lasts 6 sec.",
[48131]="~~Stomps the ground, inflicting normal damage to nearby enemies and knocking them down for 2 sec.",
[48132]="I~1 sec cast~Spits a ball of acid at an enemy, dealing 2,828-3,172 Nature damage and reduces their armor by 1,000. Stacks up to 50 times. Lasts 20 sec.",
[48133]="IP~1 sec cast~Inflicts 500 Nature damage to an enemy every 3 sec. for 1 min.",
[48136]="~~Summons 6 Jormungar Worms that persist until combat ends.",
[48137]="~~Inflicts 75% weapon damage to an enemy and leaves it wounded, reducing the effectiveness of any healing by 5% for 20 sec.",
[48138]="E~~Increases attack speed by 100% for 8 sec.",
[48139]="~~The caster goes into a craze, increasing movement speed by 100% and attacking targets randomly for 10 sec.",
[48140]="I~1 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, causing Nature damage to each. Damage: 2,313-2,687.",
[48144]="~~Causes nearby enemies to flee in fear for 5 sec.",
[48149]="~~",
[48179]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 10 sec. Damage: 1,650-1,850.",
[48193]="E~~Increases the caster's attack speed by 30% and the Physical damage it deals by 10% for 10 sec.",
[48256]="~~Deals 2,000 damage to surrounding enemies and lowers thier health by 500. Stacks up to 50 times. Lasts 30 sec.",
[48260]="~~Lashes out in a vicious arc, inflicting damage to enemies in a cone in front of the caster.",
[48261]="B~~Throws a spear at a target, dealing 1,885-2,115 damage and an additional 2,000 damage every 3 sec. for 9 sec.",
[48287]="~~Inflicts 100% of normal damage, and reduces the armor of an enemy by 20% for 5 sec.",
[48291]="D~~Afflicts the target with Fetid Rot, dealing 1,414-1,586 Nature damage every 3 sec. and decreasing healing received by 25%. Lasts 9 sec.",
[48292]="~~Slashes the target with darkness, dealing damage equal to half the target's current health.",
[48294]="M~2 sec cast~Surrounds the caster with an aura of Bane, which deals 1,414-1,586 Shadow damage to nearby enemies whenever the caster is dealt direct damage. Lasts 5 sec.",
[48380]="~~Deals 1,414-1,586 Shadow damage to surrounding enemies every 1 sec.",
[48400]="~channeled~Encases the target in a block of ice.",
[48423]="~~Deals 925-1,075 damage and increases Physical damage taken by 250. Stacks up to 100 times. Lasts 10 sec.",
[48529]="~0.5 sec cast~Deals 2,357-2,643 Shadow damage to all surrounding enemies.",
[48583]="~~Inflicts 100% of normal weapon damage and knocks back the enemy.",
[48639]="~~Inflicts 50% weapon damage to an enemy, reducing its movement speed by 60% for 5 sec.",
[48849]="~~Reduces all damage done by nearby enemies by 125 for 8 sec.",
[48873]="~1 sec cast~Slashes at an enemy, dealing 125% weapon damage and increasing the damage it takes from Bleed effects by 75%.",
[48878]="~1 sec cast~Slashes at an enemy, dealing 125% weapon damage and reducing its armor by 75%.",
[48920]="B~1 sec cast~A vicious attack that causes the target to bleed profusely until fully healed.",
[49034]="I~1.5 sec cast~Calls down a blizzard that lasts 6 sec., inflicting 1,665-1,935 Frost damage every 2 sec. to all enemies in a selected area.",
[49037]="IM~1.5 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 2,313-2,687.",
[49103]="~~Summons Fetid Troll Corpse.",
[49104]="~~Summons Hulking Corpse.",
[49105]="~~Summons Risen Shadowcaster.",
[49179]="~~Summons Crystal Handler.",
[49198]="~~Blasts an enemy with Arcane magic, inflicting normal damage plus 1,749-1,951 and knocking the enemy back. Damage: 1,749-1,951.",
[49356]="~channeled~Burns an enemy, removing flesh from the target.",
[49380]="~~Deals 1,885-2,115 Shadow damage to enemies within 50 yards. For every enemy damaged in this way, the caster gains a 2% damage increase.",
[49456]="~~Summons Drakkari Invader.",
[49457]="~~Summons Drakkari Invader.",
[49458]="~~Summons Drakkari Invader.",
[49527]="C~~Deals shadow damage over 9 sec. The effect is removed if the target falls below 50% of their maximum life.",
[49528]="~1 sec cast~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 1,665-1,935.",
[49537]="~2 sec cast~Breathes lightning at an enemy, inflicting Nature damage. Damage: 1,388-1,612.",
[49544]="I~1.5 sec cast~Tharon'ja glares at the target, dealing 1,040-1,160 Nature damage every 2 sec.",
[49548]="~~Inflicts 602-698 Nature damage to nearby enemies every 1 sec. for 10 sec.",
[49555]="~1.5 sec cast~Infests a nearby Drakkari Invader corpse, causing it to explode after a few seconds dealing 3,770-4,230 Nature damage to enemies within 5 yards.",
[49576]="~~Harness the unholy energy that surrounds and binds all matter, drawing the target toward the death knight and forcing the enemy to attack the death knight for 3 sec.",
[49637]="D~~Increases the Physical damage taken by an enemy by 15% for 10 sec.",
[49639]="~~Crushes your target, inflicting 150% melee damage.",
[50089]="C~1 sec cast~Inflicts Shadow damage every 2 sec. for 8 sec. Damage: 1,619-1,881.",
[50155]="~~Inflicts 600-1,000 damage on enemies in a cone behind the caster, knocking them back.",
[50228]="~~Deals 4,713-5,287 damage per sec. to surrounding enemies but slows movement speed by 50%.",
[50234]="~~Deals 150% melee damage to your target, knocking them down for 2 sec.",
[50255]="~1 sec cast~Deals 4,713-5,287 Physical damage and an additional 1,885-2,115 Nature damage every 3 sec. for 12 sec.",
[50476]="~4 sec cast~Summons an assortment of creatures and teleports the caster to safety.",
[50752]="~~Creates a storm of shadow that lasts 20 sec., blasting all enemies in a selected area for 1,665-1,935 Shadow damage and inflicting 602-698 additional damage every 1 sec.",
[50760]="~4 sec cast~Instanly shocks the target, dealing 1,750-2,250 Shadow damage and puts all nearby enemy targets in a state of meditation, incapacitating them for 6 sec. Breaks on damage.",
[50761]="IM~1 sec cast~Blasts an enemy with shadow, and inflicting additional shadow damage every 2 sec. over 10 sec. Damage: 2,313-2,687.",
[50774]="~1 sec cast~Stomp the ground, dealing Physical damage to enemies in a large area and knocking them into the air. Damage: 1,900-2,100.",
[50804]="I~1.5 sec cast~Inflicts Arcane damage to an enemy. Damage: 7,650-10,350.",
[50810]="~1 sec cast~Shatters all enemies turned to stone, dealing damage to their allies based on proximity.",
[50827]="~1 sec cast~Snares all nearby enemies, turning them to stone.",
[50830]="~~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, inflicting greater Nature damage to each successive target. Damage: 1,850-2,150.",
[50831]="M~~Surrounds the caster with 10 balls of lightning that have 50% chance of striking melee or ranged attackers for 1,000 damage. Each time the lightning shield strikes, a ball of lightning dissipates. Thus, the shield expires after 10 min. or after it has struck 10 times.",
[50834]="M~~1,000 Nature damage to all enemies within 10 yards every 2 sec.",
[50838]="P~~Inflicts Nature damage to an enemy. Damage: 707-793.",
[50843]="~1 sec cast~Hurls a boulder at an enemy, inflicting Physical damage. Damage: 2,380-3,220.",
[50844]="~~Damage suffered is shared with whomever is mirrored.",
[50846]="~~Deals Shadow damage to the target.",
[50868]="~~Inflicts 2,375-2,625 Physical damage to nearby enemies.",
[50883]="~~",
[50895]="I~channeled~Inflicts Nature damage to an enemy for 5 sec. Damage: 250.",
[50900]="~2 sec cast~Inflicts Nature damage to an enemy. Damage: 250.",
[50923]="~2.5 sec cast~Charges all enemies within 30 yards. 1,075 Shadow damage every 3 sec to all enemies within 30 yards for 21 sec.",
[50993]="~~66 Shadow damage to up to 1 enemies within 1 yards every 0.5 sec.",
[50997]="M~~Inflicts Frost damage and immobilizes an enemy target for up to 10 sec. Damage: 1,650-1,850.",
[51002]="~~Calls down a Azure Ring Captain to lay waste to your enemies.",
[51019]="~~Blasts the target with Arcane damage. Damage: 1,500.",
[51054]="M~~Amplifies magic used against an enemy, increasing damage taken from spells by up to 900 and healing spells by up to 1,800. Lasts 30 sec.",
[51103]="I~1.5 sec cast~Launches a Frostbomb that deals Frost damage and freezes the ground, dealing periodic damage and slowing the movement speed of enemies in an area. Damage: 650.",
[51110]="M~8 sec cast~Sends out a blast wave of magic, inflicting Arcane damage to nearby enemies. Damage: 9,000.",
[51121]="~1 sec cast~Deals 3,800-4,200 Arcane damage and plants a time bomb in an enemy target. After 6 sec the bomb explodes, dealing additional Arcane damage to nearby enemies equal to the amount of health missing from the target.",
[51135]="~~Drains 1,850-2,150 health from an enemy, healing the caster for up to ten times that amount.",
[51153]="~~Inflicts Arcane damage to an enemy. Damage: 4,782-6,468.",
[51162]="~~Shifts the caster to the astral plane for 18 sec. While shifted the caster is immune to magic damage but cannot move or attack.",
[51170]="E~~Increases damage done by 25% and casting speed by 100% for 12 sec.",
[51208]="~~",
[51280]="~~",
[51336]="~2 sec cast~Teleports all nearby enemy targets to the caster.",
[51750]="~~Lets out a bone chilling scream, stunning all enemies for 8 sec.",
[51849]="~channeled~943-1,057 Nature damage to all enemies within 10 yards every 1 sec. All enemies within 10 yards: takes 10% more damage for 15 sec every 1 sec.",
[51876]="M~~Instantly attack with both weapons. In addition, the next 2 sources of Nature damage dealt to the target are increased by 20%. Lasts 12 sec.",
[52022]="~~While active, grants immunity to Bleed, Poison, and Disease effects. In addition, Armor increased by 20%. Lasts 8 sec.",
[52026]="~1.5 sec cast~Slams the opponent, causing 120% weapon damage.",
[52027]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 8 sec and inflicts 75% of normal damage on each spin.",
[52029]="~~Inflicts 20% of normal damage to nearby enemies and knocks them back.",
[52092]="~~Electrically charges friendly units that come within 25 yds. of the caster, increasing their size and damage done by 30%.",
[52098]="~channeled~Charges the target with electricity.",
[52237]="~3 sec cast~Deals 2,313-2,687 damage to all enemies and shatters all Brittle Golems within 99 yds.",
[52238]="~1 sec cast~Strikes Volkhan's Anvil, creating a number of Molten Golems.",
[52387]="~1.5 sec cast~Heats up a Molten Golem, extending its life by 20%.",
[52405]="~~Summons Molten Golem.",
[52429]="~~Shatters the Cooled Golem, dealing 4,625-5,375 damage to nearby enemy targets.",
[52433]="M~~Burns the enemy for 450 Fire damage and then an additional 1,350 Fire damage over 9 sec.",
[52440]="~2.5 sec cast~",
[52443]="~~Molten Golems slow down as they cool.",
[52451]="~1 sec cast~Summons two Ghoul Minions near the caster.",
[52480]="~~Explodes a nearby ghoul, dealing 3,800-4,200 Fire damage to enemy targets within 10 yds.",
[52509]="~~All enemies: 99,000 less resistance for 26 sec.",
[52512]="~~Kills the target.",
[52586]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 1,885-2,115.",
[52592]="C~1 sec cast~Curses all enemies in a 5 radius around the target, dealing 2,828-3,172 Shadow damage, slowing movement speed by 30%, attack speed by 30%, and casting speed by 30%. Lasts 10 sec.",
[52611]="~2 sec cast~Summons two Skeleton Minions near the caster.",
[52658]="~~Charges an enemy with energy, inflicting 1,249-1,451 Nature damage over 10 sec and periodically zaps it's nearby allies for 1,249-1,451 Nature damage. After 10 sec, an electrical explosion occurs causing an additional 2,313-2,687 Nature damage to all enemies within 8 yards and knocking them back.",
[52666]="~~Meathook belches out a cloud of disease, dealing 713-787 Nature damage and interrupting the spell casting of nearby enemy targets for 4 sec.",
[52696]="~~Encases the targets in chains, dealing 1,000 Physical damage every 1 sec. and stunning the target for 5 sec.",
[52708]="~channeled~Steals the flesh of the target enemy, reducing the enemy's damage dealt by 75% and increasing the caster's by 75%.",
[52720]="~~A cresting wave of chaotic magic splashes over enemies in front of the caster, dealing 3,230-3,570 Shadow damage and 380-420 Shadow damage every 3 sec. for 15 sec.",
[52721]="IM~1 sec cast~Puts an enemy to sleep for up to 10 sec. Any damage caused will awaken the target.",
[52722]="I~1.5 sec cast~Inflicts 4,163-4,837 Shadow damage to an enemy.",
[52723]="M~~Heals the caster for half the damage dealt by a melee attack.",
[52737]="B~~Charges an enemy, dealing 2,850-3,150 Physical damage.",
[52766]="~~Time slows down, reducing attack, casting and movement speed by 70% for 6 sec.",
[52770]="~3 sec cast~Disperse into Sparks of Ionar.",
[52771]="B~~Savagely wounds the target, dealing 100% weapon damage, reducing healing effects by 25%, and 750 Physical damage every 1 sec. for 4 sec.",
[52772]="C~~Increases the cost of spells and abilities by 100% for 10 sec.",
[52774]="I~2 sec cast~Repairs 10% damage every 2 sec. for 6 sec. Only useable on Iron Vrykul.",
[52780]="~1.5 sec cast~Hurls a ball of lightning at the target inflicting 2,013-2,587 Nature damage to the enemy target.",
[52921]="~~Shocks the target, instantly dealing 3,238-3,762 Nature damage and the target has a chance to shock nearby friends.",
[52960]="I~5 sec cast~Emit a pulse of energy that deals 6,013-6,987 Nature damage to enemies within 20 yards.",
[52961]="~~100 Nature damage to all enemies every 2 sec.",
[53030]="P~~Drains 500 health from surrounding enemies per sec, transferring it to the caster. If any of these targets dies while afflicted, the caster will be healed for 10%. Lasts 10 sec.",
[53044]="I~2 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 143-193.",
[53318]="~0.6 sec cast~Smashes the target, inflicting 5,550-6,450 damage and knocking them up.",
[53333]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 943-1,057.",
[53336]="~~Tosses out a pile of bones and brings them to life. Creates one set of animated bones every 3 sec for 9 sec.",
[53400]="~~Sprays acid at the location of the target, creating a cloud that deals 707-793 Nature damage per second to enemies inside of it. Lasts 90 sec.",
[53406]="~~Shoots out sticky webs, dealing 2,357-2,643 damage and grabbing enemies, pulling them towards the caster.",
[53418]="~~Reduces an enemy's armor by 50% for 8 sec.",
[53456]="~~Fires a spike through the floor, impaling all targets within 4 yards, dealing 2,828-3,172 damage and knocking them up in the air. This attack ignores armor.",
[53463]="~channeled~Returns the flesh to the target.",
[53467]="~3 sec cast~Creates a swarm of locusts to protect the caster. These locusts deal 330-370 Nature damage per second to all enemies within 60 yards. Lasts 15 sec.",
[53472]="~3.2 sec cast~Rears up and smashes down on all enemies in front of the caster within 15 yards, dealing 9,425-10,575 damage and pounding them into the floor for 6 sec.",
[53520]="~channeled~Summons 2 Carrion Beetles every second for 4 sec.",
[53599]="~~Summons Anub'ar Darter.",
[53610]="~~Summons Anub'ar Assassin.",
[53614]="~~Summons Anub'ar Guardian.",
[53615]="~~Summons Anub'ar Venomancer.",
[53757]="~~Causes nearby enemy targets to be immune to the Daze effect.",
[53790]="~~A defensive combat stance.",
[53791]="~~An aggressive stance.",
[53792]="~~A balanced combat stance.",
[53801]="~~Increases the caster's attack speed by 25% and the Physical damage it deals by 50% for 10 min.",
[54102]="~2.5 sec cast~Summons an Ethereal Sphere to aid the caster in battle.",
[54121]="P~~Reduces healing by 75% for 30 sec.",
[54123]="~~Increases the caster's attack speed by 50% and the Physical damage it deals by 50% for 10 min.",
[54160]="~channeled~Increases the caster's attack and casting speed by 75% and the damage it deals by 75%.",
[54202]="~~Launches missiles at enemies, causing 1,758-2,042 Arcane damage.",
[54226]="M~~Inflicts 879-1,021 Arcane damage to an enemy and increases the Arcane damage it takes by 150 for 20 sec.",
[54235]="~~Deals 1,890-2,310 Fire damage to the target.",
[54237]="~~Shoots a blast of water at an enemy, dealing 2,775-3,225 Frost damage and knocking it back.",
[54241]="I~2.5 sec cast~Hurls a watery bolt at all nearby enemies within 45 yards, inflicting 1,850-2,150 Frost damage.",
[54249]="~2 sec cast~Spits a Lava Bomb at an enemy, inflicting 3,793-4,407 Fire damage.",
[54282]="I~1.5 sec cast~Inflicts 2,868-3,332 Fire damage to enemies in a cone in front of the caster.",
[54306]="~~Itself: takes 99% less damage.",
[54312]="~~Increases casting speed by 100% and Physical damage dealt by 25% for 10 min.",
[54361]="~channeled~Violently shifts the target into the void, dealing 750 Shadow damage per second. At the end of this effect, the target is fully shifted into the void and is able to see hidden void creatures.",
[54369]="~1 sec cast~Summons a Void Sentry.",
[54396]="~channeled~Channels a beam of dark energy at the target, causing Shadow damage over 12 sec. This damage is dealt slowly at first, and builds up as the channel reaches its full duration. Damage: 500.",
[54438]="~~Deals Shadow damage to a single target. Damage: 2,000.",
[54442]="~~Deals Shadow damage to a single target.",
[54462]="M~~Movement speed of nearby enemies is reduced by 50% for 6 sec. Reduces the attack power of nearby enemies by 25.",
[54479]="M~~Protects the target with an earthen shield, causing melee attacks to heal the shielded target. This effect can only occur once every few seconds. 20 charges. Lasts 2 min.",
[54481]="I~1 sec cast~Infuses a wounded ally with healing energy that spreads to another nearby ally. The spell affects up to 3 targets.",
[54511]="~~Shocks an enemy with concussive force, inflicting Nature damage and interrupting the spell being cast for 2 sec. Damage: 217-239.",
[54516]="M~~Increases melee, ranged, and spell casting speed by 35% for all party members. Lasts 20 sec.",
[54524]="M~2 sec cast~When damaged, reduces healing received by the attacker by 20%.",
[54527]="~~Lick the enemy, covering it in saliva that eats away 5% of its armor per application. Stacks up to 20 times.",
[54529]="~~Increases the caster's attack speed by 100% and damage dealt by 25% for 10 sec.",
[54715]="~~Grants the caster's melee attacks a chance to reduce healing effects on the target.",
[54719]="~~Infilicts 175% weapon damage to an enemy.",
[54827]="~~",
[54849]="~~1,750-2,250 Nature damage to all enemies within 99 yards every 2 sec.",
[54850]="~3 sec cast~The Drakkari Elemental emerges from the stone colossus!",
[54851]="~~The Drakkari Elemental emerges from the stone colossus!",
[54878]="~2 sec cast~Surge back into the Colossus.",
[54956]="~~Charges an enemy, knocking it back and inflicting normal damage plus 750. Damage: 750.",
[54970]="I~1.5 sec cast~Inflicts Nature damage to an enemy. Damage: 2,313-2,687.",
[54991]="~~",
[55081]="IP~3.5 sec cast~Inflicts 2,590-3,010 Nature damage to nearby enemies, then an additional 1,064-1,236 damage every 2 sec. for 16 sec.",
[55097]="~~Summons Phantom Mammoth.",
[55098]="~4 sec cast~The caster transforms into a powerful mammoth, increasing Physical damage done by 25% and granting immunity to Stun effects.",
[55100]="~~A loud roar the numbs the minds of enemies that hear it, reducing spell casting speed by 50% for 5 sec.",
[55101]="~2.2 sec cast~The ground trembles violently, inflicting Physical damage to nearby enemies. Damage: 3,563-3,937.",
[55102]="B~~Gores an enemy, inflicting Physical damage and causing it to bleed for additional damage over 21 sec. This attack cannot be blocked, dodged, or parried. Damage: 2,338-3,162.",
[55104]="~~Stabs an enemy, inflicting Physical damage. This attack cannot be blocked, dodged, or parried. Damage: 2,338-3,162.",
[55106]="~~A loud roar numbs the minds of enemies that hear it, reducing spell casting speed by 25% for 5 sec.",
[55126]="~~Constricts the enemy, rendering the target unable to move for 3 sec. When the effect ends, the target will be encased in snakes, stunning them for 10 sec. If the snakes surrounding the targets are killed, the target will be released.",
[55142]="~~The ground trembles, inflicting Physical damage to nearby enemies. Damage: 2,850-3,150.",
[55163]="~~Increases the casting speed proportionally with the amount of damage taken.",
[55218]="~1 sec cast~Summons a Rhino Spirit which charges your target, dealing 4,713-5,287 damage and knocking them into the air.",
[55250]="B~~Spins around in a whirlwind of steel, dealing 2,828-3,172 Physical damage to all nearby enemies and causing them to Bleed for an additional 1,000 damage per 3 sec, for 6 sec.",
[55276]="B~~Thrusts the caster's spear into the target, bypassing armor and dealing 4,713-5,287 Physical damage. In addition, the target will bleed for an additional 500 damage every 3 sec for 2 min.",
[55285]="E~~Attack speed increased by 100% for 8 sec.",
[55292]="~~Stomps the ground, dealing 4,713-5,287 Physical damage and knocking enemies away from the caster.",
[55297]="~2 sec cast~Itself: deals 50% more damage.",
[55470]="~~Inflicts 350% weapon damage and leaves the target unbalanced, reducing their defense skill by 100 for 6 sec.",
[55543]="~~Scream fiercely, dealing 4,275-4,725 Physical damage to nearby enemies.",
[55550]="B~~Hurls a dagger at an enemy, inflicting 5,088-5,912 Physical damage immediately and 2,000 damage every 1 sec. for 5 sec.",
[55593]="~~A wave of necrotic energy fills the room, completely preventing all healing effects for 17 sec.",
[55604]="DB~~Inflicts Nature damage to an enemy every 3 sec. for 15 sec. Damage: 85.",
[55626]="~~Sends a wave of Mojo surging through enemies in a line, dealing 950-1,050 Nature damage and additional damage every 3 sec for 9 sec.",
[55627]="~~Inflicts 8,080-8,920 Nature damage in a small area over 10 sec.",
[55648]="M~~Increases an ally's attack speed by 50% for 20 sec..",
[55697]="~~Inflicts 1,500-2,500 damage on enemies in a cone behind the caster, knocking them back.",
[55813]="~~Eck bites down hard, inflicting 150% of his normal damage to an enemy.",
[55814]="I~1.5 sec cast~Eck spits toxic bile at enemies in a cone in front of him, inflicting 2,970 Nature damage and draining 220 mana every 1 sec for 3 sec.",
[55815]="~1 sec cast~Eck leaps at a distant target.",
[55816]="~~Eck goes berserk, increasing his attack speed by 150% and all damage he deals by 500%.",
[55895]="~~Summons Flame Sphere.",
[55926]="~~417-483 Fire damage to all enemies within 18 yards every 0.2 sec.",
[55931]="~3 sec cast~Conjures a sphere of pure fire that floats through the air toward the target while firing searing beams at enemies that come within 18 yds.",
[55947]="~~Despawn effect.",
[55959]="I~channeled~Consumes the life force of the target, stunning it and inflicting 1,500 Shadow damage every 2 sec for 20 sec or until Prince Taldaram sustains 20,000 damage.",
[55964]="~~Puts the caster in stealth mode for 2.5 sec.",
[55968]="~~Instantly attack the target causing 120% of normal weapon damage. In addition, the next 3 successful melee attacks will restore 1% health. This effect lasts 10 sec.",
[56046]="~channeled~",
[56070]="~~Summons Wyrmrest Skytalon.",
[56071]="~~",
[56105]="~~Spins up a whirling vortex of Arcane energy, dealing Arcane damage to all enemies caught inside of it.",
[56119]="~~Summons Ahn'kahar Swarmer.",
[56120]="~~Summons Ahn'kahar Guardian.",
[56130]="D~~Diseases the enemy, causing 12,750 Nature damage over 30 sec.",
[56150]="~channeled~Itself: deals 200% more damage for 20 sec every 2 sec.",
[56151]="~~Protects Swarmers in a large radius around the caster, reducing damage taken by 1%.",
[56152]="~~Increases the target's damage done by 50%, sacrificing the caster in the process.",
[56219]="~~Increases the caster's damage it deals by 200% for 20 sec.",
[56272]="~1 sec cast~Deals 18,850-21,150 Arcane damage in a 40 yard cone in front of the caster. 5 sec after being damaged, the affected targets explode with energy, dealing 9,425-10,575 Arcane damage to nearby friends.",
[56354]="~~Increases the caster's movement speed by 200% for 15 sec.",
[56397]="~~",
[56408]="~~Attacks nearby enemies in a whirlwind of steel that inflicts normal damage.",
[56431]="~~Deals 4,713-5,287 Arcane damage to enemy targets within 10 yards, knocking them back.",
[56505]="~3 sec cast~Fires a beam of pure magic at an enemy, dealing 5,000 Arcane damage per second to all surrounding enemies for 5 sec.",
[56855]="~~Performs a spinning attack that hits all nearby enemies, dealing weapon damage plus 150% and knocking them back.",
[56891]="~~Blasts an enemy with lightning, inflicting Nature damage. Damage: 1,573-2,127.",
[56908]="~2 sec cast~Inflicts 8,750-11,250 Fire damage to enemies in a cone in front of the caster.",
[56909]="~~Inflicts 35% weapon damage to an enemy and its nearest allies, affecting up to 10 targets.",
[56910]="~~A sweeping tail strike hits all enemies behind the caster, inflicting 3,063-3,937 damage and stunning them for 2 sec.",
[56916]="~~3,700-4,300 Fire damage to all enemies every 8 sec. All enemies: takes 1,000 more damage from each hit for 1 min every 8 sec.",
[56926]="~~Creates a cloud of lightning that lasts 10 sec. blasting all enemies in a selected area for 1,575-2,025 Nature damage and inflicting 1,575-2,025 additional damage every 2 sec.",
[57055]="~2.5 sec cast~Reduces nearby enemies' damage by 75% and reduces the enemies' Defense by 500.",
[57058]="~~Blasts an enemy with Arcane magic, inflicting 9,425-10,575 Arcane damage.",
[57060]="M~~Increases the attack and casting speed of caster by 100%.",
[57063]="M~~Increases Arcane damage taken by 2,000 for 10 sec.",
[57088]="~2 sec cast~Shoots poison at an enemy, inflicting Nature damage. Damage: 3,063-3,937.",
[57094]="~~Inflicts 4,163-4,837 Physical damage to an enemy.",
[57095]="M~~Entangles an enemy in roots, inflicting Nature damage every 2 sec. and immobilizing it for up to 10 sec. Damage: 1,850-2,150.",
[57374]="I~2 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 2,357-2,643.",
[57376]="I~2 sec cast~Hurls a bolt of light magic at an enemy, inflicting Holy damage. Damage: 2,357-2,643.",
[57377]="I~2 sec cast~Light magic lashes out at every enemy, inflicting 5,655-6,345 Holy damage.",
[57381]="I~2 sec cast~Dark magic lashes out at every enemy, inflicting 5,655-6,345 Shadow damage.",
[57430]="~~Summons a field of crackling energy at a random target's location. This field deals 9,425-10,575 Arcane damage per second to all enemies within 30 yards of that location.",
[57432]="~~Lashes out with an instant pulse of arcane energy, inflicting 28,275-31,725 Arcane damage to enemies within 30 yards.",
[57492]="~~Inflicts Fire damage to nearby enemies and drenches them with lava, dealing an additional Fire damage over time. Damage: 2,000.",
[57496]="~5 sec cast~Causes nearby enemies to become insane.",
[57570]="~~Inflicts 6,938-8,062 Fire damage to enemies in a cone in front of the caster.",
[57579]="~~Deals 6,188-8,812 Shadow damage to any enemy within the Shadow fissure after 5 sec.",
[57598]="~~Jets of Lava shoot into the air and land on the battlefield, dealing Fire damage in an area.",
[57688]="~~Enrages the caster when focused by attacks and spells, increasing damage and attack speed.",
[57725]="I~2.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 3,150-3,850.",
[57807]="~~Hacks at an enemy's armor, reducing it more per Sunder Armor. Can be applied up to 5 times. Lasts 30 sec.",
[57941]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 2,828-3,172.",
[57942]="~~Hurls missiles of dark magic, inflicting Shadow damage to nearby enemies. Damage: 850-1,150.",
[57949]="C~~Deals 1,414-1,586 shadow damage when damaged. Jumps to nearby raid member.",
[58105]="~~Shadron's presence increases Fire damage taken by all enemies by 100%.",
[58663]="~0.6 sec cast~Stomps on an enemy, inflicting 3,770-4,230 Physical damage and knocking him down for 2 sec.",
[58666]="~~Lifts an enemy off the ground with a spiked fist, inflicting 28,275-31,725 Physical damage.",
[58678]="~0.5 sec cast~Unleashes a hail of jagged rock, striking target enemy every 0.1 sec for 3 sec, and damaging any additional enemies within 5 of the target.",
[58688]="M~2 sec cast~A torrent of Arcane energy is released, dealing 3,800-4,200 Arcane damage to enemies in front of caster. Enemy targets also take 1,000 Arcane damage every 3 sec. for 15 sec.",
[58690]="~~Inflicts 1,575-1,925 damage on enemies in a cone behind the caster, interrupting spell casting for 2 sec.",
[58693]="~~Calls down a blizzard that lasts 8 sec., inflicting 1,500 Frost damage every 2 sec. and slowing the movement speed of all enemies in a selected area by 40%.",
[58694]="~~Summons all nearby enemy targets to the location of the caster.",
[58766]="~channeled~Increases the target's Fire damage by 50% and reduces damage taken by 100%.",
[58769]="~~Charge an enemy, causing 65 damage and stunning it for 3 sec.",
[58835]="~~Increases the target's Fire and Shadow damage taken by 75% and deals Shadow damage when target attacks.",
[58839]="~~15 more damage. 60% weapon damage to the target. 283-317 Shadow damage every 3 sec to the target for 12 sec.",
[58841]="~~Increases the caster's Physical damage by 10% for 30 sec.",
[58845]="C~~Reduces the enemy target's maximum health by 25%, and inflicts 1,500 Shadow damage every 3 sec. for 30 sec.",
[58848]="~~Stops time in a 50 yard sphere for 2 sec.",
[58960]="~~Leaps at an enemy, inflicting 1 Physical damage, knocking all nearby enemies away, and creating a cloud of choking debris.",
[59085]="~~Attempts to weld an enemy to the ground, causing it to suffer periodic Nature damage while moving. Lasts 10 sec.",
[59099]="~1.6 sec cast~Knocks back all enemies.",
[59343]="B~~Inflicts Physical damage to an enemy every 3 sec. for 15 sec. Damage: 1,000.",
[59344]="~~Pummels an enemy for 2,828-3,172 damage and interrupts the spell being cast for 5 sec.",
[59347]="~0.5 sec cast~Casts a web over an enemy, immobilizing it and dealing 500 damage per second for 6 sec.",
[59348]="D~~Increases the Physical damage taken by an enemy for 20 sec.",
[59374]="M~~Destroys 750 Mana every 2 sec. for 8 sec, also dealing Arcane damage equal to the mana destroyed.",
[59379]="~~Distorts space around the Planar Anomaly, causing 2,125-2,875 Arcane damage to nearby units every 1 sec.",
[59386]="M~~Encases Prince Keleseth in bone armor, absorbing 7,400-8,600 damage for 1 min. While the armor holds, spellcasting cannot be interrupted by Physical attacks.",
[59414]="~channeled~All enemies: takes 25% more damage.",
[59416]="~1 sec cast~Calls a nearby raptor to assist King Dred.",
[59463]="~2.5 sec cast~Breaks all nearby friends within 20 yards out of snares, crowd-control and stunning effects.",
[59465]="E~~Enrages a Swarmer, increasing size and damage done.",
[59466]="~2 sec cast~Inflicts 3,238-3,762 Fire damage to nearby enemies and increases the Fire damage it takes by 35% for 3 min.",
[59516]="~~A splash of water drenches all nearby enemies, dealing 925-1,075 Frost damage and knocking them back.",
[59723]="I~2 sec cast~Burns 2,660-2,940 mana of the target.",
[59750]="~~A stone spike erupts below the current enemy target, dealing 5,550-6,450 Nature damage.",
[59820]="~~Ichoron's water is drained.",
[59910]="~1.5 sec cast~Summons an army of Fetid Troll Corpses to assist the caster.",
[59933]="~1.5 sec cast~Summons Fetid Troll Corpse.",
[60067]="~~Charges an enemy, inflicting normal damage plus 75 and stuns the opponent for 2 sec.",
[60639]="~~Sartharion's attacks become increasingly frenzied as twilight drakes are killed, increasing Physical damage and attack speed by 25%.",
[60708]="~~Reduces the armor of an enemy by 1,500 for 15 sec.",
[61248]="~~Tenebron's presence increases Shadow damage taken by all enemies by 100%.",
[61251]="~~Vesperon's presence decreases the maximum health of all enemies by 25%.",
[61254]="~~Sartharion's presence bolsters the resolve of the Twilight Drakes, increasing their total health by 25%. This effect also increases Sartharion's health by 25%.",
[61407]="~~Hurls a bolt of magic at an enemy, inflicting Arcane damage.",
[61564]="~~Summons Crystalline Tangler.",
[61632]="~~Increases the caster's attack speed by 150% and all damage it deals by 500% for 5 min.",
[61693]="~~Fires a salvo of magic missiles into the air. These missiles select a random nearby enemy target and slam into them, dealing 9,425-10,575 Arcane damage.",
[61696]="~~Inflicts 50% weapon damage to an enemy target.",
[61869]="~channeled~Focuses all the caster's energy into a single ball of lightning. This ball grows for 6 sec until it finally explodes, dealing 20,000 Nature damage to all enemies within 20 yards and knocking them down.",
[61879]="I~2 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, causing Nature damage to each. Damage: 4,163-4,837.",
[61887]="~~Tendrils of lightning shoot out of the caster's chest, lifting them into the air. These lightning tendrils deal 3,000 Nature damage to all enemies around the caster every second.",
[61890]="~~Inflicts 1,500 Nature damage every 3 sec.",
[61902]="~~Increases damage done by 25%.",
[61903]="M~3 sec cast~An attack infused with energy that inflicts 18,850-21,150 Nature damage and an additional 15,000 Nature damage per second.",
[61909]="M~3 sec cast~Hurls a fiery ball that causes 3,570-4,830 Fire damage and an additional 1,800 Fire damage over 6 sec.",
[61911]="~1 sec cast~5,000 Nature damage to all enemies within 6 yards. All enemies within 5 yards: takes 75% more damage for 20 sec. Stacks up to 10 times.",
[61915]="I~channeled~Spins around throwing off bolts of lightning at random enemy targets. Each bolt deals 3,770-4,230 Nature damage. Lasts 5 sec.",
[61923]="I~2 sec cast~Inflicts Holy damage to an enemy. Damage: 3,400-4,600.",
[61924]="~2.5 sec cast~You hurl molten lava at the target, dealing 4,250-5,750 Fire damage.",
[61964]="I~2.5 sec cast~Invokes Holy magic to heal nearby party members.",
[61967]="M~~Heals an ally for 46,250-53,750 every 3 sec. for 15 sec.",
[61968]="~9 sec cast~Encases the target in a block of ice.",
[61973]="~1.5 sec cast~Summons a Rune of Power under a random friendly target. This rune increases damage by 50% of all friendly and enemy targets within 5 yards. Lasts 1 min.",
[62016]="~2.5 sec cast~Charges a nearby orb with electricity.",
[62030]="~channeled~Inflicts 14,063-15,937 Nature damage every 1 sec and increases damage taken by 20% for 8 sec.",
[62038]="~~Deals increasing periodic damage to stationary enemies. Movement diminishes this effect.",
[62042]="~0.5 sec cast~Throws a stormhammer, dealing 2,451-2,551 damage to an enemy, knocking down and stunning the target for 2 sec, and causing a deafening thunderclap to all enemies nearby the target.",
[62054]="~~Unleashes a large blast of lightning, dealing 9,425-10,575 Nature damage to all enemies within 30 yards of the caster but killing the caster in the process.",
[62130]="~~Inflicts 200% weapon damage and leaves the target unbalanced, reducing their defense skill by 200 for 15 sec.",
[62131]="~0.5 sec cast~Strikes an enemy with a blast of lightning that inflicts 3,700-4,300 Nature damage. The bolt will arc to additional nearby enemies, inflicting 100% more Nature damage to each successive target.",
[62166]="~~",
[62189]="~~Summons Black Hole.",
[62207]="~~Increases damage dealt by 1% until the energy of the beam collapses.",
[62226]="~~Frozen targets hit by Flash Freeze are killed instantly.",
[62234]="~~Summons Icicle.",
[62236]="~~14,000 Frost damage to all enemies within 4 yards every 1.7 sec. Knocks back all enemies within 4 yards every 1.7 sec.",
[62239]="~~Increases damage dealt by 10%.",
[62240]="~~Inflicts 7,863-9,137 Fire damage to a number of targets based on Brightleaf Flux.",
[62241]="~~Traps careless trespassers in a paralytic field, rendering them immobile for 15 sec.",
[62269]="~~Summons a Rune of Death at a random enemy target's location. This rune deals 2,750 Shadow damage every half-second to anyone within 13 yards of that location.",
[62273]="~2 sec cast~Creates a Rune of Summoning near a random enemy. This rune will periodically summon Lightning Elementals, which will rush towards random enemies and explode.",
[62274]="M~1.5 sec cast~Covers the caster in magic runes, absorbing up to 20,000 damage. If 20,000 damage is absorbed, this damage in converted into a powerful burst of energy, increasing the caster's damage by 50% for 15 sec.",
[62275]="~~",
[62276]="~~Encases the caster in a sheath of pure electrical energy, reducing all damage taken by 99%.",
[62285]="~~Inflicts 8,325-9,675 Nature damage to enemies within 6 yards of the target.",
[62292]="~~The flaming tar burns anything nearby.",
[62301]="~~Calls an abyssal boulder from the sky, dealing Fire damage.",
[62310]="~~Stuns and inflicts 16,650-19,350 Physical damage every 1 sec for 5 sec.",
[62315]="~1 sec cast~Spews acidic bile at a target and nearby enemies, inflicting 6,000 Nature damage and 1,500 additional damage every 2 sec. for 18 sec.",
[62316]="~~Sweeps at the legs of an enemy, dealing 3,500 damage and causing knockdown for 3 sec.",
[62317]="~~Sunder the target's armor causing the Sunder Armor effect. In addition, causes 50% of weapon damage plus 90 for each application of Sunder Armor on the target. The Sunder Armor effect can stack up to 5 times.",
[62318]="B~~Fires an arrow that pierces an enemy's flesh, inflicting 4,513-4,987 Physical damage and causing 500 damage per 3 sec. for 12 sec.",
[62320]="~~Increases nearby allies' melee, ranged, and casting speed by 20%.",
[62321]="M~0.5 sec cast~Surrounds the caster with a runic barrier, absorbing 40,000 magical damage and reducing all Physical damage taken by 50%.",
[62322]="~~Strikes at an enemy with an electrified weapon, inflicting Nature damage equal to weapon damage plus 1,000.",
[62325]="~2 sec cast~Deals 8,550-9,450 Physical damage to enemies within 100 yards, interrupting any spells being cast for 8 sec.",
[62326]="~~Lands a cheap shot on an enemy, inflicting Physical damage and reducing the target's damage dealt by 3% for 20 sec.",
[62327]="I~1.5 sec cast~Strikes an enemy with a blast of runic lightning, inflicting 6,563-8,437 Nature damage.",
[62328]="IM~2 sec cast~Heals an ally for 6,938-8,062, then heals for an additional 3,000 every 3 sec. for 15 sec.",
[62331]="B~~Deals a vicious attack that causes the target to bleed profusely until healed past 90% of its maximum health. Deals 1,125 damage every 2 sec. for 1 min or until removed via healing.",
[62332]="~~Inflicts 5,088-5,912 Physical damage to an enemy, stunning it for 3 sec.",
[62333]="M~~Heals a friendly target for 9,263-9,737 per 3 sec. for 15 sec.",
[62334]="I~2 sec cast~Calls upon Holy magic to heal an ally.",
[62335]="I~1.5 sec cast~Smites an enemy, inflicting 4,950-6,050 Holy damage.",
[62337]="~2 sec cast~Melee attacks and abilities will be reflected for 30 sec. 60 charges.",
[62338]="~~A shield of runic power surrounds the caster, reducing all damage taken by 50% and inflicting 2,000 Arcane damage to attackers.",
[62339]="~3 sec cast~Deals 37,000-43,000 Physical damage to all enemies within a 10 yard cone in front of the caster.",
[62344]="I~2.5 sec cast~The stone fists slow the caster's move speed by 20% and increase damage dealt by 250%. In addition the devastating attacks have a chance to break the bones of the target, reducing chance to block, dodge, or parry by 100% for 20 sec.",
[62373]="~~The caster becomes Molten, increasing haste by 100%. In addition, Flames errupt out from the caster every second, dealing 1,885-2,115 Fire damage to enemies within 7 yards.",
[62374]="~~Causes the machine to re-evaluate his primary target.",
[62375]="~~Increases movement speed",
[62376]="~~Rams the target, dealing damage and knocking it forward.",
[62382]="~~The cold water causes molten Iron Constructs to rapidly solidify, rendering them unable to act. In addition, if they are dealt more than 5000 damage during this state, they will shatter, dealing 18,850-21,150 damage to all enemies in a 10 yard radius.",
[62383]="~~Deals 18,850-21,150 Physical damage to all enemies within 18,850-21,150 yards. Damage from this effect ignores armor.",
[62386]="~~The essence of Elder Stonebark increases physical damage dealt by Freya by 50%.",
[62393]="~~100,000 Nature damage to all enemies within 35 yards every 0.2 sec. Kills all enemies within 30 yards every 0.2 sec.",
[62396]="~channeled~Inflicts 3,000 Fire damage to enemies around the caster.",
[62400]="~~Fires a salvo of missiles into the air. These select a random nearby enemy target and slam into them, dealing 3,770-4,230 damage.",
[62402]="~0.5 sec cast~Inflicts Fire damage to an enemy. Damage: 425-575.",
[62411]="~~Inflicts 8,313-10,687 Physical damage to nearby enemies and knocks them back.",
[62437]="~2 sec cast~Deals 5,250-6,750 Physical damage to enemies within 50,000 yards, interrupting any spells being cast for 8 sec.",
[62444]="~~A strong attack that deals 3,938-5,062 additional Physical damage.",
[62450]="~~Increases damage dealt by 1% until the energy of the beam collapses.",
[62465]="~~Deals 9,425-10,575 Fire damage to nearby enemies.",
[62466]="~~Absorbs a torrent of electrical energy, inflicting 17,344-20,156 Nature damage to enemies in a cone between the caster and the power source.",
[62467]="~~The Elder is exhausted from lending its powers to Freya.",
[62469]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 10 sec. Damage: 5,550-6,450.",
[62478]="~~Physical damage reduced by 70%, but attacks deal 31,062 additional Frost damage. In addition, all enemies suffer 4,000 Frost damage every 2 sec. Lasts 20 sec.",
[62488]="~1 sec cast~Fires a bolt of magma at a random deactivated Iron Construct, activating it and causing it to defend the caster.",
[62494]="~~Contains liquid pyrite. Can be retrieved by demolisher mechanics.",
[62501]="~~A shard of ice that shatters icy chests.",
[62507]="~channeled~Subjugates the target to the will of Yogg-Saron, weakening it yet conferring a subtle control.",
[62519]="~~Increases healing received by 8%.",
[62526]="~~Immobilizes a target with a runic ward that detonates after 4 sec to inflict 11,250-13,750 Fire damage around the target.",
[62528]="~~The pressence of the Lifebinder heals Freya for 6,000 health every 1 sec.",
[62532]="~5 sec cast~The grip of the Protector prevents attacking and casting spells.",
[62533]="~~Deals 135,000-165,000 Frost damage to all nearby enemies, entombing them in ice.",
[62541]="~~Its allies within 6 yards: deals 25% more damage for 2 sec every 0.5 sec.",
[62546]="~channeled~Fires a jet of flame, burning all enemies in front of the caster within 30 yards, dealing 2,357-2,643 Fire damage every half-second for 3 sec. Additionally, the ground is scorched by this effect causing it to catch on fire, dealing 1,885-2,115 Fire damage every second to all enemies within 13 yards. Iron Constructs within this radius will begin to heat up, eventually becoming molten.",
[62560]="~~Empowers allies with the full might of Thorim.",
[62566]="~~Summons Extraplanar Spores Periodically.",
[62577]="~2 sec cast~Creates a moving cloud of icy rain.",
[62580]="M~~Inflicts Frost damage to nearby enemies, reducing their movement speed for 4 sec. Damage: 7,200-8,800.",
[62583]="M~2 sec cast~Inflicts Frost damage to an enemy and reduces its movement speed for 4 sec. Damage: 5,250-6,750.",
[62584]="~~Eonar's Gift heals Freya and all of her minions for 30% of their health.",
[62589]="~~Infects an enemy for 10 sec., causing it to inflict Nature damage to its nearby allies every 2 sec. Damage: 3,413-3,587.",
[62597]="IM~2.5 sec cast~Inflicts 7,069-7,931 Frost damage to nearby enemies, immobilizing them for up to 6 sec.",
[62608]="~~The Lasher inflicts Fire damage equal to 150% of their melee damage.",
[62613]="~~Charges an enemy, inflicting 4,625-5,375 Physical damage and knocking the enemy back.",
[62619]="~~The Potent Pheromones ward off the Protector's Grip.",
[62623]="I~1.5 sec cast~Inflicts 5,088-5,912 Nature damage to enemies within 8 yards of the target.",
[62648]="~~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, inflicting greater Nature damage to each successive target. Damage: 5,088-5,912.",
[62649]="~2 sec cast~Inflicts 6,013-6,987 damage to an enemy.",
[62650]="~~Increases damage done by 10% and reduces damage taken from all sources by 20%.",
[62653]="~2 sec cast~",
[62660]="~~Fires a missile towards a random target. When this missile lands, it deals 11,310-12,690 Shadow damage to all enemies within 10 yards of that location.",
[62661]="~2 sec cast~Deals 13,875-16,125 Fire damage to all enemies within 100 yards, superheating their armor and reducing its ability to protect them by 75% for 10 sec.",
[62662]="~3 sec cast~Empowers the caster with dark might, increasing physical damage by 100% but reducing movement speed by 55%, for 10 sec.",
[62664]="~~Attacks made against the Lasher trigger the protective bark to grow, increasing damage but slowing move speed.",
[62666]="~1.5 sec cast~Knocks back enemies in a radius around the caster.",
[62670]="~~Increases all damage done by 10% and healing received from all sources by 20%.",
[62671]="~~Increases all damage done by 10% and movement speed by 20%.",
[62680]="~2.7 sec cast~Stomps the ground causing geysers of flame to errupt under all enemies. These geysers deal 5,655-6,345 Fire damage, knocking the targets into the air and interrupting any spells being cast for 6 sec. In addition, the targets take 1,000 Fire damage per second for 6 sec.",
[62685]="~~Summons Ancient Conservator.",
[62686]="~~Summons Ancient Water Spirit. Summons Snaplasher. Summons Storm Lasher.",
[62687]="~~Summons Detonating Lasher.",
[62692]="~~Prevents mana regeneration from nearly all natural sources. Aspect of the Viper, Judgements of the Wise, Shamanistic Rage, and Spiritual Attunement remain at least partially effective. Also reduces melee attack speed by 20%.",
[62702]="~~Increases all damage done by 10% and total health by 20%.",
[62707]="~~Charges the target. Itself: attacks 999,999% slower for 4 sec.",
[62714]="~~Inflicts indiscriminate Shadow damage to creatures within 15 yds. Damage: 20,000-21,994.",
[62717]="~~Charges and grabs a random enemy target, tossing them into the caster's slag pot. The target is unable to attack the caster and takes 4,500 Fire damage every second for 10 sec. If the target survives, they are imbued with the magical slag, increasing their haste by 100% for 10 sec.",
[62776]="~2 sec cast~Deals 10% damage every 1 sec for 8 sec. Nearby enemies are also dazed for the duration.",
[62789]="~~The heart overloads, causing nearby creatures to return to life.",
[62790]="~~Fires an energy orb at a random pile.",
[62793]="I~1.5 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 1,913-2,587.",
[62807]="~~Envelops a location in starlight for 1 min, increasing attack and casting speed of friendly units within it.",
[62809]="~1.5 sec cast~Calls upon Holy magic to heal all nearby allies.",
[62821]="~~Warms nearby friendly creatures, preventing the effects of Freeze and Biting Cold, and increasing Spirit by 4. In addition, your Spells and Ranged attacks have a chance to singe enemies. Toasty fire can be extinguished by falling ice or Flash Freeze.",
[62823]="~1 sec cast~Conjures a Toasty Fire nearby that warms friendly units. Toasty fire can be extinguished by falling ice or Flash Freeze.",
[62832]="~~Consumes the scrapbot, repairing 1% of total health.",
[62834]="~~Explodes on death, dealing Fire damage to all nearby units.",
[62835]="~~Recharges a robot in the scrap pile, bringing it to life.",
[62836]="~~Itself: attacks 100% faster for 10 sec.",
[62862]="~~",
[62899]="~~",
[62906]="~~Deals 13,500-16,500 Natures damage to all nearby enemies and summons guardians of nature to surround the enemy.",
[62909]="~~Deals 13,500-16,500 Fire damage to all nearby enemies and leaves a blaze on the ground.",
[62911]="~~Deals 13,500-16,500 Stormstrike damage to all nearby enemies.",
[62926]="~~Summons Dark Rune Guardian.",
[62942]="~~Fortifies nearby allies.",
[62976]="~~Lightning arcs onto nearby locations.",
[62997]="~3 sec cast~A stream of plasma errupts from the cannon, dealing 17,000 Spellfire damage per second for 6 sec. This effect cannot be resisted.",
[63010]="~~A charging attack that inflicts 8,500 damage and removes 1 layer of Defend from the opponent.",
[63018]="~~Charges the target with divine energy, causing them to sear nearby allies for 9 sec.",
[63024]="~~Charges the target with dark energy, causing them to explode and pull in nearby allies after 9 sec.",
[63031]="~~Summons Guardian of Yogg-Saron every 10 sec.",
[63036]="~~Launches a rocket towards a random enemy. Once the rocket reaches the destination, it deals 5,000,000 Fire damage to all enemies within 3 yards.",
[63038]="I~1.5 sec cast~Hurls missiles of dark magic, inflicting Shadow damage and wounding nearby enemies, reducing the effectiveness of any healing by 25% for 10 sec.",
[63081]="~~Summons a cloud of Saronite vapor that lasts until destroyed... or something else happens.",
[63120]="~~Yogg-Saron takes control of the target's mind. Damage is increased by 100% and health is increased by 300% for 1 min. The target dies horribly when this effect is removed.",
[63135]="~~Summons Dark Rune Watcher.",
[63145]="~2 sec cast~Summons Saronite Animus.",
[63236]="~1.5 sec cast~Spits a Lava Bomb at an enemy, inflicting Fire damage.",
[63238]="~~Lightning arcs onto nearby locations.",
[63276]="~~Inflicts an ancient malediction on a target, siphoning 5,000 health every 1 sec. from enemies near the target, for 10 sec.",
[63305]="~~All attacks against you cause 60% of the damage taken to the attacker as well.",
[63317]="~2.5 sec cast~Inflicts 13,125-16,875 Fire damage to enemies in a cone in front of the caster.",
[63338]="~~Converts life force into pure mana energy.",
[63347]="~~The eyebeam blasts the nearby area, dealing Nature damage. Damage: 2,313-2,687.",
[63356]="~~The massive attack Inflicts Physical damage and decreases armor by 20% for 6 sec.",
[63364]="~~Creates a saronite barrier, reducing all damage taken by 99%.",
[63414]="~channeled~Spins up the dual cannons for 4 sec before unleashing a spray of lasers in a random direction, dealing 20,000 Spellfire damage every 0.2 sec to all enemies caught inside. Lasts 10 sec.",
[63420]="~~Inflicts 750 damage to all enemies, and increases Shadow damage taken by 10% per application.",
[63499]="M~~Dispels magic on an ally, removing 1 harmful spell.",
[63573]="~~The not so massive attack Inflicts Physical damage and decreases armor by 20% for 6 sec.",
[63575]="~~The feedback from the explosion sends the passenger flying for a short time.",
[63629]="~~543,855 Physical damage to the target.",
[63631]="~4 sec cast~Deals 100,000 Nature damage to all enemies within 15 yards.",
[63666]="~2 sec cast~Fires a shell filled with napalm at a random enemy target. The shell explodes upon impact, dealing 7,540-8,460 Fire damage instantly and an additional 32,000 over 8 sec. This effect attempts to target enemies over 15 yards away if possible.",
[63689]="~2 sec cast~Builds up a ball of plasma and fires it at a target, dealing 9,425-10,575 Spellfire damage.",
[63716]="~1.1 sec cast~Unleashes a hail of jagged rock, striking enemies every 0.2 sec for 2 sec.",
[63744]="~~",
[63745]="~~",
[63747]="~~",
[63766]="~~A massive arm sweep that causes a shockwave that inflicts 8,788-10,212 damage to anyone in it's path.",
[63784]="~~Instantly Whirlwind all nearby targets and for the next 8 sec you will perform a whirlwind attack every 1 sec. While under the effects of Bladestorm, you can move but cannot perform any other abilities but you do not feel pity or remorse or fear and you cannot be stopped unless killed.",
[63795]="~2.9 sec cast~Inflicts 7,500 Shadow damage. Also reduces Sanity by 9%.",
[63798]="~~Summons Dark Rune Sentinel.",
[63802]="~1.5 sec cast~Links the brains of two enemy targets. Afflicted targets suffer 3,000 Shadow damage and lose 2% Sanity every 1 sec. whenever they are more than 20 yards apart.",
[63808]="~channeled~Attacks nearby enemies in a whirlwind of steel that lasts 4 sec. and inflicts normal damage plus 300.",
[63809]="I~2 sec cast~Blasts an enemy with lightning, inflicting Nature damage. Damage: 5,950-8,050.",
[63811]="~2 sec cast~Summons a Bomb Bot, which falls to the ground and acquires a random target. If the Bomb Bot reaches its target it will explode dealing 23,563-26,437 Fire damage to all enemies within 5 yards.",
[63815]="~~Inflicts Fire damage to an enemy. Damage: 9,713-11,287.",
[63830]="~1.5 sec cast~Inflicts 5,000 Shadow damage and causes the enemy target to run in horror for 4 sec, then attempts to jump to another enemy within 10 yds. Also reduces Sanity by 3%.",
[63849]="~channeled~The heart of the XT-002 is exposed, leaving it vulnerable.",
[63883]="~~Blasts the target with Nature damage. Damage: 20,000.",
[63891]="~1.5 sec cast~Unleashes four streams of deadly energy that destroy any enemy targets they touch.",
[63894]="~~Protects the caster from all attacks and spells.",
[63968]="~~",
[64016]="~~Increases the Fire damage an enemy takes by 1,000 for 1 min.",
[64022]="~~Knocks back all enemies within 14 yards every 1 sec.",
[64059]="~~Drives all nearby targets insane, reducing Sanity by 100%.",
[64064]="~~Launches a rocket towards a random enemy. Once the rocket reaches the destination, it deals 5,000,000 Fire damage to all enemies within 3 yards.",
[64100]="~~Damage reduce by 30%. Strikes by Shield-Breaker or Charge remove 1 layer of Defend.",
[64122]="~~16,088-16,912 Shadow damage inflicted to enemies.",
[64123]="~~Grabs a nearby enemy and squeezes the life out of them, inflicting Physical damage every second.",
[64125]="~~Grabs a nearby enemy and squeezes the life out of them, inflicting 6,000 Physical damage every second.",
[64144]="~~A tentacle bursts from the ground, dealing 1,488-2,012 physical damage to enemies in a small area and knocking them back.",
[64145]="~1.5 sec cast~Weakens enemy units in a large area around the caster, reducing the damage they do by 20%. Channeled.",
[64146]="~~When it is triggered: 15,200-16,800 Physical damage to everyone in front of it.",
[64151]="~~Attacks the target with a spinning strike, knocking down and stunning them for 2 sec and inflicting increased weapon damage.",
[64152]="P~1.5 sec cast~Inflicts 21,000 Nature damage to an enemy and drains 21,000 Mana over 18 sec.",
[64153]="D~1.5 sec cast~Infects an enemy target with the plague, causing it to periodically retch uncontrollably.",
[64156]="M~1.5 sec cast~Reduces the attack and casting speeds of an enemy target by 60% and slows its movement by 60%. Lasts 20 sec.",
[64157]="C~1.5 sec cast~Dooms the target, inflicting 20,000 Shadow damage after 12 sec.",
[64159]="I~channeled~Transfers 2,000 health every 1 sec from the target to the caster. Lasts 5 sec.",
[64163]="~channeled~Looking into the maw of madness unhinges your mind, inflicting 5,700-6,300 Shadow damage and reducing Sanity by 4% every 1 sec. for as long as you are facing the caster.",
[64166]="~~Extinguishes all life. Kaput.",
[64170]="~5 sec cast~Conjures a Sanity Well that regenerates the Sanity of anyone who stands within it.",
[64171]="~5 sec cast~Channels a powerful storm of titan energy that periodically strikes at enemy targets with bolts of lightning strong enough to destroy weakened immortal creatures.",
[64173]="~~Yogg-Saron is momentarily stunned by the illusion shattering.",
[64174]="~1.5 sec cast~Absorbs 100 damage.",
[64187]="~~Shields the caster with electricity causing 250 Nature damage to attackers when hit. In addition, the caster is rendered immune to Stun effects.",
[64189]="~2.3 sec cast~Deals 7,600-8,400 physical damage and silences enemies for 4 sec.",
[64203]="~~Summon a Void Zone that deals Shadow damage to enemies that stand within it.",
[64210]="~~Summon a Life Spark that deals damage to nearby enemies.",
[64213]="~1 sec cast~Strikes an enemy with a blast of lightning that inflicts 4,625-5,375 Nature damage. The bolt will arc to additional nearby enemies, inflicting 50% more Nature damage to each successive target.",
[64216]="~5 sec cast~Emit a pulse of energy that deals 20,813-24,187 Nature damage to enemies within 20 yards.",
[64218]="~~Overloads a nearby Tempest Minion with a surge of storm energy.",
[64219]="~~Causes the caster to explode, unleashing a pulse of energy that deals 9,250-10,750 Nature damage to enemies within 50,000 yards.",
[64227]="~~Deals Nature damage to all enemies within 500 yards every 3 sec. Damage: 800.",
[64230]="~~100% weapon damage to the target.",
[64238]="~~Increases the caster's attack speed by 150% and all damage it deals by 900% for 30 min.",
[64352]="~0.8 sec cast~Fires a pulse of energy towards a random enemy, causing 4,242-4,758 Spellfire damage to all enemies in a cone facing the target enemy.",
[64369]="~~Its allies within 10 yards: deals 30% more damage for 2 sec every 1 sec.",
[64375]="~~A deadly attack that inflicts 2,313-2,687 Physical damage every 2 sec for 20 sec. Stacks up to 100 times.",
[64383]="~15 sec cast~Heals the caster for 50% of their total health. This is an automatic process that is triggered when the caster reaches low health. If all three parts are destroyed before any can repair themselves, the repair process will be interrupted and the caster will be permanently destroyed.",
[64386]="M~2 sec cast~The screech strikes fear into the hearts of all nearby enemies, causing them to flee in horror for 3 sec.",
[64389]="I~4 sec cast~A massive blast that inflicts 3,500 Shadow damage and increases Shadow damage taken by 100% for 5 sec.",
[64395]="~~Strikes at an enemy, inflicting 15,675-17,325 Physical damage.",
[64396]="~2 sec cast~Targets a player to be assaulted by the Guardian Swarm.",
[64402]="~~Launches a rocket towards a random enemy. Once the rocket reaches the destination, it deals 5,000,000 Fire damage to all enemies within 3 yards.",
[64412]="~~Massive blow that inflicts 8,788-10,212 damage and slowly fades the target to another plane of existence.",
[64422]="~2.5 sec cast~A Sonic Shockwave that deals 60,125-69,875 Physical damage to all enemies in its path. The Shockwave damage is split between all targets in its path.",
[64443]="~8 sec cast~Inflicts 76,313-88,687 Physical damage to nearby enemies.",
[64449]="~channeled~Summons Feral Defender every 3 sec.",
[64450]="~~Summons Unleashed Dark Matter.",
[64455]="~~Each essence increases the damage dealt by the Feral Defender by 50%. The Feral Defender can revive itself at the cost of one of its Feral Essences.",
[64457]="~~Summons Auriaya Seeping Essence Stalker.",
[64465]="~~The target becomes a beacon for Yogg-Saron's Empowering Shadows.",
[64473]="~~Itself: deals 20% more damage. Stacks up to 99 times.",
[64478]="~~The Feral Defender pounces the target stunning them for 4 sec and inflicting Shadow damage every 1 sec. Damage: 602-698.",
[64481]="~~Reduces chance to Crit to 0%.",
[64487]="~2 sec cast~Inflicts 655,500-724,500 Arcane damage to enemies.",
[64496]="~~Charges an enemy, dealing Shadow damage and interrupting spell cast for 6 sec. Damage: 927-973.",
[64528]="M~1 sec cast~Attempts to melt a nearby Flash Freeze, inflicting Fire damage equal to 100% of its total health over 10 sec.",
[64533]="~~Fires out a blast of heat, dealing 1,885-2,115 Fire damage instantly and an additional 10,000 Fire damage over 5 sec to all enemies.",
[64561]="~~4,713-5,287 Fire damage to all enemies within 3 yards every 1 sec.",
[64563]="~~Summons Flames (Initial).",
[64570]="~2 sec cast~Sprays Flame Suppressant into the air, coating the room and dousing all flames. In addition, any enemies affected will have their cast speed slowed by 50% for 8 sec.",
[64582]="~~Activates a heightened response mode in emergency situations, increasing damage and health by 25%.",
[64587]="~~Inflicts 5,850-6,150 Nature damage to enemies within 10 yards of the caster, knocking them back.",
[64599]="~2 sec cast~Inflicts Arcane damage to an enemy. Damage: 4,163-4,837.",
[64619]="~~Shoots a powerful cone of water that douses any flames within 15 yards, and deals 18,850-21,150 Frost damage and knocks back any enemies caught in the spray.",
[64623]="~2 sec cast~",
[64627]="~~Summons Frost Bomb.",
[64637]="~~The target becomes overwhelmed with power increasing damage done by 200% and causes a meltdown after 1 min.",
[64646]="~~Corrupts enemies' insight into the holy arts to stifle their healing ability.",
[64648]="~~",
[64666]="B~~A savage pounce that inflicts 2,775-3,225 Physical damage and an additional 2,313-2,687 Physical damage every 1 sec for 5 sec.",
[64709]="~~5,088-5,912 Fire damage to all enemies within 5 yards every 2 sec.",
[64757]="M~~Instantly attack with both weapons. In addition, the next 2 sources of Nature damage dealt to the target are increased by 20%. Lasts 12 sec.",
[64758]="~1.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 5 targets, inflicting greater Nature damage to each successive target. Damage: 5,088-5,912.",
[64774]="~~Reduces the armor, attack and movement speed of an enemy by 100% for 20 sec.",
[64821]="~~The target: 20% less armor for 20 sec. The target: attacks 20% slower for 20 sec. Slows the target by 20% for 20 sec. Stacks up to 5 times.",
[64840]="~~Summons Burst Target.",
[64972]="~~Shocks trespassers on Thorim's platform.",
[64994]="~~Summons Azeroth.",
[65062]="~~Whips the target, dealing Nature damage.",
[65096]="~~Knocks back all enemies within 10 yards every 2 sec.",
[65146]="~~Changes threat every 2 sec.",
[65192]="~~Sprays Flame Suppressant into the air, dousing all flames within 10 yards. In addition, any enemies affected will have their cast speed slowed by 50% for 8 sec.",
[65206]="~~",
[65280]="~~Singes the enemy, inflicting 3,000 Fire damage and increasing damage taken from magical spells and effects by 2% for 25 sec. Stacks up to 30 times.",
[65347]="~~Summons Proximity Mine.",
[65488]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 1,575-1,925.",
[65490]="IM~1.5 sec cast~Causes 12,375-15,125 Shadow damage over 15 sec to your target.",
[65492]="I~1.5 sec cast~Blasts the target for 5,198-5,802 Shadow damage.",
[65541]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 15 sec. Damage: 4,219-4,781.",
[65542]="M~~Silences the target, preventing them from casting spells for 5 sec.",
[65543]="M~~Lets out a psychic scream, causing nearby enemies to flee for 8 sec.",
[65544]="~~You disperse into pure Shadow energy, reducing all damage taken by 90%. You are unable to attack or cast spells, but you regenerate 6% mana every 1 sec for 6 sec. Dispersion can be cast while stunned, feared or silenced and clears all snare and movement impairing effects when cast, and makes you immune to them while dispersed.",
[65545]="M~~You terrify the target, causing them to tremble in horror for 3 sec and drop their main hand and ranged weapons for 10 sec.",
[65546]="~~Dispels magic on the target, removing 2 harmful spells from a friend or 2 beneficial spells from an enemy.",
[65547]="~~Removes all movement impairing effects and all effects which cause loss of control of your character.",
[65737]="~~The heart of the XT-002 Deconstructor has been severed, removing the combat limitations of the XT-002 Deconstructor. Damage increased by 15%. Health increased by 50%.",
[65766]="~~Pulsing a Surge of Light Inflicting 1,500 damage every 2 sec to Dark enemies.",
[65768]="~~Pulsing a Surge of Darkness Inflicting 1,500 damage every 2 sec to Light enemies.",
[65774]="~~When it is triggered: 1,000 Nature damage every 3 sec to the target for 1 min.",
[65790]="~~Counters the enemy's spellcast, preventing any spell from that school of magic from being cast for 8 sec. Generates a high amount of threat.",
[65791]="I~2.5 sec cast~Blasts the target with energy, dealing 6,013-6,987 Arcane damage. Each time you cast Arcane Blast, the damage of all Arcane spells is increased by 15% and mana cost of Arcane Blast is increased by 175%. Effect stacks up to 4 times and lasts 6 sec or until any Arcane damage spell except Arcane Blast is cast.",
[65792]="M~~Blasts enemies near the caster for 365-415 Frost damage and freezes them in place for up to 8 sec. Damage caused may interrupt the effect.",
[65799]="~~Launches several missiles at the enemy target, causing 4,750-5,250 Arcane damage.",
[65800]="~~Causes an explosion of arcane magic around the caster, causing 5,280-5,720 Arcane damage to all targets within 10 yards.",
[65801]="IM~1.5 sec cast~Transforms the enemy into a sheep, forcing it to wander around for up to 10 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on Beasts, Humanoids and Critters.",
[65802]="M~~You become encased in a block of ice, protecting you from all physical attacks and spells for 5 sec, but during that time you cannot attack, move or cast spells. Also causes Hypothermia, preventing you from recasting Ice Block for 30 sec.",
[65807]="IM~2.5 sec cast~Launches a bolt of frost at the enemy, causing 7,863-9,137 Frost damage and slowing movement speed by 40% for 9 sec.",
[65809]="IM~1.5 sec cast~Strikes fear in the enemy, causing it to run in fear for up to 10 sec. Damage caused may interrupt the effect. Only 1 target can be feared at a time.",
[65810]="M~~Corrupts the target, causing 18,000 Shadow damage over 18 sec.",
[65812]="IM~1.5 sec cast~Shadow energy slowly destroys the target, causing 11,565-13,435 damage over 15 sec. In addition, if the Unstable Affliction is dispelled it will cause 9,250-10,750 Shadow damage to the dispeller and silence them for 5 sec.",
[65814]="C~~Curses the target with agony, causing 24,000 Shadow damage over 24 sec. This damage is dealt slowly at first, and builds up as the Curse reaches its full duration. Only one Curse per Warlock can be active on any one target.",
[65815]="C~~Reduces the target's movement speed by 50% for 12 sec. Only one Curse per Warlock can be active on any one target.",
[65816]="I~channeled~Ignites the area surrounding the caster, causing 1,500 Fire damage to himself/herself and 2,500 Fire damage to all nearby enemies every 1 sec. Lasts 15 sec.",
[65819]="I~1.5 sec cast~Inflict searing pain on the enemy target, causing 3,660-4,340 Fire damage.",
[65821]="I~2.5 sec cast~Sends a shadowy bolt at the enemy, causing 7,560-8,440 Shadow damage.",
[65854]="I~2.5 sec cast~Causes 6,882-8,118 Arcane damage to the target.",
[65855]="M~~The enemy target is swarmed by insects, decreasing their chance to hit with melee and ranged attacks by 3% and causing 13,878-16,122 Nature damage over 12 sec.",
[65856]="M~~Burns the enemy for 2,300-2,700 Arcane damage and then an additional 4,000 Arcane damage over 12 sec.",
[65857]="IM~1.5 sec cast~Roots the target in place and causes 1,419-1,581 Nature damage over 10 sec. Damage caused may interrupt the effect.",
[65858]="~~A Shield of Lights that protects the sister from harm absorbing 175,000 damage and prevents spell interruption for 16 sec.",
[65860]="M~~The druid's skin becomes as tough as bark. All damage taken is reduced by 40%. This spell is usable while stunned, frozen, incapacitated, feared or asleep. Usable in all forms. Lasts 12 sec.",
[65861]="~~Summons 3 treants to attack enemy targets for 30 sec.",
[65862]="I~1.5 sec cast~Causes 5,170-5,830 Nature damage to the target.",
[65863]="M~~Decrease the armor of the target by 15% for 40 sec. While affected, the target cannot stealth or turn invisible.",
[65866]="~~You fire an explosive charge into the enemy target, dealing 1,813-2,187 Fire damage. The charge will blast the target every second for an additional 2 sec.",
[65867]="~1.5 sec cast~A steady shot that causes weapon damage to a target.",
[65868]="~1.7 sec cast~Shoots at an enemy, inflicting Physical damage. Damage: 5,525-7,475.",
[65870]="~~",
[65871]="~~When activated, increases parry chance by 100% and grants a 100% chance to deflect spells cast by targets in front of you. Lasts 5 sec.",
[65874]="~~A Shield of Darkness that protects the sister from harm absorbing 175,000 damage and prevents spell interruption for 16 sec.",
[65876]="I~15 sec cast~The Twin's Pact heals for 20% of their total HP.",
[65877]="P~~A stinging shot that puts the target to sleep for 8 sec. Any damage will cancel the effect. When the target wakes up, the Sting causes 2,460 Nature damage over 6 sec. Only one Sting per Hunter can be active on the target at a time.",
[65880]="~~Place a frost trap that creates an ice slick around itself for 30 sec when the first enemy approaches it. All enemies within 10 yards will be slowed by 50% while in the area of effect. Trap will exist for 30 sec. Only one trap can be active at a time.",
[65883]="~~An aimed shot that increases ranged damage by 1,750 and reduces healing done to that target by 50%. Lasts 10 sec.",
[65916]="~~The shared power of the Twins increases Physical damage dealt by 20% and allows the Twin to Dual Wield for 15 sec.",
[65919]="~~Fires spikes up through the floor above Anub'arak, inflicting 14,138-15,862 Physical damage to anyone in their path. This attack ignores armor, but cannot penetrate Permafrost.",
[65920]="~~Fires a spike through the floor, impaling all targets within 4 yards, dealing 2,828-3,172 damage and knocking them up in the air. This attack ignores armor.",
[65924]="~~Instantly overpower the enemy, causing weapon damage plus 35. Only useable after the target dodges. The Overpower cannot be blocked, dodged or parried.",
[65926]="~~A vicious strike that deals weapon damage plus 380 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[65927]="~~Charge an enemy and stun it for 1.5 sec.",
[65930]="~~The warrior shouts, causing enemies within 8 yards to cower in fear for 8 sec.",
[65932]="~~Instantly counterattack any enemy that strikes you in melee for 12 sec. Melee attacks made from behind cannot be counterattacked. A maximum of 20 attacks will cause retaliation.",
[65935]="~~Disarm the enemy's main hand and ranged weapons for 10 sec.",
[65936]="~~Sunders the target's armor, reducing it by 4% per Sunder Armor and causes a high amount of threat. Threat increased by attack power. Can be applied up to 5 times. Lasts 30 sec.",
[65940]="~1.5 sec cast~Throws your weapon at the enemy causing weapon damage, reducing the armor on the target by 20% for 10 sec or removing any invulnerabilities.",
[65947]="~~Instantly Whirlwind all nearby targets and for the next 8 sec you will perform a whirlwind attack every 1 sec. While under the effects of Bladestorm, you can move but cannot perform any other abilities but you do not feel pity or remorse or fear and you cannot be stopped unless killed.",
[65950]="~~The Val'kyr's Light touch has affected you, inflicting 2,925-3,075 Light damage to players under the effect of Dark Essence every 2 sec. The Touch of Light will not harm targets with the same attributes as it.",
[65954]="~~An instant strike that deals 110% weapon damage and causes the target to hemorrhage, increasing any Physical damage dealt to the target by up to 75. Lasts 10 charges or 15 sec. Awards 1 combo point.",
[65955]="~~Instantly throw both weapons at all targets within 10 yards, causing 90% weapon damage.",
[65956]="~~Increases your attack speed by 20%. In addition, attacks strike an additional nearby opponent. Lasts 15 sec.",
[65957]="~~Finishing move that causes 4,375-5,625 Physical damage.",
[65960]="~~Blinds the target, causing it to wander disoriented for up to 10 sec. Any damage caused will remove the effect.",
[65961]="~~Instantly removes all existing harmful spell effects and increases your chance to resist all spells by 90% for 5 sec. Does not remove effects that prevent you from using Cloak of Shadows.",
[65970]="~~Instantly attack with both weapons. In addition, the next 4 sources of Nature damage dealt to the target are increased by 20%. Lasts 12 sec.",
[65973]="~~Instantly shocks the target with concussive force, causing 2,142-2,258 Nature damage. It also interrupts spellcasting and prevents any spell in that school from being cast for 2 sec.",
[65974]="~~You charge your off-hand weapon with lava, instantly dealing 100% off-hand Weapon damage. Damage is increased by 25% if your off-hand weapon is enchanted with Flametongue.",
[65980]="M~~Increases melee, ranged, and spell casting speed by 30% for all party members. Lasts 40 sec.",
[65983]="M~~Increases melee, ranged, and spell casting speed by 30% for all party and raid members. Lasts 40 sec.",
[65989]="~~Summons a Grounding Totem with 5 health at the feet of the caster that will redirect one harmful spell cast on a nearby party member to itself, destroying the totem. Will not redirect area of effect spells. Lasts 45 sec.",
[65990]="~~Summons a Windfury Totem with 5 health at the feet of the caster. The totem provides 16% melee haste to all party and raid members within 30 yards. Lasts 5 min.",
[65992]="~~Summons a Tremor Totem with 5 health at the feet of the caster that shakes the ground around it, removing Fear, Charm and Sleep effects from party members within 30 yards. Lasts 5 min.",
[66001]="~~The Val'kyr's Dark touch has affected you, inflicting 2,925-3,075 Dark damage to players under the effect of Light Essence every 2 sec. The Touch of Darkness will not harm targets with the same attributes as it.",
[66003]="~~An instant strike that causes 110% weapon damage.",
[66005]="~~Judges the enemy for 3,325-3,675 Holy damage.",
[66006]="~~110% weapon damage to up to 5 enemies within 8 yards.",
[66007]="M~~Stuns the target for 6 sec.",
[66008]="M~~Puts the enemy target in a state of meditation, incapacitating them for up to 10 sec. Any damage caused will awaken the target. Usable against Demons, Dragonkin, Giants, Humanoids and Undead.",
[66009]="M~~A targeted ally member is protected from all physical attacks for 10 sec.",
[66010]="M~~Protects the paladin from all damage and spells for 12 sec, but reduces all damage you deal by 50%. Once protected, the target cannot be protected by Divine Shield, Divine Protection or Hand of Protection again for 2 min. Cannot be used within 30 sec. of using Avenging Wrath.",
[66011]="M~~Increases all damage and healing caused by 20% for 20 sec. Cannot be used within 30 sec of being the target of Divine Shield, Divine Protection, or Hand of Protection.",
[66012]="~~Inflicts 25% Froststrike damage to an enemy and freezes it in a block of ice for 3 sec.",
[66013]="~~Penetrating cold sinks into several enemy targets, inflicting 3,500 Frost damage every 3 sec. Lasts 18 sec.",
[66017]="~~Harness the unholy energy that surrounds and binds all matter, drawing the target toward the death knight and forcing the enemy to attack the death knight for 3 sec.",
[66018]="M~~Strangulates an enemy, silencing them for 5 sec, and deals 180 Shadow damage at the end of the effect.",
[66019]="~~4,625-5,375 Shadow damage to the target.",
[66020]="~~Slows the target by 95% for 10 sec.",
[66021]="M~~Chills the target for 3,355 to 3,645 Frost damage and infects them with Frost Fever, a disease that deals periodic damage and reduces melee and ranged attack speed by 14% for 15 sec.",
[66023]="~~The Death Knight freezes his/her blood to become immune to Stun effects and reduce all damage taken by 45% for 12 sec.",
[66042]="I~2.5 sec cast~Inflicts Fire damage to an enemy. Damage: 3,299-3,701.",
[66043]="IM~1.5 sec cast~Transforms an enemy into a sheep, forcing it to wander around for up to 2 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[66044]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 4 sec. Damage: 2,775-3,225.",
[66045]="M~~Increases the attack and casting speed of caster by 100%.",
[66046]="~8 sec cast~Fjola Lightbane begins to cast a powerful vortex of Light. Channels for 5 seconds inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[66047]="~~250 more damage. 60% weapon damage to the target.",
[66053]="M~~Heals a friendly target for 9,600-10,400 and another 20,815-24,185 over 15 sec.",
[66054]="IC~1.5 sec cast~Transforms the enemy into a frog. While hexed, the target cannot attack or cast spells. Damage caused may interrupt the effect. Lasts 8 sec. Only one target can be hexed at a time. Only works on Humanoids and Beasts.",
[66055]="I~1.5 sec cast~Heals a friendly target for 18,670-21,330.",
[66056]="~~Cleanse the spirit of a friendly target, removing 1 poison effect, 1 disease effect, and 1 curse effect.",
[66058]="~8 sec cast~Eydis Darkbane begins to cast a powerful vortex of Dark. Channels for 5 sec inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[66063]="M~~Protects the target with an earthen shield, causing attacks to heal the shielded target. This effect can only occur once every few seconds. 6 charges. Lasts 2 min.",
[66065]="M~~Heals the target for 92,500-107,500 over 15 sec.",
[66066]="I~1.5 sec cast~Heals a friendly target for 27,750-32,250.",
[66067]="IM~2 sec cast~Heals a friendly target for 18,900-21,100 and another 32,375-37,625 over 21 sec.",
[66068]="M~~Thorns sprout from the friendly target causing 463-537 Nature damage to attackers when hit. Lasts 10 min.",
[66071]="M~~While active, any time an enemy strikes the caster they have a 100% chance to become afflicted by Entangling Roots. 1 charge. Lasts 45 sec.",
[66073]="~~Procs a dummy buff on swing attempt.",
[66075]="~~The Twin Spike inflicts 100% weapon damage and increases damage taken by 20% for 15 sec or for 5 charges.",
[66081]="~~Fires a volley of missiles at an enemy and its nearby allies, striking up to 3 targets for normal damage plus 100.",
[66083]="~channeled~Calls forth lightning which strikes the caster's arrows, enchanting them. Basic ranged attacks deal an additional 2,828-3,172 Nature damage.",
[66086]="I~channeled~Regenerates all nearby group members for 37,000-43,000 every 2 seconds for 10 sec. Channeled.",
[66092]="E~~The Scarab recovers its health and becomes immune to stun and movement impairing effects. Also increases movement speed by 100%.",
[66093]="M~~Heals 1,885-2,115 every second and 9,250-10,750 when effect finishes or is dispelled.",
[66099]="M~~Draws on the soul of the party member to shield them, absorbing 9,713-11,287 damage. Lasts 30 sec. While the shield holds, spellcasting will not be interrupted by damage. Once shielded, the target cannot be shielded again for 15 sec.",
[66100]="I~2 sec cast~Destroy 2,246-2,374 mana from a target. For each mana destroyed in this way, the target takes 3 Shadow damage.",
[66104]="I~1.5 sec cast~Heals a friendly target for 18,500-21,500.",
[66112]="I~2 sec cast~Heals a friendly target for 28,380-31,620.",
[66113]="I~1.3 sec cast~Heals a friendly target for 18,850-21,150.",
[66114]="~~Blasts the target with Holy energy, causing 1,296-1,402 Holy damage to an enemy, or 2,401-2,599 healing to an ally.",
[66115]="M~~Places a Hand on the friendly target, granting immunity to movement impairing effects for 10 sec. Players may only have one Hand on them per Paladin at any one time.",
[66116]="~~Cleanses a friendly target, removing 1 poison effect, 1 disease effect, and 1 magic effect.",
[66118]="~1.5 sec cast~Releases a swarm of insects that attack the caster's enemies, leeching 10% of each target's current health every 1 sec. A minimum of 250 health will be leeched.",
[66128]="~~Increases attack and casting speeds by 100% for each Nerubian Burrower within 12 yds.",
[66132]="~~Shares damage with her sister!",
[66169]="~~Summons Anub'arak.",
[66177]="M~~Heals the target for 46,250-53,750 over 15 sec.",
[66178]="~~Attempts to step through the shadows and reappear behind your enemy.",
[66193]="~~Freezes the ground in a small area, preventing most creatures from burrowing through it and reducing movement speed over the area by 30%.",
[66197]="~~Burns the target, causing a Legion Flame to appear at the targets location every 1 sec for 6 sec.",
[66207]="~~Maims the enemy, reducing the target's movement speed by 50% for 10 sec.",
[66228]="M~~The Power of the Nether increases magic damage dealt by 20% for 30 sec.",
[66237]="~~Burns the flesh off your bones! Absorbs the next 30,000 healing received and decreases damage dealt by 50% for 15 sec. If Incinerate Flesh is not removed before it expires it will cause a Burning Inferno.",
[66258]="~~Lord Jaraxxus summons an Infernal Volcano which causes Infernals to spawn.",
[66269]="~~Lord Jaraxxus summons a Nether Portal.",
[66283]="~~Leaps towards an enemy, grabbing them and inflicting significant Physical damage.",
[66313]="~1 sec cast~Inflicts 4,813-6,187 Fire damage to all enemies within 8 yards of the target.",
[66326]="~~",
[66327]="~~Procs a dummy buff on swing attempt.",
[66330]="~0.5 sec cast~Deals a staggering stomp that inflicts 7,800-8,200 Physical damage to all enemies within 15 yards and interrupts spellcasting for 8 seconds.",
[66331]="~~Inflicts 100% of weapon damage to an enemy and causes it to bleed for 1,400-1,800 damage per application every 2 sec. for 30 sec.",
[66332]="~~",
[66336]="~1.5 sec cast~Next spell cast interupts that school for 8 sec and causes 8,288-8,712 Shadow damage.",
[66339]="~~Summons Swarm Scarab every 4 sec.",
[66342]="~~",
[66351]="~~Deals 9,000 Fire damage to all enemies within 3 yards.",
[66378]="~~A whirling attack that deals 50% weapon damage and pierces through armor.",
[66379]="~~",
[66407]="~~Stuns an enemy for 2 sec.",
[66408]="~~Strikes an enemy for 75% of normal melee damage, interrupting spellcasting for 5 sec.",
[66494]="~~The Felflame Infernal charges a target and inflicts 4,388-4,612 Fire damage and triggering a Fel Inferno in the area.",
[66515]="~~Wraps the caster in a shield, absorbing damage and reflecting 25% of any absorbed damage back onto the attacker.",
[66528]="M~~Strikes an enemy with Legion Lightning that arcs to another nearby enemy. The spell affects up to 3 targets.",
[66532]="M~2.5 sec cast~Inflicts 15,113-15,887 Fire damage and an additional 5,850-6,150 Fire damage every 1 sec for 5 sec.",
[66536]="~1.2 sec cast~Smites an enemy, inflicting 4,500-5,500 Holy damage.",
[66537]="M~2.5 sec cast~Heals a friendly target for 17,500 every 3 sec.",
[66538]="M~3 sec cast~Consumes an enemy in flames, burning it and inflicting additional Fire damage every 2 sec. over 8 sec. Damage: 2,203-2,797.",
[66546]="~~Causes an explosion of divine light, inflicting 7,000-9,000 Holy damage to nearby enemies and knocking them back.",
[66552]="~3 sec cast~Strikes fear in nearby enemies, inflicting periodic Shadow damage and causing them to flee in terror for 3 sec. Damage: 1,000.",
[66613]="M~~Stuns the target for 6 sec.",
[66619]="M~1 sec cast~Shadows of the past writhe around the target, inflicting Shadow damage and reducing attack and casting speeds by 90% for 4 sec.",
[66620]="B~~Inflicts 1,500 Physical damage to an enemy every 1 sec. for 12 sec.",
[66636]="~~Growing rage increases damage dealt by 15%.",
[66665]="~1.5 sec cast~The Burning Breath inflicts 3,900-4,100 Fire damage to all targets every 1 sec for 3 sec.",
[66680]="~channeled~Forces the target to confess their darkest memories.",
[66681]="~~",
[66683]="~1 sec cast~Leaps into the air and crashes down with massive force, dealing 7,400-8,600 Physical damage to all enemies, stunning them, and knocking them back.",
[66688]="~~",
[66704]="~~Summons a memory from the past.",
[66725]="~1.5 sec cast~Attacks inflict damage split evenly to nearby target within 10 yards of the primary target.",
[66734]="~~Tramples enemies within 12 yards, dealing 50,000 Physical damage.",
[66758]="~~Stunned by a massive impact, unable to act and taking 100% more damage for 15 sec.",
[66759]="E~~Increases Physical damage and attack speed by 50%.",
[66770]="~~Delivers a ferocious headbutt to an enemy, inflicting 41,625-48,375 Physical damage and stunning for 2.5 sec.",
[66794]="~1.5 sec cast~Whirls around, dealing 6,938-8,062 Physical damage to enemies within 15 yards and knocking them back.",
[66796]="~1.1 sec cast~Deals 5,088-5,912 Fire damage to an enemy.",
[66818]="~1 sec cast~2,775-3,225 Nature damage to everyone in front of it.",
[66821]="~1 sec cast~Deals 2,775-3,225 Fire damage per 0.2 sec. to all enemies in a cone in front of the caster, for 2.5 sec.",
[66824]="~~Inflicts 7,863-9,137 Nature damage on an enemy and injects them with a paralytic toxin.",
[66863]="~~Stuns an enemy, rendering them vulnerable to Hammer of the Righteous and unable to move or attack for 6 sec.",
[66865]="~~Eadric's melee attacks have a chance to cause his next melee swing to be a critical strike.",
[66867]="~2.5 sec cast~Hurls a hammer that strikes an enemy for 14,000 Holy damage. If the target is not affected by Hammer of Justice, this Hammer may be caught and thrown back at the caster.",
[66879]="~~Inflicts 7,863-9,137 Fire damage to an enemy and coats them with burning bile.",
[66880]="~1.1 sec cast~Deals 5,088-5,912 Nature damage to an enemy.",
[66895]="~~Itself: deals 5% more damage every 20 sec.",
[66901]="~1.1 sec cast~Sprays acid at an enemy and nearby targets, dealing 6,938-8,062 Nature damage and applying a debilitating paralytic toxin.",
[66902]="~1.1 sec cast~Sprays fluid at an enemy and nearby targets, dealing 6,938-8,062 Fire damage and coating them with burning bile.",
[66935]="~3 sec cast~Eadric becomes suffused with light, causing all nearby enemies who look upon him to suffer 4,750-5,250 Holy damage and wander blindly for 2 sec.",
[66963]="M~2 sec cast~Inflicts 24,375-25,625 Fire damage and an additional 9,263-9,737 Fire damage every 1 sec for 5 sec.",
[66964]="M~2.5 sec cast~Inflicts 18,038-18,962 Fire damage and an additional 7,800-8,200 Fire damage every 1 sec for 5 sec.",
[66965]="M~2 sec cast~Inflicts 34,125-35,875 Fire damage and an additional 10,725-11,275 Fire damage every 1 sec for 5 sec.",
[67029]="M~~Strikes an enemy with Legion Lightning that arcs to another nearby enemy. The spell affects up to 5 targets.",
[67030]="M~~Strikes an enemy with Legion Lightning that arcs to another nearby enemy. The spell affects up to 3 targets.",
[67031]="M~~Strikes an enemy with Legion Lightning that arcs to another nearby. The spell affects up to 5 targets.",
[67049]="~~Burns the flesh off your bones! Absorbs the next 60,000 healing received and decreases damage dealt by 50% for 15 sec. If Incinerate Flesh is not removed before it expires it will cause a Burning Inferno.",
[67050]="~~Burns the flesh off your bones! Absorbs the next 40,000 healing received and decreases damage dealt by 50% for 12 sec. If Incinerate Flesh is not removed before it expires it will cause a Burning Inferno.",
[67051]="~~Burns the flesh off your bones! Absorbs the next 85,000 healing received and decreases damage dealt by 50% for 12 sec. If Incinerate Flesh is not removed before it expires it will cause a Burning Inferno.",
[67076]="~1.5 sec cast~Next spell cast interupts that school for 8 sec and causes 8,288-8,712 Shadow damage.",
[67077]="~1.5 sec cast~Next spell cast interupts that school for 8 sec and causes 8,288-8,712 Shadow damage.",
[67078]="~1.5 sec cast~Next spell cast interupts that school for 8 sec and causes 8,288-8,712 Shadow damage.",
[67097]="~~A whirling attack that deals 75% weapon damage and pierces through armor.",
[67098]="~~A whirling attack that deals 50% weapon damage and pierces through armor.",
[67099]="~~A whirling attack that deals 75% weapon damage and pierces through armor.",
[67106]="M~~The Power of the Nether increases magic damage dealt by 20% for 30 sec.",
[67107]="M~~The Power of the Nether increases magic damage dealt by 20% for 30 sec.",
[67108]="M~~The Power of the Nether increases magic damage dealt by 20% for 30 sec.",
[67114]="~~The cold water causes molten Iron Constructs to rapidly solidify, rendering them unable to act. In addition, if they are dealt more than 3000 damage during this state, they will shatter, dealing 18,850-21,150 damage to all enemies in a 10 yard radius.",
[67182]="~8 sec cast~Eydis Darkbane begins to cast a powerful vortex of Dark. Channels for 5 sec inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67183]="~6 sec cast~Eydis Darkbane begins to cast a powerful vortex of Dark. Channels for 5 sec inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67184]="~6 sec cast~Eydis Darkbane begins to cast a powerful vortex of Dark. Channels for 5 sec inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67194]="~~Creates a Fountain of Light that heals nearby friendly units for 45 sec or until it is destroyed.",
[67206]="~8 sec cast~Fjola Lightbane begins to cast a powerful vortex of Light. Channels for 5 seconds inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67207]="~6 sec cast~Fjola Lightbane begins to cast a powerful vortex of Light. Channels for 5 seconds inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67208]="~6 sec cast~Fjola Lightbane begins to cast a powerful vortex of Light. Channels for 5 seconds inflicting 5,850-6,150 damage every 1 sec for 5 sec.",
[67229]="IM~1.5 sec cast~Take control of a target humanoid's mind for 8 sec.",
[67233]="E~~Increases the caster's attack speed by 100%, but decreases the damage dealt by each hit by 30%. Lasts 8 sec.",
[67235]="~~Pummels an enemy for 30 damage and interrupts the spell being cast for 4 sec.",
[67237]="~~Inflicts 120% weapon damage and leaves the target unbalanced, reducing their defense skill by 100 for 6 sec.",
[67247]="~1.5 sec cast~Engulfs an ally in a blaze of light, healing them for 3,770-4,230 and inflicting 3,770-4,230 Holy damage to all enemies within 8 yds. of the target.",
[67248]="~~The shared power of the Twins increases Physical damage dealt by 20% and allows the Twin to Dual Wield for 15 sec.",
[67249]="~~The shared power of the Twins increases Physical damage dealt by 20% and allows the Twin to Dual Wield for 15 sec.",
[67250]="~~The shared power of the Twins increases Physical damage dealt by 20% and allows the Twin to Dual Wield for 15 sec.",
[67251]="M~~Protects the caster from all attacks and spells for 9 sec.",
[67255]="I~channeled~Meditate, slowing the movement and attack speed of enemies within 15 yds. Lasts 8 sec.",
[67256]="~~A Shield of Darkness that protects the sister from harm absorbing 700,000 damage and prevents spell interruption for 16 sec.",
[67257]="~~A Shield of Darkness that protects the sister from harm absorbing 300,000 damage and prevents spell interruption for 16 sec.",
[67258]="~~A Shield of Darkness that protects the sister from harm absorbing 1,200,000 damage and prevents spell interruption for 16 sec.",
[67259]="~~A Shield of Lights that protects the sister from harm absorbing 700,000 damage and prevents spell interruption for 16 sec.",
[67260]="~~A Shield of Lights that protects the sister from harm absorbing 300,000 damage and prevents spell interruption for 16 sec.",
[67261]="~~A Shield of Lights that protects the sister from harm absorbing 1,200,000 damage and prevents spell interruption for 16 sec.",
[67262]="~~Pulsing a Surge of Darkness Inflicting 2,500 damage every 2 sec to Light enemies.",
[67263]="~~Pulsing a Surge of Darkness Inflicting 2,500 damage every 2 sec to Light enemies.",
[67264]="~~Pulsing a Surge of Darkness Inflicting 4,500 damage every 2 sec to Light enemies.",
[67270]="~~Pulsing a Surge of Light Inflicting 2,500 damage every 2 sec to Dark enemies.",
[67271]="~~Pulsing a Surge of Light Inflicting 2,500 damage every 2 sec to Dark enemies.",
[67272]="~~Pulsing a Surge of Light Inflicting 4,500 damage every 2 sec to Dark enemies.",
[67281]="~~The Val'kyr's Dark touch has affected you, inflicting 3,413-3,587 Dark damage to players under the effect of Light Essence every 2 sec. The Touch of Darkness will not harm targets with the same attributes as it.",
[67282]="~~The Val'kyr's Dark touch has affected you, inflicting 2,925-3,075 Dark damage to players under the effect of Light Essence every 2 sec. The Touch of Darkness will not harm targets with the same attributes as it.",
[67283]="~~The Val'kyr's Dark touch has affected you, inflicting 5,850-6,150 Dark damage to players under the effect of Light Essence every 2 sec. The Touch of Darkness will not harm targets with the same attributes as it.",
[67290]="~1.5 sec cast~Engulfs an ally in a blaze of light, healing them for 5,655-6,345 and inflicting 3,770-4,230 Holy damage to all enemies within 8 yds. of the target.",
[67296]="~~The Val'kyr's Light touch has affected you, inflicting 3,413-3,587 Light damage to players under the effect of Dark Essence every 2 sec. The Touch of Light will not harm targets with the same attributes as it.",
[67297]="~~The Val'kyr's Light touch has affected you, inflicting 2,925-3,075 Light damage to players under the effect of Dark Essence every 2 sec. The Touch of Light will not harm targets with the same attributes as it.",
[67298]="~~The Val'kyr's Light touch has affected you, inflicting 5,850-6,150 Light damage to players under the effect of Dark Essence every 2 sec. The Touch of Light will not harm targets with the same attributes as it.",
[67306]="I~15 sec cast~The Twin's Pact heals for 20% of their total HP.",
[67307]="I~15 sec cast~The Twin's Pact heals for 50% of their total HP.",
[67308]="I~15 sec cast~The Twin's Pact heals for 50% of their total HP.",
[67312]="~~The Twin Spike inflicts 100% weapon damage and increases damage taken by 20% for 15 sec or for 5 charges.",
[67313]="~~The Twin Spike inflicts 125% weapon damage and increases damage taken by 20% for 15 sec or for 5 charges.",
[67314]="~~The Twin Spike inflicts 125% weapon damage and increases damage taken by 20% for 15 sec or for 5 charges.",
[67328]="~1.5 sec cast~The Burning Breath inflicts 3,900-4,100 Fire damage to all targets every 1 sec for 3 sec.",
[67345]="~~Whirls around, dealing 6,938-8,062 Physical damage to all nearby enemies and knocking them back.",
[67372]="~~Use your hook and chain to grab the targeted crate.",
[67393]="~~Eject your passenger from the motorcycle.",
[67477]="~~Inflicts 100% of weapon damage to an enemy and causes it to bleed for 2,188-2,812 damage per application every 2 sec. for 40 sec.",
[67478]="~~Inflicts 150% of weapon damage to an enemy and causes it to bleed for 2,625-3,375 damage per application every 2 sec. for 30 sec.",
[67479]="~~Inflicts 150% of weapon damage to an enemy and causes it to bleed for 3,938-5,062 damage per application every 2 sec. for 45 sec.",
[67518]="~~Purges 1 harmful magic effects from a friend or 1 beneficial magic effects from an enemy. If an effect is devoured, the Felhunter will be healed for 1,150.",
[67519]="~~Silences the enemy for 3 sec. If used on a casting target, it will counter the enemy's spellcast, preventing any spell from that school of magic from being cast for 6 sec.",
[67528]="I~3 sec cast~Calls upon Nature magic to heal an ally.",
[67529]="I~1.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, inflicting greater Nature damage to each successive target. Damage: 4,713-5,287.",
[67530]="M~~Protects the target with an earthen shield, causing melee attacks to heal the shielded target. This effect can only occur once every few seconds. 10 charges. Lasts 2 min.",
[67534]="C~1.5 sec cast~Places a hex on the target, causing all direct heals received to heal all nearby enemies.",
[67540]="~~Charge an enemy, causing 1% weapon damage.",
[67574]="~~Anub'arak is pursuing you.",
[67606]="~1.1 sec cast~Deals 6,475-7,525 Nature damage to an enemy.",
[67607]="~1.1 sec cast~Deals 6,938-8,062 Nature damage to an enemy.",
[67608]="~1.1 sec cast~Deals 10,175-11,825 Nature damage to an enemy.",
[67612]="~~Inflicts 11,100-12,900 Nature damage on an enemy and injects them with a paralytic toxin.",
[67613]="~~Inflicts 12,950-15,050 Nature damage on an enemy and injects them with a paralytic toxin.",
[67614]="~~Inflicts 18,500-21,500 Nature damage on an enemy and injects them with a paralytic toxin.",
[67615]="~1.1 sec cast~Sprays acid at an enemy and nearby targets, dealing 6,938-8,062 Nature damage and applying a debilitating paralytic toxin.",
[67616]="~1.1 sec cast~Sprays acid at an enemy and nearby targets, dealing 8,325-9,675 Nature damage and applying a debilitating paralytic toxin.",
[67617]="~1.1 sec cast~Sprays acid at an enemy and nearby targets, dealing 12,950-15,050 Nature damage and applying a debilitating paralytic toxin.",
[67624]="~~Inflicts 12,950-15,050 Fire damage to an enemy and coats them with burning bile.",
[67625]="~~Inflicts 11,100-12,900 Fire damage to an enemy and coats them with burning bile.",
[67626]="~~Inflicts 18,500-21,500 Fire damage to an enemy and coats them with burning bile.",
[67627]="~1.1 sec cast~Sprays fluid at an enemy and nearby targets, dealing 6,938-8,062 Fire damage and coating them with burning bile.",
[67628]="~1.1 sec cast~Sprays fluid at an enemy and nearby targets, dealing 8,325-9,675 Fire damage and coating them with burning bile.",
[67629]="~1.1 sec cast~Sprays fluid at an enemy and nearby targets, dealing 12,950-15,050 Fire damage and coating them with burning bile.",
[67630]="~1.5 sec cast~Releases a swarm of insects that attack the caster's enemies, leeching 10% of each target's current health every 1 sec. A minimum of 250 health will be leeched.",
[67632]="~1.1 sec cast~Deals 6,475-7,525 Fire damage to an enemy.",
[67633]="~1.1 sec cast~Deals 6,938-8,062 Fire damage to an enemy.",
[67634]="~1.1 sec cast~Deals 10,175-11,825 Fire damage to an enemy.",
[67644]="~1.5 sec cast~Whirls around, dealing 6,938-8,062 Physical damage to enemies within 15 yards and knocking them back.",
[67645]="~1.5 sec cast~Whirls around, dealing 8,325-9,675 Physical damage to enemies within 15 yards and knocking them back.",
[67646]="~1.5 sec cast~Whirls around, dealing 10,175-11,825 Physical damage to enemies within 15 yards and knocking them back.",
[67647]="~0.5 sec cast~Deals a staggering stomp that inflicts 7,800-8,200 Physical damage to all enemies within 15 yards and interrupts spellcasting for 8 seconds.",
[67648]="~0.5 sec cast~Deals a staggering stomp that inflicts 9,263-9,737 Physical damage to all enemies within 15 yards and interrupts spellcasting for 8 seconds.",
[67649]="~0.5 sec cast~Deals a staggering stomp that inflicts 11,700-12,300 Physical damage to all enemies within 15 yards and interrupts spellcasting for 8 seconds.",
[67654]="~~Delivers a ferocious headbutt to an enemy, inflicting 69,375-80,625 Physical damage and stunning for 2.5 sec.",
[67655]="~~Delivers a ferocious headbutt to an enemy, inflicting 55,500-64,500 Physical damage and stunning for 3 sec.",
[67656]="~~Delivers a ferocious headbutt to an enemy, inflicting 83,250-96,750 Physical damage and stunning for 3 sec.",
[67657]="E~~Increases Physical damage and attack speed by 50%.",
[67658]="E~~Increases Physical damage and attack speed by 75%.",
[67659]="E~~Increases Physical damage and attack speed by 100%.",
[67660]="~1 sec cast~Leaps into the air and crashes down with massive force, dealing 9,250-10,750 Physical damage to all enemies, stunning them, and knocking them back.",
[67661]="~1 sec cast~Leaps into the air and crashes down with massive force, dealing 10,175-11,825 Physical damage to all enemies, stunning them, and knocking them back.",
[67662]="~1 sec cast~Leaps into the air and crashes down with massive force, dealing 16,188-18,812 Physical damage to all enemies, stunning them, and knocking them back.",
[67663]="~~Whirls around, dealing 8,325-9,675 Physical damage to all nearby enemies and knocking them back.",
[67664]="~~Whirls around, dealing 9,250-10,750 Physical damage to all nearby enemies and knocking them back.",
[67665]="~~Whirls around, dealing 12,950-15,050 Physical damage to all nearby enemies and knocking them back.",
[67674]="~1.2 sec cast~Smites an enemy, inflicting 5,625-6,875 Holy damage.",
[67675]="M~2.5 sec cast~Heals a friendly target for 22,000 every 3 sec.",
[67676]="M~3 sec cast~Consumes an enemy in flames, burning it and inflicting additional Fire damage every 2 sec. over 8 sec. Damage: 2,643-3,357.",
[67677]="~3 sec cast~Strikes fear in nearby enemies, inflicting periodic Shadow damage and causing them to flee in terror for 4 sec. Damage: 1,250.",
[67678]="M~1 sec cast~Shadows of the past writhe around the target, inflicting Shadow damage and reducing attack and casting speeds by 90% for 5 sec.",
[67679]="B~~Inflicts 1,875 Physical damage to an enemy every 1 sec. for 12 sec.",
[67700]="~~Penetrating cold sinks into several enemy targets, inflicting 3,500 Frost damage every 3 sec. Lasts 18 sec.",
[67701]="~~1,000 Nature damage every 1 sec to enemies who stay in the area for 20 sec.",
[67705]="~~Summons Risen Arelas Brightstar.",
[67706]="~~100% weapon damage to all enemies within 8 yards.",
[67709]="~~Finishing move that causes damage. Damage: 9,425-10,575.",
[67715]="~~Summons Risen Jaeren Sunsworn.",
[67718]="~~Inflicts 2,925-3,075 Frost damage and causes Frost Fever.",
[67720]="~~When it is triggered: the target: takes 25% more damage for 10 sec.",
[67724]="D~~A vicious strike that deals weapon damage and plagues the target with Blood Plague, dealing Shadow damage over time. Damage: 1,755-1,845.",
[67725]="~~600 more damage. 120% weapon damage to the target.",
[67729]="~5 sec cast~Explode, destroying the Ghoul and causing 4,388-4,612 Shadow damage to all enemies within 8 yards.",
[67745]="~2 sec cast~Death's Respite stuns the target for 2 sec, inflicts Shadow damage and knocks the target back. Damage: 8,288-8,712.",
[67749]="~~Leap behind the targeted friend or enemy.",
[67751]="~1 sec cast~The Black Knight forces a Ghoul minion to explode!",
[67755]="~~",
[67756]="~~",
[67757]="~~",
[67761]="~channeled~Summons an entire legion of Ghouls to fight for the Death Knight. The Ghouls will swarm the area, taunting and fighting anything they can. The Black Knight will also occasionally cast Ghoul Explode on one!",
[67767]="D~~A disease dealing Frost damage every 3 sec and reducing the target's melee and ranged attack speed by 14% for 15 sec.",
[67774]="~~Claw the enemy, causing damage and choosing a new target.",
[67778]="~~Causes desecrated ground at a targets location. Targets in the area are slowed by 50% by the grasping arms of the dead while standing on the unholy ground. Lasts 2 sec.",
[67793]="~~Claw the enemy, causing 1,238-1,762 damage.",
[67808]="~~Inflicts 1,950-2,050 Shadowfrost damage to all enemies and increases magic damage taken by 5% for 15 sec.",
[67823]="~~The Black Knight has marked you for death, increasing magic damage taken by 200% for 10 sec.",
[67855]="~~Freezes the ground in a small area, preventing most creatures from burrowing through it and reducing movement speed over the area by 30%.",
[67856]="~~Freezes the ground in a small area, preventing most creatures from burrowing through it and reducing movement speed over the area by 80%.",
[67857]="~~Freezes the ground in a small area, preventing most creatures from burrowing through it and reducing movement speed over the area by 80%.",
[67858]="~~Fires spikes up through the floor above Anub'arak, inflicting 14,138-15,862 Physical damage to anyone in their path. This attack ignores armor, but cannot penetrate Permafrost.",
[67859]="~~Fires spikes up through the floor above Anub'arak, inflicting 17,672-19,828 Physical damage to anyone in their path. This attack ignores armor, but cannot penetrate Permafrost.",
[67860]="~~Fires spikes up through the floor above Anub'arak, inflicting 17,672-19,828 Physical damage to anyone in their path. This attack ignores armor, but cannot penetrate Permafrost.",
[67874]="~channeled~Summons an entire legion of Ghouls to fight for the Death Knight. The Ghouls will swarm the area, taunting and fighting anything they can. The Black Knight will also occasionally cast Ghoul Explode on one!",
[67875]="~~Inflicts 2,925-3,075 Shadowfrost damage to all enemies and increases magic damage taken by 5% for 15 sec.",
[67877]="~~Causes desecrated ground at a targets location. Targets in the area are slowed by 50% by the grasping arms of the dead while standing on the unholy ground. Lasts 2 sec.",
[67879]="~~Claw the enemy, causing damage and choosing a new target.",
[67880]="~~Leap behind the targeted friend or enemy.",
[67881]="~~Inflicts 4,875-5,125 Frost damage and causes Frost Fever.",
[67882]="~~The Black Knight has marked you for death, increasing magic damage taken by 200% for 10 sec.",
[67883]="~~1,200 more damage. 125% weapon damage to the target.",
[67884]="D~~A vicious strike that deals weapon damage and plagues the target with Blood Plague, dealing Shadow damage over time. Damage: 1,755-1,845.",
[67886]="~4 sec cast~Explode, destroying the Ghoul and causing 8,775-9,225 Shadow damage to all enemies within 8 yards.",
[67898]="~~Lord Jaraxxus summons a Nether Portal.",
[67899]="~~Lord Jaraxxus summons a Nether Portal.",
[67900]="~~Lord Jaraxxus summons a Nether Portal.",
[67901]="~~Lord Jaraxxus summons an Infernal Volcano which causes Infernals to spawn.",
[67902]="~~Lord Jaraxxus summons an Infernal Volcano which causes Infernals to spawn.",
[67903]="~~Lord Jaraxxus summons an Infernal Volcano which causes Infernals to spawn.",
[67929]="~~5,550-6,450 Shadow damage to the target.",
[67930]="~~5,550-6,450 Shadow damage to the target.",
[67931]="~~6,475-7,525 Shadow damage to the target.",
[67932]="D~~A disease dealing Frost damage every 3 sec and reducing the target's melee and ranged attack speed by 14% for 15 sec.",
[67933]="D~~A disease dealing Frost damage every 3 sec and reducing the target's melee and ranged attack speed by 14% for 15 sec.",
[67934]="D~~A disease dealing Frost damage every 3 sec and reducing the target's melee and ranged attack speed by 14% for 15 sec.",
[67935]="~~250 more damage. 80% weapon damage to the target.",
[67936]="~~250 more damage. 80% weapon damage to the target.",
[67937]="~~250 more damage. 100% weapon damage to the target.",
[67938]="M~~Chills the target for 3,834 to 4,166 Frost damage and infects them with Frost Fever, a disease that deals periodic damage and reduces melee and ranged attack speed by 14% for 15 sec.",
[67939]="M~~Chills the target for 4,314 to 4,686 Frost damage and infects them with Frost Fever, a disease that deals periodic damage and reduces melee and ranged attack speed by 14% for 15 sec.",
[67940]="M~~Chills the target for 5,272 to 5,728 Frost damage and infects them with Frost Fever, a disease that deals periodic damage and reduces melee and ranged attack speed by 14% for 15 sec.",
[67941]="M~~The enemy target is swarmed by insects, decreasing their chance to hit with melee and ranged attacks by 3% and causing 16,650-19,350 Nature damage over 12 sec.",
[67942]="M~~The enemy target is swarmed by insects, decreasing their chance to hit with melee and ranged attacks by 3% and causing 16,650-19,350 Nature damage over 12 sec.",
[67943]="M~~The enemy target is swarmed by insects, decreasing their chance to hit with melee and ranged attacks by 3% and causing 22,200-25,800 Nature damage over 12 sec.",
[67944]="M~~Burns the enemy for 2,300-2,700 Arcane damage and then an additional 4,000 Arcane damage over 12 sec.",
[67945]="M~~Burns the enemy for 2,760-3,240 Arcane damage and then an additional 6,000 Arcane damage over 12 sec.",
[67946]="M~~Burns the enemy for 4,140-4,860 Arcane damage and then an additional 7,000 Arcane damage over 12 sec.",
[67947]="I~2.5 sec cast~Causes 8,258-9,742 Arcane damage to the target.",
[67948]="I~2.5 sec cast~Causes 8,258-9,742 Arcane damage to the target.",
[67949]="I~2.5 sec cast~Causes 12,387-14,613 Arcane damage to the target.",
[67951]="I~1.5 sec cast~Causes 6,110-6,890 Nature damage to the target.",
[67952]="I~1.5 sec cast~Causes 6,110-6,890 Nature damage to the target.",
[67953]="I~1.5 sec cast~Causes 8,460-9,540 Nature damage to the target.",
[67957]="M~~Heals 7,540-8,460 every second and 37,000-43,000 when effect finishes or is dispelled.",
[67958]="M~~Heals 2,828-3,172 every second and 18,500-21,500 when effect finishes or is dispelled.",
[67959]="M~~Heals 11,310-12,690 every second and 55,500-64,500 when effect finishes or is dispelled.",
[67965]="I~1.5 sec cast~Heals a friendly target for 83,250-96,750.",
[67966]="I~1.5 sec cast~Heals a friendly target for 41,625-48,375.",
[67967]="I~1.5 sec cast~Heals a friendly target for 138,750-161,250.",
[67968]="IM~2 sec cast~Heals a friendly target for 56,700-63,300 and another 129,500-150,500 over 21 sec.",
[67969]="IM~2 sec cast~Heals a friendly target for 28,350-31,650 and another 45,325-52,675 over 21 sec.",
[67970]="IM~2 sec cast~Heals a friendly target for 85,050-94,950 and another 194,250-225,750 over 21 sec.",
[67971]="M~~Heals the target for 277,500-322,500 over 15 sec.",
[67972]="M~~Heals the target for 138,750-161,250 over 15 sec.",
[67973]="M~~Heals the target for 416,250-483,750 over 15 sec.",
[67974]="I~channeled~Regenerates all nearby group members for 115,625-134,375 every 2 seconds for 10 sec. Channeled.",
[67975]="I~channeled~Regenerates all nearby group members for 55,500-64,500 every 2 seconds for 10 sec. Channeled.",
[67976]="I~channeled~Regenerates all nearby group members for 231,250-268,750 every 2 seconds for 10 sec. Channeled.",
[67977]="~~An aimed shot that increases ranged damage by 2,000 and reduces healing done to that target by 50%. Lasts 10 sec.",
[67978]="~~An aimed shot that increases ranged damage by 3,000 and reduces healing done to that target by 50%. Lasts 10 sec.",
[67979]="~~An aimed shot that increases ranged damage by 6,000 and reduces healing done to that target by 50%. Lasts 10 sec.",
[67980]="~~Claw the enemy, causing 2,063-2,937 damage.",
[67981]="~~Claw the enemy, causing 2,063-2,937 damage.",
[67982]="~~Claw the enemy, causing 2,888-4,112 damage.",
[67983]="~~You fire an explosive charge into the enemy target, dealing 2,267-2,733 Fire damage. The charge will blast the target every second for an additional 2 sec.",
[67984]="~~You fire an explosive charge into the enemy target, dealing 3,626-4,374 Fire damage. The charge will blast the target every second for an additional 2 sec.",
[67985]="~~You fire an explosive charge into the enemy target, dealing 4,533-5,467 Fire damage. The charge will blast the target every second for an additional 2 sec.",
[67988]="~1.7 sec cast~Shoots at an enemy, inflicting Physical damage. Damage: 6,800-9,200.",
[67989]="~1.7 sec cast~Shoots at an enemy, inflicting Physical damage. Damage: 6,800-9,200.",
[67990]="~1.7 sec cast~Shoots at an enemy, inflicting Physical damage. Damage: 8,500-11,500.",
[67994]="~~Launches several missiles at the enemy target, causing 6,175-6,825 Arcane damage.",
[67995]="~~Launches several missiles at the enemy target, causing 8,075-8,925 Arcane damage.",
[67996]="~~Launches several missiles at the enemy target, causing 10,450-11,550 Arcane damage.",
[67997]="I~2.5 sec cast~Blasts the target with energy, dealing 7,400-8,600 Arcane damage. Each time you cast Arcane Blast, the damage of all Arcane spells is increased by 15% and mana cost of Arcane Blast is increased by 175%. Effect stacks up to 4 times and lasts 6 sec or until any Arcane damage spell except Arcane Blast is cast.",
[67998]="I~2.5 sec cast~Blasts the target with energy, dealing 9,250-10,750 Arcane damage. Each time you cast Arcane Blast, the damage of all Arcane spells is increased by 15% and mana cost of Arcane Blast is increased by 175%. Effect stacks up to 4 times and lasts 6 sec or until any Arcane damage spell except Arcane Blast is cast.",
[67999]="I~2.5 sec cast~Blasts the target with energy, dealing 12,488-14,512 Arcane damage. Each time you cast Arcane Blast, the damage of all Arcane spells is increased by 15% and mana cost of Arcane Blast is increased by 175%. Effect stacks up to 4 times and lasts 6 sec or until any Arcane damage spell except Arcane Blast is cast.",
[68000]="~~Causes an explosion of arcane magic around the caster, causing 5,280-5,720 Arcane damage to all targets within 10 yards.",
[68001]="~~Causes an explosion of arcane magic around the caster, causing 5,280-5,720 Arcane damage to all targets within 10 yards.",
[68002]="~~Causes an explosion of arcane magic around the caster, causing 5,280-5,720 Arcane damage to all targets within 10 yards.",
[68003]="IM~2.5 sec cast~Launches a bolt of frost at the enemy, causing 8,788-10,212 Frost damage and slowing movement speed by 40% for 9 sec.",
[68004]="IM~2.5 sec cast~Launches a bolt of frost at the enemy, causing 8,788-10,212 Frost damage and slowing movement speed by 40% for 9 sec.",
[68005]="IM~2.5 sec cast~Launches a bolt of frost at the enemy, causing 11,563-13,437 Frost damage and slowing movement speed by 40% for 9 sec.",
[68008]="I~1.3 sec cast~Heals a friendly target for 56,550-63,450.",
[68009]="I~1.3 sec cast~Heals a friendly target for 28,275-31,725.",
[68010]="I~1.3 sec cast~Heals a friendly target for 84,825-95,175.",
[68011]="I~2 sec cast~Heals a friendly target for 85,140-94,860.",
[68012]="I~2 sec cast~Heals a friendly target for 42,570-47,430.",
[68013]="I~2 sec cast~Heals a friendly target for 127,710-142,290.",
[68014]="~~Blasts the target with Holy energy, causing 1,296-1,402 Holy damage to an enemy, or 2,401-2,599 healing to an ally.",
[68015]="~~Blasts the target with Holy energy, causing 1,296-1,402 Holy damage to an enemy, or 2,401-2,599 healing to an ally.",
[68016]="~~Blasts the target with Holy energy, causing 1,296-1,402 Holy damage to an enemy, or 2,401-2,599 healing to an ally.",
[68017]="~~Judges the enemy for 4,275-4,725 Holy damage.",
[68018]="~~Judges the enemy for 6,650-7,350 Holy damage.",
[68019]="~~Judges the enemy for 8,550-9,450 Holy damage.",
[68023]="I~1.5 sec cast~Heals a friendly target for 55,500-64,500.",
[68024]="I~1.5 sec cast~Heals a friendly target for 27,750-32,250.",
[68025]="I~1.5 sec cast~Heals a friendly target for 83,250-96,750.",
[68026]="I~2 sec cast~Destroy 2,430-2,570 mana from a target. For each mana destroyed in this way, the target takes 3 Shadow damage.",
[68027]="I~2 sec cast~Destroy 2,430-2,570 mana from a target. For each mana destroyed in this way, the target takes 3 Shadow damage.",
[68028]="I~2 sec cast~Destroy 4,374-4,626 mana from a target. For each mana destroyed in this way, the target takes 3 Shadow damage.",
[68032]="M~~Draws on the soul of the party member to shield them, absorbing 41,625-48,375 damage. Lasts 30 sec. While the shield holds, spellcasting will not be interrupted by damage. Once shielded, the target cannot be shielded again for 15 sec.",
[68033]="M~~Draws on the soul of the party member to shield them, absorbing 14,338-16,662 damage. Lasts 30 sec. While the shield holds, spellcasting will not be interrupted by damage. Once shielded, the target cannot be shielded again for 15 sec.",
[68034]="M~~Draws on the soul of the party member to shield them, absorbing 67,063-77,937 damage. Lasts 30 sec. While the shield holds, spellcasting will not be interrupted by damage. Once shielded, the target cannot be shielded again for 15 sec.",
[68035]="M~~Heals the target for 231,250-268,750 over 15 sec.",
[68036]="M~~Heals the target for 69,375-80,625 over 15 sec.",
[68037]="M~~Heals the target for 346,875-403,125 over 15 sec.",
[68038]="I~1.5 sec cast~Blasts the target for 5,670-6,330 Shadow damage.",
[68039]="I~1.5 sec cast~Blasts the target for 5,670-6,330 Shadow damage.",
[68040]="I~1.5 sec cast~Blasts the target for 7,088-7,912 Shadow damage.",
[68042]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 2,363-2,887.",
[68043]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 2,363-2,887.",
[68044]="I~channeled~Inflicts Shadow damage to an enemy and reduces its movement speed for 3 sec. Damage: 3,150-3,850.",
[68088]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 15 sec. Damage: 5,625-6,375.",
[68089]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 15 sec. Damage: 5,625-6,375.",
[68090]="M~~Utters a word of darkness, inflicting Shadow damage to an enemy every 3 sec. for 15 sec. Damage: 7,032-7,968.",
[68091]="IM~1.5 sec cast~Causes 12,375-15,125 Shadow damage over 15 sec to your target.",
[68092]="IM~1.5 sec cast~Causes 27,000-33,000 Shadow damage over 15 sec to your target.",
[68093]="IM~1.5 sec cast~Causes 33,750-41,250 Shadow damage over 15 sec to your target.",
[68094]="~~Finishing move that causes 6,125-7,875 Physical damage.",
[68095]="~~Finishing move that causes 7,000-9,000 Physical damage.",
[68096]="~~Finishing move that causes 8,750-11,250 Physical damage.",
[68097]="~~Instantly throw both weapons at all targets within 10 yards, causing 90% weapon damage.",
[68098]="~~Instantly throw both weapons at all targets within 10 yards, causing 90% weapon damage.",
[68099]="~~Instantly throw both weapons at all targets within 10 yards, causing 90% weapon damage.",
[68100]="~~Instantly shocks the target with concussive force, causing 2,726-2,874 Nature damage. It also interrupts spellcasting and prevents any spell in that school from being cast for 2 sec.",
[68101]="~~Instantly shocks the target with concussive force, causing 2,726-2,874 Nature damage. It also interrupts spellcasting and prevents any spell in that school from being cast for 2 sec.",
[68102]="~~Instantly shocks the target with concussive force, causing 3,213-3,387 Nature damage. It also interrupts spellcasting and prevents any spell in that school from being cast for 2 sec.",
[68115]="I~1.5 sec cast~Heals a friendly target for 56,010-63,990.",
[68116]="I~1.5 sec cast~Heals a friendly target for 28,005-31,995.",
[68117]="I~1.5 sec cast~Heals a friendly target for 84,015-95,985.",
[68118]="M~~Heals a friendly target for 38,400-41,600 and another 92,500-107,500 over 15 sec.",
[68119]="M~~Heals a friendly target for 14,400-15,600 and another 31,220-36,280 over 15 sec.",
[68120]="M~~Heals a friendly target for 57,600-62,400 and another 138,750-161,250 over 15 sec.",
[68123]="~~Burns the target, causing a Legion Flame to appear at the targets location every 1 sec for 6 sec.",
[68124]="~~Burns the target, causing a Legion Flame to appear at the targets location every 1 sec for 6 sec.",
[68125]="~~Burns the target, causing a Legion Flame to appear at the targets location every 1 sec for 6 sec.",
[68133]="M~~Corrupts the target, causing 24,000 Shadow damage over 18 sec.",
[68134]="M~~Corrupts the target, causing 24,000 Shadow damage over 18 sec.",
[68135]="M~~Corrupts the target, causing 30,000 Shadow damage over 18 sec.",
[68136]="C~~Curses the target with agony, causing 33,000 Shadow damage over 24 sec. This damage is dealt slowly at first, and builds up as the Curse reaches its full duration. Only one Curse per Warlock can be active on any one target.",
[68137]="C~~Curses the target with agony, causing 33,000 Shadow damage over 24 sec. This damage is dealt slowly at first, and builds up as the Curse reaches its full duration. Only one Curse per Warlock can be active on any one target.",
[68138]="C~~Curses the target with agony, causing 42,000 Shadow damage over 24 sec. This damage is dealt slowly at first, and builds up as the Curse reaches its full duration. Only one Curse per Warlock can be active on any one target.",
[68145]="I~channeled~Ignites the area surrounding the caster, causing 1,500 Fire damage to himself/herself and 2,500 Fire damage to all nearby enemies every 1 sec. Lasts 15 sec.",
[68146]="I~channeled~Ignites the area surrounding the caster, causing 1,500 Fire damage to himself/herself and 2,500 Fire damage to all nearby enemies every 1 sec. Lasts 15 sec.",
[68147]="I~channeled~Ignites the area surrounding the caster, causing 1,500 Fire damage to himself/herself and 2,500 Fire damage to all nearby enemies every 1 sec. Lasts 15 sec.",
[68148]="I~1.5 sec cast~Inflict searing pain on the enemy target, causing 4,575-5,425 Fire damage.",
[68149]="I~1.5 sec cast~Inflict searing pain on the enemy target, causing 4,575-5,425 Fire damage.",
[68150]="I~1.5 sec cast~Inflict searing pain on the enemy target, causing 5,490-6,510 Fire damage.",
[68151]="I~2.5 sec cast~Sends a shadowy bolt at the enemy, causing 9,450-10,550 Shadow damage.",
[68152]="I~2.5 sec cast~Sends a shadowy bolt at the enemy, causing 9,450-10,550 Shadow damage.",
[68153]="I~2.5 sec cast~Sends a shadowy bolt at the enemy, causing 11,813-13,187 Shadow damage.",
[68154]="IM~1.5 sec cast~Shadow energy slowly destroys the target, causing 13,875-16,125 damage over 15 sec. In addition, if the Unstable Affliction is dispelled it will cause 9,250-10,750 Shadow damage to the dispeller and silence them for 5 sec.",
[68155]="IM~1.5 sec cast~Shadow energy slowly destroys the target, causing 18,500-21,500 damage over 15 sec. In addition, if the Unstable Affliction is dispelled it will cause 11,563-13,437 Shadow damage to the dispeller and silence them for 5 sec.",
[68156]="IM~1.5 sec cast~Shadow energy slowly destroys the target, causing 23,125-26,875 damage over 15 sec. In addition, if the Unstable Affliction is dispelled it will cause 13,875-16,125 Shadow damage to the dispeller and silence them for 5 sec.",
[68161]="~1.5 sec cast~Attacks inflict damage split evenly to nearby target within 10 yards of the primary target.",
[68168]="~~Itself: deals 5% more damage every 20 sec.",
[68306]="~2 sec cast~Death's Respite stuns the target for 2 sec, inflicts Shadow damage and knocks the target back. Damage: 8,288-8,712.",
[68310]="I~2.5 sec cast~Inflicts Fire damage to an enemy. Damage: 6,127-6,873.",
[68311]="IM~1.5 sec cast~Transforms an enemy into a sheep, forcing it to wander around for up to 4 sec. While wandering, the sheep cannot attack or cast spells. Any damage will transform the target back into its normal form. Only one target can be polymorphed at a time. Only works on beasts, dragons, giants, humanoids, and critters.",
[68312]="~~Unleashes a wave of flame, inflicting Fire damage to nearby enemies and reducing their movement speed for 4 sec. Damage: 4,625-5,375.",
[68317]="~~Finishing move that causes damage. Damage: 16,023-17,977.",
[68318]="I~3 sec cast~Calls upon Nature magic to heal an ally.",
[68319]="I~1.5 sec cast~Strikes an enemy with a lightning bolt that arcs to another nearby enemy. The spell affects up to 3 targets, inflicting greater Nature damage to each successive target. Damage: 7,540-8,460.",
[68335]="~~Increases damage dealt by 50%.",
[68378]="~~Increases the caster's attack speed by 150% and all damage it deals by 900% for 30 min.",
[68415]="~~Corrupts enemies' insight into the shamanistic arts to stifle their healing ability.",
[68504]="~0.2 sec cast~A ranged attack that inflicts 2,000 damage and removes one layer of Defend from the opponent.",
[68505]="~~A melee attack that inflicts 8,000 damage.",
[68509]="~~Penetrating cold sinks into several enemy targets, inflicting 6,000 Frost damage every 3 sec. Lasts 18 sec.",
[68510]="~~Penetrating cold sinks into several enemy targets, inflicting 6,000 Frost damage every 3 sec. Lasts 18 sec.",
[68607]="~channeled~3,150-3,850 Nature damage inflicted every 1 sec to enemies in a cone in front of the caster.",
[68614]="~~Inflicts 2,375-2,625 Nature damage to an enemy every 1 sec..",
[68621]="~~Cleanses a friendly target, removing 1 poison effect, 1 disease effect, and 1 magic effect.",
[68622]="~~Cleanses a friendly target, removing 1 poison effect, 1 disease effect, and 1 magic effect.",
[68623]="~~Cleanses a friendly target, removing 1 poison effect, 1 disease effect, and 1 magic effect.",
[68624]="~~Dispels magic on the target, removing 2 harmful spells from a friend or 2 beneficial spells from an enemy.",
[68625]="~~Dispels magic on the target, removing 2 harmful spells from a friend or 2 beneficial spells from an enemy.",
[68626]="~~Dispels magic on the target, removing 2 harmful spells from a friend or 2 beneficial spells from an enemy.",
[68627]="~~Cleanse the spirit of a friendly target, removing 1 poison effect, 1 disease effect, and 1 curse effect.",
[68628]="~~Cleanse the spirit of a friendly target, removing 1 poison effect, 1 disease effect, and 1 curse effect.",
[68629]="~~Cleanse the spirit of a friendly target, removing 1 poison effect, 1 disease effect, and 1 curse effect.",
[68646]="~1.5 sec cast~Releases a swarm of insects that attack the caster's enemies, leeching 20% of each target's current health every 1 sec. A minimum of 250 health will be leeched.",
[68647]="~1.5 sec cast~Releases a swarm of insects that attack the caster's enemies, leeching 30% of each target's current health every 1 sec. A minimum of 250 health will be leeched.",
[68753]="~~Harness the unholy energy that surrounds and binds all matter, drawing the target toward the death knight and forcing the enemy to attack the death knight for 3 sec.",
[68754]="~~Harness the unholy energy that surrounds and binds all matter, drawing the target toward the death knight and forcing the enemy to attack the death knight for 3 sec.",
[68755]="~~Harness the unholy energy that surrounds and binds all matter, drawing the target toward the death knight and forcing the enemy to attack the death knight for 3 sec.",
[68756]="M~~Places a Hand on the friendly target, granting immunity to movement impairing effects for 10 sec. Players may only have one Hand on them per Paladin at any one time.",
[68757]="M~~Places a Hand on the friendly target, granting immunity to movement impairing effects for 10 sec. Players may only have one Hand on them per Paladin at any one time.",
[68758]="M~~Places a Hand on the friendly target, granting immunity to movement impairing effects for 10 sec. Players may only have one Hand on them per Paladin at any one time.",
[68759]="~~Attempts to step through the shadows and reappear behind your enemy.",
[68760]="~~Attempts to step through the shadows and reappear behind your enemy.",
[68761]="~~Attempts to step through the shadows and reappear behind your enemy.",
[68762]="~~Charge an enemy and stun it for 1.5 sec.",
[68763]="~~Charge an enemy and stun it for 1.5 sec.",
[68764]="~~Charge an enemy and stun it for 1.5 sec.",
[68771]="~~Devastates all nearby enemies, incapacitating them briefly.",
[68774]="~4 sec cast~Forging an icebound weapon, which will increase Frost damage by 50%.",
[68778]="M~~A cascade of frozen water splashes over enemies in a 65 yd cone in front of the caster, dealing Frost damage. Damage: 1,850.",
[68782]="~~A vicious strike that deals weapon damage plus 380 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[68783]="~~A vicious strike that deals weapon damage plus 380 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[68784]="~~A vicious strike that deals weapon damage plus 1,000 and wounds the target, reducing the effectiveness of any healing by 50% for 10 sec.",
[68785]="~4 sec cast~Forging an icebound weapon to trump all others.",
[68788]="~2 sec cast~Throws a massive hunk of Saronite.",
[68793]="~~Slash in a circular arc, inflicting 2,500 Physical damage to each target plus an additional amount equal to half the target's total mana. Cannot exceed 10,000 total damage.",
[68798]="~~Inflicts 2,250-2,750 Nature damage to an enemy every 1 sec..",
[68820]="~~The Devourer of Souls leaps towards a target, slamming the ground creating a Well of Souls.",
[68821]="~3 sec cast~Inflicts 8,550-9,450 Fire damage to nearby enemies.",
[68839]="I~channeled~Attempts to corrupt a portion of the target's soul and separate it from the target's body.",
[68867]="~~Inflicts 8,325-9,675 damage on enemies in a cone behind the caster, knocking them back.",
[68868]="~~Inflicts normal damage to an enemy and its nearest allies, affecting up to 10 targets.",
[68872]="~4 sec cast~A swirling vortex of souls surrounds the caster, inflicting Shadow damage every second to targets over 10 yards away. Damage: 1,000.",
[68912]="~channeled~Lets loose Wailing Souls, inflicting 4,875-5,125 Shadow damage to anyone infront of her and knocking them back.",
[68926]="I~3 sec cast~Inflicts 7,069-7,931 Fire damage to all enemies in a selected area.",
[68939]="~0.8 sec cast~The Devourer of Souls is releasing tormented souls periodically.",
[68948]="~channeled~3,150-3,850 Nature damage inflicted every 1 sec to enemies in a cone in front of the caster.",
[68950]="~2 sec cast~Fears an enemy for 3 sec.",
[68958]="~5 sec cast~Inflicts 21,875-28,125 Fire damage to enemies within 15 yards.",
[68959]="~2 sec cast~Melee attacks cause an additional 17,500 Fire damage to all enemies within 5 yards of the target.",
[68964]="~2 sec cast~Melee attacks cause an additional 25,000 Fire damage to all enemies within 5 yards of the target.",
[68968]="~~Summons Onyxian Lair Guard.",
[68970]="I~2 sec cast~Inflicts 28,275-31,725 Fire damage to enemies in a cone in front of the caster.",
[68980]="~channeled~Attempts to harvest the target's soul, dealing 7,500 Shadow damage per second for 6 sec. If the target is still alive after the channel is completed, the target's soul will be transfered into Frostmourne to be devoured.",
[68981]="~2.5 sec cast~Creates a massive winter storm, dealing 7,069-7,931 Frost damage per second to all surrounding enemies within 45 yards.",
[68982]="M~2 sec cast~Inflicts 11,700-12,300 Shadow damage.",
[68987]="~5 sec cast~The super zombie fixates on a random target.",
[68989]="P~5 sec cast~Gushes a massive volley of poison, harming all nearby enemies. Lasts 21 sec.",
[69012]="~2 sec cast~Launches explosive missiles at every nearby target.",
[69021]="~~Inflicts 150% Weapon Damage to an enemy, knocking it back.",
[69024]="~~Deals Nature damage to all enemies within the acid. Lasts 10 sec.",
[69028]="I~3 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 2,125-2,875.",
[69037]="~~Summons a Val'kyr Shadowguard.",
[69050]="~~Slash in a circular arc, inflicting 5,500 Physical damage to each target plus an additional amount equal to half the target's total mana. Cannot exceed 15,000 total damage.",
[69051]="~2 sec cast~The Devourer of Souls mirrors the targets soul! A percentage of damage from the Devourer of Souls is being mirrored with target.",
[69055]="~~Splits 200% of normal melee damage to an enemy and its two nearest allies.",
[69057]="~3 sec cast~Hurls a massive bone spike which impales any enemies in the way.",
[69065]="B~~Impaled upon a bone spike.",
[69076]="~3 sec cast~Attacks nearby enemies in a whirlwind of bone.",
[69104]="~~Summons Ice Sphere.",
[69108]="~~Deals 9,425-10,575 Frost damage to all enemies within 10 yards, knocking them back.",
[69140]="~~Summons a line of frost that hits enemies in the way.",
[69147]="~0.2 sec cast~6,000 Frost damage every 1 sec to enemies who stay in the area for 3 sec.",
[69155]="~~Knocks an enemy back with a powerful blow, inflicting 28,275-31,725 Physical damage.",
[69157]="~~3,900-4,100 Shadow damage to all enemies every 2 sec.",
[69165]="~3.5 sec cast~Inhales the Gaseous Blight in the room, increasing damage dealt by 25%.",
[69167]="~0.8 sec cast~Empowers the caster with dark might, increasing physical damage by 75% but reducing movement speed by 50% for 10 sec.",
[69172]="~1 sec cast~Brands an enemy with the mark of Tyrannus, causing all damage dealt by the Branded foe to be mirrored to the caster's primary target, and all healing done by the Branded foe to be amplified and mirrored to the caster.",
[69195]="~3 sec cast~Violently releases the Gaseous Blight, dealing 42,900-45,100 Shadow damage to all enemy players, releasing the deadly Blight back into the room.",
[69200]="~~Rips out a piece of the target's spirit, causing it to attack them.",
[69232]="~1 sec cast~4,813-6,187 Frost damage to all enemies within 7 yards.",
[69240]="~~Inflicts a Vile plague in targeted area, inflicting 3,900-4,100 damage every 2 sec for 6 sec. The plague causes the infected targets to vomit uncontrollably inflicting 3,900-4,100 damage to nearby allies.",
[69242]="M~0.5 sec cast~Deals 18,850-21,150 Shadow damage to all enemies in a 15 yard cone in front of the caster, silencing them for 5 sec.",
[69246]="~5 sec cast~Deals 4,813-6,187 Frost damage to enemies within 8 yards of the point of impact and stuns them for 5 sec.",
[69278]="~~Unleashes a Gas Spore, inflicting 2 random targets with a gaseous spore. The Spore will explode after 12 seconds, inflicting 1,950-2,050 damage to all nearby friends. The damage from the Gas Spore builds the targets immune system, giving them a resistance to the blight.",
[69286]="~~Inflicts 12,025-13,975 damage on enemies in a cone behind the caster, knocking them back.",
[69291]="~~You have become resistant to the blight, decreasing Shadow damage taken by 25% for 2 min. Stacks up to 3 times.",
[69293]="~0.5 sec cast~Inflicts 28,275-31,725 damage to enemies in a cone in front of the caster, knocking them back. This effect ignores armor.",
[69325]="~channeled~Surrounds the caster in flames for 12 sec, pulsing 3,770-4,230 Fire damage to all enemies every 2 sec.",
[69384]="~~Heals the caster for half of any damage dealt.",
[69397]="IM~channeled~Deals increasing Shadow damage to your target every second for 8 sec.",
[69409]="~~Strikes the target for 50% weapon damage and afflicts the target with Soul Reaper. This effect deals 50,000 Shadow damage after 5 sec and increases the caster's haste by 100% for 5 sec.",
[69413]="~~Being strangulated.",
[69508]="~1.5 sec cast~Raining Green Ooze. Deals 5,363-5,637 Nature to enemies in cone.",
[69558]="~~Increases damage dealt by 20%.",
[69627]="~~Knocks an enemy back with a powerful blow, inflicting 47,125-52,875 Physical damage.",
[69629]="~0.8 sec cast~Empowers the caster with dark might, increasing physical damage by 100% for 10 sec.",
[69674]="D~~The Mutated Infection inflicts 3,413-3,587 damage every 1 sec and reduces healing received by 50% for 12 sec. After the Infection is removed a small ooze is created at the target's location.",
[69712]="~1 sec cast~Conjures spheres of icy energy to entomb enemies in blocks of ice.",
[69750]="~~The Radiating Ooze inflicts 3,413-3,587 damage to enemies within 10 yards, it will also cause the Little Ooze to merge with other nearby Ooze.",
[69753]="~~Slaughter the slaves in front of you.",
[69760]="~~The Radiating Ooze inflicts 2,438-2,562 damage to enemies within 10 yards, it will also cause the Big Ooze to merge with other nearby Ooze.",
[69762]="~~Inflicts an arcane malediction on the target, causing any spells cast to result in a backlash of Arcane power after 5 sec. Multiple spellcasts by the afflicted target will intensify the backlash.",
[69770]="~~Deals Arcane damage for each magical spell cast while afflicted with Unchained Magic.",
[69774]="~1 sec cast~The Ooze sprays a puddle of Green Goo near the target. The Green Goo inflicts 2,925-3,075 damage every 1 sec and decreases move speed by 50%.",
[69780]="~2 sec cast~Slows movement speed by 75%.",
[69818]="~0.5 sec cast~Summons 6 Raging Ghouls over 3 sec.",
[69835]="~~Summons Lumbering Abomination.",
[69836]="~1 sec cast~Summons Risen Witch Doctor.",
[69839]="~4 sec cast~Inflicts 9,750-10,250 damage to enemies within 6 yards.",
[69846]="~1 sec cast~Summons Frost Bomb.",
[69889]="~~The two Little Ooze merge into a Big Ooze!",
[70043]="I~1 sec cast~Hurls a bolt of dark magic at an enemy, inflicting Shadow damage. Damage: 2,828-3,172.",
[70053]="~4 sec cast~Revives a Captain of the Argent Dawn to fight for you.",
[70063]="~2.6 sec cast~Deals 1,000,000 Shadow damage to all enemies.",
[70070]="~channeled~",
[70078]="~~Overwhelms a target imbued with the Light, instantly killing them.",
[70084]="~~Deals 3,000 Frost damage to all nearby enemies every 3 sec.",
[70109]="~~Causes those who attack Sindragosa with physical attacks to be chilled to the bone, dealing 1,000 Frost damage per 2 sec for each application.",
[70117]="~~Extend tendrils of frigid wind to pull all nearby enemies to the caster.",
[70123]="~5 sec cast~Deals 30,000 Frost damage to enemies within 25 yards.",
[70126]="~~Marks a target for imprisonment in an Ice Tomb.",
[70128]="~~Buffets all nearby foes with magic every 6 sec., increasing magical damage taken by 10% per application.",
[70215]="~~The Gas Cloud is fixated on the player with Gaseous Bloat. If he catches him it will cause him to cast Expunge Gas, inflicting damage to nearby players based on how bloated the player is.",
[70322]="M~2 sec cast~Inflicts 17,550-18,450 Shadow damage.",
[70326]="~~A permanent air of cold surrounds the Forgemaster, causing all nearby living creatures to take Frost damage. Damage: 200.",
[70333]="M~~A cascade of frozen water splashes over enemies in a 65 yd cone in front of the caster, dealing Frost damage. Damage: 2,000.",
[70334]="~4 sec cast~Forging an icebound weapon, which will increase Frost damage by 100%.",
[70335]="~4 sec cast~Forging an icebound weapon to trump all others.",
[70337]="D~~Infests the target with a deadly plague, causing 50,000 Shadow damage every 5 sec for 15 sec. If the target dies while afflicted or the effect ends, this effect will gain an additional stack and jump to a nearby unit. If this effect is dispeled, it will lose a stack and jump to a nearby unit. Whenever this effect jumps, The Lich King's power will increase.",
[70341]="~~Throws a vial of Mutated Slime, creating a puddle of slime at the targets location.",
[70347]="~~Size increased by 20%.",
[70351]="~2.5 sec cast~Professor Putricide begins to peform a wicked experiment on you all!",
[70352]="~~You have the Ooze Variable! You will be targeted with things that also have the Ooze trait alsoyou are unable to harm Gaseous creatures.",
[70353]="~~You have the Gas Variable! You will be targeted with things that also have the Gas trait and are unable to harm Ooze creatures.",
[70358]="~0.5 sec cast~Summons 3 Drudge Ghouls over 3 sec.",
[70360]="~~Eats nearby Mutated Slime decreasing the size of the pool, giving you 4 Ooze energy!",
[70372]="~1 sec cast~Summons a Shambling Horror.",
[70381]="~2 sec cast~Chills a random target, reducing movement speed by 50% and dealing significant Frost damage after 14 sec.",
[70405]="D~~The diseases from the Mutated Abomination is inflicting damage to nearby players! Damage: 1,950-2,050.",
[70434]="P~5 sec cast~Gushes a massive volley of poison, harming all nearby enemies. Lasts 21 sec.",
[70436]="~~Deals Nature damage to all enemies within the acid. Lasts 10 sec.",
[70447]="~3 sec cast~The Volatile Ooze Adhesive bonds the target to the Volatile Ooze, inflicting 4,388-4,612 damage every 1 sec and rooting the target. The Volatile Ooze will move towards the target, exploding for 68,250-71,750 damage, split among all nearby targets.",
[70492]="~~Inflicts 68,250-71,750 damage shared with nearby targets, knocking them back in all directions!",
[70498]="~0.5 sec cast~Creates 10 Vile Spirits which will attack enemies after 30 seconds.",
[70503]="~~Sacrifices the caster, dealing 18,850-21,150 Shadow damage to all enemies within 5 yards.",
[70539]="~~The Regurgitated Ooze has a surprising effect on the target, slowing its movement speed by 50% and dealing 6,338-6,662 damage every 2 sec for 20 sec.",
[70541]="~2 sec cast~Deals 6,598-7,402 Shadow damage to all enemy players within 50,000 yards. In addition, the targets will take increasing Shadow damage per second. This effect is removed when the target has more than 90% health.",
[70542]="~~Inflicts 100% weapon damage instantly and reduces the target's resistance to physical damage by 4% for 20 sec. Stacks up to 5 times.",
[70588]="~channeled~The target: is healed for 10% less.",
[70594]="I~2 sec cast~Deals 6,938-8,062 Shadowfrost damage to an enemy target.",
[70602]="~channeled~Slowly feeds corruption into the mind of the target, attempting to subvert them to the will of the Lich King.",
[70608]="~~Deals massive Frost damage, split between all enemies struck. This spell is highly susceptible to Frost resistance.",
[70633]="D~~Deals 2,000 Nature damage per second and increases Physical damage taken by 25% for 12 sec.",
[70653]="~~Knocks back the target.",
[70659]="~~Strikes an enemy with a cursed blade, dealing 70% of weapon damage to the target and inflicting a lasting malady that negates the next 9,000 healing received.",
[70670]="~~Inflicts 14,250-15,750 Shadow damage to enemies in front of the attacker.",
[70672]="~3 sec cast~Inflicts 1,219-1,281 damage every 2 sec and if the Gas Cloud hits you it will expunge all of the remaining Gaseous Bloat and harm all nearby allies.",
[70674]="M~~Empowers the caster with dark might, increasing all damage dealt by 25% and heals the caster for 300% of his damage dealt.",
[70675]="~~Summons Rot Worm every 0.5 sec.",
[70701]="~~The Gas Cloud's attack has expunged all of the gas from the target! Expunged Gas inflicts damage to all enemies based on the number of Gaseous Blight stacks that were remaining on the target when they were attacked.",
[70704]="~~Marks the location under a random player target. After 2 seconds a column of frost errupts from this location, dealing 11,310-12,690 Frost damage to all enemies within 3 yards, knocking them into the air.",
[70744]="~0.8 sec cast~The caster explodes, dealing 9,425-10,575 Nature damage instantly and 750 Nature damage per second to all enemies within 15 yards. Lasts 20 sec.",
[70754]="~0.5 sec cast~Inflicts 3,299-3,701 Fire damage to an enemy.",
[70759]="M~2 sec cast~Inflicts 2,828-3,172 Frost damage to nearby enemies, reducing their movement speed by 50% for 8 sec.",
[70768]="~~Envelops the caster in a powerful barrier that deflects all harmful magic, prevents cast interruption, and absorbs up to 50,000 damage before breaking.",
[70814]="~~Splits 300% of normal melee damage to an enemy and its two nearest allies.",
[70821]="~~100% of damage done to you is dealt to the linked source.",
[70826]="~3 sec cast~Hurls a massive bone spike which impales any enemies in the way.",
[70842]="~~Envelops the caster in a powerful barrier that continually replenishes any lost health, at the expense of the caster's mana.",
[70852]="~~14,625-15,375 Nature and Shadow damage to all enemies within 5 yards.",
[70872]="~~Healed for 10% of all damage inflicted.",
[70873]="~~Invigorates the target with dreams, regenerating 200 Mana every 3 sec. The target's damage and healing will also be increased by 10%. Stacks up to 100 times. Lasts 40 sec.",
[70895]="~~",
[70896]="~~",
[70897]="~~",
[70900]="~2.5 sec cast~Transforms the recipient into an undead behemoth, significantly increasing size and damage dealt.",
[70901]="~2 sec cast~Empowers the recipient's spells, causing them to deal area damage and making them uninterruptable.",
[70903]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 12,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[70906]="I~2 sec cast~Deals 9,250-10,750 Shadowfrost damage to all enemies within 10 yards of the target.",
[70911]="~~Inflicts damage every 1 sec, the damage is increased every second the Blight remains on you! If you get too near to a friendly target, you will transfer the Plague from you to them. Damage: 200.",
[70917]="~~",
[70923]="~~Charmed. Increases damage done by 100%. Health increased by 300%. Increases healing done by 1,000%.",
[70952]="~~The Darkfallen Orb empowers Valanar, granting him more formidable abilities.",
[70953]="~~Increases damage taken from Unbound Plague by 250%.",
[70981]="~~The Darkfallen Orb empowers Keleseth, granting him more formidable abilities.",
[70982]="~~The Darkfallen Orb empowers Taldaram, granting him more formidable abilities.",
[70986]="~~An aura of sorrow and despair emanates from the caster, inflicting 4,000 Shadow damage every 2 sec. to nearby enemies.",
[70994]="~~",
[71001]="~~4,500 Shadow damage inflicted every 1 sec to all targets in the affected area for 10 sec.",
[71044]="~~Deals Arcane damage for each magical spell cast while afflicted with Unchained Magic.",
[71045]="~~Deals Arcane damage to all allies within 20 yards for each magical spell cast while afflicted with Unchained Magic.",
[71046]="~~Deals Arcane damage to all allies within 20 yards for each magical spell cast while afflicted with Unchained Magic.",
[71047]="~5 sec cast~Deals 35,000 Frost damage to enemies within 25 yards.",
[71048]="~5 sec cast~Deals 45,000 Frost damage to enemies within 25 yards.",
[71049]="~5 sec cast~Deals 60,000 Frost damage to enemies within 25 yards.",
[71050]="~~Deals 4,500 Frost damage to all nearby enemies every 3 sec.",
[71051]="~~Deals 4,500 Frost damage to all nearby enemies every 3 sec.",
[71052]="~~Deals 6,000 Frost damage to all nearby enemies every 3 sec.",
[71077]="~1 sec cast~Inflicts 11,250-18,750 damage on enemies within 20 yards of the tail's impact point, knocking them back.",
[71123]="~3 sec cast~Reduce the current health of all nearby units to 15% of their maximum health.",
[71127]="~~A punshing blow strikes the target, reducing the effectiveness of healing spells by 10%.",
[71159]="~~Summons 1 Plague Zombie to assist the caster.",
[71179]="~~Summons a Mana Void at a random enemies location. This Mana Void burns 800 mana per second to all enemies within a 6 radius. Lasts 30 seconds.",
[71189]="~3 sec cast~Deals 10,000,000 Nature damage to all surrounding enemies.",
[71196]="~3 sec cast~Teleports the caster to the Emerald Dream.",
[71204]="~~Reduces the target's threat generation by 20%.",
[71218]="~~Inflicts a Vile plague in targeted area, inflicting 4,875-5,125 damage every 2 sec for 6 sec. The plague causes the infected targets to vomit uncontrollably inflicting 3,900-4,100 damage to nearby allies.",
[71219]="~3 sec cast~Violently releases the Gaseous Blight, dealing 48,750-51,250 Shadow damage to all enemy players, releasing the deadly Blight back into the room.",
[71221]="~~Unleashes a Gas Spore, inflicting 2 random targets with a gaseous spore. The Spore will explode after 12 seconds, inflicting 1,950-2,050 damage to all nearby friends. The damage from the Gas Spore builds the targets immune system, giving them a resistance to the blight.",
[71224]="D~~The Mutated Infection inflicts 3,900-4,100 damage every 1 sec and reduces healing received by 50% for 12 sec. After the Infection is removed a small ooze is created at the target's location.",
[71234]="~~Renders the caster nearly impervious to magical damage.",
[71235]="~~Itself: takes 99% less damage.",
[71236]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 12,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[71237]="IC~1 sec cast~Afflicts an enemy target with a curse that increases ability cooldowns by 15 sec.",
[71254]="M~2 sec cast~Inflicts 7,438-9,562 Shadow damage to an enemy.",
[71255]="~~Professor Putricide throws Gas Bombs around him, the Gas Bomb deals 5,363-5,637 damage every 1 sec and explodes for 15,600-16,400 damage after 20 sec.",
[71264]="~~A swarming void consumes the target, causing a mass of shadows to appear beneath the target every 0.5 seconds.",
[71283]="D~~Deals 3,000 Nature damage per second and increases Physical damage taken by 25% for 12 sec.",
[71289]="~~Subdues the will of target enemy, causing them to become charmed for 12 sec, with their damage dealt increased by 200% and healing done increased by 500% during that time.",
[71305]="~~Summons Dream Portal.",
[71322]="~~Kills the target.",
[71337]="~1.8 sec cast~Jumps into the air, knocking away nearby enemies.",
[71338]="~1.8 sec cast~Jumps into the air, knocking away nearby enemies.",
[71340]="~~Deals growing Shadow damage to you and nearby non-linked allies. This effect expires when all linked targets are within 5 yards of each other.",
[71357]="~~Causes the Frostwarden Handler to force a whelp to attack a specific enemy.",
[71363]="~~Summons Vengeful Shade.",
[71369]="~~Inflicts 3,750-6,250 damage on enemies in a cone behind the caster, knocking them back.",
[71370]="~~Inflicts 5,250-8,750 damage on enemies in a cone behind the caster, knocking them back.",
[71376]="~1.5 sec cast~Deals 4,813-6,187 Frost damage to enemies near the point of impact.",
[71386]="M~1 sec cast~Inflicts Frost damage to enemies in a cone in front of the caster, slowing their attack speed by 75% for 4 sec.",
[71387]="~~Deals 1,200 frost damage every 2 sec.",
[71393]="~~Explode violently, inflicting a minimum of 7,500 Fire damage to nearby enemies. Larger balls of flame deal additional damage based on size.",
[71405]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 15,600-16,400 Shadow damage.",
[71420]="IM~2 sec cast~Inflicts 40,950-43,050 Frost damage to an enemy and reduces its movement speed by 50% for 4 sec.",
[71443]="~0.5 sec cast~Impales the target upon your spear.",
[71463]="~~Protects the caster from most attacks and spells. In addition, the caster regenerates health.",
[71494]="~~When it is triggered: 17,853-19,147 Frost and Shadow damage to the target.",
[71516]="~4 sec cast~Siphons malignant Ooze to infuse Shadow's Edge with Unholy power.",
[71614]="~~Encases the target in ice, rendering them unable to act and causing them to be immune.",
[71617]="~2.5 sec cast~Throws a vial of tear gas, stunning all targets in the room!",
[71621]="~4 sec cast~Professor Putricide is rifling through the lab table, searching for a powerful potion!",
[71623]="~~Inflicts 50% of weapon damage to an enemy and causes it to bleed for 4,500-5,500 damage per application every 3 sec. for 15 sec.",
[71624]="~~Inflicts 50% of weapon damage to an enemy and causes it to bleed for 5,250-6,750 damage per application every 3 sec. for 15 sec.",
[71625]="~~Inflicts 75% of weapon damage to an enemy and causes it to bleed for 6,125-7,875 damage per application every 3 sec. for 15 sec.",
[71626]="~~Inflicts 75% of weapon damage to an enemy and causes it to bleed for 7,000-9,000 damage per application every 3 sec. for 15 sec.",
[71665]="~~Suffocation due to lack of air. Deals 8% of total health in damage each second.",
[71709]="~~1,000 Fire damage to all enemies within 10 yards every 0.2 sec.",
[71718]="~3 sec cast~Conjures a ball of flames that flies through the air toward the target and explodes on impact.",
[71726]="~~Deals 8,325-9,675 damage to the target, granting them the Essence of the Vampyr Queen.",
[71727]="~~Deals 8,325-9,675 damage to the target, granting them the Essence of the Vampyr Queen.",
[71728]="~~Deals 10,175-11,825 damage to the target, granting them the Essence of the Vampyr Queen.",
[71729]="~~Deals 10,175-11,825 damage to the target, granting them the Essence of the Vampyr Queen.",
[71730]="~channeled~Surrounds the caster in flames for 12 sec, pulsing 5,655-6,345 Fire damage to all enemies every 2 sec.",
[71733]="~0.8 sec cast~The caster explodes, dealing 14,138-15,862 Nature damage instantly and 1,000 Nature damage per second to all enemies within 15 yards. Lasts 20 sec.",
[71741]="~~Summons a Mana Void at a random enemies location. This Mana Void burns 1,000 mana per second to all enemies within a 6 radius. Lasts 30 seconds.",
[71747]="~~Marks the location under a random player target. After 2 seconds a column of frost errupts from this location, dealing 14,138-15,862 Frost damage to all enemies within 3 yards, knocking them into the air.",
[71748]="~0.5 sec cast~Inflicts 4,713-5,287 Fire damage to an enemy.",
[71756]="~~Itself: deals 3,520 more damage with each hit. Stacks up to 20 times.",
[71769]="~channeled~Raises the dead back to life to serve as undead slaves to the Lich King.",
[71772]="~channeled~Summons a maelstrom of whirling Bloodbolts.",
[71797]="~~Itself: moves 100% faster every 5 sec.",
[71805]="~~The foul stench deals 1,500 Nature damage to all nearby enemies.",
[71806]="~~",
[71815]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 78,000-82,000 Shadow damage.",
[71818]="~~Hurls a bolt of dark blood at the target, dealing 9,250-10,750 damage to the target and surrounding allies within 6 yards.",
[71819]="~~Hurls a bolt of dark blood at the target, dealing 9,250-10,750 damage to the target and surrounding allies within 6 yards.",
[71820]="~~Hurls a bolt of dark blood at the target, dealing 11,250-13,750 damage to the target and surrounding allies within 6 yards.",
[71821]="~~Hurls a bolt of dark blood at the target, dealing 11,250-13,750 damage to the target and surrounding allies within 6 yards.",
[71822]="~channeled~1,000 Shadow and Arcane damage every 3 sec to the target. The target: takes 35% less damage.",
[71889]="M~2 sec cast~Inflicts 3,770-4,230 Frost damage to nearby enemies, reducing their movement speed by 50% for 8 sec.",
[71893]="~4 sec cast~Professor Putricide starts to drink every potion on the table!",
[71943]="~~Summons a Dark Nucleus. Dark Nuclei feed on their own energy, causing them to destroy themselves over time.",
[71962]="~~",
[71963]="~~",
[71964]="~~",
[71966]="~2.5 sec cast~Professor Putricide begins to peform a wicked experiment on you all!",
[71967]="~2.5 sec cast~Professor Putricide begins to peform a wicked experiment on you all!",
[71968]="~2.5 sec cast~Professor Putricide begins to peform a wicked experiment on you all!",
[71987]="~~Summons Nightmare Portal.",
[71993]="~~Attacks have a chance to apply Frostbite! Frostbite inflicts 1,950-2,050 damage every 2 sec for 20 sec.",
[72005]="I~2 sec cast~Deals 8,788-10,212 Shadowfrost damage to an enemy target.",
[72006]="~~Inflicts 15,913-17,587 Shadow damage to enemies in front of the attacker.",
[72007]="IM~2 sec cast~Inflicts 44,850-47,150 Frost damage to an enemy and reduces its movement speed by 50% for 4 sec.",
[72008]="M~2 sec cast~Inflicts 9,188-11,812 Shadow damage to an enemy.",
[72015]="M~2 sec cast~Inflicts 3,535-3,965 Frost damage to nearby enemies and drains 1,885-2,115 mana, reducing their movement speed by 50% for 8 sec.",
[72016]="M~2 sec cast~Inflicts 4,713-5,287 Frost damage to nearby enemies and drains 2,828-3,172 mana, reducing their movement speed by 50% for 8 sec.",
[72017]="~0.8 sec cast~The caster explodes, dealing 11,782-13,218 Nature damage instantly and 900 Nature damage per second to all enemies within 15 yards. Lasts 20 sec.",
[72018]="~0.8 sec cast~The caster explodes, dealing 17,672-19,828 Nature damage instantly and 1,250 Nature damage per second to all enemies within 15 yards. Lasts 20 sec.",
[72023]="~0.5 sec cast~Inflicts 4,242-4,758 Fire damage to an enemy.",
[72024]="~0.5 sec cast~Inflicts 5,891-6,609 Fire damage to an enemy.",
[72025]="D~~Deals 2,500 Nature damage per second and increases Physical damage taken by 25% for 12 sec.",
[72026]="D~~Deals 3,750 Nature damage per second and increases Physical damage taken by 25% for 12 sec.",
[72034]="~2.5 sec cast~Inflicts 11,213-11,787 Frost damage to all nearby enemies and increases Frost damage taken by 15%.",
[72037]="~1.5 sec cast~Creates a vortex of swirling force near an enemy target that inflicts damage and knocks back enemies near it.",
[72039]="~4.5 sec cast~Creates force vortices on all nearby enemies, inflicting 5,000 Physical damage and knocking enemies near the target away.",
[72040]="~3 sec cast~Conjures an empowered ball of flames that flies through the air toward the target and explodes on impact.",
[72053]="~1.5 sec cast~Summons a Kinetic Bomb. The bomb drifts toward the ground and explodes on contact. Direct damage is absorbed by the bomb and converted into energy, propelling the bomb higher in the air with each hit.",
[72081]="~~The Frozen Orb inflicts 2,194-2,306 damage every 1 sec to enemies within 8 yards.",
[72088]="~3 sec cast~Hurls a massive bone spike which impales any enemies in the way.",
[72089]="~3 sec cast~Hurls a massive bone spike which impales any enemies in the way.",
[72090]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 5 sec. Damage: 4,625-5,375.",
[72091]="~2 sec cast~Creates a Frozen Orb at a nearby location.",
[72094]="~~Summons Frozen Orb every 5 sec.",
[72095]="~2 sec cast~Creates a Frozen Orb at a nearby location.",
[72096]="~2.5 sec cast~Inflicts 13,163-13,837 Frost damage to all nearby enemies and increases Frost damage taken by 15%.",
[72101]="~~You have become resistant to the blight, decreasing Shadow damage taken by 25% for 2 min. Stacks up to 3 times.",
[72102]="~~You have become resistant to the blight, decreasing Shadow damage taken by 25% for 2 min. Stacks up to 3 times.",
[72103]="~~You have become resistant to the blight, decreasing Shadow damage taken by 25% for 2 min. Stacks up to 3 times.",
[72104]="M~~Inflicts Frost damage to nearby enemies, immobilizing them for up to 5 sec. Damage: 4,625-5,375.",
[72108]="~~4,500 Shadow damage inflicted every 1 sec to all targets in the affected area for 10 sec.",
[72109]="~~6,000 Shadow damage inflicted every 1 sec to all targets in the affected area for 10 sec.",
[72110]="~~6,000 Shadow damage inflicted every 1 sec to all targets in the affected area for 10 sec.",
[72132]="~~Feeds Shadow's Edge with the blood of its owner. Inflicts 1,388-1,612 damage per second and weakens the victim, reducing their damage dealt by 10%.",
[72133]="~0.5 sec cast~Deals 2,828-3,172 Shadow damage in a cone effect in front of the caster. In addition, the targets will take 500 Shadow damage per second for 3 sec.",
[72143]="E~1 sec cast~Increases Physical damage by 200%.",
[72144]="~~Leaves a lingering trace of exposure to Festergut's blight.",
[72145]="~~Leaves a lingering trace of exposure to Rotface's blight.",
[72146]="E~1 sec cast~Increases Physical damage by 200%.",
[72147]="E~1 sec cast~Increases Physical damage by 200%.",
[72148]="E~1 sec cast~Increases Physical damage by 200%.",
[72149]="~1.2 sec cast~Sends a wave of force in front of the caster, causing 150% weapon damage in a 20 yard cone.",
[72154]="~~Shadow's Edge has slaked its bloodthirst and is ready to feast upon Lana'thel's soul.",
[72172]="~~Saurfang calls forth a pair of blood beasts.",
[72178]="~~Saurfang gains Blood Power from damage he inflicts with abilities and summoned creatures.",
[72219]="~~Inflicts 9,750-10,250 damage and applies Gastric Bloat to the target, increasing damage done by 10% for 100 sec and will cause a Gastric Explosion at 10 stacks inflicting massive damage to nearby allies.",
[72227]="~~The Gastric Bloat caused a Gastric Explosion, inflicting 29,250-30,750 damage to all nearby allies and instantly killing the caster.",
[72228]="~~The Gastric Bloat caused a Gastric Explosion, inflicting 29,250-30,750 damage to all nearby allies and instantly killing the caster.",
[72229]="~~The Gastric Bloat caused a Gastric Explosion, inflicting 48,750-51,250 damage to all nearby allies and instantly killing the caster.",
[72230]="~~The Gastric Bloat caused a Gastric Explosion, inflicting 48,750-51,250 damage to all nearby allies and instantly killing the caster.",
[72256]="~~Deathbringer Saurfang's melee attacks to splash to targets marked by the fallen champion, inflicting additional Physical damage.",
[72262]="~1.5 sec cast~Sends out underground shockwaves, causing the edge of the platform to crumble.",
[72290]="~~Shadow's Edge pulses with Frost energy and is prepared for Sindragosa's demise.",
[72292]="~~Shadow's Edge absorbs Sindragosa's frost breath, making it painful to wield. Inflicts 463-537 damage per second.",
[72296]="~~9,750-10,250 Nature and Shadow damage to all enemies within 5 yards.",
[72350]="~2.6 sec cast~Deals 1,000,000 Shadow damage to all enemies and rendering them unable to release spirit or resurrect.",
[72360]="~~A brutal instant attack that deals 18,000 damage.",
[72362]="~~Corrupts targets within the circle, increasing their Shadow damage taken.",
[72363]="~~Corrupts the flesh of nearby enemies, reducing their maximum health by 25% for 8 sec.",
[72368]="M~~4,000 Shadow damage every 3 sec to the target for 12 sec.",
[72369]="M~~6,000 Shadow damage every 3 sec to the target for 12 sec.",
[72371]="~~Saurfang grows 1% larger and deals 1% more damage for each point of Blood Power he has.",
[72378]="~1 sec cast~Blood explodes outward from a random enemy target, inflicting 1 Physical damage to nearby enemies.",
[72385]="~~Boils the blood of an enemy, inflicting 5,000 Physical damage every 3 sec for 15 sec.",
[72405]="~~Knocks back all enemies.",
[72410]="~~Saurfang's melee attacks leech health from the target. Saurfang is healed for many times amount leeched.",
[72420]="~~Summons Terenas Menethil.",
[72422]="M~~A fearful strike lands on the enemy, dealing 60% of the damage of a normal melee swing and reducing the target's chance to dodge by 20% for 5 sec. This strike may not be avoided.",
[72426]="M~~Inflicts an enemy with a sense of impending despair. The target will be stunned and cowering for 6 sec. if not dispelled before 6 sec.",
[72429]="~3 sec cast~Resurrects all nearby fallen allies.",
[72434]="~~A brutal instant attack that deals 26,000 damage.",
[72435]="~~A blood curdling yell rings out, filling the minds of nearby enemy targets with Horror and dealing 2,500 Shadow damage every 1 sec. for 4 sec.",
[72436]="~~Corrupts the flesh of nearby enemies, reducing their maximum health by 50% for 8 sec.",
[72441]="~~Boils the blood of an enemy, inflicting 5,000 Physical damage every 3 sec for 15 sec.",
[72442]="~~Boils the blood of an enemy, inflicting 5,000 Physical damage every 3 sec for 15 sec.",
[72443]="~~Boils the blood of an enemy, inflicting 5,000 Physical damage every 3 sec for 15 sec.",
[72451]="~~Inflicts damage every 3 sec. Damage: 75.",
[72452]="~~A blood curdling yell rings out, filling the minds of nearby enemy targets with Horror and dealing 4,000 Shadow damage every 1 sec. for 4 sec.",
[72453]="M~~A fearful strike lands on the enemy, dealing 100% of the damage of a normal melee swing and reducing the target's chance to dodge by 20% for 5 sec. This strike may not be avoided.",
[72455]="~3 sec cast~Inflicts 1,463-1,537 damage every 2 sec and if the Gas Cloud hits you it will expunge all of the remaining Gaseous Bloat and harm all nearby allies.",
[72457]="~~The Regurgitated Ooze has a surprising effect on the target, slowing its movement speed by 50% and dealing 8,288-8,712 damage every 2 sec for 20 sec.",
[72463]="~~Inflicts damage every 3 sec. Damage: 75.",
[72485]="I~2 sec cast~Deals 11,563-13,437 Shadowfrost damage to all enemies within 10 yards of the target.",
[72486]="I~2 sec cast~Deals 11,563-13,437 Shadowfrost damage to all enemies within 10 yards of the target.",
[72487]="I~2 sec cast~Deals 14,800-17,200 Shadowfrost damage to all enemies within 10 yards of the target.",
[72488]="I~2 sec cast~Deals 8,788-10,212 Shadowfrost damage to an enemy target.",
[72489]="I~2 sec cast~Deals 11,563-13,437 Shadowfrost damage to an enemy target.",
[72490]="~~Strikes an enemy with a cursed blade, dealing 70% of weapon damage to the target and inflicting a lasting malady that negates the next 14,000 healing received.",
[72491]="~~Strikes an enemy with a cursed blade, dealing 70% of weapon damage to the target and inflicting a lasting malady that negates the next 14,000 healing received.",
[72492]="~~Strikes an enemy with a cursed blade, dealing 70% of weapon damage to the target and inflicting a lasting malady that negates the next 20,000 healing received.",
[72493]="~~Inflicts 19,000-21,000 Shadow damage to enemies in front of the attacker.",
[72494]="~~Inflicts 19,000-21,000 Shadow damage to enemies in front of the attacker.",
[72495]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 12,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72496]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 25,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72497]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 25,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72498]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 12,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72499]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 25,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72500]="~4 sec cast~The caster surrenders to dark energies, exploding to deal 25,000 Shadowstorm damage to all enemies within 15 yards, and leaving only skeletal remains behind.",
[72501]="IM~2 sec cast~Inflicts 50,700-53,300 Frost damage to an enemy and reduces its movement speed by 50% for 4 sec.",
[72502]="IM~2 sec cast~Inflicts 58,500-61,500 Frost damage to an enemy and reduces its movement speed by 50% for 4 sec.",
[72503]="M~2 sec cast~Inflicts 9,188-11,812 Shadow damage to an enemy.",
[72504]="M~2 sec cast~Inflicts 11,375-14,625 Shadow damage to an enemy.",
[72505]="~~Inflicts 165,750-174,250 damage shared with nearby targets, knocking them back in all directions!",
[72508]="D~~The diseases from the Mutated Abomination is inflicting damage to nearby players! Damage: 1,950-2,050.",
[72509]="D~~The diseases from the Mutated Abomination is inflicting damage to nearby players! Damage: 1,950-2,050.",
[72510]="D~~The diseases from the Mutated Abomination is inflicting damage to nearby players! Damage: 1,950-2,050.",
[72527]="~~Eats nearby Mutated Slime decreasing the size of the pool, giving you 4 Ooze energy!",
[72551]="~~Inflicts 12,188-12,812 damage and applies Gastric Bloat to the target, increasing damage done by 10% for 100 sec and will cause a Gastric Explosion at 10 stacks inflicting massive damage to nearby allies.",
[72552]="~~Inflicts 12,188-12,812 damage and applies Gastric Bloat to the target, increasing damage done by 10% for 100 sec and will cause a Gastric Explosion at 10 stacks inflicting massive damage to nearby allies.",
[72553]="~~Inflicts 14,625-15,375 damage and applies Gastric Bloat to the target, increasing damage done by 10% for 100 sec and will cause a Gastric Explosion at 10 stacks inflicting massive damage to nearby allies.",
[72595]="~2 sec cast~Returns the target's soul to their body, bringing them back to life.",
[72624]="~~Inflicts 97,500-102,500 damage shared with nearby targets, knocking them back in all directions!",
[72625]="~~Inflicts 243,750-256,250 damage shared with nearby targets, knocking them back in all directions!",
[72671]="~~Inflicts damage every 3 sec. Damage: 75.",
[72672]="~~Inflicts damage every 3 sec. Damage: 75.",
[72679]="~~The target: deals 100% more damage for 15 sec. Stacks up to 99 times.",
[72723]="~~The skin of this creature is highly resistant. Damage from area of effect attacks is reduced by 95% and damage from Diseases is reduced by 70%.",
[72737]="~~Saurfang goes into a frenzy, increasing his attack speed by 30%.",
[72762]="~2 sec cast~Defiles the area under a random target. Any enemies got within this area will be dealt shadow damage and cause the area to grow. Lasts 30s.",
[72769]="~~Saurfang's Blood Beasts catch the scent of blood, reducing all nearby enemies movement speed by 80% and increasing their damage by 300% for 10 sec.",
[72782]="~~Itself: deals 3,200 more damage with each hit. Stacks up to 25 times.",
[72783]="~~Itself: deals 5,280 more damage with each hit. Stacks up to 20 times.",
[72784]="~~Itself: deals 4,800 more damage with each hit. Stacks up to 25 times.",
[72789]="~~Explode violently, inflicting a minimum of 10,000 Fire damage to nearby enemies. Larger balls of flame deal additional damage based on size.",
[72790]="~~Explode violently, inflicting a minimum of 10,000 Fire damage to nearby enemies. Larger balls of flame deal additional damage based on size.",
[72791]="~~Explode violently, inflicting a minimum of 12,000 Fire damage to nearby enemies. Larger balls of flame deal additional damage based on size.",
[72804]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 17,063-17,937 Shadow damage.",
[72805]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 18,038-18,962 Shadow damage.",
[72806]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 19,013-19,987 Shadow damage.",
[72809]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 85,313-89,687 Shadow damage.",
[72810]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 90,188-94,812 Shadow damage.",
[72811]="~1.5 sec cast~Hurls a bolt of dark magic at an enemy, inflicting 95,063-99,937 Shadow damage.",
[72832]="~3 sec cast~Inflicts 1,463-1,537 damage every 2 sec and if the Gas Cloud hits you it will expunge all of the remaining Gaseous Bloat and harm all nearby allies.",
[72833]="~3 sec cast~Inflicts 1,950-2,050 damage every 2 sec and if the Gas Cloud hits you it will expunge all of the remaining Gaseous Bloat and harm all nearby allies.",
[72836]="~3 sec cast~The Volatile Ooze Adhesive bonds the target to the Volatile Ooze, inflicting 6,338-6,662 damage every 1 sec and rooting the target. The Volatile Ooze will move towards the target, exploding for 68,250-71,750 damage, split among all nearby targets.",
[72837]="~3 sec cast~The Volatile Ooze Adhesive bonds the target to the Volatile Ooze, inflicting 6,338-6,662 damage every 1 sec and rooting the target. The Volatile Ooze will move towards the target, exploding for 68,250-71,750 damage, split among all nearby targets.",
[72838]="~3 sec cast~The Volatile Ooze Adhesive bonds the target to the Volatile Ooze, inflicting 7,313-7,687 damage every 1 sec and rooting the target. The Volatile Ooze will move towards the target, exploding for 68,250-71,750 damage, split among all nearby targets.",
[72850]="~4 sec cast~Professor Putricide is rifling through the lab table, searching for a powerful potion!",
[72851]="~30 sec cast~Professor Putricide is rifling through the lab table, searching for a powerful potion!",
[72852]="~30 sec cast~Professor Putricide is rifling through the lab table, searching for a powerful potion!",
[72854]="~~Inflicts damage every 1 sec, the damage is increased every second the Blight remains on you! If you get too near to a friendly target, you will transfer the Plague from you to them. Damage: 200.",
[72855]="~~Inflicts damage every 1 sec, the damage is increased every second the Blight remains on you! If you get too near to a friendly target, you will transfer the Plague from you to them. Damage: 200.",
[72856]="~~Inflicts damage every 1 sec, the damage is increased every second the Blight remains on you! If you get too near to a friendly target, you will transfer the Plague from you to them. Damage: 800.",
[72858]="~~The Gas Cloud is fixated on the player with Gaseous Bloat. If he catches him it will cause him to cast Expunge Gas, inflicting damage to nearby players based on how bloated the player is.",
[72859]="~~The Gas Cloud is fixated on the player with Gaseous Bloat. If he catches him it will cause him to cast Expunge Gas, inflicting damage to nearby players based on how bloated the player is.",
[72860]="~~The Gas Cloud is fixated on the player with Gaseous Bloat. If he catches him it will cause him to cast Expunge Gas, inflicting damage to nearby players based on how bloated the player is.",
[72875]="~~The Regurgitated Ooze has a surprising effect on the target, slowing its movement speed by 50% and dealing 8,288-8,712 damage every 2 sec for 20 sec.",
[72876]="~~The Regurgitated Ooze has a surprising effect on the target, slowing its movement speed by 50% and dealing 9,263-9,737 damage every 2 sec for 20 sec.",
[72905]="M~~Inflicts 8,550-10,450 Frost damage to nearby enemies, reducing their movement speed for 4 sec.",
[72906]="M~~Inflicts 10,800-13,200 Frost damage to nearby enemies, reducing their movement speed for 4 sec.",
[72907]="M~~Inflicts 10,800-13,200 Frost damage to nearby enemies, reducing their movement speed for 4 sec.",
[72908]="M~~Inflicts 14,400-17,600 Frost damage to nearby enemies, reducing their movement speed for 4 sec.",
[72930]="~2 sec cast~Chills a random target, reducing movement speed by 50% and dealing significant Frost damage after 14 sec.",
[72981]="~~An aura of sorrow and despair emanates from the caster, inflicting 4,000 Shadow damage every 2 sec. to nearby enemies.",
[72982]="~~An aura of sorrow and despair emanates from the caster, inflicting 4,000 Shadow damage every 2 sec. to nearby enemies.",
[72983]="~~An aura of sorrow and despair emanates from the caster, inflicting 4,000 Shadow damage every 2 sec. to nearby enemies.",
[73017]="~~Summons Frostmourne Trigger.",
[73019]="~~Inflicts a Vile plague in targeted area, inflicting 4,875-5,125 damage every 2 sec for 6 sec. The plague causes the infected targets to vomit uncontrollably inflicting 3,900-4,100 damage to nearby allies.",
[73020]="~~Inflicts a Vile plague in targeted area, inflicting 6,338-6,662 damage every 2 sec for 6 sec. The plague causes the infected targets to vomit uncontrollably inflicting 3,900-4,100 damage to nearby allies.",
[73022]="D~~The Mutated Infection inflicts 3,900-4,100 damage every 1 sec and reduces healing received by 75% for 12 sec. After the Infection is removed a small ooze is created at the target's location.",
[73023]="D~~The Mutated Infection inflicts 4,875-5,125 damage every 1 sec and reduces healing received by 75% for 12 sec. After the Infection is removed a small ooze is created at the target's location.",
[73031]="~3 sec cast~Violently releases the Gaseous Blight, dealing 63,375-66,625 Shadow damage to all enemy players, releasing the deadly Blight back into the room.",
[73032]="~3 sec cast~Violently releases the Gaseous Blight, dealing 73,125-76,875 Shadow damage to all enemy players, releasing the deadly Blight back into the room.",
[73037]="~4.5 sec cast~Creates force vortices on all nearby enemies, inflicting 5,000 Physical damage and knocking enemies near the target away.",
[73038]="~4 sec cast~Creates force vortices on all nearby enemies, inflicting 5,000 Physical damage and knocking enemies near the target away.",
[73039]="~4 sec cast~Creates force vortices on all nearby enemies, inflicting 5,000 Physical damage and knocking enemies near the target away.",
[73058]="~1 sec cast~Blood explodes outward from a random enemy target, inflicting 1 Physical damage to nearby enemies.",
[73061]="~1.5 sec cast~27,750-32,250 Frost damage to everyone in front of it. Everyone in front of it: attacks 50% slower for 10 sec. Stacks up to 6 times.",
[73062]="~1.5 sec cast~37,000-43,000 Frost damage to everyone in front of it. Everyone in front of it: attacks 50% slower for 10 sec. Stacks up to 6 times.",
[73063]="~1.5 sec cast~37,000-43,000 Frost damage to everyone in front of it. Everyone in front of it: attacks 50% slower for 10 sec. Stacks up to 6 times.",
[73064]="~1.5 sec cast~46,250-53,750 Frost damage to everyone in front of it. Everyone in front of it: attacks 50% slower for 10 sec. Stacks up to 6 times.",
[73070]="M~~Strikes fear into enemies, causing them to flee in terror for up to 4 sec.",
[73117]="~~Increases damage taken from Unbound Plague by 250%.",
[73120]="~4 sec cast~Professor Putricide starts to drink every potion on the table!",
[73121]="~30 sec cast~Professor Putricide starts to drink every potion on the table!",
[73122]="~20 sec cast~Professor Putricide starts to drink every potion on the table!",
[73488]="~2 sec cast~Deals 1,850-2,150 Shadow damage to an enemy target, healing the caster for 10 times the damage dealt.",
[73529]="~~Deals 23,563-26,437 Shadow damage to all enemies within 10 yards, knocking them back.",
[73539]="~0.5 sec cast~Summons Shadow Trap.",
[73576]="~~Deals 14,138-15,862 Shadow damage to all enemies within 10 yards.",
[73581]="~~Summons Spirit Bomb every 1 sec.",
[73654]="~channeled~2,000 Shadow damage every 1 sec to all enemies. Stuns all enemies.",
[73655]="~~Slowly consumes the soul of the target, dealing 2,000 Shadow damage per second.",
[73773]="~~Deals 14,138-15,862 Frost damage to all enemies within 10 yards, knocking them back.",
[73774]="~~Deals 14,138-15,862 Frost damage to all enemies within 10 yards, knocking them back.",
[73775]="~~Deals 28,275-31,725 Frost damage to all enemies within 10 yards, knocking them back.",
[73779]="~2 sec cast~Deals 9,425-10,575 Shadow damage to all enemy players within 50,000 yards. In addition, the targets will take increasing Shadow damage per second. This effect is removed when the target has more than 90% health.",
[73780]="~2 sec cast~Deals 11,782-13,218 Shadow damage to all enemy players within 50,000 yards. In addition, the targets will take increasing Shadow damage per second. This effect is removed when the target has more than 90% health.",
[73781]="~2 sec cast~Deals 17,672-19,828 Shadow damage to all enemy players within 50,000 yards. In addition, the targets will take increasing Shadow damage per second. This effect is removed when the target has more than 90% health.",
[73782]="~2 sec cast~Deals 1,850-2,150 Shadow damage to an enemy target, healing the caster for 10 times the damage dealt.",
[73783]="~2 sec cast~Deals 1,850-2,150 Shadow damage to an enemy target, healing the caster for 10 times the damage dealt.",
[73784]="~2 sec cast~Deals 4,625-5,375 Shadow damage to an enemy target, healing the caster for 10 times the damage dealt.",
[73788]="~0.5 sec cast~Deals 4,713-5,287 Shadow damage in a cone effect in front of the caster. In addition, the targets will take 800 Shadow damage per second for 3 sec.",
[73789]="~0.5 sec cast~Deals 4,713-5,287 Shadow damage in a cone effect in front of the caster. In addition, the targets will take 800 Shadow damage per second for 3 sec.",
[73790]="~0.5 sec cast~Deals 7,540-8,460 Shadow damage in a cone effect in front of the caster. In addition, the targets will take 1,200 Shadow damage per second for 3 sec.",
[73794]="~1.2 sec cast~Sends a wave of force in front of the caster, causing 150% weapon damage in a 20 yard cone.",
[73795]="~1.2 sec cast~Sends a wave of force in front of the caster, causing 150% weapon damage in a 20 yard cone.",
[73796]="~1.2 sec cast~Sends a wave of force in front of the caster, causing 150% weapon damage in a 20 yard cone.",
[73797]="~~Strikes the target for 50% weapon damage and afflicts the target with Soul Reaper. This effect deals 60,000 Shadow damage after 5 sec and increases the caster's haste by 100% for 5 sec.",
[73798]="~~Strikes the target for 50% weapon damage and afflicts the target with Soul Reaper. This effect deals 60,000 Shadow damage after 5 sec and increases the caster's haste by 100% for 5 sec.",
[73799]="~~Strikes the target for 50% weapon damage and afflicts the target with Soul Reaper. This effect deals 70,000 Shadow damage after 5 sec and increases the caster's haste by 100% for 5 sec.",
[73800]="M~0.5 sec cast~Deals 28,275-31,725 Shadow damage to all enemies in a 15 yard cone in front of the caster, silencing them for 5 sec.",
[73801]="M~0.5 sec cast~Deals 28,275-31,725 Shadow damage to all enemies in a 15 yard cone in front of the caster, silencing them for 5 sec.",
[73802]="M~0.5 sec cast~Deals 42,413-47,587 Shadow damage to all enemies in a 15 yard cone in front of the caster, silencing them for 5 sec.",
[73803]="~~Deals 14,138-15,862 Shadow damage to all enemies within 10 yards.",
[73804]="~~Deals 18,850-21,150 Shadow damage to all enemies within 10 yards.",
[73805]="~~Deals 23,563-26,437 Shadow damage to all enemies within 10 yards.",
[73806]="~~Sacrifices the caster, dealing 23,563-26,437 Shadow damage to all enemies within 5 yards.",
[73807]="~~Sacrifices the caster, dealing 28,275-31,725 Shadow damage to all enemies within 5 yards.",
[73808]="~~Sacrifices the caster, dealing 35,100-36,900 Shadow damage to all enemies within 5 yards.",
[73912]="D~~Infests the target with a deadly plague, causing 100,000 Shadow damage every 5 sec for 15 sec. If the target dies while afflicted or the effect ends, this effect will gain an additional stack and jump to a nearby unit. If this effect is dispeled, it will lose a stack and jump to a nearby unit. Whenever this effect jumps, The Lich King's power will increase.",
[73913]="D~~Infests the target with a deadly plague, causing 75,000 Shadow damage every 5 sec for 15 sec. If the target dies while afflicted or the effect ends, this effect will gain an additional stack and jump to a nearby unit. If this effect is dispeled, it will lose a stack and jump to a nearby unit. Whenever this effect jumps, The Lich King's power will increase.",
[73914]="D~~Infests the target with a deadly plague, causing 150,000 Shadow damage every 5 sec for 15 sec. If the target dies while afflicted or the effect ends, this effect will gain an additional stack and jump to a nearby unit. If this effect is dispeled, it will lose a stack and jump to a nearby unit. Whenever this effect jumps, The Lich King's power will increase.",
[74074]="~~The target: deals 2% more damage for 30 sec. Stacks up to 500 times.",
[74086]="~~Kills all enemies.",
[74118]="~~You have the Ooze Variable! You will be targeted with things that also have the Ooze trait alsoyou are unable to harm Gaseous creatures.",
[74119]="~~You have the Gas Variable! You will be targeted with things that also have the Gas trait and are unable to harm Ooze creatures.",
[74270]="~2.5 sec cast~Creates a massive winter storm, dealing 9,425-10,575 Frost damage per second to all surrounding enemies within 45 yards.",
[74271]="~2.5 sec cast~Creates a massive winter storm, dealing 9,425-10,575 Frost damage per second to all surrounding enemies within 45 yards.",
[74272]="~2.5 sec cast~Creates a massive winter storm, dealing 14,138-15,862 Frost damage per second to all surrounding enemies within 45 yards.",
[74295]="~channeled~2,000 Shadow damage every 1 sec to all enemies. Stuns all enemies.",
[74296]="~channeled~2,500 Shadow damage every 1 sec to all enemies. Stuns all enemies.",
[74297]="~channeled~4,000 Shadow damage every 1 sec to all enemies. Stuns all enemies.",
[74318]="~~The target: deals 200% more damage for 15 sec. Stacks up to 99 times.",
[74319]="~~The target: deals 100% more damage for 15 sec. Stacks up to 99 times.",
[74320]="~~The target: deals 500% more damage for 15 sec. Stacks up to 99 times.",
[74325]="~channeled~Attempts to harvest the target's soul, dealing 15,000 Shadow damage per second for 6 sec. If the target is still alive after the channel is completed, the target's soul will be transfered into Frostmourne to be devoured.",
[74326]="~channeled~Attempts to harvest the target's soul, dealing 10,000 Shadow damage per second for 6 sec. If the target is still alive after the channel is completed, the target's soul will be transfered into Frostmourne to be devoured.",
[74327]="~channeled~Attempts to harvest the target's soul, dealing 20,000 Shadow damage per second for 6 sec. If the target is still alive after the channel is completed, the target's soul will be transfered into Frostmourne to be devoured.",
[74361]="~~Summons a Val'kyr Shadowguard.",
[74367]="~~Reduces an enemy's armor by 20% for 30 sec. Effect stacks up to 5 times.",
[74384]="~1.5 sec cast~Roars at nearby enemies, paralyzing them with terror for 4 sec.",
[74392]="~2.5 sec cast~Inflicts 5,688-7,312 Fire damage to nearby enemies.",
[74393]="~2.5 sec cast~Inflicts 6,563-8,437 Fire damage to nearby enemies.",
[74394]="I~2 sec cast~Inflicts 8,483-9,517 Fire damage to an enemy.",
[74395]="I~2 sec cast~Inflicts 9,897-11,103 Fire damage to an enemy.",
[74398]="~~Summons Onyx Flamecaller.",
[74403]="~2 sec cast~Inflicts 24,500-31,500 Fire damage to enemies in a cone in front of the caster.",
[74404]="~2 sec cast~Inflicts 33,687-43,312 Fire damage to enemies in a cone in front of the caster.",
[74452]="~1 sec cast~Conjures spheres of fiery energy to engulf enemies in a blazing conflagration.",
[74453]="~~Marks a target for fiery conflagration.",
[74502]="~~Brands an enemy target, siphoning power from the target and any allies within 12 yards of the target. This effect occurs every 2 sec, and reduces affected enemies' damage by 2% per application, while increasing the caster's damage accordingly.",
[74507]="~~Siphons power from those marked with Enervating Brand to increase damage dealt by 2% per application.",
[74509]="~1 sec cast~Knocks all nearby enemies back a great distance, dealing 4,163-4,837 Fire damage and stunning them for 3 sec.",
[74524]="~~Inflicts 75% weapon damage to an enemy and its nearest allies, affecting up to 10 targets.",
[74525]="~2 sec cast~Inflicts 17,500-22,500 Fire damage to enemies in a cone in front of the caster.",
[74526]="~2 sec cast~Inflicts 26,250-33,750 Fire damage to enemies in a cone in front of the caster.",
[74527]="~2 sec cast~Inflicts 26,250-33,750 Fire damage to enemies in a cone in front of the caster.",
[74528]="~2 sec cast~Inflicts 39,375-50,625 Fire damage to enemies in a cone in front of the caster.",
[74531]="~~A sweeping tail strike hits all enemies behind the caster, inflicting 3,063-3,937 damage and stunning them for 2 sec.",
[74562]="M~~Engulfs an enemy target in flame, dealing 4,000 Fire damage every 2 sec. Every time Fiery Combustion deals damage, it generates a Mark of Combustion charge on the target. When Combustion fades or is dispelled, it unleashes a patch of fire proportional in size to the number of charges present at the time. Either curse or magic removal may cleanse this affliction.",
[74718]="~~4,713-5,287 Fire damage to all enemies within 3 yards every 1 sec.",
[74768]="~channeled~13,875-16,125 Shadow damage to all enemies every 0.3 sec.",
[74792]="M~~Engulfs an enemy target in dark energy, dealing 4,000 Shadow damage every 2 sec. Every time Soul Consumption deals damage, it generates a Mark of Consumption charge on the target. When Consumption fades or is dispelled, it unleashes a dark explosion proportional to the number of charges present at the time. Either curse or magic removal may cleanse this affliction.",
[74806]="~2 sec cast~Inflicts 17,500-22,500 Shadow damage to enemies in a cone in front of the caster.",
[74807]="~~",
[74808]="~2.5 sec cast~Phases the caster into the Twilight realm, leaving behind a large rift.",
[75063]="~2.5 sec cast~Phases the caster, allowing him to exist and act simultaneously in both the material and Twilight realms.",
[75125]="~channeled~Rapidly twirling blades deal 70% of weapon damage to enemies in front of the attacker every 0.5 sec for 4 sec.",
[75476]="~~The caster radiates twilight energy, inflicting 3,000 Shadow damage every 2 sec. to nearby enemies.",
[75509]="~~Recovers vitality when left unmolested.",
[75885]="~~3,700-4,300 Fire damage to all enemies within 15 yards every 2 sec.",
[75954]="~2 sec cast~Inflicts 26,250-33,750 Shadow damage to enemies in a cone in front of the caster.",
[75955]="~2 sec cast~Inflicts 26,250-33,750 Shadow damage to enemies in a cone in front of the caster.",
[75956]="~2 sec cast~Inflicts 39,375-50,625 Shadow damage to enemies in a cone in front of the caster.",
[78722]="E~~Decreases the time between your attacks by 150% for 10 sec.",
[78861]="~~27,000-33,000 Shadow damage to all enemies within 10 yards every 0.5 sec.",
}
-- place~boss = creatures: "=" boss or "+" add, ID~name~level~type~health for each difficulty
-- and below each its spells: IDs for each difficulty~when~at whom~H heroic only, N normal only
shared.journal = {
["Ragefire Chasm~Oggleflint"]=[[
=11517~Oggleflint~16~Humanoid~1424
40505~first after 2-6 sec, then every 8-13 sec~the tank~
]],
["Ragefire Chasm~Taragaman the Hungerer"]=[[
=11520~Taragaman the Hungerer~16~Humanoid~1869
18072~first after 3-5 sec, then every 10 sec~the tank~
11970~first after 7-12 sec, then every 10-20 sec~~
]],
["Ragefire Chasm~Jergosh the Invoker"]=[[
=11518~Jergosh the Invoker~16~Humanoid~1382
18267~at the start, then every 30 sec~the tank~
20800~first after 3 sec, then every 10-20 sec~the tank~
]],
["Ragefire Chasm~Bazzalan"]=[[
=11519~Bazzalan~16~Humanoid~1513
2818~every 2 sec~the tank~
14873~first after 3 sec, then every 6 sec~the tank~
]],
["Deadmines~Rhahk'Zor"]=[[
=644~Rhahk'Zor~19~Humanoid~4490
6304~first after 1-8.5 sec, then every 11-17 sec~the tank~
]],
["Deadmines~Sneed"]=[[
=643~Sneed~20~Humanoid~2420
6713~first after 1-7 sec, then every 20-25 sec~the tank~
]],
["Deadmines~Gilnid"]=[[
=1763~Gilnid~20~Humanoid~2904
5213~first after 1-6 sec, then every 15-25 sec~the tank~
]],
["Deadmines~Mr. Smite"]=[[
=646~Mr. Smite~20~Humanoid~3872
6432~at 67% health~~
6435~below 33% health, every 6 sec~the tank~
]],
["Deadmines~Cookie"]=[[
=645~Cookie~20~Humanoid~2904
6306~first after 1-7 sec, then every 20-25 sec~~
5174~first after 10-12 sec, then every 15-25 sec~~
]],
["Deadmines~Captain Greenskin"]=[[
=647~Captain Greenskin~20~Humanoid~2904
40505~first after 1-7 sec, then every 10-15 sec~the tank~
5208~first after 10-12 sec, then every 25-35 sec~a random player~
]],
["Deadmines~Edwin VanCleef"]=[[
=639~Edwin VanCleef~20~Humanoid~3872
5200~at 50% health~~
]],
["Wailing Caverns~Lady Anacondra"]=[[
=3671~Lady Anacondra~20~Humanoid~2165
9532~at the start, then every 2.5-4 sec~the tank~
8040~first after 8-11 sec, then every 10-20 sec~a random player~
5187~every 12-18 sec~~
8148~first after 1-3 sec, then every 40 sec~~
]],
["Wailing Caverns~Lord Cobrahn"]=[[
=3669~Lord Cobrahn~20~Humanoid~2165
9532~every 2.5-4 sec~the tank~
8040~every 10-20 sec~a random player~
5187~every 12-18 sec~~
7965~at 30% health~~
3616~at 30% health~~
]],
["Wailing Caverns~Kresh"]=[[
=3653~Kresh~20~Beast~1452
]],
["Wailing Caverns~Lord Pythas"]=[[
=3670~Lord Pythas~20~Humanoid~2165
9532~at the start, then every 2.5-4 sec~the tank~
8040~first after 8-11 sec, then every 10-20 sec~a random player~
5187~every 12-18 sec~~
8147~first after 6-9 sec, then every 20-25 sec~~
]],
["Wailing Caverns~Skum"]=[[
=3674~Skum~20~Beast~3630
6254~first after 1-2 sec, then every 4-8 sec~the tank~
]],
["Wailing Caverns~Lord Serpentis"]=[[
=3673~Lord Serpentis~20~Humanoid~2598
9532~at the start, then every 2.5-4 sec~the tank~
8040~first after 8-11 sec, then every 10-20 sec~a random player~
6778~every 12-18 sec~~
]],
["Wailing Caverns~Verdan the Everliving"]=[[
=5775~Verdan the Everliving~20~Elemental~3872
8142~first after 3-5 sec, then every 10-13 sec~~
]],
["Wailing Caverns~Mutanus the Devourer"]=[[
=3654~Mutanus the Devourer~20~Humanoid~3872
7967~first after 11-15 sec, then every 32.5-34 sec~a random player~
7399~first after 8-11 sec, then every 18-25 sec~the tank~
8150~first after 5-6 sec, then every 15-20 sec~~
]],
["Shadowfang Keep~Rethilgore"]=[[
=3914~Rethilgore~20~Humanoid~1936
7295~first after 4-8 sec, then every 11-16 sec~a random player~
]],
["Shadowfang Keep~Razorclaw the Butcher"]=[[
=3886~Razorclaw the Butcher~20~Humanoid~1936
7485~first after 4-8 sec, then every 11-16 sec~a random player~
]],
["Shadowfang Keep~Baron Silverlaine"]=[[
=3887~Baron Silverlaine~20~Undead~2420
7068~first after 2-8 sec, then every 11-15 sec~the tank~
]],
["Shadowfang Keep~Commander Springvale"]=[[
=4278~Commander Springvale~20~Undead~2165
5588~first after 4-8 sec, then every 15-21 sec~the tank~
1026~below 60% health, every 10 sec~~
33581~below 30% health, every 30 sec~~
]],
["Shadowfang Keep~Odo the Blindwatcher"]=[[
=4279~Odo the Blindwatcher~21~Humanoid~2605
7481~at 70% health~~
]],
["Shadowfang Keep~Fenrus the Devourer"]=[[
=4274~Fenrus the Devourer~21~Beast~2605
7125~first after 1-7 sec, then every 22-45 sec~a random player~
]],
["Shadowfang Keep~Wolf Master Nandos"]=[[
=3927~Wolf Master Nandos~21~Humanoid~3126
7489~first after 5 sec, then every 75 sec~~
7487~first after 30 sec, then every 75 sec~~
]],
["Shadowfang Keep~Archmage Arugal"]=[[
=4275~Archmage Arugal~21~Humanoid~4640
7588~at the start, then every 3-3.5 sec~the tank~
7803~first after 7-16 sec, then every 25-27.5 sec~~
7621~first after 7-16 sec, then every 25-27.5 sec~a random player~
7136~~~
]],
["Shadowfang Keep~Apothecary Hummel"]=[[
=36296~Apothecary Hummel~82~Humanoid~269620
68607~every 3.5 sec~the tank~
68821~every 25 sec~~
68614~follows from another spell~~
68798~follows from another spell~~
]],
["Gnomeregan~Viscous Fallout"]=[[
=7079~Viscous Fallout~28~Elemental~2559
21687~first after 4-12 sec, then every 16-21 sec~~
10341~after 1-2 sec~~
9459~first after 2-9 sec, then every 11-14 sec~~
]],
["Gnomeregan~Grubbis"]=[[
=7361~Grubbis~28~Humanoid~4265
1604~~~
]],
["Gnomeregan~Electrocutioner 6000"]=[[
=6235~Electrocutioner 6000~28~Mechanical~4265
11084~first after 17 sec, then every 21 sec~a random player~
11082~first after 10 sec, then every 21 sec~the tank~
11085~first after 3 sec, then every 21 sec~the tank~
]],
["Gnomeregan~Crowd Pummeler 9-60"]=[[
=6229~Crowd Pummeler 9-60~28~Mechanical~4265
10887~first after 11 sec, then every 14-17 sec~the tank~
5568~first after 6-8 sec, then every 15 sec~~
8374~first after 3-5 sec, then every 8-12 sec~the tank~
]],
["Gnomeregan~Mekgineer Thermaplugg"]=[[
=7800~Mekgineer Thermaplugg~28~Mechanical~6824
10101~first after 3 sec, then every 13-14 sec~the tank~
11511~first after 10 sec, then every 20 sec~~
]],
["The Stockade~Targorr the Dread"]=[[
=1696~Targorr the Dread~24~Humanoid~1953
8599~at 30% health~~
]],
["The Stockade~Kam Deepfury"]=[[
=1666~Kam Deepfury~25~Humanoid~2097
7164~at the start~~
8242~first after 2-8 sec, then every 10-16 sec~the tank~
3419~first after 5-12 sec, then every 15-25 sec~~
]],
["The Stockade~Hamhock"]=[[
=1717~Hamhock~25~Humanoid~1830
421~at the start, then every 4-7 sec~the tank~
6742~every 10 sec~~
]],
["The Stockade~Bazil Thredd"]=[[
=1716~Bazil Thredd~25~Humanoid~2097
7964~first after 8-10.5 sec, then every 15-26 sec~~
9128~first after 1-3 sec, then every 30 sec~~
]],
["The Stockade~Dextren Ward"]=[[
=1663~Dextren Ward~25~Humanoid~2097
19134~first after 7-9.5 sec, then every 14-22.5 sec~the tank~
11976~first after 3-4 sec, then every 4-6 sec~the tank~
]],
["Razorfen Kraul~Roogug"]=[[
=6168~Roogug~26~Humanoid~1953
9532~at the start, then every 3 sec~the tank~
]],
["Razorfen Kraul~Aggem Thorncurse"]=[[
=4424~Aggem Thorncurse~27~Humanoid~3450
8286~at the start, then every 30 sec~~
]],
["Razorfen Kraul~Death Speaker Jargba"]=[[
=4428~Death Speaker Jargba~27~Humanoid~3450
9613~at the start, then every 3-3.5 sec~the tank~
14515~first after 5-12 sec, then every 30 sec~a random player~
]],
["Razorfen Kraul~Overlord Ramtusk"]=[[
=4420~Overlord Ramtusk~27~Humanoid~5600
9128~first after 2 sec, then every 30 sec~~
15548~first after 4 sec, then every 10-15 sec~~
]],
["Razorfen Kraul~Charlga Razorflank"]=[[
=4421~Charlga Razorflank~27~Humanoid~6900
8292~first after up to 4 sec, then every 3-8 sec~the tank~
8361~first after 9-12 sec, then every 15-20 sec~~
6077~first after 9-12 sec, then every 15-20 sec~~
8358~~~
]],
["Razorfen Kraul~Agathelos the Raging"]=[[
=4422~Agathelos the Raging~27~Beast~6400
8285~first after 5 sec, then every 14 sec~~
8555~first after 2-8 sec, then every 7-9 sec~the tank~
30485~at 25% health~~
]],
["Blackfathom Deeps~Ghamoo-ra"]=[[
=4887~Ghamoo-ra~23~Beast~3630
5568~first after 3-6 sec, then every 7-12 sec~~
]],
["Blackfathom Deeps~Lady Sarevess"]=[[
=4831~Lady Sarevess~23~Humanoid~4264
6660~at the start, then every 2-3 sec~the tank~
8435~first after 3-5 sec, then every 9-15 sec~the tank~
865~every 15-27 sec~~
246~first after 7-9 sec, then every 9-13 sec~a random player~
]],
["Blackfathom Deeps~Gelihast"]=[[
=6243~Gelihast~24~Humanoid~3906
6533~first after 3-6 sec, then every 5-9 sec~a random player~
]],
["Blackfathom Deeps~Lorgus Jett"]=[[
=12902~Lorgus Jett~24~Humanoid~1713
12167~at the start, then every 3-3.5 sec~the tank~
]],
["Blackfathom Deeps~Old Serra'kis"]=[[
=4830~Old Serra'kis~24~Beast~3255
]],
["Blackfathom Deeps~Twilight Lord Kelris"]=[[
=4832~Twilight Lord Kelris~24~Humanoid~4568
8399~first after 5-11 sec, then every 16-23.5 sec~a random player~
15587~first after 1-4 sec, then every 5-8 sec~the tank~
]],
["Blackfathom Deeps~Aku'mai"]=[[
=4829~Aku'mai~24~~6510
3815~first after 2-5 sec, then every 20-33.5 sec~~
3490~first after 5-11 sec, then every 16-23.5 sec~~
]],
["Scarlet Monastery~Interrogator Vishas"]=[[
=3983~Interrogator Vishas~32~Humanoid~5328
2767~first after 3-7 sec, then every 8-14 sec~a random player~
]],
["Scarlet Monastery~Bloodmage Thalnos"]=[[
=4543~Bloodmage Thalnos~32~Undead~7104
9613~at the start, then every 3-4 sec~the tank~
8814~first after 7 sec, then every 20 sec~a random player~
8053~first after 3-6 sec, then every 20 sec~a random player~
12470~first after 12 sec, then every 20 sec~~
+14693~Scorn~34~Undead~7736
15531~every 20 sec~~
8398~first after 8 sec, then every 20 sec~~
17313~first after 3-4 sec, then every 20 sec~a random player~
28873~first after 10-12 sec, then every 20 sec~the tank~
]],
["Scarlet Monastery~Houndmaster Loksey"]=[[
=3974~Houndmaster Loksey~34~Humanoid~7736
6742~first after 5 sec, then every 20 sec~~
]],
["Scarlet Monastery~Arcanist Doan"]=[[
=6487~Arcanist Doan~35~Humanoid~8118
9433~first after 3-7 sec, then every 6-10 sec~~
8988~first after 8-9 sec, then every 15-25 sec~~
13323~first after 3-9 sec, then every 15-25 sec~a random player~
9438~at 50% health~~
9435~at 50% health~~
]],
["Scarlet Monastery~Herod"]=[[
=3975~Herod~37~Humanoid~10688
15496~first after 3-7 sec, then every 6-10 sec~the tank~
8989~first after 15 sec, then every 30-40 sec~~
8269~at 50% health~~
]],
["Scarlet Monastery~High Inquisitor Fairbanks"]=[[
=4542~High Inquisitor Fairbanks~40~Undead~6130
8282~first after 7-11 sec, then every 30-40 sec~a random player~
15090~first after 6-11 sec, then every 15-20 sec~~
11647~first after up to 3 sec, then every 20 sec~~
12039~first after 10-15 sec, then every 20 sec~~
]],
["Scarlet Monastery~High Inquisitor Whitemane"]=[[
=3977~High Inquisitor Whitemane~40~Humanoid~4904
9481~every 2.5-4 sec~the tank~
22187~every 5-10 sec~~
14515~every 20-30 sec~a random player~
12039~every 5-15 sec~~
9256~at 50% health~~
]],
["Scarlet Monastery~Headless Horseman"]=[[
=23682~Headless Horseman~80~~126000
42587~every 8 sec~the tank~
43116~every 15 sec~~
42405~every 1 sec~~
42380~every 12.5 sec~a random player~
48149~every 12.5 sec~~
42552~every 15 sec~~
42556~~~
42403~~~
43105~~~
]],
["Razorfen Downs~Tuten'kash"]=[[
=7355~Tuten'kash~37~Undead~10688
12255~first after 7-12 sec, then every 30-45 sec~~
12252~first after 3-5 sec, then every 20 sec~the tank~
]],
["Razorfen Downs~Mordresh Fire Eye"]=[[
=7357~Mordresh Fire Eye~37~Undead~7760
12466~at the start, then every 3-3.5 sec~the tank~
12470~every 10-16 sec~~
]],
["Razorfen Downs~Glutton"]=[[
=8567~Glutton~37~Undead~10688
12795~at 20% health~~
]],
["Razorfen Downs~Amnennar the Coldbringer"]=[[
=7358~Amnennar the Coldbringer~37~Undead~8744
13009~first after 8-10 sec, then every 10-16 sec~the tank~
15530~at the start, then every 3-4 sec~the tank~
15531~every 13-21 sec~~
12642~at 55% health~~
]],
["Maraudon~Noxxion"]=[[
=13282~Noxxion~46~Elemental~13433
21687~first after 4-8 sec, then every 13 sec~~
10966~first after 9-14 sec, then every 13 sec~the tank~
21707~at 50% health~~
]],
["Maraudon~Razorlash"]=[[
=12258~Razorlash~46~Elemental~12474
40504~first after 3-7 sec, then every 7-11 sec~the tank~
]],
["Maraudon~Lord Vyletongue"]=[[
=12236~Lord Vyletongue~44~Demon~13365
16100~at the start, then every 2 sec~the tank~
21390~first after 3-7 sec, then every 7-11 sec~the tank~
21655~every 15 sec~~
7964~first after 13 sec, then every 15 sec~~
]],
["Maraudon~Celebras the Cursed"]=[[
=12225~Celebras the Cursed~46~Humanoid~12280
21807~at the start, then every 2.5-3.5 sec~the tank~
21793~first after 3-12 sec, then every 27-41 sec~~
21968~first after 10-15 sec, then every 25-45 sec~~
12747~first after 4-14 sec, then every 15 sec~a random player~
]],
["Maraudon~Landslide"]=[[
=12203~Landslide~48~Giant~14434
21808~first after 12-17 sec, then every 25-35 sec~~
10101~first after 3-12 sec, then every 12-15 sec~the tank~
5568~first after 3-7 sec, then every 8-15 sec~~
]],
["Maraudon~Tinkerer Gizlock"]=[[
=13601~Tinkerer Gizlock~48~Humanoid~16496
16100~at the start, then every 2 sec~the tank~
9143~first after 6-9 sec, then every 12-15 sec~a random player~
29419~first after 10-13 sec, then every 15-20 sec~a random player~
21833~first after 14-20 sec, then every 25-32 sec~~
]],
["Maraudon~Rotgrip"]=[[
=13596~Rotgrip~48~Beast~14434
16495~every 9-14 sec~the tank~
]],
["Maraudon~Princess Theradras"]=[[
=12201~Princess Theradras~48~Elemental~20620
21832~first after 2-7 sec, then every 16-19 sec~a random player~
21909~first after 15 sec, then every 30 sec~~
21869~first after 10 sec, then every 20 sec~~
]],
["Uldaman~Revelosh"]=[[
=6910~Revelosh~39~Humanoid~3540
15801~at the start, then every 3-4 sec~the tank~
16006~first after 6-10 sec, then every 10-15 sec~a random player~
]],
["Uldaman~Baelog"]=[[
=6906~Baelog~39~Humanoid~4377
15620~at the start, then every 2.5-4 sec~the tank~
14516~first after 4-7 sec, then every 9-13 sec~the tank~
]],
["Uldaman~Ironaya"]=[[
=7228~Ironaya~39~~14590
8374~first after 7-9 sec, then every 6-10 sec~the tank~
10101~first after 14-18 sec, then every 20 sec~the tank~
11876~first after 12 sec, then every 17 sec~~
]],
["Uldaman~Ancient Stone Keeper"]=[[
=7206~Ancient Stone Keeper~40~Elemental~7620
10132~first after 5 sec, then every 20 sec~a random player~
]],
["Uldaman~Galgann Firehammer"]=[[
=7291~Galgann Firehammer~40~Humanoid~11034
9482~first after 5 sec, then every 20 sec~a random player~
11969~first after 10 sec, then every 20 sec~~
3356~first after 15 sec, then every 20 sec~a random player~
8053~every 20 sec~a random player~
]],
["Uldaman~Grimlok"]=[[
=4854~Grimlok~40~Humanoid~6130
9532~at the start, then every 3-4 sec~the tank~
8292~first after 5-10 sec, then every 20 sec~a random player~
11892~first after 5-15 sec, then every 25-40 sec~a random player~
8143~first after up to 10 sec, then every 20 sec~~
6742~at 40% health~~
]],
["Uldaman~Archaedas"]=[[
=2748~Archaedas~40~Giant~22860
10252~at 70% health~~
10258~at 40% health~~
10259~every 10 sec~~
6524~first after up to 10 sec, then every 14-20 sec~~
]],
["Sunken Temple~Atal'alarion"]=[[
=8580~Atal'alarion~49~Humanoid~16035
12887~first after 3-8 sec, then every 11-14 sec~the tank~
6524~first after 10-12 sec, then every 15 sec~~
]],
["Sunken Temple~Dreamscythe"]=[[
=5721~Dreamscythe~50~Dragonkin~11075
12882~first after 8-15 sec, then every 18-30 sec~the tank~
12884~first after 1-11 sec, then every 8-18 sec~the tank~
]],
["Sunken Temple~Weaver"]=[[
=5720~Weaver~50~Dragonkin~11075
12882~first after 8-15 sec, then every 18-30 sec~the tank~
12884~first after 1-11 sec, then every 8-18 sec~the tank~
]],
["Sunken Temple~Jammal'an the Prophet"]=[[
=5710~Jammal'an the Prophet~50~Humanoid~8860
8376~first after 4-10 sec, then every 30 sec~~
12468~first after 2-8 sec, then every 13-18 sec~a random player~
12492~every 7-11 sec~~
12479~first after 12 sec, then every 40 sec~a random player~
]],
["Sunken Temple~Morphaz"]=[[
=5719~Morphaz~50~Dragonkin~11075
12882~first after 8-15 sec, then every 18-30 sec~the tank~
12884~first after 1-11 sec, then every 8-18 sec~the tank~
]],
["Sunken Temple~Hazzas"]=[[
=5722~Hazzas~50~Dragonkin~11075
12882~first after 8-15 sec, then every 18-30 sec~the tank~
12884~first after 1-11 sec, then every 8-18 sec~the tank~
]],
["Sunken Temple~Avatar of Hakkar"]=[[
=8443~Avatar of Hakkar~49-50~~13290
6607~first after 4-7 sec, then every 11-20 sec~the tank~
12889~first after 6-14 sec, then every 14-22 sec~~
12888~first after 14-21 sec, then every 25-40 sec~a random player~
]],
["Sunken Temple~Shade of Eranikus"]=[[
=5709~Shade of Eranikus~50~Dragonkin~28795
11876~first after 14-20 sec, then every 20-30 sec~~
12890~first after 7-14 sec, then every 20-26 sec~a random player~
12884~first after 1-11 sec, then every 8-18 sec~the tank~
]],
["Zul'Farrak~Hydromancer Velratha"]=[[
=7795~Hydromancer Velratha~46~Humanoid~4029
10180~at the start, then every 3-4 sec~the tank~
12491~every 8-11 sec~~
]],
["Zul'Farrak~Gahz'rilla"]=[[
=7273~Gahz'rilla~46~~19190
11131~first after 3-7 sec, then every 7-13 sec~a random player~
11836~first after up to 16 sec, then every 15-25 sec~a random player~
11902~first after 10-16 sec, then every 25-35 sec~~
]],
["Zul'Farrak~Antu'sul"]=[[
=8127~Antu'sul~46~Humanoid~12280
8376~first after 5 sec, then every 17 sec~~
11899~first after 13 sec, then every 17 sec~~
11894~at 75% health~~
16006~first after 5 sec, then every 12-14 sec~a random player~
15501~first after 3 sec, then every 9-11 sec~the tank~
11895~at 20% health~~
]],
["Zul'Farrak~Theka the Martyr"]=[[
=7272~Theka the Martyr~46~Undead~9595
8600~first after 1-5 sec, then every 8-14 sec~a random player~
11089~at 30% health~~
]],
["Zul'Farrak~Witch Doctor Zum'rah"]=[[
=7271~Witch Doctor Zum'rah~46~Humanoid~10745
15245~first after 5-8 sec, then every 12-16 sec~~
12739~at the start, then every 3-4 sec~the tank~
11086~first after 2-5 sec, then every 30-36 sec~~
12491~below 70% health, every 10-20 sec~~
]],
["Zul'Farrak~Nekrum Gutchewer"]=[[
=7796~Nekrum Gutchewer~45~Undead~5544
8600~first after up to 20 sec, then every 30-60 sec~a random player~
26141~first after up to 16 sec, then every 12-20 sec~the tank~
19471~at the start~~
]],
["Zul'Farrak~Shadowpriest Sezz'ziz"]=[[
=7275~Shadowpriest Sezz'ziz~46~Humanoid~7675
12039~~~
8362~~~
13704~~the tank~
15537~~the tank~
]],
["Zul'Farrak~Chief Ukorz Sandscalp"]=[[
=7267~Chief Ukorz Sandscalp~46~Humanoid~13433
15496~first after 3-8 sec, then every 7-11 sec~the tank~
8269~at 30% health~~
7366~at the start~~
]],
["Blackrock Depths~High Interrogator Gerstahn"]=[[
=9018~High Interrogator Gerstahn~52~Humanoid~9485
14032~first after 4 sec, then every 7 sec~a random player~
14033~first after 14 sec, then every 10 sec~a random player~
13704~first after 32 sec, then every 30 sec~the tank~
12040~first after 8 sec, then every 25 sec~~
]],
["Blackrock Depths~Lord Roccor"]=[[
=9025~Lord Roccor~51~Elemental~11460
13729~first after 8 sec, then every 8-18 sec~the tank~
13728~first after 7 sec, then every 12 sec~a random player~
6524~first after 10-13 sec, then every 11-14 sec~~
]],
["Blackrock Depths~Houndmaster Grebmar"]=[[
=9319~Houndmaster Grebmar~52~Humanoid~10670
13730~first after 7-9 sec, then every 22-24 sec~~
15615~every 12-14 sec~~
21049~at 30% health~~
]],
["Blackrock Depths~Theldren and his team"]=[[
=16059~Theldren~60~Humanoid~10682
27577~every 7 sec~the tank~
27584~first after 12-14 sec, then every 25-27 sec~the tank~
27580~first after 5-7 sec, then every 8-10 sec~the tank~
19134~first after 9 sec, then every 17 sec~~
27579~first after 6 sec, then every 37 sec~~
]],
["Blackrock Depths~Pyromancer Loregrain"]=[[
=9024~Pyromancer Loregrain~52~Humanoid~8300
15616~first after 9 sec, then every 8-21 sec~a random player~
15095~first after 6 sec, then every 8-12 sec~a random player~
15038~first after 2 sec, then every 25 sec~~
15041~first after 2-7 sec, then every 30-45 sec~~
]],
["Blackrock Depths~Lord Incendius"]=[[
=9017~Lord Incendius~53~Elemental~15944
26977~first after 16 sec, then every 22 sec~~
13900~first after 9 sec, then every 9-13 sec~the tank~
13899~first after 6 sec, then every 8 sec~the tank~
14099~first after 12 sec, then every 22 sec~the tank~
]],
["Blackrock Depths~Warder Stilgiss"]=[[
=9041~Warder Stilgiss~54~Humanoid~8104
12675~at the start, then every 2.5-4 sec~the tank~
12674~every 14-18 sec~~
15044~first after 3-4 sec, then every 65-70 sec~~
]],
["Blackrock Depths~Fineous Darkvire"]=[[
=9056~Fineous Darkvire~53~Humanoid~13734
15493~at 60% health~~
13953~first after 3 sec, then every 6-8.5 sec~the tank~
11978~every 7 sec~~
15346~at 20% health~~
8258~at the start~~
]],
["Blackrock Depths~Bael'Gar"]=[[
=9016~Bael'Gar~52~Giant~23710
13880~first after 8 sec, then every 10-14 sec~the tank~
13895~at 82% health~a random player~
]],
["Blackrock Depths~General Angerforge"]=[[
=9033~General Angerforge~55~Humanoid~20912
14099~first after 8 sec, then every 18 sec~the tank~
9080~first after 12 sec, then every 15 sec~the tank~
20691~first after 16 sec, then every 9 sec~the tank~
]],
["Blackrock Depths~Golem Lord Argelmach"]=[[
=8983~Golem Lord Argelmach~55~Humanoid~12546
15305~every 15 sec~the tank~
15605~every 7 sec~the tank~
15507~at the start~~
]],
["Blackrock Depths~Hurley Blackbreath"]=[[
=9537~Hurley Blackbreath~55~Humanoid~13070
14872~below 30% health, every 30-45 sec~~
9573~every 10-15 sec~~
26211~first after 5-6 sec, then every 10-14 sec~the tank~
16856~first after 5-8 sec, then every 8-13 sec~the tank~
]],
["Blackrock Depths~Phalanx"]=[[
=9502~Phalanx~55~Elemental~18298
15588~after 12 sec~~
14099~after 15 sec~the tank~
15285~~~
]],
["Blackrock Depths~Ribbly Screwspigot"]=[[
=9543~Ribbly Screwspigot~53~Humanoid~7359
12540~first after 3 sec, then every 10 sec~the tank~
9080~at the start, then every 5 sec~the tank~
]],
["Blackrock Depths~Plugger Spazzring"]=[[
=9499~Plugger Spazzring~55~Humanoid~10455
13338~first after 3-5 sec, then every 15-18 sec~the tank~
12742~first after 5-7 sec, then every 12-15 sec~the tank~
12739~first after 1-2 sec, then every 3-4 sec~the tank~
13787~every 10 sec~~
]],
["Blackrock Depths~Ambassador Flamelash"]=[[
=9156~Ambassador Flamelash~55~Humanoid~26140
13342~first after 2 sec, then every 7 sec~the tank~
+9178~Burning Spirit~30~Elemental~1003
14744~~~
]],
["Blackrock Depths~The Seven"]=[[
=9034~Hate'rel~55~Undead~9410
15232~at the start, then every 3.5-5 sec~the tank~
15580~every 5-7 sec~the tank~
=9035~Anger'rel~55~Undead~11763
15580~every 5-7 sec~the tank~
11971~first after 2-4 sec, then every 6-9 sec~the tank~
12169~first after 11-15 sec, then every 10-15 sec~~
15062~first after 1-3 sec, then every 20-26 sec~~
=9036~Vile'rel~56~Undead~9716
15587~at the start, then every 3.5-5 sec~the tank~
11974~first after 20-30 sec, then every 1-2 min~~
15585~every 15-20 sec~~
15586~below 50% health, every 16-20 sec~~
=9037~Gloom'rel~56~Undead~12146
=9038~Seeth'rel~56~Undead~9716
12675~at the start, then every 3.5-5 sec~the tank~
15244~first after 9-14 sec, then every 19-24 sec~~
12674~every 20-23 sec~~
15044~first after 3-5 sec, then every 64-75 sec~~
=9039~Doom'rel~56~Undead~12954
15245~first after 10 sec, then every 12 sec~the tank~
12742~first after 18 sec, then every 25 sec~a random player~
12493~first after 5 sec, then every 45 sec~the tank~
13787~first after 16 sec, then every 5 min~~
15092~at 51% health~the tank~
=9040~Dope'rel~56~Undead~12146
15581~every 5-7 sec~the tank~
15583~first after 2-4 sec, then every 14-16 sec~the tank~
12540~first after 8-10 sec, then every 9-15 sec~a random player~
15087~at the start, then every 25-35 sec~~
15582~first after 3-7 sec, then every 5-9 sec~the tank~
]],
["Blackrock Depths~Magmus"]=[[
=9938~Magmus~56~Giant~24291
15593~every 8-12 sec~the tank~
15668~every 4-8 sec~the tank~
]],
["Blackrock Depths~Emperor Dagran Thaurissan"]=[[
=9019~Emperor Dagran Thaurissan~56~Humanoid~24291
17492~every 4-7 sec~a random player~
15636~first after 10-12 sec, then every 23-27 sec~~
]],
["Blackrock Depths~Gorosh the Dervish"]=[[
=9027~Gorosh the Dervish~52~Humanoid~14226
15589~after 2.5 sec~the tank~
15708~first after 4.5 sec, then every 20-24 sec~the tank~
21049~first after 6 sec, then every 28-32 sec~~
]],
["Blackrock Depths~Grizzle"]=[[
=9028~Grizzle~52~Humanoid~21339
6524~after 2 sec~the tank~
8269~first after 3 sec, then every 13-17 sec~~
]],
["Blackrock Depths~Eviscerator"]=[[
=9029~Eviscerator~52~Humanoid~17073
15245~at the start, then every 5-9 sec~the tank~
14331~first after 4 sec, then every 18-22 sec~the tank~
7121~~~
]],
["Blackrock Depths~Ok'thor the Breaker"]=[[
=9030~Ok'thor the Breaker~52~Humanoid~15176
13748~at the start, then every 5-9 sec~a random player~
1467~after 5 sec~~
15534~first after 2.5 sec, then every 10-14 sec~a random player~
19137~at the start, then every 15 sec~~
]],
["Blackrock Depths~Anub'shiah"]=[[
=9031~Anub'shiah~52~Undead~15176
15472~at the start, then every 5-9 sec~the tank~
15470~first after 5 sec, then every 22-26 sec~a random player~
12493~first after 2.5 sec, then every 10-14 sec~a random player~
13787~at the start, then every 3 sec~~
15471~first after 3 sec, then every 14-18 sec~a random player~
]],
["Blackrock Depths~Hedrum the Creeper"]=[[
=9032~Hedrum the Creeper~52~Beast~20154
3609~first after 4 sec, then every 18-22 sec~the tank~
15475~first after 5 sec, then every 22-26 sec~the tank~
15474~first after 4 sec, then every 18-22 sec~~
]],
["Blackrock Depths~High Priestess of Thaurissan"]=[[
=10076~High Priestess of Thaurissan~55~Humanoid~11895
15654~first after 6 sec, then every 10-14 sec~the tank~
15537~first after 8 sec, then every 14-18 sec~the tank~
15587~first after 8 sec, then every 14-18 sec~the tank~
15586~~~
8362~~~
]],
["Blackrock Depths~Princess Moira Bronzebeard"]=[[
=8929~Princess Moira Bronzebeard~55~Humanoid~11895
15587~first after 8 sec, then every 14-18 sec~the tank~
15586~~~
8362~~~
]],
["Blackrock Spire~Highlord Omokk"]=[[
=9196~Highlord Omokk~57~Humanoid~22272
8269~first after 20 sec, then every 1 min~the tank~
10101~first after 18 sec, then every 12 sec~the tank~
]],
["Blackrock Spire~Shadow Hunter Vosh'gajin"]=[[
=9236~Shadow Hunter Vosh'gajin~58~Humanoid~20673
16098~first after 2 sec, then every 45 sec~the tank~
16097~first after 8 sec, then every 15 sec~the tank~
]],
["Blackrock Spire~War Master Voone"]=[[
=9237~War Master Voone~58~Humanoid~28710
15618~every 6 sec~the tank~
15284~every 12 sec~the tank~
10966~every 14 sec~the tank~
16856~every 10 sec~the tank~
15615~every 16 sec~the tank~
16075~at the start, then every 8 sec~a random player~
3391~first after 3 sec, then every 10 sec~~
]],
["Blackrock Spire~Mother Smolderweb"]=[[
=10596~Mother Smolderweb~59~Beast~23688
16468~first after 10 sec, then every 5-12.5 sec~~
16104~first after 20 sec, then every 15 sec~the tank~
]],
["Blackrock Spire~Urok Doomhowl"]=[[
=10584~Urok Doomhowl~60~Humanoid~19536
16509~first after 17-20 sec, then every 8-10 sec~the tank~
15580~first after 10-12 sec, then every 8-10 sec~the tank~
16508~first after 25-30 sec, then every 40-45 sec~the tank~
]],
["Blackrock Spire~Quartermaster Zigris"]=[[
=9736~Quartermaster Zigris~59~Humanoid~23688
15504~at 50% health~~
16497~first after 16 sec, then every 14 sec~the tank~
15609~first after 14 sec, then every 16 sec~the tank~
16496~at the start, then every 2 sec~the tank~
]],
["Blackrock Spire~Gizrul the Slavener"]=[[
=10268~Gizrul the Slavener~60~Beast~30520
16495~first after 17-20 sec, then every 8-10 sec~the tank~
16128~first after 10-12 sec, then every 8-10 sec~the tank~
8269~at 40% health~~
]],
["Blackrock Spire~Halycon"]=[[
=10220~Halycon~59~Beast~23688
13738~first after 17-20 sec, then every 8-10 sec~the tank~
3391~after 10-12 sec~~
]],
["Blackrock Spire~Overlord Wyrmthalak"]=[[
=9568~Overlord Wyrmthalak~60~Dragonkin~33572
11130~every 20 sec~the tank~
23511~first after 2 sec, then every 10 sec~the tank~
20691~first after 6 sec, then every 7 sec~the tank~
]],
["Blackrock Spire~Pyroguard Emberseer"]=[[
=9816~Pyroguard Emberseer~60~Elemental~24416
15282~after 5 sec~~
13376~every 3 sec~~
23462~every 6 sec~~
23341~first after 3 sec, then every 14 sec~~
17274~first after 14 sec, then every 15 sec~a random player~
+10316~Blackhand Incarcerator~59-60~Humanoid~7630
15580~first after 8-16 sec, then every 14-23 sec~the tank~
]],
["Blackrock Spire~Solakar Flamewreath"]=[[
=10264~Solakar Flamewreath~60~Dragonkin~24416
16727~every 17-20 sec~the tank~
+10683~Rookery Hatcher~58-59~Dragonkin~8883
15746~~~
]],
["Blackrock Spire~Warchief Rend Blackhand"]=[[
=10429~Warchief Rend Blackhand~62~Humanoid~32370
13736~first after 13-15 sec, then every 13-18 sec~~
15284~first after 15-17 sec, then every 10-14 sec~the tank~
16856~first after 17-19 sec, then every 14-18 sec~the tank~
]],
["Blackrock Spire~The Beast"]=[[
=10430~The Beast~??~Beast~80925
16785~first after 12 sec, then every 10 sec~the tank~
15570~first after 3 sec, then every 8 sec~a random player~
14100~first after 23 sec, then every 20 sec~the tank~
16636~first after 2 sec, then every 15-23 sec~a random player~
16788~every 8-21 sec~the tank~
16144~every 5-8 sec~the tank~
]],
["Blackrock Spire~General Drakkisath"]=[[
=10363~General Drakkisath~62~Dragonkin~80925
16419~first after 6 sec, then every 10 sec~~
15284~every 8 sec~the tank~
16805~first after 15 sec, then every 18-25 sec~the tank~
15548~first after 17 sec, then every 20 sec~the tank~
12097~first after 5 sec, then every 40 sec~the tank~
16789~at the start, then every 35 sec~~
]],
["Blackrock Spire~Gyth"]=[[
=10339~Gyth~62~Dragonkin~32370
16328~at 25% health~~
16359~first after 8-16 sec, then every 10-16 sec~~
16350~first after 8-16 sec, then every 10-16 sec~~
16390~first after 8-16 sec, then every 10-16 sec~~
10101~first after 12-18 sec, then every 14-20 sec~the tank~
16391~follows from another spell~~
16373~follows from another spell~~
16392~follows from another spell~~
]],
["Blackrock Spire~Lord Valthalak"]=[[
=16042~Lord Valthalak~??~Dragonkin~119925
8269~at 40% health~~
27249~first after 6-8 sec, then every 30-35 sec~~
27382~every 4-6 sec~the tank~
27286~first after 9-18 sec, then every 19-24 sec~the tank~
]],
["Blackrock Spire~Mor Grayhoof"]=[[
=16080~Mor Grayhoof~60~Humanoid~46398
20663~below 75% health, every 3 sec~a random player~
27543~at 75% health~~
27545~at 50% health~~
27546~at 25% health~~
]],
["Dire Maul~Zevrim Thornhoof"]=[[
=11490~Zevrim Thornhoof~57~Demon~22272
22478~first after 1-6 sec, then every 15 sec~~
22651~first after 3-10 sec, then every 15-21 sec~a random player~
]],
["Dire Maul~Hydrospawn"]=[[
=13280~Hydrospawn~57~Elemental~22270
22419~first after 4-7 sec, then every 10-18 sec~~
22420~first after 3-10 sec, then every 11-16 sec~~
22714~first after 6 sec, then every 1 min~~
22421~first after 12-16 sec, then every 20-30 sec~a random player~
]],
["Dire Maul~Lethtendris"]=[[
=14327~Lethtendris~57~Humanoid~17816
22709~first after up to 2 sec, then every 5-6 sec~the tank~
14887~first after 3-7 sec, then every 11-16 sec~~
20787~first after 5-11 sec, then every 15-24 sec~a random player~
22710~first after 11 sec, then every 30 sec~~
16247~first after 11-22 sec, then every 22-33 sec~the tank~
13338~first after 11-22 sec, then every 22-33 sec~a random player~
]],
["Dire Maul~Alzzin the Wildshaper"]=[[
=11492~Alzzin the Wildshaper~58~Demon~32158
22660~every 20 sec~~
22688~every 20 sec~~
22128~every 1 min~~
22661~every 14-20 sec~a random player~
22662~every 11-16 sec~a random player~
22689~every 10-13 sec~the tank~
19319~every 6-8 sec~the tank~
22691~every 11-15 sec~the tank~
7948~every 14 sec~~
10101~every 11-16 sec~a random player~
]],
["Dire Maul~Illyanna Ravenoak"]=[[
=11488~Illyanna Ravenoak~60~Undead~17094
16100~at the start, then every 2 sec~the tank~
22908~first after 3-12 sec, then every 10-15 sec~a random player~
20735~first after 3-12 sec, then every 10-15 sec~the tank~
22914~first after 3-13 sec, then every 20 sec~a random player~
22910~first after 12-15 sec, then every 20 sec~~
]],
["Dire Maul~Magister Kalendris"]=[[
=11487~Magister Kalendris~60~Undead~20757
22917~first after 3-5 sec, then every 2 min~~
15587~first after 1-2 sec, then every 12-20 sec~the tank~
22919~first after 5 sec, then every 5-7 sec~the tank~
15654~first after 8 sec, then every 10 sec~a random player~
7645~first after 14-20 sec, then every 30 sec~a random player~
]],
["Dire Maul~Immol'thar"]=[[
=11496~Immol'thar~61~Demon~37728
5568~first after 3-12 sec, then every 9-14 sec~~
16128~first after 3-9 sec, then every 10-15 sec~the tank~
22950~first after 7-14 sec, then every 10-25 sec~a random player~
22899~first after 5-14 sec, then every 12-25 sec~~
8269~below 40% health, every 30 sec~~
]],
["Dire Maul~Tendris Warpwood"]=[[
=11489~Tendris Warpwood~60~Elemental~33572
5568~first after 5-9 sec, then every 9-14 sec~~
22924~first after 2-4 sec, then every 17-22 sec~~
22994~first after 6-12 sec, then every 15-20 sec~a random player~
]],
["Dire Maul~Prince Tortheldrin"]=[[
=11486~Prince Tortheldrin~61~Humanoid~31440
22920~first after 3-5 sec, then every 10-20 sec~the tank~
13736~first after 8-11 sec, then every 10-15 sec~~
20537~every 9-12 sec~~
]],
["Dire Maul~Guard Mol'dar"]=[[
=14326~Guard Mol'dar~59~Humanoid~23688
15749~every 10 sec~the tank~
11972~every 9-12 sec~~
15580~first after 3-5 sec, then every 5-8 sec~the tank~
8269~at 50% health~~
]],
["Dire Maul~Stomper Kreeg"]=[[
=14322~Stomper Kreeg~59~Humanoid~23688
22833~first after 4-12 sec, then every 15-25 sec~~
16740~first after 3-11 sec, then every 15-21 sec~~
15577~first after 3-5 sec, then every 10 sec~~
22835~at 50% health~~
8269~at 50% health~~
]],
["Dire Maul~Guard Fengus"]=[[
=14321~Guard Fengus~59~Humanoid~23688
15749~every 10 sec~the tank~
11972~every 9-12 sec~~
15580~first after 3-5 sec, then every 5-8 sec~the tank~
8269~at 50% health~~
]],
["Dire Maul~Guard Slip'kik"]=[[
=14323~Guard Slip'kik~59~Humanoid~23688
15749~every 10 sec~the tank~
11972~every 9-12 sec~~
15580~first after 3-5 sec, then every 5-8 sec~the tank~
8269~at 50% health~~
22856~~~
]],
["Dire Maul~Captain Kromcrush"]=[[
=14325~Captain Kromcrush~61~Humanoid~28296
22859~every 7-11 sec~a random player~
19134~first after 9-18 sec, then every 15-19 sec~a random player~
22860~at 75% health~~
22857~at 30% health~~
8599~~~
]],
["Dire Maul~Cho'Rush the Observer"]=[[
=14324~Cho'Rush the Observer~60~Humanoid~19536
12466~every 3-4.5 sec~the tank~
15531~every 10-15 sec~~
13745~every 11-14 sec~~
16170~every 15-22 sec~~
15587~every 8-11 sec~a random player~
22884~every 13-19 sec~~
38209~every 6-9 sec~~
17139~every 15-22 sec~~
15982~every 6-9 sec~~
8376~every 22 sec~~
15801~every 3-4.5 sec~the tank~
16006~every 11-14.5 sec~the tank~
]],
["Dire Maul~King Gordok"]=[[
=11501~King Gordok~62~Humanoid~29133
22886~every 10 sec~the tank~
15708~first after 5-7 sec, then every 9-14 sec~the tank~
15572~first after 3-5 sec, then every 7-12 sec~the tank~
16727~first after 12-15 sec, then every 17-24 sec~~
]],
["Dire Maul~Isalien"]=[[
=16097~Isalien~60~Humanoid~24420
27637~below 80% health, every 25-30 sec~~
12024~first after 4-5 sec, then every 12-15 sec~a random player~
14443~every 7-12 sec~a random player~
27636~every 20-30 sec~~
27639~after 8-10 sec~~
]],
["Scholomance~Kirtonos the Herald"]=[[
=10506~Kirtonos the Herald~60~Undead~29304
16467~every 20 sec~~
18144~every 15 sec~the tank~
12882~every 13 sec~~
6016~every 12 sec~the tank~
8379~every 11 sec~the tank~
17228~first after 2 sec, then every 10 sec~~
12889~first after 6 sec, then every 20 sec~~
14515~~a random player~
]],
["Scholomance~Jandice Barov"]=[[
=10503~Jandice Barov~61~Undead~30180
16098~first after 3-11 sec, then every 30 sec~~
8994~first after 11-22 sec, then every 20-30 sec~a random player~
17773~first after 20 sec, then every 50 sec~~
]],
["Scholomance~Rattlegore"]=[[
=11622~Rattlegore~61~Undead~30180
10101~first after 7-15 sec, then every 15-25 sec~the tank~
18368~first after 3-6 sec, then every 7-12 sec~the tank~
16727~first after 7-10 sec, then every 20 sec~~
]],
["Scholomance~Marduk Blackpool"]=[[
=10433~Marduk Blackpool~58~Undead~22970
15284~first after 3-9 sec, then every 7-12 sec~the tank~
17228~first after 3-12 sec, then every 11-22 sec~~
12040~first after 3-11 sec, then every 30 sec~~
17695~at the start~~
]],
["Scholomance~Vectus"]=[[
=10432~Vectus~60~Undead~24420
18399~first after 3-9 sec, then every 7-12 sec~a random player~
17277~every 11-22 sec~~
]],
["Scholomance~Ras Frostwhisper"]=[[
=10508~Ras Frostwhisper~62~Undead~33670
12096~first after 7-15 sec, then every 15-25 sec~a random player~
8398~first after 3-6 sec, then every 7-12 sec~~
18763~first after 7-10 sec, then every 20 sec~a random player~
18099~first after 15-20 sec, then every 20 sec~~
]],
["Scholomance~Instructor Malicia"]=[[
=10505~Instructor Malicia~60~Humanoid~34188
12020~first after 7-15 sec, then every 1 min~~
18376~first after 3-12 sec, then every 17-22 sec~a random player~
8362~every 10 sec~~
17843~every 8 sec~~
15586~below 40% health, every 18-25 sec~~
13747~first after 13-15 sec, then every 20-35 sec~the tank~
]],
["Scholomance~Doctor Theolen Krastinov"]=[[
=11261~Doctor Theolen Krastinov~60~Humanoid~30520
18103~first after 5-12 sec, then every 10-13 sec~the tank~
16509~first after 3-7 sec, then every 14-18 sec~the tank~
8269~at 40% health~~
]],
["Scholomance~Lorekeeper Polkelt"]=[[
=10901~Lorekeeper Polkelt~60~Undead~27468
18149~first after 7-15 sec, then every 40 sec~the tank~
8245~first after 3-12 sec, then every 17-28 sec~the tank~
18151~first after 11-22 sec, then every 30 sec~the tank~
]],
["Scholomance~The Ravenian"]=[[
=10507~The Ravenian~60~Undead~36624
20691~first after 5-8 sec, then every 8-13 sec~the tank~
15550~first after 3-12 sec, then every 17-28 sec~~
10101~first after 11-22 sec, then every 10-20 sec~the tank~
25174~first after 1-22 sec, then every 14-24 sec~the tank~
]],
["Scholomance~Lord Alexei Barov"]=[[
=10504~Lord Alexei Barov~60~Undead~27468
20294~first after 3-12 sec, then every 14-21 sec~the tank~
17820~first after 5-12 sec, then every 15-25 sec~~
]],
["Scholomance~Lady Illucia Barov"]=[[
=10502~Lady Illucia Barov~60~Undead~26862
12542~first after 4-11 sec, then every 11-19 sec~a random player~
19460~first after 1-2 sec, then every 10 sec~the tank~
15487~first after 8-15 sec, then every 10-20 sec~a random player~
18266~first after 1-10 sec, then every 14-24 sec~a random player~
]],
["Scholomance~Darkmaster Gandling"]=[[
=1853~Darkmaster Gandling~61~Humanoid~50300
15790~first after 8 sec, then every 8-14 sec~the tank~
18702~after 20 sec~a random player~
12040~after 30 sec~~
17950~every 25 sec~a random player~
+11598~Risen Guardian~59-61~Undead~754
16583~~~
11443~~~
7289~~~
7068~~~
]],
["Scholomance~Kormok"]=[[
=16118~Kormok~60~Humanoid~36630
27688~every 45 sec~~
20741~first after 10 sec, then every 15 sec~the tank~
27687~first after 15 sec, then every 12 sec~~
27695~at 25% health~~
27696~follows from another spell~~
]],
["Stratholme~The Unforgiven"]=[[
=10516~The Unforgiven~57~Undead~11136
14907~every 8-15 sec~~
+10387~Vengeful Phantom~56-57~Undead~835
15089~first after 3-12 sec, then every 11-17 sec~the tank~
]],
["Stratholme~Hearthsinger Forresten"]=[[
=10558~Hearthsinger Forresten~57~Undead~6960
16100~at the start, then every 2 sec~the tank~
14443~first after 3-8 sec, then every 11-17 sec~the tank~
16244~first after 6-14 sec, then every 17-25 sec~~
16798~first after 3-13 sec, then every 16-22 sec~a random player~
]],
["Stratholme~Timmy the Cruel"]=[[
=10808~Timmy the Cruel~58~Undead~22968
17470~every 10-15 sec~the tank~
8599~at 50% health~~
]],
["Stratholme~Cannon Master Willey"]=[[
=10997~Cannon Master Willey~60~Humanoid~36624
10101~first after 3-12 sec, then every 11-17 sec~the tank~
15615~every 12-18 sec~~
17279~first after 5-6 sec, then every 20 sec~~
]],
["Stratholme~Malor the Zealous"]=[[
=11032~Malor the Zealous~60~Humanoid~17094
12734~first after 3-12 sec, then every 11-17 sec~~
16172~first after 3-12 sec, then every 22-37 sec~the tank~
15493~below 70% health, every 10 sec~~
10310~at 10% health~~
]],
["Stratholme~Archivist Galford"]=[[
=10811~Archivist Galford~60~Humanoid~19536
17293~first after 3-7 sec, then every 15-20 sec~a random player~
17366~first after 5-10 sec, then every 10-12 sec~~
17274~first after 5-15 sec, then every 15-25 sec~the tank~
]],
["Stratholme~Balnazzar"]=[[
=10813~Balnazzar~62~Demon~31080
17287~~~
17399~~~
12098~~~
13704~~~
]],
["Stratholme~Baroness Anastari"]=[[
=10436~Baroness Anastari~59~Undead~35535
16565~at the start, then every 4 sec~the tank~
16867~first after 11 sec, then every 18 sec~the tank~
18327~every 13 sec~the tank~
]],
["Stratholme~Nerub'enkan"]=[[
=10437~Nerub'enkan~60~Undead~30520
4962~first after 6-10 sec, then every 12-21 sec~a random player~
6016~first after 1-12 sec, then every 15 sec~the tank~
31602~first after 4 sec, then every 12-15 sec~the tank~
17235~first after 10 sec, then every 20 sec~~
]],
["Stratholme~Maleki the Pallid"]=[[
=10438~Maleki the Pallid~61~Humanoid~22010
17503~at the start, then every 3-3.5 sec~the tank~
16869~first after 10-20 sec, then every 20-30 sec~a random player~
17238~first after 5-11 sec, then every 20-21 sec~a random player~
16867~first after 10 sec, then every 20 sec~~
]],
["Stratholme~Magistrate Barthilas"]=[[
=10435~Magistrate Barthilas~58~Undead~28710
16791~first after 3-5 sec, then every 2-6 sec~~
10887~first after 6-10 sec, then every 12-21 sec~~
14099~first after 11-12 sec, then every 15 sec~the tank~
16793~first after 4 sec, then every 12-15 sec~the tank~
]],
["Stratholme~Ramstein the Gorger"]=[[
=10439~Ramstein the Gorger~61~Undead~28296
17307~first after 4-9 sec, then every 10-15 sec~the tank~
5568~first after 10-12 sec, then every 12 sec~~
]],
["Stratholme~Baron Rivendare"]=[[
=30549~Baron Rivendare~??~Undead~780920
28834~first after 24 sec, then every 12-15 sec~~
28882~first after 10-15 sec, then every 15 sec~the tank~
26662~after 10 min~~
+16063~Sir Zeliek~??~Undead~780920
28835~first after 24 sec, then every 12-15 sec~~
57376~first after 10-15 sec, then every 15 sec~the tank~
28883~every 15 sec~the tank~
57377~~~
26662~after 10 min~~
+16064~Thane Korth'azz~??~Undead~780920
28832~first after 24 sec, then every 12-15 sec~~
28884~first after 10-15 sec, then every 15 sec~the tank~
26662~after 10 min~~
]],
["Stratholme~Jarien"]=[[
=16101~Jarien~60~Undead~19536
22575~first after 5 sec, then every 10-12 sec~the tank~
15284~first after 3 sec, then every 10 sec~the tank~
20812~first after 11 sec, then every 30 sec~a random player~
16856~first after 10 sec, then every 15 sec~the tank~
27650~~~
]],
["Stratholme~Sothos"]=[[
=16102~Sothos~60~Undead~14652
27641~first after 10 sec, then every 18-20 sec~~
27646~first after 9 sec, then every 10-11 sec~~
15749~every 15 sec~a random player~
12169~first after 3 sec, then every 10-12 sec~~
15655~first after 4 sec, then every 14 sec~the tank~
27650~~~
]],
["Stratholme~Jarien and Sothos"]=[[
=16101~Jarien~60~Undead~19536
22575~first after 5 sec, then every 10-12 sec~the tank~
15284~first after 3 sec, then every 10 sec~the tank~
20812~first after 11 sec, then every 30 sec~a random player~
16856~first after 10 sec, then every 15 sec~the tank~
27650~~~
=16102~Sothos~60~Undead~14652
27641~first after 10 sec, then every 18-20 sec~~
27646~first after 9 sec, then every 10-11 sec~~
15749~every 15 sec~a random player~
12169~first after 3 sec, then every 10-12 sec~~
15655~first after 4 sec, then every 14 sec~the tank~
27650~~~
]],
["Molten Core~Lucifron"]=[[
=12118~Lucifron~??~Humanoid~351780
19702~first after 6-11 sec, then every 20 sec~the tank~
19703~first after 11-14 sec, then every 20 sec~the tank~
20603~every 5 sec~the tank~
]],
["Molten Core~Magmadar"]=[[
=11982~Magmadar~??~Beast~826088
19408~first after 9.5 sec, then every 31-38 sec~the tank~
19411~first after 12 sec, then every 12-15 sec~a random player~
19451~first after 8.5 sec, then every 15-20 sec~~
]],
["Molten Core~Gehennas"]=[[
=12259~Gehennas~??~Humanoid~351780
19716~first after 6-9 sec, then every 25-30 sec~the tank~
19717~first after 10 sec, then every 6 sec~a random player~
19728~first after 3-5 sec, then every 5 sec~a random player~
]],
["Molten Core~Garr"]=[[
=12057~Garr~??~Elemental~659538
19492~first after 15 sec, then every 20 sec~~
19496~first after 10 sec, then every 15 sec~~
23492~follows from another spell~~
19516~follows from another spell~~
+12099~Firesworn~60~Elemental~61040
19497~~~
]],
["Molten Core~Shazzrah"]=[[
=12264~Shazzrah~??~Humanoid~351780
19712~first after 2-4 sec, then every 4-5 sec~the tank~
19713~first after 7-11 sec, then every 23-26 sec~a random player~
19714~first after 14-19 sec, then every 7-9 sec~~
19715~first after 9-10 sec, then every 15-18 sec~~
23138~first after 30 sec, then every 45 sec~~
]],
["Molten Core~Baron Geddon"]=[[
=12056~Baron Geddon~??~Elemental~586256
20478~at 2% health~~
19695~first after 13-15 sec, then every 21-26 sec~~
19659~first after 7-19 sec, then every 27-32 sec~a random player~
20475~every 11-16 sec~a random player~
]],
["Molten Core~Sulfuron Harbinger"]=[[
=12098~Sulfuron Harbinger~??~Humanoid~439692
19778~first after 6-20 sec, then every 12-18 sec~the tank~
19779~first after 7-10 sec, then every 13-20 sec~~
19780~first after 6 sec, then every 10-20 sec~the tank~
19781~first after 2 sec, then every 12-16 sec~a random player~
+11662~Flamewaker Priest~62~Humanoid~67980
19777~every 4-7 sec~the tank~
19775~first after 15-30 sec, then every 15-20 sec~~
19776~first after 2-4 sec, then every 2.5-5 sec~a random player~
20294~first after 3.5-6 sec, then every 5-7 sec~a random player~
]],
["Molten Core~Golemagg the Incinerator"]=[[
=11988~Golemagg the Incinerator~??~Giant~826088
19798~every 5 sec~~
20228~first after 3-7 sec, then every 7 sec~a random player~
13879~all the time~~
18943~all the time~~
+11672~Core Rager~62~Beast~80925
19820~first after 7 sec, then every 10 sec~the tank~
]],
["Molten Core~Majordomo Executus"]=[[
=12018~Majordomo Executus~??~Humanoid~666200
20619~every 30 sec~~
21075~every 30 sec~~
21107~~~
20620~at the start~~
19773~~~
19774~~~
21086~follows from another spell~~
21095~follows from another spell~~
]],
["Molten Core~Ragnaros"]=[[
=11502~Ragnaros~??~Elemental~1099230
21158~every 1 sec~~
20566~first after 30 sec, then every 25 sec~the tank~
19780~first after 25 sec, then every 20 sec~~
20565~every 4 sec~~
21154~first after 11 sec, then every 11-30 sec~a random player~
21155~~~
]],
["Ruins of Ahn'Qiraj~Kurinnaxx"]=[[
=15348~Kurinnaxx~??~~333100
25646~every 8-10 sec~the tank~
25648~every 5-15 sec~a random player~
25814~first after 10-15 sec, then every 12-15 sec~~
3391~every 16 sec~~
26527~at 30% health~~
]],
["Ruins of Ahn'Qiraj~General Rajaxx"]=[[
=15341~General Rajaxx~??~~416375
6713~first after 10 sec, then every 22 sec~the tank~
25599~first after 12 sec, then every 21 sec~~
+15471~Lieutenant General Andorov~61~Humanoid~17605
25515~first after 8-11 sec, then every 25-38 sec~the tank~
25516~first after 1-3 sec, then every 10-20 sec~~
22591~first after 2-5 sec, then every 4-6 sec~the tank~
]],
["Ruins of Ahn'Qiraj~Moam"]=[[
=15340~Moam~??~~346450
15550~first after 9 sec, then every 15 sec~~
25672~~~
25671~follows from another spell~~
]],
["Ruins of Ahn'Qiraj~Buru the Gorger"]=[[
=15370~Buru the Gorger~??~~666250
1557~at 20% health~~
24721~at 20% health~~
96~every 5 sec~the tank~
1834~first after 2 sec, then every 9 sec~~
20512~every 6 sec~~
25640~at the start~~
1881~follows from another spell~~
19593~follows from another spell~~
]],
["Ruins of Ahn'Qiraj~Ayamiss the Hunter"]=[[
=15369~Ayamiss the Hunter~??~~333100
8269~at 20% health~~
25852~every 8-15 sec~the tank~
3391~every 16 sec~~
25749~first after 20-30 sec, then every 15-20 sec~~
25748~first after 5 sec, then every 2-3 sec~the tank~
25725~every 15-28 sec~a random player~
+15555~Hive'Zara Larva~60~~3052
25721~~~
]],
["Ruins of Ahn'Qiraj~Ossirian the Unscarred"]=[[
=15339~Ossirian the Unscarred~??~~499650
25195~first after 30 sec, then every 20-30 sec~~
25189~every 20 sec~the tank~
25188~every 30 sec~~
25176~at the start~~
25177~follows from another spell~~
25178~follows from another spell~~
25180~follows from another spell~~
25181~follows from another spell~~
25183~follows from another spell~~
+15355~Anubisath Guardian~62~~61503
25698~at 10% health~~
2148~~~
2834~~~
13022~~~
19595~~~
24340~at the start~~
22997~at the start~~
17430~at the start~~
17431~at the start~~
8599~at 10% health~~
]],
["Temple of Ahn'Qiraj~The Prophet Skeram"]=[[
=15263~The Prophet Skeram~??~~466375
26192~first after 6-12 sec, then every 8-18 sec~~
785~first after 15 sec, then every 20-30 sec~~
26194~every 1 sec~the tank~
747~~~
]],
["Temple of Ahn'Qiraj~Vem"]=[[
=15544~Vem~??~~433030
26561~every 15-27 sec~a random player~
18670~every 10-24 sec~the tank~
19128~every 10-23 sec~the tank~
25790~every 1 sec~~
25770~~~
26590~~~
]],
["Temple of Ahn'Qiraj~Battleguard Sartura"]=[[
=15516~Battleguard Sartura~??~~749475
8269~at 20% health~~
26083~after 12-22 sec~~
25174~every 2.5-3 sec~the tank~
27680~after 10 min~~
+15984~Sartura's Royal Guard~61~~94320
26038~after 6-10 sec~~
26027~first after 12-16 sec, then every 21-37 sec~the tank~
]],
["Temple of Ahn'Qiraj~Fankriss the Unyielding"]=[[
=15510~Fankriss the Unyielding~??~~999300
25646~every 7-14 sec~the tank~
518~first after 30-50 sec, then every 22-70 sec~~
]],
["Temple of Ahn'Qiraj~Viscidus"]=[[
=15299~Viscidus~??~~1998600
25991~every 10-15 sec~~
25993~every 7-12 sec~~
26584~every 15-20 sec~a random player~
26036~~~
26034~~~
+15925~Toxic Slime~60~~4120
26575~all the time~~
]],
["Temple of Ahn'Qiraj~Princess Huhuran"]=[[
=15509~Princess Huhuran~??~~999300
26180~every 25-43 sec~~
26050~every 1-20 sec~the tank~
26053~every 10-22 sec~a random player~
26052~first after 5 min, then every 2 sec~~
26068~first after 5 min, then every 2 sec~~
26051~every 12-21 sec~~
]],
["Temple of Ahn'Qiraj~Emperor Vek'nilash"]=[[
=15275~Emperor Vek'nilash~??~~2165150
26007~first after 14 sec, then every 4-15 sec~a random player~
26613~first after 12 sec, then every 8-20 sec~the tank~
802~first after 16 sec, then every 10-20 sec~~
27897~after 15 min~~
7393~every 3.5 sec~~
27680~after 15 min~~
]],
["Temple of Ahn'Qiraj~Ouro"]=[[
=15517~Ouro~??~~1998600
26616~at 20% health~~
26058~first after 3 sec, then every 1 sec~~
26642~first after 3 sec, then every 1 sec~~
26102~every 20 sec~~
26103~every 22 sec~the tank~
26100~at the start~~
26615~at 20% health~~
+15712~Dirt Mound~60~~3052
26060~after 30 sec~~
26093~all the time~~
+15957~Ouro Spawner~60~~3052
26061~~~
]],
["Temple of Ahn'Qiraj~C'Thun"]=[[
=15727~C'Thun~??~~999300
26476~every 14 sec~a random player~
+15334~Giant Eye Tentacle~60~~36624
26478~at the start~~
26134~first after 1-5 sec, then every 2 sec~a random player~
+15589~Eye of C'Thun~??~~1332400
26134~every 3 sec~a random player~
16245~after 46 sec~~
22518~after 46 sec~~
26029~every 1 sec~~
+15725~Claw Tentacle~60~~1526
26139~at the start~~
26141~first after 2 sec, then every 5 sec~the tank~
+15726~Eye Tentacle~60~~2289
26139~at the start~~
26143~first after 1-5 sec, then every 10-15 sec~a random player~
+15728~Giant Claw Tentacle~60~~91560
26478~at the start~~
26141~first after 2 sec, then every 10 sec~the tank~
3391~first after 5 sec, then every 10 sec~~
]],
["Temple of Ahn'Qiraj~Emperor Vek'lor"]=[[
=15276~Emperor Vek'lor~??~~1732250
26006~first after 4 sec, then every 2.5 sec~the tank~
26607~first after 10-15 sec, then every 10-24 sec~a random player~
568~at the start, then every 7-12 sec~~
799~first after 30 sec, then every 30-40 sec~~
804~first after 5 sec, then every 4.5-10 sec~~
27897~after 15 min~~
7393~every 3.5 sec~~
27680~after 15 min~~
]],
["Temple of Ahn'Qiraj~Lord Kri"]=[[
=15511~Lord Kri~??~~266480
26350~every 7-18 sec~the tank~
25812~every 8-17 sec~the tank~
3391~every 7-16 sec~the tank~
25770~~~
26590~~~
25790~~~
]],
["Temple of Ahn'Qiraj~Princess Yauj"]=[[
=15543~Princess Yauj~??~~299790
25807~below 93% health, every 12 sec~~
26580~first after 12 sec, then every 20.5 sec~~
3242~first after 11-14.5 sec, then every 1 sec~the tank~
25808~first after 10-30 sec, then every 10-15 sec~~
25770~~~
26590~~~
25790~~~
]],
["Zul'Gurub~High Priest Venoxis"]=[[
=14507~High Priest Venoxis~??~Humanoid~213200
3391~first after 8 sec, then every 10-20 sec~~
23858~first after 5-15 sec, then every 10-24 sec~~
23859~first after 35 sec, then every 15-20 sec~~
23860~first after 10-20 sec, then every 10-24 sec~a random player~
23895~first after 30 sec, then every 25-30 sec~~
23979~first after 15-25 sec, then every 12-22 sec~the tank~
23849~at 50% health~~
23862~below 50% health, every 5-15 sec~~
23861~below 50% health, every 15-20 sec~~
23866~below 50% health, every 15 sec~~
8269~at 20% health~~
]],
["Zul'Gurub~High Priestess Jeklik"]=[[
=14517~High Priestess Jeklik~??~Humanoid~333125
22911~every 15-30 sec~the nearest player~
12097~every 20-30 sec~the tank~
22644~every 10-20 sec~the tank~
23918~every 20-30 sec~the tank~
23919~every 20-30 sec~the tank~
16098~below 50% health, every 25-30 sec~~
22884~below 50% health, every 35-45 sec~the tank~
23952~below 50% health, every 12-18 sec~a random player~
23953~below 50% health, every 20-40 sec~the tank~
23954~below 50% health, every 25 sec~~
+14750~Gurubashi Bat Rider~59-61~Humanoid~31440
23970~first after 2 sec, then every 8 sec~a random player~
23511~at the start~~
5115~first after 8 sec, then every 25 sec~~
16128~first after 6.5 sec, then every 8 sec~the tank~
24024~at 30% health~~
8876~all the time~~
]],
["Zul'Gurub~High Priestess Mar'li"]=[[
=14510~High Priestess Mar'li~??~Humanoid~333125
24083~at the start~~
3391~every 10-20 sec~the tank~
24099~every 10-20 sec~the tank~
24300~every 20-50 sec~a random player~
24109~every 20-40 sec~~
24110~every 15-20 sec~~
24111~every 25-35 sec~the tank~
24112~every 10 sec~a random player~
22911~every 15-20 sec~a random player~
+15041~Spawn of Mar'li~60~Beast~6104
24088~every 4 sec~~
]],
["Zul'Gurub~Bloodlord Mandokir"]=[[
=11382~Bloodlord Mandokir~??~Humanoid~466340
24408~every 30-40 sec~the nearest player~
24407~at the start, then every 6-8 sec~the tank~
16856~every 14-28 sec~the tank~
13736~first after 24-30 sec, then every 22-26 sec~~
24318~every 1 sec~~
24314~every 12-24 sec~a random player~
7160~every 7-14 sec~the tank~
20691~at the start, then every 10-20 sec~the tank~
24312~when it kills someone~~
25104~~~
19134~follows from another spell~~
+11391~Vilebranch Speaker~61~Humanoid~3144
13730~first after 2-4 sec, then every 22-30 sec~~
15284~first after 5-8 sec, then every 6-9 sec~the tank~
+14988~Ohgan~??~Beast~91560
24317~every 6-12 sec~the tank~
3391~every 12-18 sec~~
]],
["Zul'Gurub~Hazza'rah"]=[[
=15083~Hazza'rah~??~Undead~266500
24664~first after 12-15 sec, then every 24-32 sec~the tank~
24685~every 8-18 sec~the tank~
24684~every 12-28 sec~a random player~
24681~first after 16-24 sec, then every 15-25 sec~~
]],
["Zul'Gurub~High Priest Thekal"]=[[
=14509~High Priest Thekal~??~Humanoid~133250
22859~first after 4 sec, then every 15-20 sec~the tank~
22666~first after 9 sec, then every 20-25 sec~the tank~
24185~first after 16 sec, then every 20-28 sec~~
8269~every 30 sec~~
24189~every 16-21 sec~the tank~
24193~every 15-22 sec~a random player~
24183~every 10-14 sec~the tank~
24169~~~
+11347~Zealot Lor'Khan~62~Humanoid~90650
20545~at the start, then every 1 min~~
24208~first after 32 sec, then every 15-20 sec~~
6713~first after 6 sec, then every 15-25 sec~the tank~
+11348~Zealot Zath~62~Humanoid~113295
18765~first after 13 sec, then every 1 min~~
24185~first after 16 sec, then every 22-26 sec~~
15581~first after 8 sec, then every 8-16 sec~the tank~
12540~first after 25 sec, then every 17-27 sec~the tank~
15614~first after 18 sec, then every 15-25 sec~the tank~
21060~first after 5 sec, then every 10-20 sec~the tank~
]],
["Zul'Gurub~Gahz'ranka"]=[[
=15114~Gahz'ranka~??~~333100
16099~first after up to 8 sec, then every 8-20 sec~the tank~
22421~first after up to 25 sec, then every 22-32 sec~the tank~
24326~first after up to 15 sec, then every 12-20 sec~the tank~
3417~at the start~~
]],
["Zul'Gurub~High Priestess Arlokk"]=[[
=14515~High Priestess Arlokk~??~Humanoid~279825
24212~first after 7-9 sec, then every 5-7 sec~the tank~
12540~after 12-15 sec~the tank~
24210~first after 9-11 sec, then every 120-130 sec~the tank~
24190~after 30 sec~~
24223~after 30 sec~~
24213~every 10-14 sec~the tank~
+15101~Zulian Prowler~60~Beast~3052
22766~all the time~~
]],
["Zul'Gurub~Jin'do the Hexxer"]=[[
=11380~Jin'do the Hexxer~??~Humanoid~319800
24262~first after 20 sec, then every 18-26 sec~~
24309~first after 16 sec, then every 14-20 sec~~
17172~first after 8 sec, then every 12-20 sec~the tank~
24306~first after 10 sec, then every 4-12 sec~a random player~
24466~first after 5 sec, then every 15-23 sec~a random player~
+14986~Shade of Jin'do~60~Undead~1526
19460~at the start, then every 2 sec~the tank~
24307~~~
+14987~Powerful Healing Ward~63~~3331
24311~first after 2 sec, then every 3 sec~~
+15112~Brain Wash Totem~63~~3331
24261~~~
]],
["Zul'Gurub~Hakkar"]=[[
=14834~Hakkar~??~~719550
24324~every 90 sec~~
24328~first after 25 sec, then every 30-40 sec~the tank~
24327~first after 17 sec, then every 35-40 sec~the tank~
24318~first after 1 min, then every 90 sec~~
24687~first after 21 sec, then every 24 sec~the tank~
24688~first after 14 sec, then every 16-18 sec~the tank~
24686~first after 15 sec, then every 45 sec~the tank~
24689~first after 10 sec, then every 15 sec~the tank~
24690~first after 18 sec, then every 10-15 sec~the tank~
]],
["Zul'Gurub~Gri'lek"]=[[
=15082~Gri'lek~??~Undead~333100
24646~first after 20-30 sec, then every 45-50 sec~~
6524~first after 15-25 sec, then every 12-16 sec~the tank~
24648~first after 5-15 sec, then every 10-20 sec~the tank~
18765~every 30 sec~~
]],
["Zul'Gurub~Renataki"]=[[
=15084~Renataki~??~Undead~333100
8269~at 30% health~~
24699~first after 23-25 sec, then every 38-45 sec~~
24698~first after 5-10 sec, then every 10-15 sec~~
24649~first after 15-20 sec, then every 15-22 sec~~
3417~at the start~~
24337~~a random player~
]],
["Zul'Gurub~Wushoolay"]=[[
=15085~Wushoolay~??~Undead~293150
24683~first after 7-15 sec, then every 9-20 sec~~
24680~first after 12-16 sec, then every 12-24 sec~a random player~
24682~first after 8-12 sec, then every 8-20 sec~~
]],
["Blackwing Lair~Razorgore the Untamed"]=[[
=12435~Razorgore the Untamed~??~Dragonkin~449685
19632~first after 15 sec, then every 7-10 sec~the tank~
24375~first after 35 sec, then every 15-25 sec~the tank~
22425~first after 7 sec, then every 12-15 sec~the tank~
23023~first after 12 sec, then every 30 sec~the tank~
20038~~~
]],
["Blackwing Lair~Vaelastrasz the Corrupt"]=[[
=13020~Vaelastrasz the Corrupt~??~Dragonkin~3331000
19983~first after 10 sec, then every 15 sec~the tank~
23461~first after 15 sec, then every 8-14 sec~the tank~
23462~first after 5 sec, then every 3-5 sec~the tank~
15847~first after 11 sec, then every 15 sec~~
18173~every 15 sec~a random player~
23513~at the start~~
]],
["Blackwing Lair~Broodlord Lashlayer"]=[[
=12017~Broodlord Lashlayer~??~Dragonkin~916025
26350~first after 8 sec, then every 7 sec~the tank~
23331~first after 12 sec, then every 20-35 sec~the tank~
24573~first after 20 sec, then every 25-35 sec~the tank~
25778~first after 30 sec, then every 15-30 sec~the tank~
22247~follows from another spell~~
]],
["Blackwing Lair~Firemaw"]=[[
=11983~Firemaw~??~Dragonkin~999300
22539~first after 18 sec, then every 15-25 sec~the tank~
23339~every 30 sec~the tank~
23341~every 5 sec~the tank~
]],
["Blackwing Lair~Ebonroc"]=[[
=14601~Ebonroc~??~Dragonkin~999300
22539~first after 18 sec, then every 15-25 sec~the tank~
23339~every 30 sec~the tank~
23340~every 8-10 sec~the tank~
]],
["Blackwing Lair~Flamegor"]=[[
=11981~Flamegor~??~Dragonkin~999300
22539~first after 18 sec, then every 15-25 sec~the tank~
23339~every 30 sec~the tank~
23342~first after 10 sec, then every 8-10 sec~~
]],
["Blackwing Lair~Chromaggus"]=[[
=14020~Chromaggus~??~Dragonkin~1832050
23174~every 10 sec~~
23537~at 20% health~~
23153~every 10 sec~~
23154~every 10 sec~~
23155~every 10 sec~~
23170~every 10 sec~~
23169~every 10 sec~~
23308~~~
23310~~~
23313~~~
23315~~~
23187~~~
23128~first after 15 sec, then every 10-15 sec~~
]],
["Blackwing Lair~Nefarian"]=[[
=11583~Nefarian~??~Dragonkin~2165150
22539~every 12 sec~the tank~
22686~every 25-35 sec~the tank~
22687~every 25-35 sec~the tank~
20691~every 7 sec~the tank~
23364~every 10 sec~~
23410~~~
23398~~~
23401~~~
23418~~~
23414~~~
49576~~~
23397~~~
+10162~Lord Victor Nefarius~??~Dragonkin~306475
22677~every 2-4 sec~a random player~
22665~every 19-25 sec~~
22678~every 10-20 sec~a random player~
22666~every 14-23 sec~a random player~
22667~every 24-30 sec~a random player~
22664~every 30-40 sec~~
22663~~~
16337~~~
+14662~Corrupted Fire Nova Totem V~52~~2371
11307~every 1 sec~~
10405~every 1 sec~~
10461~every 1 sec~~
8515~every 1 sec~~
+14663~Corrupted Stoneskin Totem VI~54~~127
11307~every 1 sec~~
10405~every 1 sec~~
10461~every 1 sec~~
8515~every 1 sec~~
]],
["Auchenai Crypts~Shirrak the Dead Watcher"]=[[
=18371~Shirrak the Dead Watcher~66~Undead~77049,125513
32264~at the start, then every 3 sec~~
32265~first after 28 sec, then every 30 sec~~
36383~every 10 sec~~
32300~first after 17 sec, then every 15-20 sec~~
32302~~~
]],
["Auchenai Crypts~Exarch Maladaar"]=[[
=18373~Exarch Maladaar~67~Humanoid~83490,131489
32424~at 25% health~~
32421~first after 15 sec, then every 15-25 sec~~
32422~first after 5 sec, then every 10-20 sec~a random player~
32346~first after 25 sec, then every 25-30 sec~a random player~
+18441~Stolen Soul~67~Undead~5061,7970
37335~every 6 sec~the tank~
37369~every 6 sec~the tank~
37368~every 20 sec~the tank~
37331~every 10 sec~the tank~
37330~every 5 sec~the tank~
37332~every 8 sec~the tank~
37329~every 5 sec~the tank~
37334~every 20 sec~the tank~
37328~every 10 sec~the tank~
58839~every 6 sec~the tank~
]],
["Hellfire Ramparts~Watchkeeper Gargolmar"]=[[
=17306~Watchkeeper Gargolmar~62~Humanoid~33381,103320
22857~below 20% health, every 30 sec~~
30641~first after 5 sec, then every 8 sec~the tank~
34645~first after 3 sec, then every 11 sec~the nearest player~
]],
["Hellfire Ramparts~Omor the Unscarred"]=[[
=17308~Omor the Unscarred~62~Demon~59836,82642
31901~below 21% health, every 15 sec~~
30695~first after 6 sec, then every 12-18 sec~a random player~
30707~first after 25 sec, then every 15 sec~~
30686~~the tank~
]],
["Hellfire Ramparts~Vazruden"]=[[
=17537~Vazruden~62~Humanoid~19228,62730
19130~first after 4 sec, then every 6 sec~the tank~
]],
["Hellfire Ramparts~Nazan"]=[[
=17536~Nazan~62~Dragonkin~33381,88560
33793~first after 5 sec, then every 4-6 sec~a random player~
30926~every 12 sec~the tank~
39427~every 30 sec~~H
]],
["Hellfire Ramparts~Vazruden and Nazan"]=[[
=17537~Vazruden~62~Humanoid~19228,62730
19130~first after 4 sec, then every 6 sec~the tank~
=17536~Nazan~62~Dragonkin~33381,88560
33793~first after 5 sec, then every 4-6 sec~a random player~
30926~every 12 sec~the tank~
39427~every 30 sec~~H
]],
["Mana-Tombs~Pandemonius"]=[[
=18341~Pandemonius~66~Demon~73392,119556
32358~every 20 sec~~
32325~first after 8-23 sec, then every 1 sec~a random player~
]],
["Mana-Tombs~Tavarok"]=[[
=18343~Tavarok~66~Giant~91740,149445
33919~first after 10-14 sec, then every 20-31 sec~~
32361~first after 12-22 sec, then every 15-22 sec~a random player~
8374~first after 6 sec, then every 8-12 sec~the tank~
]],
["Mana-Tombs~Nexus-Prince Shaffar"]=[[
=18344~Nexus-Prince Shaffar~66~Humanoid~88056,143443
32371~every 10 sec~~
32364~first after 4 sec, then every 3-4 sec~the tank~
32363~first after 4 sec, then every 3-4 sec~the tank~
32365~first after 15 sec, then every 16-23 sec~~
34605~first after 15 sec, then every 16-23 sec~~
]],
["Mana-Tombs~Yor"]=[[
=22930~Yor~70~Demon~195615
38361~first after 25.5-30.5 sec, then every 10-20 sec~the tank~
36405~first after 12-18 sec, then every 14-24 sec~~
]],
["Sethekk Halls~Darkweaver Syth"]=[[
=18472~Darkweaver Syth~69~Humanoid~85194,113652
33538~at 90, 50 and 10% health~~
33537~at 90, 50 and 10% health~~
33539~at 90, 50 and 10% health~~
33540~at 90, 50 and 10% health~~
15039~first after 2 sec, then every 10-15 sec~a random player~
33534~first after 4 sec, then every 10-15 sec~a random player~
12548~first after 6 sec, then every 10-15 sec~a random player~
33620~first after 8 sec, then every 10-15 sec~a random player~
15659~first after 15 sec, then every 10-15 sec~a random player~
]],
["Sethekk Halls~Talon King Ikiss"]=[[
=18473~Talon King Ikiss~69~Humanoid~80461,113329
38194~at 80, 50 and 25% health~~
9438~at 80, 50 and 25% health~~
38197~at 80, 50 and 25% health~~
38151~at 20% health~~
35059~first after 5 sec, then every 7-12 sec~~
38245~first after 8 sec, then every 15-17.5 sec~a random player~
35032~first after 15-25 sec, then every 15-30 sec~~H
]],
["Sethekk Halls~Anzu"]=[[
=23035~Anzu~72~~236120
40184~first after 14 sec, then every 23 sec~~
40303~first after 5 sec, then every 16-24.5 sec~a random player~
40321~first after 8 sec, then every 22-27 sec~a random player~
42354~at 66 and 33% health~~
]],
["The Blood Furnace~The Maker"]=[[
=17381~The Maker~62~Demon~38722,103320
30925~first after 6 sec, then every 7-11 sec~a random player~
30923~every 2 min~a random player~
]],
["The Blood Furnace~Broggok"]=[[
=17380~Broggok~63~Demon~30960,82656
30913~every 7-12 sec~the tank~
30917~every 6-11 sec~a random player~
30916~every 20 sec~~
30914~~~
]],
["The Blood Furnace~Keli'dan the Breaker"]=[[
=17377~Keli'dan the Breaker~63~Humanoid~34830,103320
28599~at the start, then every 8-13 sec~~
30938~first after 5 sec, then every 30-50 sec~~
30940~first after 15 sec, then every 25-32 sec~~
37370~first after 15 sec, then every 25-32 sec~~H
33132~first after 15 sec, then every 25-32 sec~~
30935~all the time~~
]],
["The Shattered Halls~Grand Warlock Nethekurse"]=[[
=16807~Grand Warlock Nethekurse~71~Humanoid~107700,149420
30502~at 25% health~~
30500~below 90% health, every 12-20 sec~a random player~
30496~first after 8-17.5 sec, then every 8.5-9.5 sec~a random player~
30495~first after 11-22 sec, then every 1-24 sec~the tank~
]],
["The Shattered Halls~Blood Guard Porung"]=[[
=20923~Blood Guard Porung~72~Humanoid~103320,139482
15496~first after 2-4 sec, then every 8-10 sec~the tank~
+17693~Shattered Hand Scout~69~Humanoid~10142,14147
30952~every 2-10 sec~~
]],
["The Shattered Halls~Warbringer O'mrogg"]=[[
=16809~Warbringer O'mrogg~72~Humanoid~153135,206732
30633~first after 12-17.5 sec, then every 17-24 sec~~
30618~every 20-30 sec~~
30584~after 45-60 sec~~
30598~after 45-60 sec~~
30600~every 5-8.5 sec~~
]],
["The Shattered Halls~Warchief Kargath Bladefist"]=[[
=16808~Warchief Kargath Bladefist~72~Humanoid~167895,206640
30738~first after 30 sec, then every 33-41.5 sec~~
30751~follows from another spell~~
30739~follows from another spell~~
]],
["The Shattered Halls~Shattered Hand Executioner"]=[[
=17301~Shattered Hand Executioner~70~Humanoid~20259,27350
15284~at the start, then every 5-7 sec~the tank~
]],
["The Slave Pens~Mennu the Betrayer"]=[[
=17941~Mennu the Betrayer~64~Humanoid~77724,135474
34980~at 60% health~~
35010~first after 5-8 sec, then every 7-10 sec~the tank~
31991~first after 20 sec, then every 26 sec~~
31981~first after 19 sec, then every 26 sec~~
31985~first after 18 sec, then every 26 sec~~
]],
["The Slave Pens~Rokmar the Crackler"]=[[
=17991~Rokmar the Crackler~64~Humanoid~97155,169371
34970~at 20% health~~
31956~first after 8 sec, then every 20.5 sec~the tank~
31948~first after 15.5 sec, then every 26 sec~a random player~
35008~first after 10.5 sec, then every 19 sec~~
]],
["The Slave Pens~Quagmirran"]=[[
=17942~Quagmirran~64~Giant~102870,179334
40504~first after 9 sec, then every 19-25 sec~the tank~
32055~first after 20.5 sec, then every 22 sec~the tank~
38153~every 25 sec~a random player~
34780~first after 32 sec, then every 24.5 sec~~
]],
["The Slave Pens~Ahune"]=[[
=25740~Ahune~82~Elemental~539240
37752~at the start~~
46146~at the start~~
45954~at the start~~
46430~every 3 sec~~
46402~~~
46360~follows from another spell~~
46145~follows from another spell~~
46396~follows from another spell~~
+25865~Frozen Core~80~Elemental~504000
46430~every 3 sec~~
]],
["The Steamvault~Hydromancer Thespia"]=[[
=17797~Hydromancer Thespia~72~Humanoid~100351,141672
25033~first after 10 sec, then every 12-14.5 sec~a random player~
31481~first after 13.5 sec, then every 22-25.5 sec~a random player~
31718~first after 14.5 sec, then every 30-40 sec~a random player~
]],
["The Steamvault~Mekgineer Steamrigger"]=[[
=17796~Mekgineer Steamrigger~72~Mechanical~103320,125460
31485~first after 26.5 sec, then every 35-54 sec~the tank~
31486~every 6-17.5 sec~a random player~
35107~first after 14.5 sec, then every 22-34 sec~a random player~
26662~after 5 min~~
]],
["The Steamvault~Warlord Kalithresh"]=[[
=17798~Warlord Kalithresh~72~Humanoid~147600,236160
31534~every 20-36 sec~~
39061~first after 7-14 sec, then every 7.5-12.5 sec~a random player~
16172~first after 15 sec, then every 45-55 sec~the tank~
31543~first after 20 sec, then every 45 sec~~
]],
["The Underbog~Hungarfen"]=[[
=17770~Hungarfen~65~Giant~65054,109593
31673~at 20% health~~
38739~first after 6 sec, then every 8.5-11 sec~~H
+17990~Underbog Mushroom~65~~35484,59778
31698~every 2 sec~~
34168~every 2 sec~~
]],
["The Underbog~Ghaz'an"]=[[
=18105~Ghaz'an~65~Beast~59140,99630
34268~first after 3 sec, then every 7-9 sec~the tank~
34290~at the start, then every 7-9 sec~a random player~
34267~first after 6-10 sec, then every 7-9 sec~the tank~
15716~at 20% health~~
]],
["The Underbog~Swamplord Musel'ek"]=[[
=17826~Swamplord Musel'ek~65~Humanoid~53224,89652
22907~every 3 sec~the tank~
18813~every 15-30 sec~the tank~
34974~first after 10-15 sec, then every 20-30 sec~the tank~
31946~first after 30-40 sec, then every 12-16 sec~the tank~
31615~first after 30-40 sec, then every 12-16 sec~~
31623~first after 30-40 sec, then every 12-16 sec~~
]],
["The Underbog~The Black Stalker"]=[[
=17882~The Black Stalker~65~Beast~75696,127505
31704~first after 8-12 sec, then every 18-24 sec~~
31717~first after 6 sec, then every 9 sec~a random player~
31715~every 10 sec~a random player~
38755~every 10-15 sec~~H
31703~follows from another spell~~
]],
["Old Hillsbrad Foothills~Epoch Hunter"]=[[
=18096~Epoch Hunter~68~Dragonkin~98130,149445
31914~first after 8 sec, then every 20 sec~the tank~
31916~first after 2 sec, then every 30 sec~the tank~
33834~first after 20 sec, then every 30 sec~~
31475~first after 14 sec, then every 30 sec~~
]],
["Old Hillsbrad Foothills~Captain Skarloc"]=[[
=17862~Captain Skarloc~68~Humanoid~62796,95629
29427~first after 15 sec, then every 20 sec~~
29380~first after 6 sec, then every 10 sec~~
13005~first after 20 sec, then every 30 sec~the tank~
31904~first after 10 sec, then every 30 sec~~
38385~at the start, then every 20 sec~~H
8258~at the start~~
]],
["Old Hillsbrad Foothills~Lieutenant Drake"]=[[
=17848~Lieutenant Drake~68~Humanoid~78504,119556
31909~first after 4 sec, then every 25 sec~~
33789~first after 14 sec, then every 25 sec~the tank~
31911~first after 9 sec, then every 10 sec~the tank~
9080~first after 18 sec, then every 25 sec~the tank~
33792~at the start, then every 25 sec~a random player~
]],
["Magisters' Terrace~Selin Fireheart"]=[[
=24723~Selin Fireheart~71~Humanoid~157960,215400
44294~first after up to 2.5 sec, then every 10 sec~a random player~
44314~first after up to 2 sec, then every 2 sec~~
46153~first after up to 7.5 sec, then every 10 sec~a random player~H
44320~~~
]],
["Magisters' Terrace~Vexallus"]=[[
=24744~Vexallus~71~Elemental~143600,195296
46154~below 85% health, every 5 sec~~
44352~below 20% health, every 5 sec~~
44318~first after up to 5 sec, then every 8 sec~a random player~
44319~first after up to 5 sec, then every 5 sec~a random player~
]],
["Magisters' Terrace~Priestess Delrissa"]=[[
=24560~Priestess Delrissa~70~Humanoid~24592,33534
17843~first after up to 15 sec, then every 15 sec~~
44174~first after up to 10 sec, then every 7 sec~~
44291~first after up to 2 sec, then every 10 sec~~
14032~first after up to 5 sec, then every 10 sec~a random player~
27609~first after up to 7.5 sec, then every 12 sec~a random player~
46227~first after 4 sec, then every 1 sec~~H
+24553~Apoko~70~Humanoid~21518,29342
27621~first after up to 2 sec, then every 20 sec~~
44257~first after up to 4 sec, then every 20 sec~~
15786~first after up to 6 sec, then every 20 sec~~
46026~first after up to 10 sec, then every 2 min~~
27626~first after up to 14 sec, then every 15 sec~a random player~
44256~first after up to 12 sec, then every 15 sec~~
21401~first after up to 8 sec, then every 12 sec~the tank~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
+24554~Eramas Brightblaze~70~Humanoid~20190,27944
11428~first after up to 6 sec, then every 10 sec~the tank~
46182~first after up to 3 sec, then every 10 sec~the tank~
44120~first after up to 3 sec, then every 10 sec~the tank~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
+24555~Garaxxas~70~Demon~21518,29342
44271~first after up to 8 sec, then every 15 sec~the tank~
27634~first after up to 6 sec, then every 15 sec~the tank~
31942~first after up to 10 sec, then every 10 sec~the tank~
15620~at the start, then every 2.5 sec~the tank~
44286~first after up to 4 sec, then every 4 sec~the tank~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
44136~at the start~~
+24556~Zelfan~70~Demon~16152,22356
44272~first after up to 20 sec, then every 20 sec~the tank~
44137~first after up to 7 sec, then every 20 sec~the tank~
44274~first after up to 14 sec, then every 10 sec~~
44276~first after up to 10 sec, then every 1 min~~
46024~first after up to 5 sec, then every 20 sec~a random player~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
+24557~Kagani Nightstrike~70~Humanoid~20190,27944
12540~first after up to 5.5 sec, then every 15 sec~the tank~
27611~first after up to 6 sec, then every 10 sec~the tank~
44290~at the start, then every 30 sec~~
27613~first after 9 sec, then every 1 sec~the tank~
15657~first after 9 sec, then every 1 sec~the tank~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
27615~~the tank~
+24558~Ellrys Duskhallow~70~Humanoid~16152,22356
44267~first after up to 3 sec, then every 12 sec~a random player~
12471~at the start, then every 5 sec~the tank~
44141~first after up to 10 sec, then every 18 sec~a random player~
14875~first after up to 6 sec, then every 13 sec~a random player~
38595~first after up to 15 sec, then every 15 sec~a random player~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
44163~at the start~~
+24559~Warlord Salaris~70~Humanoid~26896,36676
27577~first after up to 6 sec, then every 10 sec~the tank~
27581~first after up to 10 sec, then every 16 sec~the tank~
27584~first after up to 18 sec, then every 15 sec~the tank~
44268~first after up to 4 sec, then every 10 sec~the tank~
23600~first after up to 8 sec, then every 15 sec~~
19134~at the start, then every 18 sec~~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
27578~at the start~~
+24561~Yazzai~70~Humanoid~21518,29342
13323~at the start, then every 20 sec~a random player~
44178~first after up to 8 sec, then every 20 sec~a random player~
44176~first after up to 12 sec, then every 12 sec~the tank~
12611~first after up to 10 sec, then every 10 sec~the tank~
15043~first after up to 3 sec, then every 8 sec~the tank~
14514~first after up to 5 sec, then every 15 sec~~
27619~at 35% health~~
15503~at 25% health~~
46227~first after 2 sec, then every 1 sec~~H
]],
["Magisters' Terrace~Kael'thas Sunstrider"]=[[
=24664~Kael'thas Sunstrider~72~Humanoid~177090,236120
44218~at 50% health~~
44224~at 50% health~~
44189~at the start, then every 3-4.5 sec~the tank~
44194~first after up to 15 sec, then every 1 min~~
44192~first after up to 22 sec, then every 25 sec~a random player~
46165~first after up to 50 sec, then every 50 sec~~H
36819~first after up to 50 sec, then every 50 sec~~
44265~~~
]],
["Shadow Labyrinth~Ambassador Hellmaw"]=[[
=18731~Ambassador Hellmaw~72~Demon~134685,184500
33551~every 23-30.5 sec~the tank~
33547~every 23-33 sec~~
34970~after 3 min~~H
30231~all the time~~
]],
["Shadow Labyrinth~Blackheart the Inciter"]=[[
=18667~Blackheart the Inciter~72~Humanoid~138375,184500
33676~first after 24 sec, then every 50-70 sec~~
33709~every 30-50 sec~a random player~
33707~every 17-26.5 sec~~
]],
["Shadow Labyrinth~Grandmaster Vorpil"]=[[
=18732~Grandmaster Vorpil~72~Humanoid~110681,138720
33841~every 9.5-20 sec~~
33563~first after 36.5 sec, then every 36.5-45 sec~~
33617~first after 36.5 sec, then every 36.5-45 sec~~
38791~every 17-28 sec~a random player~H
+19226~Void Traveler~69~Demon~2704,3493
33587~every 1 sec~~
33846~every 1 sec~~
33783~every 1 sec~~
]],
["Shadow Labyrinth~Murmur"]=[[
=18708~Murmur~72~Elemental~424350,572872
33923~first after 28 sec, then every 34-40 sec~~
33711~every 14.5-25.5 sec~a random player~
33689~first after 15-30 sec, then every 1 sec~a random player~
33657~every 6-18 sec~~
39365~first after 5 sec, then every 6-10 sec~~H
38797~every 3.5-9 sec~the tank~H
33332~all the time~~
33331~~~
]],
["The Black Morass~Chrono Lord Deja"]=[[
=17879~Chrono Lord Deja~72~Dragonkin~88545,118060
31457~first after 10 sec, then every 20 sec~the tank~
31467~first after 15 sec, then every 20 sec~~
31472~first after 20 sec, then every 25 sec~~
38540~first after 20 sec, then every 30 sec~~H
+21697~Infinite Chrono-Lord~72~Dragonkin~88545,118060
31457~first after 10 sec, then every 20 sec~the tank~
31467~first after 15 sec, then every 20 sec~~
31472~first after 20 sec, then every 25 sec~~
38540~first after 20 sec, then every 30 sec~~H
]],
["The Black Morass~Temporus"]=[[
=17880~Temporus~72~Dragonkin~110700,147600
31458~first after 12 sec, then every 20 sec~~
31464~first after 5 sec, then every 10 sec~the tank~
31475~every 20 sec~~
38592~first after 28 sec, then every 30 sec~~H
+21698~Infinite Timereaver~72~Dragonkin~110700,147600
31458~first after 12 sec, then every 20 sec~~
31464~first after 5 sec, then every 10 sec~the tank~
31475~every 20 sec~~
38592~first after 28 sec, then every 30 sec~~H
]],
["The Black Morass~Aeonus"]=[[
=17881~Aeonus~72~Dragonkin~147600,199260
40504~first after 5 sec, then every 10 sec~the tank~
31473~every 20 sec~the tank~
31422~first after 15 sec, then every 25 sec~~
37605~every 30 sec~~
]],
["The Botanica~Commander Sarannis"]=[[
=17976~Commander Sarannis~72~Humanoid~110700,149445
34794~first after up to 20 sec, then every 27 sec~the tank~
34799~first after up to 10 sec, then every 17 sec~the tank~
34803~every 1-60 sec~~
]],
["The Botanica~High Botanist Freywinn"]=[[
=17975~High Botanist Freywinn~72~Humanoid~92972,125513
34759~every 6 sec~~
34761~every 6 sec~~
34762~every 6 sec~~
34763~every 6 sec~~
34557~first after 30 sec, then every 75 sec~~
34550~first after 30 sec, then every 75 sec~~
34551~first after 30 sec, then every 75 sec~~
]],
["The Botanica~Thorngrin the Tender"]=[[
=17978~Thorngrin the Tender~72~Demon~73788,99613
34661~first after 6 sec, then every 30 sec~a random player~
34659~first after 18 sec, then every 22 sec~~
34670~first after 15 sec, then every 30 sec~~
]],
["The Botanica~Laj"]=[[
=17980~Laj~72~Elemental~121770,164390
34697~first after up to 5 sec, then every 25 sec~the tank~
34681~first after up to 20 sec, then every 30 sec~~
34682~first after up to 20 sec, then every 30 sec~~
]],
["The Botanica~Warp Splinter"]=[[
=17977~Warp Splinter~72~Elemental~132840,179334
36705~first after 8 sec, then every 20 sec~~
34716~first after 15 sec, then every 30 sec~~
34741~first after 20 sec, then every 40 sec~~
]],
["The Mechanar~Mechano-Lord Capacitus"]=[[
=19219~Mechano-Lord Capacitus~72~Mechanical~121770,258300
35161~first after 6 sec, then every 20 sec~the tank~
39096~first after 15 sec, then every 30 sec~~H
35159~first after 15 sec, then every 20 sec~~
35158~first after 15 sec, then every 20 sec~~
39088~follows from another spell~~
39091~follows from another spell~~
26662~after 3 min~~
]],
["The Mechanar~Nethermancer Sepethrea"]=[[
=19221~Nethermancer Sepethrea~72~Humanoid~97400,131489
35314~every 15-25 sec~the tank~
35250~first after 20-30 sec, then every 25-35 sec~the tank~
35275~at the start~~
+20481~Raging Flames~72~Elemental~121770,164390
35268~every 20-30 sec~~
]],
["The Mechanar~Pathaleon the Calculator"]=[[
=19220~Pathaleon the Calculator~72~Humanoid~100351,135474
36992~at 20% health~~
36021~first after 12 sec, then every 18 sec~a random player~
36022~first after 16 sec, then every 15 sec~~
35280~first after 10-16 sec, then every 27-40 sec~a random player~
35289~first after 25 sec, then every 40-90 sec~~
15453~first after 8 sec, then every 12 sec~~H
35285~first after 10-16 sec, then every 45-50 sec~~
]],
["The Mechanar~Gatewatcher Gyro-Kill"]=[[
=19218~Gatewatcher Gyro-Kill~72~Demon~92250,124538
35311~first after 10 sec, then every 12-14 sec~the tank~
35318~first after 20 sec, then every 25 sec~a random player~
35322~first after 30 sec, then every 25 sec~~
]],
["The Mechanar~Gatewatcher Iron-Hand"]=[[
=19710~Gatewatcher Iron-Hand~72~Demon~121770,164390
35311~first after 15 sec, then every 20 sec~the tank~
35327~first after 35 sec, then every 40 sec~~
35322~every 25 sec~~
]],
["The Mechanar~Gatewatcher Gyro-Kill and Iron-Hand"]=[[
=19218~Gatewatcher Gyro-Kill~72~Demon~92250,124538
35311~first after 10 sec, then every 12-14 sec~the tank~
35318~first after 20 sec, then every 25 sec~a random player~
35322~first after 30 sec, then every 25 sec~~
=19710~Gatewatcher Iron-Hand~72~Demon~121770,164390
35311~first after 15 sec, then every 20 sec~the tank~
35327~first after 35 sec, then every 40 sec~~
35322~every 25 sec~~
]],
["The Arcatraz~Zereketh the Unbound"]=[[
=20870~Zereketh the Unbound~72~Demon~118060,159381
36119~every 11-29 sec~a random player~
36127~every 12-22 sec~~
36123~first after 6-12 sec, then every 13-27 sec~a random player~
]],
["The Arcatraz~Dalliah the Doomsayer"]=[[
=20885~Dalliah the Doomsayer~72~Demon~132840,177120
36173~first after 8-12 sec, then every 17-35 sec~the tank~
36142~every 20-30 sec~~
36144~every 20-30 sec~~
39016~every 11-30 sec~the tank~H
]],
["The Arcatraz~Wrath-Scryer Soccothrates"]=[[
=20886~Wrath-Scryer Soccothrates~72~Demon~132840,177120
36512~first after 30-35 sec, then every 20-35 sec~~
35754~first after 30-35 sec, then every 20-35 sec~~
35769~first after 30-35 sec, then every 20-35 sec~~
35759~every 8.5-22 sec~the tank~
36051~all the time~~
]],
["The Arcatraz~Harbinger Skyriss"]=[[
=20912~Harbinger Skyriss~72~~147575,194799
36931~at 66% health~~
36932~at 33% health~~
36924~every 10 sec~a random player~
39415~first after 15 sec, then every 25 sec~a random player~
37162~every 30 sec~a random player~
39020~first after 25 sec, then every 30 sec~a random player~H
]],
["Magtheridon's Lair~Magtheridon"]=[[
=17257~Magtheridon~??~Demon~3372866
36449~at 30% health~~
30619~every 1-16.5 sec~the tank~
30541~every 11-39 sec~~
30657~every 56.5-64.5 sec~~
30616~every 54.5-55.5 sec~~
44032~follows from another spell~~
30410~follows from another spell~~
27680~~~
+17516~Magtheridon's Room~60~~2884
30631~after 5 sec~~
]],
["Karazhan~Attumen the Huntsman"]=[[
=15550~Attumen the Huntsman~??~Undead~265580
29832~every 15-25 sec~the tank~
29833~every 25-45 sec~a random player~
29770~at 25% health~~
29847~every 10-25 sec~~
29711~every 25-35 sec~the tank~
29799~every 1 sec~~
+16151~Midnight~??~Undead~265580
29714~at 95% health~~
29770~at 25% health~~
29711~every 15-25 sec~the tank~
]],
["Karazhan~Moroes"]=[[
=15687~Moroes~??~Undead~270892
37023~at 30% health~~
29448~every 30 sec~~
34694~first after 20 sec, then every 25-40 sec~the tank~
29425~first after 13 sec, then every 25-40 sec~the tank~
26662~after 10 min~~
]],
["Karazhan~Maiden of Virtue"]=[[
=16457~Maiden of Virtue~??~~297430
29511~first after 25 sec, then every 25-35 sec~~
29522~first after 8 sec, then every 8-18 sec~a random player~
32445~first after 15 sec, then every 20-25 sec~a random player~
26662~after 10 min~~
]],
["Karazhan~The Big Bad Wolf"]=[[
=17521~The Big Bad Wolf~??~Humanoid~265580
30768~first after 30 sec, then every 40 sec~a random player~
30755~first after 30 sec, then every 40 sec~~
30752~every 25-35 sec~~
30761~first after 5 sec, then every 25-30 sec~the tank~
]],
["Karazhan~Romulo"]=[[
=17533~Romulo~??~Undead~132790
30815~first after 15 sec, then every 15-30 sec~a random player~
30841~first after 20 sec, then every 20-40 sec~~
30817~first after 25 sec, then every 15-25 sec~a random player~
30822~first after 10 sec, then every 10-20 sec~the tank~
]],
["Karazhan~Julianne"]=[[
=17534~Julianne~??~Undead~106225
30890~first after 30 sec, then every 30-45 sec~a random player~
30887~first after 15 sec, then every 15-45 sec~~
30889~first after 5 sec, then every 5-30 sec~a random player~
30878~first after 25 sec, then every 45-60 sec~~
30907~~~
]],
["Karazhan~The Crone"]=[[
=18168~The Crone~??~Humanoid~106225
32337~every 8 sec~the tank~
]],
["Karazhan~The Curator"]=[[
=15691~The Curator~??~Mechanical~488635
30403~at 15% health~~
30407~after 10 min~~
30383~first after 10 sec, then every 7-15 sec~the tank~
30254~first after 6 sec, then every 10 sec~~
]],
["Karazhan~Terestian Illhoof"]=[[
=15688~Terestian Illhoof~??~Demon~489020
30115~every 30 sec~a random player~
30120~every 30 sec~a random player~
30055~first after 5 sec, then every 10 sec~the tank~
30171~after 10 sec~~
30066~all the time~~
30065~follows from another spell~~
32965~after 10 min~~
+17229~Kil'rek~70~Demon~41076
30053~first after 2 sec, then every 10-20 sec~the tank~
+17248~Demon Chains~70~~9780
30206~~~
]],
["Karazhan~Shade of Aran"]=[[
=16524~Shade of Aran~??~Undead~594832
32453~at the start, then every 2 sec~~
29961~first after 5 sec, then every 5-20 sec~~
29991~first after 5 sec, then every 5-20 sec~a random player~
29967~first after 6 sec, then every 35-40 sec~~
29962~at 40% health~~
29955~at the start, then every 2 sec~~
29953~at the start, then every 2 sec~~
29954~at the start, then every 2 sec~~
29973~first after 6 sec, then every 35-40 sec~~
30004~first after 6 sec, then every 35-40 sec~~
29978~~~
29963~~~
29975~~~
30024~~~
32265~at the start~~
30035~at the start~~
29949~follows from another spell~~
]],
["Karazhan~Netherspite"]=[[
=15689~Netherspite~??~Dragonkin~782460
38549~first after 10 sec, then every 90 sec~~
30522~first after 10 sec, then every 90 sec~~
37063~every 15 sec~a random player~
39833~after 1 min~~
38523~every 5 sec~a random player~
38688~after 9 min~~
38684~after 9 min~~
]],
["Karazhan~Prince Malchezaar"]=[[
=15690~Prince Malchezaar~??~Demon~796740
12787~at 60% health~~
30901~below 60% health, every 5-10 sec~the tank~
30891~at 30% health~~
39095~below 30% health, every 20-30 sec~a random player~
30854~below 30% health, every 20 sec~a random player~
33814~first after 40 sec, then every 15-45 sec~~
30843~every 30 sec~~
30852~first after 35.5 sec, then every 30 sec~~
30834~first after 40 sec, then every 15-45 sec~~
+17646~Netherspite Infernal~75~Demon~7443
30859~~~
]],
["Karazhan~Nightbane"]=[[
=17225~Nightbane~??~Undead~929530
30129~first after 18-25 sec, then every 20 sec~a random player~
30210~first after 25-35 sec, then every 20 sec~the tank~
36922~first after 45 sec, then every 32-40 sec~~
25653~first after 12 sec, then every 15 sec~a random player~
30131~first after 5 sec, then every 6-12 sec~the tank~
30282~first after 25 sec, then every 3 sec~~
30170~every 2 sec~~
37057~every 6 sec~a random player~
37098~~~
30130~~a random player~
]],
["Karazhan~Hyakiss the Lurker"]=[[
=16179~Hyakiss the Lurker~73~Beast~185906
29901~first after 5 sec, then every 12-18 sec~the tank~
29896~first after 9 sec, then every 15 sec~a random player~
29904~first after 4 sec, then every 12-18 sec~~
29905~first after 7 sec, then every 12-18 sec~~
29903~first after 10 sec, then every 20 sec~the nearest player~
29906~first after 3 sec, then every 10.5 sec~the tank~
22766~all the time~~
29321~~the tank~
]],
["Karazhan~Shadikith the Glider"]=[[
=16180~Shadikith the Glider~73~Beast~185906
29901~first after 5 sec, then every 12-18 sec~the tank~
29896~first after 9 sec, then every 15 sec~a random player~
29904~first after 4 sec, then every 12-18 sec~~
29905~first after 7 sec, then every 12-18 sec~~
29903~first after 10 sec, then every 20 sec~the nearest player~
29906~first after 3 sec, then every 10.5 sec~the tank~
22766~all the time~~
29321~~the tank~
]],
["Karazhan~Rokad the Ravager"]=[[
=16181~Rokad the Ravager~73~Demon~159348
29901~first after 5 sec, then every 12-18 sec~the tank~
29896~first after 9 sec, then every 15 sec~a random player~
29904~first after 4 sec, then every 12-18 sec~~
29905~first after 7 sec, then every 12-18 sec~~
29903~first after 10 sec, then every 20 sec~the nearest player~
29906~first after 3 sec, then every 10.5 sec~the tank~
22766~all the time~~
29321~~the tank~
]],
["Karazhan~Prince Tenris Mirkblood"]=[[
=28194~Prince Tenris Mirkblood~73~Undead~398370
51208~at 50% health~~
51135~below 45% health, every 15-40 sec~~
50883~first after 1-5 sec, then every 20-50 sec~~
50923~first after up to 30 sec, then every 15-40 sec~~
51280~every 6-15 sec~~
50846~~~
50844~follows from another spell~~
+28232~Sanguine Spirit~70~Undead~4890
50993~after 3 sec~~
]],
["Serpentshrine Cavern~Hydross the Unstable"]=[[
=21216~Hydross the Unstable~??~Elemental~2390220
40583~first after 90 sec, then every 15 sec~~
38246~first after 12 sec, then every 9.5-33 sec~a random player~
40584~first after 90 sec, then every 15 sec~~
38235~first after 12 sec, then every 9.5-33 sec~a random player~
36459~all the time~~
36461~~~
27680~after 10 min~~
]],
["Serpentshrine Cavern~The Lurker Below"]=[[
=21217~The Lurker Below~??~Beast~2655800
37478~first after 11 sec, then every 10-55 sec~a random player~
37660~first after 18 sec, then every 34-68.5 sec~~
37429~every 1 min~~
37138~~a random player~
]],
["Serpentshrine Cavern~Leotheras the Blind"]=[[
=21215~Leotheras the Blind~??~Humanoid~2655800
37640~every 30-35 sec~~
37676~~~
37674~~the tank~
37548~follows from another spell~~
26662~~~
+21857~Inner Demon~70~Demon~7274
39309~every 6 sec~the tank~
]],
["Serpentshrine Cavern~Fathom-Lord Karathress"]=[[
=21214~Fathom-Lord Karathress~??~Humanoid~1274700
38449~at 75% health~~
38441~first after 10 sec, then every 6 sec~a random player~
38445~first after 25 sec, then every 20-40 sec~~
24318~after 10 min~~
+21964~Fathom-Guard Caribdis~71~Humanoid~603120
38335~first after 28 sec, then every 6-20 sec~~
38358~first after 23 sec, then every 24-33 sec~~
38330~every 20 sec~~
+21965~Fathom-Guard Tidalvess~71~Humanoid~603120
38236~first after 16 sec, then every 13.5-24 sec~~
38304~first after 16 sec, then every 13.5-24 sec~~
38306~first after 16 sec, then every 13.5-24 sec~~
38234~first after 11 sec, then every 11-14.5 sec~the tank~
+21966~Fathom-Guard Sharkkis~71~Humanoid~603120
38374~first after 2.5 sec, then every 5 sec~a random player~
38366~first after 20.5 sec, then every 12-26.5 sec~a random player~
29436~first after 6 sec, then every 6-22 sec~a random player~
38373~first after 41 sec, then every 40-46 sec~~
38371~first after 41 sec, then every 40-46 sec~~
38433~first after 14.5 sec, then every 30.5 sec~~
38431~first after 14.5 sec, then every 30.5 sec~~
]],
["Serpentshrine Cavern~Morogrim Tidewalker"]=[[
=21213~Morogrim Tidewalker~??~Giant~3983700
37730~first after 10 sec, then every 20 sec~the tank~
38028~first after 20 sec, then every 25 sec~~
37764~first after 40 sec, then every 45-60 sec~~
39813~first after 40 sec, then every 45-60 sec~~
]],
["Serpentshrine Cavern~Lady Vashj"]=[[
=21212~Lady Vashj~??~Humanoid~3399200
38509~first after 14.5 sec, then every 11-25 sec~the tank~
38280~first after 18 sec, then every 7-27 sec~a random player~
38316~first after 25.5 sec, then every 18-51.5 sec~~
38145~every 2.5-12.5 sec~a random player~
38017~every 2.5 sec~~
38112~~~
38310~~the tank~
37770~~the tank~
38574~follows from another spell~~
]],
["Black Temple~High Warlord Naj'entus"]=[[
=22887~High Warlord Naj'entus~??~Humanoid~2655800
39992~first after up to 10 sec, then every 15 sec~~
39837~first after up to 21 sec, then every 20 sec~a random player~
39872~first after up to 1 min, then every 1 min~~
39835~follows from another spell~~
39878~follows from another spell~~
26662~at the start~~
]],
["Black Temple~Supremus"]=[[
=22898~Supremus~??~Demon~3186960
40126~first after 20 sec, then every 15-20 sec~~
41926~first after 8-15 sec, then every 1.5-15 sec~~
40276~first after 5 sec, then every 10-18 sec~a random player~
41581~at the start, then every 10 sec~a random player~
41922~at the start~~
26662~first after up to 15 min, then every 5 min~~
]],
["Black Temple~Shade of Akama"]=[[
=22841~Shade of Akama~??~Humanoid~701131
41602~~~
40607~~~
+23191~Akama~??~Humanoid~1001550
39945~first after up to 2 sec, then every 10-15 sec~the tank~
40874~first after up to 5 sec, then every 4-15 sec~the tank~
34189~all the time~~
+23210~Creature Generator (Akama)~70~~4890
42035~every 50-60 sec~~
40474~every 30-40 sec~~
40476~every 30-35 sec~~
+23215~Ashtongue Sorcerer~71~Humanoid~70378
40401~~~
+23421~Ashtongue Channeler~71~Humanoid~87972
40401~every 3.5 sec~~
]],
["Black Temple~Teron Gorefiend"]=[[
=22871~Teron Gorefiend~??~Undead~3505425
40239~first after 20-30 sec, then every 20-50 sec~a random player~
40188~first after 5-10 sec, then every 35 sec~~
40243~first after 17-22 sec, then every 10-26 sec~~
40251~first after up to 10 sec, then every 30-50 sec~a random player~
40266~follows from another spell~~
40268~follows from another spell~~
40270~follows from another spell~~
45078~first after up to 10 min, then every 5 min~~
+23109~Vengeful Spirit~70~Undead~4890
40325~~~
40157~~~
40175~~~
40314~~~
40322~~~
]],
["Black Temple~Gurtogg Bloodboil"]=[[
=22948~Gurtogg Bloodboil~??~Humanoid~3983700
40484~first after up to 1 min, then every 90 sec~~
42005~first after up to 10 sec, then every 10 sec~~
40595~first after up to 38 sec, then every 30 sec~the tank~
40597~first after up to 14 sec, then every 20 sec~the tank~
40599~first after up to 5 sec, then every 15 sec~the tank~
40594~first after up to 1 min, then every 90 sec~a random player~
40616~first after up to 1 min, then every 90 sec~a random player~
41625~first after up to 1 min, then every 90 sec~a random player~
40603~first after up to 1 min, then every 90 sec~~
40569~first after up to 1 min, then every 90 sec~a random player~
40618~first after up to 1 min, then every 90 sec~~
40602~first after up to 1 min, then every 90 sec~the tank~
40491~first after 28 sec, then every 30 sec~the tank~
45078~after 10 min~~
]],
["Black Temple~Essence of Anger"]=[[
=23420~Essence of Anger~??~~2124640
41376~first after up to 15 sec, then every 25 sec~~
41545~first after up to 10 sec, then every 10 sec~the tank~
41364~first after up to 1 sec, then every 1 sec~~
41337~at the start~~
+22856~Reliquary of the Lost~??~~4249000
41488~~~
41493~~~
41496~~~
+23418~Essence of Suffering~??~~1593480
41305~first after up to 45 sec, then every 45 sec~~
41303~first after up to 25 sec, then every 30 sec~~
41292~at the start~~
41296~at the start~~
+23419~Essence of Desire~??~~2124640
41410~first after up to 28 sec, then every 31 sec~the tank~
41426~first after 8-12 sec, then every 1 sec~the tank~
41431~first after up to 13 sec, then every 15 sec~~
41350~at the start~~
]],
["Black Temple~Mother Shahraz"]=[[
=22947~Mother Shahraz~??~Demon~3186750
40810~first after up to 4 sec, then every 30 sec~the tank~
40880~at the start, then every 15 sec~~
40882~at the start, then every 15 sec~~
40883~at the start, then every 15 sec~~
40891~at the start, then every 15 sec~~
40896~at the start, then every 15 sec~~
40897~at the start, then every 15 sec~~
40823~first after up to 30 sec, then every 30 sec~~
40869~first after up to 50 sec, then every 1 min~~
45078~at the start~~
]],
["Black Temple~Gathios the Shatterer"]=[[
=22949~Gathios the Shatterer~??~Humanoid~1062250
41450~first after 10 sec, then every 15 sec~~
41451~first after 10 sec, then every 15 sec~~
41452~every 1 min~~
41453~every 1 min~~
41541~first after 4 sec, then every 30 sec~~
41468~first after 6 sec, then every 20 sec~~
41469~first after 2 sec, then every 20 sec~~
41459~first after 2 sec, then every 20 sec~~
41467~first after 15 sec, then every 16-20 sec~the tank~
41924~~~
+23426~The Illidari Council~70~~4890200
41333~every 3 sec~~
41499~~~
]],
["Black Temple~High Nethermancer Zerevor"]=[[
=22950~High Nethermancer Zerevor~??~Humanoid~1062250
41481~first after up to 25 sec, then every 40 sec~a random player~
41483~first after up to 15 sec, then every 3 sec~the tank~
41482~first after up to 5 sec, then every 40 sec~a random player~
41524~first after up to 10 sec, then every 10 sec~~
41478~every 1 sec~~
41924~~~
+23426~The Illidari Council~70~~4890200
41333~every 3 sec~~
41499~~~
]],
["Black Temple~Lady Malande"]=[[
=22951~Lady Malande~??~Humanoid~1062250
41455~every 20 sec~~
41475~first after 10 sec, then every 40 sec~~
41472~first after 5 sec, then every 20 sec~a random player~
41471~first after 15 sec, then every 3 sec~the tank~
41924~~~
+23426~The Illidari Council~70~~4890200
41333~every 3 sec~~
41499~~~
]],
["Black Temple~Veras Darkshadow"]=[[
=22952~Veras Darkshadow~??~Humanoid~1327900
41480~first after 10 sec, then every 1 min~~
41476~first after 10 sec, then every 1 min~~
41924~~~
+23426~The Illidari Council~70~~4890200
41333~every 3 sec~~
41499~~~
]],
["Black Temple~Illidan Stormrage"]=[[
=22917~Illidan Stormrage~??~Demon~4249280
40832~every 26-35 sec~the tank~
40904~every 32 sec~the tank~
41917~every 25-30 sec~a random player~
40598~every 2.5 sec~a random player~
40834~every 24 sec~~
41117~every 100 sec~~
41078~every 2.5 sec~the tank~
41126~every 19.5 sec~~
40683~every 100 sec~~
40693~every 45 sec~~
40647~~~
40403~~~
39635~~~
40585~~a random player~
40903~follows from another spell~~
41915~follows from another spell~~
41466~follows from another spell~~
39869~follows from another spell~~
40506~follows from another spell~~
41080~follows from another spell~~
45078~at the start~~
+22996~Blade of Azzinoth~??~~4890
39855~~~
+22997~Flame of Azzinoth~??~Demon~796740
40637~first after 10-20 sec, then every 15-20 sec~~
42003~first after up to 10 sec, then every 5-20 sec~a random player~
40631~first after 10-20 sec, then every 15-20 sec~the tank~
+23089~Akama~73~Humanoid~303500
40536~first after 12-18 sec, then every 16-24 sec~the tank~
40535~below 20% health, every 5-10 sec~~
]],
["Gruul's Lair~High King Maulgar"]=[[
=18831~High King Maulgar~??~Humanoid~531160
33232~at 50% health~~
26561~below 50% health, every 35 sec~a random player~
16508~below 50% health, every 20.5-29 sec~the tank~
39144~first after 9.5 sec, then every 9.5-12 sec~the tank~
33230~first after 15.5 sec, then every 16-19 sec~the tank~
33238~first after 67 sec, then every 45-60 sec~~
+18832~Krosh Firehand~??~Humanoid~212450
33054~at the start, then every 30.5 sec~~
33051~every 3.5 sec~the tank~
33061~every 7 sec~~
+18834~Olm the Summoner~??~Humanoid~212450
33131~at the start, then every 48.5 sec~~
33129~every 6 sec~the tank~
33130~below 90% health, every 6-13.5 sec~a random player~
+18835~Kiggler the Crazed~??~Humanoid~212450
36152~at the start, then every 2.5 sec~the tank~
33175~first after 29 sec, then every 7-20.5 sec~the tank~
33173~first after 23 sec, then every 11 sec~the tank~
33237~every 30 sec~~
+18836~Blindeye the Seer~??~Humanoid~212450
33144~every 7 sec~~
33147~first after 37.5 sec, then every 54.5-63 sec~~
33152~first after 37.5 sec, then every 54.5-63 sec~~
]],
["Gruul's Lair~Gruul the Dragonkiller"]=[[
=19044~Gruul the Dragonkiller~??~Humanoid~2390220
36300~every 30.5 sec~~
36297~every 40-55.5 sec~~
33813~first after 5.5 sec, then every 8.5 sec~the tank~
33525~first after 35 sec, then every 1 min~~
33654~first after 35 sec, then every 1 min~~
36240~~a random player~
]],
["Hyjal Summit~Rage Winterchill"]=[[
=17767~Rage Winterchill~??~Undead~2974300
31256~first after 18-24 sec, then every 30-45 sec~~
31249~first after 5-9 sec, then every 9-15 sec~a random player~
31250~first after 12-17 sec, then every 25-30 sec~a random player~
31258~first after 21-28 sec, then every 45 sec~a random player~
26662~first after 10 min, then every 5 min~~
]],
["Hyjal Summit~Anetheron"]=[[
=17808~Anetheron~??~Demon~2974300
31306~first after 20-28 sec, then every 10-15 sec~a random player~
31298~first after 25-32 sec, then every 35-48 sec~a random player~
31299~first after 30-48 sec, then every 50-55 sec~a random player~
31302~~~
31285~follows from another spell~~
26662~first after 10 min, then every 5 min~~
]],
["Hyjal Summit~Kaz'rogal"]=[[
=17888~Kaz'rogal~??~Demon~2974300
31436~every 6-21 sec~the tank~
31480~first after 12-18 sec, then every 1 sec~~
31477~first after 15 sec, then every 12-20 sec~a random player~
31447~after 45 sec~~
]],
["Hyjal Summit~Azgalor"]=[[
=17842~Azgalor~??~Demon~2974300
31345~first after 10-16 sec, then every 8-16 sec~the tank~
31340~first after 20-25 sec, then every 12-35 sec~a random player~
31344~first after 30 sec, then every 18-20 sec~~
31347~every 45-55 sec~~
26662~first after 10 min, then every 5 min~~
]],
["Hyjal Summit~Archimonde"]=[[
=17968~Archimonde~??~Demon~3186750
38528~at 10% health~~
39349~below 10% health, every 1.5 sec~~
32111~below 10% health, every 3 sec~the tank~
35354~below 10% health, every 3 sec~the tank~
32014~first after 25-35 sec, then every 25-40 sec~a random player~
31972~first after 25-35 sec, then every 5-25 sec~a random player~
31970~first after 40 sec, then every 42 sec~~
32052~~~
31945~~~
]],
["Sunwell Plateau~Sathrovarr the Corruptor"]=[[
=24892~Sathrovarr the Corruptor~??~Demon~2018275
45031~first after up to 7 sec, then every 9 sec~the tank~
45032~first after up to 40 sec, then every 40 sec~~
45029~first after up to 20 sec, then every 9 sec~the tank~
44807~~~
+24850~Kalecgos~??~Dragonkin~2018275
45018~first after up to 8 sec, then every 8 sec~~
44799~first after up to 15 sec, then every 15 sec~the tank~
45122~first after up to 25 sec, then every 15 sec~the tank~
44869~first after up to 13 sec, then every 20-30 sec~~
44807~~~
]],
["Sunwell Plateau~Brutallus"]=[[
=24882~Brutallus~??~Demon~7351254
45150~first after up to 11 sec, then every 12 sec~the tank~
45185~first after up to 30 sec, then every 30 sec~the tank~
46394~first after up to 20 sec, then every 20 sec~a random player~
45884~follows from another spell~~
26662~after 6 min~~
]],
["Sunwell Plateau~Felmyst"]=[[
=25038~Felmyst~??~Undead~4903346
19983~every 7.5 sec~the tank~
45866~every 30-39 sec~the tank~
45855~every 18-43 sec~~
45661~every 26-53 sec~a random player~
47002~~~
45495~~~
45078~after 10 min~~
+25265~Demonic Vapor~73~~4399
45411~~~
+25267~Demonic Vapor (Trail)~73~~4399
45399~all the time~~
45400~~~
]],
["Sunwell Plateau~Lady Sacrolash"]=[[
=25165~Lady Sacrolash~??~Demon~2018275
45342~every 30-35 sec~a random player~
45248~first after up to 10 sec, then every 10 sec~~
45256~first after up to 25 sec, then every 20-25 sec~the tank~
45329~first after 36 sec, then every 30-35 sec~~
45232~~~
45366~~~
46587~after 6 min~~
]],
["Sunwell Plateau~Entropius"]=[[
=25840~Entropius~??~Demon~1434132
46269~every 8-29 sec~a random player~
46282~every 14-29 sec~a random player~
+25741~M'uru~??~~1912176
46009~at the start~~
45998~at the start~~
46177~~~
46217~~~
26662~at the start~~
+25744~Dark Fiend~70~~2835
45934~all the time~~
+25855~Singularity~73~~5312
46228~all the time~~
]],
["Sunwell Plateau~Kil'jaeden"]=[[
=25315~Kil'jaeden~??~Demon~9347800
45892~at 25% health~~
46680~at 25% health~~
45737~below 85% health, every 20 sec~~
46605~below 85% health, every 45 sec~~
45921~below 55% health, every 45 sec~~
46474~at 25% health~~
45800~at 25% health~~
45442~at the start, then every 4-5 sec~the tank~
45664~first after up to 7 sec, then every 15-30 sec~a random player~
45641~first after up to 9 sec, then every 20-40 sec~~
45825~at 85% health~~
47113~all the time~~
46548~all the time~~
45891~follows from another spell~~
45746~follows from another spell~~
45836~follows from another spell~~
45839~follows from another spell~~
]],
["Sunwell Plateau~Grand Warlock Alythess"]=[[
=25166~Grand Warlock Alythess~??~Demon~2018275
45235~at the start, then every 4 sec~the tank~
45230~first after 21 sec, then every 21-34 sec~~
46771~every 10-15 sec~~
45329~every 20-26 sec~a random player~
45342~first after 20 sec, then every 30-35 sec~~
45366~~~
46587~after 6 min~~
]],
["Tempest Keep (The Eye)~Al'ar"]=[[
=19514~Al'ar~??~Elemental~2124640
35410~every 1 min~the tank~
35412~every 30 sec~a random player~
34121~every 2 sec~~
34341~~~
35181~~a random player~
34229~~~
45078~after 10 min~~
]],
["Tempest Keep (The Eye)~Void Reaver"]=[[
=19516~Void Reaver~??~Mechanical~3186750
34162~first after 8.5 sec, then every 12-16 sec~~
34172~first after 3.5 sec, then every 2.5-6.5 sec~a random player~
25778~first after 14.5 sec, then every 20.5-22.5 sec~the tank~
26662~after 10 min~~
]],
["Tempest Keep (The Eye)~High Astromancer Solarian"]=[[
=18805~High Astromancer Solarian~??~Humanoid~2124500
39329~below 20% health, every 7 sec~the tank~
34322~below 20% health, every 12 sec~~
39117~at 20% health~~
33031~first after 3.5 sec, then every 1-7.5 sec~a random player~
42783~first after 22 sec, then every 22-23.5 sec~a random player~
33009~first after 34 sec, then every 34-48 sec~~
33365~first after 52 sec, then every 87.5-91 sec~~
]],
["Tempest Keep (The Eye)~Kael'thas Sunstrider"]=[[
=19622~Kael'thas Sunstrider~??~Humanoid~2549400
36805~every 2.5-7.5 sec~the tank~
36735~every 30-50.5 sec~a random player~
36723~every 61.5-96.5 sec~~
35941~every 90 sec~~
35865~every 90 sec~~
35869~every 3.5 sec~~
36815~every 10 sec~~
36797~every 23-26 sec~~
36834~every 23-26 sec~~
36819~every 4 sec~the tank~
36450~~~
+20060~Lord Sanguinar~??~Humanoid~191218
44863~first after up to 2 sec, then every 30-40 sec~~
+20062~Grand Astromancer Capernian~??~Humanoid~133837
36971~at the start, then every 2.5 sec~the tank~
37018~first after 7-10 sec, then every 18.5-20.5 sec~a random player~
36970~first after up to 3 sec, then every 6 sec~a random player~
+20063~Master Engineer Telonicus~??~Humanoid~191218
37036~at the start, then every 3.5-7 sec~the tank~
+20064~Thaladred the Darkener~??~Humanoid~191218
36966~first after 4-19.5 sec, then every 15.5-49 sec~the tank~
36965~first after 3-6 sec, then every 15.5-49 sec~the tank~
30225~first after 3-6 sec, then every 3.5-15 sec~~
]],
["Zul'Aman~Akil'zon"]=[[
=23574~Akil'zon~??~Humanoid~934780
43622~first after 10-20 sec, then every 10-18 sec~a random player~
43621~every 20-30 sec~a random player~
43661~first after 10-20 sec, then every 12-17 sec~the tank~
43648~every 1 min~a random player~
45078~at the start~~
+24858~Soaring Eagle~70~Beast~2445
44732~~~
]],
["Zul'Aman~Nalorakk"]=[[
=23576~Nalorakk~??~Humanoid~958744
42402~every 15-20 sec~a random player~
42384~every 15-25 sec~the tank~
42389~every 6-34 sec~the tank~
42377~after 45-50 sec~~
42395~every 4-26 sec~the tank~
42397~every 6-21 sec~the tank~
42398~every 11-24 sec~~
45078~after 10 min~~
]],
["Zul'Aman~Jan'alai"]=[[
=23578~Jan'alai~??~Humanoid~717066
43144~at 35% health~~
44779~at 20% health~~
43140~first after up to 8 sec, then every 8 sec~a random player~
43113~first after up to 30 sec, then every 20-40 sec~~
42630~first after up to 30 sec, then every 20-40 sec~~
43096~first after up to 30 sec, then every 20-40 sec~~
45078~at the start~~
+23818~Amani'shi Hatcher~70~Humanoid~4890
42471~every 5 sec~~
]],
["Zul'Aman~Halazzi"]=[[
=23577~Halazzi~??~Humanoid~431568
43143~at 20% health~~
43267~every 5-15 sec~the tank~
44054~at 20% health~~
43305~every 10-15 sec~a random player~
43303~every 10-15 sec~a random player~
43302~every 20 sec~~
45078~after 10 min~~
43139~every 20-35 sec~~
]],
["Zul'Aman~Hex Lord Malacrass"]=[[
=24239~Hex Lord Malacrass~??~Humanoid~573615
44131~below 80% health, every 30 sec~~
43383~first after up to 30 sec, then every 40 sec~~
43501~first after up to 30 sec, then every 40 sec~a random player~
+24240~Alyson Antille~70~Humanoid~68465
43577~first after up to 10 sec, then every 10 sec~~
43575~first after up to 2.5 sec, then every 2.5 sec~~
33390~first after up to 30 sec, then every 30 sec~~
]],
["Zul'Aman~Zul'jin"]=[[
=23863~Zul'jin~??~Humanoid~1195110
17207~every 12-29 sec~~
43093~every 7-23 sec~a random player~
43095~below 80% health, every 26-30 sec~~
43456~at 80% health~the tank~
42583~below 40% health, every 15-20 sec~a random player~
43152~below 40% health, every 15-20 sec~a random player~
43213~below 20% health, every 12-26 sec~~
43216~below 20% health, every 5-25 sec~a random player~
43215~below 20% health, every 6-25 sec~~
43983~~~
43137~follows from another spell~~
45078~at the start~~
]],
["Utgarde Keep~Prince Keleseth"]=[[
=23953~Prince Keleseth~72~Undead~192200,417056
43667~at the start, then every 4-5 sec~the tank~
42672~first after up to 28 sec, then every 15 sec~a random player~
42714~follows from another spell~~
+23965~Frost Tomb~70~~1929,3382
48400~~~
+23970~Vrykul Skeleton~70~Undead~2500,4534
42702~first after 10-20 sec, then every 15-25 sec~the tank~
59386~first after 25-120 sec, then every 40-120 sec~~
]],
["Utgarde Keep~Dalronn the Controller"]=[[
=24201~Dalronn the Controller~72~Humanoid~96100,208528
43649~at the start, then every 2 sec~a random player~
43650~first after 5 sec, then every 5-10 sec~a random player~
52611~first after 10 sec, then every 20-30 sec~~
+27390~Skarvald the Constructor~72~Humanoid~96100,201600
43651~first after 5 sec, then every 5-10 sec~a random player~
48583~first after 10 sec, then every 5-10 sec~the tank~
48193~at 60% health~~
]],
["Utgarde Keep~Ingvar the Plunderer"]=[[
=23954~Ingvar the Plunderer~72~Humanoid~120125,247627
42729~first after 15 sec, then every 15-20 sec~~
42708~first after 15 sec, then every 15-20 sec~~
42724~first after 2 sec, then every 3-7 sec~the tank~
42730~first after 2 sec, then every 3-7 sec~the tank~
42669~first after 5 sec, then every 9-11 sec~~
42723~first after 5 sec, then every 9-11 sec~~
42749~first after 10 sec, then every 35 sec~~
42912~~~
42705~first after 10 sec, then every 35 sec~~
]],
["Utgarde Keep~Skarvald the Constructor"]=[[
=24200~Skarvald the Constructor~72~Humanoid~96100,208528
43651~first after 5 sec, then every 5-10 sec~a random player~
48583~first after 10 sec, then every 5-10 sec~the tank~
48193~at 60% health~~
]],
["The Nexus~Commander Stoutbeard"]=[[
=26796~Commander Stoutbeard~82~Humanoid~107848,337025
31403~at the start, then every 2 min~~
19134~first after up to 10 sec, then every 15-20 sec~the tank~
38618~first after up to 15 sec, then every 16 sec~~
60067~at the start, then every 20 sec~the nearest player~
]],
["The Nexus~Grand Magus Telestra"]=[[
=26731~Grand Magus Telestra~72~Humanoid~120125,242658
47710~at 51% health~~
47773~every 3 sec~a random player~
47772~first after 10 sec, then every 15 sec~~
47756~first after 20 sec, then every 15 sec~~
47707~follows from another spell~~
47709~follows from another spell~~
47708~follows from another spell~~
]],
["The Nexus~Anomalus"]=[[
=26763~Anomalus~72~Elemental~192200,431392
47751~every 5 sec~the tank~
57063~first after 8 sec, then every 15 sec~a random player~
47743~every 15-25 sec~~
47748~below 51% health, every 15-25 sec~~
47745~all the time~~
47747~follows from another spell~~
]],
["The Nexus~Ormorok the Tree-Shaper"]=[[
=26794~Ormorok the Tree-Shaper~72~Elemental~192200,431392
48017~at 26% health~~
48016~every 10 sec~~
47981~every 30 sec~~
61564~every 17 sec~the nearest player~
47958~first after 12 sec, then every 20 sec~~
+27099~Crystal Spike~82~~13481
47944~~~
]],
["The Nexus~Keristrasza"]=[[
=26723~Keristrasza~73~Dragonkin~248500,512278
48096~every 14 sec~the tank~
50155~every 5 sec~~
48179~every 11-20 sec~~H
50997~every 11-20 sec~a random player~
48094~at the start~~
8599~at 26% health~~
]],
["The Nexus~Commander Kolurg"]=[[
=26798~Commander Kolurg~82~Humanoid~107848,337025
31403~at the start, then every 2 min~~
19134~first after up to 10 sec, then every 15-20 sec~the tank~
38618~first after up to 15 sec, then every 16 sec~~
60067~at the start, then every 20 sec~the nearest player~
]],
["Azjol-Nerub~Krik'thir the Gatewatcher"]=[[
=28684~Krik'thir the Gatewatcher~74~Undead~164500,345088
28747~at 25% health~~
52440~below 25% health, every 20 sec~~
52586~first after 8-14 sec, then every 5-9 sec~the tank~
52592~every 27-35 sec~a random player~
]],
["Azjol-Nerub~Hadronox"]=[[
=28921~Hadronox~74~Beast~154230,431392
53418~at the start, then every 8 sec~the tank~
53400~first after 10 sec, then every 25 sec~a random player~
53030~first after 4 sec, then every 12 sec~~
53406~first after 15 sec, then every 25 sec~~
+28922~Anub'ar Crusher~74~Undead~82256,130330
53318~first after 8-12 sec, then every 13-21 sec~the tank~
53801~~~
+29117~Anub'ar Champion~73~Undead~9940,26066
59343~first after 4-8 sec, then every 12-16 sec~the tank~
59344~first after 15-19 sec, then every 12-17 sec~the tank~
+29118~Anub'ar Crypt Fiend~73~Undead~9940,26066
59347~first after 4-8 sec, then every 12-16 sec~the tank~
59348~first after 15-19 sec, then every 16-25 sec~the tank~
+29119~Anub'ar Necromancer~73~Undead~7952,20972
53333~first after 2-4 sec, then every 2-5 sec~the tank~
53336~first after 37-45 sec, then every 35-50 sec~the tank~
]],
["Azjol-Nerub~Anub'arak"]=[[
=29120~Anub'arak~74~Undead~205640,512278
53520~first after 6.5 sec, then every 25 sec~~
53467~every 20 sec~~
53472~first after 15 sec, then every 18 sec~a random player~
53456~~~
53614~~~
53615~~~
53599~~~
53610~~~
]],
["Ahn'kahet: The Old Kingdom~Elder Nadox"]=[[
=29309~Elder Nadox~75~Undead~180795,431392
59465~first after 5 sec, then every 10 sec~~
56130~first after 5-8 sec, then every 12-17 sec~the tank~
56119~every 10 sec~~
56120~every 10 sec~~
26662~first after 2 sec, then every 1 sec~~
+30176~Ahn'kahar Guardian~74~Undead~20564,39099
56354~first after 10 sec, then every 15 sec~~
56151~all the time~~
+30178~Ahn'kahar Swarmer~74~Undead~125,250
56354~first after 10 sec, then every 15 sec~~
56151~all the time~~
]],
["Ahn'kahet: The Old Kingdom~Prince Taldaram"]=[[
=29308~Prince Taldaram~75~Humanoid~212700,458354
55964~at 75, 50 and 25% health~~
55968~first after 10 sec, then every 15 sec~the tank~
55931~first after 10 sec, then every 15 sec~~
55959~~a random player~
55895~follows from another spell~~
+30106~Flame Sphere~80~~12600
55947~~~
55926~~~
]],
["Ahn'kahet: The Old Kingdom~Jedoga Shadowseeker"]=[[
=29310~Jedoga Shadowseeker~75~Humanoid~212700,431392
56855~first after 3 sec, then every 10-14 sec~~
56891~first after 7 sec, then every 11-15 sec~a random player~
56926~first after 12 sec, then every 16-22 sec~a random player~
56219~follows from another spell~~
+30385~Twilight Volunteer~74~Humanoid~25705,58648
56150~~~
]],
["Ahn'kahet: The Old Kingdom~Herald Volazj"]=[[
=29311~Herald Volazj~75~~265875,431392
57496~at 66 and 33% health~~
57941~first after up to 8 sec, then every 20 sec~the tank~
57942~first after up to 5 sec, then every 5 sec~the tank~
57949~first after up to 15 sec, then every 15 sec~a random player~
]],
["Ahn'kahet: The Old Kingdom~Amanitar"]=[[
=30258~Amanitar~81~Elemental~260660,431392
57095~first after 5-9 sec, then every 10-15 sec~a random player~
57094~first after up to 7 sec, then every 11-21 sec~the tank~
57088~first after up to 14 sec, then every 14-21 sec~~
57055~first after 24-32 sec, then every 1 sec~~
]],
["Drak'Tharon Keep~Trollgore"]=[[
=26630~Trollgore~76~Undead~220020,431392
49456~every 30 sec~~
49457~every 30 sec~~
49458~every 30 sec~~
49637~first after 6-10 sec, then every 25-35 sec~the tank~
49639~first after 3-5 sec, then every 10-15 sec~the tank~
49380~every 15 sec~~
49555~first after 35 sec, then every 15-19 sec~~
]],
["Drak'Tharon Keep~Novos the Summoner"]=[[
=26631~Novos the Summoner~76~Undead~176016,404430
49103~first after up to 3 sec, then every 3 sec~~
49105~first after up to 9 sec, then every 10 sec~~
49104~first after up to 30 sec, then every 30 sec~~
49034~every 12-25 sec~a random player~
50089~every 8-16 sec~a random player~
59910~every 37-55 sec~~H
49179~at the start~~
49198~at the start~~
47346~at the start~~
49037~~~
59933~follows from another spell~~
]],
["Drak'Tharon Keep~King Dred"]=[[
=27483~King Dred~76~Beast~220020,431392
22686~at 67 and 34% health~~
48849~first after 10-20 sec, then every 17 sec~~
48878~first after 13-18 sec, then every 18-35 sec~the tank~
48873~after 1.5 sec~the tank~
48920~after 1.5 sec~the tank~
59416~first after up to 16 sec, then every 30 sec~~H
]],
["Drak'Tharon Keep~The Prophet Tharon'ja"]=[[
=26632~The Prophet Tharon'ja~76~Undead~275025,512278
49356~at 55% health~~
49527~first after 13-24 sec, then every 11-28 sec~a random player~
49528~every 6-29 sec~~
49537~every 8 sec~the tank~
49548~every 10 sec~a random player~
49544~~a random player~
52509~follows from another spell~~
53463~follows from another spell~~
]],
["Violet Hold~Erekem"]=[[
=29315~Erekem~77~Humanoid~136548,431392
54479~every 20 sec~~
54516~first after 15 sec, then every 35-45 sec~~
59463~first after 9-14 sec, then every 16-22 sec~~
54481~every 3-11 sec~~
54511~first after 2-8 sec, then every 8-13 sec~the tank~
53044~first after 5-10 sec, then every 15-25 sec~a random player~
51876~every 3 sec~the tank~
+29395~Erekem Guard~76~Humanoid~44004,63000
39215~first after 1-3 sec, then every 7-12 sec~the tank~
54462~every 8-13 sec~the tank~
14516~every 4-8 sec~the tank~
+32226~Arakkoa Windwalker~82~Humanoid~161772,337025
39215~first after 1-3 sec, then every 7-12 sec~the tank~
54462~every 8-13 sec~the tank~
14516~every 4-8 sec~the tank~
]],
["Violet Hold~Moragg"]=[[
=29316~Moragg~77~Demon~227580,431392
54527~first after 4-6 sec, then every 8-10 sec~the tank~
54396~first after 10-11 sec, then every 18-21 sec~the nearest player~
54442~at the start~~
54438~at the start~~
]],
["Violet Hold~Cyanigosa"]=[[
=31134~Cyanigosa~77~Dragonkin~284475,505538
58694~every 30 sec~~
58693~first after 5-10 sec, then every 15 sec~a random player~
59374~every 20 sec~a random player~
58690~every 15-20 sec~the tank~
58688~first after 5-8 sec, then every 20-25 sec~the tank~
]],
["Violet Hold~Xevozz"]=[[
=29266~Xevozz~77~Humanoid~227580,431392
54202~first after 16-20 sec, then every 20 sec~~
54160~every 9 sec~~
54102~first after 10 sec, then every 45 sec~~
54226~~the tank~
]],
["Violet Hold~Lavanthor"]=[[
=29312~Lavanthor~77~Beast~227580,431392
54235~at the start, then every 5-13 sec~the tank~
54282~first after 5 sec, then every 10-15 sec~the tank~
54249~first after 10 sec, then every 14-20 sec~the tank~
59466~first after 3 sec, then every 10-16 sec~~
]],
["Violet Hold~Ichoron"]=[[
=29313~Ichoron~77~Elemental~227580,431392
54312~at 25% health~~
54306~at the start~~
59820~~~
54241~~~
54237~~~
59516~follows from another spell~~
]],
["Violet Hold~Zuramat the Obliterator"]=[[
=29314~Zuramat the Obliterator~77~Demon~227580,431392
54524~first after 5-7 sec, then every 20 sec~~
54361~first after 23-25 sec, then every 18-22 sec~a random player~
54369~first after 10 sec, then every 12 sec~~
]],
["Gundrak~Slad'ran"]=[[
=29304~Slad'ran~78~Humanoid~176550,323544
55081~every 16-53 sec~~
48287~first after up to 3 sec, then every 10 sec~the tank~
54970~first after up to 15 sec, then every 10 sec~a random player~
55126~follows from another spell~~
]],
["Gundrak~Drakkari Elemental"]=[[
=29573~Drakkari Elemental~78~Elemental~117700,215696
54991~at 56% health~~
54827~at 56% health~a random player~
54878~at 56% health~~
54849~~~
+29307~Drakkari Colossus~78~Mechanical~117700,215696
54850~at 51% health~~
54851~at 51% health~~
54719~every 10 sec~the tank~
54715~every 7 sec~the tank~
+29830~Living Mojo~76~Elemental~44004,65165
55627~every 13 sec~~
55626~every 15 sec~the tank~
]],
["Gundrak~Moorabi"]=[[
=29305~Moorabi~78~Humanoid~235400,431392
55097~first after 12 sec, then every 10 sec~~
55101~first after 13-30 sec, then every 16-63 sec~~
55142~first after 13-30 sec, then every 16-63 sec~~
55100~first after 8-38 sec, then every 6-54 sec~~
55106~first after 8-38 sec, then every 6-54 sec~~
55102~first after 20 sec, then every 8 sec~the tank~
55104~first after 20 sec, then every 8 sec~the tank~
55098~first after 12 sec, then every 10 sec~~
55163~at the start~~
]],
["Gundrak~Eck the Ferocious"]=[[
=29932~Eck the Ferocious~81-82~Humanoid~431392
55815~every 10-24 sec~a random player~
55813~first after up to 5 sec, then every 8-12 sec~the tank~
55814~first after 10-37 sec, then every 8-12 sec~the tank~
55816~after 90 sec~~
]],
["Gundrak~Gal'darah"]=[[
=29306~Gal'darah~78~Humanoid~294250,512278
54956~every 16-17 sec~a random player~
55292~every 10-12 sec~~
55218~first after up to 10 sec, then every 15 sec~a random player~
55276~first after 10-16 sec, then every 15-18 sec~the tank~
55250~first after 11-19 sec, then every 17-19 sec~~
55297~at the start~~
55285~every 16-17 sec~~
]],
["Halls of Stone~Krystallus"]=[[
=27977~Krystallus~79~Giant~286112,431392
50843~first after 8 sec, then every 5-7 sec~a random player~
59750~first after 10 sec, then every 8-11 sec~a random player~
50868~first after 5 sec, then every 13-18 sec~~
50827~first after 15 sec, then every 10-13 sec~the tank~
50810~~~
]],
["Halls of Stone~Maiden of Grief"]=[[
=27975~Maiden of Grief~79~~273938,431392
50752~first after 6-10 sec, then every 16-20 sec~the tank~
50760~first after 14-29 sec, then every 19-33 sec~the tank~
50761~first after 7-15 sec, then every 8-31 sec~a random player~
59723~every 27-45 sec~~
]],
["Halls of Stone~Tribunal of Ages"]=[[
=27983~Dark Rune Protector~77~Humanoid~17068,26066
22120~every 15-20 sec~the tank~
42724~first after 6-12 sec, then every 8-16 sec~the tank~
=27984~Dark Rune Stormcaller~77~Humanoid~9103,20972
15654~first after 3-7 sec, then every 13-20 sec~a random player~
12167~first after 2-4 sec, then every 3-6 sec~the tank~
=27985~Iron Golem Custodian~77~Mechanical~45516,67405
33661~first after 8-14 sec, then every 13-22 sec~the tank~
12734~first after 4-7 sec, then every 8-13 sec~~
]],
["Halls of Stone~Sjonnir The Ironshaper"]=[[
=27978~Sjonnir The Ironshaper~79~Humanoid~365250,471835
28747~at 20% health~~
51849~below 20% health, every 11 sec~~
50831~every 14-19 sec~~
50830~every 6-12 sec~the tank~
50834~first after up to 24 sec, then every 20 sec~a random player~
+27979~Forged Iron Trogg~79~Humanoid~18262,26962
50895~~~
50900~~~
+27982~Forged Iron Dwarf~79~Humanoid~18262,26962
50895~~~
50900~~~
+28165~Iron Sludge~77~~11379,13481
50838~every 5 sec~~
]],
["Halls of Lightning~General Bjarngrim"]=[[
=28586~General Bjarngrim~81~Humanoid~221561,323544
53792~every 20 sec~~
53790~every 20 sec~~
41105~every 20 sec~~
53791~every 20 sec~~
41107~every 20 sec~~
41106~every 20 sec~~
36096~first after 8 sec, then every 8-9 sec~~
12555~first after 5 sec, then every 10-11 sec~the tank~
52029~first after 16 sec, then every 20-21 sec~~
52022~first after 12 sec, then every 18-23 sec~~
16856~first after 24 sec, then every 10 sec~the tank~
52027~first after 26 sec, then every 25 sec~~
58769~first after 23 sec, then every 30 sec~a random player~
15284~every 25 sec~the tank~
52026~first after 30 sec, then every 10-12 sec~the tank~
52098~~~
52092~~~
+29240~Stormforged Lieutenant~81~Humanoid~52132,104264
59085~first after 2 sec, then every 20 sec~the tank~
52774~first after 10-11 sec, then every 10-14 sec~~
]],
["Halls of Lightning~Volkhan"]=[[
=28587~Volkhan~81~Giant~269783,388253
52387~first after 18-38 sec, then every 9-24 sec~~
52237~at 25% health~~
52238~~~
52405~~~
+28695~Molten Golem~80~Elemental~34000,42500
52433~first after 3 sec, then every 5 sec~the tank~
52443~all the time~~
23113~~~H
52429~~~
]],
["Halls of Lightning~Ionar"]=[[
=28546~Ionar~81~Elemental~325825,431392
52770~at 50% health~~
52780~first after 7-11 sec, then every 8-18 sec~a random player~
52658~first after 6-12 sec, then every 9-14 sec~a random player~
]],
["Halls of Lightning~Loken"]=[[
=28923~Loken~81~~390990,512278
52960~first after up to 15 sec, then every 15 sec~~
52921~first after up to 10 sec, then every 12 sec~a random player~H
59414~~~
52961~~~
]],
["The Culling of Stratholme~Meathook"]=[[
=26529~Meathook~82~Undead~337025,421281
52666~first after 4 sec, then every 6 sec~~
58841~every 20 sec~~
52696~first after 15 sec, then every 14 sec~~
]],
["The Culling of Stratholme~Salramm the Fleshcrafter"]=[[
=26530~Salramm the Fleshcrafter~82~Humanoid~337025,421281
52480~first after 22 sec, then every 15 sec~~
57725~first after 7 sec, then every 10 sec~the tank~
52708~first after 11 sec, then every 12 sec~the tank~
52451~first after 16 sec, then every 10 sec~~
58845~first after 25 sec, then every 30 sec~the tank~
]],
["The Culling of Stratholme~Chrono-Lord Epoch"]=[[
=26532~Chrono-Lord Epoch~82~Dragonkin~337025,421281
52737~every 25 sec~a random player~
52772~every 9 sec~a random player~
52771~first after 3 sec, then every 6 sec~the tank~
58848~every 20 sec~~
52766~every 25 sec~~
]],
["The Culling of Stratholme~Mal'Ganis"]=[[
=26533~Mal'Ganis~82~Demon~404430,505538
52720~first after 6 sec, then every 7 sec~the tank~
52722~first after 11 sec, then every 6 sec~a random player~
52721~first after 20 sec, then every 17 sec~a random player~
52723~first after 15 sec, then every 30 sec~~
]],
["The Forge of Souls~Bronjahm"]=[[
=36497~Bronjahm~82~Humanoid~539240,903227
70043~every 2 sec~the tank~
68950~every 8-12 sec~~
68793,69050~first after 5-10 sec, then every 10-15 sec~the tank~
68839~first after 14-20 sec, then every 20-25 sec~a random player~
68872~~~
]],
["The Forge of Souls~Devourer of Souls"]=[[
=36502~Devourer of Souls~82~Undead~647088,903227
68912~first after 65 sec, then every 80 sec~~
68982,70322~every 5 sec~the tank~
69051~first after 9 sec, then every 20-30 sec~a random player~
68820~first after 6-8 sec, then every 25-30 sec~a random player~
68939~first after 18-20 sec, then every 30-40 sec~~
]],
["The Oculus~Drakos the Interrogator"]=[[
=27654~Drakos the Interrogator~81~Dragonkin~325825,431392
51336~first after 10-15 sec, then every 15-25 sec~~
50774~first after 3-6 sec, then every 10-20 sec~~
]],
["The Oculus~Varos Cloudstrider"]=[[
=27447~Varos Cloudstrider~81~Dragonkin~325825,431392
51054~first after 5-10 sec, then every 17.5-22.5 sec~a random player~
51019~after 5 sec~~
51002~~~
61407~~~
]],
["The Oculus~Mage-Lord Urom"]=[[
=27655~Mage-Lord Urom~81~Humanoid~325825,431392
51103~every 7-11 sec~~
51121~every 20-25 sec~a random player~
50476~at the start~~
51110~~~
]],
["The Oculus~Ley-Guardian Eregos"]=[[
=27656~Ley-Guardian Eregos~81~Dragonkin~2997590,3875788
50804~every 2.5 sec~~
51153~first after 5 sec, then every 8 sec~~
51162~~~
59379~~~
51170~every 35 sec~~
]],
["Trial of the Champion~The Black Knight"]=[[
=35451~The Black Knight~80~Undead~201600,277200
67724,67884~every 10-12 sec~the tank~
67718,67881~every 5-6 sec~the tank~
67745,68306~every 13-15 sec~a random player~
67725,67883~every 15-17 sec~the tank~
67778,67877~every 14-17 sec~a random player~
67808,67875~every 2-4 sec~~
67823,67882~every 9 sec~a random player~
67751~~~
67715~~~
67705~~~
67761,67874~~~
+35545~Risen Jaeren Sunsworn~80~Undead~31500,50400
67749,67880~every 1 sec~~
67774,67879~first after 3-4 sec, then every 6-8 sec~the tank~
67729,67886~~~
+35564~Risen Arelas Brightstar~80~Undead~31500,50400
67749,67880~every 1 sec~~
67774,67879~first after 3-4 sec, then every 6-8 sec~the tank~
67729,67886~~~
]],
["Trial of the Champion~Grand Champions"]=[[
=34705~Marshal Jacob Alerius~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=34702~Ambrose Boltspark~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=34701~Colosos~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=34657~Jaelyne Evensong~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=34703~Lana Stouthammer~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=35572~Mokra the Skullcrusher~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=35569~Eressea Dawnsinger~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=35571~Runok Wildmane~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=35570~Zul'tore~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
=35617~Deathstalker Visceri~80~Humanoid~189000,315000
63010~first after 2.5-4 sec, then every 4.5-6 sec~~
68504~first after 5-8 sec, then every 6-8 sec~~
68505~every 3-5 sec~~
66042,68310~every 5 sec~the tank~
66044,68312~every 13 sec~~
66045~every 22 sec~~
66043,68311~every 8 sec~a random player~
67529,68319~every 16 sec~a random player~
67530~every 30-35 sec~~
67528,68318~every 22 sec~~
67534~every 20-25 sec~the tank~
66083~every 20-25 sec~~
65868,67988~every 15-20 sec~the nearest player~
66081~every 15-20 sec~the nearest player~
67709,68317~every 8 sec~the tank~
67706~every 14 sec~~
67701~every 19 sec~a random player~
65926,68782~every 8-12 sec~the tank~
63784~every 15-20 sec~the tank~
67540~every 7 sec~~
]],
["Trial of the Champion~Eadric the Pure"]=[[
=35119~Eadric the Pure~82~Humanoid~572942,744151
66935~first after up to 16 sec, then every 16 sec~~
66863~first after up to 25 sec, then every 25 sec~a random player~
66867~first after up to 25 sec, then every 25 sec~a random player~
66865~at the start~~
+34942~Memory of Hogger~82~Humanoid~390949,485316
66620,67679~every 12 sec~a random player~
66619,67678~every 15-20 sec~a random player~
66552,67677~every 35 sec~~
+35028~Memory of VanCleef~82~Humanoid~390949,485316
66620,67679~every 12 sec~a random player~
66619,67678~every 15-20 sec~a random player~
66552,67677~every 35 sec~~
+35305~Argent Monk~80~Humanoid~100800,126000
67233~every 12-18 sec~~
67235~every 8-11 sec~the tank~
36176~every 6-8 sec~the tank~
34941~every 12-15 sec~the tank~
67194~every 35-45 sec~~
67229~every 22-30 sec~a random player~H
67247,67290~every 8-12 sec~~
15284~every 6-8 sec~the tank~
67237~every 12-15 sec~the tank~H
67251~~~
67255~~~
+35307~Argent Priestess~80~Humanoid~100800,126000
67233~every 12-18 sec~~
67235~every 8-11 sec~the tank~
36176~every 6-8 sec~the tank~
34941~every 12-15 sec~the tank~
67194~every 35-45 sec~~
67229~every 22-30 sec~a random player~H
67247,67290~every 8-12 sec~~
15284~every 6-8 sec~the tank~
67237~every 12-15 sec~the tank~H
67251~~~
67255~~~
]],
["Trial of the Champion~Argent Confessor Paletress"]=[[
=34928~Argent Confessor Paletress~82~Humanoid~107848,161772
66538,67676~every 9-12 sec~a random player~
66536,67674~first after 2-3 sec, then every 3-4 sec~a random player~
66546~at 25% health~~
66515~at 25% health~~
66704~at 25% health~~
66680~at 25% health~~
66537,67675~below 25% health, every 15-17 sec~~
+34942~Memory of Hogger~82~Humanoid~390949,485316
66620,67679~every 12 sec~a random player~
66619,67678~every 15-20 sec~a random player~
66552,67677~every 35 sec~~
+35028~Memory of VanCleef~82~Humanoid~390949,485316
66620,67679~every 12 sec~a random player~
66619,67678~every 15-20 sec~a random player~
66552,67677~every 35 sec~~
+35305~Argent Monk~80~Humanoid~100800,126000
67233~every 12-18 sec~~
67235~every 8-11 sec~the tank~
36176~every 6-8 sec~the tank~
34941~every 12-15 sec~the tank~
67194~every 35-45 sec~~
67229~every 22-30 sec~a random player~H
67247,67290~every 8-12 sec~~
15284~every 6-8 sec~the tank~
67237~every 12-15 sec~the tank~H
67251~~~
67255~~~
+35307~Argent Priestess~80~Humanoid~100800,126000
67233~every 12-18 sec~~
67235~every 8-11 sec~the tank~
36176~every 6-8 sec~the tank~
34941~every 12-15 sec~the tank~
67194~every 35-45 sec~~
67229~every 22-30 sec~a random player~H
67247,67290~every 8-12 sec~~
15284~every 6-8 sec~the tank~
67237~every 12-15 sec~the tank~H
67251~~~
67255~~~
]],
["Utgarde Pinnacle~Svala Sorrowgrave"]=[[
=26668~Svala Sorrowgrave~80~Undead~315000,431392
]],
["Utgarde Pinnacle~Gortok Palehoof"]=[[
=26687~Gortok Palehoof~80~Humanoid~189000,431392
48256~every 8-12 sec~~
48261~every 8-12 sec~a random player~
48260~every 13-17 sec~the tank~
+26683~Frenzied Worgen~80~Beast~126000,134810
48137~every 4-7 sec~the tank~
48138~every 15 sec~~
+26684~Ravenous Furbolg~80~Humanoid~126000,134810
48140~every 4-7 sec~the tank~
48139~every 8-12 sec~~
48144~every 10-15 sec~~
+26685~Massive Jormungar~80~Beast~126000,134810
48132~every 2-4 sec~a random player~
48136~every 10-15 sec~~
48133~every 8-12 sec~a random player~
+26686~Ferocious Rhino~80~Beast~126000,134810
48131~every 8-12 sec~the tank~
48130~every 13-17 sec~the tank~
48105~every 18-22 sec~a random player~
]],
["Utgarde Pinnacle~Skadi the Ruthless"]=[[
=26693~Skadi the Ruthless~80~Undead~252000,431392
50234~every 8 sec~the tank~
50255~every 10 sec~a random player~
50228~every 15-20 sec~~
]],
["Utgarde Pinnacle~King Ymiron"]=[[
=26861~King Ymiron~82~Undead~404430,566202
51750~every 1 sec~~
39199~every 1 sec~~
48294~first after 18 sec, then every 20-25 sec~~
48291~first after 8 sec, then every 10-13 sec~the tank~
48292~first after 28 sec, then every 30-35 sec~the tank~
48423~every 5 sec~the tank~
48529~every 10 sec~~
48380~~~
]],
["Halls of Reflection~Marwyn"]=[[
=38113~Marwyn~82~Undead~539240,903227
72360,72434~every 15 sec~the tank~
72362~every 13 sec~~
72363,72436~every 20 sec~~
72368,72369~first after 5 sec, then every 15 sec~~
]],
["Halls of Reflection~Falric"]=[[
=38112~Falric~82~Undead~377468,633607
72422,72453~every 5 sec~the tank~
72426~first after 11 sec, then every 12 sec~~
72435,72452~every 20 sec~~
]],
["Halls of Reflection~Escape from Arthas"]=[[
=36954~The Lich King~??~Undead~27890000
70070~every 1 sec~~
70653~every 1 sec~~
70063~~~
69780~~~
69818~~~
69836~~~
69835~~~
]],
["Pit of Saron~Forgemaster Garfrost"]=[[
=36494~Forgemaster Garfrost~82~Undead~498797,647088
68771~at 66% health~~
68788~first after 5-7.5 sec, then every 12.5-20 sec~a random player~
68778,70333~every 35 sec~the tank~
70381,72930~every 35 sec~a random player~
70326~at the start~~
68774,70334~~~
68785,70335~~~
]],
["Pit of Saron~Ick"]=[[
=36476~Ick~82~Undead~600533,903227
69024,70436~first after 3-5 sec, then every 7-10 sec~a random player~
69021~first after 10-20 sec, then every 20-25 sec~the tank~
69028~first after 10 sec, then every 14 sec~a random player~
68987~~a random player~
68989,70434~~~
69012~~~
+36477~Krick~80~Undead~59824
69413~~~
69753~~~
]],
["Pit of Saron~Scourgelord Tyrannus"]=[[
=36658~Scourgelord Tyrannus~82~Humanoid~653828,1078480
69155,69627~every 3 sec~the tank~
69172~every 11-12 sec~a random player~
69232~every 5 sec~a random player~
69246~every 25 sec~a random player~
69167,69629~~~
]],
["Icecrown Citadel~Lord Marrowgar"]=[[
=36612~Lord Marrowgar~??~Undead~6972500,23706500,10458750,31376250
69057,70826,72088,72089~first after 10-15 sec, then every 15-20 sec~~
69140~every 5 sec~~
69076~first after 45-50 sec, then every 90-95 sec~~
69055,70814,69055,70814~~the tank~
26662~after 10 min~~
+36619~Bone Spike~80~Undead~39060,64260,113400,113400
69065~~~
+36672~Coldflame~80~~5342
69147~every 1 sec~~
]],
["Icecrown Citadel~Lady Deathwhisper"]=[[
=36855~Lady Deathwhisper~??~Undead~3346800,13387200,6693600,26774400
71001,72108,72109,72110~first after 10 sec, then every 22-30 sec~a random player~
71289~first after 30 sec, then every 40-45 sec~~
71254,72008,72503,72504~every 2 sec~a random player~
71420,72007,72501,72502~every 12 sec~the tank~
72905,72906,72907,72908~every 13-15 sec~~
71204~every 6-9 sec~the tank~
71363~every 12 sec~~
70897~first after 20-30 sec, then every 18-25 sec~~
70895~first after 20-30 sec, then every 18-25 sec~~
70896~first after 20-30 sec, then every 18-25 sec~~
70842~at the start~~
26662~after 10 min~~
+37890~Cult Fanatic~82~Humanoid~134810,202215,202215,404430
70659,72490,72491,72492~first after 10-12 sec, then every 11-13 sec~the tank~
70670,72006,72493,72494~first after 14-16 sec, then every 9.5-11 sec~the tank~
70674~every 20-27 sec~~
70900~~~
71236,72495,72496,72497~~~
71235~~~
+38009~Reanimated Fanatic~82~Undead~134810,202215,202215,404430
70659,72490,72491,72492~first after 10-12 sec, then every 11-13 sec~the tank~
70670,72006,72493,72494~first after 14-16 sec, then every 9.5-11 sec~the tank~
70674~every 20-27 sec~~
70900~~~
71236,72495,72496,72497~~~
71235~~~
+37949~Cult Adherent~82~Humanoid~107840,161760,150976,323520
67767,67932,67933,67934~first after 10-12 sec, then every 9-13 sec~the tank~
70906,72485,72486,72487~first after 14-16 sec, then every 9-13 sec~the tank~
70594,72005,72488,72489~first after 14-16 sec, then every 9-13 sec~the tank~
71237~first after 14-16 sec, then every 9-13 sec~a random player~
70768~first after 32-39 sec, then every 27-32 sec~~
70901~~~
70903,72498,72499,72500~~~
71234~~~
+38010~Reanimated Adherent~82~Undead~134810,202215,188734,404430
67767,67932,67933,67934~first after 10-12 sec, then every 9-13 sec~the tank~
70906,72485,72486,72487~first after 14-16 sec, then every 9-13 sec~the tank~
70594,72005,72488,72489~first after 14-16 sec, then every 9-13 sec~the tank~
71237~first after 14-16 sec, then every 9-13 sec~a random player~
70768~first after 32-39 sec, then every 27-32 sec~~
70901~~~
70903,72498,72499,72500~~~
71234~~~
+38222~Vengeful Shade~80~Undead~3000
71494~all the time~~
+38472~Darnavan~81~Humanoid~65904
65947~first after 10 sec, then every 90-100 sec~~
65930~first after 20-25 sec, then every 90-120 sec~~
65926,68782,68783,68784~first after 25-30 sec, then every 15-30 sec~the tank~
65936~first after 5-8 sec, then every 3-7 sec~the tank~
65940~~the tank~
65927,68762,68763,68764~~the tank~
]],
["Icecrown Citadel~Deathbringer Saurfang"]=[[
=37813~Deathbringer Saurfang~??~Undead~8785350,31376250,12299490,43926750
72410~first after 20 sec, then every 20-25 sec~the tank~
72737~at 31% health~~
72378,73058,72378,73058~first after 17 sec, then every 20-25 sec~~
72385,72441,72442,72443~first after 15.5 sec, then every 15-20 sec~~
72172~first after 30 sec, then every 40 sec~~
72178~all the time~~
72371~all the time~~
72256~all the time~a random player~
72723~~~
26662~after 6-8 min~~
+38508~Blood Beast~82~Beast~100096,90997,140135,127395
72769~~~
]],
["Icecrown Citadel~Festergut"]=[[
=36626~Festergut~??~Undead~9412875,40440500,13666100,52293750
69195,71219,73031,73032~first after 25-30 sec, then every 34 sec~~
69165~first after 25-30 sec, then every 34 sec~~
69278,71221,69278,71221~first after 20-25 sec, then every 40-45 sec~~
69240,71218,73019,73020~first after 30-40 sec, then every 28-35 sec~a random player~
72219,72551,72552,72553~first after 12.5-15 sec, then every 15-17.5 sec~the tank~
72296~every 15-20 sec~a random player~
69291,72101,72102,72103~follows from another spell~~
72227,72228,72229,72230~follows from another spell~~
72144~follows from another spell~~
47008~after 5 min~~
+37025~Stinky~80~Undead~3150000,8820000,3150000,3150000
71123~every 20-25 sec~the tank~
71127~every 1.5-2.5 sec~the tank~
71805~at the start~~
]],
["Icecrown Citadel~Rotface"]=[[
=36627~Rotface~??~Undead~7321125,36257000,10458750,47413000
69508~every 20 sec~~
69674,71224,73022,73023~after 14 sec~~
69240,71218,73019,73020~every 15-20 sec~a random player~
72145~~~
69889~follows from another spell~~
69839~follows from another spell~~
+36897~Little Ooze~82~~2823500,4235250,2823500,2823500
69750~~~
69774~~the tank~
+36899~Big Ooze~82~~6740500,12132900,6740500,6740500
69774~every 15 sec~the tank~
69760~~~
69558~~~
]],
["Icecrown Citadel~Professor Putricide"]=[[
=36678~Professor Putricide~??~Undead~9761500,41835000,13666100,50202000
70341~first after 10 sec, then every 35 sec~~
70351,71966,71967,71968~first after 30-35 sec, then every 35-40 sec~~
70911,72854,72855,72856~first after 20 sec, then every 90 sec~a random player~
70917~first after 20 sec, then every 90 sec~a random player~
70852~every 25-30 sec~a random player~
71255~every 35-40 sec~~
72451,72463,72671,72672~every 10 sec~~
70347~~~
70215,72858,72859,72860~~~
69157~~~
71621,72850,72851,72852~~~
71893,73120,73121,73122~~~
71617~~~
70352,74118,70352,74118~~~
70353,74119,70353,74119~~~
70953,73117,70953,73117~follows from another spell~~
70405,72508,72509,72510~follows from another spell~~
47008~after 10 min~~
+37562~Gas Cloud~82~~395290,1581160,451760,1976450
70672,72455,72832,72833~~~
70701~~~
+37697~Volatile Ooze~82~~395290,1581160,451760,1976450
70447,72836,72837,72838~~~
70492,72505,72624,72625~~~
]],
["Icecrown Citadel~Prince Valanar"]=[[
=37970~Prince Valanar~??~Undead~5647725,22590900,7624429,30497715
72053~first after 18-24 sec, then every 20.5-30.5 sec~a random player~
72039,73037,73038,73039~first after 15-20 sec, then every 18-30 sec~~
72037~first after 15-20 sec, then every 18-30 sec~a random player~
70952~~~
26662~after 10 min~~
+37972~Prince Keleseth~??~Undead~5647725,22590900,7624429,30497715
71943~every 10-15 sec~~
70981~~~
71815,72809,72810,72811~~~
71405,72804,72805,72806~~~
26662~after 10 min~~
+37973~Prince Taldaram~??~Undead~5647725,22590900,7624429,30497715
71806~first after 12-15 sec, then every 15-25 sec~the tank~
72040~first after 20 sec, then every 15-25 sec~~
71718~first after 20 sec, then every 15-25 sec~~
70982~~~
26662~after 10 min~~
+38332~Ball of Flame~82~~13481
71756,72782,72783,72784~~~
71393,72789,72790,72791~~~
55947~~~
71709~~~
+38451~Ball of Inferno Flame~82~~13481
71756,72782,72783,72784~~~
71393,72789,72790,72791~~~
55947~~~
71709~~~
+38369~Dark Nucleus~82~~100000
71822~every 1 sec~~
]],
["Icecrown Citadel~Blood-Queen Lana'thel"]=[[
=37955~Blood-Queen Lana'thel~??~Undead~14154175,59419645,18899658,71300785
71726,71727,71728,71729~after 15 sec~the tank~
70994,71962,71963,71964~after 15 sec~the tank~
70821~every 2.5 sec~the tank~
72132~every 2.5 sec~~
71623,71624,71625,71626~first after 10-12 sec, then every 20-24 sec~~
71340~first after 20 sec, then every 30 sec~~
71264~every 30 sec~~
71818,71819,71820,71821~first after 15-25 sec, then every 10-15 sec~~
70986,72981,72982,72983~at the start~~
73070~~~
71772~~~
71322~~~
70923~follows from another spell~~
70872~follows from another spell~~
72154~follows from another spell~~
26662~after 330 sec~~
]],
["Icecrown Citadel~Valithria Dreamwalker"]=[[
=36789~Valithria Dreamwalker~??~Dragonkin~12000007,35999994,12000007,12000007
71305~every 45-48 sec~~
71189~~~
71196~~~
71987~~~
70675~follows from another spell~~
+36791~Blazing Skeleton~83~Undead~83670,251010,125505,348625
70754,71748,72023,72024~every 2-4 sec~the tank~
69325,71730,69325,71730~every 15-20 sec~~
+37863~Suppresser~83~Undead~41835,139450,55780,167340
70588~~~
+37868~Risen Archmage~83~Undead~111560,348625,139450,418350
70759,71889,72015,72016~first after 5-15 sec, then every 8-15 sec~~
71179,71741,71179,71741~every 20-25 sec~a random player~
70704,71747,70704,71747~first after 10-20 sec, then every 15-25 sec~a random player~
70602~~~
+37886~Gluttonous Abomination~83~Undead~278900,906425,376515,1310830
70633,71283,72025,72026~every 10-13 sec~~
+37934~Blistering Zombie~83~Undead~83670,278900,111560,334680
70744,71733,72017,72018~~~
+37985~Dream Cloud~80~~100
70873~~~
+38421~Nightmare Cloud~80~~100
70873~~~
]],
["Icecrown Citadel~Sindragosa"]=[[
=36853~Sindragosa~??~Undead~11156000,38348750,13945000,46018500
69712~every 18-22 sec~a random player~
19983~first after 10 sec, then every 10-15 sec~the tank~
71077~first after 20 sec, then every 22-27 sec~the tank~
73061,73062,73063,73064~first after 8-12 sec, then every 20-25 sec~the tank~
69762~first after 9-14 sec, then every 30-35 sec~~
70117~after 33.5 sec~~
69846~every 6 sec~~
70128~every 5 sec~~
70126~every 18-22 sec~a random player~
70084,71050,71051,71052~at the start~~
70109~at the start~~
70608~~~
70123,71047,71048,71049~~~
69770,71044,71045,71046~follows from another spell~~
72290~follows from another spell~~
72292~follows from another spell~~
26662~after 10 min~~
+36980~Ice Tomb~80~~113400,453600,113400,453600
71665~~~
+37531~Frostwarden Handler~80~Humanoid~1134000,3780000,1134000,1134000
71357~every 3 sec~~
71337,71338,71337,71338~first after 8-10 sec, then every 10-13 sec~~
+37532~Frostwing Whelp~80~Undead~126000,252000,126000,126000
71357~every 3 sec~~
71337,71338,71337,71338~first after 8-10 sec, then every 10-13 sec~~
+37533~Rimefang~82~Undead~3235440,7414550,3235440,3235440
71386~first after 12-15 sec, then every 20-25 sec~the tank~
71376~every 3 sec~a random player~
71387~at the start~~
]],
["Icecrown Citadel~The Lich King"]=[[
=36597~The Lich King~??~Undead~17431250,61009375,29458812,103151165
72350~at 10% health~~
70372~first after 15 sec, then every 1 min~~
70358~first after 10 sec, then every 30 sec~~
70541,73779,73780,73781~first after 5 sec, then every 22.5 sec~~
70337,73912,73913,73914~every 30-31 sec~a random player~
73539~every 15.5 sec~a random player~
72133,73788,73789,73790~every 1-2 sec~a random player~
69104~every 7.5 sec~~
69200~every 15-20 sec~a random player~
72762~every 32.5 sec~a random player~
69409,73797,73798,73799~every 30.5 sec~the tank~
69037,74361,69037,74361~every 45 sec~~
70498~every 30 sec~~
68980,74325,74326,74327~every 75 sec~a random player~
73654,74295,74296,74297~every 100-110 sec~~
68981,74270,74271,74272~~~
72262~~~
73581~~~
74074~follows from another spell~~
73529~follows from another spell~~
70503,73806,73807,73808~follows from another spell~~
69384~follows from another spell~~
47008~after 15 min~~
+36609~Val'kyr Shadowguard~??~Undead~450000,693000,1417500,2992500
73488,73782,73783,73784~every 2.5 sec~~
+36633~Ice Sphere~??~~6000,18000,15000,54000
69108,73773,73774,73775~~~
+36701~Raging Spirit~??~Undead~752584,2656202,1227160,4150032
69242,73800,73801,73802~every 12-15 sec~the tank~
+36824~Spirit Warden~80~Undead~252000
69397~~the tank~
+37698~Shambling Horror~83~Undead~2000006,3999998,3000002,6000004
28747~at 20% health~~
72149,73794,73795,73796~every 20-25 sec~the tank~
72143,72146,72147,72148~first after 11-14 sec, then every 20-25 sec~~
+39189~Spirit Bomb~??~~13481
73576,73803,73804,73805~~~
]],
["Icecrown Citadel~Sister Svalna"]=[[
=37126~Sister Svalna~82~Undead~1558800,4676400,1558800,1558800
71463~first after 15-20 sec, then every 20-25 sec~~
71443~first after 15-20 sec, then every 20-25 sec~a random player~
70078~~~
70053~~~
]],
["Icecrown Citadel~Precious"]=[[
=37217~Precious~80~Undead~3150000,8820000,3150000,3150000
71123~every 20-25 sec~the tank~
71127~every 1.5-2.5 sec~the tank~
71159~first after 25-30 sec, then every 20-25 sec~~
+36897~Little Ooze~82~~2823500,4235250,2823500,2823500
69750~~~
69774~~the tank~
+36899~Big Ooze~82~~6740500,12132900,6740500,6740500
69774~every 15 sec~the tank~
69760~~~
69558~~~
]],
["Naxxramas~Anub'Rekhan"]=[[
=15956~Anub'Rekhan~??~Undead~2231200,6763325,2231200,2231200
28783~first after up to 15 sec, then every 20 sec~a random player~
28785~first after 70-120 sec, then every 90 sec~~
29105~when it kills someone~~
28864~follows from another spell~~
26662~after 10 min~~
]],
["Naxxramas~Grand Widow Faerlina"]=[[
=15953~Grand Widow Faerlina~??~Humanoid~2231200,6763325,2231200,2231200
28796~every 7-15 sec~the tank~
28794~every 8-18 sec~a random player~
28798~first after 60-80 sec, then every 30 sec~~
]],
["Naxxramas~Maexxna"]=[[
=15952~Maexxna~??~Beast~2510100,7600025,2510100,2510100
29484~every 40 sec~~
28741~every 10 sec~the tank~
54121~first after 5 sec, then every 30 sec~the tank~
54123~at 30% health~~
28622~~~
+16486~Web Wrap~80~~5040,12600,5040,5040
52512~~~
]],
["Naxxramas~Noth the Plaguebringer"]=[[
=15954~Noth the Plaguebringer~??~Undead~2789000,8436725,2789000,2789000
29213~first after 15 sec, then every 25 sec~~
29212~first after 26 sec, then every 30 sec~~
29208~first after 26 sec, then every 30 sec~~
29237~~~
68378~~~
]],
["Naxxramas~Heigan the Unclean"]=[[
=15936~Heigan the Unclean~??~Undead~3067900,9273425,3067900,3067900
29310~first after 12-15 sec, then every 10 sec~~
29998~first after up to 17 sec, then every 22-25 sec~~
]],
["Naxxramas~Loatheb"]=[[
=16011~Loatheb~??~Undead~6693600,20220250,6693600,6693600
29234~first after 15 sec, then every 35 sec~~
55593~first after 10 sec, then every 20 sec~~
29865~first after 5 sec, then every 30 sec~~
29204~first after 2 min, then every 15-30 sec~~
26662~after 12 min~~
]],
["Naxxramas~Instructor Razuvious"]=[[
=16061~Instructor Razuvious~??~Undead~3346800,10110125,3346800,3346800
55470~every 20 sec~the tank~
55543~every 15 sec~~
55550~every 10 sec~a random player~
+16803~Death Knight Understudy~82~Humanoid~404430
61696~~~
29060~~~
29061~~~
]],
["Naxxramas~Gothik the Harvester"]=[[
=16060~Gothik the Harvester~??~Undead~836700,2510100,836700,836700
29317~every 1 sec~the tank~
28679~every 15 sec~~
+16124~Unrelenting Trainee~80~Humanoid~10080,25200,10080,10080
55604~every 4-7 sec~the tank~
27989~every 2.5 sec~~
27825~every 5-7 sec~~
56408~every 4-6 sec~~
27831~every 5 sec~the tank~
27994~every 8-12 sec~~
55648~every 15-17 sec~~
27993~every 4-9 sec~~
+16125~Unrelenting Death Knight~81~Undead~32582,84714,32582,32582
55604~every 4-7 sec~the tank~
27989~every 2.5 sec~~
27825~every 5-7 sec~~
56408~every 4-6 sec~~
27831~every 5 sec~the tank~
27994~every 8-12 sec~~
55648~every 15-17 sec~~
27993~every 4-9 sec~~
]],
["Naxxramas~The Four Horsemen"]=[[
=16064~Thane Korth'azz~??~Undead~780920,2370650,780920,780920
28832~first after 24 sec, then every 12-15 sec~~
28884~first after 10-15 sec, then every 15 sec~the tank~
26662~after 10 min~~
=16065~Lady Blaumeux~??~Undead~780920,2370650,780920,780920
28833~first after 24 sec, then every 12-15 sec~~
57374~first after 10-15 sec, then every 15 sec~the tank~
28863~every 15 sec~the tank~
57381~~~
26662~after 10 min~~
=30549~Baron Rivendare~??~Undead~780920,2370650,780920,780920
28834~first after 24 sec, then every 12-15 sec~~
28882~first after 10-15 sec, then every 15 sec~the tank~
26662~after 10 min~~
=16063~Sir Zeliek~??~Undead~780920,2370650,780920,780920
28835~first after 24 sec, then every 12-15 sec~~
57376~first after 10-15 sec, then every 15 sec~the tank~
28883~every 15 sec~the tank~
57377~~~
26662~after 10 min~~
]],
["Naxxramas~Patchwerk"]=[[
=16028~Patchwerk~??~Undead~4322950,13038575,4322950,4322950
32309~every 3 sec~~
28131~at 5% health~~
28308~follows from another spell~~
26662~after 6 min~~
]],
["Naxxramas~Grobbulus"]=[[
=15931~Grobbulus~??~Undead~2928450,9552325,2928450,2928450
28280~every 5 sec~~
28240~every 15 sec~~
28157~first after 10 sec, then every 20 sec~the tank~
28169~after 20 sec~a random player~
26662~after 9-12 min~~
+16363~Grobbulus Cloud~80~~17010
28158~~~
]],
["Naxxramas~Gluth"]=[[
=15932~Gluth~??~Undead~2789000,8436725,2789000,2789000
25646~every 10 sec~the tank~
28374~every 90-110 sec~~
28404~every 1 sec~~
26662~after 6 min~~
28371~every 22 sec~~
]],
["Naxxramas~Thaddius"]=[[
=15928~Thaddius~??~Undead~3834875,30400100,3834875,3834875
28167~every 15 sec~the tank~
28089~every 30 sec~~
28299~~the tank~
27680~after 6 min~~
+15929~Stalagg~??~Undead~836700,2091750,836700,836700
54529~first after 10 sec, then every 19 sec~~
28135~first after 5 sec, then every 3 sec~~
28337~every 20 sec~~
28099~every 5 sec~a random player~
28096~every 5 sec~~
28111~every 5 sec~~
+15930~Feugen~??~Undead~836700,2091750,836700,836700
54529~first after 10 sec, then every 19 sec~~
28135~first after 5 sec, then every 3 sec~~
28337~every 20 sec~~
28099~every 5 sec~a random player~
28096~every 5 sec~~
28111~every 5 sec~~
]],
["Naxxramas~Sapphiron"]=[[
=15989~Sapphiron~??~Undead~4183500,13038575,4183500,4183500
19983~first after 5 sec, then every 10 sec~the tank~
55697~every 10 sec~~
28542~first after 17 sec, then every 24 sec~~
28531~at the start~~
28522~~~
28524~~~
26662~after 15 min~~
]],
["Naxxramas~Kel'Thuzad"]=[[
=15990~Kel'Thuzad~??~Undead~5229375,14642250,5229375,5229375
28478~every 2-10 sec~the tank~
27810~every 25 sec~a random player~
27808~every 45 sec~a random player~
28410~every 90 sec~a random player~
27819~every 30 sec~~
28498~after 15 min~~
+16427~Soldier of the Frozen Wastes~80~Undead~1600,4400,1600,1600
28467~first after 5 sec, then every 15 sec~the tank~
28468~at 35% health~~
28470~every 15 sec~the tank~
+16428~Unstoppable Abomination~80~Undead~75600,207900,75600,75600
28467~first after 5 sec, then every 15 sec~the tank~
28468~at 35% health~~
28470~every 15 sec~the tank~
]],
["Onyxia's Lair~Onyxia"]=[[
=10184~Onyxia~??~Dragonkin~4880750,22312000,4880750,4880750
18500,69293,18500,69293~every 15-30 sec~~
18435,68970,18435,68970~every 10-20 sec~~
68867,69286,68867,69286~every 15-20 sec~~
68868~every 2-5 sec~the tank~
68968~every 46 sec~~
18392,68926,18392,68926~every 3.5 sec~a random player~
18431~every 22-26 sec~~
22191~~~
+36561~Onyxian Lair Guard~80~Dragonkin~189000,630000,189000,189000
68958~every 15 sec~~
68959,68964,68959,68964~first after 10 sec, then every 18-21 sec~~
]],
["The Eye of Eternity~Malygos"]=[[
=28859~Malygos~??~Dragonkin~6972500,19523000,6972500,6972500
56272~every 12-15 sec~the tank~
61693~every 10-15 sec~~
56046~every 20-30 sec~~
56431~every 15 sec~~
56505~every 7 sec~~
57432~every 3 sec~~
57430~every 12 sec~a random player~
56071~every 7 sec~~
56105~~~
59099~~~
56070~~~
64238~~~
+30084~Power Spark~80~Elemental~12600,37800,12600,12600
56152~every 1 sec~~
+30245~Nexus Lord~80~Humanoid~378000,567000,378000,378000
57058~first after 3-10 sec, then every 10-15 sec~~
57060~first after 8-14 sec, then every 20-30 sec~~
+30249~Scion of Eternity~80~Humanoid~201600,302400,201600,201600
56397~every 5-8 sec~~
]],
["The Obsidian Sanctum~Tenebron"]=[[
=30452~Tenebron~??~Dragonkin~976150,2231200,976150,976150
57570~first after 10 sec, then every 17.5 sec~the tank~
57579~first after 20 sec, then every 22.5 sec~a random player~
+30882~Twilight Egg~80~~25200,81900,25200,25200
60708~~the tank~
+30890~Twilight Whelp~81~Dragonkin~65165,156396,65165,65165
60708~~the tank~
]],
["The Obsidian Sanctum~Shadron"]=[[
=30451~Shadron~??~Dragonkin~976150,2231200,976150,976150
57570~first after 10 sec, then every 17.5 sec~the tank~
57579~first after 20 sec, then every 22.5 sec~a random player~
58766~~~
+30882~Twilight Egg~80~~25200,81900,25200,25200
60708~~the tank~
+30890~Twilight Whelp~81~Dragonkin~65165,156396,65165,65165
60708~~the tank~
]],
["The Obsidian Sanctum~Vesperon"]=[[
=30449~Vesperon~??~Dragonkin~976150,2231200,976150,976150
57570~first after 10 sec, then every 17.5 sec~the tank~
57579~first after 20 sec, then every 22.5 sec~a random player~
58835~~~
+30882~Twilight Egg~80~~25200,81900,25200,25200
60708~~the tank~
+30890~Twilight Whelp~81~Dragonkin~65165,156396,65165,65165
60708~~the tank~
]],
["The Obsidian Sanctum~Sartharion"]=[[
=28860~Sartharion~??~Dragonkin~2510100,7669750,2510100,2510100
56916~after 15 min~~
57598~first after 15 sec, then every 1.5-25 sec~~
56909~first after 7 sec, then every 10 sec~the tank~
56908~first after 6 sec, then every 10 sec~the tank~
56910~first after 11 sec, then every 18 sec~~
60639~~~
61248~at the start~~
58105~at the start~~
61251~at the start~~
61254~at the start~~
57492~~~
61632~at 30% health~~
+30882~Twilight Egg~80~~25200,81900,25200,25200
60708~~the tank~
+30890~Twilight Whelp~81~Dragonkin~65165,156396,65165,65165
60708~~the tank~
]],
["The Ruby Sanctum~Halion"]=[[
=39863~Halion~??~Dragonkin~11156000,40440500,15339500,58569000
74524~every 8-10 sec~the tank~
74531~every 10 sec~~
74525,74526,74527,74528~first after 10-15 sec, then every 10-12 sec~the tank~
74562~first after 15-18 sec, then every 25 sec~a random player~
74808~at 75% health~~
74807~first after 15-18 sec, then every 25 sec~~
74718~~~
26662~after 8 min~~
+40081~Orb Carrier~80~~12600
78861~~~
74768~~~
+40681~Living Inferno~82~Elemental~1078480
75885~~~
]],
["The Ruby Sanctum~Baltharus the Warborn"]=[[
=39751~Baltharus the Warborn~??~Dragonkin~3486250,11156000,3486250,3486250
40504~first after 11 sec, then every 24 sec~the tank~
75125~first after 15 sec, then every 24 sec~~
74502~first after 13 sec, then every 26 sec~a random player~
74509~at the start~~
74507~follows from another spell~~
]],
["The Ruby Sanctum~Saviana Ragefire"]=[[
=39747~Saviana Ragefire~??~Dragonkin~4183500,13945000,4183500,4183500
74403,74404,74403,74404~first after 10 sec, then every 20-30 sec~the tank~
74452~~~
74453~follows from another spell~~
78722~first after 15 sec, then every 15-20 sec~~
]],
["The Ruby Sanctum~General Zarithrian"]=[[
=39746~General Zarithrian~??~Dragonkin~4141665,14098395,4141665,4141665
74398~first after 18 sec, then every 40 sec~~
74384~first after 14 sec, then every 30 sec~~
74367~first after 9 sec, then every 15 sec~the tank~
+39814~Onyx Flamecaller~82~Dragonkin~202215,741455,202215,202215
74392,74393,74392,74393~every 20-30 sec~~
74394,74395,74394,74395~first after 5 sec, then every 8 sec~the tank~
]],
["Trial of the Crusader~Icehowl"]=[[
=34797~Icehowl~??~Beast~3486250,13247750,4183500,18128500
66734~every 1 sec~~
66759,67657,67658,67659~every 1 sec~~
66770,67654,67655,67656~first after 8.5-9 sec, then every 14-17 sec~~
67345,67663,67664,67665~every 16 sec~~
66688~first after 17-20 sec, then every 20-30 sec~a random player~
66758~~~
66683,67660,67661,67662~~~
+34796~Gormok the Impaler~??~Humanoid~2231200,8924800,2789000,11853250
66331,67477,67478,67479~every 11 sec~~
66330,67647,67648,67649~first after 16 sec, then every 21 sec~~
66342~every 21 sec~~
66636~~~
+34799~Dreadscale~??~Beast~1255050,5020200,1673400,6693600
66794,67644,67645,67646~first after 16-18 sec, then every 17-18 sec~~
66879,67624,67625,67626~~~
66821~~~
66796,67632,67633,67634~~~
66902,67627,67628,67629~~~
68335~~~
+34800~Snobold Vassal~82~Humanoid~134810,539240,188734,808860
66408~every 8 sec~~
66313~first after 10-30 sec, then every 20-30 sec~~
66407~every 30-35 sec~~
+35144~Acidmaw~??~Beast~1255050,5020200,1673400,6693600
66794,67644,67645,67646~first after 16-18 sec, then every 17-18 sec~~
66824,67612,67613,67614~~~
66818~~~
66880,67606,67607,67608~~~
66901,67615,67616,67617~~~
68335~~~
]],
["Trial of the Crusader~Lord Jaraxxus"]=[[
=34780~Lord Jaraxxus~??~Demon~4183500,20220250,5299100,26495500
66532,66963,66964,66965~first after 6-8 sec, then every 11-13 sec~the tank~
66528,67029,67030,67031~first after 6-8 sec, then every 11-19 sec~a random player~
66237,67049,67050,67051~first after 16-19 sec, then every 21-27 sec~a random player~
66228,67106,67107,67108~first after 13-26 sec, then every 42-52 sec~~
66197,68123,68124,68125~first after 11-29 sec, then every 30-39 sec~a random player~
66269,67898,67899,67900~after 20 sec~~
66326~first after 6-8 sec, then every 11-19 sec~~
66327~all the time~~
66258,67901,67902,67903~~~
64238~after 10 min~~
+34815~Felflame Infernal~82~Demon~80886,215696,94367,310063
66494~first after 10-14 sec, then every 20-21 sec~a random player~
66327~all the time~~
+34826~Mistress of Pain~82~Demon~337025,943670,337025,943670
66378,67097,67098,67099~first after 7-12 sec, then every 10-16 sec~the tank~
66283~first after 11-13 sec, then every 20-22 sec~a random player~
66336,67076,67077,67078~first after 7-10 sec, then every 25-35 sec~~
66326~first after 11-13 sec, then every 20-22 sec~~
66327~all the time~~
]],
["Trial of the Crusader~Faction Champions"]=[[
=34460~Kavina Grovesong~??~Humanoid~403200,2419200,604800,3225600
65860~below 50% health, every 1 min~~
65862,67951,67952,67953~every 5-15 sec~the tank~
65856,67944,67945,67946~every 5-15 sec~the tank~
65854,67947,67948,67949~every 5-15 sec~the tank~
65855,67941,67942,67943~every 5-15 sec~the tank~
65857~every 10-15 sec~a random player~
65863~every 15-20 sec~the tank~
65861~every 3 min~~
65547~~~
=34461~Tyrius Duskblade~??~Humanoid~403200,2419200,604800,3225600
66020~every 10-15 sec~the tank~
66019,67929,67930,67931~every 5-8 sec~the tank~
66017,68753,68754,68755~every 35 sec~the tank~
66047,67935,67936,67937~every 5-10 sec~the tank~
66023~below 50% health, every 1 min~~
66021,67938,67939,67940~every 10-15 sec~the tank~
66018~every 2 min~the tank~
65547~~~
=34463~Shaabad~??~Humanoid~403200,2419200,604800,3225600
65973,68100,68101,68102~every 5-8 sec~the tank~
65974~every 5-8 sec~the tank~
65970~every 5-9 sec~the tank~
65983~every 10 min~~
65980~every 10 min~~
65989~every 30 sec~~
65990~every 30 sec~~
65992~every 30 sec~~
65547~~~
=34465~Velanaa~??~Humanoid~403200,2419200,604800,3225600
66115,68756,68757,68758~every 25 sec~~
66010~below 25% health, every 5 min~~
66116,68621,68622,68623~every 10-15 sec~~
66113,68008,68009,68010~every 10-15 sec~~
66112,68011,68012,68013~every 10-15 sec~~
66114,68014,68015,68016~every 10-15 sec~~
66009~every 5 min~~
66613~every 40 sec~the player farthest away~
65547~~~
=34466~Anthar Forgemender~??~Humanoid~322560,1935360,483840,2580480
66177,68035,68036,68037~every 10-15 sec~~
66099,68032,68033,68034~every 10-15 sec~~
66104,68023,68024,68025~every 10-15 sec~~
65546,68624,68625,68626~every 10-15 sec~~
66100,68026,68027,68028~every 10-15 sec~~
65543~below 50% health, every 30 sec~~
65547~~~
=34467~Alyssia Moonstalker~??~Humanoid~403200,2419200,604800,3225600
65883,67977,67978,67979~every 5-15 sec~the tank~
65871~below 25% health, every 90 sec~~
65870~every 20 sec~~
65866,67983,67984,67985~every 5-15 sec~the tank~
65880~every 30 sec~~
65867~every 5-15 sec~the tank~
66207~every 8 sec~the tank~
65877~every 1 min~a random player~
65868,67988,67989,67990~~the tank~
65547~~~
=34468~Noozle Whizzlestick~??~Humanoid~322560,1935360,483840,2580480
65799,67994,67995,67996~every 5-15 sec~the tank~
65791,67997,67998,67999~every 5-15 sec~the tank~
65800,68000,68001,68002~every 6 sec~~
65792~below 50% health, every 15 sec~~
65790~every 24 sec~~
65807,68003,68004,68005~every 5-15 sec~the tank~
65802~below 25% health, every 5 min~~
65801~every 15 sec~a random player~
65547~~~
=34469~Melador Valestrider~??~Elemental~403200,2419200,604800,3225600
66093,67957,67958,67959~every 10-15 sec~~
66066,67965,67966,67967~every 10-15 sec~~
66067,67968,67969,67970~every 10-15 sec~~
66065,67971,67972,67973~every 10-15 sec~~
66068~every 10-15 sec~~
66086,67974,67975,67976~every 2-3 min~~
65860~below 50% health, every 1 min~~
66071~every 1 min~~
65547~~~
=34470~Saamul~??~Humanoid~403200,2419200,604800,3225600
66055,68115,68116,68117~every 10-15 sec~~
66053,68118,68119,68120~every 10-15 sec~~
66056,68627,68628,68629~every 10-15 sec~~
65983~every 10 min~~
65980~every 10 min~~
66054~every 45 sec~a random player~
66063~every 10-15 sec~a random player~
65973,68100,68101,68102~every 5-10 sec~the tank~
65547~~~
=34471~Baelnor Lightbearer~??~Humanoid~403200,2419200,604800,3225600
66011~every 3 min~~
66003~every 5-8 sec~the tank~
66010~below 25% health, every 5 min~~
66006~every 10-15 sec~~
66007~every 40 sec~the tank~
66009~every 5 min~the tank~
66005,68017,68018,68019~every 10-15 sec~the tank~
66008~every 1 min~~
65547~~~
=34472~Irieth Shadowstep~??~Humanoid~403200,2419200,604800,3225600
65955,68097,68098,68099~every 5-10 sec~the tank~
65960~every 2 min~~
65961~below 50% health, every 90 sec~~
65956~every 2 min~~
66178,68759,68760,68761~every 20-30 sec~the tank~
65954~every 5 sec~the tank~
65957,68094,68095,68096~every 15-25 sec~the tank~
65547~~~
=34473~Brienna Nightfell~??~Humanoid~322560,1935360,483840,2580480
65542~every 45 sec~~
65490,68091,68092,68093~every 10-15 sec~the tank~
65541,68088,68089,68090~every 10-15 sec~the tank~
65488,68042,68043,68044~every 10-15 sec~the tank~
65492,68038,68039,68040~every 10-15 sec~the tank~
65545~every 2 min~the tank~
65544~below 25% health, every 3 min~~
65546,68624,68625,68626~every 10-15 sec~~
65543~every 30 sec~~
65547~~~
=34474~Serissa Grimdabbler~??~Humanoid~322560,1935360,483840,2580480
65816,68145,68146,68147~every 30 sec~~
65810,68133,68134,68135~every 10-20 sec~the tank~
65814,68136,68137,68138~every 10-20 sec~the tank~
65815~every 10-20 sec~the tank~
65809~every 10-15 sec~a random player~
65819,68148,68149,68150~every 5-15 sec~the tank~
65821,68151,68152,68153~every 5-15 sec~the tank~
65812,68154,68155,68156~every 5-15 sec~the tank~
65547~~~
=34475~Shocuul~??~Humanoid~403200,2419200,604800,3225600
65947~every 90 sec~~
65930~every 2 min~~
65926,68782,68783,68784~every 5-8 sec~the tank~
65927,68762,68763,68764~every 5-10 sec~the tank~
65935~every 1 min~the tank~
65924~every 10-15 sec~the tank~
65936~every 10-15 sec~the tank~
65940~every 5 min~the tank~
65932~every 5 min~~
65547~~~
]],
["Trial of the Crusader~Eydis Darkbane"]=[[
=34496~Eydis Darkbane~??~Undead~6066075,27890000,8367000,39046000
66073~at the start~~
66075,67312,67313,67314~every 21 sec~the tank~
65950,67296,67297,67298~every 45 sec~~
66001,67281,67282,67283~every 45 sec~~
65916,67248,67249,67250~~~
66132~at the start~~
65766,67270,67271,67272~at the start~~
65768,67262,67263,67264~at the start~~
66046,67206,67207,67208~~~
66058,67182,67183,67184~~~
65858,67259,67260,67261~~~
65876,67306,67307,67308~~~
65874,67256,67257,67258~~~
64238~~~
]],
["Trial of the Crusader~Anub'arak"]=[[
=34564~Anub'arak~??~Undead~4183500,20917500,5438550,27192750
66118,67630,68646,68647~at 30% health~~
66012~every 21-28 sec~the tank~
66013,67700,68509,68510~first after 17-30 sec, then every 18-26 sec~~
66332,67755,67756,67757~first after 11 sec, then every 45 sec~~
66379~first after 30 sec, then every 30.5 sec~~
53757~at the start~~
66169~~~
66339~~~
65919,67858,67859,67860~follows from another spell~~
26662~after 10 min~~
+34605~Swarm Scarab~80~Undead~18900,113400,24570,147420
65774~all the time~~
66092~~~
+34606~Frost Sphere~80~Critter~3000,9000,3000,3000
66193,67855,67856,67857~~~
+34607~Nerubian Burrower~82~Undead~218392,655177,242658,727974
67720~all the time~~
66128~all the time~~
]],
["Trial of the Crusader~Fjola Lightbane"]=[[
=34497~Fjola Lightbane~??~Undead~6066075,27890000,8367000,39046000
66073~at the start~~
66075,67312,67313,67314~every 21 sec~the tank~
65950,67296,67297,67298~every 45 sec~~
66001,67281,67282,67283~every 45 sec~~
65916,67248,67249,67250~~~
66132~at the start~~
65766,67270,67271,67272~at the start~~
65768,67262,67263,67264~at the start~~
66046,67206,67207,67208~~~
66058,67182,67183,67184~~~
65858,67259,67260,67261~~~
65876,67306,67307,67308~~~
65874,67256,67257,67258~~~
64238~~~
]],
["Ulduar~Flame Leviathan"]=[[
=33113~Flame Leviathan~??~Mechanical~23009250,70000693,23009250,23009250
62374~every 31 sec~~
62375~every 15 sec~~
62400~every 4 sec~~
62396~every 20 sec~~
62376~~the tank~
+33090~Pool of Tar~80~~2
62292~~~
+33108~Hodir's Fury Targetting Reticle~80~~4274
62533~~~
+33142~Leviathan Defense Turret~80~Mechanical~64000
62402~~~
+33364~Thorim's Hammer Targetting Reticle~80~~4274
62911~~~
+33367~Freya's Ward~80~~5342
62906~~~
+33369~Mimiron's Inferno Targetting Reticle~80~~4274
62909~~~
+33387~Writhing Lasher~80~Elemental~64260,190260,64260,64260
65062~~the tank~
+34275~Ward of Life~80~Elemental~302400,504000,302400,302400
65062~~the tank~
]],
["Ulduar~Ignis the Furnace Master"]=[[
=33118~Ignis the Furnace Master~??~Giant~5578000,19523000,5578000,5578000
62488~every 30-40 sec~~
62546~first after 10 sec, then every 20 sec~the tank~
62680~first after 32 sec, then every 25 sec~the tank~
62707~first after 25 sec, then every 24 sec~~
62717~~~
62836~follows from another spell~~
62383~follows from another spell~~
64238~every 30-40 sec~~
+33121~Iron Construct~80~Mechanical~3780000
62382,67114,62382,67114~every 1 sec~~
64473~~~
62373~~~
]],
["Ulduar~Razorscale"]=[[
=33186~Razorscale~??~Dragonkin~3555975,12550500,3555975,3555975
63815~first after 3 sec, then every 3-4 sec~a random player~
63236~first after 9 sec, then every 6-12 sec~a random player~
63317~every 21 sec~~
64821~every 12 sec~~
64016~every 8 sec~~
62666~~~
62926~follows from another spell~~
63135~follows from another spell~~
64774~follows from another spell~~
47008~after 10 min~~
+33245~Razorscale Spawner~80~~12600
62899~at the start~~
63798~after 6 sec~~
63968~after 6 sec~~
+33388~Dark Rune Guardian~80~Humanoid~100800,277200,100800,100800
64757~first after 23 sec, then every 13-25 sec~the tank~
+33453~Dark Rune Watcher~80~Humanoid~80640,221760,80640,80640
63809~first after 5 sec, then every 3 sec~the tank~
64758~first after 34 sec, then every 9-15 sec~the tank~
+33846~Dark Rune Sentinel~80~Humanoid~163800,390600,163800,163800
45026~first after 9 sec, then every 5-9 sec~the tank~
46763~first after 15 sec, then every 25 sec~~
63808~first after 17 sec, then every 10-13 sec~~
]],
["Ulduar~XT-002 Deconstructor"]=[[
=33293~XT-002 Deconstructor~??~Mechanical~5000008,22499979,5000008,5000008
63018~first after 9-11 sec, then every 16-20 sec~~
63024~first after 18-21 sec, then every 16-20 sec~~
62776~every 1 min~~
63849~~~
65737~~~
64210~follows from another spell~~
64203~follows from another spell~~
62790~follows from another spell~~
26662~after 10 min~~
+33329~Heart of the Deconstructor~??~~1800021,7199999,1800021,1800021
62789~~~
+33343~XS-013 Scrapbot~80~Mechanical~6426,25000,6426,6426
62832~every 1 sec~~
+33344~XM-024 Pummeller~80~Mechanical~189000,504000,189000,189000
5568~first after 17 sec, then every 11 sec~~
8374~first after 19 sec, then every 8 sec~~
10966~first after 19 sec, then every 14 sec~the tank~
+33346~XE-321 Boombot~80~Mechanical~12600,50400,12600,12600
62834~every 1 sec~~
+34004~Life Spark~80~Elemental~50400,176400,50400,50400
64230~every 12 sec~the tank~
64227~at the start~~
]],
["Ulduar~Stormcaller Brundir"]=[[
=32857~Stormcaller Brundir~??~Humanoid~2998175,10040400,2998175,2998175
61879~every 9-17 sec~a random player~
61869~every 25-40 sec~~
61915~every 10-25 sec~~
61887~every 35 sec~~
64187~at the start~~
47008~after 15 min~~
+32958~Lightning Elemental~80~Elemental~12600,25200,12600,12600
62054~~~
]],
["Ulduar~Steelbreaker"]=[[
=32867~Steelbreaker~??~Giant~2998175,10040400,2998175,2998175
61903~every 15-20 sec~the tank~
61911~every 20-40 sec~a random player~
64637~every 36-61 sec~the tank~
61890~at the start~~
61902~when it kills someone~~
47008~after 15 min~~
+32958~Lightning Elemental~80~Elemental~12600,25200,12600,12600
62054~~~
]],
["Ulduar~Runemaster Molgeim"]=[[
=32927~Runemaster Molgeim~??~Humanoid~2998175,10040400,2998175,2998175
61973~every 32-40 sec~~
62274~every 27-34 sec~~
62269~every 30-40 sec~a random player~
62273~every 30-45 sec~a random player~
47008~after 15 min~~
+32958~Lightning Elemental~80~Elemental~12600,25200,12600,12600
62054~~~
]],
["Ulduar~Kologarn"]=[[
=32930~Kologarn~??~Giant~3625700,15339500,3625700,3625700
63716~every 2 sec~the tank~
63356~first after 8 sec, then every 14 sec~the tank~
63573~first after 8 sec, then every 14 sec~the tank~
63766~every 17 sec~~
62166~first after 15 sec, then every 25 sec~~
63629~~~
62030~~the tank~
64238~after 8 min~~
+33632~Focused Eyebeam~81~~26066
63347~~~
+33802~Focused Eyebeam Right~81~~26066
63347~~~
]],
["Ulduar~Auriaya"]=[[
=33515~Auriaya~??~Giant~3137625,16734000,3137625,3137625
64449~after 1 min~~
64386~every 35 sec~~
64422~first after 45 sec, then every 50 sec~~
64396~first after 70 sec, then every 40 sec~the tank~
64389~first after 36 sec, then every 35 sec~~
47008~after 10 min~~
+34014~Sanctum Sentry~??~Beast~334680,557800,334680,334680
64666~every 5 sec~the tank~
64375~every 10 sec~the tank~
64369~all the time~~
+34035~Feral Defender~??~Beast~202900,613580,202900,202900
64496~first after 3 sec, then every 5 sec~a random player~
64478~first after 6 sec, then every 5 sec~the tank~
64481~all the time~~
64457~~~
64455~all the time~~
]],
["Ulduar~Hodir"]=[[
=32845~Hodir~??~Giant~8115990,32477905,8115990,8115990
62234~every 48-49 sec~~
61968~every 48-49 sec~~
62469~every 17-20 sec~a random player~
62038~at the start~~
62501~~~
62478~~~
65280~follows from another spell~~
26662~after 8 min~~
+32926~Flash Freeze~80~~40000,100000,40000,40000
62226~every 2.5 sec~~
+33169~Icicle~80~Elemental~12600
62236~every 1 min~~
+33173~Snowpacked Icicle~80~Elemental~12600
62236~every 1 min~~
]],
["Ulduar~Thorim"]=[[
=32865~Thorim~??~Giant~4183500,20917500,4183500,4183500
62042~every 16 sec~the tank~
62016~every 16 sec~~
62130~every 20 sec~the tank~
62131~every 15 sec~a random player~
62276~at the start~~
62466~~~
62976~~~
62560~~~
+32872~Runic Colossus~82~Mechanical~134810,808860,134810,134810
62465~every 8 sec~~
62338~first after 10-24 sec, then every 45 sec~~
62339~first after 12-35 sec, then every 15-22 sec~the tank~
62613~first after 10-30 sec, then every 15 sec~a random player~
+32873~Ancient Rune Giant~82~Humanoid~202215,808860,202215,202215
62526~every 12 sec~a random player~
62411~every 8 sec~the tank~
62942~at the start~~
+32874~Iron Ring Guard~81~Humanoid~26066,130330,26066,26066
62331~every 12 sec~the tank~
64151~every 5 sec~the tank~
62334~below 60% health, every 10 sec~~
62335~first after 5 sec, then every 1.5 sec~a random player~
62333~every 7 sec~a random player~
42724~every 6 sec~the tank~
48639~every 9 sec~the tank~
62332~every 15 sec~the tank~
+32875~Iron Honor Guard~81~Humanoid~32582,169429,32582,32582
62331~every 12 sec~the tank~
64151~every 5 sec~the tank~
62334~below 60% health, every 10 sec~~
62335~first after 5 sec, then every 1.5 sec~a random player~
62333~every 7 sec~a random player~
42724~every 6 sec~the tank~
48639~every 9 sec~the tank~
62332~every 15 sec~the tank~
+32876~Dark Rune Champion~82~Humanoid~53924,296582,53924,53924
62321~every 10 sec~~
32323~every 12 sec~a random player~
62322~every 8 sec~the tank~
62327~every 2.5 sec~a random player~
62328~every 4 sec~a random player~
15578~every 6 sec~~
35054~every 8 sec~the tank~
62326~every 5 sec~the tank~
38313~every 6 sec~the tank~
62320~all the time~~
+32877~Dark Rune Warbringer~82~Humanoid~33702,188734,33702,33702
62321~every 10 sec~~
32323~every 12 sec~a random player~
62322~every 8 sec~the tank~
62327~every 2.5 sec~a random player~
62328~every 4 sec~a random player~
15578~every 6 sec~~
35054~every 8 sec~the tank~
62326~every 5 sec~the tank~
38313~every 6 sec~the tank~
62320~all the time~~
+32882~Jormungar Behemoth~82~Beast~269620,808860,269620,269620
62334~below 60% health, every 10 sec~~
61967~first after 8 sec, then every 23 sec~a random player~
61964~first after 20 sec, then every 23 sec~~
62335~first after 5 sec, then every 1.5 sec~a random player~
62318~first after 9 sec, then every 12 sec~the tank~
40652~every 5 sec~the tank~
16496~every 3.5 sec~the tank~
62317~every 9 sec~the tank~
62444~first after 5 sec, then every 12 sec~the tank~
57807~first after 8 sec, then every 12 sec~the tank~
62315~every 12 sec~the tank~
62316~first after 5 sec, then every 15 sec~the tank~
+32883~Captured Mercenary Soldier~80~Humanoid~138600,415800,138600,138600
62334~below 60% health, every 10 sec~~
61967~first after 8 sec, then every 23 sec~a random player~
61964~first after 20 sec, then every 23 sec~~
62335~first after 5 sec, then every 1.5 sec~a random player~
62318~first after 9 sec, then every 12 sec~the tank~
40652~every 5 sec~the tank~
16496~every 3.5 sec~the tank~
62317~every 9 sec~the tank~
62444~first after 5 sec, then every 12 sec~the tank~
57807~first after 8 sec, then every 12 sec~the tank~
62315~every 12 sec~the tank~
62316~first after 5 sec, then every 15 sec~the tank~
+33378~Thunder Orb~80~~12600
63238~~~
]],
["Ulduar~Freya"]=[[
=32906~Freya~??~Giant~1394500,4183500,1394500,1394500
62686~first after 10 sec, then every 1 min~~
62685~first after 10 sec, then every 1 min~~
62687~first after 10 sec, then every 1 min~~
62467~after 5 sec~~
62623~first after 17 sec, then every 15-20 sec~a random player~
64648~every 18 sec~~
62437~first after 35 sec, then every 25-35 sec~~
62862~first after 20 sec, then every 45-55 sec~~
62450~first after 1 min, then every 38-48 sec~~
62528~at the start~~
62519~at the start~~
62386~at the start~~
47008~after 10 min~~
+32916~Snaplasher~81~Elemental~312792,977475,312792,312792
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+32918~Detonating Lasher~81~Elemental~71682,234594,71682,71682
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+33228~Eonar's Gift~81~~19550,65165,19550,19550
62584~after 12 sec~~
62619~all the time~~
+34129~Nature Bomb~80~~25200
64587~~~
]],
["Ulduar~Leviathan Mk II"]=[[
=33432~Leviathan Mk II~??~Mechanical~1742400,6969600,1742400,1742400
63666~every 14 sec~~
62997~every 22 sec~~
63631~every 30 sec~the tank~
64383~~~
64582~~~
65347~~~
64570~~~
64238~~~
+33670~Aerial Command Unit~??~Mechanical~1161600,4646400,1161600,1161600
63811~every 15 sec~~
64383~~~
64582~~~
63689~~~
64238~~~
+34047~Rocket Strike~83~~13945
64064~all the time~~
+34121~Flames (Spread)~80~Mechanical~12600
64627~~~
+34147~Emergency Fire Bot~80~Mechanical~12600,50400,12600,12600
64619~~~
+34362~Proximity Mine~80~Mechanical~12600
66351~every 35 sec~~
+34363~Flames (Initial)~80~Mechanical~12600
64561~every 6 sec~~
]],
["Ulduar~Mimiron"]=[[
=33350~Mimiron~??~Mechanical~1742400
64563~every 30 sec~~
64582~~~
65096~~~
64383~~~
64238~every 30 sec~~
+33670~Aerial Command Unit~??~Mechanical~1161600,4646400,1161600,1161600
63811~every 15 sec~~
64383~~~
64582~~~
63689~~~
64238~~~
+34047~Rocket Strike~83~~13945
64064~all the time~~
+34121~Flames (Spread)~80~Mechanical~12600
64627~~~
+34147~Emergency Fire Bot~80~Mechanical~12600,50400,12600,12600
64619~~~
+34362~Proximity Mine~80~Mechanical~12600
66351~every 35 sec~~
+34363~Flames (Initial)~80~Mechanical~12600
64561~every 6 sec~~
]],
["Ulduar~General Vezax"]=[[
=33271~General Vezax~??~~6275250,23009250,6275250,6275250
62660~first after 13 sec, then every 10 sec~a random player~
62661~first after 10 sec, then every 8-15 sec~the tank~
62662~every 63 sec~~
63276~first after 20 sec, then every 40 sec~~
63081~every 30 sec~~
62692~at the start~~
63364~~~
63145~~~
68415~follows from another spell~~
64646~follows from another spell~~
63338~follows from another spell~~
26662~after 10 min~~
+33524~Saronite Animus~??~~1575785,9412875,1575785,1575785
63420~~~
]],
["Ulduar~Yogg-Saron"]=[[
=33288~Yogg-Saron~??~~10999997,43999264,10999997,10999997
64163~every 13-22 sec~~
64189~every 1 min~~
64465~every 5 sec~~
63894~~~
64022~~~
+33136~Guardian of Yogg-Saron~82~~220000,935000,220000,220000
63038~first after up to 8 sec, then every 8 sec~~
62714~~~
+33292~Ominous Cloud~80~~12600
63031~~~
+33881~Death Ray~81~~5492
63883~~~
+33890~Brain of Yogg-Saron~??~~1371428,6857147,1371428,1371428
64059~~~
+33943~Influence Tentacle~82~~8000,40000,8000,8000
63305~~~
+33966~Crusher Tentacle~82~~400000,2000001,400000,400000
64146~~~
57688~~~
64145~~~
+33983~Constrictor Tentacle~82~~20000,100000,20000,20000
64123~~~
64125~~~
64144~~~
1953~~~
48020~~~
+33985~Corruptor Tentacle~82~~120000,600000,120000,120000
64156~at the start, then every 2 sec~~
64153~at the start, then every 2 sec~~
64152~at the start, then every 2 sec~~
64157~at the start, then every 2 sec~~
+33988~Immortal Guardian~82~~150000,425001,150000,150000
64159~first after 2 sec, then every 9.5 sec~~
]],
["Ulduar~Algalon the Observer"]=[[
=32871~Algalon the Observer~??~Elemental~8367000,34862500,8367000,8367000
64395~every 3-4.5 sec~the tank~
64412~every 15.5 sec~the tank~
62301~every 25.5 sec~~
64443~every 90.5 sec~~
64122~~~
64994~~~
64487~~~
47008~~~
+32955~Collapsing Star~80~Elemental~88200,176400,88200,88200
62189~~~
+33052~Living Constellation~81~~260660,521320,260660,260660
64599~every 5 sec~~
+34099~Worm Hole~80~Elemental~12600
64450~~~
]],
["Ulduar~Elder Ironbranch"]=[[
=32913~Elder Ironbranch~??~Elemental~1394500,4462400,1394500,1394500
62310~first after 10 sec, then every 17 sec~the tank~
62275~first after 15 sec, then every 20 sec~~
62285~first after 3 sec, then every 14 sec~~
+32916~Snaplasher~81~Elemental~312792,977475,312792,312792
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+32918~Detonating Lasher~81~Elemental~71682,234594,71682,71682
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+33228~Eonar's Gift~81~~19550,65165,19550,19550
62584~after 12 sec~~
62619~all the time~~
+34129~Nature Bomb~80~~25200
64587~~~
]],
["Ulduar~Elder Stonebark"]=[[
=32914~Elder Stonebark~??~Elemental~1394500,4462400,1394500,1394500
62344~first after 40 sec, then every 1 min~~
62325~first after 5 sec, then every 20 sec~~
62337~first after 20 sec, then every 30 sec~~
+32916~Snaplasher~81~Elemental~312792,977475,312792,312792
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+32918~Detonating Lasher~81~Elemental~71682,234594,71682,71682
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+33228~Eonar's Gift~81~~19550,65165,19550,19550
62584~after 12 sec~~
62619~all the time~~
+34129~Nature Bomb~80~~25200
64587~~~
]],
["Ulduar~Elder Brightleaf"]=[[
=32915~Elder Brightleaf~??~Elemental~1533950,5856900,1533950,1533950
62239~every 10 sec~~
62240~first after 5 sec, then every 15 sec~~
62207~first after 6 sec, then every 22-26 sec~~
+32916~Snaplasher~81~Elemental~312792,977475,312792,312792
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+32918~Detonating Lasher~81~Elemental~71682,234594,71682,71682
62589~every 14 sec~a random player~
62532~after 6 sec~~
62653~every 12 sec~the tank~
62648~every 10 sec~a random player~
62649~every 6 sec~the tank~
62608~every 10 sec~the tank~
62566~at the start~~
62664~at the start~~
+33228~Eonar's Gift~81~~19550,65165,19550,19550
62584~after 12 sec~~
62619~all the time~~
+34129~Nature Bomb~80~~25200
64587~~~
]],
["Ulduar~VX-001"]=[[
=33651~VX-001~??~Mechanical~1742400,6969600,1742400,1742400
64533~every 10 sec~~
64402~every 20 sec~~
64840~every 3.5 sec~~
64352~every 2 sec~~
63414~every 1 min~~
65192~every 10 sec~~
64623~every 45 sec~~
64383~~~
64582~~~
64238~~~
+33670~Aerial Command Unit~??~Mechanical~1161600,4646400,1161600,1161600
63811~every 15 sec~~
64383~~~
64582~~~
63689~~~
64238~~~
+34047~Rocket Strike~83~~13945
64064~all the time~~
+34121~Flames (Spread)~80~Mechanical~12600
64627~~~
+34147~Emergency Fire Bot~80~Mechanical~12600,50400,12600,12600
64619~~~
+34362~Proximity Mine~80~Mechanical~12600
66351~every 35 sec~~
+34363~Flames (Initial)~80~Mechanical~12600
64561~every 6 sec~~
]],
["Vault of Archavon~Archavon the Stone Watcher"]=[[
=31125~Archavon the Stone Watcher~??~Giant~2300925,9970675,2300925,2300925
58678~every 15 sec~a random player~
58960~every 30 sec~a random player~
58663~every 45 sec~the tank~
58666~~the tank~
47008~after 5 min~~
]],
["Vault of Archavon~Emalon the Storm Watcher"]=[[
=33993~Emalon the Storm Watcher~??~Giant~2789000,11156000,2789000,2789000
64213~first after 5 sec, then every 25 sec~a random player~
64216~every 40 sec~~
64218~first after 47 sec, then every 40 sec~~
64219~follows from another spell~~
26662~after 6 min~~
]],
["Vault of Archavon~Koralon the Flame Watcher"]=[[
=35013~Koralon the Flame Watcher~??~Giant~4183500,13247750,4183500,4183500
66665,67328,66665,67328~first after 10 sec, then every 45 sec~~
66725,68161,66725,68161~first after 30 sec, then every 45 sec~~
66681~first after 20 sec, then every 30 sec~~
66895,68168,66895,68168~at the start~~
]],
["Vault of Archavon~Toravon the Ice Watcher"]=[[
=38433~Toravon the Ice Watcher~??~Giant~4601850,15060600,4601850,4601850
72090,72104,72090,72104~first after 7 sec, then every 20 sec~a random player~
72091,72095,72091,72095~first after 12 sec, then every 30 sec~~
72034,72096,72034,72096~first after 25 sec, then every 40 sec~~
71993~at the start~~
+38456~Frozen Orb~83~~153395
72081~all the time~~
]],
}
