-- Written by tools/reputation/make_addon_data.py. Do not edit by hand.
-- { faction, side, tabard, enemies, quests }. side: 1 Alliance, 2 Horde. tabard: 1 in level 80 dungeons, 2 a home city's
-- enemies: names~place~reputation~rank after which it stops~side~highest level, one per line
-- quests: id~name~level needed~side~reputation~1 once 2 daily 3 weekly 4 monthly 5 repeatable~zone, one per line
local _, shared = ...
shared.factions = {
{ "Alliance Vanguard", 1, 0,
[[
Cyanigosa~No fixed spawn (Heroic)~357.5~8~1~82
Drakos the Interrogator, Ley-Guardian Eregos, Mage-Lord Urom and 1 more~The Oculus (Heroic)~357.5~8~1~82
Erekem, Ichoron, Lavanthor and 3 more~Violet Hold (Heroic)~357.5~8~1~82
Amanitar~Ahn'kahet: The Old Kingdom~325~8~1~81
Amanitar, Elder Nadox, Herald Volazj and 2 more~Ahn'kahet: The Old Kingdom (Heroic)~325~8~1~82
Anub'arak, Hadronox, Krik'thir the Gatewatcher~Azjol-Nerub (Heroic)~325~8~1~82
King Dred, Novos the Summoner, The Prophet Tharon'ja and 1 more~Drak'Tharon Keep (Heroic)~325~8~1~82
Drakkari Colossus~Gundrak~325~8~1~78
Drakkari Colossus, Gal'darah, Moorabi and 1 more~Gundrak (Heroic)~325~8~1~82
General Bjarngrim, Ionar, Loken and 1 more~Halls of Lightning (Heroic)~325~8~1~82
Falric, Marwyn, The Lich King~Halls of Reflection~325~8~1~83
Falric, Marwyn~Halls of Reflection (Heroic)~325~8~1~82
Krystallus, Maiden of Grief, Sjonnir The Ironshaper~Halls of Stone (Heroic)~325~8~1~82
Horde Commander, Infinite Corruptor, Scourgelord Tyrannus~No fixed spawn~325~8~1~82
Chrono-Lord Epoch, Commander Kolurg, Drakkari Elemental and 5 more~No fixed spawn (Heroic)~325~8~1~82
Forgemaster Garfrost, Ick~Pit of Saron~325~8~1~82
Forgemaster Garfrost, Ick~Pit of Saron (Heroic)~325~8~1~82
Bronjahm, Devourer of Souls~The Forge of Souls~325~8~1~82
Bronjahm, Devourer of Souls~The Forge of Souls (Heroic)~325~8~1~82
Anomalus, Grand Magus Telestra, Keristrasza and 1 more~The Nexus (Heroic)~325~8~1~82
Dalronn the Controller, Ingvar the Plunderer, Prince Keleseth and 1 more~Utgarde Keep (Heroic)~325~8~1~81
Gortok Palehoof, King Ymiron, Skadi the Ruthless~Utgarde Pinnacle (Heroic)~325~8~1~82
General Bjarngrim, Ionar, Loken and 1 more~Halls of Lightning~65~8~1~81
Chrono-Lord Epoch, Mal'Ganis, Meathook and 2 more~No fixed spawn~65~8~1~82
Drakos the Interrogator, Ley-Guardian Eregos, Mage-Lord Urom and 1 more~The Oculus~65~8~1~81
Gortok Palehoof, King Ymiron, Skadi the Ruthless~Utgarde Pinnacle~65~8~1~82
Ahn'kahar Watcher, Bonegrinder, Forgotten One and 1 more~Ahn'kahet: The Old Kingdom (Heroic)~39~8~1~81
Anub'ar Prime Guard, Watcher Gashra, Watcher Narjil and 1 more~Azjol-Nerub (Heroic)~39~8~1~81
Wretched Belcher~Drak'Tharon Keep (Heroic)~39~8~1~81
Stormforged Construct, Stormforged Giant, Stormforged Mender~Halls of Lightning (Heroic)~39~8~1~81
Anub'ar Crusher, Portal Guardian, Portal Keeper~No fixed spawn (Heroic)~39~8~1~81
Bile Golem, Patchwork Construct~The Culling of Stratholme (Heroic)~39~8~1~81
Azure Warder, Crystalline Protector~The Nexus (Heroic)~39~8~1~81
Enslaved Proto-Drake~Utgarde Keep (Heroic)~39~8~1~81
Scourge Hulk~Utgarde Pinnacle (Heroic)~39~8~1~81
Azure Ring Captain, Greater Ley-Whelp~No fixed spawn~32.5~8~1~80
Greater Ley-Whelp~No fixed spawn (Heroic)~32.5~8~1~80
Azure Stalker~No fixed spawn~23.4~8~1~75
Azure Captain, Azure Raider, Azure Sorceror and 9 more~No fixed spawn (Heroic)~23.4~8~1~81
Azure Inquisitor, Azure Spellbinder, Centrifuge Construct and 2 more~The Oculus (Heroic)~23.4~8~1~81
Erekem Guard~Violet Hold (Heroic)~23.4~8~1~80
Ahn'kahar Slasher, Ahn'kahar Spell Flinger, Ahn'kahar Web Winder and 10 more~Ahn'kahet: The Old Kingdom (Heroic)~19.5~8~1~81
Anub'ar Shadowcaster, Anub'ar Skirmisher, Anub'ar Warrior and 1 more~Azjol-Nerub (Heroic)~19.5~8~1~81
Darkweb Recluse, Drakkari Commander, Drakkari Guardian and 12 more~Drak'Tharon Keep (Heroic)~19.5~8~1~81
Drakkari Earthshaker, Drakkari Fire Weaver, Drakkari God Hunter and 7 more~Gundrak (Heroic)~19.5~8~1~81
Blistering Steamrager, Hardened Steel Berserker, Hardened Steel Reaver and 10 more~Halls of Lightning (Heroic)~19.5~8~1~81
Ghostly Priest, Shadowy Mercenary, Spectral Footman and 2 more~Halls of Reflection~19.5~8~1~80
Ghostly Priest, Shadowy Mercenary, Spectral Footman and 1 more~Halls of Reflection (Heroic)~19.5~8~1~80
Dark Rune Controller, Dark Rune Elementalist, Dark Rune Giant and 7 more~Halls of Stone (Heroic)~19.5~8~1~81
Corrupted Soul Fragment, Ghoul Minion, Lumbering Abomination and 11 more~No fixed spawn~19.5~8~1~80
Ahn'kahar Guardian, Anub'ar Guardian, Anub'ar Venomancer and 31 more~No fixed spawn (Heroic)~19.5~8~1~82
Deathwhisper Necrolyte, Deathwhisper Shadowcaster, Deathwhisper Torturer and 12 more~Pit of Saron~19.5~8~1~82
Deathwhisper Necrolyte, Deathwhisper Shadowcaster, Deathwhisper Torturer and 10 more~Pit of Saron (Heroic)~19.5~8~1~80
Crypt Fiend, Devouring Ghoul, Enraging Ghoul~The Culling of Stratholme (Heroic)~19.5~8~1~80
Soul Horror, Soulguard Adept, Soulguard Bonecaster and 4 more~The Forge of Souls~19.5~8~1~80
Soul Horror, Soulguard Adept, Soulguard Bonecaster and 4 more~The Forge of Souls (Heroic)~19.5~8~1~80
Azure Enforcer, Azure Magus, Azure Scale-Binder and 8 more~The Nexus (Heroic)~19.5~8~1~81
Dragonflayer Bonecrusher, Dragonflayer Forge Master, Dragonflayer Heartsplitter and 9 more~Utgarde Keep (Heroic)~19.5~8~1~81
Bloodthirsty Tundra Wolf, Dragonflayer Deathseeker, Dragonflayer Fanatic and 10 more~Utgarde Pinnacle (Heroic)~19.5~8~1~82
Stormforged Construct, Stormforged Giant, Stormforged Mender~Halls of Lightning~13~8~1~80
Bile Golem, Patchwork Construct~The Culling of Stratholme~13~8~1~81
Scourge Hulk~Utgarde Pinnacle~13~8~1~80
Blistering Steamrager, Hardened Steel Berserker, Hardened Steel Reaver and 10 more~Halls of Lightning~6.5~8~1~80
Dark Necromancer, Infinite Adversary, Infinite Agent and 16 more~No fixed spawn~6.5~8~1~81
Snowflake~No fixed spawn (Heroic)~6.5~8~1~81
Crypt Fiend, Devouring Ghoul, Enraging Ghoul~The Culling of Stratholme~6.5~8~1~80
Azure Inquisitor, Azure Spellbinder, Centrifuge Construct and 2 more~The Oculus~6.5~8~1~80
Bloodthirsty Tundra Wolf, Dragonflayer Deathseeker, Dragonflayer Fanatic and 10 more~Utgarde Pinnacle~6.5~8~1~80
Ahn'kahar Swarmer, Plundering Geist~Ahn'kahet: The Old Kingdom (Heroic)~2.6~8~1~80
Skittering Swarmer~Azjol-Nerub~2.6~8~1~72
Anub'ar Brood Keeper~Azjol-Nerub (Heroic)~2.6~8~1~81
Drakkari Bat~Drak'Tharon Keep (Heroic)~2.6~8~1~80
Drakkari Frenzy, Drakkari Inciter~Gundrak (Heroic)~2.6~8~1~81
Cyclone, Slag~Halls of Lightning (Heroic)~2.6~8~1~81
Crystalline Shardling~Halls of Stone (Heroic)~2.6~8~1~80
Anub'ar Crypt Fiend, Crystalline Tangler~No fixed spawn~2.6~8~1~80
Ahn'kahar Swarmer , Animated Bones, Anub'ar Assassin and 30 more~No fixed spawn (Heroic)~2.6~8~1~82
Acolyte, Risen Zombie~The Culling of Stratholme (Heroic)~2.6~8~1~80
Crazed Mana-Wraith, Crystalline Frayer~The Nexus (Heroic)~2.6~8~1~80
Frenzied Geist, Savage Worg, Tunneling Ghoul~Utgarde Keep (Heroic)~2.6~8~1~81
Dragonflayer Spectator, Mindless Servant~Utgarde Pinnacle (Heroic)~2.6~8~1~81
Cyclone, Slag~Halls of Lightning~1.3~8~1~80
Molten Golem, Ymirjar Harpooner, Ymirjar Warrior and 1 more~No fixed spawn~1.3~8~1~80
Acolyte, Risen Zombie~The Culling of Stratholme~1.3~8~1~80
Azure Ley-Whelp, Azure Ring Guardian~The Oculus~1.3~8~1~80
Azure Ley-Whelp, Azure Ring Guardian~The Oculus (Heroic)~1.3~8~1~81
]], [[
13036~Honor Above All Else~77~~10~1~Icecrown
]] },
{ "Argent Crusade", 0, 1,
[[

]], [[
13083~Light Within the Darkness~77~~650~1~Icecrown
13125~The Air Stands Still~77~~650~1~Icecrown
13157~The Crusaders' Pinnacle~77~~650~1~Icecrown
13086~The Last Line Of Defense~77~~650~1~Icecrown
12919~The Storm King's Vengeance~74~~650~1~Zul'Drak
12301~The Truth Shall Set Us Free~71~1~650~1~Dragonblight
13364~Tirion's Gambit~77~2~650~1~Icecrown
13403~Tirion's Gambit~77~1~650~1~Icecrown
13702~A Champion Rises~77~1~455~1~Argent Tournament
13732~A Champion Rises~77~1~455~1~Argent Tournament
13733~A Champion Rises~77~1~455~1~Argent Tournament
13734~A Champion Rises~77~1~455~1~Argent Tournament
13735~A Champion Rises~77~1~455~1~Argent Tournament
13736~A Champion Rises~77~2~455~1~Argent Tournament
13737~A Champion Rises~77~2~455~1~Argent Tournament
13738~A Champion Rises~77~2~455~1~Argent Tournament
13739~A Champion Rises~77~2~455~1~Argent Tournament
13740~A Champion Rises~77~2~455~1~Argent Tournament
13045~Into The Wild Green Yonder~77~~455~1~Icecrown
12904~Light Won't Grant Me Vengeance~74~~455~1~Zul'Drak
12554~Malas the Corrupter~74~~455~1~Zul'Drak
13664~The Black Knight's Fall~77~~455~1~Argent Tournament
12857~Wanted: Ragemane's Flipper~74~~455~1~Zul'Drak
13072~A Hero Remains~77~~325~1~Icecrown
12555~A Tangled Skein~74~~325~1~Zul'Drak
12504~Argent Crusade, We Are Leaving!~74~~325~1~Zul'Drak
24442~Battle Plans Of The Kvaldir~77~~325~1~Area 4769
13211~By Fire Be Purged~77~~325~1~Icecrown
12610~Clipping Their Wings~74~~325~1~Zul'Drak
12606~Cocooned!~74~~325~1~Zul'Drak
12583~Crashed Sprayer~74~~325~1~Zul'Drak
13040~Curing The Incurable~77~~325~1~Icecrown
12552~Death to the Necromagi~74~~325~1~Zul'Drak
12503~Defend the Stand~74~~325~1~Zul'Drak
13039~Defending The Vanguard~77~~325~1~Icecrown
12527~Gluttonous Lurkers~74~~325~1~Zul'Drak
12914~Gymer's Salvation~74~~325~1~Zul'Drak
13221~I'm Not Dead Yet!~77~1~325~1~Icecrown
13138~I'm Smelting... Smelting!~77~~325~1~Icecrown
13139~Into The Frozen Heart Of Northrend~77~~325~1~Icecrown
13135~It Could Kill Us All~77~~325~1~Icecrown
13136~Jagged Shards~77~~325~1~Icecrown
12512~Leave No One Behind~74~~325~1~Zul'Drak
13482~Let's Get Out of Here~77~1~325~1~Icecrown
12901~Making Something Out Of Nothing~74~~325~1~Zul'Drak
12508~Mopping Up~74~~325~1~Zul'Drak
12883~Orders From Drakuru~74~~325~1~Zul'Drak
12596~Pa'Troll~74~~325~1~Zul'Drak
12740~Parachutes for the Argent Crusade~74~~325~1~Zul'Drak
12584~Pure Evil~74~~325~1~Zul'Drak
13008~Scourge Tactics~77~~325~1~Icecrown
12553~Skimmer Spinnerets~74~~325~1~Zul'Drak
12609~Stocking the Shelves~74~~325~1~Zul'Drak
12903~That's What Friends Are For...~74~~325~1~Zul'Drak
13141~The Battle For Crusaders' Pinnacle~77~~325~1~Icecrown
13634~The Black Knight of Silverpine?~77~2~325~1~Argent Tournament
13633~The Black Knight of Westfall?~77~1~325~1~Argent Tournament
14016~The Black Knight's Curse~77~~325~1~Argent Tournament
14017~The Black Knight's Fate~77~~325~1~Argent Tournament
13663~The Black Knight's Orders~77~~325~1~Argent Tournament
13082~The Boon of A'dal~77~~325~1~Icecrown
13079~The Boon of Alexstrasza~77~~325~1~Icecrown
13075~The Boon of Remulos~77~~325~1~Icecrown
12545~The Cleansing Of Jintha'kalar~74~~325~1~Dragonblight
12562~The Drakkari Do Not Need Water Elementals!~74~~325~1~Zul'Drak
12291~The Forgotten Tale~71~1~325~1~Dragonblight
12290~The Murkweed Elixir~71~1~325~1~Dragonblight
13118~The Purging Of Scourgeholme~77~~325~1~Icecrown
13110~The Restless Dead~77~~325~1~Icecrown
13140~The Runesmiths of Malykriss~77~~325~1~Icecrown
13122~The Scourgestone~77~~325~1~Icecrown
13641~The Seer's Crystal~77~~325~1~Argent Tournament
13130~The Stone That Started A Revolution~77~~325~1~Icecrown
13643~The Stories Dead Men Tell~77~~325~1~Argent Tournament
12859~This Just In: Fire Still Hot!~74~~325~1~Zul'Drak
12902~In Search Of Answers~74~~195~1~Zul'Drak
13073~The Keeper's Favor~77~~195~1~Icecrown
13077~The Touch of an Aspect~77~~195~1~Icecrown
13081~The Will of the Naaru~77~~195~1~Icecrown
12599~Creature Comforts~74~~97.5~1~Zul'Drak
11289~Guided by Honor~68~1~97.5~1~Howling Fjord
12916~Our Only Hope~74~~97.5~1~Zul'Drak
12597~Something for the Pain~74~~97.5~1~Zul'Drak
12598~Throwing Down~74~~97.5~1~Zul'Drak
12894~Crusader Forward Camp~74~~32.5~1~Zul'Drak
13226~Judgment Day Comes!~77~1~32.5~1~Icecrown
13227~Judgment Day Comes!~77~2~32.5~1~Icecrown
12542~The Call Of The Crusade~74~~32.5~1~Dragonblight
13070~A Cold Front Approaches~77~~13~1~Icecrown
13068~A Tale of Valor~77~~13~1~Icecrown
13794~Eadric the Pure~77~~13~1~Argent Tournament
13080~Hope Yet Remains~77~~13~1~Icecrown
12505~New Orders for Sergeant Stackhammer~74~~13~1~Zul'Drak
13104~Once More Unto The Breach, Hero~77~~13~1~Icecrown
13105~Once More Unto The Breach, Hero~77~~13~1~Icecrown
13076~Time Yet Remains~77~~13~1~Icecrown
12604~Congratulations!~74~~650~2~Zul'Drak
12501~Troll Patrol~74~~455~2~Zul'Drak
12563~Troll Patrol~74~~455~2~Zul'Drak
12587~Troll Patrol~74~~455~2~Zul'Drak
13790~Among the Champions~77~1~325~2~Argent Tournament
13811~Among the Champions~77~2~325~2~Argent Tournament
13861~Battle Before The Citadel~77~1~325~2~Argent Tournament
13862~Battle Before The Citadel~77~2~325~2~Argent Tournament
13300~Slaves to Saronite~77~1~325~2~Icecrown
13302~Slaves to Saronite~77~2~325~2~Icecrown
13789~Taking Battle To The Enemy~77~1~325~2~Argent Tournament
13810~Taking Battle To The Enemy~77~2~325~2~Argent Tournament
13682~Threat From Above~77~1~325~2~Argent Tournament
13809~Threat From Above~77~2~325~2~Argent Tournament
13846~Contributin' To The Cause~77~~130~2~Argent Tournament
12601~The Alchemist's Apprentice~74~~97.5~2~Zul'Drak
12602~The Alchemist's Apprentice~74~~97.5~2~Zul'Drak
]] },
{ "Argent Dawn", 0, 0,
[[
Ras Frostwhisper~Scholomance~100~8~~62
Baron Rivendare~Stratholme~100~8~~62
Death Knight Darkreaver, Fras Siabi, Jarien and 4 more~No fixed spawn~50~8~~62
Darkmaster Gandling, Doctor Theolen Krastinov, Instructor Malicia and 8 more~Scholomance~50~8~~61
Baroness Anastari, Hearthsinger Forresten, Magistrate Barthilas and 6 more~Stratholme~50~8~~61
Araj the Summoner~Western Plaguelands, Chillwind Camp~50~7~~61
Gish the Unmoving, Hed'mush the Rotting~Eastern Plaguelands, Pestilent Scar~30~6~~57
Lord Darkscythe~Eastern Plaguelands, Stratholme~30~6~~57
Nerubian Overseer~Eastern Plaguelands, West~30~8~~60
Cauldron Lord Bilemaw, Cauldron Lord Malvinious, Cauldron Lord Razarch and 1 more~No fixed spawn~30~6~~58
Foulmane~Western Plaguelands, Central~30~6~~52
Crypt Slayer, Stitched Golem~Eastern Kingdoms~10~7~~60
Dark Adept, Shadowmage~Eastern Kingdoms~10~6~~60
Death Singer, Diseased Flayer, Dread Weaver and 2 more~Eastern Kingdoms~10~5~~60
Cannibal Ghoul, Crypt Horror, Crypt Stalker and 8 more~Eastern Plaguelands~10~5~~58
Death Cultist, Necromancer~Eastern Plaguelands~10~6~~55
Stitched Horror, Ziggurat Protector~Eastern Plaguelands~10~7~~58
Ghost of the Past~Eastern Plaguelands, Darrowshire~10~5~~55
Scourge Guard, Scourge Siege Engineer~Eastern Plaguelands, Northdale~10~5~~60
Dark Caster, Summoned Zombie, Unseen Servant~Eastern Plaguelands, Pestilent Scar~10~5~~57
Dark Summoner, Gibbering Ghoul, Vile Tutor~Eastern Plaguelands, Pestilent Scar~10~6~~57
Slaughterhouse Protector~Eastern Plaguelands, Stratholme~10~7~~58
Deathspeaker Selendre~Eastern Plaguelands: Acherus~10~6~~56
Gangled Golem~Eastern Plaguelands: Acherus~10~5~~59
Black Guard Sentry, Black Guard Swordsmith, Broken Cadaver and 7 more~No fixed spawn~10~7~~62
Darrowshire Betrayer, Decrepit Guardian, Farmer Dalson and 4 more~No fixed spawn~10~5~~60
Blood Steward of Kirtonos, Diseased Ghoul, Necrofiend and 19 more~Scholomance~10~7~~61
Bile Spewer, Crypt Beast, Crypt Crawler and 20 more~Stratholme~10~7~~61
Searing Ghoul, Skeletal Acolyte, Skeletal Executioner and 4 more~Western Plaguelands~10~5~~56
Jabbering Ghoul~Western Plaguelands, Bulwark~10~5~~54
Blighted Zombie, Fetid Zombie, Freezing Ghoul and 6 more~Western Plaguelands, Central~10~5~~58
Wailing Death~Western Plaguelands, Central~10~7~~57
Flesh Golem~Western Plaguelands, Chillwind Camp~10~6~~57
Skeletal Warlord, Spectral Attendant~Western Plaguelands, Chillwind Camp~10~7~~60
Mindless Skeleton, Spectral Projection~No fixed spawn~1~7~~62
]], [[
5263~Above and Beyond~55~~1000~1~Stratholme
8945~Dead Man's Plea~58~~1000~1~Stratholme
8859~Secrets of the Colossus - Zora~51~~1000~1~Silithus
9120~The Fall of Kel'Thuzad~60~~1000~1~Naxxramas
9257~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9269~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9270~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9271~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9251~Atiesh, the Befouled Greatstaff~60~~500~1~Legendary
9131~Binding the Dreadnaught~55~~500~1~Eastern Plaguelands
1200~Blackfathom Villainy~18~1~500~1~Blackfathom Deeps
6561~Blackfathom Villainy~18~2~500~1~Blackfathom Deeps
9126~Bonescythe Digs~55~~500~1~Eastern Plaguelands
9124~Cryptstalker Armor Doesn't Make Itself...~55~~500~1~Eastern Plaguelands
4771~Dawn's Gambit~57~~500~1~Scholomance
9033~Echoes of War~60~~500~1~Naxxramas
8418~Forging the Mightstone~50~1~500~1~Paladin
9250~Frame of Atiesh~60~~500~1~Legendary
5942~Hidden Treasures~50~~500~1~Eastern Plaguelands
5243~Houses of the Holy~55~~500~1~Stratholme
1198~In Search of Thaelrid~18~1~500~1~Blackfathom Deeps
5237~Mission Accomplished!~50~1~500~1~Western Plaguelands
5238~Mission Accomplished!~50~2~500~1~Western Plaguelands
5529~Plagued Hatchlings~55~~500~1~Scholomance
9230~Ramaladni's Icy Grasp~60~~500~1~Naxxramas
9045~Redemption Headpiece~60~~500~1~Naxxramas
9136~Savage Flora~55~~500~1~Eastern Plaguelands
5229~Target: Felstone Field~50~2~500~1~Western Plaguelands
5213~The Active Agent~55~~500~1~Stratholme
5251~The Archivist~55~~500~1~Stratholme
5265~The Argent Hold~55~~500~1~Eastern Plaguelands
9121~The Dread Citadel - Naxxramas~60~~500~1~Eastern Plaguelands
9122~The Dread Citadel - Naxxramas~60~~500~1~Eastern Plaguelands
9123~The Dread Citadel - Naxxramas~60~~500~1~Eastern Plaguelands
9128~The Elemental Equation~55~~500~1~Eastern Plaguelands
9229~The Fate of Ramaladni~60~~500~1~Naxxramas
5212~The Flesh Does Not Lie~55~~500~1~Stratholme
9232~The Only Song I Know...~60~~500~1~Naxxramas
5262~The Truth Comes Crashing Down~55~~500~1~Stratholme
9141~They Call Me "The Rooster"~55~~500~1~Eastern Plaguelands
1199~Twilight Falls~20~1~500~1~Blackfathom Deeps
105~Alas, Andorhal~50~2~350~1~Western Plaguelands
211~Alas, Andorhal~50~1~350~1~Western Plaguelands
6027~Book of the Ancients~30~~350~1~Desolace
5517~Chromatic Mantle of the Dawn~55~~350~1~Eastern Plaguelands
5521~Chromatic Mantle of the Dawn~55~~350~1~Western Plaguelands
5524~Chromatic Mantle of the Dawn~55~~350~1~Western Plaguelands
5464~Menethil's Gift~57~~350~1~Eastern Plaguelands
10591~DESTROY THIS QUEST!~0~~250~1~Paladin
8414~Dispelling Evil~50~1~250~1~Paladin
5264~Lord Maxwell Tyrosus~55~~250~1~Eastern Plaguelands
5504~Mantles of the Dawn~55~~250~1~Western Plaguelands
5507~Mantles of the Dawn~55~~250~1~Western Plaguelands
5513~Mantles of the Dawn~55~~250~1~Eastern Plaguelands
5206~Marauders of Darrowshire~50~~250~1~Eastern Plaguelands
5741~Sceptre of Light~30~~250~1~Desolace
5219~Target: Dalson's Tears~50~1~250~1~Western Plaguelands
5231~Target: Dalson's Tears~50~2~250~1~Western Plaguelands
5216~Target: Felstone Field~50~1~250~1~Western Plaguelands
5225~Target: Gahrron's Withering~50~1~250~1~Western Plaguelands
5235~Target: Gahrron's Withering~50~2~250~1~Western Plaguelands
5222~Target: Writhing Haunt~50~1~250~1~Western Plaguelands
5233~Target: Writhing Haunt~50~2~250~1~Western Plaguelands
5181~Villains of Darrowshire~50~~250~1~Eastern Plaguelands
5522~Leonid Barthalomew~57~~150~1~Burning Steppes
9065~The Pattymac Special~1~~150~1~Programmer Isle (unused)
6021~Zaeldarr the Outcast~50~~150~1~Eastern Plaguelands
5210~Brother Carlin~50~~75~1~Eastern Plaguelands
6030~Duke Nicholas Zverenhoff~50~~75~1~Winterspring
8416~Inert Scourgestones~50~1~75~1~Paladin
5217~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5220~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5223~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5226~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5230~Return to the Bulwark~50~2~75~1~Western Plaguelands
5232~Return to the Bulwark~50~2~75~1~Western Plaguelands
5234~Return to the Bulwark~50~2~75~1~Western Plaguelands
5236~Return to the Bulwark~50~2~75~1~Western Plaguelands
9085~Shadows of Doom~50~~75~1~Scourge Invasion
6028~The Everlook Report~50~1~75~1~Winterspring
6029~The Everlook Report~50~2~75~1~Winterspring
9153~Under the Shadow~50~~75~1~Scourge Invasion
5531~Betina Bigglezink~57~~25~1~Scholomance
9154~Light's Hope Chapel~50~~25~1~Scourge Invasion
5401~Argent Dawn Commission~50~1~10~1~Western Plaguelands
5405~Argent Dawn Commission~50~2~10~1~Western Plaguelands
5503~Argent Dawn Commission~50~~10~1~Eastern Plaguelands
9247~The Keeper's Call~1~~10~1~Scourge Invasion
9165~Writ of Safe Passage~55~~10~1~Eastern Plaguelands
9228~Epic Armaments of Battle - Exalted Amongst the Dawn~55~~250~5~Eastern Plaguelands
9222~Epic Armaments of Battle - Friend of the Dawn~55~~250~5~Eastern Plaguelands
9224~Epic Armaments of Battle - Honored Amongst the Dawn~55~~250~5~Eastern Plaguelands
9225~Epic Armaments of Battle - Revered Amongst the Dawn~55~~250~5~Eastern Plaguelands
9227~Superior Armaments of Battle - Exalted Amongst the Dawn~55~~250~5~Eastern Plaguelands
9221~Superior Armaments of Battle - Friend of the Dawn~55~~250~5~Eastern Plaguelands
9223~Superior Armaments of Battle - Honored Amongst the Dawn~55~~250~5~Eastern Plaguelands
9226~Superior Armaments of Battle - Revered Amongst the Dawn~55~~250~5~Eastern Plaguelands
9211~The Ice Guard~60~~250~5~Eastern Plaguelands
9213~The Shadow Guard~60~~250~5~Eastern Plaguelands
9188~Craftsman's Writ - Brightcloth Pants~55~~75~5~Eastern Plaguelands
9178~Craftsman's Writ - Dense Weightstone~55~~75~5~Eastern Plaguelands
9197~Craftsman's Writ - Gnomish Battle Chicken~55~~75~5~Eastern Plaguelands
9195~Craftsman's Writ - Goblin Sapper Charge~55~~75~5~Eastern Plaguelands
9201~Craftsman's Writ - Greater Arcane Protection Potion~55~~75~5~Eastern Plaguelands
9182~Craftsman's Writ - Huge Thorium Battleaxe~55~~75~5~Eastern Plaguelands
9179~Craftsman's Writ - Imperial Plate Chest~55~~75~5~Eastern Plaguelands
9206~Craftsman's Writ - Lightning Eel~55~~75~5~Eastern Plaguelands
9202~Craftsman's Writ - Major Healing Potion~55~~75~5~Eastern Plaguelands
9200~Craftsman's Writ - Major Mana Potion~55~~75~5~Eastern Plaguelands
9205~Craftsman's Writ - Plated Armorfish~55~~75~5~Eastern Plaguelands
9203~Craftsman's Writ - Potion of Petrification~55~~75~5~Eastern Plaguelands
9183~Craftsman's Writ - Radiant Circlet~55~~75~5~Eastern Plaguelands
9185~Craftsman's Writ - Rugged Armor Kit~55~~75~5~Eastern Plaguelands
9191~Craftsman's Writ - Runecloth Bag~55~~75~5~Eastern Plaguelands
9190~Craftsman's Writ - Runecloth Boots~55~~75~5~Eastern Plaguelands
9194~Craftsman's Writ - Runecloth Robe~55~~75~5~Eastern Plaguelands
9187~Craftsman's Writ - Runic Leather Pants~55~~75~5~Eastern Plaguelands
9204~Craftsman's Writ - Stonescale Eel~55~~75~5~Eastern Plaguelands
9196~Craftsman's Writ - Thorium Grenade~55~~75~5~Eastern Plaguelands
9198~Craftsman's Writ - Thorium Tube~55~~75~5~Eastern Plaguelands
9181~Craftsman's Writ - Volcanic Hammer~55~~75~5~Eastern Plaguelands
9186~Craftsman's Writ - Wicked Leather Belt~55~~75~5~Eastern Plaguelands
9184~Craftsman's Writ - Wicked Leather Headband~55~~75~5~Eastern Plaguelands
5582~Healthy Dragon Scale~55~~75~5~Scholomance
5406~Corruptor's Scourgestones~50~2~50~5~Western Plaguelands
5403~Invader's Scourgestones~50~2~50~5~Western Plaguelands
5402~Minion's Scourgestones~50~2~50~5~Western Plaguelands
5404~Corruptor's Scourgestones~50~1~25~5~Western Plaguelands
5508~Corruptor's Scourgestones~50~~25~5~Eastern Plaguelands
5221~Dalson's Tears Cauldron~50~~25~5~Western Plaguelands
5218~Felstone Field Cauldron~50~~25~5~Western Plaguelands
5227~Gahrron's Withering Cauldron~50~~25~5~Western Plaguelands
5407~Invader's Scourgestones~50~1~25~5~Western Plaguelands
5509~Invader's Scourgestones~50~~25~5~Eastern Plaguelands
5408~Minion's Scourgestones~50~1~25~5~Western Plaguelands
5510~Minion's Scourgestones~50~~25~5~Eastern Plaguelands
5224~Writhing Haunt Cauldron~50~~25~5~Western Plaguelands
9127~Bone Fragments~55~~10~5~Eastern Plaguelands
9129~Core of Elements~55~~10~5~Eastern Plaguelands
9142~Craftsman's Writ~55~~10~5~Eastern Plaguelands
9125~Crypt Fiend Parts~55~~10~5~Eastern Plaguelands
9132~Dark Iron Scraps~55~~10~5~Eastern Plaguelands
9137~Savage Fronds~55~~10~5~Eastern Plaguelands
]] },
{ "Ashtongue Deathsworn", 0, 0,
[[
Gurtogg Bloodboil, High Warlord Naj'entus, Mother Shahraz and 3 more~Black Temple~250~8~~73
Essence of Anger~No fixed spawn~250~8~~73
Aqueous Lord, Aqueous Surger, Ashtongue Battlelord and 48 more~Black Temple~15~8~~72
Ashtongue Defender, Ashtongue Spiritbinder, Flame of Azzinoth~No fixed spawn~15~8~~73
Aqueous Spawn, Bonechewer Worker, Charming Courtesan and 5 more~Black Temple~3~8~~72
Image of Dementia~No fixed spawn~3~8~~72
]], [[
10708~Akama's Promise~68~~1000~1~Shadowmoon Valley
11052~Akama's Promise~68~~1000~1~Shadowmoon Valley
10947~An Artifact From the Past~70~~500~1~Hyjal Summit
10957~Redemption of the Ashtongue~70~~500~1~Black Temple
10946~Ruse of the Ashtongue~70~~500~1~Tempest Keep
10959~The Fall of the Betrayer~70~~500~1~Black Temple
10958~Seek Out the Ashtongue~70~~350~1~Black Temple
10944~The Secret Compromised~70~~350~1~Shadowmoon Valley
10622~Proof of Allegiance~68~~250~1~Shadowmoon Valley
10705~Seer Udalo~68~~250~1~Tempest Keep
10707~The Ata'mal Terrace~68~~250~1~Shadowmoon Valley
10706~A Mysterious Portent~68~~150~1~Shadowmoon Valley
10949~Entry Into the Black Temple~70~~150~1~Shadowmoon Valley
10948~The Hostage Soul~70~~75~1~Shattrath City
10628~Akama~68~~25~1~Shadowmoon Valley
]] },
{ "Bloodsail Buccaneers", 0, 0,
[[
Blackwater Deckhand, Deckhand Moishe~Arathi Highlands, Stromgarde~25~6~~39
Booty Bay Bruiser~Eastern Kingdoms~25~6~~67
Booty Bay Elite~No fixed spawn~25~6~~71
Baron Revilgaz, Grimestack, Grizzlowe and 2 more~Stranglethorn Vale, Booty Bay~25~6~~60
Captain Steelgut, Doctor Draxlegauge, First Mate Nilzlix and 2 more~Arathi Highlands, Stromgarde~5~6~~40
Jazzrik~Badlands, South~5~7~~38
Rigglefuzz~Badlands, South~5~6~~37
High Admiral "Shelly" Jorrik~Dun Morogh, Anvilmar~5~8~~50
Sprok~Dun Morogh, Iceflow Lake~5~6~~28
"Sea Wolf" MacKinley, "Shaky" Phillipe, Blixrez Goodstitch and 42 more~Stranglethorn Vale, Booty Bay~5~6~~60
]], [[
4621~Avast Ye, Admiral!~55~~500~1~Stranglethorn Vale
1036~Avast Ye, Scallywag~55~~25~1~Stranglethorn Vale
9272~Dressing the Part~49~~10~1~Stranglethorn Vale
]] },
{ "Booty Bay", 0, 0,
[[
"Pretty Boy" Duncan, Brutus, Captain Keelhaul and 4 more~Stranglethorn Vale, Booty Bay~25~6~~43
Bloodsail Swashbuckler, Bloodsail Warlock~Eastern Kingdoms~5~4~~41
Bloodsail Elder Magus, Bloodsail Sea Dog~Stranglethorn Vale~5~4~~42
Venture Co. Geologist, Venture Co. Mechanic~Stranglethorn Vale~5~6~~36
Bloodsail Deckhand, Bloodsail Mage, Bloodsail Raider and 1 more~Stranglethorn Vale, Booty Bay~5~4~~42
Venture Co. Foreman, Venture Co. Shredder, Venture Co. Strip Miner and 2 more~Stranglethorn Vale, Central~5~6~~42
Verifonix~Stranglethorn Vale, Gurubashi Arena~5~6~~42
Foreman Cozzle, Venture Co. Lumberjack, Venture Co. Workboss~Stranglethorn Vale, Northern Stranglethorn~5~6~~38
Venture Co. Miner~Stranglethorn Vale, Savage Coast~5~6~~35
]], [[
8857~Secrets of the Colossus - Ashi~51~~1000~1~Silithus
3721~An OOX of Your Own~40~~500~1~Booty Bay
618~Facing Negolash~35~1~500~1~Stranglethorn Vale
8554~Facing Negolash~35~~500~1~Stranglethorn Vale
4981~Operative Bijou~55~~500~1~Blackrock Spire
348~Stranglethorn Fever~40~~500~1~Stranglethorn Vale
623~Akiris by the Bundle~38~1~350~1~Stranglethorn Vale
613~Cracking Maury's Foot~30~~350~1~Stranglethorn Vale
667~Death From Below~35~~350~1~Arathi Highlands
576~Keep An Eye Out~37~~350~1~Stranglethorn Vale
3601~Kim'jael Indeed!~47~~350~1~Azshara
5534~Kim'jael's "Missing" Equipment~47~~350~1~Azshara
836~Rescue OOX-09/HL!~43~~350~1~The Hinterlands
648~Rescue OOX-17/TN!~43~~350~1~Tanaris
2767~Rescue OOX-22/FE!~40~~350~1~Feralas
666~Sunken Treasure~35~~350~1~Arathi Highlands
608~The Bloodsail Buccaneers~37~~350~1~Stranglethorn Vale
611~The Curse of the Tides~32~1~350~1~Stranglethorn Vale
610~"Pretty Boy" Duncan~32~1~250~1~Stranglethorn Vale
617~Akiris by the Bundle~38~~250~1~Stranglethorn Vale
189~Bloodscalp Ears~30~~250~1~Stranglethorn Vale
662~Deep Sea Salvage~35~~250~1~Arathi Highlands
664~Drowned Sorrows~35~~250~1~Arathi Highlands
628~Excelsior~31~~250~1~Stranglethorn Vale
485~Find OOX-09/HL!~43~~250~1~The Hinterlands
351~Find OOX-17/TN!~43~~250~1~Tanaris
2766~Find OOX-22/FE!~40~~250~1~Feralas
1182~Goblin Sponsorship~29~~250~1~Thousand Needles
213~Hostile Takeover~31~~250~1~Stranglethorn Vale
705~Pearl Diving~30~~250~1~Badlands
2418~Power Stones~30~~250~1~Uldaman
605~Singing Blue Shards~30~~250~1~Stranglethorn Vale
209~Skullsplitter Tusks~37~~250~1~Stranglethorn Vale
577~Some Assembly Required~31~~250~1~Stranglethorn Vale
665~Sunken Treasure~35~~250~1~Arathi Highlands
669~Sunken Treasure~35~~250~1~Arathi Highlands
670~Sunken Treasure~35~~250~1~Arathi Highlands
575~Supply and Demand~26~~250~1~Stranglethorn Vale
604~The Bloodsail Buccaneers~37~~250~1~Stranglethorn Vale
614~The Captain's Chest~35~1~250~1~Stranglethorn Vale
8551~The Captain's Chest~35~2~250~1~Stranglethorn Vale
578~The Stone of the Tides~32~1~250~1~Stranglethorn Vale
587~Up to Snuff~37~~250~1~Stranglethorn Vale
600~Venture Company Mining~30~~250~1~Stranglethorn Vale
609~Voodoo Dues~30~~250~1~Stranglethorn Vale
601~Water Elementals~32~1~250~1~Stranglethorn Vale
580~Whiskey Slim's Lost Grog~40~~250~1~Stranglethorn Vale
621~Zanzil's Secret~35~~250~1~Stranglethorn Vale
703~Barbecued Buzzard Wings~33~~150~1~Badlands
627~Favor for Krazek~32~1~150~1~Stranglethorn Vale
607~Return to MacKinley~30~~150~1~Stranglethorn Vale
595~The Bloodsail Buccaneers~37~~150~1~Stranglethorn Vale
597~The Bloodsail Buccaneers~37~~150~1~Stranglethorn Vale
603~Ansirem's Key~32~1~75~1~Stranglethorn Vale
201~Investigate the Camp~28~~75~1~Stranglethorn Vale
210~Krazek's Cookery~32~1~75~1~Stranglethorn Vale
668~Sunken Treasure~35~~75~1~Arathi Highlands
1180~Goblin Sponsorship~29~~25~1~Thousand Needles
663~Land Ho!~35~~25~1~Arathi Highlands
1040~Passage to Booty Bay~25~1~25~1~Ashenvale
606~Scaring Shaky~30~~25~1~Stranglethorn Vale
599~The Bloodsail Buccaneers~37~~25~1~Stranglethorn Vale
9259~Traitor to the Bloodsail~30~~500~5~Stranglethorn Vale
8552~The Monogrammed Sash~35~~75~5~Stranglethorn Vale
]] },
{ "Brood of Nozdormu", 0, 0,
[[
C'Thun~Temple of Ahn'Qiraj~2500~8~~63
Emperor Vek'lor, Emperor Vek'nilash~Temple of Ahn'Qiraj~210~4~~63
Qiraji Mindslayer~No fixed spawn~100~4~~61
Ossirian the Unscarred~Ruins of Ahn'Qiraj~100~8~~63
Anubisath Defender, Anubisath Sentinel, Anubisath Warder and 11 more~Temple of Ahn'Qiraj~100~4~~63
Vekniss Guardian~Temple of Ahn'Qiraj~100~1~~61
Ayamiss the Hunter, Buru the Gorger, General Rajaxx and 2 more~Ruins of Ahn'Qiraj~50~8~~63
]], [[
8802~The Savior of Kalimdor~60~~1000~1~Ahn'Qiraj
8303~Anachronos~60~~500~1~Silithus
9257~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9269~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9270~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9271~Atiesh, Greatstaff of the Guardian~60~~500~1~Legendary
9251~Atiesh, the Befouled Greatstaff~60~~500~1~Legendary
8627~Avenger's Breastplate~60~~500~1~Ahn'Qiraj
8628~Avenger's Crown~60~~500~1~Ahn'Qiraj
8655~Avenger's Greaves~60~~500~1~Ahn'Qiraj
8629~Avenger's Legguards~60~~500~1~Ahn'Qiraj
8630~Avenger's Pauldrons~60~~500~1~Ahn'Qiraj
8743~Bang a Gong!~60~~500~1~Silithus
8801~C'Thun's Legacy~60~~500~1~Ahn'Qiraj
8562~Conqueror's Breastplate~60~~500~1~Ahn'Qiraj
8561~Conqueror's Crown~60~~500~1~Ahn'Qiraj
8559~Conqueror's Greaves~60~~500~1~Ahn'Qiraj
8560~Conqueror's Legguards~60~~500~1~Ahn'Qiraj
8544~Conqueror's Spaulders~60~~500~1~Ahn'Qiraj
8637~Deathdealer's Boots~60~~500~1~Ahn'Qiraj
8639~Deathdealer's Helm~60~~500~1~Ahn'Qiraj
8640~Deathdealer's Leggings~60~~500~1~Ahn'Qiraj
8641~Deathdealer's Spaulders~60~~500~1~Ahn'Qiraj
8638~Deathdealer's Vest~60~~500~1~Ahn'Qiraj
8662~Doomcaller's Circlet~60~~500~1~Ahn'Qiraj
8660~Doomcaller's Footwraps~60~~500~1~Ahn'Qiraj
8664~Doomcaller's Mantle~60~~500~1~Ahn'Qiraj
8661~Doomcaller's Robes~60~~500~1~Ahn'Qiraj
8663~Doomcaller's Trousers~60~~500~1~Ahn'Qiraj
8634~Enigma Boots~60~~500~1~Ahn'Qiraj
8632~Enigma Circlet~60~~500~1~Ahn'Qiraj
8631~Enigma Leggings~60~~500~1~Ahn'Qiraj
8633~Enigma Robes~60~~500~1~Ahn'Qiraj
8625~Enigma Shoulderpads~60~~500~1~Ahn'Qiraj
8596~Footwraps of the Oracle~60~~500~1~Ahn'Qiraj
9250~Frame of Atiesh~60~~500~1~Legendary
8665~Genesis Boots~60~~500~1~Ahn'Qiraj
8667~Genesis Helm~60~~500~1~Ahn'Qiraj
8669~Genesis Shoulderpads~60~~500~1~Ahn'Qiraj
8668~Genesis Trousers~60~~500~1~Ahn'Qiraj
8666~Genesis Vest~60~~500~1~Ahn'Qiraj
8594~Mantle of the Oracle~60~~500~1~Ahn'Qiraj
8730~Nefarius's Corruption~60~~500~1~Blackwing Lair
8288~Only One May Rise~60~~500~1~Blackwing Lair
8587~Return to Narain~60~~500~1~Tanaris
8623~Stormcaller's Diadem~60~~500~1~Ahn'Qiraj
8621~Stormcaller's Footguards~60~~500~1~Ahn'Qiraj
8622~Stormcaller's Hauberk~60~~500~1~Ahn'Qiraj
8624~Stormcaller's Leggings~60~~500~1~Ahn'Qiraj
8602~Stormcaller's Pauldrons~60~~500~1~Ahn'Qiraj
8657~Striker's Diadem~60~~500~1~Ahn'Qiraj
8626~Striker's Footguards~60~~500~1~Ahn'Qiraj
8656~Striker's Hauberk~60~~500~1~Ahn'Qiraj
8658~Striker's Leggings~60~~500~1~Ahn'Qiraj
8659~Striker's Pauldrons~60~~500~1~Ahn'Qiraj
8791~The Fall of Ossirian~60~~500~1~Ruins of Ahn'Qiraj
8742~The Might of Kalimdor~60~~500~1~Tanaris
8736~The Nightmare Manifests~60~~500~1~Moonglade
8301~The Path of the Righteous~60~~500~1~Silithus
8729~The Wrath of Neptulon~60~~500~1~Azshara
8592~Tiara of the Oracle~60~~500~1~Ahn'Qiraj
8745~Treasure of the Timeless One~60~~500~1~Silithus
8593~Trousers of the Oracle~60~~500~1~Ahn'Qiraj
8603~Vestments of the Oracle~60~~500~1~Ahn'Qiraj
8519~A Pawn on the Eternal Board~60~~250~1~Silithus
8741~The Champion Returns~60~~250~1~Moonglade
8728~The Good News and The Bad News~60~~250~1~Tanaris
8761~The Grand Invoker~60~~250~1~Tanaris
8735~The Nightmare's Corruption~60~~250~1~Moonglade
8752~The Path of the Conqueror~60~~250~1~Tanaris
8753~The Path of the Conqueror~60~~250~1~Tanaris
8754~The Path of the Conqueror~60~~250~1~Tanaris
8755~The Path of the Conqueror~60~~250~1~Tanaris
8757~The Path of the Invoker~60~~250~1~Tanaris
8758~The Path of the Invoker~60~~250~1~Tanaris
8759~The Path of the Invoker~60~~250~1~Tanaris
8760~The Path of the Invoker~60~~250~1~Tanaris
8747~The Path of the Protector~60~~250~1~Tanaris
8748~The Path of the Protector~60~~250~1~Tanaris
8749~The Path of the Protector~60~~250~1~Tanaris
8750~The Path of the Protector~60~~250~1~Tanaris
8751~The Protector of Kalimdor~60~~250~1~Tanaris
8756~The Qiraji Conqueror~60~~250~1~Tanaris
8286~What Tomorrow Brings~60~~250~1~Silithus
8620~The Only Prescription~60~~150~1~Tanaris
8305~Long Forgotten Memories~60~~75~1~Silithus
8606~Decoy!~60~~25~1~Tanaris
8733~Eranikus, Tyrant of the Dream~60~~25~1~Sunken Temple
8575~Azuregos's Magical Ledger~60~~10~1~Azshara
8597~Draconic for Dummies~60~~10~1~Tanaris
8599~Love Song for Narain~60~~10~1~Tanaris
8578~Scrying Goggles? No Problem!~60~~10~1~Molten Core
8577~Stewvul, Ex-B.F.F.~60~~10~1~Tanaris
8555~The Charge of the Dragonflights~60~~10~1~Tanaris
8576~Translating the Ledger~60~~10~1~Tanaris
8734~Tyrande and Remulos~60~~10~1~Teldrassil
8598~rAnS0m~60~~10~1~Tanaris
8784~Secrets of the Qiraji~60~~1000~5~Ahn'Qiraj
8789~Imperial Qiraji Armaments~60~~500~5~Ahn'Qiraj
8790~Imperial Qiraji Regalia~60~~500~5~Ahn'Qiraj
8579~Mortal Champions~60~~500~5~Ahn'Qiraj
8595~Mortal Champions~60~~500~5~Ahn'Qiraj
8302~The Hand of the Righteous~60~~500~5~Silithus
]] },
{ "Cenarion Circle", 0, 0,
[[
C'Thun~Temple of Ahn'Qiraj~1000~8~~63
Ossirian the Unscarred~Ruins of Ahn'Qiraj~600~8~~63
Ayamiss the Hunter, Buru the Gorger, General Rajaxx and 2 more~Ruins of Ahn'Qiraj~300~8~~63
Baron Kazum, High Marshal Whirlaxis, Lord Skwol~No fixed spawn~100~8~~63
Emperor Vek'lor, Emperor Vek'nilash~Temple of Ahn'Qiraj~73~8~~63
The Duke of Cynders, The Duke of Fathoms, The Duke of Shards and 1 more~No fixed spawn~50~8~~62
Twilight Prophet~Silithus~30~8~~60
Anubisath Swarmguard, Anubisath Warrior~No fixed spawn~10~8~~62
Azure Templar, Crimson Templar, Earthen Templar and 1 more~No fixed spawn~10~7~~60
Anubisath Guardian, Captain Drenn, Captain Qeez and 20 more~Ruins of Ahn'Qiraj~10~8~~63
Twilight Avenger, Twilight Geolord, Twilight Master and 1 more~Silithus~10~8~~60
Twilight Marauder Morna~Silithus, Cenarion Hold~10~8~~60
Twilight Keeper Exeter, Twilight Lord Everun~Silithus, Scarab Wall (AQ Only)~10~8~~60
Twilight Keeper Havunth~Silithus, Twilight Base Camp~10~7~~60
Twilight Keeper Mayna~Silithus, Twilight Base Camp~10~8~~60
Twilight Flamereaver, Twilight Overlord~Silithus, Valor's Rest~10~8~~61
Vyral the Vile~Silithus, Valor's Rest~10~6~~61
Anubisath Defender, Anubisath Sentinel, Obsidian Eradicator and 8 more~Temple of Ahn'Qiraj~10~8~~62
Spitting Scarab~Ruins of Ahn'Qiraj~5~8~~60
Twilight Marauder~Silithus, Cenarion Hold~2~8~~59
]], [[
9248~A Humble Offering~58~~500~1~Silithus
8743~Bang a Gong!~60~~500~1~Silithus
8801~C'Thun's Legacy~60~~500~1~Ahn'Qiraj
7064~Corruption of Earth and Seed~45~2~500~1~Maraudon
7065~Corruption of Earth and Seed~45~1~500~1~Maraudon
8352~Scepter of the Council~60~~500~1~Silithus
7066~Seed of Life~39~~500~1~Maraudon
5526~Shards of the Felvine~56~~500~1~Moonglade
8446~Shrouded in Nightmare~60~~500~1~Epic
8791~The Fall of Ossirian~60~~500~1~Ruins of Ahn'Qiraj
8742~The Might of Kalimdor~60~~500~1~Tanaris
8736~The Nightmare Manifests~60~~500~1~Moonglade
8802~The Savior of Kalimdor~60~~500~1~Ahn'Qiraj
8447~Waking Legends~60~~500~1~Epic
8306~Into The Maw of Madness~58~~350~1~Silithus
8348~Signet of the Dukes~60~~350~1~Silithus
8315~The Calling~58~~350~1~Silithus
6845~Uncovering Past Secrets~54~~350~1~Moonglade
8321~Vyral the Vile~60~~350~1~Silithus
5527~A Reliquary of Purity~56~~250~1~Moonglade
8287~A Terrible Purpose~54~~250~1~Silithus
8361~Abyssal Contacts~60~~250~1~Silithus
31~Aquatic Form~16~2~250~1~Druid
5061~Aquatic Form~16~1~250~1~Druid
8316~Armaments of War~58~~250~1~Silithus
8376~Armaments of War~58~~250~1~Silithus
8377~Armaments of War~58~~250~1~Silithus
8378~Armaments of War~58~~250~1~Silithus
8379~Armaments of War~58~~250~1~Silithus
8380~Armaments of War~58~~250~1~Silithus
8381~Armaments of War~58~~250~1~Silithus
8382~Armaments of War~58~~250~1~Silithus
8700~Band of Unending Life~60~~250~1~Ahn'Qiraj
8699~Band of Vaulted Secrets~60~~250~1~Ahn'Qiraj
8701~Band of Veiled Shadows~60~~250~1~Ahn'Qiraj
8711~Blade of Eternal Justice~60~~250~1~Ahn'Qiraj
8707~Blade of Vaulted Secrets~60~~250~1~Ahn'Qiraj
6001~Body and Heart~10~1~250~1~Druid
6002~Body and Heart~10~2~250~1~Druid
8308~Brann Bronzebeard's Lost Letter~58~~250~1~Silithus
8310~Breaking the Code~58~~250~1~Silithus
8695~Cape of Eternal Justice~60~~250~1~Ahn'Qiraj
8692~Cloak of Unending Life~60~~250~1~Ahn'Qiraj
8693~Cloak of Veiled Shadows~60~~250~1~Ahn'Qiraj
8690~Cloak of the Gathering Storm~60~~250~1~Ahn'Qiraj
8696~Cloak of the Unseen Path~60~~250~1~Ahn'Qiraj
8709~Dagger of Veiled Shadows~60~~250~1~Ahn'Qiraj
8304~Dearest Natalia~58~~250~1~Silithus
8557~Drape of Unyielding Strength~60~~250~1~Ahn'Qiraj
8691~Drape of Vaulted Secrets~60~~250~1~Ahn'Qiraj
8868~Elune's Blessing~40~~250~1~Seasonal
8705~Gavel of Infinite Wisdom~60~~250~1~Ahn'Qiraj
8309~Glyph Chasing~58~~250~1~Silithus
8706~Hammer of the Gathering Storm~60~~250~1~Ahn'Qiraj
1126~Hive in the Tower~54~~250~1~Silithus
8710~Kris of Unspoken Names~60~~250~1~Ahn'Qiraj
8341~Lords of the Council~60~~250~1~Silithus
8708~Mace of Unending Life~60~~250~1~Ahn'Qiraj
8278~Noggle's Last Hope~54~~250~1~Silithus
8282~Noggle's Lost Satchel~54~~250~1~Silithus
6125~Power over Poison~14~1~250~1~Druid
6130~Power over Poison~14~2~250~1~Druid
9348~Ravager Roundup~255~~250~1~Hellfire Peninsula
8703~Ring of Eternal Justice~60~~250~1~Ahn'Qiraj
8697~Ring of Infinite Wisdom~60~~250~1~Ahn'Qiraj
8702~Ring of Unspoken Names~60~~250~1~Ahn'Qiraj
8698~Ring of the Gathering Storm~60~~250~1~Ahn'Qiraj
9419~Scouring the Desert~55~1~250~1~Silithus
9422~Scouring the Desert~55~~250~1~Silithus
8712~Scythe of the Unseen Path~60~~250~1~Ahn'Qiraj
8318~Secret Communication~57~~250~1~Silithus
8689~Shroud of Infinite Wisdom~60~~250~1~Ahn'Qiraj
8694~Shroud of Unspoken Names~60~~250~1~Ahn'Qiraj
8558~Sickle of Unyielding Strength~60~~250~1~Ahn'Qiraj
8556~Signet of Unyielding Strength~60~~250~1~Ahn'Qiraj
8704~Signet of the Unseen Path~60~~250~1~Ahn'Qiraj
8281~Stepping Up Security~54~~250~1~Silithus
8735~The Nightmare's Corruption~60~~250~1~Moonglade
9023~The Perfect Poison~60~~250~1~Silithus
1125~The Spirits of Southwind~54~~250~1~Silithus
8279~The Twilight Lexicon~54~~250~1~Silithus
8284~The Twilight Mystery~54~~250~1~Silithus
8829~The Ultimate Deception~60~~250~1~Silithus
8320~Twilight Geolords~60~~250~1~Silithus
8734~Tyrande and Remulos~60~~250~1~Teldrassil
8283~Wanted - Deathclasp, Terror of the Sands~54~~250~1~Silithus
6124~Curing the Sick~14~1~150~1~Druid
6129~Curing the Sick~14~2~150~1~Druid
8277~Deadly Desert Venom~54~~150~1~Silithus
8332~Dukes of the Council~60~~150~1~Silithus
6123~Gathering the Cure~14~1~150~1~Druid
6128~Gathering the Cure~14~2~150~1~Druid
8280~Securing the Supply Lines~54~~150~1~Silithus
6122~The Principal Source~14~1~150~1~Druid
6127~The Principal Source~14~2~150~1~Druid
4984~The Wildlife Suffers Too~51~~150~1~Western Plaguelands
4985~The Wildlife Suffers Too~51~~150~1~Western Plaguelands
28~Trial of the Lake~16~2~150~1~Druid
29~Trial of the Lake~16~1~150~1~Druid
30~Trial of the Sea Lion~16~2~150~1~Druid
272~Trial of the Sea Lion~16~1~150~1~Druid
8314~Unraveling the Mystery~58~~150~1~Silithus
8573~Champion's Battlegear~60~~75~1~Silithus
8804~Desert Survival Kits~60~~75~1~Silithus
8856~Desert Survival Kits~0~~75~1~Silithus
8536~Earthen Templar~60~~75~1~Silithus
5929~Great Bear Spirit~10~1~75~1~Druid
5930~Great Bear Spirit~10~2~75~1~Druid
8806~Grinding Stones for the Guard~60~~75~1~Silithus
8317~Kitchen Assistance~54~~75~1~Cooking
8867~Lunar Fireworks~1~~75~1~Lunar Festival
8313~Sharing the Knowledge~54~~75~1~Cooking
8574~Stalwart's Battlegear~60~~75~1~Silithus
8285~The Deserter~54~~75~1~Silithus
8498~Twilight Battle Orders~60~~75~1~Silithus
6844~Umber, Archivist~54~~75~1~Silithus
1185~Under the Chitin Was...~54~~75~1~Moonglade
8572~Veteran's Battlegear~60~~75~1~Silithus
8548~Volunteer's Battlegear~60~~75~1~Silithus
1124~Wasteland~54~~75~1~Moonglade
8331~Aurel Goldleaf~60~~25~1~Silithus
8349~Bor Wildmane~60~~25~1~Silithus
8351~Bor Wishes to Speak~60~~25~1~Silithus
8733~Eranikus, Tyrant of the Dream~60~~25~1~Sunken Temple
8343~Goldleaf's Discovery~60~~25~1~Silithus
5923~Heeding the Call~10~1~25~1~Druid
5924~Heeding the Call~10~1~25~1~Druid
5925~Heeding the Call~10~1~25~1~Druid
5926~Heeding the Call~10~2~25~1~Druid
5927~Heeding the Call~10~2~25~1~Druid
5928~Heeding the Call~10~2~25~1~Druid
5921~Moonglade~10~1~25~1~Druid
5922~Moonglade~10~2~25~1~Druid
1123~Rabine Saturna~54~2~25~1~Thunder Bluff
6762~Rabine Saturna~54~1~25~1~Darnassus
8800~Cenarion Battlegear~60~~10~1~Silithus
8307~Desert Recipe~54~~10~1~Cooking
6121~Lessons Anew~14~1~10~1~Druid
6126~Lessons Anew~14~2~10~1~Druid
8275~Taking Back Silithus~54~1~10~1~Ironforge
8276~Taking Back Silithus~54~2~10~1~Orgrimmar
8870~The Lunar Festival~1~1~5~1~Lunar Festival
8871~The Lunar Festival~1~1~5~1~Lunar Festival
8872~The Lunar Festival~1~1~5~1~Lunar Festival
8873~The Lunar Festival~1~2~5~1~Lunar Festival
8874~The Lunar Festival~1~~5~1~Lunar Festival
8875~The Lunar Festival~1~2~5~1~Lunar Festival
9338~Allegiance to Cenarion Circle~60~~500~5~Silithus
8319~Encrypted Twilight Texts~57~~500~5~Silithus
8364~Abyssal Scepters~60~~350~5~Silithus
8363~Abyssal Signets~60~~250~5~Silithus
8579~Mortal Champions~60~~250~5~Ahn'Qiraj
8595~Mortal Champions~60~~250~5~Ahn'Qiraj
8538~The Four Dukes~60~~250~5~Silithus
8362~Abyssal Crests~60~~75~5~Silithus
8780~Armor Kits for the Field~60~1~75~5~Silithus
8787~Armor Kits for the Field~60~2~75~5~Silithus
8781~Arms for the Field~60~1~75~5~Silithus
8786~Arms for the Field~60~2~75~5~Silithus
8737~Azure Templar~60~~75~5~Silithus
8496~Bandages for the Field~60~~75~5~Silithus
8810~Bandages for the Field~60~~75~5~Silithus
8540~Boots for the Guard~60~~75~5~Silithus
8805~Boots for the Guard~60~~75~5~Silithus
8537~Crimson Templar~60~~75~5~Silithus
8497~Desert Survival Kits~60~~75~5~Silithus
8783~Extraordinary Materials~60~~75~5~Silithus
8809~Extraordinary Materials~60~~75~5~Silithus
8541~Grinding Stones for the Guard~60~~75~5~Silithus
8739~Hive'Ashi Scout Report~60~~75~5~Silithus
8738~Hive'Regal Scout Report~60~~75~5~Silithus
8534~Hive'Zora Scout Report~60~~75~5~Silithus
8535~Hoary Templar~60~~75~5~Silithus
8779~Scrying Materials~60~~75~5~Silithus
8807~Scrying Materials~60~~75~5~Silithus
8770~Target: Hive'Ashi Defenders~60~~75~5~Silithus
8771~Target: Hive'Ashi Sandstalkers~60~~75~5~Silithus
8501~Target: Hive'Ashi Stingers~60~~75~5~Silithus
8502~Target: Hive'Ashi Workers~60~~75~5~Silithus
8774~Target: Hive'Regal Ambushers~60~~75~5~Silithus
8777~Target: Hive'Regal Burrowers~60~~75~5~Silithus
8776~Target: Hive'Regal Slavemakers~60~~75~5~Silithus
8775~Target: Hive'Regal Spitfires~60~~75~5~Silithus
8539~Target: Hive'Zora Hive Sisters~60~~75~5~Silithus
8773~Target: Hive'Zora Reavers~60~~75~5~Silithus
8687~Target: Hive'Zora Tunnelers~60~~75~5~Silithus
8772~Target: Hive'Zora Waywatchers~60~~75~5~Silithus
8778~The Ironforge Brigade Needs Explosives!~60~1~75~5~Silithus
8785~The Orgrimmar Legion Needs Mojo!~60~2~75~5~Silithus
8740~Twilight Marauders~60~~75~5~Silithus
8782~Uniform Supplies~60~~75~5~Silithus
8808~Uniform Supplies~60~~75~5~Silithus
8507~Field Duty~60~1~25~5~Silithus
8731~Field Duty~60~2~25~5~Silithus
]] },
{ "Cenarion Expedition", 0, 0,
[[
Mennu the Betrayer, Quagmirran, Rokmar the Crackler~The Slave Pens (Heroic)~250~8~~72
Hydromancer Thespia, Mekgineer Steamrigger, Warlord Kalithresh~The Steamvault (Heroic)~250~8~~72
Ghaz'an, Hungarfen, Swamplord Musel'ek and 1 more~The Underbog (Heroic)~250~8~~72
Hydromancer Thespia, Mekgineer Steamrigger, Warlord Kalithresh~The Steamvault~120~8~~72
Ghaz'an, Hungarfen, Swamplord Musel'ek and 1 more~The Underbog~70~5~~65
Mennu the Betrayer, Quagmirran, Rokmar the Crackler~The Slave Pens~50~5~~64
Bog Overlord~The Steamvault (Heroic)~30~8~~70
Darkcrest Siren, Darkcrest Slaver, Darkcrest Sorceress and 1 more~Outland~25~4~~63
Bloodscale Enchantress, Bloodscale Slavedriver~Zangarmarsh~25~4~~64
Bloodscale Overseer, Bloodscale Wavecaller~Zangarmarsh, Telredor~25~4~~62
Bog Overlord~The Steamvault~24~8~~70
Dreghood Drudge~Outland~15~4~~62
Bogstrok, Coilfang Champion, Coilfang Collaborator and 9 more~The Slave Pens (Heroic)~15~8~~71
Coilfang Engineer, Coilfang Myrmidon, Coilfang Oracle and 7 more~The Steamvault (Heroic)~15~8~~72
Bog Giant, Fen Ray, Murkblood Healer and 11 more~The Underbog (Heroic)~15~8~~71
Wrekt Slave~Zangarmarsh~15~4~~62
Second Fragment Guardian~No fixed spawn~12~8~~70
Coilfang Engineer, Coilfang Myrmidon, Coilfang Oracle and 7 more~The Steamvault~12~8~~70
Bog Giant, Fen Ray, Lykul Stinger and 12 more~The Underbog~7~5~~64
Steam Pump Overseer~Outland~5~4~~63
Bogstrok, Coilfang Champion, Coilfang Collaborator and 7 more~The Slave Pens~5~5~~63
Coilfang Observer, Coilfang Ray~The Slave Pens~5~8~~64
Coilfang Leper, Steam Surger~The Steamvault (Heroic)~3~8~~70
Coilfang Leper, Steam Surger~The Steamvault~2~8~~70
]], [[
10005~Letting Earthbinder Tavgren Know~62~1~500~1~Terokkar Forest
10006~Letting Earthbinder Tavgren Know~62~2~500~1~Terokkar Forest
9738~Lost in Action~62~~500~1~Coilfang Reservoir
9764~Orders from Lady Vashj~67~~500~1~The Steamvault
11892~The Assassination of Harold Lane~70~~500~1~Borean Tundra
10912~The Hound-Master~65~~500~1~Blade's Edge Mountains
9763~The Warlord's Hideout~67~~500~1~The Steamvault
11001~Vanquish the Raven God~70~~500~1~Druid
9728~A Warm Welcome~61~~350~1~Zangarmarsh
9720~Balance Must Be Preserved~61~~350~1~Zangarmarsh
10132~Colossal Menace~61~~350~1~Hellfire Peninsula
10427~Creatures of the Eco-Domes~67~~350~1~Netherstorm
10844~Forge Camp: Anger~65~~350~1~Blade's Edge Mountains
9951~It's Watching You!~62~~350~1~Terokkar Forest
11879~Kaw the Mammoth Destroyer~70~~350~1~Borean Tundra
9817~Leader of the Bloodscale~58~~350~1~Zangarmarsh
9730~Leader of the Darkcrest~58~~350~1~Zangarmarsh
10748~Maxnar Must Die!~65~~350~1~Blade's Edge Mountains
10351~Natural Remedies~61~~350~1~Hellfire Peninsula
11884~Ned, Lord of Rhinos...~70~~350~1~Borean Tundra
9709~Stealing Back the Mushrooms~61~~350~1~Zangarmarsh
11566~Surrender... Not!~69~~350~1~Borean Tundra
10713~...and a Time for Action~65~~250~1~Blade's Edge Mountains
9788~A Damp, Dark Place~60~~250~1~Zangarmarsh
9702~A Question of Gluttony~61~~250~1~Zangarmarsh
10682~A Time for Negotiation...~65~~250~1~Blade's Edge Mountains
9971~Clues in the Thicket~62~~250~1~Terokkar Forest
10567~Creating the Pendant~66~~250~1~Blade's Edge Mountains
10910~Death's Door~65~~250~1~Blade's Edge Mountains
9372~Demonic Contamination~61~~250~1~Hellfire Peninsula
9716~Disturbance at Umbrafen Lake~61~~250~1~Zangarmarsh
9731~Drain Schematics~59~~250~1~Zangarmarsh
11866~Ears of Our Enemies~70~~250~1~Borean Tundra
9752~Escape from Umbrafen~60~~250~1~Zangarmarsh
11570~Escape from the Winterfin Caverns~69~~250~1~Borean Tundra
9708~Familiar Fungi~61~~250~1~Zangarmarsh
10819~Felsworn Gas Mask~65~~250~1~Blade's Edge Mountains
10911~Fire At Will!~65~~250~1~Blade's Edge Mountains
10426~Flora of the Eco-Domes~67~~250~1~Netherstorm
10771~From the Ashes~65~~250~1~Blade's Edge Mountains
11869~Happy as a Clam~70~~250~1~Borean Tundra
10904~Harvesting the Fel Ammunition~65~~250~1~Blade's Edge Mountains
11876~Help Those That Cannot Help Themselves~70~~250~1~Borean Tundra
9990~Investigate Tuurem~62~~250~1~Terokkar Forest
10159~Keep Thornfang Hill Clear!~61~~250~1~Hellfire Peninsula
11571~Learning to Communicate~69~~250~1~Borean Tundra
10770~Little Embers~65~~250~1~Blade's Edge Mountains
10893~Longtail is the Lynchpin~65~~250~1~Blade's Edge Mountains
10897~Master of Potions~68~~250~1~Alchemy
10722~Meeting at the Blackwing Coven~65~~250~1~Blade's Edge Mountains
9373~Missing Missive~58~~250~1~Hellfire Peninsula
10965~No Mere Dream~70~~250~1~Druid
11871~Not On Our Watch~70~~250~1~Borean Tundra
9701~Observing the Sporelings~61~~250~1~Zangarmarsh
11560~Oh Noes, the Tadpoles!~69~~250~1~Borean Tundra
9802~Plants of Zangarmarsh~60~~250~1~Zangarmarsh
9765~Preparing for War~67~~250~1~The Steamvault
9732~Return to the Marsh~60~~250~1~Zangarmarsh
10459~Revered Among the Cenarion Expedition~68~~250~1~Coilfang Reservoir
9894~Safeguarding the Watchers~60~~250~1~Zangarmarsh
10096~Saving the Sporeloks~60~~250~1~Zangarmarsh
9968~Strange Energy~62~~250~1~Terokkar Forest
10255~Testing the Antidote~61~~250~1~Hellfire Peninsula
9911~The Count of the Marshes~62~~250~1~Zangarmarsh
11868~The Culler Cometh~70~~250~1~Borean Tundra
9895~The Dying Balance~60~~250~1~Zangarmarsh
10896~The Infested Protectors~62~~250~1~Terokkar Forest
11872~The Nefarious Clam Master...~70~~250~1~Borean Tundra
10988~The Raven Stones~70~~250~1~Druid
9747~The Umbrafen Tribe~60~~250~1~Zangarmarsh
10961~The Ward of Wakening~70~~250~1~Druid
11865~Unfit for Death~70~~250~1~Borean Tundra
10429~When Nature Goes Too Far~67~~250~1~Netherstorm
10607~Whispers of the Raven God~66~~250~1~Blade's Edge Mountains
10821~You're Fired!~65~~250~1~Blade's Edge Mountains
9718~As the Crow Flies~61~~150~1~Zangarmarsh
10994~Chasing the Moonstone~70~~150~1~Druid
10753~Culling the Wild~65~~150~1~Blade's Edge Mountains
10820~Deceive thy Enemy~65~~150~1~Blade's Edge Mountains
11878~Khu'nok Will Know~70~~150~1~Borean Tundra
10980~The Book of the Raven~70~~150~1~Druid
10990~The Eagle's Essence~70~~150~1~Druid
10991~The Falcon's Essence~70~~150~1~Druid
10992~The Hawk's Essence~70~~150~1~Druid
10987~To Catch A Sparrowhawk~70~~150~1~Druid
9785~Blessings of the Ancients~59~~75~1~Zangarmarsh
10134~Crimson Crystal Clue~61~~75~1~Hellfire Peninsula
9734~Return to the Marsh~60~~75~1~Zangarmarsh
9724~Warning the Cenarion Circle~61~~75~1~Zangarmarsh
9733~Warning the Cenarion Circle~61~~75~1~Zangarmarsh
9697~Watcher Leesa'oh~61~~75~1~Zangarmarsh
10810~Damaged Mask~65~~25~1~Blade's Edge Mountains
10812~Mystery Mask~65~~25~1~Blade's Edge Mountains
9957~What's Wrong at Cenarion Thicket?~62~~25~1~Terokkar Forest
9960~What's Wrong at Cenarion Thicket?~62~2~25~1~Terokkar Forest
9961~What's Wrong at Cenarion Thicket?~62~1~25~1~Terokkar Forest
11864~A Mission Statement~70~~10~1~Borean Tundra
10719~Did You Get The Note?~65~~10~1~Blade's Edge Mountains
10986~Eyes in the Sky~70~~10~1~Druid
9876~Failed Incursion~62~~10~1~Coilfang Reservoir
10442~Helping the Cenarion Post~61~2~10~1~Hellfire Peninsula
10443~Helping the Cenarion Post~61~1~10~1~Hellfire Peninsula
10955~Morthis Whisperwing~70~~10~1~Druid
10993~Return to Cenarion Refuge~70~~10~1~Druid
10978~Return to Morthis Whisperwing~70~~10~1~Druid
11870~The Abandoned Reach~70~~10~1~Borean Tundra
10349~The Earthbinder~61~~10~1~Hellfire Peninsula
11565~The Spare Suit~69~~10~1~Borean Tundra
10979~To the Evergrove~70~~10~1~Druid
10964~Waking the Sleeper~70~~10~1~Druid
10894~Wyrmskull Watcher~65~~10~1~Blade's Edge Mountains
11369~Wanted: A Black Stalker Egg~70~~350~2~Coilfang Reservoir
11368~Wanted: The Heart of Quagmirran~70~~350~2~Coilfang Reservoir
11370~Wanted: The Warlord's Treatise~70~~350~2~Coilfang Reservoir
11371~Wanted: Coilfang Myrmidons~70~~250~2~Coilfang Reservoir
9875~Uncatalogued Species~60~~500~5~Zangarmarsh
9784~Identify Plant Parts~60~~250~5~Zangarmarsh
11867~Can't Get Ear-nough...~70~~150~5~Borean Tundra
9766~Coilfang Armaments~67~~75~5~Serpentshrine Cavern
]] },
{ "Darkmoon Faire", 0, 0,
[[

]], [[
7905~The Darkmoon Faire~6~1~75~1~Ironforge
7926~The Darkmoon Faire~6~~75~1~Orgrimmar
7937~Your Fortune Awaits You...~10~~75~1~Darkmoon Faire
7938~Your Fortune Awaits You...~10~~75~1~Darkmoon Faire
7945~Your Fortune Awaits You...~10~~75~1~Darkmoon Faire
7907~Darkmoon Beast Deck~1~~350~5~Darkmoon Faire
10938~Darkmoon Blessings Deck~1~~350~5~Darkmoon Faire
13325~Darkmoon Chaos Deck~1~~350~5~Darkmoon Faire
7929~Darkmoon Elementals Deck~1~~350~5~Darkmoon Faire
10940~Darkmoon Furies Deck~1~~350~5~Darkmoon Faire
10941~Darkmoon Lunacy Deck~1~~350~5~Darkmoon Faire
13326~Darkmoon Nobles Deck~1~~350~5~Darkmoon Faire
7927~Darkmoon Portals Deck~1~~350~5~Darkmoon Faire
13324~Darkmoon Prisms Deck~1~~350~5~Darkmoon Faire
10939~Darkmoon Storms Deck~1~~350~5~Darkmoon Faire
13327~Darkmoon Undeath Deck~1~~350~5~Darkmoon Faire
7928~Darkmoon Warlords Deck~1~~350~5~Darkmoon Faire
7885~Armor Kits~40~~250~5~Darkmoon Faire
7892~Big Black Mace~30~~250~5~Darkmoon Faire
7881~Carnival Boots~1~~250~5~Darkmoon Faire
7882~Carnival Jerkins~10~~250~5~Darkmoon Faire
7889~Coarse Weightstone~1~~250~5~Darkmoon Faire
7894~Copper Modulator~1~~250~5~Darkmoon Faire
7884~Crocolisk Boy and the Bearded Murloc~30~~250~5~Darkmoon Faire
7903~Evil Bat Eyes~40~~250~5~Darkmoon Faire
8222~Glowing Scorpid Blood~40~~250~5~Darkmoon Faire
7896~Green Fireworks~20~~250~5~Darkmoon Faire
7891~Green Iron Bracers~20~~250~5~Darkmoon Faire
7890~Heavy Grinding Stone~10~~250~5~Darkmoon Faire
7897~Mechanical Repair Kits~30~~250~5~Darkmoon Faire
7893~Rituals of Strength~40~~250~5~Darkmoon Faire
7899~Small Furry Paws~1~~250~5~Darkmoon Faire
7901~Soft Bushy Tails~20~~250~5~Darkmoon Faire
7883~The World's Largest Gnome!~20~~250~5~Darkmoon Faire
7898~Thorium Widget~40~~250~5~Darkmoon Faire
7900~Torn Bear Pelts~10~~250~5~Darkmoon Faire
7902~Vibrant Plumes~30~~250~5~Darkmoon Faire
7895~Whirring Bronze Gizmo~10~~250~5~Darkmoon Faire
7944~Your Fortune Awaits You...~10~~75~5~Darkmoon Faire
13311~Demons Deck~40~~25~5~None
12518~Mages Deck~30~~25~5~None
12517~Rogues Deck~10~~25~5~None
12798~Swords Deck~20~~25~5~None
]] },
{ "Darkspear Trolls", 2, 2,
[[

]], [[
6565~Allegiance to the Old Gods~17~2~500~1~Blackfathom Deeps
6921~Amongst the Ruins~21~2~500~1~Blackfathom Deeps
6922~Baron Aquanis~21~2~500~1~Ashenvale
794~Burning Blade Medallion~1~2~500~1~Valley of Trials
2339~Find the Gems and Power Source~37~2~500~1~Uldaman
4974~For The Horde!~55~2~500~1~Blackrock Spire
4402~Galgar's Cactus Apple Surprise~1~~500~1~Valley of Trials
7068~Shadowshard Fragments~39~2~500~1~Maraudon
7783~The Lord of Blackrock~60~2~500~1~Orgrimmar
7784~The Lord of Blackrock~60~2~500~1~Orgrimmar
2936~The Spider God~40~2~500~1~Zul'Farrak
7835~A Donation of Mageweave~40~2~350~1~Orgrimmar
7836~A Donation of Runecloth~50~2~350~1~Orgrimmar
7834~A Donation of Silk~26~2~350~1~Orgrimmar
7833~A Donation of Wool~12~2~350~1~Orgrimmar
5441~Lazy Peons~3~~350~1~Valley of Trials
812~Need for a Cure~7~2~350~1~Durotar
6386~Return to the Crossroads.~10~2~350~1~The Barrens
592~Saving Yenniku~30~2~350~1~Stranglethorn Vale
6394~Thazz'ril's Pick~3~~350~1~Valley of Trials
646~Trol'kalar~32~2~350~1~Arathi Highlands
792~Vile Familiars~2~2~350~1~Valley of Trials
9899~A Job Undone~60~~250~1~Zangarmarsh
818~A Solvent Spirit~5~2~250~1~Durotar
9847~A Spirit Ally?~60~~250~1~Zangarmarsh
9845~Angling to Beat the Competition~62~2~250~1~Zangarmarsh
6503~Ashenvale Outrunners~19~2~250~1~Ashenvale
2258~Badlands Reagent Run~36~2~250~1~Badlands
2203~Badlands Reagent Run II~40~2~250~1~Badlands
6461~Blood Feeders~13~2~250~1~Stonetalon Mountains
584~Bloodscalp Clan Heads~30~2~250~1~Stranglethorn Vale
596~Bloody Bone Necklaces~30~2~250~1~Stranglethorn Vale
4300~Bone-Bladed Weapons~48~~250~1~Orgrimmar
815~Break a Few Eggs~6~2~250~1~Durotar
9814~Burstcap Mushrooms, Mon!~62~~250~1~Zangarmarsh
791~Carry Your Weight~4~2~250~1~Durotar
6142~Clam Bait~31~2~250~1~Desolace
842~Crossroads Conscription~10~2~250~1~Durotar
788~Cutting Teeth~1~2~250~1~Valley of Trials
25444~Da Perfect Spies~1~~250~1~Durotar
25480~Dance Of De Spirits~1~~250~1~Durotar
806~Dark Storms~4~2~250~1~Durotar
3821~Dreadmaul Rock~48~2~250~1~Badlands
868~Egg Hunt~17~2~250~1~The Barrens
3125~Faerie Dragon Muisek~40~2~250~1~Feralas
671~Foul Magics~30~2~250~1~Arathi Highlands
673~Foul Magics~35~2~250~1~Arathi Highlands
25446~Frogs Away!~1~~250~1~Durotar
825~From The Wreckage....~3~2~250~1~Durotar
2932~Grim Message~35~~250~1~The Hinterlands
9816~Have You Ever Seen One of These?~62~~250~1~Zangarmarsh
582~Headhunting~30~2~250~1~Stranglethorn Vale
3124~Hippogryph Muisek~40~2~250~1~Feralas
581~Hunt for Yenniku~30~2~250~1~Stranglethorn Vale
9822~Impending Attack~62~~250~1~Zangarmarsh
824~Je'neu of the Earthen Ring~23~2~250~1~Ashenvale
1058~Jin'Zil's Forest Magic~20~2~250~1~Stonetalon Mountains
9772~Jyoba's Report~60~~250~1~Zangarmarsh
25470~Lady Of Da Tigers~1~~250~1~Durotar
1060~Letter to Jin'Zil~15~2~250~1~The Barrens
816~Lost But Not Forgotten~8~2~250~1~Durotar
969~Luck Be With You~55~~250~1~Winterspring
9770~Menacing Marshfangs~60~~250~1~Zangarmarsh
10118~Message to the Daggerfen~62~~250~1~Zangarmarsh
808~Minshina's Skull~4~2~250~1~Durotar
3127~Mountain Giant Muisek~40~2~250~1~Feralas
6442~Naga at the Zoram Strand~14~2~250~1~Ashenvale
3128~Natural Materials~40~2~250~1~Feralas
2341~Necklace Recovery, Take 3~37~2~250~1~Uldaman
9773~No More Mushrooms!~58~2~250~1~Zangarmarsh
9898~Nothin' Says Lovin' Like a Big Stinger~60~~250~1~Zangarmarsh
6143~Other Fish to Fry~32~2~250~1~Desolace
1148~Parts of the Swarm~28~2~250~1~Thousand Needles
817~Practical Prey~5~2~250~1~Durotar
9904~Pursuing Terrorclaw~62~2~250~1~Zangarmarsh
2742~Rin'ji is Trapped!~42~2~250~1~The Hinterlands
790~Sarkoth~1~~250~1~Valley of Trials
9771~Searching for Scout Jyoba~59~~250~1~Zangarmarsh
835~Securing the Lines~7~~250~1~Durotar
643~Sigil of Arathor~32~2~250~1~Arathi Highlands
639~Sigil of Strom~32~2~250~1~Arathi Highlands
644~Sigil of Trollbane~32~2~250~1~Arathi Highlands
827~Skull Rock~4~2~250~1~Durotar
586~Speaking with Gan'zulah~30~2~250~1~Stranglethorn Vale
9846~Spirits of the Feralfen~60~2~250~1~Zangarmarsh
598~Split Bone Necklace~30~2~250~1~Stranglethorn Vale
789~Sting of the Scorpid~1~2~250~1~Valley of Trials
9841~Stinging the Stingers~62~~250~1~Zangarmarsh
3123~Testing the Vessel~40~2~250~1~Feralas
830~The Admiral's Orders~1~2~250~1~Durotar
831~The Admiral's Orders~1~2~250~1~Durotar
9903~The Biggest of Them All~62~2~250~1~Zangarmarsh
6563~The Essence of Aku'Mai~17~2~250~1~Blackfathom Deeps
676~The Hammer May Fall~30~2~250~1~Hillsbrad Foothills
591~The Mind's Eye~30~2~250~1~Stranglethorn Vale
9842~The Sharpest Blades~62~~250~1~Zangarmarsh
589~The Singing Crystals~30~2~250~1~Stranglethorn Vale
1240~The Troll Witchdoctor~30~2~250~1~Dustwallow Marsh
13727~The Valiant's Challenge~77~2~250~1~Argent Tournament
13719~The Valiant's Charge~77~2~250~1~Argent Tournament
629~The Vile Reef~30~2~250~1~Stranglethorn Vale
9769~There's No Explanation for Fashion~60~~250~1~Zangarmarsh
9774~Thick Hydra Scales~59~~250~1~Zangarmarsh
786~Thwarting Kolkar Aggression~5~2~250~1~Durotar
2318~Translating the Journal~37~~250~1~Uldaman
3126~Treant Muisek~40~2~250~1~Feralas
6462~Troll Charm~19~2~250~1~Ashenvale
25461~Trollin' For Volunteers~1~~250~1~Durotar
2202~Uldaman Reagent Run~36~2~250~1~Uldaman
9823~Us or Them~62~~250~1~Zangarmarsh
784~Vanquish the Betrayers~3~2~250~1~Durotar
10117~Wanted: Chieftain Mummaki~58~2~250~1~Zangarmarsh
3129~Weapons of Spirit~40~2~250~1~Feralas
834~Winds in the Desert~7~~250~1~Durotar
9828~Withered Basidium~60~2~250~1~Zangarmarsh
826~Zalazane~4~2~250~1~Durotar
6564~Allegiance to the Old Gods~17~2~150~1~Blackfathom Deeps
832~Burning Shadows~4~2~150~1~Durotar
2935~Consult Master Gadrin~40~2~150~1~The Hinterlands
837~Encroachment~6~2~150~1~Durotar
585~Speaking with Nezzliok~30~2~150~1~Stranglethorn Vale
809~Ak'Zeloth~4~2~75~1~Durotar
840~Conscript of the Horde~10~2~75~1~Durotar
3083~Encrypted Tablet~1~2~75~1~Rogue
3082~Etched Tablet~1~2~75~1~Hunter
3086~Glyphic Tablet~1~2~75~1~Mage
3085~Hallowed Tablet~1~2~75~1~Priest
829~Neeru Fireblade~4~2~75~1~Durotar
823~Report to Orgnil~4~2~75~1~Durotar
805~Report to Sen'jin Village~1~2~75~1~Valley of Trials
6384~Ride to Orgrimmar~10~2~75~1~The Barrens
3084~Rune-Inscribed Tablet~1~2~75~1~Shaman
3065~Simple Tablet~1~2~75~1~Warrior
3002~The Gordunni Orb~38~2~75~1~Feralas
787~The New Horde~1~~75~1~Valley of Trials
4641~Your Place In The World~1~2~75~1~Valley of Trials
8479~Zul'Marosh~8~2~75~1~Eversong Woods
2161~A Peon's Burden~1~2~25~1~Durotar
6385~Doras the Wind Rider Master~10~2~25~1~The Barrens
6365~Meats to Orgrimmar~10~2~25~1~The Barrens
3122~Return to Witch Doctor Uzer'i~40~2~25~1~Feralas
804~Sarkoth~1~~25~1~Valley of Trials
641~Sigil of Thoradin~32~2~25~1~Arathi Highlands
588~The Fate of Yenniku~30~2~25~1~Stranglethorn Vale
645~Trol'kalar~32~2~25~1~Arathi Highlands
638~Trollbane~32~2~25~1~Stranglethorn Vale
6562~Trouble in the Deeps~17~2~25~1~Blackfathom Deeps
13693~A Valiant Of Sen'jin~77~2~10~1~Argent Tournament
4509~Calm Before the Storm~50~2~10~1~Tanaris
828~Margoz~4~2~10~1~Durotar
25495~Preparin' For Battle~75~~10~1~Durotar
2338~Translating the Journal~37~~10~1~Uldaman
13708~Valiant Of Sen'jin~77~2~10~1~Argent Tournament
1499~Vile Familiars~1~2~10~1~Warlock
13768~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13771~A Valiant's Field Training~77~2~250~2~Argent Tournament
13769~A Worthy Weapon~77~2~250~2~Argent Tournament
13857~At The Enemy's Gates~77~2~250~2~Argent Tournament
13770~The Edge Of Winter~77~2~250~2~Argent Tournament
13772~The Grand Melee~77~2~250~2~Argent Tournament
7361~Favor Amongst the Darkspear~200~2~500~5~Alterac Valley
8824~Ten Commendation Signets~1~2~150~5~Reputation
8845~Ten Commendation Signets~1~2~150~5~Reputation
7837~Additional Runecloth~50~2~75~5~Orgrimmar
2748~A Fine Egg~42~~10~5~Tanaris
7421~Darkspear Defense~200~2~10~5~Alterac Valley
8816~One Commendation Signet~1~2~5~5~Reputation
8844~One Commendation Signet~1~2~5~5~Reputation
]] },
{ "Darnassus", 1, 2,
[[

]], [[
1200~Blackfathom Villainy~18~1~500~1~Blackfathom Deeps
1198~In Search of Thaelrid~18~1~500~1~Blackfathom Deeps
1142~Mortality Wanes~25~1~500~1~Razorfen Kraul
4701~Put Her Down~55~~500~1~Blackrock Spire
9689~Razormaw~19~1~500~1~Bloodmyst Isle
489~Seek Redemption!~4~~500~1~Teldrassil
976~Supplies to Auberdine~19~1~500~1~Ashenvale
7781~The Lord of Blackrock~60~1~500~1~Stormwind City
7782~The Lord of Blackrock~60~1~500~1~Stormwind City
1199~Twilight Falls~20~1~500~1~Blackfathom Deeps
9515~Warlord Sriss'tiz~6~1~500~1~Azuremyst Isle
7799~A Donation of Mageweave~40~1~350~1~Darnassus
7800~A Donation of Runecloth~50~1~350~1~Darnassus
10354~A Donation of Silk~26~1~350~1~Darnassus
10352~A Donation of Wool~12~1~350~1~Darnassus
4261~Ancient Spirit~49~1~350~1~Felwood
1044~Answered Questions~25~1~350~1~Ashenvale
935~Crown of the Earth~1~~350~1~Teldrassil
2972~Doling Justice~38~1~350~1~Feralas
2561~Druid of the Claw~3~~350~1~Teldrassil
1035~Fallen Sky Lake~20~1~350~1~Ashenvale
2459~Ferocitas the Dream Eater~1~~350~1~Teldrassil
1012~Insane Druids~24~1~350~1~Ashenvale
3522~Iverron's Antidote~2~~350~1~Shadowglen
1017~Mage Summoner~20~1~350~1~Ashenvale
951~Mathystra Relics~12~~350~1~Darkshore
1020~Orendil's Cure~20~1~350~1~Ashenvale
3378~Prayer to Elune~40~1~350~1~Searing Gorge
1046~Raene's Cleansing~18~1~350~1~Ashenvale
6343~Return to Nessa~10~1~350~1~Darkshore
1440~Return to Vahlarriel~30~1~350~1~Desolace
1009~Ruuzel~20~1~350~1~Ashenvale
2518~Tears of the Moon~5~1~350~1~Darnassus
4763~The Blackwood Corrupted~15~~350~1~Darkshore
968~The Powers Below~10~~350~1~Darkshore
919~Timberling Sprouts~4~~350~1~Teldrassil
923~Tumors~4~~350~1~Teldrassil
486~Ursal the Mauler~4~~350~1~Teldrassil
4740~WANTED: Murkdeep!~9~~350~1~Darkshore
917~Webwood Egg~1~~350~1~Shadowglen
9528~A Cry For Help~6~1~250~1~Azuremyst Isle
986~A Lost Master~10~~250~1~Darkshore
9550~A Map to Where?~13~1~250~1~Bloodmyst Isle
9517~A Shameful Waste~24~1~250~1~Ashenvale
9518~Agents of Destruction~24~1~250~1~Ashenvale
9527~All That Remains~6~1~250~1~Azuremyst Isle
1025~An Aggressive Defense~18~1~250~1~Ashenvale
955~Bashal'Aran~7~~250~1~Darkshore
956~Bashal'Aran~7~~250~1~Darkshore
947~Cave Mushrooms~12~~250~1~Darkshore
2138~Cleansing of the Infected~10~~250~1~Darkshore
929~Crown of the Earth~1~~250~1~Teldrassil
933~Crown of the Earth~1~~250~1~Teldrassil
1054~Culling the Threat~18~1~250~1~Ashenvale
12773~Darnassus~65~1~250~1~Special
982~Deep Ocean, Vast Sea~13~~250~1~Darkshore
2871~Delivering the Relic~40~1~250~1~Feralas
4182~Dragonkin Menace~48~1~250~1~Burning Steppes
2178~Easy Strider Living~9~~250~1~Cooking
1016~Elemental Bracers~20~1~250~1~Ashenvale
1581~Elixirs for the Bladeleafs~4~1~250~1~Alchemy
1033~Elune's Tear~20~1~250~1~Ashenvale
1083~Enraged Spirits~20~1~250~1~Stonetalon Mountains
994~Escape Through Force~10~~250~1~Darkshore
3661~Favored of Elune?~42~1~250~1~Rut'theran Village
4297~Food for Baby~38~1~250~1~Feralas
1011~Forsaken Diseases~24~1~250~1~Ashenvale
4265~Freed from the Hive~40~1~250~1~Feralas
4986~Glyphed Oaken Branch~51~1~250~1~Western Plaguelands
476~Gnarlpine Corruption~4~~250~1~Teldrassil
952~Grove of the Ancients~6~~250~1~Darnassus
985~How Big a Threat?~10~~250~1~Darkshore
7733~Improved Quality~40~1~250~1~Feralas
3370~In Nightmares~10~1~250~1~The Barrens
9688~Into the Dream~16~1~250~1~Bloodmyst Isle
3521~Iverron's Antidote~2~~250~1~Shadowglen
938~Mist~7~~250~1~Teldrassil
1582~Moonglow Vest~8~1~250~1~Leatherworking
978~Moontouched Wildkin~52~1~250~1~Rut'theran Village
9561~Nolkai's Words~13~1~250~1~Bloodmyst Isle
2499~Oakenscowl~4~~250~1~Teldrassil
5713~One Shot.  One Kill.~10~~250~1~Darkshore
2118~Plagued Lands~10~~250~1~Darkshore
941~Planting the Heart~9~1~250~1~Teldrassil
1134~Pridewings of Stonetalon~18~1~250~1~Ashenvale
991~Raene's Cleansing~18~1~250~1~Ashenvale
1026~Raene's Cleansing~18~1~250~1~Ashenvale
1027~Raene's Cleansing~18~1~250~1~Ashenvale
1045~Raene's Cleansing~18~1~250~1~Ashenvale
4161~Recipe of the Kaldorei~1~~250~1~Cooking
9526~Reclaiming Felfire Hill~27~1~250~1~Ashenvale
1057~Reclaiming the Charred Vale~20~1~250~1~Stonetalon Mountains
1059~Reclaiming the Charred Vale~20~1~250~1~Stonetalon Mountains
9513~Reclaiming the Ruins~6~1~250~1~Azuremyst Isle
1275~Researching the Corruption~18~1~250~1~Blackfathom Deeps
9687~Restoring Sanctity~15~1~250~1~Bloodmyst Isle
2520~Sathrah's Sacrifice~5~1~250~1~Darnassus
1032~Satyr Slaying!~26~1~250~1~Ashenvale
1439~Search for Tyranis~30~1~250~1~Desolace
2139~Tharnariun's Hope~10~~250~1~Darkshore
456~The Balance of Nature~1~~250~1~Shadowglen
457~The Balance of Nature~1~~250~1~Shadowglen
1031~The Branch of Cenarius~26~1~250~1~Ashenvale
953~The Fall of Ameth'Aran~9~~250~1~Darkshore
4813~The Fragments Within~12~~250~1~Darkshore
930~The Glowing Fruit~4~1~250~1~Teldrassil
2982~The High Wilderness~39~1~250~1~Feralas
1022~The Howling Vale~25~1~250~1~Ashenvale
9519~The Lost Chalice~23~1~250~1~Ashenvale
2821~The Mark of Quality~40~1~250~1~Feralas
2942~The Morrow Stone~42~1~250~1~Feralas
3791~The Mystery of Morrowgrain~47~1~250~1~Feathermoon Stronghold
3843~The Newest Member of the Family~38~1~250~1~Feralas
483~The Relics of Wakening~4~~250~1~Teldrassil
487~The Road to Darnassus~5~~250~1~Teldrassil
1034~The Ruins of Stardust~20~1~250~1~Ashenvale
931~The Shimmering Frond~4~1~250~1~Teldrassil
5321~The Sleeper Has Awakened~17~~250~1~Darkshore
2541~The Sleeping Druid~3~~250~1~Teldrassil
2879~The Stave of Equinex~42~1~250~1~Feralas
2741~The Super Egg-O-Matic~42~~250~1~Tanaris
2944~The Super Snapper FX~42~1~250~1~Feralas
966~The Tower of Althalaxx~13~~250~1~Darkshore
970~The Tower of Althalaxx~13~~250~1~Darkshore
973~The Tower of Althalaxx~13~~250~1~Darkshore
981~The Tower of Althalaxx~13~~250~1~Darkshore
1140~The Tower of Althalaxx~13~~250~1~Darkshore
1143~The Tower of Althalaxx~13~~250~1~Darkshore
949~The Twilight Camp~12~~250~1~Darkshore
13725~The Valiant's Challenge~77~1~250~1~Argent Tournament
13717~The Valiant's Charge~77~1~250~1~Argent Tournament
9633~The Way to Auberdine~15~1~250~1~Bloodmyst Isle
459~The Woodland Protector~1~~250~1~Shadowglen
1008~The Zoram Strand~14~1~250~1~Ashenvale
945~Therylune's Escape~10~~250~1~Darkshore
918~Timberling Seeds~4~~250~1~Teldrassil
958~Tools of the Highborne~9~~250~1~Darkshore
932~Twisted Hatred~4~~250~1~Teldrassil
3764~Un'Goro Soil~47~1~250~1~Darnassus
1438~Vahlarriel's Search~30~1~250~1~Desolace
1021~Vile Satyr! Dryads in Danger!~26~1~250~1~Ashenvale
4681~Washed Ashore~11~~250~1~Darkshore
916~Webwood Venom~3~~250~1~Shadowglen
1084~Wounded Ancients~22~1~250~1~Stonetalon Mountains
4495~A Good Friend~2~~150~1~Shadowglen
2870~Against Lord Shalzaru~40~1~150~1~Feralas
2869~Against the Hatecrest~40~1~150~1~Feralas
954~Bashal'Aran~7~~150~1~Darkshore
957~Bashal'Aran~7~~150~1~Darkshore
921~Crown of the Earth~1~~150~1~Shadowglen
934~Crown of the Earth~1~~150~1~Teldrassil
7383~Crown of the Earth~1~~150~1~Teldrassil
2970~Doling Justice~38~1~150~1~Feralas
963~For Love Eternal~11~~150~1~Darkshore
2969~Freedom for All Creatures~38~1~150~1~Feralas
4901~Guardians of the Altar~52~1~150~1~Winterspring
984~How Big a Threat?~10~~150~1~Darkshore
10752~Onward to Ashenvale~18~1~150~1~Ashenvale
1023~Raene's Cleansing~18~1~150~1~Ashenvale
1028~Raene's Cleansing~18~1~150~1~Ashenvale
1030~Raene's Cleansing~18~1~150~1~Ashenvale
950~Return to Onu~12~~150~1~Darkshore
2943~Return to Troyas~42~1~150~1~Feralas
4281~Thalanaar Delivery~40~1~150~1~Feralas
1007~The Ancient Statuette~19~1~150~1~Ashenvale
4762~The Cliffspring River~11~~150~1~Darkshore
3765~The Corruption Abroad~18~1~150~1~Stormwind City
2438~The Emerald Dreamcatcher~1~~150~1~Teldrassil
4125~The Missing Courier~40~1~150~1~Feralas
2866~The Ruins of Solarsal~40~1~150~1~Feralas
967~The Tower of Althalaxx~13~~150~1~Darkshore
4131~The Woodpaw Gnolls~40~1~150~1~Feralas
4135~The Writhing Deep~40~1~150~1~Feralas
1437~Vahlarriel's Search~30~1~150~1~Desolace
1465~Vahlarriel's Search~30~1~150~1~Desolace
3524~Washed Ashore~11~~150~1~Darkshore
993~A Lost Master~10~~75~1~Darkshore
3842~A Short Incubation~38~1~75~1~Feralas
475~A Troubling Breeze~4~1~75~1~Teldrassil
4812~As Water Cascades~12~1~75~1~Darkshore
1010~Bathran's Hair~20~1~75~1~Ashenvale
4723~Beached Sea Creature~11~1~75~1~Darkshore
4728~Beached Sea Creature~12~1~75~1~Darkshore
4730~Beached Sea Creature~12~1~75~1~Darkshore
4733~Beached Sea Creature~13~1~75~1~Darkshore
4722~Beached Sea Turtle~11~1~75~1~Darkshore
4725~Beached Sea Turtle~12~1~75~1~Darkshore
4727~Beached Sea Turtle~12~1~75~1~Darkshore
4731~Beached Sea Turtle~13~1~75~1~Darkshore
4732~Beached Sea Turtle~13~1~75~1~Darkshore
928~Crown of the Earth~1~~75~1~Shadowglen
997~Denalan's Earth~4~~75~1~Teldrassil
3118~Encrypted Sigil~1~1~75~1~Rogue
995~Escape Through Stealth~10~~75~1~Darkshore
3117~Etched Sigil~1~1~75~1~Hunter
979~Find Ranshalla~52~1~75~1~Rut'theran Village
6342~Flight to Auberdine~10~1~75~1~Darkshore
3119~Hallowed Sigil~1~1~75~1~Priest
1056~Journey to Stonetalon Peak~18~1~75~1~Ashenvale
9632~Newfound Allies~15~1~75~1~Bloodmyst Isle
1070~On Guard in Stonetalon~17~1~75~1~Ashenvale
948~Onu~12~~75~1~Darkshore
1024~Raene's Cleansing~18~1~75~1~Ashenvale
922~Rellian Greenspyre~4~~75~1~Teldrassil
2867~Return to Feathermoon Stronghold~40~1~75~1~Feralas
3116~Simple Sigil~1~1~75~1~Warrior
14035~Slow-roasted Turkey~1~1~75~1~Pilgrim's Bounty
940~Teldrassil~6~~75~1~Teldrassil
1039~The Barrens Port~25~1~75~1~Ashenvale
937~The Enchanted Glade~6~~75~1~Teldrassil
944~The Master's Glaive~12~~75~1~Darkshore
927~The Moss-twined Heart~5~~75~1~Teldrassil
4811~The Red Crystal~12~1~75~1~Darkshore
965~The Tower of Althalaxx~13~~75~1~Darkshore
458~The Woodland Protector~1~~75~1~Shadowglen
14030~They're Ravenous In Darnassus~1~1~75~1~Pilgrim's Bounty
1082~Update for Sentinel Thenysil~17~1~75~1~Stonetalon Mountains
3120~Verdant Sigil~1~1~75~1~Druid
3519~A Friend in Need~2~~25~1~Shadowglen
3130~Against the Hatecrest~40~1~25~1~Feralas
3841~An Orphan Looking For a Home~38~1~25~1~Feralas
4298~Becoming a Parent~37~1~25~1~Feralas
4508~Calm Before the Storm~50~1~25~1~Tanaris
2159~Dolanaar Delivery~1~1~25~1~Teldrassil
2940~Feralas: A History~42~1~25~1~Feralas
2939~In Search of Knowledge~42~1~25~1~Feralas
3787~Jonespyre's Request~47~~25~1~Stormwind City
3788~Jonespyre's Request~47~1~25~1~Feathermoon Stronghold
1091~Kaela's Update~17~1~25~1~Stonetalon Mountains
4581~Kayneth Stillwind~24~1~25~1~Ashenvale
6344~Nessa Shadowsong~10~1~25~1~Darnassus
1029~Raene's Cleansing~18~1~25~1~Ashenvale
1055~Raene's Cleansing~18~1~25~1~Ashenvale
6341~The Bounty of Teldrassil~10~1~25~1~Darkshore
1167~The Tower of Althalaxx~13~~25~1~Darkshore
990~Trek to Ashenvale~15~1~25~1~Ashenvale
1037~Velinde Starsong~25~1~25~1~Ashenvale
1038~Velinde's Effects~25~1~25~1~Ashenvale
13689~A Valiant Of Darnassus~77~1~10~1~Argent Tournament
3763~Assisting Arch Druid Staghelm~47~1~10~1~Darnassus
3789~Assisting Arch Druid Staghelm~47~1~10~1~Stormwind City
3790~Assisting Arch Druid Staghelm~47~1~10~1~Ironforge
10520~Assisting Arch Druid Staghelm~47~1~10~1~The Exodar
4493~March of the Silithid~50~~10~1~Darnassus
3781~Morrowgrain Research~47~1~10~1~Darnassus
2498~Return to Denalan~4~~10~1~Teldrassil
9514~Rune Covered Tablet~6~1~10~1~Azuremyst Isle
5250~Starfall~53~1~10~1~Rut'theran Village
920~Tenaron's Summons~1~~10~1~Shadowglen
6761~The New Frontier~54~1~10~1~Darnassus
2399~The Sprouted Fronds~4~~10~1~Teldrassil
2519~The Temple of the Moon~5~1~10~1~Darnassus
4761~Thundris Windweaver~11~~10~1~Darkshore
5249~To Winterspring!~53~1~10~1~Felwood
13706~Valiant Of Darnassus~77~1~10~1~Argent Tournament
13757~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13760~A Valiant's Field Training~77~1~250~2~Argent Tournament
13758~A Worthy Weapon~77~1~250~2~Argent Tournament
13855~At The Enemy's Gates~77~1~250~2~Argent Tournament
13759~The Edge Of Winter~77~1~250~2~Argent Tournament
13761~The Grand Melee~77~1~250~2~Argent Tournament
14054~Easy As Pie~1~1~150~2~Pilgrim's Bounty
7365~Staghelm's Requiem~200~1~500~5~Alterac Valley
3785~Morrowgrain Research~47~1~250~5~Darnassus
7735~Pristine Yeti Hide~40~1~250~5~Feralas
8819~Ten Commendation Signets~1~1~150~5~Reputation
8831~Ten Commendation Signets~1~1~150~5~Reputation
7801~Additional Runecloth~50~1~75~5~Darnassus
3803~Morrowgrain to Darnassus~47~1~75~5~Darnassus
3792~Morrowgrain to Feathermoon Stronghold~47~1~25~5~Feathermoon Stronghold
2750~A Bad Egg~42~~10~5~Tanaris
2748~A Fine Egg~42~~10~5~Tanaris
2747~An Extraordinary Egg~42~~10~5~Tanaris
2749~An Ordinary Egg~42~~10~5~Tanaris
7425~Staghelm's Mojo Jamboree~200~1~10~5~Alterac Valley
8811~One Commendation Signet~1~1~5~5~Reputation
8830~One Commendation Signet~1~1~5~5~Reputation
]] },
{ "Everlook", 0, 0,
[[

]], [[
5163~Are We There, Yeti?~52~~350~1~Winterspring
5121~High Chief Winterfall~52~~350~1~Winterspring
4809~Chillwind Horns~50~~250~1~Winterspring
4842~Strange Sources~51~~250~1~Winterspring
5082~Threat of the Winterfall~52~~250~1~Winterspring
5086~Toxic Horrors~52~~250~1~Winterspring
5087~Winterfall Runners~52~~250~1~Winterspring
5128~Words of the High Chief~52~~250~1~Winterspring
977~Are We There, Yeti?~52~~150~1~Winterspring
3783~Are We There, Yeti?~52~~150~1~Winterspring
5084~Falling to Corruption~52~~150~1~Winterspring
5085~Mystery Goo~52~~150~1~Winterspring
6030~Duke Nicholas Zverenhoff~50~~75~1~Winterspring
4808~Felnok Steelspring~50~~75~1~Burning Steppes
6028~The Everlook Report~50~1~75~1~Winterspring
6029~The Everlook Report~50~2~75~1~Winterspring
5123~The Final Piece~52~~75~1~Winterspring
5083~Winterfall Firewater~52~~75~1~Winterspring
9266~Making Amends~40~~500~5~Stranglethorn Vale
]] },
{ "Exodar", 1, 2,
[[

]], [[
9311~Blood Elf Spy~2~1~500~1~Ammen Vale
9759~Ending Their World~18~1~500~1~Bloodmyst Isle
9537~Show Gnomercy~5~1~500~1~Azuremyst Isle
7781~The Lord of Blackrock~60~1~500~1~Stormwind City
7782~The Lord of Blackrock~60~1~500~1~Stormwind City
9544~The Prophecy of Akida~8~1~500~1~Azuremyst Isle
9762~The Unwritten Prophecy~18~1~500~1~Bloodmyst Isle
10356~A Donation of Mageweave~40~1~350~1~The Exodar
10357~A Donation of Runecloth~50~1~350~1~The Exodar
7798~A Donation of Silk~26~1~350~1~The Exodar
7792~A Donation of Wool~12~1~350~1~The Exodar
9612~A Hearty Thanks!~5~1~350~1~Azuremyst Isle
9761~Clearing the Way~18~1~350~1~Bloodmyst Isle
9303~Inoculation~2~1~350~1~Ammen Vale
9522~Never Again!~27~1~350~1~Ashenvale
9610~Pool of Tears~38~1~350~1~Swamp of Sorrows
9283~Rescue the Survivors!~1~1~350~1~Ammen Vale
9490~The Rock Flayer Matriarch~60~1~350~1~Hellfire Peninsula
9545~The Seer's Relic~60~1~350~1~Hellfire Peninsula
9446~Tomb of the Lightbringer~55~1~350~1~Western Plaguelands
9313~Travel to Azure Watch~2~1~350~1~Azuremyst Isle
9624~A Favorite Treat~9~1~250~1~Bloodmyst Isle
9470~A Gesture of Goodwill~42~~250~1~The Hinterlands
9506~A Small Start~5~1~250~1~Azuremyst Isle
9634~Alien Predators~8~1~250~1~Bloodmyst Isle
9473~An Alternative Alternative~5~1~250~1~Azuremyst Isle
9383~An Ambitious Plan~61~1~250~1~Hellfire Peninsula
9783~An Unnatural Drought~60~~250~1~Zangarmarsh
9698~Audience with the Prophet~14~1~250~1~Bloodmyst Isle
9616~Bandits!~5~1~250~1~Azuremyst Isle
9798~Blood Elf Plans~2~1~250~1~Ammen Vale
9694~Blood Watch~10~1~250~1~Bloodmyst Isle
9799~Botanical Legwork~1~1~250~1~Ammen Vale
9629~Catch and Release~10~1~250~1~Bloodmyst Isle
9427~Cleansing the Waters~60~1~250~1~Hellfire Peninsula
9643~Constrictor Vines~14~1~250~1~Bloodmyst Isle
9569~Containing the Threat~13~1~250~1~Bloodmyst Isle
9399~Cruel Taskmasters~60~1~250~1~Hellfire Peninsula
9576~Cruelfin's Necklace~9~1~250~1~Bloodmyst Isle
9647~Culling the Flutterers~14~1~250~1~Bloodmyst Isle
10065~Cutting a Path~16~1~250~1~Bloodmyst Isle
9398~Deadly Predators~60~1~250~1~Hellfire Peninsula
9557~Deciphering the Book~13~1~250~1~Bloodmyst Isle
9666~Declaration of Power~10~1~250~1~Bloodmyst Isle
9602~Deliver Them From Evil...~5~1~250~1~Azuremyst Isle
9516~Destroy the Legion~27~1~250~1~Ashenvale
9790~Diaphanous Wings~60~~250~1~Zangarmarsh
9748~Don't Drink the Water~16~1~250~1~Bloodmyst Isle
10067~Fouled Water Spirits~16~1~250~1~Bloodmyst Isle
9777~Fulgor Spores~60~~250~1~Zangarmarsh
9579~Galaen's Fate~15~1~250~1~Bloodmyst Isle
9801~Gathering the Reagents~60~~250~1~Zangarmarsh
9294~Healing the Lake~1~1~250~1~Ammen Vale
9700~I Shoot Magic Into the Darkness~14~1~250~1~Bloodmyst Isle
9787~Idols of the Feralfen~60~~250~1~Zangarmarsh
9779~Intercepting the Message~14~1~250~1~Bloodmyst Isle
9641~Irradiated Crystal Shards~13~1~250~1~Bloodmyst Isle
9567~Know Thine Enemy~13~1~250~1~Bloodmyst Isle
9581~Learning from the Crystals~10~1~250~1~Bloodmyst Isle
9746~Limits of Physical Exhaustion~16~1~250~1~Bloodmyst Isle
9648~Mac'Aree Mushroom Menagerie~10~1~250~1~Bloodmyst Isle
9711~Matis the Cruel~15~1~250~1~Bloodmyst Isle
9463~Medicinal Purpose~4~1~250~1~Azuremyst Isle
9791~Menacing Marshfangs~60~1~250~1~Zangarmarsh
9448~Mercy for the Cursed~35~~250~1~Swamp of Sorrows
9803~Messenger to the Feralfen~60~~250~1~Zangarmarsh
9435~Missing Crystals~25~1~250~1~Hillsbrad Foothills
9456~Nightstalker Clean Up, Isle 2...~5~1~250~1~Azuremyst Isle
10066~Oh, the Tangled Webs They Weave~16~1~250~1~Bloodmyst Isle
9568~On the Offensive~13~~250~1~Bloodmyst Isle
9471~Preying on the Predators~40~1~250~1~The Hinterlands
9475~Reclaiming the Eggs~42~1~250~1~The Hinterlands
9452~Red Snapper - Very Tasty!~4~1~250~1~Azuremyst Isle
9280~Replenishing the Healing Crystals~1~1~250~1~Ammen Vale
9369~Replenishing the Healing Crystals~1~1~250~1~Ammen Vale
9606~Return to Topher Loaal~10~1~250~1~Bloodmyst Isle
9628~Salvaging the Data~10~1~250~1~Bloodmyst Isle
9667~Saving Princess Stillpine~10~1~250~1~Bloodmyst Isle
9578~Searching for Galaen~15~1~250~1~Bloodmyst Isle
9430~Sha'naar Relics~60~1~250~1~Hellfire Peninsula
9594~Signs of the Legion~10~1~250~1~Bloodmyst Isle
9305~Spare Parts~2~1~250~1~Ammen Vale
9582~Strength of One~10~1~250~1~Warrior
9580~The Bear Necessities~14~1~250~1~Bloodmyst Isle
10303~The Blood Elves~1~1~250~1~Ammen Vale
9786~The Boha'mu Ruins~60~~250~1~Zangarmarsh
9703~The Cryo-Core~15~1~250~1~Bloodmyst Isle
9782~The Dead Mire~60~~250~1~Zangarmarsh
12776~The Exodar~65~1~250~1~Special
9382~The Fate of the Clefthoof~255~~250~1~Hellfire Peninsula
9585~The Final Sample~10~1~250~1~Bloodmyst Isle
9663~The Kessel Run~10~1~250~1~Bloodmyst Isle
9474~The Mark of the Lightbringer~55~1~250~1~Western Plaguelands
9669~The Missing Expedition~16~1~250~1~Bloodmyst Isle
10047~The Path of Glory~58~1~250~1~Hellfire Peninsula
9426~The Pools of Aggonar~60~1~250~1~Hellfire Peninsula
9584~The Second Sample~10~1~250~1~Bloodmyst Isle
9740~The Sun Gate~16~1~250~1~Bloodmyst Isle
13724~The Valiant's Challenge~77~1~250~1~Argent Tournament
13716~The Valiant's Charge~77~1~250~1~Argent Tournament
9670~They're Alive! Maybe...~16~1~250~1~Bloodmyst Isle
9749~They're Alive! Maybe...~16~~250~1~Bloodmyst Isle
9781~Too Many Mouths to Feed~60~~250~1~Zangarmarsh
9531~Tree's Company~5~1~250~1~Azuremyst Isle
9780~Umbrafen Eel Filets~60~1~250~1~Zangarmarsh
9574~Victims of Corruption~10~1~250~1~Bloodmyst Isle
10302~Volatile Mutations~1~1~250~1~Ammen Vale
9646~WANTED: Deathclaw~9~1~250~1~Bloodmyst Isle
9515~Warlord Sriss'tiz~6~1~250~1~Azuremyst Isle
9622~Warn Your People~7~1~250~1~Azuremyst Isle
9293~What Must Be Done...~1~1~250~1~Ammen Vale
9827~Withered Basidium~60~1~250~1~Zangarmarsh
10355~Withered Flesh~60~~250~1~Zangarmarsh
9649~Ysera's Tears~15~1~250~1~Bloodmyst Isle
9528~A Cry For Help~6~1~150~1~Azuremyst Isle
9527~All That Remains~6~1~150~1~Azuremyst Isle
9512~Cookie's Jumbo Gumbo~5~1~150~1~Azuremyst Isle
9741~Critters of the Void~16~1~150~1~Bloodmyst Isle
9706~Galaen's Journal - The Fate of Vindicator Saruan~15~1~150~1~Bloodmyst Isle
9530~I've Got a Plant~5~1~150~1~Azuremyst Isle
9523~Precious and Fragile Things Need Special Handling~6~1~150~1~Azuremyst Isle
9513~Reclaiming the Ruins~6~1~150~1~Azuremyst Isle
9455~Strange Findings~5~1~150~1~Azuremyst Isle
9454~The Great Moongraze Hunt~4~1~150~1~Azuremyst Isle
10324~The Great Moongraze Hunt~4~1~150~1~Azuremyst Isle
9620~The Missing Survey Team~10~1~150~1~Bloodmyst Isle
9505~The Prophecy of Velen~5~1~150~1~Azuremyst Isle
9756~What We Don't Know...~18~1~150~1~Bloodmyst Isle
9603~Beds, Bandages, and Beyond~10~1~75~1~Bloodmyst Isle
9520~Diabolical Plans~27~1~75~1~Ashenvale
11440~Fire Brigade Practice~1~~75~1~Seasonal
9605~Hippogryph Master Stephanos~10~1~75~1~Bloodmyst Isle
9288~Hunter Training~1~1~75~1~Hunter
9290~Mage Training~1~1~75~1~Mage
9604~On the Wings of a Hippogryph~10~1~75~1~Bloodmyst Isle
9287~Paladin Training~1~1~75~1~Paladin
9291~Priest Training~1~1~75~1~Priest
9421~Shaman Training~1~1~75~1~Shaman
9432~Travel to Astranaar~18~1~75~1~Ashenvale
9429~Travel to Darkshire~18~1~75~1~Duskwood
10304~Vindicator Aldar~1~~75~1~Ammen Vale
9289~Warrior Training~1~~75~1~Warrior
9279~You Survived!~1~1~75~1~Ammen Vale
9533~A Helping Hand~22~1~25~1~Ashenvale
9371~Botanist Taerix~1~1~25~1~Ammen Vale
9625~Elekks Are Serious Business~10~1~25~1~Azuremyst Isle
9390~In Search of Sedai~60~1~25~1~Hellfire Peninsula
9423~Return to Obadei~60~1~25~1~Hellfire Peninsula
9559~Stillpine Hold~7~1~25~1~Azuremyst Isle
9312~The Emitter~3~1~25~1~Ammen Vale
9309~The Missing Scout~2~1~25~1~Ammen Vale
9699~Truth or Fiction~14~1~25~1~Bloodmyst Isle
9409~Urgent Delivery!~1~~25~1~Ammen Vale
9760~Vindicator's Rest~18~1~25~1~Bloodmyst Isle
9314~Word from Azure Watch~1~1~25~1~Azuremyst Isle
13690~A Valiant Of The Exodar~77~1~10~1~Argent Tournament
9543~Atonement~60~1~10~1~Hellfire Peninsula
9623~Coming of Age~10~1~10~1~Azuremyst Isle
9453~Find Acteon!~4~1~10~1~Azuremyst Isle
9668~Report to Exarch Admetius~10~1~10~1~Bloodmyst Isle
9514~Rune Covered Tablet~6~1~10~1~Azuremyst Isle
9696~Translations...~14~1~10~1~Bloodmyst Isle
13705~Valiant Of The Exodar~77~1~10~1~Argent Tournament
9693~What Argus Means to Me~10~1~10~1~Bloodmyst Isle
9753~What We Know...~18~1~10~1~Bloodmyst Isle
13752~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13755~A Valiant's Field Training~77~1~250~2~Argent Tournament
13753~A Worthy Weapon~77~1~250~2~Argent Tournament
13854~At The Enemy's Gates~77~1~250~2~Argent Tournament
13754~The Edge Of Winter~77~1~250~2~Argent Tournament
13756~The Grand Melee~77~1~250~2~Argent Tournament
10696~Ten Commendation Signets~1~1~150~5~Reputation
10700~Ten Commendation Signets~1~1~150~5~Reputation
10358~Additional Runecloth~50~1~75~5~The Exodar
10695~One Commendation Signet~1~1~5~5~Reputation
10699~One Commendation Signet~1~1~5~5~Reputation
]] },
{ "Explorers' League", 1, 0,
[[

]], [[
12973~The Brothers Bronzebeard~77~1~500~1~The Storm Peaks
13417~The Brothers Bronzebeard~77~~500~1~The Storm Peaks
11396~Bring Down Those Shields~69~1~350~1~Howling Fjord
11494~Lightning Infused Relics~68~1~350~1~Howling Fjord
11495~The Delicate Sound of Thunder~68~1~350~1~Howling Fjord
11470~There Exists No Honor Among Birds~68~1~350~1~Howling Fjord
12870~Ancient Relics~77~1~250~1~The Storm Peaks
11394~And You Thought Murlocs Smelled Bad!~69~1~250~1~Howling Fjord
11218~Danger! Explosives!~68~1~250~1~Howling Fjord
12860~Data Mining~77~1~250~1~The Storm Peaks
11468~Falcon Versus Hawk~68~1~250~1~Howling Fjord
11390~I've Got a Flying Machine!~69~1~250~1~Howling Fjord
11240~Leader of the Deranged~68~1~250~1~Howling Fjord
11349~Mastering the Runes~69~1~250~1~Howling Fjord
12872~Norgannon's Shell~77~1~250~1~The Storm Peaks
11189~One Last Time~70~~250~1~Howling Fjord
11477~Out of My Element?~68~1~250~1~Howling Fjord
12858~Pieces to the Puzzle~77~1~250~1~The Storm Peaks
11224~Send Them Packing~68~1~250~1~Howling Fjord
12855~Sniffing Out the Perpetrator~77~1~250~1~The Storm Peaks
11346~The Book of Runes~69~1~250~1~Howling Fjord
11465~The Ransacked Caravan~68~1~250~1~Howling Fjord
11348~The Rune of Command~69~1~250~1~Howling Fjord
11475~Tools to Get the Job Done~68~1~250~1~Howling Fjord
11483~We Can Rebuild It~68~1~250~1~Howling Fjord
11484~We Have the Technology~68~1~250~1~Howling Fjord
11478~Outpost Over Yonder...~68~1~25~1~Howling Fjord
11489~Iron Rune Constructs and You: Collecting Data~68~1~10~1~Howling Fjord
11485~Iron Rune Constructs and You: Rocket Jumping~68~1~10~1~Howling Fjord
11491~Iron Rune Constructs and You: The Bluff~68~1~10~1~Howling Fjord
11395~It's a Scourge Device~69~1~10~1~Howling Fjord
11175~My Daughter~69~1~10~1~Howling Fjord
11501~News From the East~68~1~10~1~Howling Fjord
11474~Problems on the High Bluff~68~1~10~1~Howling Fjord
11176~See to the Operations~69~1~10~1~Howling Fjord
12880~The Master Explorer~77~1~10~1~The Storm Peaks
11393~Where is Explorer Jaren?~69~1~10~1~Howling Fjord
11391~Steel Gate Patrol~69~1~250~2~Howling Fjord
]] },
{ "Frenzyheart Tribe", 0, 0,
[[

]], [[
12537~Lightning Definitely Strikes Twice~76~~500~1~Sholazar Basin
12534~The Sapphire Queen~76~~500~1~Sholazar Basin
12531~The Underground Menace~76~~500~1~Sholazar Basin
12530~Tormenting the Softknuckles~76~~500~1~Sholazar Basin
12536~A Rough Ride~76~~350~1~Sholazar Basin
12532~Flown the Coop!~76~~350~1~Sholazar Basin
12539~Hoofing It~76~~350~1~Sholazar Basin
12535~Mischief in the Making~76~~350~1~Sholazar Basin
12528~Playing Along~76~~350~1~Sholazar Basin
12529~The Ape Hunter's Slave~76~~350~1~Sholazar Basin
12538~The Mist Isn't Listening~76~~350~1~Sholazar Basin
12533~The Wasp Hunter's Apprentice~76~~350~1~Sholazar Basin
12703~Kartak's Rampage~76~~700~2~Sholazar Basin
12760~Secret Strength of the Frenzyheart~76~~700~2~Sholazar Basin
12759~Tools of War~76~~700~2~Sholazar Basin
12758~A Hero's Headgear~77~~500~2~Sholazar Basin
12702~Chicken Party!~76~~500~2~Sholazar Basin
12734~Rejek: First Blood~77~~500~2~Sholazar Basin
12741~Strength of the Tempest~77~~500~2~Sholazar Basin
12732~The Heartblood's Strength~77~~500~2~Sholazar Basin
]] },
{ "Frostwolf Clan", 2, 0,
[[
Ivus the Forest Lord~No fixed spawn~125~8~~63
Ivus the Forest Lord~No fixed spawn (Heroic)~125~8~~83
Commander Duffy, Commander Karl Philips, Commander Mortimer and 4 more~No fixed spawn~12~8~~61
Commander Duffy, Commander Karl Philips, Commander Mortimer and 4 more~No fixed spawn (Heroic)~12~8~~81
Stormpike Battleguard~Alterac Valley, Alliance Exit~5~7~~61
Stormpike Battleguard~Alterac Valley, Alliance Exit (Heroic)~5~7~~81
Champion Defender, Mountaineer Boombellow, Seasoned Defender and 8 more~No fixed spawn~5~7~~61
Druid of the Grove, Stormpike Ram Rider Commander, Wing Commander Ichman and 2 more~No fixed spawn~5~8~~60
Champion Defender, Mountaineer Boombellow, Seasoned Defender and 8 more~No fixed spawn (Heroic)~5~7~~81
Druid of the Grove, Stormpike Ram Rider Commander, Wing Commander Ichman and 2 more~No fixed spawn (Heroic)~5~8~~81
Jonivera Farmountain~No fixed spawn~1~7~~55
Jonivera Farmountain~No fixed spawn (Heroic)~1~7~~80
]], [[
7166~Legendary Heroes~51~2~500~1~Alterac Valley
7142~The Battle for Alterac~51~2~500~1~Alterac Valley
7167~The Eye of Command~51~2~500~1~Alterac Valley
7165~Earned Reverence~51~~350~1~Alterac Valley
7281~Brotherly Love~51~2~250~1~Alterac Valley
7124~Capture a Mine~51~2~250~1~Alterac Valley
7224~Enemy Booty~51~2~250~1~Alterac Valley
7164~Honored Amongst the Clan~51~2~250~1~Alterac Valley
7241~In Defense of Frostwolf~51~2~250~1~Alterac Valley
7161~Proving Grounds~51~~250~1~Alterac Valley
7163~Rise and Be Recognized~51~2~250~1~Alterac Valley
7101~Towers and Bunkers~51~2~250~1~Alterac Valley
8272~Hero of the Frostwolf~51~~10~1~Alterac Valley
7123~Speak with our Quartermaster~51~2~10~1~Alterac Valley
7362~Ally of the Tauren~200~2~500~5~Alterac Valley
7361~Favor Amongst the Darkspear~200~2~500~5~Alterac Valley
7363~The Human Condition~200~2~500~5~Alterac Valley
7401~Wanted: DWARVES!~200~2~500~5~Alterac Valley
8369~Invaders of Alterac Valley~51~2~350~5~Alterac Valley
7368~Defusing the Threat~51~2~250~5~Alterac Valley
7302~Fallen Sky Lords~51~2~250~5~Alterac Valley
8387~Invaders of Alterac Valley~51~2~250~5~Alterac Valley
7082~The Graveyards of Alterac~51~2~250~5~Alterac Valley
6847~Master Ryson's All Seeing Eye~51~2~150~5~Alterac Valley
6861~Zinfizzlex's Portable Shredder Unit~51~2~25~5~Alterac Valley
6901~Launch the Attack!~1~2~10~5~Alterac Valley
]] },
{ "Gadgetzan", 0, 0,
[[
Andre Firebeard~Tanaris, Pirate~25~6~~45
Caliph Scorpidsting~Tanaris, Pirate~15~5~~46
Wastewander Scofflaw~No fixed spawn~5~4~~45
Wastewander Assassin, Wastewander Bandit, Wastewander Rogue and 2 more~Tanaris~5~4~~45
Southsea Dock Worker, Southsea Freebooter, Southsea Pirate and 1 more~Tanaris, Pirate~5~6~~45
]], [[
8586~Dirge's Kickin' Chimaerok Chops~60~~500~1~Tanaris
2768~Divino-matic Rod~40~~500~1~Zul'Farrak
2865~Scarab Shells~40~~500~1~Zul'Farrak
8585~The Isle of Dread!~60~~500~1~Tanaris
4450~Ledger from Tanaris~43~~350~1~Searing Gorge
32~Rise of the Silithid~39~2~350~1~Tanaris
162~Rise of the Silithid~39~1~350~1~Tanaris
2876~Ship Schedules~40~~350~1~Tanaris
2781~WANTED: Caliph Scorpidsting~38~~350~1~Tanaris
4496~Bungle in the Jungle~50~~250~1~Tanaris
11217~Catch a Dragon by the Tail~37~~250~1~Dustwallow Marsh
11174~Corrosion Prevention~35~~250~1~Dustwallow Marsh
3161~Gahz'ridian~43~~250~1~Tanaris
1691~More Wastewander Justice~40~~250~1~Tanaris
8365~Pirate Hats Ahoy!~40~~250~1~Tanaris
11207~Secure the Cargo!~35~~250~1~Dustwallow Marsh
8366~Southsea Shakedown~40~~250~1~Tanaris
2641~Sprinkle's Secret Ingredient~44~~250~1~Tanaris
4504~Super Sticky~48~~250~1~Tanaris
5863~The Dunemaul Compound~44~~250~1~Tanaris
10~The Scrimshank Redemption~39~~250~1~Tanaris
2605~The Thirsty Goblin~44~~250~1~Tanaris
3362~Thistleshrub Valley~45~~250~1~Tanaris
2875~WANTED: Andre Firebeard~38~~250~1~Tanaris
11184~WANTED: Goreclaw the Ravenous~35~~250~1~Dustwallow Marsh
1690~Wastewander Justice~40~~250~1~Tanaris
992~Gadgetzan Water Survey~38~~150~1~Tanaris
82~Noxious Lair Investigation~39~~150~1~Tanaris
379~Slake That Thirst~38~2~150~1~Tanaris
1707~Water Pouch Bounty~40~~150~1~Tanaris
2661~Delivery for Marin~44~~25~1~Tanaris
1188~Safety First~29~~25~1~Thousand Needles
2864~Tran'rek~40~~25~1~Zul'Farrak
11208~Delivery for Drazzit~35~~10~1~Dustwallow Marsh
11211~Help for Mudsprocket~38~~10~1~Dustwallow Marsh
110~Insect Part Analysis~39~~10~1~Tanaris
113~Insect Part Analysis~39~~10~1~Tanaris
11172~The Zeppelin Crash~35~~10~1~Dustwallow Marsh
9268~War at Sea~40~~500~5~Tanaris
1878~Water Pouch Bounty~40~~10~5~Tanaris
]] },
{ "Gelkis Clan Centaur", 0, 0,
[[
Khan Jehn~Desolace, Mannoroc Coven~25~6~~37
Magram Marauder, Magram Mauler, Magram Stormer and 2 more~Desolace~20~6~~36
Magram Bonepaw, Magram Outrunner, Magram Pack Runner and 1 more~Desolace, Magram Village~20~6~~38
Warug's Bodyguard~Desolace, Magram Village~5~6~~36
]], [[
1368~Gelkis Alliance~30~2~250~1~Desolace
1382~Strange Alliance~30~1~250~1~Desolace
]] },
{ "Gnomeregan Exiles", 1, 2,
[[

]], [[
2200~Back to Uldaman~37~1~500~1~Uldaman
2930~Data Rescue~25~1~500~1~Gnomeregan
2924~Essential Artificials~24~1~500~1~Gnomeregan
2926~Gnogaine~20~1~500~1~Gnomeregan
2928~Gyrodrillmatic Excavationators~20~1~500~1~Gnomeregan
4263~Incendius!~48~1~500~1~Blackrock Depths
2361~Restoring the Necklace~37~1~500~1~Uldaman
2929~The Grand Betrayal~25~1~500~1~Gnomeregan
7781~The Lord of Blackrock~60~1~500~1~Stormwind City
7782~The Lord of Blackrock~60~1~500~1~Stormwind City
218~The Stolen Journal~1~1~500~1~Coldridge Valley
2040~Underground Assault~15~1~500~1~The Deadmines
7809~A Donation of Mageweave~40~1~350~1~Ironforge
7811~A Donation of Runecloth~50~1~350~1~Ironforge
7808~A Donation of Silk~26~1~350~1~Ironforge
7807~A Donation of Wool~12~1~350~1~Ironforge
4512~A Little Slime Goes a Long Way~48~1~350~1~Ironforge
4513~A Little Slime Goes a Long Way~48~1~350~1~Ironforge
1001~Buzzbox 411~7~~350~1~Darkshore
1079~Covert Ops - Alpha~17~1~350~1~Stonetalon Mountains
1080~Covert Ops - Beta~17~1~350~1~Stonetalon Mountains
320~Return to Bellowfiz~2~1~350~1~Dun Morogh
6392~Return to Brock~10~1~350~1~Loch Modan
2922~Save Techbot's Brain!~20~1~350~1~Gnomeregan
317~Stocking Jetsteam~2~1~350~1~Dun Morogh
1071~A Gnome's Respite~17~1~250~1~Stonetalon Mountains
170~A New Threat~1~1~250~1~Coldridge Valley
3361~A Refugee's Quandary~3~1~250~1~Coldridge Valley
5541~Ammo for Rumbleshot~5~1~250~1~Dun Morogh
9549~Artifacts of the Blacksilt~13~1~250~1~Bloodmyst Isle
384~Beer Basted Boar Ribs~5~1~250~1~Cooking
1599~Beginnings~1~1~250~1~Warlock
2038~Bingles' Missing Supplies~12~1~250~1~Loch Modan
3365~Bring Back the Mug~4~1~250~1~Coldridge Valley
1002~Buzzbox 323~7~~250~1~Darkshore
1003~Buzzbox 525~7~~250~1~Darkshore
983~Buzzbox 827~7~~250~1~Darkshore
1076~Devils in Westfall~17~1~250~1~Stonetalon Mountains
179~Dwarven Outfitters~1~1~250~1~Coldridge Valley
1580~Electropellers~10~1~250~1~Fishing
2948~Gnome Improvement~28~1~250~1~Ironforge
1073~Ineptitude + Chemicals = Fun~17~1~250~1~Stonetalon Mountains
12809~Ironforge~65~1~250~1~Special
412~Operation Recombobulation~7~1~250~1~Dun Morogh
4262~Overmaster Pyron~48~1~250~1~Blackrock Mountain
9548~Pilfered Equipment~13~1~250~1~Bloodmyst Isle
314~Protecting the Herd~6~1~250~1~Dun Morogh
1078~Retrieval for Mauren~17~1~250~1~Stonetalon Mountains
311~Return to Marleth~2~1~250~1~Dun Morogh
183~The Boar Hunter~1~1~250~1~Coldridge Valley
1179~The Brassbolts Brothers~28~1~250~1~Thousand Needles
313~The Grizzled Den~4~1~250~1~Dun Morogh
315~The Perfect Stout~5~1~250~1~Dun Morogh
182~The Troll Cave~1~1~250~1~Coldridge Valley
13723~The Valiant's Challenge~77~1~250~1~Argent Tournament
13715~The Valiant's Charge~77~1~250~1~Argent Tournament
312~Tundra MacGrann's Stolen Stash~7~1~250~1~Dun Morogh
319~A Favor for Evershine~2~1~150~1~Dun Morogh
417~A Pilot's Revenge~8~1~150~1~Dun Morogh
233~Coldridge Valley Mail Delivery~1~1~150~1~Coldridge Valley
234~Coldridge Valley Mail Delivery~1~1~150~1~Coldridge Valley
287~Frostmane Hold~7~1~150~1~Dun Morogh
2199~Lore for a Price~37~1~150~1~Uldaman
282~Senir's Observations~1~~150~1~Coldridge Valley
420~Senir's Observations~1~1~150~1~Coldridge Valley
414~Stout to Kadrell~8~1~150~1~Dun Morogh
433~The Public Servant~6~1~150~1~Dun Morogh
432~Those Blasted Troggs!~5~1~150~1~Dun Morogh
1075~A Scroll from Mauren~17~1~75~1~Stonetalon Mountains
1072~An Old Colleague~17~1~75~1~Stonetalon Mountains
3113~Encrypted Memorandum~1~1~75~1~Rogue
1579~Gaffer Jacks~10~1~75~1~Fishing
3114~Glyphic Memorandum~1~1~75~1~Mage
1074~Ineptitude + Chemicals = Fun~17~1~75~1~Stonetalon Mountains
6391~Ride to Ironforge~10~1~75~1~Loch Modan
3364~Scalding Mornbrew Delivery~4~1~75~1~Coldridge Valley
413~Shimmer Stout~8~1~75~1~Dun Morogh
3112~Simple Memorandum~1~1~75~1~Warrior
1077~Special Delivery for Gaxim~17~1~75~1~Stonetalon Mountains
3115~Tainted Memorandum~1~1~75~1~Warlock
419~The Lost Pilot~8~1~75~1~Dun Morogh
291~The Reports~1~1~75~1~Dun Morogh
310~Bitter Rivals~2~1~25~1~Dun Morogh
318~Evershine~2~1~25~1~Dun Morogh
2039~Find Bingles~12~1~25~1~Ironforge
6388~Gryth Thurden~10~1~25~1~Loch Modan
6387~Honor Students~10~1~25~1~Loch Modan
2925~Klockmort's Essentials~24~1~25~1~Gnomeregan
1085~On Guard in Stonetalon~17~1~25~1~Ashenvale
2041~Speak with Shoni~15~1~25~1~Ironforge
2160~Supplies to Tannok~1~1~25~1~Dun Morogh
2923~Tinkmaster Overspark~20~1~25~1~Gnomeregan
400~Tools for Steelgrill~2~1~25~1~Dun Morogh
13688~A Valiant Of Gnomeregan~77~1~10~1~Argent Tournament
2931~Castpipe's Task~25~1~10~1~Gnomeregan
415~Rejold's New Brew~8~1~10~1~Dun Morogh
2927~The Day After~20~1~10~1~Gnomeregan
13704~Valiant Of Gnomeregan~77~1~10~1~Argent Tournament
13746~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13749~A Valiant's Field Training~77~1~250~2~Argent Tournament
13747~A Worthy Weapon~77~1~250~2~Argent Tournament
13852~At The Enemy's Gates~77~1~250~2~Argent Tournament
13748~The Edge Of Winter~77~1~250~2~Argent Tournament
13750~The Grand Melee~77~1~250~2~Argent Tournament
7364~Gnomeregan Bounty~200~1~500~5~Alterac Valley
8820~Ten Commendation Signets~1~1~150~5~Reputation
8839~Ten Commendation Signets~1~1~150~5~Reputation
7812~Additional Runecloth~50~1~75~5~Ironforge
7424~What the Hoof?~200~1~10~5~Alterac Valley
8812~One Commendation Signet~1~1~5~5~Reputation
8838~One Commendation Signet~1~1~5~5~Reputation
]] },
{ "Honor Hold", 1, 0,
[[
Omor the Unscarred, Vazruden the Herald, Watchkeeper Gargolmar~Hellfire Ramparts (Heroic)~250~8~1~72
Nazan~No fixed spawn (Heroic)~250~8~1~72
Broggok, Keli'dan the Breaker, The Maker~The Blood Furnace (Heroic)~250~8~1~72
Blood Guard Porung~The Shattered Halls~250~8~1~72
Grand Warlock Nethekurse, Shattered Hand Blood Guard, Warbringer O'mrogg and 1 more~The Shattered Halls (Heroic)~250~8~1~72
Grand Warlock Nethekurse, Warbringer O'mrogg, Warchief Kargath Bladefist~The Shattered Halls~120~8~1~72
Omor the Unscarred, Watchkeeper Gargolmar~Hellfire Ramparts~50~5~1~62
Nazan, Vazruden~No fixed spawn~50~5~1~62
Broggok, Keli'dan the Breaker, The Maker~The Blood Furnace~50~5~1~63
Shattered Hand Executioner~The Shattered Halls~50~8~1~70
Shattered Hand Centurion~The Shattered Halls (Heroic)~30~8~1~71
Shattered Hand Acolyte, Shattered Hand Captain, Shattered Hand Grunt and 3 more~Hellfire Peninsula~25~4~1~63
Vazruden the Herald~Hellfire Ramparts~25~5~1~62
Shattered Hand Blood Guard, Shattered Hand Centurion~The Shattered Halls~24~8~1~71
Bleeding Hollow Archer, Bleeding Hollow Darkcaster, Bleeding Hollow Scryer and 6 more~Hellfire Ramparts (Heroic)~15~8~1~71
Fel Orc Neophyte, Hellfire Sentry, Seductress~No fixed spawn (Heroic)~15~8~1~71
Felguard Brute, Laughing Skull Enforcer, Laughing Skull Legionnaire and 8 more~The Blood Furnace (Heroic)~15~8~1~71
Shadowmoon Acolyte, Shadowmoon Darkcaster, Shattered Hand Archer and 10 more~The Shattered Halls (Heroic)~15~8~1~71
Shadowmoon Acolyte, Shadowmoon Darkcaster, Shattered Hand Archer and 10 more~The Shattered Halls~12~8~1~71
Shattered Hand Warhound~Hellfire Ramparts (Heroic)~7~8~1~69
Bleeding Hollow Necrolyte, Shattered Hand Berserker~Hellfire Peninsula~5~4~1~62
Bleeding Hollow Archer, Bleeding Hollow Darkcaster, Bleeding Hollow Scryer and 6 more~Hellfire Ramparts~5~5~1~61
Captain Boneshatter, Drisella, Korag Proudmane and 1 more~No fixed spawn~5~8~1~60
Fel Orc Neophyte, Hellfire Sentry~No fixed spawn~5~5~1~62
Felguard Brute, Laughing Skull Enforcer, Laughing Skull Legionnaire and 8 more~The Blood Furnace~5~5~1~62
Orc Captive~The Blood Furnace~5~6~1~61
Captain Alina, Private Jacint, Randy Whizzlesprocket~The Shattered Halls~5~8~1~60
Shattered Hand Warhound~Hellfire Ramparts~3~5~1~59
Heathen Guard, Hellfire Familiar, Reaver Guard and 1 more~No fixed spawn (Heroic)~3~8~1~70
Hellfire Imp~The Blood Furnace (Heroic)~3~8~1~70
Fel Orc Convert, Rabid Warhound, Shattered Hand Assassin and 1 more~The Shattered Halls (Heroic)~3~8~1~71
Heathen Guard, Reaver Guard, Sharpshooter Guard~No fixed spawn~2~8~1~69
Fiendish Hound~No fixed spawn (Heroic)~2~8~1~72
Fel Orc Convert, Rabid Warhound, Shattered Hand Assassin and 1 more~The Shattered Halls~2~8~1~71
Felhound Manastalker~No fixed spawn~1~6~1~61
Fiendish Hound, Hellfire Familiar, Seductress~No fixed spawn~1~5~1~61
Felguard Annihilator~The Blood Furnace~1~6~1~62
Hellfire Imp~The Blood Furnace~1~5~1~61
]], [[
10937~Drill the Drillmaster~58~1~1000~1~Hellfire Peninsula
11002~The Fall of Magtheridon~70~1~1000~1~Hellfire Peninsula
9524~Imprisoned in the Citadel~67~~500~1~Hellfire Citadel
10149~Mission: End All, Be All~255~~500~1~Hellfire Peninsula
10400~Overlord~58~1~500~1~Hellfire Peninsula
9492~Turning the Tide~67~1~500~1~Hellfire Citadel
10084~Assault on Mageddon~255~~350~1~Hellfire Peninsula
9607~Heart of Rage~59~1~350~1~Hellfire Citadel
10764~Hotter than Hell~68~1~350~1~Hellfire Peninsula
10147~Mission: Kill the Messenger~255~~350~1~Hellfire Peninsula
10146~Mission: The Murketh and Shaadraz Gateways~58~1~350~1~Hellfire Peninsula
9589~The Blood is Life~59~1~350~1~Hellfire Citadel
9575~Weaken the Ramparts~59~1~350~1~Hellfire Citadel
9355~A Job for an Intelligent Man~58~1~250~1~Hellfire Peninsula
10058~An Old Gift~58~1~250~1~Hellfire Peninsula
10288~Arrival in Outland~58~1~250~1~Hellfire Peninsula
10056~Bleeding Hollow Supplies~58~~250~1~Hellfire Peninsula
10484~Cursed Talismans~58~1~250~1~Hellfire Peninsula
9587~Dark Tidings~59~1~250~1~Hellfire Peninsula
10053~Dealing with Zeth'Gor~58~~250~1~Hellfire Peninsula
10139~Dispatching the Commander~0~1~250~1~Hellfire Peninsula
10144~Disrupt Their Reinforcements~58~1~250~1~Hellfire Peninsula
10394~Disruption - Forge Camp: Mageddon~58~1~250~1~Hellfire Peninsula
10763~Dumphry's Request~68~1~250~1~Hellfire Peninsula
10396~Enemy of my Enemy...~58~1~250~1~Hellfire Peninsula
10754~Entry Into the Citadel~68~1~250~1~Hellfire Peninsula
9494~Fel Embers~67~1~250~1~Hellfire Citadel
10482~Fel Orc Scavengers~58~1~250~1~Hellfire Peninsula
10909~Fel Spirits~58~1~250~1~Hellfire Peninsula
10080~Forge Camps of the Legion~255~~250~1~Hellfire Peninsula
9563~Gaining Mirren's Trust~60~1~250~1~Hellfire Peninsula
10054~Impending Doom~58~~250~1~Hellfire Peninsula
10397~Invasion Point: Annihilator~58~1~250~1~Hellfire Peninsula
10140~Journey to Honor Hold~58~1~250~1~Hellfire Peninsula
10078~Laying Waste to the Unwanted~58~1~250~1~Hellfire Peninsula
10057~Looking to the Leadership~58~1~250~1~Hellfire Peninsula
10163~Mission: The Abyssal Shelf~58~1~250~1~Hellfire Peninsula
10131~Planning the Escape~58~~250~1~Hellfire Peninsula
9493~Pride of the Fel Horde~66~1~250~1~Hellfire Citadel
10137~Provoking the Warboss~58~~250~1~Hellfire Peninsula
9385~Rampaging Ravagers~60~1~250~1~Hellfire Peninsula
10398~Return to Honor Hold~255~~250~1~Hellfire Peninsula
10558~Revered Among Honor Hold~68~~250~1~Hellfire Citadel
10128~Saving Private Imarion~58~~250~1~Hellfire Peninsula
9417~The Arakkoa Threat~60~1~250~1~Hellfire Peninsula
10122~The Citadel's Reach~58~~250~1~Hellfire Peninsula
10395~The Dark Missive~58~1~250~1~Hellfire Peninsula
10935~The Exorcism of Colonel Jules~58~1~250~1~Hellfire Peninsula
9420~The Finest Down~60~1~250~1~Hellfire Peninsula
10399~The Heart of Darkness~58~1~250~1~Hellfire Peninsula
10141~The Legion Reborn~58~1~250~1~Hellfire Peninsula
10099~The Mastermind~58~1~250~1~Hellfire Peninsula
10142~The Path of Anguish~58~1~250~1~Hellfire Peninsula
10130~The Western Flank~58~~250~1~Hellfire Peninsula
10119~Through the Dark Portal~58~1~250~1~Hellfire Peninsula
10138~Under Whose Orders?~58~~250~1~Hellfire Peninsula
10050~Unyielding Souls~58~1~250~1~Hellfire Peninsula
10126~Warboss Nekrogg's Orders~58~~250~1~Hellfire Peninsula
10485~Warlord of the Bleeding Hollow~58~1~250~1~Hellfire Peninsula
10055~Waste Not, Want Not~58~1~250~1~Hellfire Peninsula
10079~When This Mine's a-Rockin'~58~1~250~1~Hellfire Peninsula
10895~Zeth'Gor Must Burn!~58~1~250~1~Hellfire Peninsula
13408~Hellfire Fortifications~55~1~150~1~Hellfire Peninsula
13410~Hellfire Fortifications~55~1~150~1~Hellfire Peninsula
10916~Digging for Prayer Beads~58~1~75~1~Hellfire Peninsula
10382~Go to the Front~58~1~25~1~Hellfire Peninsula
10762~Grand Master Dumphry~68~1~25~1~Hellfire Peninsula
10483~Ill Omens~58~1~25~1~Hellfire Peninsula
10143~Expedition Point~58~1~10~1~Hellfire Peninsula
9408~Forgotten Heroes~55~~10~1~Hellfire Peninsula
10148~Mission: Be the Messenger~255~~10~1~Hellfire Peninsula
11363~Wanted: Bladefist's Seal~70~~350~2~Hellfire Citadel
11362~Wanted: Keli'dan's Feathered Stave~70~~350~2~Hellfire Citadel
11354~Wanted: Nazan's Riding Crop~70~~350~2~Hellfire Citadel
11364~Wanted: Shattered Hand Centurions~70~~250~2~Hellfire Citadel
10106~Hellfire Fortifications~55~1~150~2~Hellfire Peninsula
]] },
{ "Horde Expedition", 2, 0,
[[
Cyanigosa~No fixed spawn (Heroic)~357.5~8~2~82
Drakos the Interrogator, Ley-Guardian Eregos, Mage-Lord Urom and 1 more~The Oculus (Heroic)~357.5~8~2~82
Erekem, Ichoron, Lavanthor and 3 more~Violet Hold (Heroic)~357.5~8~2~82
Amanitar~Ahn'kahet: The Old Kingdom~325~8~2~81
Amanitar, Elder Nadox, Herald Volazj and 2 more~Ahn'kahet: The Old Kingdom (Heroic)~325~8~2~82
Anub'arak, Hadronox, Krik'thir the Gatewatcher~Azjol-Nerub (Heroic)~325~8~2~82
King Dred, Novos the Summoner, The Prophet Tharon'ja and 1 more~Drak'Tharon Keep (Heroic)~325~8~2~82
Drakkari Colossus~Gundrak~325~8~2~78
Drakkari Colossus, Gal'darah, Moorabi and 1 more~Gundrak (Heroic)~325~8~2~82
General Bjarngrim, Ionar, Loken and 1 more~Halls of Lightning (Heroic)~325~8~2~82
Falric, Marwyn, The Lich King~Halls of Reflection~325~8~2~83
Falric, Marwyn~Halls of Reflection (Heroic)~325~8~2~82
Krystallus, Maiden of Grief, Sjonnir The Ironshaper~Halls of Stone (Heroic)~325~8~2~82
Infinite Corruptor, Scourgelord Tyrannus~No fixed spawn~325~8~2~82
Chrono-Lord Epoch, Drakkari Elemental, Mal'Ganis and 4 more~No fixed spawn (Heroic)~325~8~2~82
Ick~Pit of Saron~325~8~2~82
Ick~Pit of Saron (Heroic)~325~8~2~82
Bronjahm, Devourer of Souls~The Forge of Souls~325~8~2~82
Bronjahm, Devourer of Souls~The Forge of Souls (Heroic)~325~8~2~82
Alliance Commander~The Nexus~325~8~1~71
Anomalus, Grand Magus Telestra, Keristrasza and 1 more~The Nexus (Heroic)~325~8~2~82
Commander Stoutbeard~The Nexus (Heroic)~325~8~1~82
Dalronn the Controller, Ingvar the Plunderer, Prince Keleseth and 1 more~Utgarde Keep (Heroic)~325~8~2~81
Gortok Palehoof, King Ymiron, Skadi the Ruthless~Utgarde Pinnacle (Heroic)~325~8~2~82
General Bjarngrim, Ionar, Loken and 1 more~Halls of Lightning~65~8~2~81
Chrono-Lord Epoch, Mal'Ganis, Meathook and 2 more~No fixed spawn~65~8~2~82
Drakos the Interrogator, Ley-Guardian Eregos, Mage-Lord Urom and 1 more~The Oculus~65~8~2~81
Gortok Palehoof, King Ymiron, Skadi the Ruthless~Utgarde Pinnacle~65~8~2~82
Ahn'kahar Watcher, Bonegrinder, Forgotten One and 1 more~Ahn'kahet: The Old Kingdom (Heroic)~39~8~2~81
Anub'ar Prime Guard, Watcher Gashra, Watcher Narjil and 1 more~Azjol-Nerub (Heroic)~39~8~2~81
Wretched Belcher~Drak'Tharon Keep (Heroic)~39~8~2~81
Stormforged Construct, Stormforged Giant, Stormforged Mender~Halls of Lightning (Heroic)~39~8~2~81
Anub'ar Crusher, Portal Guardian, Portal Keeper~No fixed spawn (Heroic)~39~8~2~81
Bile Golem, Patchwork Construct~The Culling of Stratholme (Heroic)~39~8~2~81
Azure Warder, Crystalline Protector~The Nexus (Heroic)~39~8~2~81
Enslaved Proto-Drake~Utgarde Keep (Heroic)~39~8~2~81
Scourge Hulk~Utgarde Pinnacle (Heroic)~39~8~2~81
Azure Ring Captain, Greater Ley-Whelp~No fixed spawn~32.5~8~2~80
Greater Ley-Whelp~No fixed spawn (Heroic)~32.5~8~2~80
Azure Stalker~No fixed spawn~23.4~8~2~75
Azure Captain, Azure Raider, Azure Sorceror and 9 more~No fixed spawn (Heroic)~23.4~8~2~81
Azure Inquisitor, Azure Spellbinder, Centrifuge Construct and 2 more~The Oculus (Heroic)~23.4~8~2~81
Erekem Guard~Violet Hold (Heroic)~23.4~8~2~80
Ahn'kahar Slasher, Ahn'kahar Spell Flinger, Ahn'kahar Web Winder and 10 more~Ahn'kahet: The Old Kingdom (Heroic)~19.5~8~2~81
Anub'ar Shadowcaster, Anub'ar Skirmisher, Anub'ar Warrior and 1 more~Azjol-Nerub (Heroic)~19.5~8~2~81
Darkweb Recluse, Drakkari Commander, Drakkari Guardian and 12 more~Drak'Tharon Keep (Heroic)~19.5~8~2~81
Drakkari Earthshaker, Drakkari Fire Weaver, Drakkari God Hunter and 7 more~Gundrak (Heroic)~19.5~8~2~81
Blistering Steamrager, Hardened Steel Berserker, Hardened Steel Reaver and 10 more~Halls of Lightning (Heroic)~19.5~8~2~81
Ghostly Priest, Shadowy Mercenary, Spectral Footman and 2 more~Halls of Reflection~19.5~8~2~80
Ghostly Priest, Shadowy Mercenary, Spectral Footman and 1 more~Halls of Reflection (Heroic)~19.5~8~2~80
Dark Rune Controller, Dark Rune Elementalist, Dark Rune Giant and 7 more~Halls of Stone (Heroic)~19.5~8~2~81
Corrupted Soul Fragment, Ghoul Minion, Lumbering Abomination and 11 more~No fixed spawn~19.5~8~2~80
Ahn'kahar Guardian, Anub'ar Guardian, Anub'ar Venomancer and 28 more~No fixed spawn (Heroic)~19.5~8~2~82
Deathwhisper Necrolyte, Deathwhisper Shadowcaster, Deathwhisper Torturer and 13 more~Pit of Saron~19.5~8~2~82
Deathwhisper Necrolyte, Deathwhisper Shadowcaster, Deathwhisper Torturer and 11 more~Pit of Saron (Heroic)~19.5~8~2~82
Crypt Fiend, Devouring Ghoul, Enraging Ghoul~The Culling of Stratholme (Heroic)~19.5~8~2~80
Soul Horror, Soulguard Adept, Soulguard Bonecaster and 4 more~The Forge of Souls~19.5~8~2~80
Soul Horror, Soulguard Adept, Soulguard Bonecaster and 4 more~The Forge of Souls (Heroic)~19.5~8~2~80
Alliance Berserker, Alliance Cleric, Alliance Ranger~The Nexus (Heroic)~19.5~8~1~80
Azure Enforcer, Azure Magus, Azure Scale-Binder and 8 more~The Nexus (Heroic)~19.5~8~2~81
Dragonflayer Bonecrusher, Dragonflayer Forge Master, Dragonflayer Heartsplitter and 9 more~Utgarde Keep (Heroic)~19.5~8~2~81
Bloodthirsty Tundra Wolf, Dragonflayer Deathseeker, Dragonflayer Fanatic and 10 more~Utgarde Pinnacle (Heroic)~19.5~8~2~82
Stormforged Construct, Stormforged Giant, Stormforged Mender~Halls of Lightning~13~8~2~80
Bile Golem, Patchwork Construct~The Culling of Stratholme~13~8~2~81
Scourge Hulk~Utgarde Pinnacle~13~8~2~80
Blistering Steamrager, Hardened Steel Berserker, Hardened Steel Reaver and 10 more~Halls of Lightning~6.5~8~2~80
Dark Necromancer, Infinite Adversary, Infinite Agent and 16 more~No fixed spawn~6.5~8~2~81
Snowflake~No fixed spawn (Heroic)~6.5~8~2~81
Crypt Fiend, Devouring Ghoul, Enraging Ghoul~The Culling of Stratholme~6.5~8~2~80
Azure Inquisitor, Azure Spellbinder, Centrifuge Construct and 2 more~The Oculus~6.5~8~2~80
Bloodthirsty Tundra Wolf, Dragonflayer Deathseeker, Dragonflayer Fanatic and 10 more~Utgarde Pinnacle~6.5~8~2~80
Ahn'kahar Swarmer, Plundering Geist~Ahn'kahet: The Old Kingdom (Heroic)~2.6~8~2~80
Skittering Swarmer~Azjol-Nerub~2.6~8~2~72
Anub'ar Brood Keeper~Azjol-Nerub (Heroic)~2.6~8~2~81
Drakkari Bat~Drak'Tharon Keep (Heroic)~2.6~8~2~80
Drakkari Frenzy, Drakkari Inciter~Gundrak (Heroic)~2.6~8~2~81
Cyclone, Slag~Halls of Lightning (Heroic)~2.6~8~2~81
Crystalline Shardling~Halls of Stone (Heroic)~2.6~8~2~80
Anub'ar Crypt Fiend, Crystalline Tangler~No fixed spawn~2.6~8~2~80
Ahn'kahar Swarmer , Animated Bones, Anub'ar Assassin and 30 more~No fixed spawn (Heroic)~2.6~8~2~82
Acolyte, Risen Zombie~The Culling of Stratholme (Heroic)~2.6~8~2~80
Crazed Mana-Wraith, Crystalline Frayer~The Nexus (Heroic)~2.6~8~2~80
Frenzied Geist, Savage Worg, Tunneling Ghoul~Utgarde Keep (Heroic)~2.6~8~2~81
Dragonflayer Spectator, Mindless Servant~Utgarde Pinnacle (Heroic)~2.6~8~2~81
Cyclone, Slag~Halls of Lightning~1.3~8~2~80
Molten Golem, Ymirjar Harpooner, Ymirjar Warrior and 1 more~No fixed spawn~1.3~8~2~80
Acolyte, Risen Zombie~The Culling of Stratholme~1.3~8~2~80
Azure Ley-Whelp, Azure Ring Guardian~The Oculus~1.3~8~2~80
Azure Ley-Whelp, Azure Ring Guardian~The Oculus (Heroic)~1.3~8~2~81
]], [[
11272~A Score to Settle~68~2~500~1~Utgarde Keep
12069~Return of the High Chief~71~2~500~1~Dragonblight
12481~Adding Injury to Insult~68~2~350~1~Howling Fjord
11241~Trail of Fire~68~2~350~1~Howling Fjord
12090~Wanted: Gigantaur~71~2~350~1~Dragonblight
11282~A Lesson in Fear~68~2~250~1~Howling Fjord
12176~A Minor Substitution~73~2~250~1~Grizzly Hills
12064~Chains of the Anub'ar~71~2~250~1~Dragonblight
12175~Gray Worg Hides~73~2~250~1~Grizzly Hills
11309~Parts for the Job~68~2~250~1~Howling Fjord
11639~Revenge Upon Magmoth~69~2~250~1~Borean Tundra
11424~Shield Hill~68~2~250~1~Howling Fjord
12096~Strengthen the Ancients~71~2~250~1~Dragonblight
11423~The Enemy's Legacy~70~2~250~1~Howling Fjord
11167~The New Plague~68~2~250~1~Howling Fjord
11310~Warning: Some Assembly Required~68~2~250~1~Howling Fjord
11230~Ambushed!~68~2~150~1~Howling Fjord
11285~Baleheim Must Burn!~68~2~150~1~Howling Fjord
11253~Sniff Out the Enemy~68~2~150~1~Howling Fjord
12063~Strength of Icemist~71~2~150~1~Dragonblight
12041~The Lost Empire~71~2~150~1~Dragonblight
12178~Delivery to Krenna~73~2~75~1~Grizzly Hills
12177~Jun'ik's Coverup~73~2~75~1~Grizzly Hills
11254~The Dragonskin Map~68~2~75~1~Howling Fjord
11229~The Windrunner Fleet~68~2~25~1~Howling Fjord
11295~The Offensive Begins~68~2~10~1~Howling Fjord
12170~Blackriver Brawl~73~2~250~2~Grizzly Hills
]] },
{ "Hydraxian Waterlords", 0, 0,
[[
Ragnaros~No fixed spawn~200~8~~63
Golemagg the Incinerator~Molten Core~150~8~~63
Baron Geddon, Garr, Gehennas and 4 more~Molten Core~100~7~~63
Firewalker, Flameguard, Lava Elemental and 2 more~Molten Core~40~6~~63
Huricanian~Feralas, Ruins of Isildien~25~6~~58
Pyroguard Emberseer~Blackrock Spire~20~6~~60
Ancient Core Hound, Firelord, Lava Surger and 1 more~Molten Core~20~6~~62
Lord Incendius~Blackrock Depths~15~6~~53
Greater Obsidian Elemental~Burning Steppes~5~5~~57
Desert Rumbler, Dust Stormer~Kalimdor~5~5~~58
Desert Rager~Silithus~5~6~~59
Core Rager~Molten Core~4~7~~62
]], [[
7486~A Hero's Reward~55~~500~1~Azshara
]] },
{ "Ironforge", 1, 2,
[[

]], [[
7642~Collection of Goods~60~1~500~1~Paladin
1475~Into The Temple of Atal'Hakkar~38~1~500~1~Sunken Temple
4341~Kharan Mighthammer~50~1~500~1~Blackrock Depths
7171~Legendary Heroes~51~1~500~1~Alterac Valley
1050~Mythology of the Titans~28~1~500~1~Scarlet Monastery
2991~Nekrum's Medallion~40~1~500~1~Zul'Farrak
3461~Return to Tymor~45~1~500~1~Ironforge
3566~Rise, Obsidion!~40~1~500~1~Searing Gorge
7141~The Battle of Alterac~51~1~500~1~Alterac Valley
7172~The Eye of Command~51~1~500~1~Alterac Valley
4362~The Fate of the Kingdom~50~1~500~1~Blackrock Depths
7063~The Feast of Winter Veil~10~1~500~1~Seasonal
378~The Fury Runs Deep~22~1~500~1~The Stockade
4286~The Good Stuff~50~1~500~1~Blackrock Depths
2240~The Hidden Chamber~35~1~500~1~Uldaman
7781~The Lord of Blackrock~60~1~500~1~Stormwind City
7782~The Lord of Blackrock~60~1~500~1~Stormwind City
1139~The Lost Tablets of Will~35~1~500~1~Uldaman
283~A Dark Threat Looms~16~1~350~1~Loch Modan
7804~A Donation of Mageweave~40~1~350~1~Ironforge
7805~A Donation of Runecloth~50~1~350~1~Ironforge
7803~A Donation of Silk~26~1~350~1~Ironforge
7802~A Donation of Wool~12~1~350~1~Ironforge
762~An Ambassador of Evil~35~1~350~1~Badlands
470~Digging Through the Ooze~19~~350~1~Wetlands
7170~Earned Reverence~51~1~350~1~Alterac Valley
7637~Emphasis on Sacrifice~60~1~350~1~Paladin
307~Filthy Paws~9~1~350~1~Loch Modan
217~In Defense of the King's Lands~10~1~350~1~Loch Modan
647~MacKreel's Moonshine~28~1~350~1~Wetlands
296~Ormer's Revenge~22~1~350~1~Wetlands
320~Return to Bellowfiz~2~1~350~1~Dun Morogh
6392~Return to Brock~10~1~350~1~Loch Modan
317~Stocking Jetsteam~2~1~350~1~Dun Morogh
731~The Absent Minded Prospector~15~~350~1~Darkshore
943~The Absent Minded Prospector~15~~350~1~Darkshore
2279~The Platinum Discs~40~1~350~1~Uldaman
218~The Stolen Journal~1~1~350~1~Coldridge Valley
161~A Dark Threat Looms~16~1~250~1~Loch Modan
199~A Dark Threat Looms~16~1~250~1~Loch Modan
278~A Dark Threat Looms~16~1~250~1~Loch Modan
719~A Dwarf and His Tools~35~1~250~1~Badlands
2964~A Future Task~45~1~250~1~Ironforge
304~A Grim Task~26~1~250~1~Wetlands
689~A King's Tribute~25~1~250~1~Ironforge
700~A King's Tribute~25~1~250~1~Ironforge
170~A New Threat~1~1~250~1~Coldridge Valley
3361~A Refugee's Quandary~3~1~250~1~Coldridge Valley
721~A Sign of Hope~35~1~250~1~Uldaman
704~Agmond's Fate~30~1~250~1~Uldaman
5541~Ammo for Rumbleshot~5~1~250~1~Dun Morogh
722~Amulet of Secrets~35~1~250~1~Uldaman
7223~Armor Scraps~51~1~250~1~Alterac Valley
3201~At Last!~40~1~250~1~Ironforge
696~Attack on the Tower~30~1~250~1~Arathi Highlands
2500~Badlands Reagent Run~36~1~250~1~Loch Modan
2501~Badlands Reagent Run II~40~1~250~1~Loch Modan
384~Beer Basted Boar Ribs~5~1~250~1~Cooking
1599~Beginnings~1~1~250~1~Warlock
9896~Blacksting's Bane~60~~250~1~Zangarmarsh
3365~Bring Back the Mug~4~1~250~1~Coldridge Valley
7282~Brotherly Love~51~1~250~1~Alterac Valley
7122~Capture a Mine~51~1~250~1~Alterac Valley
168~Collecting Memories~14~1~250~1~The Deadmines
385~Crocolisk Hunting~10~1~250~1~Loch Modan
474~Defeat Nek'rosh~23~1~250~1~Wetlands
3371~Dwarven Justice~40~1~250~1~Ironforge
179~Dwarven Outfitters~1~1~250~1~Coldridge Valley
4864~Enraged Wildkin~53~1~250~1~Winterspring
3823~Extinguish the Firegut~48~1~250~1~Burning Steppes
4283~FIFTY! YEP!~50~1~250~1~Burning Steppes
706~Fiery Blaze Enchantments~40~1~250~1~Badlands
1138~Fruit of the Sea~15~~250~1~Darkshore
297~Gathering Idols~13~1~250~1~Loch Modan
2948~Gnome Improvement~28~1~250~1~Ironforge
3824~Gor'tesh the Brute Lord~48~1~250~1~Burning Steppes
2098~Gyromast's Retrieval~14~~250~1~Darkshore
2078~Gyromast's Revenge~14~~250~1~Darkshore
7169~Honored Amongst the Guard~51~1~250~1~Alterac Valley
224~In Defense of the King's Lands~10~1~250~1~Loch Modan
237~In Defense of the King's Lands~10~1~250~1~Loch Modan
263~In Defense of the King's Lands~10~1~250~1~Loch Modan
1448~In Search of The Temple~38~1~250~1~Stormwind City
12771~Ironforge~65~1~250~1~Special
255~Mercenaries~15~1~250~1~Loch Modan
739~Murdaloc~30~1~250~1~Badlands
3825~Ogre Head On A Stick = Party~48~1~250~1~Burning Steppes
167~Oh Brother. . .~15~1~250~1~The Deadmines
412~Operation Recombobulation~7~1~250~1~Dun Morogh
294~Ormer's Revenge~22~1~250~1~Wetlands
295~Ormer's Revenge~22~1~250~1~Wetlands
9523~Precious and Fragile Things Need Special Handling~6~1~250~1~Azuremyst Isle
3182~Proof of Deed~40~1~250~1~Loch Modan
724~Prospect of Faith~35~1~250~1~Badlands
314~Protecting the Herd~6~1~250~1~Dun Morogh
309~Protecting the Shipment~10~1~250~1~Loch Modan
7162~Proving Grounds~51~1~250~1~Alterac Valley
416~Rat Catching~10~1~250~1~Loch Modan
1458~Reagents for Reclaimers Inc.~30~1~250~1~Desolace
1459~Reagents for Reclaimers Inc.~30~1~250~1~Desolace
1466~Reagents for Reclaimers Inc.~30~1~250~1~Desolace
1467~Reagents for Reclaimers Inc.~30~1~250~1~Desolace
1360~Reclaimed Treasures~33~1~250~1~Uldaman
3372~Release Them~40~1~250~1~Searing Gorge
311~Return to Marleth~2~1~250~1~Dun Morogh
7168~Rise and Be Recognized~51~1~250~1~Alterac Valley
733~Scrounging~35~1~250~1~Badlands
466~Search for Incendicite~20~1~250~1~Dun Morogh
2946~Seeing What Happens~45~1~250~1~Ironforge
554~Stormpike's Deciphering~28~1~250~1~Alterac Mountains
353~Stormpike's Delivery~9~1~250~1~Stormwind City
1338~Stormpike's Order~9~1~250~1~Loch Modan
637~Sully Balloo's Letter~25~1~250~1~Ironforge
3367~Suntara Stones~40~1~250~1~Searing Gorge
3368~Suntara Stones~40~1~250~1~Searing Gorge
1578~Supplying the Front~1~1~250~1~Blacksmithing
942~The Absent Minded Prospector~15~~250~1~Darkshore
183~The Boar Hunter~1~1~250~1~Coldridge Valley
303~The Dark Iron War~25~1~250~1~Wetlands
1141~The Family and the Fishing Pole~10~~250~1~Darkshore
313~The Grizzled Den~4~1~250~1~Dun Morogh
3181~The Horn of the Beast~40~1~250~1~Searing Gorge
1454~The Karnitol Shipwreck~30~1~250~1~Desolace
1456~The Karnitol Shipwreck~30~1~250~1~Desolace
315~The Perfect Stout~5~1~250~1~Dun Morogh
3701~The Smoldering Ruins of Thaurissan~50~1~250~1~Ironforge
7261~The Sovereign Imperative~51~1~250~1~Alterac Valley
631~The Thandol Span~28~1~250~1~Wetlands
632~The Thandol Span~28~1~250~1~Wetlands
633~The Thandol Span~28~1~250~1~Wetlands
267~The Trogg Threat~10~1~250~1~Loch Modan
182~The Troll Cave~1~1~250~1~Coldridge Valley
13713~The Valiant's Challenge~77~1~250~1~Argent Tournament
13714~The Valiant's Charge~77~1~250~1~Argent Tournament
418~Thelsamar Blood Sausages~7~1~250~1~Loch Modan
7102~Towers and Bunkers~51~1~250~1~Alterac Valley
312~Tundra MacGrann's Stolen Stash~7~1~250~1~Dun Morogh
17~Uldaman Reagent Run~38~1~250~1~Uldaman
299~Uncovering the Past~25~1~250~1~Wetlands
9901~Unfinished Business~60~1~250~1~Zangarmarsh
256~WANTED: Chok'sul~9~1~250~1~Loch Modan
693~Wand over Fist~30~1~250~1~Arathi Highlands
464~War Banners~23~1~250~1~Wetlands
319~A Favor for Evershine~2~1~150~1~Dun Morogh
417~A Pilot's Revenge~8~1~150~1~Dun Morogh
233~Coldridge Valley Mail Delivery~1~1~150~1~Coldridge Valley
234~Coldridge Valley Mail Delivery~1~1~150~1~Coldridge Valley
287~Frostmane Hold~7~1~150~1~Dun Morogh
526~Lightforge Ingots~20~1~150~1~Duskwood
690~Malin's Request~30~1~150~1~Stormwind City
718~Mirages~35~1~150~1~Badlands
465~Nek'rosh's Gambit~23~1~150~1~Wetlands
726~Passing Word of a Threat~35~1~150~1~Badlands
723~Prospect of Faith~35~1~150~1~Badlands
1469~Rhapsody's Tale~38~1~150~1~The Hinterlands
282~Senir's Observations~1~~150~1~Coldridge Valley
420~Senir's Observations~1~1~150~1~Coldridge Valley
414~Stout to Kadrell~8~1~150~1~Dun Morogh
729~The Absent Minded Prospector~15~~150~1~Darkshore
741~The Absent Minded Prospector~15~~150~1~Darkshore
455~The Algaz Gauntlet~19~1~150~1~Wetlands
708~The Black Box~30~1~150~1~Badlands
1457~The Karnitol Shipwreck~30~1~150~1~Desolace
324~The Lost Ingots~20~1~150~1~Duskwood
433~The Public Servant~6~1~150~1~Dun Morogh
432~Those Blasted Troggs!~5~1~150~1~Dun Morogh
250~A Dark Threat Looms~16~1~75~1~Loch Modan
280~A Dark Threat Looms~16~1~75~1~Loch Modan
686~A King's Tribute~25~1~75~1~Ironforge
720~A Sign of Hope~35~1~75~1~Badlands
3449~Arcane Runes~45~1~75~1~Ironforge
322~Blessed Arm~20~~75~1~Duskwood
3107~Consecrated Rune~1~1~75~1~Paladin
3109~Encrypted Rune~1~1~75~1~Rogue
3108~Etched Rune~1~1~75~1~Hunter
472~Fall of Dun Modr~25~~75~1~Wetlands
738~Find Agmond~30~1~75~1~Badlands
11439~Fire Brigade Practice~1~~75~1~Seasonal
3110~Hallowed Rune~1~1~75~1~Priest
305~In Search of The Excavation Team~21~1~75~1~Wetlands
971~Knowledge in the Deeps~19~1~75~1~Blackfathom Deeps
514~Letter to Stormpike~30~1~75~1~Alterac Mountains
1339~Mountaineer Stormpike's Task~9~1~75~1~Loch Modan
725~Passing Word of a Threat~35~1~75~1~Badlands
14024~Pumpkin Pie~1~1~75~1~Pilgrim's Bounty
1453~Reclaimers' Business in Desolace~30~1~75~1~Ironforge
301~Report to Ironforge~10~1~75~1~Loch Modan
6391~Ride to Ironforge~10~1~75~1~Loch Modan
683~Sara Balloo's Plea~25~1~75~1~Ironforge
3364~Scalding Mornbrew Delivery~4~1~75~1~Coldridge Valley
413~Shimmer Stout~8~1~75~1~Dun Morogh
3106~Simple Rune~1~1~75~1~Warrior
2990~Thadius Grimshade~40~1~75~1~The Hinterlands
1455~The Karnitol Shipwreck~30~1~75~1~Desolace
419~The Lost Pilot~8~1~75~1~Dun Morogh
291~The Reports~1~1~75~1~Dun Morogh
730~Trouble In Darkshore?~14~~75~1~Darnassus
274~A Dark Threat Looms~16~1~25~1~Loch Modan
695~An Apprentice's Enchantment~30~1~25~1~Arathi Highlands
310~Bitter Rivals~2~1~25~1~Dun Morogh
318~Evershine~2~1~25~1~Dun Morogh
298~Excavation Progress Report~10~1~25~1~Loch Modan
6388~Gryth Thurden~10~1~25~1~Loch Modan
6387~Honor Students~10~1~25~1~Loch Modan
306~In Search of The Excavation Team~21~1~25~1~Wetlands
707~Ironband Wants You!~30~1~25~1~Ironforge
436~Ironband's Excavation~13~1~25~1~Loch Modan
302~Powder to Ironband~10~1~25~1~Loch Modan
473~Report to Captain Stoutfist~23~1~25~1~Wetlands
468~Report to Mountaineer Rockgar~19~1~25~1~Wetlands
273~Resupplying the Excavation~10~1~25~1~Loch Modan
2160~Supplies to Tannok~1~1~25~1~Dun Morogh
2992~The Divination~40~1~25~1~The Hinterlands
400~Tools for Steelgrill~2~1~25~1~Dun Morogh
13685~A Valiant Of Ironforge~77~1~10~1~Argent Tournament
454~After the Ambush~10~1~10~1~Loch Modan
8271~Hero of the Stormpike~51~~10~1~Alterac Valley
2963~Portents of Uldum~45~1~10~1~Ironforge
415~Rejold's New Brew~8~1~10~1~Dun Morogh
2977~Return to Ironforge~45~1~10~1~Ironforge
7121~The Quartermaster~51~1~10~1~Alterac Valley
5244~The Ruins of Kel'Theril~53~1~10~1~Winterspring
3702~The Smoldering Ruins of Thaurissan~50~1~10~1~Ironforge
13703~Valiant Of Ironforge~77~1~10~1~Argent Tournament
13741~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13744~A Valiant's Field Training~77~1~250~2~Argent Tournament
13742~A Worthy Weapon~77~1~250~2~Argent Tournament
13851~At The Enemy's Gates~77~1~250~2~Argent Tournament
13743~The Edge Of Winter~77~1~250~2~Argent Tournament
13745~The Grand Melee~77~1~250~2~Argent Tournament
14048~Can't Get Enough Turkey~1~1~150~2~Pilgrim's Bounty
14051~Don't Forget The Stuffing!~1~1~150~2~Pilgrim's Bounty
7402~Wanted: ORCS!~200~~500~5~Alterac Valley
7081~Alterac Valley Graveyards~51~1~250~5~Alterac Valley
7367~Defusing the Threat~51~1~250~5~Alterac Valley
7301~Fallen Sky Lords~51~1~250~5~Alterac Valley
8821~Ten Commendation Signets~1~1~150~5~Reputation
8835~Ten Commendation Signets~1~1~150~5~Reputation
7806~Additional Runecloth~50~1~75~5~Ironforge
7386~Crystal Cluster~51~1~75~5~Alterac Valley
6982~Coldtooth Supplies~51~1~25~5~Alterac Valley
5892~Irondeep Supplies~51~1~25~5~Alterac Valley
6846~Begin the Attack!~1~1~10~5~Alterac Valley
6943~Call of Air - Ichman's Fleet~51~1~10~5~Alterac Valley
6942~Call of Air - Slidore's Fleet~51~1~10~5~Alterac Valley
6941~Call of Air - Vipore's Fleet~51~1~10~5~Alterac Valley
7027~Empty Stables~51~1~10~5~Alterac Valley
6881~Ivus the Forest Lord~51~1~10~5~Alterac Valley
6781~More Armor Scraps~51~1~10~5~Alterac Valley
7026~Ram Riding Harnesses~51~1~10~5~Alterac Valley
7428~Wanted: MORE ORCS!~200~~10~5~Alterac Valley
6862~Zinfizzlex's Portable Shredder Unit~51~1~10~5~Alterac Valley
8813~One Commendation Signet~1~1~5~5~Reputation
8834~One Commendation Signet~1~1~5~5~Reputation
]] },
{ "Keepers of Time", 0, 0,
[[
Aeonus, Captain Skarloc, Chrono Lord Deja and 3 more~No fixed spawn (Heroic)~250~8~~72
Aeonus, Chrono Lord Deja, Temporus~No fixed spawn~120~8~~72
Captain Skarloc, Epoch Hunter, Lieutenant Drake~No fixed spawn~80~8~~68
Infinite Chrono-Lord, Infinite Timereaver, Rift Keeper and 1 more~No fixed spawn (Heroic)~65~8~~72
Infinite Chrono-Lord, Infinite Timereaver, Rift Keeper and 1 more~No fixed spawn~50~8~~72
Durnholde Lookout, Durnholde Mage, Infinite Defiler and 5 more~No fixed spawn (Heroic)~15~8~~72
Durnholde Armorer, Durnholde Cook, Durnholde Rifleman and 6 more~Old Hillsbrad Foothills (Heroic)~15~8~~72
Durnholde Lookout, Durnholde Mage, Durnholde Reinforcement and 6 more~No fixed spawn~8~8~~71
Durnholde Armorer, Durnholde Cook, Durnholde Rifleman and 6 more~Old Hillsbrad Foothills~8~8~~68
Infinite Assassin~No fixed spawn (Heroic)~3~8~~70
Durnholde Tracking Hound~Old Hillsbrad Foothills (Heroic)~3~8~~69
Infinite Assassin~No fixed spawn~2~8~~70
Durnholde Tracking Hound~Old Hillsbrad Foothills~1~8~~65
]], [[
10298~Hero of the Brood~66~~8000~1~Caverns of Time
10285~Return to Andormu~66~~3000~1~Caverns of Time
10284~Escape from Durnholde~66~~1000~1~Caverns of Time
10283~Taretha's Diversion~66~~1000~1~Caverns of Time
10297~The Opening of the Dark Portal~66~~500~1~Caverns of Time
10561~Revered Among the Keepers of Time~68~~250~1~Caverns of Time
10296~The Black Morass~66~~250~1~Caverns of Time
10277~The Caverns of Time~66~~250~1~Caverns of Time
10282~Old Hillsbrad~66~~10~1~Caverns of Time
10279~To The Master's Lair~66~~10~1~Caverns of Time
11382~Wanted: Aeonus's Hourglass~70~~350~2~Caverns of Time
11378~Wanted: The Epoch Hunter's Head~70~~350~2~Caverns of Time
11383~Wanted: Rift Lords~70~~250~2~Caverns of Time
]] },
{ "Kirin Tor", 0, 1,
[[

]], [[
13159~Containment~75~~650~1~The Violet Hold
13094~Have They No Shame?~68~1~455~1~The Nexus
13095~Have They No Shame?~68~2~455~1~The Nexus
12728~Monitoring the Rift: Winterfin Cavern~69~~455~1~Borean Tundra
11905~Postponing the Inevitable~69~~455~1~The Nexus
12004~Prevent the Accord~71~1~455~1~Dragonblight
12005~Prevent the Accord~71~2~455~1~Dragonblight
12107~The End of the Line~71~1~455~1~Dragonblight
12110~The End of the Line~71~2~455~1~Dragonblight
11671~A Race Against Time~69~~325~1~Borean Tundra
11590~Abduction~69~~325~1~Borean Tundra
12083~Atop the Woodlands~71~1~325~1~Dragonblight
12084~Atop the Woodlands~71~2~325~1~Dragonblight
12172~Attunement to Dalaran~71~1~325~1~Mage
12173~Attunement to Dalaran~71~2~325~1~Mage
14151~Cardinal Ruby~65~~325~1~Alchemy
11914~Keep the Secret Safe~69~~325~1~Coldarra
11912~Nuts for Berries~69~~325~1~Coldarra
11587~Prison Break~69~~325~1~Borean Tundra
12060~Projections and Plans~71~1~325~1~Dragonblight
12061~Projections and Plans~71~2~325~1~Dragonblight
11911~Quickening~69~~325~1~The Nexus
11900~Reading the Meters~69~~325~1~Coldarra
11681~Rescuing Evanor~69~~325~1~Borean Tundra
11999~Rifle the Bodies~71~2~325~1~Dragonblight
12000~Rifle the Bodies~71~1~325~1~Dragonblight
12098~Search Indu'le Village~71~1~325~1~Dragonblight
12106~Search Indu'le Village~71~2~325~1~Dragonblight
11910~Secrets of the Ancients~69~~325~1~Coldarra
12065~The Focus on the Beach~71~1~325~1~Dragonblight
12066~The Focus on the Beach~71~2~325~1~Dragonblight
24431~Waterlogged Recipe~70~~325~1~Area 4613
11576~Monitoring the Rift: Cleftcliff Anomaly~69~~195~1~Borean Tundra
11582~Monitoring the Rift: Sundered Chasm~69~~195~1~Borean Tundra
11648~The Art of Persuasion~69~~195~1~Borean Tundra
11733~Traversing the Rift~69~~195~1~Borean Tundra
12055~A Strange Device~71~1~97.5~1~Dragonblight
12059~A Strange Device~71~2~97.5~1~Dragonblight
11682~Dragonspeak~69~~97.5~1~Borean Tundra
11646~The Borean Inquisition~69~~32.5~1~Borean Tundra
12790~Learning to Leave and Return: the Magical Way~68~~13~1~Dalaran
11663~Sharing Intelligence~69~~13~1~Borean Tundra
11680~Taking Wing~69~~13~1~Borean Tundra
12791~The Magical Kingdom of Dalaran~74~2~13~1~Dalaran
12794~The Magical Kingdom of Dalaran~74~1~13~1~Dalaran
12796~The Magical Kingdom of Dalaran~74~~13~1~Dalaran
14103~Titanium Powder~65~~13~1~Jewelcrafting
11996~Your Presence is Required at Agmar's Hammer~71~2~13~1~Dragonblight
11995~Your Presence is Required at Stars' Rest~71~1~13~1~Dragonblight
13833~Blood Is Thicker~70~~325~2~Fishing
13834~Dangerously Delicious~70~~325~2~Fishing
13836~Disarmed!~70~~325~2~Fishing
13832~Jewel Of The Sewers~70~~325~2~Fishing
13830~The Ghostfish~70~~325~2~Fishing
13103~Cheese for Glowergold~65~1~195~2~Cooking
13115~Cheese for Glowergold~65~2~195~2~Cooking
13101~Convention at the Legerdemain~65~1~195~2~Cooking
13113~Convention at the Legerdemain~65~2~195~2~Cooking
13100~Infused Mushroom Meatloaf~65~1~195~2~Cooking
13112~Infused Mushroom Meatloaf~65~2~195~2~Cooking
13107~Mustard Dogs!~65~1~195~2~Cooking
13116~Mustard Dogs!~65~2~195~2~Cooking
13102~Sewer Stew~65~1~195~2~Cooking
13114~Sewer Stew~65~2~195~2~Cooking
13254~Proof of Demise: Anub'arak~80~~97.5~2~Azjol-Nerub
13256~Proof of Demise: Cyanigosa~80~~97.5~2~The Violet Hold
13250~Proof of Demise: Gal'darah~80~~97.5~2~Gundrak
13255~Proof of Demise: Herald Volazj~80~~97.5~2~Ahn'kahet: The Old Kingdom
13245~Proof of Demise: Ingvar the Plunderer~80~~97.5~2~Utgarde Keep
13246~Proof of Demise: Keristrasza~80~~97.5~2~The Nexus
13248~Proof of Demise: King Ymiron~80~~97.5~2~Utgarde Pinnacle
13247~Proof of Demise: Ley-Guardian Eregos~80~~97.5~2~The Oculus
13253~Proof of Demise: Loken~80~~97.5~2~Halls of Lightning
13251~Proof of Demise: Mal'Ganis~80~~97.5~2~The Culling of Stratholme
13252~Proof of Demise: Sjonnir The Ironshaper~80~~97.5~2~Halls of Stone
14199~Proof of Demise: The Black Knight~80~~97.5~2~Trial of the Champion
13249~Proof of Demise: The Prophet Tharon'ja~80~~97.5~2~Drak'Tharon Keep
13240~Timear Foresees Centrifuge Constructs in your Future!~78~~97.5~2~The Oculus
13243~Timear Foresees Infinite Agents in your Future!~78~~97.5~2~The Culling of Stratholme
13244~Timear Foresees Titanium Vanguards in your Future!~78~~97.5~2~Halls of Lightning
13241~Timear Foresees Ymirjar Berserkers in your Future!~78~~97.5~2~Utgarde Pinnacle
12958~Shipment: Blood Jade Amulet~65~~32.5~2~Jewelcrafting
12962~Shipment: Bright Armor Relic~65~~32.5~2~Jewelcrafting
12959~Shipment: Glowing Ivory Figurine~65~~32.5~2~Jewelcrafting
12961~Shipment: Intricate Bone Figurine~65~~32.5~2~Jewelcrafting
12963~Shipment: Shifting Sun Curio~65~~32.5~2~Jewelcrafting
12960~Shipment: Wicked Sun Brooch~65~~32.5~2~Jewelcrafting
24580~Anub'Rekhan Must Die!~80~~325~3~Naxxramas
24585~Flame Leviathan Must Die!~80~~325~3~Ulduar
24587~Ignis the Furnace Master Must Die!~80~~325~3~Ulduar
24582~Instructor Razuvious Must Die!~80~~325~3~Naxxramas
24589~Lord Jaraxxus Must Die!~80~~325~3~Trial of the Crusader
24590~Lord Marrowgar Must Die!~80~~325~3~Icecrown Citadel
24584~Malygos Must Die!~80~~325~3~The Eye of Eternity
24581~Noth the Plaguebringer Must Die!~80~~325~3~Naxxramas
24583~Patchwerk Must Die!~80~~325~3~Naxxramas
24586~Razorscale Must Die!~80~~325~3~Ulduar
24579~Sartharion Must Die!~80~~325~3~The Obsidian Sanctum
24588~XT-002 Deconstructor Must Die!~80~~325~3~Ulduar
13845~Sealed Vial of Poison~70~~325~5~Area 4613
14203~Waterlogged Recipe~70~~325~5~Area 4613
13148~Necklace Repair~77~~32.5~5~Jewelcrafting
]] },
{ "Knights of the Ebon Blade", 0, 1,
[[

]], [[
12801~The Light of Dawn~55~~3900~1~Death Knight
13142~Banshee's Revenge~77~~650~1~Icecrown
12713~Betrayal~74~~650~1~Zul'Drak
13125~The Air Stands Still~77~~650~1~Icecrown
13166~The Battle For The Ebon Hold~55~~650~1~Death Knight
13164~The Fate of Bloodbane~77~~650~1~Icecrown
13364~Tirion's Gambit~77~2~650~1~Icecrown
13403~Tirion's Gambit~77~1~650~1~Icecrown
12893~Free Your Mind~77~~455~1~Icecrown
13137~Not-So-Honorable Combat~77~~455~1~Icecrown
13059~Revenge for the Vargul~77~~455~1~Icecrown
12847~Second Chances~77~~455~1~Icecrown
13328~Shatter the Shards~77~2~455~1~Icecrown
13339~Shatter the Shards~77~1~455~1~Icecrown
12852~The Admiral Revealed~77~~455~1~Icecrown
13235~The Flesh Giant Champion~77~~455~1~Icecrown
13316~The Guardians of Corp'rethar~77~2~455~1~Icecrown
13338~The Guardians of Corp'rethar~77~1~455~1~Icecrown
13312~The Ironwall Rampart~77~2~455~1~Icecrown
13337~The Ironwall Rampart~77~1~455~1~Icecrown
13163~The Rider of Blood~77~~455~1~Icecrown
13162~The Rider of Frost~77~~455~1~Icecrown
13161~The Rider of the Unholy~77~~455~1~Icecrown
13043~The Sum is Greater than the Parts~77~~455~1~Icecrown
13152~A Visit to the Doctor~77~~325~1~Icecrown
13174~Amidst the Confusion~77~~325~1~Icecrown
13169~An Undead's Best Friend~77~~325~1~Icecrown
13329~Before the Gate of Horror~77~2~325~1~Icecrown
13335~Before the Gate of Horror~77~1~325~1~Icecrown
12810~Blood in the Water~77~~325~1~Icecrown
13307~Bloodspattered Banners~77~2~325~1~Icecrown
13334~Bloodspattered Banners~77~1~325~1~Icecrown
12992~Crush Dem Vrykuls!~77~~325~1~Icecrown
13120~Death's Gaze~77~~325~1~Icecrown
13042~Deep in the Bowels of The Underhalls~77~~325~1~Icecrown
13119~Destroying the Altars~77~~325~1~Icecrown
12982~Ebon Blade Prisoners~77~~325~1~Icecrown
12955~Eliminate the Competition~77~~325~1~Icecrown
13133~Find the Ancient Hero~77~~325~1~Icecrown
13171~From Whence They Came~77~~325~1~Icecrown
13146~Generosity Abounds~77~~325~1~Icecrown
12949~Get the Key~77~~325~1~Icecrown
12677~Hazardous Materials~74~~325~1~Zul'Drak
13212~He's Gone to Pieces~77~~325~1~Icecrown
12939~Honor Challenge~77~~325~1~Icecrown
13170~Honor is for the Weak~77~~325~1~Icecrown
12891~I Have an Idea, But First...~77~~325~1~Icecrown
12840~In Strict Confidence~77~~325~1~Icecrown
12661~Infiltrating Voltarus~74~~325~1~Zul'Drak
12887~It's All Fun and Games~77~1~325~1~Icecrown
12892~It's All Fun and Games~77~2~325~1~Icecrown
13144~Killing Two Scourge With One Skeleton~77~~325~1~Icecrown
13147~Matchmaker~77~~325~1~Icecrown
13143~New Recruit~77~~325~1~Icecrown
13220~Putting Olakin Back Together Again~77~~325~1~Icecrown
13306~Raise the Barricades~77~2~325~1~Icecrown
13332~Raise the Barricades~77~1~325~1~Icecrown
13092~Reading the Bones~77~~325~1~Icecrown
12676~Sabotage~74~~325~1~Zul'Drak
13172~Seeds of Chaos~77~~325~1~Icecrown
12943~Shadow Vault Decree~77~~325~1~Icecrown
12643~Silver Lining~74~~325~1~Zul'Drak
12669~So Far, So Bad~74~~325~1~Zul'Drak
13134~Spill Their Blood~77~~325~1~Icecrown
13160~Stunning View~77~~325~1~Icecrown
13091~The Art of Being a Water Terror~77~~325~1~Icecrown
12839~The Grand (Admiral's) Plan~77~~325~1~Icecrown
13118~The Purging Of Scourgeholme~77~~325~1~Icecrown
13122~The Scourgestone~77~~325~1~Icecrown
13145~The Vile Hold~77~~325~1~Icecrown
13121~Through the Eye~77~~325~1~Icecrown
13084~Vandalizing Jotunheim~77~~325~1~Icecrown
12629~You Can Run, But You Can't Hide~74~~325~1~Zul'Drak
12814~You'll Need a Gryphon~77~~325~1~Icecrown
12631~An Invitation, of Sorts...~74~~195~1~Zul'Drak
12633~Darkness Calling~74~~195~1~Zul'Drak
12648~Dressing Down~74~~195~1~Zul'Drak
12649~Suit Up!~74~~195~1~Zul'Drak
13117~Where Are They Coming From?~77~~195~1~Icecrown
12638~Close Call~74~~97.5~1~Zul'Drak
12637~Near Miss~74~~97.5~1~Zul'Drak
13155~Vereth the Cunning~77~~97.5~1~Icecrown
12951~Let the Baron Know~77~~32.5~1~Icecrown
12884~The Ebon Watch~74~~32.5~1~Zul'Drak
13106~Blackwatch~77~~13~1~Icecrown
13104~Once More Unto The Breach, Hero~77~~13~1~Icecrown
13105~Once More Unto The Breach, Hero~77~~13~1~Icecrown
13168~Parting Gifts~77~~13~1~Icecrown
13165~Taking Back Acherus~55~~13~1~Death Knight
12999~The Bone Witch~77~~13~1~Icecrown
12938~The Duke~77~~13~1~Icecrown
13795~The Scourgebane~77~~13~1~Argent Tournament
12898~The Shadow Vault~77~1~13~1~Icecrown
12899~The Shadow Vault~77~2~13~1~Icecrown
12807~The Story Thus Far...~77~~13~1~Icecrown
12806~To the Rise with all Due Haste!~77~~13~1~Icecrown
13085~Vaelen Has Returned~77~~13~1~Icecrown
13793~Among the Champions~77~1~325~2~Argent Tournament
13814~Among the Champions~77~2~325~2~Argent Tournament
13863~Battle Before The Citadel~77~2~325~2~Argent Tournament
13864~Battle Before The Citadel~77~1~325~2~Argent Tournament
12813~From Their Corpses, Rise!~77~~325~2~Icecrown
12838~Intelligence Gathering~77~~325~2~Icecrown
12995~Leave Our Mark~77~~325~2~Icecrown
12815~No Fly Zone~77~~325~2~Icecrown
13069~Shoot 'Em Up~77~~325~2~Icecrown
13791~Taking Battle To The Enemy~77~1~325~2~Argent Tournament
13813~Taking Battle To The Enemy~77~2~325~2~Argent Tournament
13788~Threat From Above~77~1~325~2~Argent Tournament
13812~Threat From Above~77~2~325~2~Argent Tournament
13071~Vile Like Fire!~77~~325~2~Icecrown
13093~Reading the Bones~77~~13~5~Icecrown
]] },
{ "Kurenai", 1, 0,
[[
Boulderfist Crusher, Boulderfist Mage, Boulderfist Mystic and 8 more~Nagrand~10~8~1~68
Warmaul Reaver, Warmaul Shaman, Zorbo the Advisor~Nagrand, Northwind Cleft~10~8~1~66
Boulderfist Hunter~Nagrand, SE~10~8~1~65
Murkblood Brute, Murkblood Putrifier, Murkblood Raider~Nagrand, SW~10~8~1~67
Kil'sorrow Invader, Murkblood Twin, Warmaul Champion~No fixed spawn~10~8~1~67
Kil'sorrow Deathsworn~Outland~10~8~1~66
Boulderfist Invader~Terokkar Forest~10~8~1~65
Murkblood Scavenger~Nagrand~2~8~1~64
]], [[
9918~Not On My Watch!~64~1~1000~1~Nagrand
9955~Cho'war the Pillager~65~1~700~1~Nagrand
9933~Message to Telaar~64~1~700~1~Nagrand
9956~The Ravaged Caravan~65~~700~1~Nagrand
9879~The Totem of Kar'dash~64~1~700~1~Nagrand
9922~The Twin Clefts of Nagrand~64~1~700~1~Nagrand
9938~Wanted: Durn the Hungerer~66~1~700~1~Nagrand
9835~Ango'rosh Encroachment~62~1~500~1~Zangarmarsh
9924~Corki's Gone Missing Again!~64~1~500~1~Nagrand
9954~Corki's Ransom~65~1~500~1~Nagrand
10115~Daggerfen Deviance~62~~500~1~Zangarmarsh
9917~Do My Eyes Deceive Me~64~1~500~1~Nagrand
10476~Fierce Enemies~65~1~500~1~Nagrand
9923~HELP!~64~1~500~1~Nagrand
9833~Lines of Communication~62~~500~1~Zangarmarsh
9905~Maktu's Revenge~62~~500~1~Zangarmarsh
9871~Murkblood Invaders~64~1~500~1~Nagrand
9834~Natural Armor~62~1~500~1~Zangarmarsh
9873~Ortor My Old Friend...~64~1~500~1~Nagrand
9839~Overlord Gorefist~62~1~500~1~Zangarmarsh
9878~Solving the Problem~64~~500~1~Nagrand
9830~Stinger Venom~62~~500~1~Zangarmarsh
9874~Stopping the Spread~64~1~500~1~Nagrand
9921~The Ruins of Burning Blade~64~1~500~1~Nagrand
9902~The Terror of Marshlight Lake~62~~500~1~Zangarmarsh
10116~Wanted: Chieftain Mummaki~58~1~500~1~Zangarmarsh
9936~Wanted: Giselda the Crone~64~1~500~1~Nagrand
9940~Wanted: Zorbo the Advisor~64~1~500~1~Nagrand
10108~Diplomatic Measures~64~1~150~1~Nagrand
9869~The Throne of the Elements~64~1~25~1~Nagrand
9920~Mo'mor the Breaker~64~1~10~1~Nagrand
11502~In Defense of Halaa~64~1~500~2~Nagrand
10477~More Warbeads~65~1~500~5~Nagrand
]] },
{ "Lower City", 0, 0,
[[
Exarch Maladaar, Shirrak the Dead Watcher~Auchenai Crypts (Heroic)~250~8~~72
Anzu~No fixed spawn~250~8~~72
Anzu~No fixed spawn (Heroic)~250~8~~72
Darkweaver Syth, Talon King Ikiss~Sethekk Halls (Heroic)~250~8~~72
Ambassador Hellmaw, Blackheart the Inciter, Grandmaster Vorpil and 1 more~Shadow Labyrinth (Heroic)~250~8~~72
Ambassador Hellmaw, Blackheart the Inciter, Grandmaster Vorpil and 1 more~Shadow Labyrinth~120~8~~72
Exarch Maladaar, Shirrak the Dead Watcher~Auchenai Crypts~90~5~~67
Darkweaver Syth, Talon King Ikiss~Sethekk Halls~90~8~~69
Fel Overseer, Malicious Instructor~Shadow Labyrinth (Heroic)~30~8~~71
Fel Overseer, Malicious Instructor~Shadow Labyrinth~24~8~~71
Auchenai Monk, Auchenai Necromancer, Auchenai Soulpriest and 1 more~Auchenai Crypts (Heroic)~18~8~~72
Angered Skeleton, Phasing Cleric, Phasing Soldier and 3 more~Auchenai Crypts (Heroic)~15~8~~72
Phantasmal Possessor, Unliving Cleric, Unliving Soldier and 2 more~No fixed spawn (Heroic)~15~8~~71
Avian Darkhawk, Avian Flyer, Avian Warhawk and 11 more~Sethekk Halls (Heroic)~15~8~~72
Cabal Acolyte, Cabal Assassin, Cabal Cultist and 9 more~Shadow Labyrinth (Heroic)~15~8~~71
First Fragment Guardian~No fixed spawn~12~8~~70
Void Traveler~No fixed spawn~12~5~~69
Cabal Acolyte, Cabal Assassin, Cabal Cultist and 9 more~Shadow Labyrinth~12~8~~71
Auchenai Monk, Auchenai Soulpriest, Auchenai Vindicator~Auchenai Crypts~10~5~~66
Raging Soul~Auchenai Crypts~10~8~~66
Avatar of the Martyred~No fixed spawn~10~8~~67
Dark Vortex, Syth Arcane Elemental, Syth Fire Elemental and 2 more~No fixed spawn~9~8~~69
Avian Darkhawk, Avian Flyer, Avian Warhawk and 11 more~Sethekk Halls~9~8~~69
Angered Skeleton, Phasing Soldier, Phasing Stalker and 1 more~Auchenai Crypts~8~5~~67
Phasing Cleric, Phasing Sorcerer~Auchenai Crypts~8~8~~66
Phantasmal Possessor, Unliving Cleric, Unliving Soldier and 1 more~No fixed spawn~8~5~~65
Reanimated Bones~Auchenai Crypts (Heroic)~3~8~~72
Maiden of Discipline~No fixed spawn (Heroic)~3~8~~70
Cabal Familiar, Fel Guardhound~Shadow Labyrinth (Heroic)~3~8~~70
Maiden of Discipline~No fixed spawn~2~8~~70
Avian Ripper~Sethekk Halls~2~8~~67
Avian Ripper~Sethekk Halls (Heroic)~2~8~~70
Cabal Familiar, Fel Guardhound~Shadow Labyrinth~2~8~~69
Reanimated Bones~Auchenai Crypts~1~5~~67
]], [[
10966~Back to the Orphanage~60~~500~1~Special
10967~Back to the Orphanage~60~~500~1~Special
10095~Into the Heart of the Labyrinth~68~~500~1~Auchindoun
10879~The Skettis Offensive~62~~500~1~Terokkar Forest
10097~Brother Against Brother~65~~350~1~Auchindoun
10898~Skywing~63~~350~1~Terokkar Forest
10930~The Big Bone Worm~63~~350~1~Terokkar Forest
10094~The Codex of Blood~68~~350~1~Auchindoun
10881~The Shadow Tomb~62~~350~1~Terokkar Forest
10091~The Soul Devices~68~~350~1~Auchindoun
10914~A Hero Is Needed~63~~250~1~Terokkar Forest
10951~A Trip to the Dark Portal~60~~250~1~Special
10952~A Trip to the Dark Portal~60~~250~1~Special
10913~An Improper Burial~63~~250~1~Terokkar Forest
10950~Auchindoun and the Ring of Observance~60~~250~1~Special
10878~Before Darkness Falls~62~~250~1~Terokkar Forest
10922~Digging Through Bones~63~~250~1~Terokkar Forest
10887~Escaping the Tomb~62~~250~1~Terokkar Forest
10178~Find Spy To'gun~68~~250~1~Auchindoun
10929~Fumping~63~~250~1~Terokkar Forest
10945~Hch'uu and the Mushroom People~60~~250~1~Special
10031~Helping the Lost Find Their Way~63~~250~1~Terokkar Forest
10954~Jheel is at Aeris Landing!~60~~250~1~Special
10902~Master of Elixirs~68~~250~1~Alchemy
10852~Missing Friends~62~~250~1~Terokkar Forest
11975~Now, When I Grow Up...~60~2~250~1~Special
10030~Recover the Bones~63~~250~1~Terokkar Forest
10847~The Eyes of Skettis~62~~250~1~Terokkar Forest
10915~The Fallen Exarch~63~~250~1~Terokkar Forest
10917~The Outcast's Plight~62~~250~1~Terokkar Forest
10840~The Tomb of Lights~63~~250~1~Terokkar Forest
10962~Time to Visit the Caverns~60~1~250~1~Special
10963~Time to Visit the Caverns~60~2~250~1~Special
10861~Veil Lithic: Preemptive Strike~62~~250~1~Terokkar Forest
10848~Veil Rhaze: Unliving Evil~62~~250~1~Terokkar Forest
10874~Veil Shalas: Signal Fires~62~~250~1~Terokkar Forest
10839~Veil Skith: Darkstone of Terokk~62~~250~1~Terokkar Forest
10842~Vengeful Souls~63~~250~1~Terokkar Forest
10953~Visit the Throne of the Elements~60~~250~1~Special
10831~Becoming a Mooncloth Tailor~60~~150~1~Tailoring
10833~Becoming a Shadoweave Tailor~60~~150~1~Tailoring
10832~Becoming a Spellfire Tailor~60~~150~1~Tailoring
10889~Return to Shattrath~62~~150~1~Terokkar Forest
10177~Trouble at Auchindoun~68~~150~1~Auchindoun
10880~Cabal Orders~62~~75~1~Terokkar Forest
10968~Call on the Farseer~60~1~75~1~Special
10863~Secrets of the Arakkoa~62~1~75~1~Terokkar Forest
10862~Surrender to the Horde~62~2~75~1~Terokkar Forest
10956~The Seat of the Naaru~60~1~75~1~Special
10849~Seek Out Kirrik~62~~25~1~Terokkar Forest
10942~Children's Week~60~2~10~1~Special
10943~Children's Week~60~1~10~1~Special
11375~Wanted: Murmur's Whisper~70~~350~2~Auchindoun
11374~Wanted: The Exarch's Soul Gem~70~~350~2~Auchindoun
11372~Wanted: The Headfeathers of Ikiss~70~~350~2~Auchindoun
11376~Wanted: Malicious Instructors~70~~250~2~Auchindoun
10918~More Feathers~62~~250~5~Terokkar Forest
]] },
{ "Magram Clan Centaur", 0, 0,
[[
Khan Shaka~Desolace, Sar'theris Strand~25~6~~37
Gelkis Earthcaller, Gelkis Marauder, Gelkis Mauler and 5 more~Desolace, Sar'theris Strand~20~6~~36
]], [[
1385~Brutal Politics~30~1~250~1~Desolace
1367~Magram Alliance~30~2~250~1~Desolace
]] },
{ "Netherwing", 0, 0,
[[

]], [[
10870~Ally of the Netherwing~70~~42000~1~Shadowmoon Valley
11071~Dragonmaw Race: Captain Skyshatter~70~~1000~1~Shadowmoon Valley
11108~Lord Illidan Stormrage~70~~1000~1~Shadowmoon Valley
11068~Dragonmaw Race: Corlok the Vet~70~~500~1~Shadowmoon Valley
11069~Dragonmaw Race: Wing Commander Ichman~70~~500~1~Shadowmoon Valley
11070~Dragonmaw Race: Wing Commander Mulverick~70~~500~1~Shadowmoon Valley
11092~Hail, Commander!~70~~500~1~Shadowmoon Valley
11082~Seeker of Truth~70~~500~1~Shadowmoon Valley
11084~Stand Tall, Captain!~70~~500~1~Shadowmoon Valley
11090~Subdue the Subduer~70~~500~1~Shadowmoon Valley
11089~The Soul Cannon of Reth'hedron~70~~500~1~Shadowmoon Valley
11083~Crazed and Confused~70~~350~1~Shadowmoon Valley
11064~Dragonmaw Race: The Ballad of Oldie McOld~70~~350~1~Shadowmoon Valley
11067~Dragonmaw Race: Trope the Filth-Belcher~70~~350~1~Shadowmoon Valley
11081~The Great Murkblood Revolt~70~~350~1~Shadowmoon Valley
11049~The Great Netherwing Egg Hunt~70~~350~1~Shadowmoon Valley
11041~A Job Unfinished...~70~~250~1~Shadowmoon Valley
11013~In Service of the Illidari~70~~250~1~Shadowmoon Valley
11094~Kill Them All!~70~~250~1~Shadowmoon Valley
11099~Kill Them All!~70~~250~1~Shadowmoon Valley
11054~Overseeing and You: Making the Right Choices~70~~250~1~Shadowmoon Valley
11053~Rise, Overseer!~70~~250~1~Shadowmoon Valley
11075~The Netherwing Mines~70~~75~1~Shadowmoon Valley
11086~Disrupting the Twilight Portal~70~~500~2~Shadowmoon Valley
11097~The Deadliest Trap Ever Laid~70~~500~2~Shadowmoon Valley
11101~The Deadliest Trap Ever Laid~70~~500~2~Shadowmoon Valley
11077~Dragons are the Least of Our Problems~70~~350~2~Shadowmoon Valley
11076~Picking Up The Pieces...~70~~350~2~Shadowmoon Valley
11055~The Booterang: A Cure For The Common Worthless Peon~70~~350~2~Shadowmoon Valley
11020~A Slow Death~70~~250~2~Shadowmoon Valley
11018~Nethercite Ore~70~~250~2~Shadowmoon Valley
11017~Netherdust Pollen~70~~250~2~Shadowmoon Valley
11016~Nethermine Flayer Hide~70~~250~2~Shadowmoon Valley
11015~Netherwing Crystals~70~~250~2~Shadowmoon Valley
11035~The Not-So-Friendly Skies...~70~~250~2~Shadowmoon Valley
11050~Accepting All Eggs~70~~250~5~Shadowmoon Valley
]] },
{ "Ogri'la", 0, 0,
[[

]], [[
11079~A Fel Whip For Gahk~70~~500~1~Blade's Edge Mountains
11010~Bombing Run~70~~500~1~Blade's Edge Mountains
11102~Bombing Run~70~~500~1~Blade's Edge Mountains
11059~Guardian of the Monument~70~~500~1~Blade's Edge Mountains
11026~Banish the Demons~70~~350~1~Blade's Edge Mountains
11065~Wrangle Some Aether Rays!~70~~350~1~Blade's Edge Mountains
11061~A Father's Duty~70~~250~1~Blade's Edge Mountains
11058~An Apexis Relic~70~~250~1~Blade's Edge Mountains
11030~Our Boy Wants To Be A Skyguard Ranger~70~~250~1~Blade's Edge Mountains
11025~The Crystals~70~~250~1~Blade's Edge Mountains
11009~Ogre Heaven~70~~25~1~Blade's Edge Mountains
11060~A Crystalforged Darkrune~70~~10~1~Blade's Edge Mountains
11091~A Special Thank You~70~~10~1~Blade's Edge Mountains
11023~Bomb Them Again!~70~~500~2~Blade's Edge Mountains
11051~Banish More Demons~70~~350~2~Blade's Edge Mountains
11080~The Relic's Emanation~70~~350~2~Blade's Edge Mountains
11066~Wrangle More Aether Rays!~70~~350~2~Blade's Edge Mountains
11027~Yous Have Da Darkrune?~70~~10~5~Blade's Edge Mountains
]] },
{ "Orgrimmar", 2, 2,
[[

]], [[
13189~Warchief's Blessing~55~2~6000~1~Death Knight
24429~A Most Puzzling Circumstance~80~~500~1~Orgrimmar
906~Betrayal from Within~17~2~500~1~The Barrens
794~Burning Blade Medallion~1~2~500~1~Valley of Trials
3981~Commander Gor'shak~48~2~500~1~Blackrock Depths
7491~For All To See~60~2~500~1~Orgrimmar
4974~For The Horde!~55~2~500~1~Blackrock Spire
4402~Galgar's Cactus Apple Surprise~1~~500~1~Valley of Trials
5728~Hidden Enemies~9~2~500~1~Ragefire Chasm
4081~KILL ON SIGHT: Dark Iron Dwarves~48~2~500~1~Blackrock Depths
4082~KILL ON SIGHT: High Ranking Dark Iron Officials~48~2~500~1~Blackrock Depths
7166~Legendary Heroes~51~2~500~1~Alterac Valley
9438~Messenger to Thrall~60~2~500~1~Hellfire Peninsula
2284~Necklace Recovery, Take 2~37~~500~1~Uldaman
4132~Operation: Death to Angerforge~52~2~500~1~Blackrock Depths
2841~Rig Wars~25~2~500~1~Gnomeregan
13267~The Battle For The Undercity~71~2~500~1~Undercity
7142~The Battle for Alterac~51~2~500~1~Alterac Valley
7167~The Eye of Command~51~2~500~1~Alterac Valley
7783~The Lord of Blackrock~60~2~500~1~Orgrimmar
7784~The Lord of Blackrock~60~2~500~1~Orgrimmar
4724~The Pack Mistress~55~2~500~1~Blackrock Spire
1445~The Temple of Atal'Hakkar~38~~500~1~Sunken Temple
7490~Victory for the Horde~60~2~500~1~Orgrimmar
4903~Warlord's Command~55~2~500~1~Blackrock Spire
3982~What Is Going On?~48~2~500~1~Blackrock Depths
7831~A Donation of Mageweave~40~2~350~1~Orgrimmar
7824~A Donation of Runecloth~50~2~350~1~Orgrimmar
7827~A Donation of Silk~26~2~350~1~Orgrimmar
7826~A Donation of Wool~12~2~350~1~Orgrimmar
2976~A Grim Discovery~37~2~350~1~Feralas
3507~Betrayed~44~~350~1~Orgrimmar
793~Broken Alliances~40~2~350~1~Badlands
1366~Centaur Bounty~30~2~350~1~Desolace
855~Centaur Bracers~9~2~350~1~The Barrens
821~Chen's Empty Keg~11~2~350~1~The Barrens
899~Consumed by Hatred~14~2~350~1~The Barrens
4021~Counterattack!~11~2~350~1~The Barrens
7165~Earned Reverence~51~~350~1~Alterac Valley
881~Echeyakee~10~2~350~1~The Barrens
5730~Hidden Enemies~9~2~350~1~Orgrimmar
3514~Horde Presence~15~2~350~1~The Barrens
1365~Khan Dez'hepah~30~2~350~1~Desolace
5441~Lazy Peons~3~~350~1~Valley of Trials
573~Mok'thardin's Enchantment~33~2~350~1~Stranglethorn Vale
812~Need for a Cure~7~2~350~1~Durotar
9536~Never Again!~27~2~350~1~Ashenvale
1424~Pool of Tears~38~2~350~1~Swamp of Sorrows
4121~Precarious Predicament~52~2~350~1~Blackrock Depths
1444~Return to Fel'Zerul~38~2~350~1~The Hinterlands
6386~Return to the Crossroads.~10~2~350~1~The Barrens
876~Serena Bloodfeather~12~2~350~1~The Barrens
7541~Service to the Horde~30~2~350~1~Dustwallow Marsh
508~Taretha's Gift~29~~350~1~Hillsbrad Foothills
6394~Thazz'ril's Pick~3~~350~1~Valley of Trials
924~The Demon Seed~9~2~350~1~Durotar
680~The Real Threat~30~2~350~1~Arathi Highlands
498~The Rescue~17~2~350~1~Hillsbrad Foothills
3513~The Runed Scroll~15~2~350~1~The Barrens
6543~The Warsong Reports~17~2~350~1~Ashenvale
1426~Threat From the Sea~35~2~350~1~Swamp of Sorrows
6544~Torek's Assault~20~2~350~1~Ashenvale
792~Vile Familiars~2~2~350~1~Valley of Trials
6571~Warsong Supplies~22~2~350~1~Ashenvale
4001~What Is Going On?~48~2~350~1~Blackrock Depths
2974~A Grim Discovery~38~2~250~1~Feralas
6162~A Husband's Last Battle~46~2~250~1~Felwood
2973~A New Cloak's Sheen~38~2~250~1~Feralas
1153~A New Ore Sample~25~2~250~1~The Barrens
818~A Solvent Spirit~5~2~250~1~Durotar
77~A Sticky Situation~42~~250~1~The Hinterlands
25351~Alert The Warchief~5~~250~1~Orgrimmar
1436~Alliance Relations~30~2~250~1~Orgrimmar
216~Between a Rock and a Thistlefur~21~2~250~1~Ashenvale
4983~Bijou's Reconnaissance Report~55~~250~1~Blackrock Spire
815~Break a Few Eggs~6~2~250~1~Durotar
782~Broken Alliances~40~2~250~1~Badlands
7281~Brotherly Love~51~2~250~1~Alterac Valley
677~Call to Arms~30~2~250~1~Arathi Highlands
678~Call to Arms~30~2~250~1~Arathi Highlands
679~Call to Arms~30~2~250~1~Arathi Highlands
7124~Capture a Mine~51~2~250~1~Alterac Valley
791~Carry Your Weight~4~2~250~1~Durotar
819~Chen's Empty Keg~11~2~250~1~The Barrens
1428~Continued Threat~35~2~250~1~Swamp of Sorrows
1419~Coyote Thieves~30~2~250~1~Badlands
842~Crossroads Conscription~10~2~250~1~Durotar
788~Cutting Teeth~1~2~250~1~Valley of Trials
2979~Dark Ceremony~38~2~250~1~Feralas
806~Dark Storms~4~2~250~1~Durotar
9534~Destroy the Legion~27~2~250~1~Ashenvale
862~Dig Rat Stew~15~2~250~1~Cooking
871~Disrupt the Attacks~9~2~250~1~The Barrens
4941~Eitrigg's Wisdom~55~2~250~1~Orgrimmar
7224~Enemy Booty~51~2~250~1~Alterac Valley
11403~Free at Last!~60~~250~1~Seasonal
1430~Fresh Meat~35~2~250~1~Swamp of Sorrows
825~From The Wreckage....~3~2~250~1~Durotar
1062~Goblin Invaders~13~2~250~1~Stonetalon Mountains
503~Gol'dir~29~2~250~1~Hillsbrad Foothills
2987~Gordunni Cobalt~38~2~250~1~Feralas
701~Guile of the Raptor~29~2~250~1~Arathi Highlands
847~Guile of the Raptor~29~2~250~1~Arathi Highlands
875~Harpy Lieutenants~12~2~250~1~The Barrens
867~Harpy Raiders~12~2~250~1~The Barrens
13257~Herald of War~71~2~250~1~Borean Tundra
5726~Hidden Enemies~9~2~250~1~Orgrimmar
7164~Honored Amongst the Clan~51~2~250~1~Alterac Valley
7241~In Defense of Frostwolf~51~2~250~1~Alterac Valley
533~Infiltration~29~2~250~1~Hillsbrad Foothills
3822~Krom'Grul~48~2~250~1~Burning Steppes
698~Lack of Surplus~35~2~250~1~Swamp of Sorrows
699~Lack of Surplus~35~2~250~1~Swamp of Sorrows
816~Lost But Not Forgotten~8~2~250~1~Durotar
1261~Marg Speaks~30~2~250~1~Dustwallow Marsh
9626~Meeting the Warchief~15~2~250~1~Orgrimmar
9813~Meeting the Warchief~15~2~250~1~Orgrimmar
808~Minshina's Skull~4~2~250~1~Durotar
570~Mok'thardin's Enchantment~33~2~250~1~Stranglethorn Vale
571~Mok'thardin's Enchantment~33~2~250~1~Stranglethorn Vale
572~Mok'thardin's Enchantment~33~2~250~1~Stranglethorn Vale
2950~Nogg's Ring Redo~28~~250~1~Orgrimmar
12785~Orgrimmar~65~2~250~1~Special
12812~Orgrimmar~65~2~250~1~Special
844~Plainstrider Menace~10~2~250~1~The Barrens
817~Practical Prey~5~2~250~1~Durotar
25228~Prophecies Of Doom~5~~250~1~Orgrimmar
7161~Proving Grounds~51~~250~1~Alterac Valley
903~Prowlers of the Barrens~10~2~250~1~The Barrens
672~Raising Spirits~29~2~250~1~Arathi Highlands
869~Raptor Thieves~9~2~250~1~The Barrens
1262~Report to Zor~30~2~250~1~Dustwallow Marsh
81~Ripple Delivery~42~~250~1~Orgrimmar
650~Ripple Recovery~42~~250~1~Orgrimmar
7163~Rise and Be Recognized~51~2~250~1~Alterac Valley
790~Sarkoth~1~~250~1~Valley of Trials
835~Securing the Lines~7~~250~1~Durotar
1068~Shredding Machines~13~2~250~1~Stonetalon Mountains
25254~Signs Of The Times~5~~250~1~Orgrimmar
827~Skull Rock~4~2~250~1~Durotar
789~Sting of the Scorpid~1~2~250~1~Valley of Trials
3281~Stolen Silver~9~2~250~1~The Barrens
25~Stonetalon Standstill~23~2~250~1~Ashenvale
5041~Supplies for the Crossroads~9~2~250~1~The Barrens
830~The Admiral's Orders~1~2~250~1~Durotar
831~The Admiral's Orders~1~2~250~1~Durotar
905~The Angry Scytheclaws~10~2~250~1~The Barrens
640~The Broken Sigil~32~2~250~1~Arathi Highlands
568~The Defense of Grom'gol~33~2~250~1~Stranglethorn Vale
569~The Defense of Grom'gol~33~2~250~1~Stranglethorn Vale
872~The Disruption Ends~9~2~250~1~The Barrens
6504~The Lost Pages~23~2~250~1~Ashenvale
25293~The Missing~5~~250~1~Orgrimmar
2980~The Ogres of Feralas~38~2~250~1~Feralas
1147~The Swarm Grows~29~2~250~1~Thousand Needles
1202~The Theramore Docks~30~2~250~1~Dustwallow Marsh
13726~The Valiant's Challenge~77~2~250~1~Argent Tournament
13697~The Valiant's Charge~77~2~250~1~Argent Tournament
845~The Zhevra~10~2~250~1~The Barrens
1201~Theramore Spies~30~2~250~1~Dustwallow Marsh
1427~Threat From the Sea~35~2~250~1~Swamp of Sorrows
786~Thwarting Kolkar Aggression~5~2~250~1~Durotar
25348~Thwarting Twilight's Hammer~5~~250~1~Orgrimmar
7101~Towers and Bunkers~51~2~250~1~Alterac Valley
878~Tribes at War~14~2~250~1~The Barrens
784~Vanquish the Betrayers~3~2~250~1~Durotar
893~Weapons of Choice~17~2~250~1~The Barrens
4521~Wild Guardians~52~2~250~1~Felwood
4721~Wild Guardians~52~2~250~1~Felwood
4741~Wild Guardians~52~2~250~1~Felwood
834~Winds in the Desert~7~~250~1~Durotar
826~Zalazane~4~2~250~1~Durotar
879~Betrayal from Within~17~2~150~1~The Barrens
3505~Betrayed~44~~150~1~Orgrimmar
3506~Betrayed~44~~150~1~Orgrimmar
506~Blackmoore's Legacy~29~~150~1~Hillsbrad Foothills
5052~Blood Shards of Agamaggan~14~2~150~1~The Barrens
832~Burning Shadows~4~2~150~1~Durotar
837~Encroachment~6~2~150~1~Durotar
852~Hezrul Bloodmark~11~2~150~1~The Barrens
850~Kolkar Leaders~11~2~150~1~The Barrens
4921~Lost in Battle~14~2~150~1~The Barrens
2283~Necklace Recovery~37~~150~1~Uldaman
1420~Report to Helgrum~30~2~150~1~Badlands
25347~The Doomsday Plan~5~~150~1~Orgrimmar
1238~The Lost Report~30~2~150~1~Dustwallow Marsh
2975~The Ogres of Feralas~38~2~150~1~Feralas
1239~The Severed Head~30~2~150~1~Dustwallow Marsh
1146~The Swarm Grows~29~2~150~1~Orgrimmar
851~Verog the Dervish~11~2~150~1~The Barrens
3121~A Strange Request~40~2~75~1~Feralas
809~Ak'Zeloth~4~2~75~1~Durotar
1432~Alliance Relations~30~~75~1~Orgrimmar
3504~Betrayed~44~~75~1~Orgrimmar
14043~Candied Sweet Potatoes~1~2~75~1~Pilgrim's Bounty
840~Conscript of the Horde~10~2~75~1~Durotar
2340~Deliver the Gems~37~2~75~1~Uldaman
9535~Diabolical Plans~27~2~75~1~Ashenvale
3088~Encrypted Parchment~1~2~75~1~Rogue
3087~Etched Parchment~1~2~75~1~Hunter
11361~Fire Training~1~~75~1~Seasonal
4882~Guarding Secrets~52~2~75~1~Winterspring
5727~Hidden Enemies~9~2~75~1~Orgrimmar
1418~Neeka Bloodscar~30~2~75~1~Swamp of Sorrows
829~Neeru Fireblade~4~2~75~1~Durotar
1184~Parts of the Swarm~28~2~75~1~Thousand Needles
14040~Pumpkin Pie~1~2~75~1~Pilgrim's Bounty
823~Report to Orgnil~4~2~75~1~Durotar
805~Report to Sen'jin Village~1~2~75~1~Valley of Trials
6384~Ride to Orgrimmar~10~2~75~1~The Barrens
3089~Rune-Inscribed Parchment~1~2~75~1~Shaman
2383~Simple Parchment~1~2~75~1~Warrior
14047~Slow-roasted Turkey~1~2~75~1~Pilgrim's Bounty
3090~Tainted Parchment~1~2~75~1~Warlock
2978~The Gordunni Scroll~38~2~75~1~Feralas
787~The New Horde~1~~75~1~Valley of Trials
1145~The Swarm Grows~29~2~75~1~The Barrens
4641~Your Place In The World~1~2~75~1~Valley of Trials
2161~A Peon's Burden~1~2~25~1~Durotar
2981~A Threat in Feralas~38~2~25~1~Orgrimmar
1431~Alliance Relations~30~~25~1~Orgrimmar
6385~Doras the Wind Rider Master~10~2~25~1~The Barrens
702~Guile of the Raptor~29~2~25~1~Arathi Highlands
655~Hammerfall~29~2~25~1~Arathi Highlands
6365~Meats to Orgrimmar~10~2~25~1~The Barrens
674~Raising Spirits~29~2~25~1~Arathi Highlands
675~Raising Spirits~29~2~25~1~Arathi Highlands
1361~Regthar Deathgate~30~2~25~1~Desolace
804~Sarkoth~1~~25~1~Valley of Trials
1918~The Befouled Element~23~2~25~1~Ashenvale
1362~The Kolkar of Desolace~30~2~25~1~Desolace
1061~The Spirits of Stonetalon~13~2~25~1~Stonetalon Mountains
13266~A Life Without Regret~71~2~10~1~Orgrimmar
13691~A Valiant Of Orgrimmar~77~2~10~1~Argent Tournament
8272~Hero of the Frostwolf~51~~10~1~Alterac Valley
4494~March of the Silithid~50~~10~1~Orgrimmar
828~Margoz~4~2~10~1~Durotar
7123~Speak with our Quartermaster~51~2~10~1~Alterac Valley
10046~Through the Dark Portal~54~~10~1~Hellfire Peninsula
13707~Valiant Of Orgrimmar~77~2~10~1~Argent Tournament
1499~Vile Familiars~1~2~10~1~Warlock
13762~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13765~A Valiant's Field Training~77~2~250~2~Argent Tournament
13763~A Worthy Weapon~77~2~250~2~Argent Tournament
13856~At The Enemy's Gates~77~2~250~2~Argent Tournament
13764~The Edge Of Winter~77~2~250~2~Argent Tournament
13767~The Grand Melee~77~2~250~2~Argent Tournament
14061~Can't Get Enough Turkey~1~2~150~2~Pilgrim's Bounty
14062~Don't Forget The Stuffing!~1~2~150~2~Pilgrim's Bounty
7401~Wanted: DWARVES!~200~2~500~5~Alterac Valley
7368~Defusing the Threat~51~2~250~5~Alterac Valley
7302~Fallen Sky Lords~51~2~250~5~Alterac Valley
7082~The Graveyards of Alterac~51~2~250~5~Alterac Valley
8823~Ten Commendation Signets~1~2~150~5~Reputation
8841~Ten Commendation Signets~1~2~150~5~Reputation
7385~A Gallon of Blood~51~2~75~5~Alterac Valley
7832~Additional Runecloth~50~2~75~5~Orgrimmar
822~Chen's Empty Keg~11~2~75~5~The Barrens
5893~Coldtooth Supplies~51~2~25~5~Alterac Valley
6985~Irondeep Supplies~51~2~25~5~Alterac Valley
6825~Call of Air - Guse's Fleet~51~2~10~5~Alterac Valley
6826~Call of Air - Jeztor's Fleet~51~2~10~5~Alterac Valley
6827~Call of Air - Mulverick's Fleet~51~2~10~5~Alterac Valley
7001~Empty Stables~51~2~10~5~Alterac Valley
6901~Launch the Attack!~1~2~10~5~Alterac Valley
6801~Lokholar the Ice Lord~51~2~10~5~Alterac Valley
6741~More Booty!~51~2~10~5~Alterac Valley
7002~Ram Hide Harnesses~51~2~10~5~Alterac Valley
7427~Wanted: MORE DWARVES!~200~~10~5~Alterac Valley
6861~Zinfizzlex's Portable Shredder Unit~51~2~10~5~Alterac Valley
8815~One Commendation Signet~1~2~5~5~Reputation
8840~One Commendation Signet~1~2~5~5~Reputation
]] },
{ "Ratchet", 0, 0,
[[
Baron Longshore~The Barrens~25~7~~16
Southsea Brigand, Southsea Cannoneer, Southsea Cutthroat and 1 more~The Barrens~5~6~~15
]], [[
1221~Blueleaf Tubers~20~~500~1~Razorfen Kraul
1491~Smart Drinks~13~~500~1~Wailing Caverns
1144~Willix the Importer~22~~500~1~Razorfen Kraul
1069~Deepmoss Spider Eggs~15~~350~1~The Barrens
898~Free From the Hold~13~2~350~1~The Barrens
1090~Gerenzo's Orders~17~~350~1~Stonetalon Mountains
896~Miner's Fortune~13~~350~1~The Barrens
3924~Samophlange Manual~10~2~350~1~The Barrens
863~The Escape~13~~350~1~The Barrens
5821~Bodyguard for Hire~30~~250~1~Desolace
1096~Gerenzo Wrenchwhistle~16~~250~1~Stonetalon Mountains
5943~Gizelton Caravan~32~~250~1~Desolace
858~Ignition~13~~250~1~The Barrens
1176~Load Lightening~29~~250~1~Thousand Needles
3922~Nugget Slugs~10~2~250~1~The Barrens
865~Raptor Horns~13~~250~1~The Barrens
1187~Razzeric's Tweaking~29~~250~1~Thousand Needles
866~Root Samples~9~~250~1~Herbalism
902~Samophlange~10~~250~1~The Barrens
6441~Satyr Horns~21~2~250~1~Ashenvale
835~Securing the Lines~7~~250~1~Durotar
1270~Stinky's Escape~30~2~250~1~Dustwallow Marsh
888~Stolen Booty~9~~250~1~The Barrens
1093~Super Reaper 6000~16~~250~1~Stonetalon Mountains
891~The Guns of Northwatch~13~2~250~1~The Barrens
959~Trouble at the Docks~14~~250~1~Wailing Caverns
4502~Volcanic Activity~49~~250~1~Un'Goro Crater
895~WANTED: Baron Longshore~9~~250~1~The Barrens
834~Winds in the Desert~7~~250~1~Durotar
5501~Bone Collector~29~~150~1~Desolace
1092~Gerenzo's Orders~17~~150~1~Stonetalon Mountains
5561~Kodo Roundup~30~~150~1~Desolace
894~Samophlange~10~~150~1~The Barrens
901~Samophlange~10~~150~1~The Barrens
887~Southsea Freebooters~9~~150~1~The Barrens
1094~Further Instructions~16~~75~1~Stonetalon Mountains
1095~Further Instructions~16~~75~1~Stonetalon Mountains
1190~Keeping Pace~29~~75~1~Thousand Needles
1194~Rizzle's Schematics~29~~75~1~Thousand Needles
900~Samophlange~10~~75~1~The Barrens
3921~Wenikee Boltbucket~10~2~75~1~The Barrens
1492~Wharfmaster Dizzywig~9~2~75~1~The Barrens
1178~Goblin Sponsorship~29~~25~1~Thousand Needles
1180~Goblin Sponsorship~29~~25~1~Thousand Needles
3923~Rilli Greasygob~10~2~25~1~The Barrens
1189~Safety First~29~~25~1~Thousand Needles
1483~Ziz Fizziks~16~~25~1~The Barrens
890~The Missing Shipment~9~~10~1~The Barrens
892~The Missing Shipment~9~~10~1~The Barrens
9267~Mending Old Wounds~15~~500~5~The Barrens
]] },
{ "Ravenholdt", 0, 0,
[[
Syndicate Assassin, Syndicate Enforcer, Syndicate Saboteur~Alterac Mountains, Central~5~6~~40
Syndicate Spy~Alterac Valley, Horde Exit~5~6~~36
Syndicate Conjuror, Syndicate Magus, Syndicate Prowler and 1 more~Arathi Highlands, Stromgarde~5~6~~38
Syndicate Footpad, Syndicate Highwayman, Syndicate Mercenary and 4 more~Eastern Kingdoms~5~6~~37
Syndicate Rogue, Syndicate Shadow Mage, Syndicate Watchman~Hillsbrad Foothills~5~6~~22
]], [[
8236~The Azure Key~50~~500~1~Rogue
8235~Encoded Fragments~50~~250~1~Rogue
8234~Sealed Azure Bag~50~~250~1~Rogue
6681~The Manor, Ravenholdt~24~~250~1~Rogue
8233~A Simple Request~50~~10~1~Rogue
6701~Syndicate Emblems~24~~250~5~Rogue
8249~Junkboxes Needed~50~~75~5~Rogue
]] },
{ "Sha'tari Skyguard", 0, 0,
[[
Terokk~No fixed spawn~500~8~~72
Darkscreecher Akkarai, Gezzarak the Huntress, Karrog and 1 more~No fixed spawn~100~8~~72
Talonsworn Forest-Rager~Terokkar Forest~30~8~~72
Skettis Eviscerator, Skettis Sentinel, Skettis Time-Shifter~No fixed spawn~10~8~~72
Monstrous Kaliri, Skettis Soulcaller, Skettis Surger and 8 more~Terokkar Forest~10~8~~71
Talonpriest Zellek~Terokkar Forest, Skettis~10~8~~71
Skettis Kaliri~Terokkar Forest~5~7~~70
]], [[
11073~Terokk's Downfall~70~~1000~1~Skettis
11010~Bombing Run~70~~500~1~Blade's Edge Mountains
11102~Bombing Run~70~~500~1~Blade's Edge Mountains
11059~Guardian of the Monument~70~~500~1~Blade's Edge Mountains
11078~To Rule The Skies~70~~500~1~Blade's Edge Mountains
11072~Adversarial Blood~70~~350~1~Skettis
11885~Adversarial Blood~70~~350~1~Skettis
11026~Banish the Demons~70~~350~1~Blade's Edge Mountains
11065~Wrangle Some Aether Rays!~70~~350~1~Blade's Edge Mountains
11058~An Apexis Relic~70~~250~1~Blade's Edge Mountains
11093~Hungry Nether Rays~70~~250~1~Skettis
11005~Secrets of the Talonpriests~70~~250~1~Skettis
11096~Threat from Above~70~~250~1~Shattrath City
11004~World of Shadows~70~~250~1~Skettis
11029~A Shabby Disguise~70~~150~1~Skettis
11024~An Ally in Lower City~70~~75~1~Shattrath City
11028~Countdown to Doom~70~~75~1~Skettis
11056~Hazzik's Bargain~70~~75~1~Skettis
11021~Ishaal's Almanac~70~~75~1~Skettis
11119~Assault on Bash'ir Landing!~70~~10~1~Blade's Edge Mountains
11062~The Skyguard Outpost~70~~10~1~Blade's Edge Mountains
11098~To Skettis!~70~~10~1~Skettis
11023~Bomb Them Again!~70~~500~2~Blade's Edge Mountains
11008~Fires Over Skettis~70~~350~2~Skettis
11066~Wrangle More Aether Rays!~70~~350~2~Blade's Edge Mountains
11085~Escape from Skettis~70~~150~2~Skettis
11074~Tokens of the Descendants~70~~350~5~Terokkar Forest
11006~More Shadow Dust~70~~150~5~Skettis
]] },
{ "Shattered Sun Offensive", 0, 0,
[[
Kael'thas Sunstrider, Priestess Delrissa, Selin Fireheart and 1 more~Magisters' Terrace (Heroic)~250~8~~72
Kael'thas Sunstrider, Priestess Delrissa, Selin Fireheart and 1 more~Magisters' Terrace~120~8~~72
Sunblade Sentinel~Magisters' Terrace (Heroic)~30~8~~71
Sunblade Sentinel~Magisters' Terrace~24~8~~71
Coilskar Witch, Ethereum Smuggler, Sunblade Blood Knight and 4 more~Magisters' Terrace (Heroic)~15~8~~71
Coilskar Witch, Ethereum Smuggler, Sister of Torment and 5 more~Magisters' Terrace~12~8~~71
Wretched Bruiser, Wretched Husk, Wretched Skulker~Magisters' Terrace (Heroic)~12~8~~69
Sunblade Keeper~No fixed spawn~12~8~~70
Wretched Bruiser, Wretched Husk, Wretched Skulker~Magisters' Terrace~9~8~~69
Brightscale Wyrm~Magisters' Terrace (Heroic)~2~8~~70
Brightscale Wyrm~Magisters' Terrace~1~6~~70
]], [[
11549~A Magnanimous Benefactor~70~~500~1~Isle of Quel'Danas
11492~Hard to Kill~70~~250~1~Magisters Terrace
11488~Magisters' Terrace~70~~250~1~Magisters Terrace
11490~The Scryer's Scryer~70~~250~1~Magisters Terrace
11526~The Missing Magistrix~70~~75~1~Isle of Quel'Danas
11550~Enter, the Deceiver...~70~~25~1~Isle of Quel'Danas
11481~Crisis at the Sunwell~70~~10~1~Isle of Quel'Danas
11482~Duty Calls~70~~10~1~Isle of Quel'Danas
11517~Report to Nasuun~70~~10~1~Shattrath City
11534~Report to Nasuun~70~~10~1~Shattrath City
11544~Ata'mal Armaments~70~~350~2~Shadowmoon Valley
11520~Discovering Your Roots~70~~350~2~Terokkar Forest
11521~Rediscovering Your Roots~70~~350~2~Terokkar Forest
11499~Wanted: The Signet Ring of Prince Kael'thas~70~~350~2~Magisters Terrace
11516~Blast the Gateway~70~~250~2~Hellfire Peninsula
11515~Blood for Blood~70~~250~2~Hellfire Peninsula
11540~Crush the Dawnblade~70~~250~2~Isle of Quel'Danas
11541~Disrupt the Greengill Coast~70~~250~2~Isle of Quel'Danas
11536~Don't Stop Now....~70~~250~2~Isle of Quel'Danas
11875~Gaining the Advantage~70~~250~2~Shattrath City
11542~Intercept the Reinforcements~70~~250~2~Isle of Quel'Danas
11513~Intercepting the Mana Cells~70~~250~2~Blade's Edge Mountains
11543~Keeping the Enemy at Bay~70~~250~2~Isle of Quel'Danas
11547~Know Your Ley Lines~70~~250~2~Isle of Quel'Danas
11514~Maintaining the Sunwell Portal~70~~250~2~Blade's Edge Mountains
11535~Making Ready~70~~250~2~Isle of Quel'Danas
11546~Open for Business~70~~250~2~Isle of Quel'Danas
11877~Sunfury Attack Plans~70~~250~2~Netherstorm
11539~Taking the Harbor~70~~250~2~Isle of Quel'Danas
11537~The Battle Must Go On~70~~250~2~Isle of Quel'Danas
11538~The Battle for the Sun's Reach Armory~70~~250~2~Isle of Quel'Danas
11500~Wanted: Sisters of Torment~70~~250~2~Magisters Terrace
11545~A Charitable Donation~70~~150~2~Isle of Quel'Danas
11523~Arm the Wards!~70~~150~2~Isle of Quel'Danas
11532~Distraction at the Dead Scar~70~~150~2~Isle of Quel'Danas
11524~Erratic Behavior~70~~150~2~Isle of Quel'Danas
11525~Further Conversions~70~~150~2~Isle of Quel'Danas
11533~The Air Strikes Must Continue~70~~150~2~Isle of Quel'Danas
11880~The Multiphase Survey~70~~150~2~Nagrand
11496~The Sanctum Wards~70~~150~2~Isle of Quel'Danas
11548~Your Continued Support~70~~150~2~Isle of Quel'Danas
]] },
{ "Shen'dralar", 0, 0,
[[

]], [[
7463~Arcane Refreshment~60~~500~1~Dire Maul
7499~Codex of Defense~54~~500~1~Dire Maul
7649~Enchanted Thorium Platemail: Volume I~50~~500~1~Blacksmithing
7650~Enchanted Thorium Platemail: Volume II~50~~500~1~Blacksmithing
7507~Foror's Compendium~60~~500~1~Dire Maul
7505~Frost Shock and You~54~~500~1~Dire Maul
7498~Garona: A Study on Stealth and Treachery~54~~500~1~Dire Maul
7502~Harnessing Shadows~54~~500~1~Dire Maul
7504~Holy Bologna: What the Light Won't Tell You~54~~500~1~Dire Maul
7441~Pusillin and the Elder Azj'Tordin~54~~500~1~Dire Maul
7500~The Arcanist's Cookbook~54~~500~1~Dire Maul
7506~The Emerald Dream...~54~~500~1~Dire Maul
7503~The Greatest Race of Hunters~54~~500~1~Dire Maul
7501~The Light and How To Swing It~54~~500~1~Dire Maul
7651~Enchanted Thorium Platemail: Volume III~50~~500~5~Blacksmithing
7484~Libram of Focus~54~~500~5~Dire Maul
7485~Libram of Protection~54~~500~5~Dire Maul
7483~Libram of Rapidity~54~~500~5~Dire Maul
7509~The Forging of Quel'Serrar~60~~500~5~Onyxia's Lair
]] },
{ "Silvermoon City", 2, 2,
[[

]], [[
9627~Allegiance to the Horde~15~2~500~1~Silvermoon City
4974~For The Horde!~55~2~500~1~Blackrock Spire
7783~The Lord of Blackrock~60~2~500~1~Orgrimmar
7784~The Lord of Blackrock~60~2~500~1~Orgrimmar
9737~True Masters of the Light~60~2~500~1~Paladin
10361~A Donation of Mageweave~40~2~350~1~Silvermoon City
10362~A Donation of Runecloth~50~2~350~1~Silvermoon City
10360~A Donation of Silk~26~2~350~1~Silvermoon City
10359~A Donation of Wool~12~2~350~1~Silvermoon City
9472~Arelion's Mistress~60~2~350~1~Hellfire Peninsula
9215~Bring Me Kel'gash's Head!~9~2~350~1~Ghostlands
9444~Defiling Uther's Tomb~55~2~350~1~Western Plaguelands
8335~Felendren the Banished~1~2~350~1~Sunstrider Isle
8885~The Ring of Mmmrrrggglll~5~2~350~1~Eversong Woods
9466~Wanted: Blacktalon the Savage~58~2~350~1~Hellfire Peninsula
9725~A Demonstration of Loyalty~60~~250~1~Paladin
9431~A Different Approach~24~2~250~1~Thousand Needles
8336~A Fistful of Slivers~2~2~250~1~Sunstrider Isle
9376~A Pilgrim's Plight~61~2~250~1~Hellfire Peninsula
8473~A Somber Task~6~2~250~1~Eversong Woods
8891~Abandoned Investigations~8~2~250~1~Eversong Woods
8334~Aggression~1~2~250~1~Sunstrider Isle
8476~Amani Encroachment~7~2~250~1~Eversong Woods
9360~Amani Invasion~8~2~250~1~Eversong Woods
9457~An Unusual Patron~30~2~250~1~Stranglethorn Vale
8486~Arcane Instability~4~2~250~1~Eversong Woods
9374~Arelion's Journal~60~2~250~1~Hellfire Peninsula
9277~Assault on Zeb'Nowa~15~2~250~1~Ghostlands
9276~Attack on Zeb'Tela~15~2~250~1~Ghostlands
9158~Bearers of the Plague~11~2~250~1~Ghostlands
9397~Birds of a Feather~60~2~250~1~Hellfire Peninsula
9436~Bloodscalp Insight~30~2~250~1~Stranglethorn Vale
8887~Captain Kelisendra's Lost Rutters~5~2~250~1~Eversong Woods
8894~Cleaning up the Grounds~8~2~250~1~Eversong Woods
8487~Corrupted Soil~7~2~250~1~Eversong Woods
9159~Curbing the Plague~11~2~250~1~Ghostlands
10591~DESTROY THIS QUEST!~0~~250~1~Paladin
9352~Darnassian Intrusions~4~2~250~1~Eversong Woods
9143~Dealing with Zeb'Sora~9~2~250~1~Ghostlands
9252~Defending Fairbreeze Village~7~2~250~1~Eversong Woods
9212~Escape from the Catacombs~14~2~250~1~Ghostlands
8884~Fish Heads, Fish Heads...~5~2~250~1~Eversong Woods
8886~Grimscale Pirates!~5~2~250~1~Eversong Woods
9162~Hints of the Past~15~2~250~1~Ghostlands
9366~In Need of Felblood~60~2~250~1~Hellfire Peninsula
8482~Incriminating Documents~4~2~250~1~Eversong Woods
9440~Little Morsels~35~2~250~1~Swamp of Sorrows
8480~Lost Armaments~5~2~250~1~Eversong Woods
9396~Magic of the Arakkoa~60~2~250~1~Hellfire Peninsula
8472~Major Malfunction~4~2~250~1~Eversong Woods
9119~Malfunction at the West Sanctum~4~2~250~1~Eversong Woods
9391~Marking the Path~60~2~250~1~Hellfire Peninsula
8474~Old Whitebark's Pendant~7~2~250~1~Eversong Woods
8491~Pelt Collection~4~2~250~1~Eversong Woods
8490~Powering our Defenses~8~2~250~1~Eversong Woods
8325~Reclaiming Sunstrider Isle~1~2~250~1~Sunstrider Isle
9214~Shadowpine Weaponry~15~2~250~1~Ghostlands
12788~Silvermoon~65~2~250~1~Special
8892~Situation at Sunsail Anchorage~5~2~250~1~Eversong Woods
8330~Solanian's Belongings~2~2~250~1~Sunstrider Isle
9387~Source of the Corruption~60~2~250~1~Hellfire Peninsula
9274~Spirits of the Drowned~9~2~250~1~Ghostlands
9066~Swift Discipline~4~2~250~1~Eversong Woods
8338~Tainted Arcane Sliver~1~2~250~1~Sunstrider Isle
9434~Testing the Tonic~24~2~250~1~Thousand Needles
9370~The Cleansing Must Be Stopped~60~2~250~1~Hellfire Peninsula
8475~The Dead Scar~4~2~250~1~Eversong Woods
8483~The Dwarven Spy~4~2~250~1~Eversong Woods
9340~The Great Fissure~60~2~250~1~Hellfire Peninsula
9067~The Party Never Ends~7~2~250~1~Eversong Woods
9375~The Road to Falcon Watch~61~2~250~1~Hellfire Peninsula
8345~The Shrine of Dath'Remar~2~2~250~1~Sunstrider Isle
9443~The So-Called Mark of the Lightbringer~55~2~250~1~Western Plaguelands
8477~The Spearcrafter's Hammer~7~2~250~1~Eversong Woods
9161~The Traitor's Shadow~15~2~250~1~Ghostlands
13731~The Valiant's Challenge~77~2~250~1~Argent Tournament
8346~Thirst Unending~2~2~250~1~Sunstrider Isle
9377~Thirsting For Power~61~~250~1~Hellfire Peninsula
9735~True Masters of the Light~60~2~250~1~Paladin
9381~Trueflight Arrows~61~2~250~1~Hellfire Peninsula
9437~Twilight of the Dawn Runner~33~2~250~1~Dustwallow Marsh
9439~Unclaimed Baggage~36~2~250~1~Badlands
8488~Unexpected Results~7~2~250~1~Eversong Woods
8326~Unfortunate Measures~1~2~250~1~Sunstrider Isle
8463~Unstable Mana Crystals~4~2~250~1~Eversong Woods
9174~Vanquishing Aquantion~9~2~250~1~Ghostlands
8468~Wanted: Thaelis the Hungerer~4~2~250~1~Eversong Woods
9363~Warning Fairbreeze Village~8~2~250~1~Eversong Woods
10166~Whitebark's Memory~7~2~250~1~Eversong Woods
8344~Windows to the Source~1~2~250~1~Warlock
8890~Word from the Spire~8~2~250~1~Eversong Woods
9076~Wretched Ringleader~5~2~250~1~Eversong Woods
10286~Arelion's Secret~60~2~150~1~Hellfire Peninsula
8889~Deactivating the Spire~8~2~150~1~Eversong Woods
9736~True Masters of the Light~60~2~150~1~Paladin
9723~A Gesture of Commitment~60~2~75~1~Paladin
9189~Delivery to the Sepulcher~15~2~75~1~Silverpine Forest
9256~Fairbreeze Village~6~2~75~1~Eversong Woods
11450~Fire Training~1~~75~1~Seasonal
9133~Fly to Silvermoon City~10~2~75~1~Ghostlands
9811~Friend of the Sin'dorei~15~2~75~1~Ghostlands
9328~Hero of the Sin'dorei~15~2~75~1~Ghostlands
9393~Hunter Training~1~2~75~1~Hunter
8328~Mage Training~1~2~75~1~Mage
9144~Missing in the Ghostlands~10~2~75~1~Ghostlands
9705~Package Recovery~4~2~75~1~Sunstrider Isle
9676~Paladin Training~1~2~75~1~Paladin
8564~Priest Training~1~2~75~1~Priest
9428~Report to Splintertree Post~18~2~75~1~Ashenvale
9425~Report to Tarren Mill~18~2~75~1~Hillsbrad Foothills
9255~Research Notes~7~2~75~1~Eversong Woods
9392~Rogue Training~1~2~75~1~Rogue
9062~Soaked Pages~4~2~75~1~Eversong Woods
9254~The Wayward Apprentice~7~2~75~1~Eversong Woods
8563~Warlock Training~1~2~75~1~Warlock
8350~Completing the Delivery~4~2~25~1~Sunstrider Isle
8895~Delivery to the North Sanctum~4~2~25~1~Eversong Woods
9130~Goods from Silvermoon City~10~2~25~1~Ghostlands
9253~Runewarden Deryan~8~2~25~1~Eversong Woods
9134~Skymistress Gloaming~10~2~25~1~Ghostlands
9704~Slain by the Wretched~4~2~25~1~Sunstrider Isle
9064~Taking the Fall~4~2~25~1~Eversong Woods
10287~The Mistress Revealed~60~2~25~1~Hellfire Peninsula
9258~The Scorched Grove~8~2~25~1~Eversong Woods
8329~Warrior Training~1~~25~1~Sunstrider Isle
9721~A Summons from Lord Solanar~60~2~10~1~Paladin
13696~A Valiant Of Silvermoon~77~2~10~1~Argent Tournament
8347~Aiding the Outrunners~4~2~10~1~Sunstrider Isle
9358~Ranger Sareyn~8~2~10~1~Eversong Woods
9357~Report to Aeldon Sunbrand~4~~10~1~Eversong Woods
8327~Report to Lanthan Perilon~1~2~10~1~Sunstrider Isle
9035~Roadside Ambush~4~2~10~1~Eversong Woods
9395~Saltheril's Haven~8~2~10~1~Eversong Woods
8888~The Magister's Apprentice~8~2~10~1~Eversong Woods
9722~The Master's Path~60~2~10~1~Paladin
9690~The Second Trial~20~2~10~1~Paladin
13711~Valiant Of Silvermoon~77~2~10~1~Argent Tournament
10068~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
10069~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
10070~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
10071~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
10072~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
10073~Well Watcher Solanian~2~2~10~1~Sunstrider Isle
9394~Where's Wyllithen?~8~2~10~1~Eversong Woods
13783~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13786~A Valiant's Field Training~77~2~250~2~Argent Tournament
13784~A Worthy Weapon~77~2~250~2~Argent Tournament
13859~At The Enemy's Gates~77~2~250~2~Argent Tournament
13785~The Edge Of Winter~77~2~250~2~Argent Tournament
13787~The Grand Melee~77~2~250~2~Argent Tournament
10694~Ten Commendation Signets~1~2~150~5~Reputation
10698~Ten Commendation Signets~1~2~150~5~Reputation
10363~Additional Runecloth~50~2~75~5~Silvermoon City
10693~One Commendation Signet~1~2~5~5~Reputation
10697~One Commendation Signet~1~2~5~5~Reputation
]] },
{ "Silverwing Sentinels", 1, 0,
[[

]], [[
8290~Vanquish the Invaders~10~~500~1~Warsong Gulch
8372~Fight for Warsong Gulch~10~1~250~1~Warsong Gulch
8399~Fight for Warsong Gulch~20~1~250~1~Warsong Gulch
8400~Fight for Warsong Gulch~30~1~250~1~Warsong Gulch
8401~Fight for Warsong Gulch~40~1~250~1~Warsong Gulch
8402~Fight for Warsong Gulch~50~1~250~1~Warsong Gulch
8403~Fight for Warsong Gulch~60~1~250~1~Warsong Gulch
8266~Ribbons of Sacrifice~10~2~75~1~Warsong Gulch
8289~Talismans of Merit~10~~75~1~Warsong Gulch
8267~Ribbons of Sacrifice~10~2~25~1~Warsong Gulch
9521~Report from the Northern Front~21~1~10~1~Ashenvale
7865~Sentinel Advanced Care Package~45~1~10~1~Ashenvale
7863~Sentinel Basic Care Package~25~1~10~1~Ashenvale
7864~Sentinel Standard Care Package~35~1~10~1~Ashenvale
7788~Vanquish the Invaders!~20~1~500~5~Warsong Gulch
7788~Vanquish the Invaders!~20~1~500~5~Warsong Gulch
7788~Vanquish the Invaders!~20~1~500~5~Warsong Gulch
7788~Vanquish the Invaders!~20~1~500~5~Warsong Gulch
7871~Vanquish the Invaders!~30~1~500~5~Warsong Gulch
7871~Vanquish the Invaders!~30~1~500~5~Warsong Gulch
7871~Vanquish the Invaders!~30~1~500~5~Warsong Gulch
7871~Vanquish the Invaders!~30~1~500~5~Warsong Gulch
7872~Vanquish the Invaders!~40~1~500~5~Warsong Gulch
7872~Vanquish the Invaders!~40~1~500~5~Warsong Gulch
7872~Vanquish the Invaders!~40~1~500~5~Warsong Gulch
7872~Vanquish the Invaders!~40~1~500~5~Warsong Gulch
7873~Vanquish the Invaders!~50~1~500~5~Warsong Gulch
7873~Vanquish the Invaders!~50~1~500~5~Warsong Gulch
7873~Vanquish the Invaders!~50~1~500~5~Warsong Gulch
7873~Vanquish the Invaders!~50~1~500~5~Warsong Gulch
8291~Vanquish the Invaders!~60~1~500~5~Warsong Gulch
8291~Vanquish the Invaders!~60~1~500~5~Warsong Gulch
8291~Vanquish the Invaders!~60~1~500~5~Warsong Gulch
8291~Vanquish the Invaders!~60~1~500~5~Warsong Gulch
7886~Talismans of Merit~50~1~75~5~Warsong Gulch
7887~Talismans of Merit~30~1~75~5~Warsong Gulch
7888~Talismans of Merit~40~1~75~5~Warsong Gulch
7921~Talismans of Merit~20~1~75~5~Warsong Gulch
8292~Talismans of Merit~60~1~75~5~Warsong Gulch
]] },
{ "Sporeggar", 0, 0,
[[
Hungry Bog Lord~No fixed spawn~15~6~~64
Fungal Giant~Outland~15~6~~64
Lord Klaq, Marsh Dredger, Marsh Lurker~Terokkar Forest, Ogre~15~7~~62
Starving Bog Lord, Starving Fungal Giant, Withered Bog Lord and 1 more~Zangarmarsh~15~6~~64
Bog Lord~Zangarmarsh, Zabra'jin~15~6~~64
]], [[
9729~Fhwoor Smash!~63~~1050~1~Zangarmarsh
9717~Oh, It's On!~63~~1050~1~The Underbog
9719~Stalk the Stalker~63~~1050~1~The Underbog
9715~Bring Me A Shrubbery!~63~~750~1~The Underbog
9806~Fertile Spores~62~~750~1~Zangarmarsh
9808~Glowcap Mushrooms~62~~750~1~Zangarmarsh
9743~Natural Enemies~61~~750~1~Zangarmarsh
9726~Now That We're Friends...~62~~750~1~Zangarmarsh
9919~Sporeggar~60~~750~1~Zangarmarsh
9739~The Sporelings' Plight~61~~750~1~Zangarmarsh
9714~Bring Me Another Shrubbery!~63~~750~5~The Underbog
9807~More Fertile Spores~62~~750~5~Zangarmarsh
9809~More Glowcaps~62~~750~5~Zangarmarsh
9742~More Spore Sacs~61~~750~5~Zangarmarsh
9744~More Tendrils!~61~~750~5~Zangarmarsh
9727~Now That We're Still Friends...~62~~750~5~Zangarmarsh
]] },
{ "Stormpike Guard", 1, 0,
[[
Lokholar the Ice Lord~No fixed spawn~125~8~~61
Lokholar the Ice Lord~No fixed spawn (Heroic)~125~8~~81
Commander Dardosh <old>, Commander Louis Philips, Commander Malgor and 7 more~No fixed spawn~12~8~~61
Commander Dardosh <old>, Commander Louis Philips, Commander Malgor and 7 more~No fixed spawn (Heroic)~12~8~~81
Champion Guardian, Frostwolf Bloodhound, Frostwolf Bowman and 5 more~No fixed spawn~5~7~~61
Duros, Frostwolf Shaman, Jotek and 3 more~No fixed spawn~5~8~~61
Champion Guardian, Frostwolf Bloodhound, Frostwolf Bowman and 5 more~No fixed spawn (Heroic)~5~7~~81
Duros, Frostwolf Shaman, Jotek and 3 more~No fixed spawn (Heroic)~5~8~~81
]], [[
7171~Legendary Heroes~51~1~500~1~Alterac Valley
7141~The Battle of Alterac~51~1~500~1~Alterac Valley
7172~The Eye of Command~51~1~500~1~Alterac Valley
7170~Earned Reverence~51~1~350~1~Alterac Valley
7223~Armor Scraps~51~1~250~1~Alterac Valley
7282~Brotherly Love~51~1~250~1~Alterac Valley
7122~Capture a Mine~51~1~250~1~Alterac Valley
7169~Honored Amongst the Guard~51~1~250~1~Alterac Valley
7162~Proving Grounds~51~1~250~1~Alterac Valley
7168~Rise and Be Recognized~51~1~250~1~Alterac Valley
7261~The Sovereign Imperative~51~1~250~1~Alterac Valley
7102~Towers and Bunkers~51~1~250~1~Alterac Valley
8271~Hero of the Stormpike~51~~10~1~Alterac Valley
7121~The Quartermaster~51~1~10~1~Alterac Valley
7364~Gnomeregan Bounty~200~1~500~5~Alterac Valley
7365~Staghelm's Requiem~200~1~500~5~Alterac Valley
7366~The Archbishop's Mercy~200~1~500~5~Alterac Valley
7402~Wanted: ORCS!~200~~500~5~Alterac Valley
8375~Remember Alterac Valley!~51~1~350~5~Alterac Valley
7081~Alterac Valley Graveyards~51~1~250~5~Alterac Valley
7367~Defusing the Threat~51~1~250~5~Alterac Valley
7301~Fallen Sky Lords~51~1~250~5~Alterac Valley
8383~Remember Alterac Valley!~51~1~250~5~Alterac Valley
6848~Master Ryson's All Seeing Eye~50~1~150~5~Alterac Valley
6862~Zinfizzlex's Portable Shredder Unit~51~1~25~5~Alterac Valley
6846~Begin the Attack!~1~1~10~5~Alterac Valley
]] },
{ "Stormwind", 1, 2,
[[

]], [[
13188~Where Kings Walk~55~1~6000~1~Death Knight
212~A Meal Served Cold~35~1~500~1~Stormwind City
24428~A Most Puzzling Circumstance~80~~500~1~Stormwind City
4282~A Shred of Hope~50~1~500~1~Blackrock Depths
396~An Audience with the King~16~1~500~1~Stormwind City
3636~Bring the Light~32~1~500~1~Razorfen Downs
7496~Celebrating Good Times~60~1~500~1~Stormwind City
377~Crime and Punishment~22~1~500~1~The Stockade
4764~Doomrigger's Clasp~57~1~500~1~Blackrock Spire
5089~General Drakkisath's Command~55~1~500~1~Blackrock Spire
2928~Gyrodrillmatic Excavationators~20~1~500~1~Gnomeregan
1053~In the Name of the Light~34~1~500~1~Scarlet Monastery
4322~Jail Break!~50~1~500~1~Blackrock Depths
7647~Judgment and Redemption~60~1~500~1~Paladin
4241~Marshal Windsor~48~1~500~1~Blackrock Depths
5081~Maxwell's Mission~55~1~500~1~Blackrock Spire
55~Morbent Fel~20~~500~1~Duskwood
6187~Order Must Be Restored~56~1~500~1~Eastern Plaguelands
387~Quell The Uprising~22~1~500~1~The Stockade
13347~Reborn From The Ashes~71~1~500~1~Dragonblight
214~Red Silk Bandanas~14~1~500~1~The Deadmines
7070~Shadowshard Fragments~39~1~500~1~Maraudon
13377~The Battle For The Undercity~71~1~500~1~Dragonblight
388~The Color of Blood~22~1~500~1~The Stockade
166~The Defias Brotherhood~14~1~500~1~The Deadmines
6403~The Great Masquerade~50~1~500~1~Stormwind City
5505~The Key to Scholomance~55~1~500~1~Western Plaguelands
98~The Legend of Stalvan~22~1~500~1~Duskwood
7781~The Lord of Blackrock~60~1~500~1~Stormwind City
7782~The Lord of Blackrock~60~1~500~1~Stormwind City
543~The Perenolde Tiara~30~1~500~1~Stormwind City
391~The Stockade Riots~16~1~500~1~The Stockade
9531~Tree's Company~5~1~500~1~Azuremyst Isle
2040~Underground Assault~15~1~500~1~The Deadmines
7495~Victory for the Alliance~60~1~500~1~Stormwind City
386~What Comes Around...~22~1~500~1~The Stockade
7794~A Donation of Mageweave~40~1~350~1~Stormwind City
7795~A Donation of Runecloth~50~1~350~1~Stormwind City
7793~A Donation of Silk~26~1~350~1~Stormwind City
7791~A Donation of Wool~12~1~350~1~Stormwind City
7644~Blessed Arcanite Barding~60~1~350~1~Paladin
1387~Centaur Bounty~30~1~350~1~Desolace
202~Colonel Kurzen~30~1~350~1~Stranglethorn Vale
39~Deliver Thomas' Report~7~1~350~1~Elwynn Forest
87~Goldtooth~5~1~350~1~Elwynn Forest
661~Hints of a New Plague?~30~1~350~1~Hillsbrad Foothills
207~Kurzen's Mystery~30~1~350~1~Stranglethorn Vale
206~Mai'Zoth~30~1~350~1~Stranglethorn Vale
697~Malin's Request~30~1~350~1~Arathi Highlands
219~Missing In Action~19~1~350~1~Redridge Mountains
540~Preserving Knowledge~20~1~350~1~Stormwind City
6285~Return to Lewis~10~1~350~1~Westfall
542~Return to Milton~20~1~350~1~Stormwind City
61~Shipment to Stormwind~3~1~350~1~Elwynn Forest
682~Stromgarde Badges~30~1~350~1~Arathi Highlands
155~The Defias Brotherhood~14~1~350~1~Westfall
11134~The End of the Deserters~32~1~350~1~Dustwallow Marsh
114~The Escape~5~1~350~1~Elwynn Forest
14~The People's Militia~9~1~350~1~Westfall
101~The Totem of Infliction~18~1~350~1~Duskwood
122~Underbelly Scales~14~~350~1~Redridge Mountains
684~Wanted!  Marez Cowl~29~1~350~1~Arathi Highlands
685~Wanted!  Otto and Falconcrest~29~1~350~1~Arathi Highlands
169~Wanted: Gath'Ilzogg~11~1~350~1~Redridge Mountains
180~Wanted: Lieutenant Fangore~11~1~350~1~Redridge Mountains
223~Worgen in the Woods~23~~350~1~Duskwood
691~Worth Its Weight in Gold~30~1~350~1~Arathi Highlands
1258~... and Bugs~33~1~250~1~Dustwallow Marsh
4264~A Crumpled Up Note~50~1~250~1~Blackrock Depths
13370~A Royal Coup~71~1~250~1~Dragonblight
4242~Abandoned Hope~48~1~250~1~Blackrock Depths
5097~All Along the Watchtowers~50~1~250~1~Western Plaguelands
34~An Unwelcome Guest~18~1~250~1~Redridge Mountains
471~Apprentice's Duties~18~1~250~1~Wetlands
204~Bad Medicine~30~1~250~1~Stranglethorn Vale
523~Baron's Demise~30~1~250~1~Alterac Mountains
565~Bartolo's Yeti Fur Cloak~29~1~250~1~Hillsbrad Foothills
128~Blackrock Bounty~20~1~250~1~Redridge Mountains
20~Blackrock Menace~18~1~250~1~Redridge Mountains
46~Bounty on Murlocs~7~1~250~1~Elwynn Forest
18~Brotherhood of Thieves~2~1~250~1~Northshire Valley
7282~Brotherly Love~51~1~250~1~Alterac Valley
1220~Captain Vimes~30~1~250~1~Dustwallow Marsh
279~Claws from the Deep~20~1~250~1~Wetlands
293~Cleansing the Eye~22~1~250~1~Wetlands
5092~Clear the Way~50~1~250~1~Western Plaguelands
564~Costly Menace~30~1~250~1~Hillsbrad Foothills
500~Crushridge Bounty~30~1~250~1~Alterac Mountains
504~Crushridge Warmongers~30~1~250~1~Alterac Mountains
537~Dark Council~30~1~250~1~Alterac Mountains
4765~Delivery to Ridgewell~57~1~250~1~Blackrock Spire
1076~Devils in Westfall~17~1~250~1~Stonetalon Mountains
11133~Discrediting the Deserters~32~1~250~1~Dustwallow Marsh
1398~Driftwood~30~1~250~1~Swamp of Sorrows
116~Dry Times~12~1~250~1~Redridge Mountains
1396~Encroaching Wildlife~30~1~250~1~Swamp of Sorrows
9683~Ending the Bloodcurse~15~1~250~1~Bloodmyst Isle
7640~Exorcising Terrordale~60~1~250~1~Paladin
13369~Fate, Up Against Your Will~71~1~250~1~Dragonblight
11242~Free at Last!~60~~250~1~Seasonal
1618~Gearing Redridge~1~1~250~1~Blacksmithing
47~Gold Dust Exchange~4~1~250~1~Elwynn Forest
5048~Good Natured Emma~50~1~250~1~Stormwind City
22~Goretusk Liver Pie~9~1~250~1~Westfall
3905~Grape Manifest~2~1~250~1~Northshire Valley
7648~Grimand's Finest Work~60~1~250~1~Paladin
3741~Hilary's Necklace~12~~250~1~Redridge Mountains
658~Hints of a New Plague?~30~~250~1~Hillsbrad Foothills
660~Hints of a New Plague?~30~~250~1~Hillsbrad Foothills
126~Howling in the Hills~15~~250~1~Redridge Mountains
399~Humble Beginnings~10~1~250~1~Stormwind City
9530~I've Got a Plant~5~1~250~1~Azuremyst Isle
15~Investigate Echo Ridge~1~1~250~1~Northshire Valley
7~Kobold Camp Cleanup~1~1~250~1~Northshire Valley
14032~Kobold Camp Cleanup~1~~250~1~Northshire Valley
174~Look To The Stars~20~1~250~1~Duskwood
181~Look To The Stars~20~1~250~1~Duskwood
248~Looking Further~20~1~250~1~Redridge Mountains
147~Manhunt~7~1~250~1~Elwynn Forest
1364~Mazen's Behest~37~1~250~1~Stormwind City
5002~Message to Maxwell~55~~250~1~Blackrock Spire
249~Morganth~20~1~250~1~Redridge Mountains
1204~Mudrock Soup and Bugs~33~1~250~1~Dustwallow Marsh
150~Murloc Poachers~20~1~250~1~Redridge Mountains
8860~New Year Celebrations!~1~1~250~1~Seasonal
512~Noble Deaths~26~1~250~1~Alterac Mountains
681~Northfold Manor~30~~250~1~Arathi Highlands
102~Patrolling Westfall~8~1~250~1~Westfall
151~Poor Old Blanchy~9~1~250~1~Westfall
88~Princess Must Die!~6~1~250~1~Elwynn Forest
11128~Propaganda War~32~1~250~1~Dustwallow Marsh
25253~Prophecies Of Doom~5~~250~1~Stormwind City
323~Proving Your Worth~20~1~250~1~Duskwood
153~Red Leather Bandanas~10~1~250~1~Westfall
83~Red Linen Goods~4~1~250~1~Elwynn Forest
92~Redridge Goulash~15~1~250~1~Redridge Mountains
331~Report to Doren~30~1~250~1~Stranglethorn Vale
1078~Retrieval for Mauren~17~1~250~1~Stonetalon Mountains
622~Return to Corporal Kaleb~32~1~250~1~Stranglethorn Vale
346~Return to Kristoff~20~1~250~1~Stormwind City
11~Riverpaw Gnoll Bounty~6~1~250~1~Elwynn Forest
90~Seasoned Wolf Kabobs~18~1~250~1~Duskwood
9848~Secrets of the Daggerfen~62~1~250~1~Zangarmarsh
115~Shadow Magic~18~1~250~1~Redridge Mountains
25282~Signs Of The Times~5~~250~1~Stormwind City
21~Skirmish at Echo Ridge~1~1~250~1~Northshire Valley
91~Solomon's Law~17~1~250~1~Redridge Mountains
555~Soothing Turtle Bisque~28~1~250~1~Hillsbrad Foothills
574~Special Forces~30~1~250~1~Stranglethorn Vale
1222~Stinky's Escape~30~1~250~1~Dustwallow Marsh
12774~Stormwind~65~1~250~1~Special
5219~Target: Dalson's Tears~50~1~250~1~Western Plaguelands
5216~Target: Felstone Field~50~1~250~1~Western Plaguelands
5225~Target: Gahrron's Withering~50~1~250~1~Western Plaguelands
5222~Target: Writhing Haunt~50~1~250~1~Western Plaguelands
19~Tharil'zun~18~1~250~1~Redridge Mountains
9674~The Bloodcursed Naga~15~1~250~1~Bloodmyst Isle
65~The Defias Brotherhood~14~1~250~1~Westfall
142~The Defias Brotherhood~14~1~250~1~Westfall
89~The Everstill Bridge~15~1~250~1~Redridge Mountains
64~The Forgotten Heirloom~9~1~250~1~Westfall
9682~The Hopeless Ones...~15~1~250~1~Bloodmyst Isle
76~The Jasperlode Mine~4~1~250~1~Elwynn Forest
9~The Killing Fields~8~1~250~1~Westfall
1421~The Lost Caravan~30~1~250~1~Swamp of Sorrows
25414~The Missing~5~~250~1~Stormwind City
57~The Night Watch~18~1~250~1~Duskwood
58~The Night Watch~18~1~250~1~Duskwood
12~The People's Militia~9~1~250~1~Westfall
13~The People's Militia~9~1~250~1~Westfall
1043~The Scythe of Elune~25~1~250~1~Ashenvale
1598~The Stolen Tome~1~1~250~1~Warlock
13699~The Valiant's Challenge~77~1~250~1~Argent Tournament
13718~The Valiant's Charge~77~1~250~1~Argent Tournament
13722~The Valiant's Charge~77~2~250~1~Argent Tournament
25418~Thwarting Twilight's Hammer~5~~250~1~Stormwind City
11126~Traitors Among Us~32~1~250~1~Dustwallow Marsh
694~Trelane's Defenses~30~1~250~1~Arathi Highlands
717~Tremors of the Earth~40~1~250~1~Badlands
732~Tremors of the Earth~40~1~250~1~Badlands
205~Troll Witchery~30~1~250~1~Stranglethorn Vale
176~Wanted:  "Hogger"~5~1~250~1~Elwynn Forest
25425~Warn King Wrynn~5~~250~1~Stormwind City
38~Westfall Stew~9~1~250~1~Westfall
33~Wolves Across the Border~1~1~250~1~Northshire Valley
484~Young Crocolisk Skins~18~1~250~1~Wetlands
124~A Baying of Gnolls~15~~150~1~Redridge Mountains
337~An Old History Book~20~1~150~1~Duskwood
246~Assessing the Threat~11~1~150~1~Redridge Mountains
200~Bookie Herod~30~1~150~1~Stranglethorn Vale
6~Bounty on Garrick Padfoot~2~1~150~1~Northshire Valley
9512~Cookie's Jumbo Gumbo~5~1~150~1~Azuremyst Isle
1425~Deliver the Shipment~30~1~150~1~Swamp of Sorrows
245~Eight-Legged Menaces~17~1~150~1~Duskwood
184~Furlbrow's Deed~8~1~150~1~Westfall
60~Kobold Candles~3~1~150~1~Elwynn Forest
177~Look To The Stars~20~1~150~1~Duskwood
145~Messenger to Darkshire~18~1~150~1~Redridge Mountains
228~Mor'Ladim~25~~150~1~Duskwood
334~Package for Thurman~1~1~150~1~Stormwind City
86~Pie for Billy~5~1~150~1~Elwynn Forest
52~Protect the Frontier~7~1~150~1~Elwynn Forest
109~Report to Gryan Stoutmantle~9~1~150~1~Elwynn Forest
286~Return the Statuette~20~1~150~1~Wetlands
127~Selling Fish~16~1~150~1~Redridge Mountains
1395~Supplies for Nethergarde~40~1~150~1~Duskwood
505~Syndicate Assassins~26~1~150~1~Alterac Mountains
434~The Attack!~16~1~150~1~Stormwind City
289~The Cursed Crew~22~1~150~1~Wetlands
25417~The Doomsday Plan~5~~150~1~Stormwind City
62~The Fargodeep Mine~4~1~150~1~Elwynn Forest
68~The Legend of Stalvan~22~1~150~1~Duskwood
70~The Legend of Stalvan~22~1~150~1~Duskwood
125~The Lost Tools~15~1~150~1~Redridge Mountains
1324~The Missing Diplomat~28~1~150~1~Stormwind City
56~The Night Watch~18~1~150~1~Duskwood
203~The Second Rebellion~30~1~150~1~Stranglethorn Vale
178~Theocritus' Retrieval~15~1~150~1~Redridge Mountains
332~Wine Shop Advert~1~1~150~1~Stormwind City
226~Wolves at Our Heels~19~1~150~1~Duskwood
221~Worgen in the Woods~23~1~150~1~Duskwood
222~Worgen in the Woods~23~1~150~1~Duskwood
1075~A Scroll from Mauren~17~1~75~1~Stonetalon Mountains
9506~A Small Start~5~1~75~1~Azuremyst Isle
783~A Threat Within~1~1~75~1~Northshire Valley
5022~Better Late Than Never~50~1~75~1~Western Plaguelands
14033~Candied Sweet Potatoes~1~1~75~1~Pilgrim's Bounty
112~Collecting Kelp~5~1~75~1~Elwynn Forest
3101~Consecrated Letter~1~1~75~1~Paladin
6281~Continue to Stormwind~10~1~75~1~Westfall
14028~Cranberry Chutney~1~1~75~1~Pilgrim's Bounty
469~Daily Delivery~18~1~75~1~Wetlands
164~Deliveries to Sven~17~1~75~1~Duskwood
45~Discover Rolf's Fate~7~1~75~1~Elwynn Forest
1052~Down the Scarlet Path~34~1~75~1~Desolace
93~Dusky Crab Cakes~17~1~75~1~Duskwood
5261~Eagan Peltskinner~1~1~75~1~Northshire Valley
511~Encrypted Letter~30~1~75~1~Alterac Mountains
3102~Encrypted Letter~1~1~75~1~Rogue
453~Finding the Shadowy Figure~20~1~75~1~Duskwood
11360~Fire Brigade Practice~1~~75~1~Seasonal
510~Foreboding Plans~26~1~75~1~Alterac Mountains
35~Further Concerns~7~1~75~1~Elwynn Forest
525~Further Mysteries~30~1~75~1~Alterac Mountains
3104~Glyphic Letter~1~1~75~1~Mage
3103~Hallowed Letter~1~1~75~1~Priest
333~Harlan Needs a Resupply~1~1~75~1~Stormwind City
9609~Help Watcher Biggs~30~1~75~1~Swamp of Sorrows
659~Hints of a New Plague?~30~1~75~1~Hillsbrad Foothills
215~Jungle Secrets~30~1~75~1~Stranglethorn Vale
290~Lifting the Curse~22~1~75~1~Wetlands
602~Magical Analysis~32~1~75~1~Stranglethorn Vale
120~Messenger to Stormwind~14~1~75~1~Redridge Mountains
143~Messenger to Westfall~14~1~75~1~Redridge Mountains
3904~Milly's Harvest~2~1~75~1~Northshire Valley
54~Report to Goldshire~1~1~75~1~Northshire Valley
347~Rethban Ore~20~1~75~1~Stormwind City
5217~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5220~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5223~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
5226~Return to Chillwind Camp~50~1~75~1~Western Plaguelands
240~Return to Jitters~17~1~75~1~Duskwood
119~Return to Verner~13~~75~1~Redridge Mountains
285~Search More Hovels~20~1~75~1~Wetlands
3100~Simple Letter~1~1~75~1~Warrior
14023~Spice Bread Stuffing~1~1~75~1~Pilgrim's Bounty
198~Supplies to Private Thorsen~30~1~75~1~Stranglethorn Vale
230~Sven's Camp~20~1~75~1~Duskwood
95~Sven's Revenge~20~1~75~1~Duskwood
3105~Tainted Letter~1~1~75~1~Warlock
1041~The Caravan Road~25~1~75~1~Ashenvale
132~The Defias Brotherhood~14~1~75~1~Westfall
135~The Defias Brotherhood~14~1~75~1~Westfall
7646~The Divination Scryer~60~1~75~1~Paladin
270~The Doomed Fleet~20~1~75~1~Duskwood
292~The Eye of Paleth~22~1~75~1~Wetlands
165~The Hermit~17~1~75~1~Duskwood
328~The Hidden Key~30~1~75~1~Stranglethorn Vale
67~The Legend of Stalvan~22~1~75~1~Duskwood
74~The Legend of Stalvan~22~1~75~1~Duskwood
75~The Legend of Stalvan~22~1~75~1~Duskwood
1249~The Missing Diplomat~28~1~75~1~Stormwind City
1264~The Missing Diplomat~28~1~75~1~Stormwind City
1447~The Missing Diplomat~28~1~75~1~Stormwind City
329~The Spy Revealed!~30~1~75~1~Stranglethorn Vale
373~The Unsent Letter~16~1~75~1~Stormwind City
7639~To Show Due Judgment~60~1~75~1~Paladin
36~Westfall Stew~9~1~75~1~Westfall
173~Worgen in the Woods~23~1~75~1~Duskwood
6181~A Swift Message~10~1~25~1~Westfall
325~Armed and Ready~20~~25~1~Duskwood
522~Assassin's Contract~30~1~25~1~Alterac Mountains
84~Back to Billy~5~1~25~1~Elwynn Forest
344~Brother Paxton~20~1~25~1~Stormwind City
395~Brotherhood's End~16~1~25~1~Stormwind City
59~Cloth and Leather Armor~7~1~25~1~Elwynn Forest
6261~Dungar Longdrink~10~1~25~1~Westfall
244~Encroaching Gnolls~11~1~25~1~Redridge Mountains
560~Farren's Proof~25~1~25~1~Hillsbrad Foothills
37~Find the Lost Guards~7~1~25~1~Elwynn Forest
345~Ink Supplies~20~1~25~1~Stormwind City
2746~Items of Some Consequence~16~1~25~1~Stormwind City
5~Jitters' Growling Gut~17~1~25~1~Duskwood
321~Lightforge Iron~20~~25~1~Duskwood
85~Lost Necklace~5~1~25~1~Elwynn Forest
1363~Mazen's Behest~37~1~25~1~Stormwind City
146~Messenger to Darkshire~18~1~25~1~Redridge Mountains
121~Messenger to Stormwind~14~1~25~1~Redridge Mountains
144~Messenger to Westfall~14~1~25~1~Redridge Mountains
227~Morgan Ladimore~25~1~25~1~Duskwood
1260~Morgan Stern~33~1~25~1~Dustwallow Marsh
107~Note to William~5~1~25~1~Elwynn Forest
163~Raven Hill~17~1~25~1~Duskwood
281~Reclaiming Goods~20~1~25~1~Wetlands
71~Report to Thomas~7~1~25~1~Elwynn Forest
2158~Rest and Relaxation~1~1~25~1~Elwynn Forest
268~Return to Sven~20~1~25~1~Duskwood
269~Seeking Wisdom~20~1~25~1~Duskwood
393~Shadow of the Past~16~1~25~1~Stormwind City
538~Southshore~20~1~25~1~Stormwind City
111~Speak with Gramma~5~1~25~1~Elwynn Forest
9672~The Bloodcurse Legacy~15~1~25~1~Bloodmyst Isle
9751~The Bloodcurse Legacy~15~1~25~1~Bloodmyst Isle
123~The Collector~7~1~25~1~Elwynn Forest
392~The Curious Visitor~16~1~25~1~Stormwind City
229~The Daughter Who Lived~25~1~25~1~Duskwood
141~The Defias Brotherhood~14~1~25~1~Westfall
66~The Legend of Stalvan~22~1~25~1~Duskwood
69~The Legend of Stalvan~22~1~25~1~Duskwood
78~The Legend of Stalvan~22~1~25~1~Duskwood
79~The Legend of Stalvan~22~1~25~1~Duskwood
80~The Legend of Stalvan~22~1~25~1~Duskwood
97~The Legend of Stalvan~22~1~25~1~Duskwood
1423~The Lost Supplies~30~1~25~1~Swamp of Sorrows
1248~The Missing Diplomat~28~1~25~1~Stormwind City
1266~The Missing Diplomat~28~1~25~1~Stormwind City
1219~The Orc Report~30~1~25~1~Dustwallow Marsh
118~The Price of Shoes~14~~25~1~Redridge Mountains
284~The Search Continues~20~1~25~1~Wetlands
262~The Shadowy Figure~20~1~25~1~Duskwood
225~The Weathered Grave~25~1~25~1~Duskwood
1477~Vital Supplies~40~1~25~1~Stormwind City
239~Westbrook Garrison Needs Help!~6~1~25~1~Elwynn Forest
106~Young Lovers~5~1~25~1~Elwynn Forest
5066~A Call to Arms: The Plaguelands!~50~1~10~1~Stormwind City
5090~A Call to Arms: The Plaguelands!~50~1~10~1~Ironforge
5091~A Call to Arms: The Plaguelands!~50~1~10~1~Darnassus
10373~A Call to Arms: The Plaguelands!~50~1~10~1~The Exodar
40~A Fishy Peril~7~1~10~1~Elwynn Forest
13684~A Valiant Of Stormwind~77~1~10~1~Argent Tournament
11356~Costumed Orphan Matron~1~~10~1~Seasonal
7638~Lord Grayson Shadowbreaker~60~1~10~1~Paladin
7670~Lord Grayson Shadowbreaker~60~1~10~1~Paladin
4766~Mayara Brightwing~57~1~10~1~Blackrock Spire
3903~Milly Osworth~2~1~10~1~Northshire Valley
14022~Pilgrim's Bounty~1~~10~1~Pilgrim's Bounty
343~Speaking of Fortitude~20~1~10~1~Stormwind City
13371~The Killing Time~71~1~10~1~Dragonblight
5215~The Scourge Cauldrons~50~1~10~1~Western Plaguelands
13593~Valiant Of Stormwind~77~1~10~1~Argent Tournament
13603~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13592~A Valiant's Field Training~77~1~250~2~Argent Tournament
13600~A Worthy Weapon~77~1~250~2~Argent Tournament
13847~At The Enemy's Gates~77~1~250~2~Argent Tournament
13616~The Edge Of Winter~77~1~250~2~Argent Tournament
13665~The Grand Melee~77~1~250~2~Argent Tournament
14055~She Says Potato~1~1~150~2~Pilgrim's Bounty
14053~We're Out of Cranberry Chutney Again?~1~1~150~2~Pilgrim's Bounty
7366~The Archbishop's Mercy~200~1~500~5~Alterac Valley
8822~Ten Commendation Signets~1~1~150~5~Reputation
8837~Ten Commendation Signets~1~1~150~5~Reputation
7796~Additional Runecloth~50~1~75~5~Stormwind City
7426~One Man's Love~200~~10~5~Alterac Valley
8814~One Commendation Signet~1~1~5~5~Reputation
8836~One Commendation Signet~1~1~5~5~Reputation
]] },
{ "Syndicate", 0, 0,
[[
Myrokos Silentform~Hillsbrad Foothills, Tarren Mill~25~4~~57
Carlo Aurelius, Fahrad, Lord Jorach Ravenholdt and 7 more~Hillsbrad Foothills, Tarren Mill~5~4~~62
]], [[

]] },
{ "The Aldor", 0, 0,
[[

]], [[
10551~Allegiance to the Aldor~60~~3500~1~Shattrath City
10409~Deathblow to the Legion~67~~1000~1~Netherstorm
10651~Varedis Must Be Stopped~68~~1000~1~Shadowmoon Valley
10420~A Cleansing Light~64~~350~1~Shattrath City
10020~A Cure for Zahlia~62~~350~1~Shattrath City
10404~Against the Legion~67~1~350~1~Netherstorm
10407~Socrethar's Shadow~67~~350~1~Netherstorm
10380~A Dark Pact~67~~250~1~Netherstorm
10637~A Necessary Distraction~68~~250~1~Shadowmoon Valley
10246~Attack on Manaforge Coruu~67~~250~1~Netherstorm
10241~Distraction at Manaforge B'naar~67~~250~1~Netherstorm
10587~Karabor Training Grounds~68~~250~1~Shadowmoon Valley
10325~Marks of Kil'jaeden~62~~250~1~Shattrath City
10653~Marks of Sargeras~68~~250~1~Shattrath City
10826~Marks of Sargeras~68~~250~1~Shattrath City
10313~Measuring Warp Energies~67~~250~1~Netherstorm
10571~Oronu the Elder~68~~250~1~Shadowmoon Valley
10816~Reclaiming Holy Grounds~68~~250~1~Shadowmoon Valley
10021~Restoring the Light~62~~250~1~Shattrath City
10323~Shutting Down Manaforge Ara~67~~250~1~Netherstorm
10299~Shutting Down Manaforge B'naar~67~~250~1~Netherstorm
10321~Shutting Down Manaforge Coruu~67~~250~1~Netherstorm
10322~Shutting Down Manaforge Duro~67~~250~1~Netherstorm
10017~Strained Supplies~62~~250~1~Shattrath City
10328~Sunfury Briefings~67~~250~1~Netherstorm
10568~Tablets of Baa'ri~68~~250~1~Shadowmoon Valley
10574~The Ashtongue Corruptors~68~~250~1~Shadowmoon Valley
10619~The Ashtongue Tribe~68~~250~1~Shadowmoon Valley
10381~Aldor No More~67~~150~1~Netherstorm
10410~Ishanah's Help~67~~150~1~Netherstorm
10640~Altruis~68~~75~1~Nagrand
10245~B'naar Console Transcription~67~~75~1~Netherstorm
10243~Naaru Technology~67~~75~1~Netherstorm
10650~Return to the Aldor~68~~75~1~Shadowmoon Valley
10029~The Spirits Are Calling~63~~75~1~Terokkar Forest
10575~The Warden's Cage~68~~75~1~Shadowmoon Valley
10431~Outside Assistance~67~~25~1~Netherstorm
11038~Assist Exarch Orelis~67~~10~1~Shattrath City
10554~Ishanah~60~~10~1~Shattrath City
10421~Fel Armaments~64~~350~5~Shattrath City
10326~More Marks of Kil'jaeden~62~~250~5~Shattrath City
10654~More Marks of Sargeras~68~~250~5~Shattrath City
10827~More Marks of Sargeras~68~~250~5~Shattrath City
10019~More Venom Sacs~62~~250~5~Shattrath City
10327~Single Mark of Kil'jaeden~62~~25~5~Shattrath City
10655~Single Mark of Sargeras~68~~25~5~Shattrath City
10828~Single Mark of Sargeras~68~~25~5~Shattrath City
]] },
{ "The Ashen Verdict", 0, 0,
[[
The Lich King~Icecrown Citadel (Heroic)~3000~8~~83
The Lich King~Icecrown Citadel~1500~8~~83
The Lich King~Icecrown Citadel (Heroic)~1500~8~~83
Blood-Queen Lana'thel, Festergut, Lady Deathwhisper and 3 more~Icecrown Citadel (Heroic)~500~8~~83
Sindragosa~No fixed spawn (Heroic)~500~8~~83
Sister Svalna~Icecrown Citadel~450~8~~82
Sister Svalna~Icecrown Citadel (Heroic)~450~8~~82
Blood-Queen Lana'thel, Deathbringer Saurfang, Festergut and 6 more~Icecrown Citadel~250~8~~83
Blood-Queen Lana'thel, Deathbringer Saurfang, Festergut and 5 more~Icecrown Citadel (Heroic)~250~8~~83
Sindragosa~No fixed spawn~250~8~~83
Sindragosa~No fixed spawn (Heroic)~250~8~~83
Prince Keleseth, Prince Taldaram, Prince Valanar~Icecrown Citadel (Heroic)~165~8~~83
Precious, Rimefang, Spinestalker and 1 more~Icecrown Citadel~150~8~~82
Precious, Rimefang, Spinestalker and 1 more~Icecrown Citadel (Heroic)~150~8~~82
Prince Keleseth, Prince Taldaram, Prince Valanar~Icecrown Citadel~83~8~~83
Prince Keleseth, Prince Taldaram, Prince Valanar~Icecrown Citadel (Heroic)~83~8~~83
Deathbound Ward, Deathspeaker High Priest, Decaying Colossus and 2 more~Icecrown Citadel~50~8~~82
Deathbound Ward, Deathspeaker High Priest, Decaying Colossus and 2 more~Icecrown Citadel (Heroic)~50~8~~82
Spire Frostwyrm~No fixed spawn~50~8~~82
Spire Frostwyrm~No fixed spawn (Heroic)~50~8~~82
Blighted Abomination, Pustulating Horror~Icecrown Citadel~30~8~~80
Blighted Abomination, Pustulating Horror~Icecrown Citadel (Heroic)~30~8~~80
Ancient Skeletal Soldier, Darkfallen Advisor, Darkfallen Archmage and 17 more~Icecrown Citadel~15~8~~82
Ancient Skeletal Soldier, Darkfallen Advisor, Darkfallen Archmage and 17 more~Icecrown Citadel (Heroic)~15~8~~82
Frostwarden Sorceress, Frostwarden Warrior, Nerub'ar Broodling and 2 more~No fixed spawn~15~8~~80
Frostwarden Sorceress, Frostwarden Warrior, Nerub'ar Broodling and 2 more~No fixed spawn (Heroic)~15~8~~80
Frostwing Whelp, Ymirjar Battle-Maiden, Ymirjar Deathbringer and 3 more~Icecrown Citadel~2~8~~80
Frostwing Whelp, Ymirjar Battle-Maiden, Ymirjar Deathbringer and 3 more~Icecrown Citadel (Heroic)~2~8~~80
Corrupted Ymirjar, Plagued Zombie~No fixed spawn~2~8~~80
Corrupted Ymirjar, Plagued Zombie~No fixed spawn (Heroic)~2~8~~80
]], [[
24549~Shadowmourne...~80~~3000~1~Icecrown Citadel
24748~The Lich King's Last Stand~80~~3000~1~Icecrown Citadel
24547~A Feast of Souls~80~~350~1~Icecrown Citadel
24756~Blood Infusion~80~~350~1~Icecrown Citadel
24757~Frost Infusion~80~~350~1~Icecrown Citadel
24545~The Sacred and the Corrupt~80~~350~1~Icecrown Citadel
24548~The Splintered Throne~80~~350~1~Icecrown Citadel
24749~Unholy Infusion~80~~350~1~Icecrown Citadel
24815~Choose Your Path~80~~250~1~Icecrown Citadel
24912~Empowerment~80~~250~1~Icecrown Citadel
24916~Jaina's Locket~80~~250~1~Icecrown Citadel
24915~Mograine's Reunion~80~~250~1~Icecrown Citadel
24917~Muradin's Lament~80~~250~1~Icecrown Citadel
24827~Path of Courage~80~~250~1~Icecrown Citadel
24834~Path of Courage~80~~250~1~Icecrown Citadel
24835~Path of Courage~80~~250~1~Icecrown Citadel
24823~Path of Destruction~80~~250~1~Icecrown Citadel
24828~Path of Destruction~80~~250~1~Icecrown Citadel
24829~Path of Destruction~80~~250~1~Icecrown Citadel
25239~Path of Might~80~~250~1~Icecrown Citadel
25240~Path of Might~80~~250~1~Icecrown Citadel
25242~Path of Might~80~~250~1~Icecrown Citadel
24826~Path of Vengeance~80~~250~1~Icecrown Citadel
24832~Path of Vengeance~80~~250~1~Icecrown Citadel
24833~Path of Vengeance~80~~250~1~Icecrown Citadel
24825~Path of Wisdom~80~~250~1~Icecrown Citadel
24830~Path of Wisdom~80~~250~1~Icecrown Citadel
24831~Path of Wisdom~80~~250~1~Icecrown Citadel
24914~Personal Property~80~~250~1~Icecrown Citadel
24743~Shadow's Edge~80~~250~1~Icecrown Citadel
24918~Sylvanas' Vengeance~80~~250~1~Icecrown Citadel
24919~The Lightbringer's Redemption~80~~250~1~Icecrown Citadel
24874~Blood Quickening~80~~350~3~Icecrown Citadel
24879~Blood Quickening~80~~350~3~Icecrown Citadel
24869~Deprogramming~80~~350~3~Icecrown Citadel
24875~Deprogramming~80~~350~3~Icecrown Citadel
24873~Residue Rendezvous~80~~350~3~Icecrown Citadel
24878~Residue Rendezvous~80~~350~3~Icecrown Citadel
24872~Respite for a Tormented Soul~80~~350~3~Icecrown Citadel
24880~Respite for a Tormented Soul~80~~350~3~Icecrown Citadel
24870~Securing the Ramparts~80~~350~3~Icecrown Citadel
24871~Securing the Ramparts~80~~350~3~Icecrown Citadel
24876~Securing the Ramparts~80~~350~3~Icecrown Citadel
24877~Securing the Ramparts~80~~350~3~Icecrown Citadel
]] },
{ "The Consortium", 0, 0,
[[
Nexus-Prince Shaffar, Pandemonius, Tavarok~Mana-Tombs (Heroic)~250~8~~72
Yor~No fixed spawn~250~8~~70
Nexus-Prince Shaffar, Pandemonius, Tavarok~Mana-Tombs~70~7~~66
Nexus Terror~Mana-Tombs (Heroic)~22.5~8~~70
Ethereal Beacon, Ethereal Crypt Raider, Ethereal Darkcaster and 6 more~Mana-Tombs (Heroic)~15~8~~72
Arcane Fiend, Ethereal Wraith~No fixed spawn (Heroic)~15~8~~72
Nexus Terror~Mana-Tombs~10~5~~64
Ethereal Beacon, Ethereal Crypt Raider, Ethereal Darkcaster and 6 more~Mana-Tombs~7~5~~66
Arcane Fiend, Ethereal Wraith~No fixed spawn~7~5~~65
Cryo-Engineer Sha'heen~No fixed spawn~7~7~~66
Ethereal Apprentice, Shadow Lord Xiraxis~No fixed spawn~7~8~~66
Mana Leech~Mana-Tombs (Heroic)~3~8~~70
Mana Leech~Mana-Tombs~1~5~~64
]], [[
10973~A Thousand Worlds~70~~500~1~Netherstorm
10439~Dimensius the All-Devouring~68~~500~1~Netherstorm
10276~Full Triangle~67~~500~1~Netherstorm
10408~Nexus-King Salhadaar~68~~500~1~Netherstorm
10218~Someone Else's Hard Work Pays Off~64~~500~1~Mana Tombs
10974~Stasis Chambers of Bash'ir~70~~500~1~Blade's Edge Mountains
10977~Stasis Chambers of the Mana-Tombs~70~~500~1~Mana Tombs
10976~The Mark of the Nexus-King~70~~500~1~Blade's Edge Mountains
10165~Undercutting the Competition~64~~500~1~Mana Tombs
10970~A Mission of Mercy~70~~350~1~Netherstorm
10310~Sabotage the Warp-Gate!~68~~350~1~Netherstorm
10216~Safety Is Job One~64~~350~1~Mana Tombs
10857~Teleport This!~67~~350~1~Netherstorm
9914~A Head Full of Ivory~64~~250~1~Nagrand
10262~A Heap of Ethereals~67~~250~1~Netherstorm
10270~A Not-So-Modest Proposal~68~~250~1~Netherstorm
10436~All Clear!~67~~250~1~Netherstorm
10353~Arconus the Insatiable~68~~250~1~Netherstorm
10422~Captain Tyralius~68~~250~1~Netherstorm
10265~Consortium Crystal Collection~67~~250~1~Netherstorm
10418~Deal With the Saboteurs~67~~250~1~Netherstorm
10318~Dealing with the Overmaster~68~~250~1~Netherstorm
10406~Delivering the Message~68~~250~1~Netherstorm
10411~Electro-Shock Goodness!~68~~250~1~Netherstorm
10425~Escape from the Staging Grounds~68~~250~1~Netherstorm
10971~Ethereum Secrets~70~~250~1~Netherstorm
10855~Fel Reavers, No Thanks!~67~~250~1~Netherstorm
9900~Gava'xi~65~~250~1~Nagrand
10293~Hitting the Motherlode~67~~250~1~Netherstorm
10290~In Search of Farahlite~68~~250~1~Netherstorm
10899~Master of Transmutation~68~~250~1~Alchemy
9925~Matters of Security~64~~250~1~Nagrand
10292~More Power!~67~~250~1~Netherstorm
10315~Neutralizing the Nethermancers~68~~250~1~Netherstorm
10348~New Opportunities~67~~250~1~Netherstorm
9893~Obsidian Warbeads~64~~250~1~Nagrand
10438~On Nethery Wings~68~~250~1~Netherstorm
10385~Potential for Brain Damage = High~68~~250~1~Netherstorm
10437~Recipe for Destruction~68~~250~1~Netherstorm
10267~Rightful Repossession~67~~250~1~Netherstorm
10405~S-A-B-O-T-A-G-E~68~~250~1~Netherstorm
9882~Stealing from Thieves~64~~250~1~Nagrand
10335~Surveying the Ruins~68~~250~1~Netherstorm
10856~The Best Defense~67~~250~1~Netherstorm
10339~The Ethereum~70~~250~1~Netherstorm
10345~The Flesh Lies...~68~~250~1~Netherstorm
10413~The Horrors of Pollution~68~~250~1~Netherstorm
10336~The Minions of Culuthas~68~~250~1~Netherstorm
10269~Triangulation Point One~67~~250~1~Netherstorm
10275~Triangulation Point Two~67~~250~1~Netherstorm
10205~Warp-Raider Nesaad~67~~250~1~Netherstorm
10417~Run a Diagnostic!~67~~150~1~Netherstorm
10268~An Audience with the Prince~67~~75~1~Netherstorm
10384~Ethereum Data~68~~75~1~Netherstorm
10266~Request for Assistance~67~~25~1~Netherstorm
10263~Assisting the Consortium~67~~10~1~Netherstorm
10264~Assisting the Consortium~67~~10~1~Netherstorm
10311~Drijya Needs Your Help~68~~10~1~Netherstorm
10969~Seek Out Ameer~70~~10~1~Netherstorm
9913~The Consortium Needs You!~64~~10~1~Nagrand
11373~Wanted: Shaffar's Wondrous Pendant~70~~500~2~Auchindoun
11369~Wanted: A Black Stalker Egg~70~~350~2~Coilfang Reservoir
11384~Wanted: A Warp Splinter Clipping~70~~350~2~Tempest Keep
11382~Wanted: Aeonus's Hourglass~70~~350~2~Caverns of Time
11363~Wanted: Bladefist's Seal~70~~350~2~Hellfire Citadel
11362~Wanted: Keli'dan's Feathered Stave~70~~350~2~Hellfire Citadel
11375~Wanted: Murmur's Whisper~70~~350~2~Auchindoun
11354~Wanted: Nazan's Riding Crop~70~~350~2~Hellfire Citadel
11386~Wanted: Pathaleon's Projector~70~~350~2~Tempest Keep
11378~Wanted: The Epoch Hunter's Head~70~~350~2~Caverns of Time
11374~Wanted: The Exarch's Soul Gem~70~~350~2~Auchindoun
11372~Wanted: The Headfeathers of Ikiss~70~~350~2~Auchindoun
11368~Wanted: The Heart of Quagmirran~70~~350~2~Coilfang Reservoir
11388~Wanted: The Scroll of Skyriss~70~~350~2~Tempest Keep
11499~Wanted: The Signet Ring of Prince Kael'thas~70~~350~2~Magisters Terrace
11370~Wanted: The Warlord's Treatise~70~~350~2~Coilfang Reservoir
11389~Wanted: Arcatraz Sentinels~70~~250~2~Tempest Keep
11371~Wanted: Coilfang Myrmidons~70~~250~2~Coilfang Reservoir
11376~Wanted: Malicious Instructors~70~~250~2~Auchindoun
11383~Wanted: Rift Lords~70~~250~2~Caverns of Time
11364~Wanted: Shattered Hand Centurions~70~~250~2~Hellfire Citadel
11500~Wanted: Sisters of Torment~70~~250~2~Magisters Terrace
11385~Wanted: Sunseeker Channelers~70~~250~2~Tempest Keep
11387~Wanted: Tempest-Forge Destroyers~70~~250~2~Tempest Keep
10981~Nexus-Prince Shaffar's Personal Chamber~70~~500~5~Mana Tombs
10975~Purging the Chambers of Bash'ir~70~~500~5~Blade's Edge Mountains
10308~Another Heap of Ethereals~67~~250~5~Netherstorm
10972~Ethereum Prisoner I.D. Catalogue~70~~250~5~Netherstorm
9883~More Crystal Fragments~64~~250~5~Nagrand
9915~More Heads Full of Ivory~64~~250~5~Nagrand
9892~More Obsidian Warbeads~64~~250~5~Nagrand
]] },
{ "The Defilers", 2, 0,
[[

]], [[
8121~Take Four Bases~60~2~1000~1~Arathi Basin
10532~Cut Arathor Supply Lines~70~~500~1~Arathi Basin
8122~Take Five Bases~60~2~500~1~Arathi Basin
8120~The Battle for Arathi Basin!~50~2~500~1~Arathi Basin
8169~The Battle for Arathi Basin!~40~2~500~1~Arathi Basin
8170~The Battle for Arathi Basin!~30~2~500~1~Arathi Basin
8171~The Battle for Arathi Basin!~20~2~500~1~Arathi Basin
8370~Conquering Arathi Basin~20~2~250~1~Arathi Basin
8436~Conquering Arathi Basin~30~2~250~1~Arathi Basin
8437~Conquering Arathi Basin~40~2~250~1~Arathi Basin
8438~Conquering Arathi Basin~50~2~250~1~Arathi Highlands
8439~Conquering Arathi Basin~60~2~250~1~Arathi Basin
10533~More Resource Crates~70~~75~1~Arathi Basin
8265~Defiler's Advanced Care Package~45~2~10~1~Arathi Basin
8263~Defiler's Basic Care Package~25~2~10~1~Arathi Basin
8264~Defiler's Standard Care Package~35~2~10~1~Arathi Basin
8124~More Resource Crates~50~2~75~5~Arathi Basin
8163~More Resource Crates~40~2~75~5~Arathi Basin
8164~More Resource Crates~30~2~75~5~Arathi Basin
8165~More Resource Crates~20~2~75~5~Arathi Basin
8300~More Resource Crates~60~2~75~5~Arathi Basin
]] },
{ "The Frostborn", 1, 0,
[[

]], [[
12973~The Brothers Bronzebeard~77~1~500~1~The Storm Peaks
13417~The Brothers Bronzebeard~77~~500~1~The Storm Peaks
12879~Fury of the Frostborn King~77~1~350~1~The Storm Peaks
12868~Sirana Iceshriek~77~1~350~1~The Storm Peaks
12875~An Experienced Guide~77~1~250~1~The Storm Peaks
12867~Baby Stealers~77~1~250~1~The Storm Peaks
12874~Fervor of the Frostborn~77~1~250~1~The Storm Peaks
12865~Loyal Companions~77~1~250~1~The Storm Peaks
12864~Missing Scouts~77~1~250~1~The Storm Peaks
12866~Stemming the Aggressors~77~1~250~1~The Storm Peaks
12877~The Lonesome Watcher~77~1~250~1~The Storm Peaks
12876~Unwelcome Guests~77~1~250~1~The Storm Peaks
12871~Aid from the Explorers' League~77~1~10~1~The Storm Peaks
12863~Offering Thanks~77~1~10~1~The Storm Peaks
12873~The Frostborn King~77~1~10~1~The Storm Peaks
12869~Pushed Too Far~77~1~250~2~The Storm Peaks
]] },
{ "The Hand of Vengeance", 2, 0,
[[

]], [[
11399~Bring Down Those Shields~69~2~350~1~Howling Fjord
12285~Do Unto Others~71~2~350~1~Dragonblight
11233~Landing the Killing Blow~68~2~350~1~Howling Fjord
11303~The Ambush~68~2~350~1~Howling Fjord
12273~The Denouncement~71~2~350~1~Dragonblight
12274~A Fall From Grace~71~2~250~1~Dragonblight
12240~A Means to an End~71~2~250~1~Dragonblight
11305~A Tailor-Made Formula~68~2~250~1~Howling Fjord
12482~Against Nifflevar~68~2~250~1~Howling Fjord
11397~And You Thought Murlocs Smelled Bad!~69~2~250~1~Howling Fjord
11283~Baleheim Bodycount~68~2~250~1~Howling Fjord
12304~Beachfront Property~71~2~250~1~Dragonblight
12232~Bombard the Ballistae~71~2~250~1~Dragonblight
11301~Brains! Brains! Brains!~69~2~250~1~Howling Fjord
11280~Draconis Gastritis~68~2~250~1~Howling Fjord
12200~Emerald Dragon Tears~71~2~250~1~Dragonblight
12243~Fire Upon the Waters~71~2~250~1~Dragonblight
12214~Fresh Remounts~71~2~250~1~Dragonblight
12303~Funding the War Effort~71~2~250~1~Dragonblight
11279~Green Eggs and Whelps~68~2~250~1~Howling Fjord
11232~Guide Our Sights~68~2~250~1~Howling Fjord
11227~Let Them Eat Crow~68~2~250~1~Howling Fjord
12211~Let Them Not Rise!~71~2~250~1~Dragonblight
12209~Materiel Plunder~71~2~250~1~Dragonblight
12234~Need to Know~71~2~250~1~Dragonblight
12245~No Mercy for the Captured~71~2~250~1~Dragonblight
12218~Spread the Good Word~71~2~250~1~Dragonblight
12230~Stealing from the Siegesmiths~71~2~250~1~Dragonblight
12188~The Forsaken Blight and You: How Not to Die~71~2~250~1~Dragonblight
12260~The Perfect Dissemblance~71~2~250~1~Dragonblight
12239~The Spy in New Hearthglen~71~2~250~1~Dragonblight
12283~The Truth Will Out~71~2~250~1~Dragonblight
12252~Torture the Torturer~71~2~250~1~Dragonblight
12205~Wanted: The Scarlet Onslaught~71~2~250~1~Dragonblight
11270~War is Hell~68~2~250~1~Howling Fjord
11298~What's in That Brew?~69~2~250~1~Howling Fjord
12254~Without a Prayer~71~2~250~1~Dragonblight
11306~Apply Heat and Stir~68~2~150~1~Howling Fjord
11221~Reports from the Field~68~2~150~1~Howling Fjord
12221~The Forsaken Blight~71~2~150~1~Dragonblight
13089~Northern Cooking~65~2~75~1~Cooking
11234~Report to Anselm~68~2~75~1~Howling Fjord
12271~The Rod of Compulsion~71~2~75~1~Dragonblight
12952~Gem Perfection~65~2~25~1~Jewelcrafting
12189~Imbeciles Abound!~71~2~25~1~Dragonblight
12206~Blighted Last Rites~71~2~10~1~Dragonblight
12181~Give it a Name~71~2~10~1~Howling Fjord
11398~It's a Scourge Device~69~2~10~1~Howling Fjord
11304~New Agamand~68~2~10~1~Howling Fjord
12488~The High Executor Needs You~73~2~10~1~Dragonblight
12182~To Venomspite!~71~2~10~1~Dragonblight
]] },
{ "The Kalu'ak", 0, 0,
[[

]], [[
12032~Conversing With the Depths~71~~500~1~Dragonblight
11572~Return to Atuik~68~~500~1~Howling Fjord
11626~The Emissary~68~~500~1~Borean Tundra
11458~Avenge Iskaal~69~~350~1~Howling Fjord
11617~Hampering Their Escape~68~~350~1~Borean Tundra
11613~Karuk's Oath~68~~350~1~Borean Tundra
11610~Leading the Ancestors Home~68~~350~1~Borean Tundra
12017~Meat on the Hook~71~~350~1~Dragonblight
11959~Slay Loguhn~71~~350~1~Dragonblight
11510~"Scoodles"~68~~250~1~Howling Fjord
11568~A Return to Resting~68~~250~1~Howling Fjord
11623~A Visit to the Curator~68~~250~1~Borean Tundra
11457~Arming Kamagua~69~~250~1~Howling Fjord
11656~Burn in Effigy~68~2~250~1~Borean Tundra
12030~Elder Mana'loa~71~~250~1~Dragonblight
11456~Feeding the Survivors~69~~250~1~Howling Fjord
12031~Freedom for the Lingering~71~~250~1~Dragonblight
11619~Gamel the Cruel~68~~250~1~Borean Tundra
11660~Horn of the Ancient Mariner~68~2~250~1~Borean Tundra
11655~Into the Mist~68~2~250~1~Borean Tundra
11958~Let Nothing Go To Waste~71~~250~1~Dragonblight
11950~Muahit's Wisdom~68~~250~1~Borean Tundra
11949~Not Without a Fight!~68~~250~1~Borean Tundra
11661~Orabus the Helmsman~68~2~250~1~Borean Tundra
11609~Picking Up the Pieces~68~~250~1~Borean Tundra
11612~Reclaiming the Quarry~68~~250~1~Borean Tundra
11662~Seek Out Karuk!~68~2~250~1~Borean Tundra
12028~Spiritual Insight~71~~250~1~Dragonblight
11567~The Ancient Armor of the Kvaldir~68~~250~1~Howling Fjord
12016~The Bait~71~~250~1~Dragonblight
11504~The Dead Rise!~68~~250~1~Howling Fjord
11512~The Frozen Heart of Isuldof~68~~250~1~Howling Fjord
11605~The Honored Ancestors~68~~250~1~Borean Tundra
11607~The Lost Spirits~68~~250~1~Borean Tundra
11530~The Shield of the Aesirites~68~~250~1~Howling Fjord
11511~The Staff of Storm's Fury~68~~250~1~Howling Fjord
11968~The Tides Turn~68~~250~1~Borean Tundra
12009~Tua'kea's Crab Traps~71~~250~1~Dragonblight
11620~A Father's Words~68~~150~1~Borean Tundra
12471~Cruelty of the Kvaldir~68~~150~1~Borean Tundra
11527~Mutiny on the Mercy~68~~150~1~Howling Fjord
11622~Secrets of Riplash~68~~150~1~Borean Tundra
11529~Sorlof's Booty~68~~150~1~Howling Fjord
11961~Spirits Watch Over Us~68~~150~1~Borean Tundra
11519~The Lost Shield of the Aesirites~68~~150~1~Howling Fjord
11507~Elder Atuik and Kamagua~68~~75~1~Howling Fjord
11621~The Tablet of Leviroth~0~~75~1~Borean Tundra
11573~Orfus of Kamagua~68~1~25~1~Howling Fjord
11509~Street "Cred"~68~~25~1~Howling Fjord
11508~Grezzix Spindlesnap~68~~10~1~Howling Fjord
12011~Signs of Big Watery Trouble~71~~10~1~Dragonblight
12117~Travel to Moa'ki Harbor~68~~10~1~Dragonblight
12118~Travel to Moa'ki Harbor~68~~10~1~Dragonblight
11960~Planning for the Future~71~~500~2~Dragonblight
11945~Preparing for the Worst~68~~500~2~Borean Tundra
11472~The Way to His Heart...~69~~500~2~Howling Fjord
24803~Kalu'ak Fishing Derby~1~~2500~5~Fishing
24806~Better Luck Next Time~1~~75~5~Fishing
]] },
{ "The League of Arathor", 1, 0,
[[

]], [[
8114~Control Four Bases~60~1~1000~1~Arathi Basin
10535~Arathi Basin Resources!~70~~500~1~Arathi Basin
8115~Control Five Bases~60~1~500~1~Arathi Basin
8105~The Battle for Arathi Basin!~50~1~500~1~Arathi Basin
8166~The Battle for Arathi Basin!~40~1~500~1~Arathi Basin
8167~The Battle for Arathi Basin!~30~1~500~1~Arathi Basin
8168~The Battle for Arathi Basin!~20~1~500~1~Arathi Basin
10531~The Battle for Arathi Basin!~50~~500~1~Arathi Basin
8374~Claiming Arathi Basin~20~1~250~1~Arathi Basin
8393~Claiming Arathi Basin~30~1~250~1~Arathi Basin
8394~Claiming Arathi Basin~40~1~250~1~Arathi Basin
8395~Claiming Arathi Basin~50~1~250~1~Arathi Basin
8396~Claiming Arathi Basin~60~1~250~1~Arathi Basin
10536~More Resource Crates~70~~75~1~Arathi Basin
8262~Arathor Advanced Care Package~45~1~10~1~Arathi Basin
8260~Arathor Basic Care Package~25~1~10~1~Arathi Basin
8261~Arathor Standard Care Package~35~1~10~1~Arathi Basin
8081~More Resource Crates~50~1~75~5~Arathi Basin
8157~More Resource Crates~40~1~75~5~Arathi Basin
8158~More Resource Crates~20~1~75~5~Arathi Basin
8159~More Resource Crates~30~1~75~5~Arathi Basin
8298~More Resource Crates~60~1~75~5~Arathi Basin
]] },
{ "The Mag'har", 2, 0,
[[
Boulderfist Crusher, Boulderfist Mage, Boulderfist Mystic and 8 more~Nagrand~10~8~2~68
Warmaul Reaver, Warmaul Shaman, Zorbo the Advisor~Nagrand, Northwind Cleft~10~8~2~66
Boulderfist Hunter~Nagrand, SE~10~8~2~65
Murkblood Brute, Murkblood Putrifier, Murkblood Raider and 1 more~Nagrand, SW~10~8~2~67
Kil'sorrow Invader, Murkblood Twin, Warmaul Champion~No fixed spawn~10~8~2~67
Kil'sorrow Deathsworn~Outland~10~8~2~66
Boulderfist Invader~Terokkar Forest~10~8~2~65
Murkblood Scavenger~Nagrand~2~8~2~64
]], [[
10212~Hero of the Mag'har~66~2~2000~1~Nagrand
9889~Don't Kill the Fat One~64~2~1000~1~Terokkar Forest
9410~A Spirit Guide~60~2~700~1~Hellfire Peninsula
9907~An Audacious Advance~64~2~700~1~Nagrand
10167~Auchindoun...~66~2~700~1~Auchenai Crypts
9946~Cho'war the Pillager~65~2~700~1~Nagrand
9948~Finding the Survivors~65~2~700~1~Nagrand
10045~Material Components~66~2~700~1~Nagrand
9934~Message to Garadar~64~2~700~1~Nagrand
9868~The Totem of Kar'dash~64~2~700~1~Nagrand
9937~Wanted: Durn the Hungerer~66~2~700~1~Nagrand
10168~What the Soul Sees~66~2~700~1~Nagrand
9442~A Debilitating Sickness~60~2~500~1~Hellfire Peninsula
10102~A Secret Revealed~66~2~500~1~Nagrand
10085~A Visit With The Ancestors~66~2~500~1~Nagrand
9447~Administering the Salve~60~2~500~1~Hellfire Peninsula
9891~Because Kilrath is a Coward~64~2~500~1~Nagrand
9916~Bleeding Hollow Supply Crates~64~2~500~1~Nagrand
9441~Envoy to the Mag'har~60~2~500~1~Hellfire Peninsula
9906~Message in a Battle~64~2~500~1~Nagrand
9872~Murkblood Invaders~64~2~500~1~Nagrand
9867~Murkblood Leaders...~64~~500~1~Nagrand
9865~Once Were Warriors~64~2~500~1~Nagrand
10479~Proving Your Strength~65~2~500~1~Nagrand
9910~Standards and Practices~64~2~500~1~Nagrand
10082~The Agitated Ancestors~66~2~500~1~Nagrand
9888~The Impotent Leader~64~2~500~1~Terokkar Forest
10175~Thrall, Son of Durotan~66~2~500~1~Nagrand
9863~Vile Idolatry~64~2~500~1~Nagrand
9935~Wanted: Giselda the Crone~64~2~500~1~Nagrand
9939~Wanted: Zorbo the Advisor~64~2~500~1~Nagrand
9945~War on the Warmaul~65~2~500~1~Nagrand
10101~When Spirits Speak~66~2~500~1~Nagrand
9510~Bristlehide Clefthoof Hides~255~~250~1~Hellfire Peninsula
10107~Diplomatic Measures~64~2~150~1~Nagrand
9866~He Will Walk The Earth...~64~2~75~1~Nagrand
10044~A Visit With the Greatmother~66~2~25~1~Nagrand
9864~The Missing War Party~64~2~25~1~Nagrand
9870~The Throne of the Elements~64~2~25~1~Nagrand
10172~There Is No Hope~66~2~25~1~Nagrand
9944~Missing Mag'hari Procession~65~2~10~1~Nagrand
10170~Return to the Greatmother~66~2~10~1~Nagrand
9890~Success!~64~2~10~1~Terokkar Forest
10171~The Inconsolable Chieftain~66~2~10~1~Nagrand
10081~To Meet Mother Kashur~66~2~10~1~Nagrand
11503~Enemies, Old and New~64~2~500~2~Nagrand
10478~More Warbeads!~65~2~500~5~Nagrand
]] },
{ "The Oracles", 0, 0,
[[

]], [[
12576~Forced Hand~76~~350~1~Sholazar Basin
12570~Fortunate Misunderstandings~76~~350~1~Sholazar Basin
12572~Gods like Shiny Things~76~~350~1~Sholazar Basin
12579~Lifeblood of the Mosswalker Shrine~76~~350~1~Sholazar Basin
12571~Make the Bad Snake Go Away~76~~350~1~Sholazar Basin
12573~Making Peace~76~~350~1~Sholazar Basin
12575~The Lost Mistwhisper Treasure~76~~350~1~Sholazar Basin
12580~The Mosswalker Savior~76~~350~1~Sholazar Basin
12574~Back So Soon?~76~~250~1~Sholazar Basin
12577~Home Time!~76~~250~1~Sholazar Basin
12578~The Angry Gorloc~76~~250~1~Sholazar Basin
12761~Mastery of the Crystals~76~~700~2~Sholazar Basin
12762~Power of the Great Ones~76~~700~2~Sholazar Basin
12705~Will of the Titans~76~~700~2~Sholazar Basin
12735~A Cleansing Song~77~~500~2~Sholazar Basin
12704~Appeasing the Great Rain Stone~76~~500~2~Sholazar Basin
12737~Song of Fecundity~77~~500~2~Sholazar Basin
12736~Song of Reflection~77~~500~2~Sholazar Basin
12726~Song of Wind and Water~77~~500~2~Sholazar Basin
]] },
{ "The Scale of the Sands", 0, 0,
[[
Archimonde~Hyjal Summit~1500~8~~73
Anetheron, Azgalor, Kaz'rogal and 1 more~No fixed spawn~375~8~~73
Frost Wyrm~No fixed spawn~60~8~~72
Abomination, Ghoul, Shadowy Necromancer~Hyjal Summit~12~8~~71
Banshee, Crypt Fiend, Fel Stalker and 4 more~No fixed spawn~12~8~~71
]], [[
11087~HYJAL FLAG~70~~3000~1~Caverns of Time
10445~The Vials of Eternity~70~~3000~1~Caverns of Time
13432~The Vials of Eternity~70~~3000~1~Caverns of Time
10474~Champion's Covenant~70~~350~1~Caverns of Time
10470~Champion's Oath~70~~350~1~Caverns of Time
10466~Champion's Vow~70~~350~1~Caverns of Time
10475~Defender's Covenant~70~~350~1~Caverns of Time
10471~Defender's Oath~70~~350~1~Caverns of Time
10467~Defender's Vow~70~~350~1~Caverns of Time
10473~Restorer's Covenant~70~~350~1~Caverns of Time
10469~Restorer's Oath~70~~350~1~Caverns of Time
10465~Restorer's Vow~70~~350~1~Caverns of Time
10472~Sage's Covenant~70~~350~1~Caverns of Time
10468~Sage's Oath~70~~350~1~Caverns of Time
10464~Sage's Vow~70~~350~1~Caverns of Time
10462~Champion's Pledge~70~~250~1~Caverns of Time
10460~Defender's Pledge~70~~250~1~Caverns of Time
10461~Restorer's Pledge~70~~250~1~Caverns of Time
10463~Sage's Pledge~70~~250~1~Caverns of Time
]] },
{ "The Scryers", 0, 0,
[[

]], [[
10552~Allegiance to the Scryers~60~~3500~1~Shattrath City
10507~Turning Point~67~~1000~1~Netherstorm
10692~Varedis Must Be Stopped~68~~1000~1~Shadowmoon Valley
10508~A Gift for Voren'thal~67~~350~1~Netherstorm
10416~Synthesis of Power~64~~350~1~Shattrath City
10197~A Convincing Disguise~67~~250~1~Netherstorm
10688~A Necessary Distraction~68~~250~1~Shadowmoon Valley
10204~Bloodgem Crystals~67~~250~1~Netherstorm
10432~Damning Evidence~67~~250~1~Netherstorm
10412~Firewing Signets~62~~250~1~Shattrath City
10193~High Value Targets~67~~250~1~Netherstorm
10687~Karabor Training Grounds~68~~250~1~Shadowmoon Valley
10341~Kick Them While They're Down~67~~250~1~Netherstorm
10189~Manaforge B'naar~67~~250~1~Netherstorm
10684~Oronu the Elder~68~~250~1~Shadowmoon Valley
10365~Shutting Down Manaforge Ara~67~~250~1~Netherstorm
10329~Shutting Down Manaforge B'naar~67~~250~1~Netherstorm
10330~Shutting Down Manaforge Coruu~67~~250~1~Netherstorm
10338~Shutting Down Manaforge Duro~67~~250~1~Netherstorm
10656~Sunfury Signets~68~~250~1~Shattrath City
10824~Sunfury Signets~68~~250~1~Shadowmoon Valley
10683~Tablets of Baa'ri~68~~250~1~Shadowmoon Valley
10807~The Ashtongue Broken~68~~250~1~Shadowmoon Valley
10685~The Ashtongue Corruptors~68~~250~1~Shadowmoon Valley
10817~The Great Retribution~68~~250~1~Shadowmoon Valley
10024~Voren'thal's Visions~62~~250~1~Shattrath City
10509~Bound for Glory~67~~150~1~Shattrath City
10198~Information Gathering~67~~150~1~Netherstorm
10202~A Defector~67~~75~1~Netherstorm
10689~Altruis~68~~75~1~Nagrand
10169~Losing Gracefully~62~~75~1~Shattrath City
10691~Return to the Scryers~68~~75~1~Shadowmoon Valley
10686~The Warden's Cage~68~~75~1~Shadowmoon Valley
10652~Behind Enemy Lines~67~~10~1~Netherstorm
11039~Report to Spymaster Thalodien~67~~10~1~Shattrath City
10194~Stealth Flight~67~~10~1~Netherstorm
10553~Voren'thal the Seer~60~~10~1~Shattrath City
10419~Arcane Tomes~64~~350~5~Shattrath City
10025~More Basilisk Eyes~62~~250~5~Shattrath City
10415~More Firewing Signets~64~~250~5~Shattrath City
10658~More Sunfury Signets~68~~250~5~Shattrath City
10823~More Sunfury Signets~68~~250~5~Shadowmoon Valley
10414~Single Firewing Signet~64~~25~5~Shattrath City
10659~Single Sunfury Signet~68~~25~5~Shattrath City
10822~Single Sunfury Signet~68~~25~5~Shattrath City
]] },
{ "The Sha'tar", 0, 0,
[[
Harbinger Skyriss~No fixed spawn (Heroic)~250~8~~72
Dalliah the Doomsayer, Wrath-Scryer Soccothrates, Zereketh the Unbound~The Arcatraz (Heroic)~250~8~~72
Commander Sarannis, High Botanist Freywinn, Laj and 2 more~The Botanica (Heroic)~250~8~~72
Gatewatcher Gyro-Kill, Gatewatcher Iron-Hand, Mechano-Lord Capacitus and 2 more~The Mechanar (Heroic)~250~8~~72
Harbinger Skyriss~No fixed spawn~120~8~~72
Dalliah the Doomsayer, Warden Mellichar, Wrath-Scryer Soccothrates and 1 more~The Arcatraz~120~8~~72
Commander Sarannis, High Botanist Freywinn, Laj and 2 more~The Botanica~120~8~~72
Mechano-Lord Capacitus, Nethermancer Sepethrea, Pathaleon the Calculator~The Mechanar~120~8~~72
Gatewatcher Gyro-Kill, Gatewatcher Iron-Hand~The Mechanar~90~8~~72
Eredar Deathbringer~No fixed spawn (Heroic)~30~8~~70
Arcatraz Sentinel, Death Watcher, Entropic Eye and 10 more~The Arcatraz (Heroic)~30~8~~71
Tempest-Forge Destroyer~The Mechanar (Heroic)~30~8~~71
Akkiris Lightning-Waker, Blackwing Drakonaar, Blazing Trickster and 6 more~No fixed spawn~24~8~~72
Arcatraz Sentinel, Death Watcher, Entropic Eye and 10 more~The Arcatraz~24~8~~71
Tempest-Forge Destroyer~The Mechanar~24~8~~71
Sargeron Archer, Sargeron Hellcaller~The Arcatraz (Heroic)~23~8~~70
Sargeron Archer, Sargeron Hellcaller~The Arcatraz~18~8~~70
Arcatraz Defender, Arcatraz Warder, Ethereum Slayer and 1 more~The Arcatraz (Heroic)~15~8~~71
Bloodfalcon, Bloodwarder Falconer, Bloodwarder Greenkeeper and 20 more~The Botanica (Heroic)~15~8~~72
Bloodwarder Centurion, Bloodwarder Physician, Bloodwarder Slayer and 7 more~The Mechanar (Heroic)~15~8~~72
Nether Wraith, Summoned Bloodwarder Mender, Summoned Bloodwarder Reservist~No fixed spawn~12~8~~72
Arcatraz Defender, Arcatraz Warder, Ethereum Life-Binder and 2 more~The Arcatraz~12~8~~70
Ethereum Life-Binder~The Arcatraz (Heroic)~12~8~~70
Bloodfalcon, Bloodwarder Falconer, Bloodwarder Greenkeeper and 18 more~The Botanica~12~8~~71
Bloodwarder Centurion, Bloodwarder Physician, Bloodwarder Slayer and 7 more~The Mechanar~12~8~~71
Mechanar Tinkerer~The Mechanar (Heroic)~8~8~~70
Mechanar Tinkerer~The Mechanar~6~8~~69
Sapling, Thorn Flayer, Thorn Lasher~No fixed spawn~4~8~~72
Frayer, Frayer Wildling, Greater Frayer~The Botanica~4~8~~70
Frayer Wildling~The Botanica (Heroic)~3~8~~70
]], [[
10708~Akama's Promise~68~~1000~1~Shadowmoon Valley
11052~Akama's Promise~68~~1000~1~Shadowmoon Valley
10882~Harbinger of Doom~67~~1000~1~Tempest Keep
10704~How to Break Into the Arcatraz~67~~1000~1~Tempest Keep
11007~Kael'thas and the Verdant Sphere~70~~1000~1~Tempest Keep
10280~Special Delivery to Shattrath City~67~~1000~1~Shattrath City
10781~Battle of the Crimson Watch~68~~500~1~Shadowmoon Valley
10164~Everything Will Be Alright~64~~500~1~Auchenai Crypts
10253~Levixus the Soul Caller~64~~500~1~Auchindoun
11116~Trial of the Naaru: (QUEST FLAG)~70~~500~1~Magtheridons Lair
13430~Trial of the Naaru: Magtheridon~70~~500~1~Magtheridons Lair
10884~Trial of the Naaru: Mercy~70~~500~1~Shattrath City
10885~Trial of the Naaru: Strength~70~~500~1~Shattrath City
10886~Trial of the Naaru: Tenacity~70~~500~1~Shattrath City
10167~Auchindoun...~66~2~350~1~Auchenai Crypts
10923~Evil Draws Near~63~~350~1~Terokkar Forest
10168~What the Soul Sees~66~2~350~1~Nagrand
10985~A Distraction for Akama~70~~250~1~Shadowmoon Valley
13429~A Distraction for Akama~70~~250~1~Shadowmoon Valley
10102~A Secret Revealed~66~2~250~1~Nagrand
10920~For the Fallen~63~~250~1~Terokkar Forest
10926~Return to Sha'tari Base Camp~63~~250~1~Terokkar Forest
10560~Revered Among the Sha'tar~68~~250~1~Tempest Keep (The Eye)
10873~Taken in the Night~63~~250~1~Terokkar Forest
10921~Terokkarantula~63~~250~1~Terokkar Forest
10877~The Dread Relic~63~~250~1~Terokkar Forest
10252~Vision of the Dead~64~~250~1~Nagrand
10231~What Book? I Don't See Any Book.~64~~250~1~Shattrath City
10101~When Spirits Speak~66~2~250~1~Nagrand
10949~Entry Into the Black Temple~70~~150~1~Shadowmoon Valley
10793~The Journal of Val'zareq: Portends of War~68~~150~1~Shadowmoon Valley
10815~The Journal of Val'zareq: Portends of War~68~~150~1~Shadowmoon Valley
10251~The Master's Grand Design?~64~~75~1~Nagrand
10228~Ezekiel~64~~25~1~Auchindoun
10210~A'dal~60~~10~1~Terokkar Forest
10227~I See Dead Draenei~64~~10~1~Auchindoun
10883~The Tempest Key~70~~10~1~Shattrath City
11384~Wanted: A Warp Splinter Clipping~70~~350~2~Tempest Keep
11386~Wanted: Pathaleon's Projector~70~~350~2~Tempest Keep
11388~Wanted: The Scroll of Skyriss~70~~350~2~Tempest Keep
11389~Wanted: Arcatraz Sentinels~70~~250~2~Tempest Keep
11385~Wanted: Sunseeker Channelers~70~~250~2~Tempest Keep
11387~Wanted: Tempest-Forge Destroyers~70~~250~2~Tempest Keep
]] },
{ "The Silver Covenant", 1, 0,
[[

]], [[
24553~The Purification of Quel'Delar~80~1~500~1~Sunwell Plateau
24595~The Purification of Quel'Delar~80~1~500~1~Sunwell Plateau
13679~The Aspirant's Challenge~77~1~250~1~Argent Tournament
13699~The Valiant's Challenge~77~1~250~1~Argent Tournament
13713~The Valiant's Challenge~77~1~250~1~Argent Tournament
13723~The Valiant's Challenge~77~1~250~1~Argent Tournament
13724~The Valiant's Challenge~77~1~250~1~Argent Tournament
13725~The Valiant's Challenge~77~1~250~1~Argent Tournament
13714~The Valiant's Charge~77~1~250~1~Argent Tournament
13715~The Valiant's Charge~77~1~250~1~Argent Tournament
13716~The Valiant's Charge~77~1~250~1~Argent Tournament
13717~The Valiant's Charge~77~1~250~1~Argent Tournament
13718~The Valiant's Charge~77~1~250~1~Argent Tournament
13828~Mastery Of Melee~77~1~75~1~Argent Tournament
13837~Mastery Of The Charge~77~1~75~1~Argent Tournament
13835~Mastery Of The Shield-Breaker~77~1~75~1~Argent Tournament
13689~A Valiant Of Darnassus~77~1~10~1~Argent Tournament
13688~A Valiant Of Gnomeregan~77~1~10~1~Argent Tournament
13685~A Valiant Of Ironforge~77~1~10~1~Argent Tournament
13684~A Valiant Of Stormwind~77~1~10~1~Argent Tournament
13690~A Valiant Of The Exodar~77~1~10~1~Argent Tournament
13667~The Argent Tournament~77~1~10~1~Argent Tournament
13672~Up To The Challenge~77~1~10~1~Argent Tournament
13603~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13666~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13741~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13746~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13752~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13757~A Blade Fit For A Champion~77~1~250~2~Argent Tournament
13592~A Valiant's Field Training~77~1~250~2~Argent Tournament
13744~A Valiant's Field Training~77~1~250~2~Argent Tournament
13749~A Valiant's Field Training~77~1~250~2~Argent Tournament
13755~A Valiant's Field Training~77~1~250~2~Argent Tournament
13760~A Valiant's Field Training~77~1~250~2~Argent Tournament
13600~A Worthy Weapon~77~1~250~2~Argent Tournament
13669~A Worthy Weapon~77~1~250~2~Argent Tournament
13742~A Worthy Weapon~77~1~250~2~Argent Tournament
13747~A Worthy Weapon~77~1~250~2~Argent Tournament
13753~A Worthy Weapon~77~1~250~2~Argent Tournament
13758~A Worthy Weapon~77~1~250~2~Argent Tournament
13790~Among the Champions~77~1~250~2~Argent Tournament
13793~Among the Champions~77~1~250~2~Argent Tournament
13847~At The Enemy's Gates~77~1~250~2~Argent Tournament
13851~At The Enemy's Gates~77~1~250~2~Argent Tournament
13852~At The Enemy's Gates~77~1~250~2~Argent Tournament
13854~At The Enemy's Gates~77~1~250~2~Argent Tournament
13855~At The Enemy's Gates~77~1~250~2~Argent Tournament
13861~Battle Before The Citadel~77~1~250~2~Argent Tournament
13864~Battle Before The Citadel~77~1~250~2~Argent Tournament
13625~Learning The Reins~77~1~250~2~Argent Tournament
13789~Taking Battle To The Enemy~77~1~250~2~Argent Tournament
13791~Taking Battle To The Enemy~77~1~250~2~Argent Tournament
13616~The Edge Of Winter~77~1~250~2~Argent Tournament
13670~The Edge Of Winter~77~1~250~2~Argent Tournament
13743~The Edge Of Winter~77~1~250~2~Argent Tournament
13748~The Edge Of Winter~77~1~250~2~Argent Tournament
13754~The Edge Of Winter~77~1~250~2~Argent Tournament
13759~The Edge Of Winter~77~1~250~2~Argent Tournament
13665~The Grand Melee~77~1~250~2~Argent Tournament
13745~The Grand Melee~77~1~250~2~Argent Tournament
13750~The Grand Melee~77~1~250~2~Argent Tournament
13756~The Grand Melee~77~1~250~2~Argent Tournament
13761~The Grand Melee~77~1~250~2~Argent Tournament
13682~Threat From Above~77~1~250~2~Argent Tournament
13788~Threat From Above~77~1~250~2~Argent Tournament
13671~Training In The Field~77~1~250~2~Argent Tournament
]] },
{ "The Sons of Hodir", 0, 0,
[[

]], [[
12956~A Spark of Hope~77~~28600~1~The Storm Peaks
12915~Mending Fences~77~~28600~1~The Storm Peaks
13108~Whatever it Takes!~77~~650~1~Halls of Lightning
13420~Everfrost~77~~455~1~The Storm Peaks
13010~Krolmir, Hammer of Storms~77~~455~1~The Storm Peaks
12985~Forging a Head~77~~325~1~The Storm Peaks
12924~Forging an Alliance~77~~325~1~The Storm Peaks
12975~In Memoriam~77~~325~1~The Storm Peaks
13011~Jormuttar is Soo Fat...~77~~325~1~The Storm Peaks
13001~Raising Hodir's Spear~77~~325~1~The Storm Peaks
12987~Mounting Hodir's Helm~77~~195~1~The Storm Peaks
12976~A Monument to the Fallen~77~~97.5~1~The Storm Peaks
13003~Thrusting Hodir's Spear~77~~650~2~The Storm Peaks
13006~Polishing the Helm~77~~591.5~2~The Storm Peaks
12977~Blowing Hodir's Horn~77~~455~2~The Storm Peaks
13046~Feeding Arngrim~77~~455~2~The Storm Peaks
12981~Hot and Cold~77~~455~2~The Storm Peaks
12994~Spy Hunter~77~~455~2~The Storm Peaks
13559~Hodir's Tribute~77~~650~5~The Storm Peaks
13421~Remember Everfrost!~77~~455~5~The Storm Peaks
]] },
{ "The Sunreavers", 2, 0,
[[

]], [[
24564~The Purification of Quel'Delar~80~2~500~1~Sunwell Plateau
24594~The Purification of Quel'Delar~80~2~500~1~Sunwell Plateau
24596~The Purification of Quel'Delar~80~2~500~1~Sunwell Plateau
24598~The Purification of Quel'Delar~80~2~500~1~Sunwell Plateau
13680~The Aspirant's Challenge~77~2~250~1~Argent Tournament
13726~The Valiant's Challenge~77~2~250~1~Argent Tournament
13727~The Valiant's Challenge~77~2~250~1~Argent Tournament
13728~The Valiant's Challenge~77~2~250~1~Argent Tournament
13729~The Valiant's Challenge~77~2~250~1~Argent Tournament
13731~The Valiant's Challenge~77~2~250~1~Argent Tournament
13697~The Valiant's Charge~77~2~250~1~Argent Tournament
13719~The Valiant's Charge~77~2~250~1~Argent Tournament
13720~The Valiant's Charge~77~2~250~1~Argent Tournament
13721~The Valiant's Charge~77~2~250~1~Argent Tournament
13722~The Valiant's Charge~77~2~250~1~Argent Tournament
13829~Mastery Of Melee~77~2~75~1~Argent Tournament
13839~Mastery Of The Charge~77~2~75~1~Argent Tournament
13838~Mastery Of The Shield-Breaker~77~2~75~1~Argent Tournament
13691~A Valiant Of Orgrimmar~77~2~10~1~Argent Tournament
13693~A Valiant Of Sen'jin~77~2~10~1~Argent Tournament
13696~A Valiant Of Silvermoon~77~2~10~1~Argent Tournament
13694~A Valiant Of Thunder Bluff~77~2~10~1~Argent Tournament
13695~A Valiant Of Undercity~77~2~10~1~Argent Tournament
13668~The Argent Tournament~77~2~10~1~Argent Tournament
13678~Up To The Challenge~77~2~10~1~Argent Tournament
13673~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13762~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13768~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13773~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13778~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13783~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13765~A Valiant's Field Training~77~2~250~2~Argent Tournament
13771~A Valiant's Field Training~77~2~250~2~Argent Tournament
13776~A Valiant's Field Training~77~2~250~2~Argent Tournament
13781~A Valiant's Field Training~77~2~250~2~Argent Tournament
13786~A Valiant's Field Training~77~2~250~2~Argent Tournament
13674~A Worthy Weapon~77~2~250~2~Argent Tournament
13763~A Worthy Weapon~77~2~250~2~Argent Tournament
13769~A Worthy Weapon~77~2~250~2~Argent Tournament
13774~A Worthy Weapon~77~2~250~2~Argent Tournament
13779~A Worthy Weapon~77~2~250~2~Argent Tournament
13784~A Worthy Weapon~77~2~250~2~Argent Tournament
13811~Among the Champions~77~2~250~2~Argent Tournament
13814~Among the Champions~77~2~250~2~Argent Tournament
13856~At The Enemy's Gates~77~2~250~2~Argent Tournament
13857~At The Enemy's Gates~77~2~250~2~Argent Tournament
13858~At The Enemy's Gates~77~2~250~2~Argent Tournament
13859~At The Enemy's Gates~77~2~250~2~Argent Tournament
13860~At The Enemy's Gates~77~2~250~2~Argent Tournament
13862~Battle Before The Citadel~77~2~250~2~Argent Tournament
13863~Battle Before The Citadel~77~2~250~2~Argent Tournament
13677~Learning The Reins~77~2~250~2~Argent Tournament
13810~Taking Battle To The Enemy~77~2~250~2~Argent Tournament
13813~Taking Battle To The Enemy~77~2~250~2~Argent Tournament
13675~The Edge Of Winter~77~2~250~2~Argent Tournament
13764~The Edge Of Winter~77~2~250~2~Argent Tournament
13770~The Edge Of Winter~77~2~250~2~Argent Tournament
13775~The Edge Of Winter~77~2~250~2~Argent Tournament
13780~The Edge Of Winter~77~2~250~2~Argent Tournament
13785~The Edge Of Winter~77~2~250~2~Argent Tournament
13767~The Grand Melee~77~2~250~2~Argent Tournament
13772~The Grand Melee~77~2~250~2~Argent Tournament
13777~The Grand Melee~77~2~250~2~Argent Tournament
13782~The Grand Melee~77~2~250~2~Argent Tournament
13787~The Grand Melee~77~2~250~2~Argent Tournament
13809~Threat From Above~77~2~250~2~Argent Tournament
13812~Threat From Above~77~2~250~2~Argent Tournament
13676~Training In The Field~77~2~250~2~Argent Tournament
]] },
{ "The Taunka", 2, 0,
[[

]], [[
12069~Return of the High Chief~71~2~500~1~Dragonblight
11324~Alpha Worg~69~2~350~1~Howling Fjord
11898~Breaking Through~68~2~350~1~Borean Tundra
12199~Bringing Down the Iron Thane~73~2~350~1~Grizzly Hills
11909~Defeat the Gearmaster~68~2~350~1~Borean Tundra
11367~Demolishing Megalith~69~2~350~1~Howling Fjord
11264~Necro Overlord Mezhen~68~2~350~1~Howling Fjord
11689~Return with the Bad News~68~2~350~1~Borean Tundra
11260~Stop the Ascension!~68~2~350~1~Howling Fjord
11706~The Collapse~68~2~350~1~Borean Tundra
11261~The Conqueror of Skorn!~68~2~350~1~Howling Fjord
11267~The Frost Wyrm and its Master~68~2~350~1~Howling Fjord
11453~The Slumbering King~68~2~350~1~Howling Fjord
11907~The Sub-Chieftains~68~2~350~1~Borean Tundra
11592~We Strike!~68~2~350~1~Borean Tundra
12198~... Or Maybe We Don't~73~2~250~1~Grizzly Hills
11641~A Courageous Strike~68~2~250~1~Borean Tundra
11675~A Proper Death~68~2~250~1~Borean Tundra
11930~Across Transborea~71~2~250~1~Borean Tundra
12165~An Intriguing Plan~73~2~250~1~Grizzly Hills
11633~Blending In~68~2~250~1~Borean Tundra
11258~Burn Skorn, Burn!~68~2~250~1~Howling Fjord
12064~Chains of the Anub'ar~71~2~250~1~Dragonblight
11906~Cleaning Up the Pools~68~2~250~1~Borean Tundra
11263~Dealing With Gjalerbron~68~2~250~1~Howling Fjord
12054~Deciphering the Journal~73~2~250~1~Grizzly Hills
11683~Fallen Necropolis~68~2~250~1~Borean Tundra
11678~Find Bristlehorn~68~2~250~1~Borean Tundra
12196~From the Ground Up~73~2~250~1~Grizzly Hills
11266~Gjalerbron Attack Plans~68~2~250~1~Howling Fjord
11257~Gruesome, But Necessary~68~2~250~1~Howling Fjord
11271~Hasty Preparations~69~2~250~1~Howling Fjord
11978~Into the Fold~71~2~250~1~Dragonblight
11365~March of the Giants~69~2~250~1~Howling Fjord
11895~Master the Storm~68~2~250~1~Borean Tundra
11351~Mastering the Runes~69~2~250~1~Howling Fjord
11647~Neutralizing the Cauldrons~68~2~250~1~Borean Tundra
11265~Of Keys and Cages~68~2~250~1~Howling Fjord
11296~Rivenwood Captives~70~2~250~1~Howling Fjord
11684~Scouting the Sinkholes~68~2~250~1~Borean Tundra
11659~Shatter the Orbs!~68~2~250~1~Borean Tundra
11628~Shrouds of the Scourge~68~2~250~1~Borean Tundra
11433~Sleeping Giants~68~2~250~1~Howling Fjord
11899~Souls of the Decursed~68~2~250~1~Borean Tundra
11677~Stop the Plague~68~2~250~1~Borean Tundra
11311~Suppressing the Elements~69~2~250~1~Howling Fjord
11286~The Artifacts of Steel Gate~69~2~250~1~Howling Fjord
11630~The Bad Earth~68~2~250~1~Borean Tundra
11350~The Book of Runes~69~2~250~1~Howling Fjord
11317~The Cleansing~69~2~250~1~Howling Fjord
12026~The Damaged Journal~73~2~250~1~Grizzly Hills
11687~The Doctor and the Lich-Lord~68~2~250~1~Borean Tundra
11685~The Heart of the Elements~68~2~250~1~Borean Tundra
11695~The Horn of Elemental Fury~68~2~250~1~Borean Tundra
12415~The Horse Hollerer~73~2~250~1~Grizzly Hills
11366~The Lodestone~69~2~250~1~Howling Fjord
11893~The Power of the Elements~68~2~250~1~Borean Tundra
11352~The Rune of Command~69~2~250~1~Howling Fjord
12058~The Runic Prophecies~73~2~250~1~Grizzly Hills
12195~The Unexpected 'Guest'~73~2~250~1~Grizzly Hills
11268~The Walking Dead~68~2~250~1~Howling Fjord
11259~Towers of Certain Doom~68~2~250~1~Howling Fjord
12197~We Have the Power~73~2~250~1~Grizzly Hills
11896~Weakness to Lightning~68~2~250~1~Borean Tundra
11890~What Are They Up To?~68~2~250~1~Borean Tundra
11640~Words of Power~68~2~250~1~Borean Tundra
11983~Blood Oath of the Horde~71~2~150~1~Dragonblight
12063~Strength of Icemist~71~2~150~1~Dragonblight
11654~The Spire of Blood~68~2~150~1~Borean Tundra
12451~Onward to Camp Oneqwah~73~2~25~1~Grizzly Hills
11977~A Tauren Among Taunka~71~2~10~1~Dragonblight
11411~Camp Winterhoof~68~2~10~1~Howling Fjord
11287~Find Sage Mistwalker~69~2~10~1~Howling Fjord
12566~Help for Camp Winterhoof~68~2~10~1~Howling Fjord
11591~Report to Steeljaw's Caravan~68~2~10~1~Borean Tundra
11888~Ride to Taunka'le Village~68~2~10~1~Borean Tundra
11674~Sage Highmesa is Missing~68~2~10~1~Borean Tundra
11256~Skorn Must Fall!~68~2~10~1~Howling Fjord
11929~The Fall of Taunka'le Village~71~2~10~1~Borean Tundra
11979~The Taunka and the Tauren~71~2~10~1~Dragonblight
]] },
{ "The Violet Eye", 0, 0,
[[
Prince Malchezaar~Karazhan~500~8~~73
Maiden of Virtue, Midnight, Moroes and 5 more~Karazhan~250~8~~73
Attumen the Huntsman, The Big Bad Wolf, The Crone~No fixed spawn~250~8~~73
Attumen the Huntsman~No fixed spawn~150~8~~73
Hyakiss the Lurker, Rokad the Ravager, Shadikith the Glider~No fixed spawn~125~8~~73
Ethereal Spellfilcher~Karazhan~30~8~~72
Arcane Anomaly, Arcane Protector, Arcane Watchman and 43 more~Karazhan~15~8~~72
Vampiric Shadowbat~Karazhan~15~6~~71
Wanton Hostess~Karazhan~15~5~~71
Astral Flare, Astral Spark, Baron Rafe Dreuger and 13 more~No fixed spawn~15~8~~73
Rifleman Brownbeard~The Shattered Halls~15~8~~60
]], [[
9644~Nightbane~70~~3000~1~Karazhan
9860~The New Directive~68~~3000~1~Dalaran
9837~Return to Khadgar~68~~500~1~Shattrath City
10738~Distinguished Service~70~~350~1~Karazhan
10739~Distinguished Service~70~~350~1~Karazhan
10740~Distinguished Service~70~~350~1~Karazhan
10741~Distinguished Service~70~~350~1~Karazhan
10733~Down the Violet Path~70~~350~1~Karazhan
10734~Down the Violet Path~70~~350~1~Karazhan
10735~Down the Violet Path~70~~350~1~Karazhan
10736~Down the Violet Path~70~~350~1~Karazhan
10725~Eminence Among the Violet Eye~70~~350~1~Karazhan
10726~Eminence Among the Violet Eye~70~~350~1~Karazhan
10727~Eminence Among the Violet Eye~70~~350~1~Karazhan
10728~Eminence Among the Violet Eye~70~~350~1~Karazhan
9836~The Master's Touch~68~~350~1~Caverns of Time
10737~The Master's Touch~68~~350~1~Caverns of Time
9832~The Second and Third Fragments~68~~350~1~Shattrath City
9844~A Demonic Presence~68~~250~1~Karazhan
9824~Arcane Disturbances~68~~250~1~Karazhan
9840~Assessing the Situation~68~~250~1~Karazhan
9680~Digging Up the Past~70~~250~1~Deadwind Pass
9831~Entry Into Karazhan~68~~250~1~Shadow Labyrinth
9637~Kalynna's Request~70~~250~1~Karazhan
9843~Keanna's Log~68~~250~1~Karazhan
9630~Medivh's Journal~70~~250~1~Karazhan
10731~Path of the Violet Assassin~70~~250~1~Karazhan
10729~Path of the Violet Mage~70~~250~1~Karazhan
10732~Path of the Violet Protector~70~~250~1~Karazhan
10730~Path of the Violet Restorer~70~~250~1~Karazhan
9825~Restless Activity~68~~250~1~Karazhan
9645~The Master's Terrace~70~~250~1~Karazhan
9640~The Shade of Aran~70~~250~1~Karazhan
9631~A Colleague's Aid~70~~75~1~Netherstorm
9826~Contact from Dalaran~68~~75~1~Dalaran
9829~Khadgar~68~~75~1~Shattrath City
9838~The Violet Eye~68~~75~1~Karazhan
9638~In Good Hands~70~~10~1~Karazhan
9639~Kamsis~70~~10~1~Karazhan
11216~Archmage Alturus~68~~5~1~Karazhan
]] },
{ "The Wyrmrest Accord", 0, 1,
[[

]], [[
13385~Heroic Judgment at the Eye of Eternity~80~~1300~1~The Eye of Eternity
13384~Judgment at the Eye of Eternity~80~~650~1~The Eye of Eternity
12459~That Which Creates Can Also Destroy~72~~650~1~Dragonblight
13375~The Heroic Key to the Focusing Iris~80~~650~1~Dragonblight
13372~The Key to the Focusing Iris~80~~650~1~Dragonblight
13126~A Unified Front~77~~455~1~The Oculus
13128~A Wing and a Prayer~77~~455~1~The Oculus
13413~Aces High!~80~~455~1~Coldarra
13127~Mage-Lord Urom~77~~455~1~The Oculus
12470~Mystery of the Infinite~72~~455~1~Dragonblight
13343~Mystery of the Infinite, Redux~80~~455~1~Dragonblight
12267~Neltharion's Flame~72~~455~1~Dragonblight
12498~On Ruby Wings~71~~455~1~Dragonblight
12150~Reclusive Runemaster~72~~455~1~Dragonblight
12419~The Fate of the Ruby Dragonshrine~71~~455~1~Dragonblight
12456~The Plume of Alystros~72~~455~1~Dragonblight
13124~The Struggle Persists~77~~455~1~The Oculus
12151~Wanton Warlord~72~~455~1~Dragonblight
11951~Bait and Switch~69~~325~1~Coldarra
11918~Basic Training~69~~325~1~Coldarra
11931~Cracking the Code~69~~325~1~Coldarra
12264~Culling the Damned~72~~325~1~Dragonblight
12454~Cycle of Life~72~~325~1~Dragonblight
12265~Defiling the Defilers~72~~325~1~Dragonblight
12146~Disturbing Implications~72~1~325~1~Dragonblight
12147~Disturbing Implications~72~2~325~1~Dragonblight
11919~Drake Hunt~69~~325~1~Coldarra
11936~Hatching a Plan~69~~325~1~Coldarra
12416~Heated Battle~71~1~325~1~Dragonblight
12448~Heated Battle~71~2~325~1~Dragonblight
12149~Mighty Magnataur~72~~325~1~Dragonblight
12262~No One to Save You~72~~325~1~Dragonblight
12261~No Place to Run~72~~325~1~Dragonblight
12148~One of a Kind~72~~325~1~Dragonblight
11973~Prisoner of War~69~~325~1~The Nexus
11941~Puzzling...~69~~325~1~Coldarra
12417~Return to the Earth~71~1~325~1~Dragonblight
12449~Return to the Earth~71~2~325~1~Dragonblight
11957~Saragosa's End~69~~325~1~Coldarra
12458~Seeds of the Lashers~72~~325~1~Dragonblight
11969~Springing the Trap~69~~325~1~Coldarra
12263~The Best of Intentions~72~~325~1~Dragonblight
11943~The Cell~69~~325~1~Coldarra
12418~Through Fields of Flame~71~1~325~1~Dragonblight
12450~Through Fields of Flame~71~2~325~1~Dragonblight
11967~Mustering the Reds~69~~97.5~1~Coldarra
13412~Corastrasza~80~~32.5~1~Coldarra
12119~Gaining an Audience~71~1~32.5~1~Dragonblight
12122~Gaining an Audience~71~2~32.5~1~Dragonblight
12495~Audience With The Dragon Queen~71~1~13~1~Dragonblight
12496~Audience With The Dragon Queen~71~2~13~1~Dragonblight
12123~Informing the Queen~71~1~13~1~Dragonblight
12124~Informing the Queen~71~2~13~1~Dragonblight
11946~Keristrasza~69~~13~1~Coldarra
12435~Report to Lord Afrasastrasz~71~~13~1~Dragonblight
12460~Report to the Ruby Dragonshrine~71~1~13~1~Dragonblight
12461~Report to the Ruby Dragonshrine~71~2~13~1~Dragonblight
12266~Tales of Destruction~72~~13~1~Dragonblight
12447~The Obsidian Dragonshrine~72~~13~1~Dragonblight
12768~The Steward of Wyrmrest Temple~71~1~13~1~Dragonblight
12769~The Steward of Wyrmrest Temple~71~2~13~1~Dragonblight
13414~Aces High!~80~~325~2~Coldarra
12372~Defending Wyrmrest Temple~71~~325~2~Dragonblight
11940~Drake Hunt~69~~325~2~Coldarra
]] },
{ "Thorium Brotherhood", 0, 0,
[[

]], [[
8858~Secrets of the Colossus - Regal~51~~1000~1~Silithus
7656~Imperial Plate Chest~50~~500~1~Blacksmithing
7657~Imperial Plate Helm~50~~500~1~Blacksmithing
7658~Imperial Plate Leggings~50~~500~1~Blacksmithing
7654~Imperial Plate Boots~50~~350~1~Blacksmithing
7652~A Blue Light Bargain~50~~250~1~Blacksmithing
7723~Curse These Fat Fingers~45~~250~1~Searing Gorge
7724~Fiery Menace!~45~~250~1~Searing Gorge
7653~Imperial Plate Belt~50~~250~1~Blacksmithing
7655~Imperial Plate Bracer~50~~250~1~Blacksmithing
7659~Imperial Plate Shoulders~50~~250~1~Blacksmithing
7727~Incendosaurs? Whateverosaur is More Like It~45~~250~1~Searing Gorge
7729~JOB OPPORTUNITY: Culling the Competition~45~~250~1~Searing Gorge
7702~Kill 'Em With Sleep Deprivation~30~~250~1~Searing Gorge
7704~Look at the Size of It!~45~~250~1~Searing Gorge
7728~STOLEN: Smithing Tuyere and Lookout's Spyglass~45~~250~1~Searing Gorge
7701~WANTED: Overseer Maltorius~45~~250~1~Searing Gorge
7722~What the Flux?~45~~250~1~Searing Gorge
11454~Seek the Saboteurs~48~~25~1~Brewfest
7604~A Binding Contract~60~~1000~5~Blackrock Depths
7737~Gaining Even More Acceptance~45~~625~5~Searing Gorge
6646~Favor Amongst the Brotherhood, Blood of the Mountain~60~~500~5~Molten Core
6643~Favor Amongst the Brotherhood, Fiery Core~60~~500~5~Molten Core
6644~Favor Amongst the Brotherhood, Lava Core~60~~500~5~Molten Core
6645~Favor Amongst the Brotherhood, Core Leather~60~~350~5~Molten Core
6642~Favor Amongst the Brotherhood, Dark Iron Ore~60~~75~5~Molten Core
13662~Gaining Acceptance~45~~25~5~Searing Gorge
8242~Restoring Fiery Flux Supplies via Heavy Leather~45~~25~5~Searing Gorge
8241~Restoring Fiery Flux Supplies via Iron~45~~25~5~Searing Gorge
7736~Restoring Fiery Flux Supplies via Kingsblood~45~~25~5~Searing Gorge
]] },
{ "Thrallmar", 2, 0,
[[
Omor the Unscarred, Vazruden the Herald, Watchkeeper Gargolmar~Hellfire Ramparts (Heroic)~250~8~2~72
Nazan~No fixed spawn (Heroic)~250~8~2~72
Broggok, Keli'dan the Breaker, The Maker~The Blood Furnace (Heroic)~250~8~2~72
Blood Guard Porung~The Shattered Halls~250~8~2~72
Grand Warlock Nethekurse, Shattered Hand Blood Guard, Warbringer O'mrogg and 1 more~The Shattered Halls (Heroic)~250~8~2~72
Grand Warlock Nethekurse, Warbringer O'mrogg, Warchief Kargath Bladefist~The Shattered Halls~120~8~2~72
Omor the Unscarred, Watchkeeper Gargolmar~Hellfire Ramparts~50~5~2~62
Nazan, Vazruden~No fixed spawn~50~5~2~62
Broggok, Keli'dan the Breaker, The Maker~The Blood Furnace~50~5~2~63
Shattered Hand Executioner~The Shattered Halls~50~8~2~70
Shattered Hand Centurion~The Shattered Halls (Heroic)~30~8~2~71
Shattered Hand Acolyte, Shattered Hand Captain, Shattered Hand Grunt and 3 more~Hellfire Peninsula~25~4~2~63
Vazruden the Herald~Hellfire Ramparts~25~5~2~62
Shattered Hand Blood Guard, Shattered Hand Centurion~The Shattered Halls~24~8~2~71
Bleeding Hollow Archer, Bleeding Hollow Darkcaster, Bleeding Hollow Scryer and 6 more~Hellfire Ramparts (Heroic)~15~8~2~71
Fel Orc Neophyte, Hellfire Sentry, Seductress~No fixed spawn (Heroic)~15~8~2~71
Felguard Brute, Laughing Skull Enforcer, Laughing Skull Legionnaire and 8 more~The Blood Furnace (Heroic)~15~8~2~71
Shadowmoon Acolyte, Shadowmoon Darkcaster, Shattered Hand Archer and 10 more~The Shattered Halls (Heroic)~15~8~2~71
Shadowmoon Acolyte, Shadowmoon Darkcaster, Shattered Hand Archer and 10 more~The Shattered Halls~12~8~2~71
Shattered Hand Warhound~Hellfire Ramparts (Heroic)~7~8~2~69
Bleeding Hollow Necrolyte, Shattered Hand Berserker~Hellfire Peninsula~5~4~2~62
Bleeding Hollow Archer, Bleeding Hollow Darkcaster, Bleeding Hollow Scryer and 6 more~Hellfire Ramparts~5~5~2~61
Captain Boneshatter, Drisella, Korag Proudmane and 1 more~No fixed spawn~5~8~2~60
Fel Orc Neophyte, Hellfire Sentry~No fixed spawn~5~5~2~62
Felguard Brute, Laughing Skull Enforcer, Laughing Skull Legionnaire and 8 more~The Blood Furnace~5~5~2~62
Orc Captive~The Blood Furnace~5~6~2~61
Captain Alina, Private Jacint, Randy Whizzlesprocket~The Shattered Halls~5~8~2~60
Shattered Hand Warhound~Hellfire Ramparts~3~5~2~59
Heathen Guard, Hellfire Familiar, Reaver Guard and 1 more~No fixed spawn (Heroic)~3~8~2~70
Hellfire Imp~The Blood Furnace (Heroic)~3~8~2~70
Fel Orc Convert, Rabid Warhound, Shattered Hand Assassin and 1 more~The Shattered Halls (Heroic)~3~8~2~71
Heathen Guard, Reaver Guard, Sharpshooter Guard~No fixed spawn~2~8~2~69
Fiendish Hound~No fixed spawn (Heroic)~2~8~2~72
Fel Orc Convert, Rabid Warhound, Shattered Hand Assassin and 1 more~The Shattered Halls~2~8~2~71
Felhound Manastalker~No fixed spawn~1~6~2~61
Fiendish Hound, Hellfire Familiar, Seductress~No fixed spawn~1~5~2~61
Felguard Annihilator~The Blood Furnace~1~6~2~62
Hellfire Imp~The Blood Furnace~1~5~2~61
]], [[
11003~The Fall of Magtheridon~70~2~1000~1~Hellfire Peninsula
10876~The Foot of the Citadel~58~2~1000~1~Hellfire Peninsula
10136~Cruel's Intentions~58~2~500~1~Hellfire Peninsula
9525~Imprisoned in the Citadel~67~~500~1~Hellfire Citadel
10401~Mission: End All, Be All~255~~500~1~Hellfire Peninsula
9495~The Will of the Warchief~67~2~500~1~Hellfire Citadel
10092~Assault on Mageddon~255~~350~1~Hellfire Peninsula
10834~Grillok "Darkeye"~58~2~350~1~Hellfire Peninsula
9608~Heart of Rage~59~2~350~1~Hellfire Citadel
10758~Hotter than Hell~68~2~350~1~Hellfire Peninsula
10129~Mission: Gateways Murketh and Shaadraz~58~2~350~1~Hellfire Peninsula
10133~Mission: Kill the Messenger~255~~350~1~Hellfire Peninsula
9590~The Blood is Life~59~2~350~1~Hellfire Citadel
10838~The Demoniac Scryer~58~2~350~1~Hellfire Peninsula
9572~Weaken the Ramparts~59~2~350~1~Hellfire Citadel
10864~A Burden of Souls~58~2~250~1~Hellfire Peninsula
9401~A Strange Weapon~60~2~250~1~Hellfire Peninsula
10120~Arrival in Outland~58~2~250~1~Hellfire Peninsula
10158~Bleeding Hollow Supplies~58~~250~1~Hellfire Peninsula
10250~Bloody Vengeance~58~2~250~1~Hellfire Peninsula
10538~Boiling Blood~58~2~250~1~Hellfire Peninsula
10450~Bonechewer Blood~58~2~250~1~Hellfire Peninsula
10087~Burn It Up... For the Horde!~58~2~250~1~Hellfire Peninsula
10391~Cannons of Rage~58~2~250~1~Hellfire Peninsula
9588~Dark Tidings~59~2~250~1~Hellfire Peninsula
10059~Dealing With Zeth'Gor~58~~250~1~Hellfire Peninsula
10157~Dispatching the Commander~0~2~250~1~Hellfire Peninsula
10208~Disrupt Their Reinforcements~58~2~250~1~Hellfire Peninsula
10392~Doorway to the Abyss~58~2~250~1~Hellfire Peninsula
10755~Entry Into the Citadel~68~2~250~1~Hellfire Peninsula
10121~Eradicate the Burning Legion~58~2~250~1~Hellfire Peninsula
10123~Felspark Ravine~58~2~250~1~Hellfire Peninsula
10390~Forge Camp: Mageddon~58~2~250~1~Hellfire Peninsula
10089~Forge Camps of the Legion~255~~250~1~Hellfire Peninsula
10295~From the Abyss~58~2~250~1~Hellfire Peninsula
10258~Honor the Fallen~58~2~250~1~Hellfire Peninsula
10086~I Work... For the Horde!~58~2~250~1~Hellfire Peninsula
10060~Impending Doom~58~~250~1~Hellfire Peninsula
10289~Journey to Thrallmar~58~2~250~1~Hellfire Peninsula
10062~Looking to the Leadership~58~~250~1~Hellfire Peninsula
10220~Make Them Listen~58~2~250~1~Hellfire Peninsula
9342~Marauding Crust Bursters~255~2~250~1~Hellfire Peninsula
10125~Mission: Disrupt Communications~58~~250~1~Hellfire Peninsula
10127~Mission: Sever the Tie~58~~250~1~Hellfire Peninsula
10162~Mission: The Abyssal Shelf~58~2~250~1~Hellfire Peninsula
10154~Planning the Escape~58~~250~1~Hellfire Peninsula
9345~Preparing the Salve~58~2~250~1~Hellfire Peninsula
9496~Pride of the Fel Horde~66~2~250~1~Hellfire Citadel
10155~Provoking the Warboss~58~~250~1~Hellfire Peninsula
10757~Rohok's Request~68~2~250~1~Hellfire Peninsula
10153~Saving Scout Makha~58~~250~1~Hellfire Peninsula
10389~The Agony and the Darkness~58~2~250~1~Hellfire Peninsula
9400~The Assassin~60~2~250~1~Hellfire Peninsula
10230~The Battle Horn~58~2~250~1~Hellfire Peninsula
10150~The Citadel's Reach~58~~250~1~Hellfire Peninsula
9406~The Mag'har~60~2~250~1~Hellfire Peninsula
10100~The Mastermind~255~2~250~1~Hellfire Peninsula
10061~The Unyielding~58~~250~1~Hellfire Peninsula
10278~The Warp Rifts~58~2~250~1~Hellfire Peninsula
10152~The Western Flank~58~~250~1~Hellfire Peninsula
9407~Through the Dark Portal~58~2~250~1~Hellfire Peninsula
10156~Under Whose Orders?~58~~250~1~Hellfire Peninsula
10393~Vile Plans~58~2~250~1~Hellfire Peninsula
10294~Void Ridge~58~2~250~1~Hellfire Peninsula
10809~Wanted: Worg Master Kruush~58~2~250~1~Hellfire Peninsula
10151~Warboss Nekrogg's Orders~58~~250~1~Hellfire Peninsula
9346~When Helboars Fly~255~~250~1~Hellfire Peninsula
10792~Zeth'Gor Must Burn!~58~2~250~1~Hellfire Peninsula
13409~Hellfire Fortifications~55~2~150~1~Hellfire Peninsula
13411~Hellfire Fortifications~55~2~150~1~Hellfire Peninsula
10388~Return to Thrallmar~58~2~75~1~Hellfire Peninsula
10813~The Eyes of Grillok~58~2~75~1~Hellfire Peninsula
9405~The Warchief's Mandate~60~2~75~1~Hellfire Peninsula
10835~Apothecary Antonivich~58~2~25~1~Hellfire Peninsula
10449~Apothecary Zelana~58~2~25~1~Hellfire Peninsula
10756~Grand Master Rohok~68~2~25~1~Hellfire Peninsula
10875~Report to Nazgrel~58~2~25~1~Hellfire Peninsula
10242~Spinebreaker Post~58~2~25~1~Hellfire Peninsula
10229~Decipher the Tome~58~2~10~1~Hellfire Peninsula
10124~Forward Base: Reaver's Fall~58~2~10~1~Hellfire Peninsula
10135~Mission: Be the Messenger~255~~10~1~Hellfire Peninsula
11363~Wanted: Bladefist's Seal~70~~350~2~Hellfire Citadel
11362~Wanted: Keli'dan's Feathered Stave~70~~350~2~Hellfire Citadel
11354~Wanted: Nazan's Riding Crop~70~~350~2~Hellfire Citadel
11364~Wanted: Shattered Hand Centurions~70~~250~2~Hellfire Citadel
10110~Hellfire Fortifications~55~2~150~2~Hellfire Peninsula
]] },
{ "Thunder Bluff", 2, 2,
[[

]], [[
1102~A Vengeful Fate~23~2~500~1~Razorfen Kraul
6561~Blackfathom Villainy~18~2~500~1~Blackfathom Deeps
3376~Break Sharptusk!~3~~500~1~Red Cloud Mesa
1049~Compendium of the Fallen~28~2~500~1~Scarlet Monastery
3907~Disharmony of Fire~48~2~500~1~Blackrock Depths
4974~For The Horde!~55~2~500~1~Blackrock Spire
1136~Frostmaw~26~2~500~1~Thunder Bluff
5724~Returning the Lost Satchel~9~2~500~1~Ragefire Chasm
5723~Testing an Enemy's Strength~9~2~500~1~Ragefire Chasm
7061~The Feast of Winter Veil~10~2~500~1~Seasonal
7783~The Lord of Blackrock~60~2~500~1~Orgrimmar
7784~The Lord of Blackrock~60~2~500~1~Orgrimmar
7822~A Donation of Mageweave~40~2~350~1~Thunder Bluff
7823~A Donation of Runecloth~50~2~350~1~Thunder Bluff
7821~A Donation of Silk~26~2~350~1~Thunder Bluff
7820~A Donation of Wool~12~2~350~1~Thunder Bluff
913~Cry of the Thunderhawk~10~2~350~1~The Barrens
3062~Dark Heart~45~2~350~1~Feralas
907~Enraged Thunder Lizards~10~2~350~1~The Barrens
6482~Freedom to Ruul~19~2~350~1~Ashenvale
768~Gathering Leather~4~2~350~1~Thunder Bluff
873~Isha Awak~10~2~350~1~The Barrens
882~Ishamuhale~10~2~350~1~The Barrens
5581~Portals of the Legion~32~2~350~1~Desolace
6364~Return to Jahan~10~2~350~1~The Barrens
757~Rite of Strength~1~~350~1~Red Cloud Mesa
776~Rites of the Earthmother~3~2~350~1~Mulgore
14440~Rites of the Earthmother~3~~350~1~Mulgore
761~Swoop Hunting~4~~350~1~Mulgore
780~The Battleboars~1~~350~1~Red Cloud Mesa
897~The Harvester~10~2~350~1~The Barrens
247~The Hunt Completed~20~2~350~1~Ashenvale
2280~The Platinum Discs~40~2~350~1~Uldaman
1195~The Sacred Flame~20~2~350~1~Thunder Bluff
760~Wildmane Cleansing~4~2~350~1~Mulgore
2968~A Future Task~45~2~250~1~Thunder Bluff
753~A Humble Task~1~~250~1~Red Cloud Mesa
4821~Alien Egg~24~2~250~1~Thousand Needles
880~Altered Beings~10~2~250~1~The Barrens
6284~Arachnophobia~12~2~250~1~Stonetalon Mountains
5088~Arikara~24~2~250~1~Thousand Needles
4881~Assassination Plot~23~2~250~1~Thousand Needles
781~Attack on Camp Narache~1~2~250~1~Red Cloud Mesa
24857~Attack on Camp Narache~1~2~250~1~Red Cloud Mesa
6548~Avenge My Village~12~2~250~1~Stonetalon Mountains
6283~Bloodfury Bloodline~18~2~250~1~Stonetalon Mountains
6421~Boulderslide Ravine~14~2~250~1~Stonetalon Mountains
743~Dangers of the Windfury~5~~250~1~Mulgore
1205~Deadmire~35~2~250~1~Dustwallow Marsh
3906~Disharmony of Flame~48~2~250~1~Blackrock Mountain
746~Dwarven Digging~6~~250~1~Mulgore
14436~Dwarven Digging~6~~250~1~Mulgore
6481~Earthen Arise~14~2~250~1~Stonetalon Mountains
4904~Free at Last~25~2~250~1~Thousand Needles
843~Gann's Reclamation~17~2~250~1~The Barrens
4987~Glyphed Oaken Branch~51~2~250~1~Western Plaguelands
5064~Grimtotem Spying~24~2~250~1~Thousand Needles
4883~Guarding Secrets~52~2~250~1~Winterspring
5381~Hand of Iruxos~32~2~250~1~Desolace
6282~Harpies Threaten~18~2~250~1~Stonetalon Mountains
4770~Homeward Bound~25~2~250~1~Thousand Needles
7734~Improved Quality~40~2~250~1~Feralas
3369~In Nightmares~10~2~250~1~The Barrens
1065~Journey to Tarren Mill~13~~250~1~Thunder Bluff
11129~Kyle's Gone Missing!~5~2~250~1~Mulgore
766~Mazzranache~5~~250~1~Mulgore
3786~Morrowgrain Research~47~2~250~1~Thunder Bluff
3301~Mura Runetotem~10~2~250~1~The Barrens
6381~New Life~17~2~250~1~Stonetalon Mountains
8861~New Year Celebrations!~1~2~250~1~Seasonal
4841~Pacify the Centaur~23~2~250~1~Thousand Needles
748~Poison Water~4~2~250~1~Mulgore
744~Preparation for Ceremony~7~2~250~1~Thunder Bluff
4966~Protect Kanati Greycloud~23~2~250~1~Thousand Needles
846~Revenge of Gann~17~2~250~1~The Barrens
849~Revenge of Gann~17~2~250~1~The Barrens
771~Rite of Vision~3~~250~1~Mulgore
773~Rite of Wisdom~3~~250~1~Mulgore
755~Rites of the Earthmother~1~~250~1~Red Cloud Mesa
2966~Seeing What Happens~45~2~250~1~Thunder Bluff
24~Shadumbra's Head~20~2~250~1~Ashenvale
745~Sharing the Land~1~~250~1~Mulgore
14438~Sharing the Land~1~~250~1~Mulgore
2~Sharptalon's Claw~20~2~250~1~Ashenvale
1131~Steelsnap~20~2~250~1~Thunder Bluff
765~Supervisor Fizsprocket~5~~250~1~Mulgore
2903~The Battle Plans~39~2~250~1~Feralas
770~The Demon Scarred Cloak~6~~250~1~Mulgore
747~The Hunt Begins~1~2~250~1~Red Cloud Mesa
750~The Hunt Continues~1~~250~1~Red Cloud Mesa
861~The Hunter's Way~10~2~250~1~Mulgore
2822~The Mark of Quality~40~2~250~1~Feralas
1197~The Sacred Flame~20~2~250~1~Thunder Bluff
877~The Stagnant Oasis~10~2~250~1~The Barrens
4120~The Strength of Corruption~47~2~250~1~Feralas
2741~The Super Egg-O-Matic~42~~250~1~Tanaris
13728~The Valiant's Challenge~77~2~250~1~Argent Tournament
13720~The Valiant's Charge~77~2~250~1~Argent Tournament
12786~Thunder Bluff~65~2~250~1~Special
758~Thunderhorn Cleansing~4~2~250~1~Mulgore
756~Thunderhorn Totem~4~2~250~1~Mulgore
3761~Un'Goro Soil~47~2~250~1~Thunder Bluff
23~Ursangous's Paw~20~2~250~1~Ashenvale
5147~Wanted - Arnak Grimtotem~20~2~250~1~Thousand Needles
759~Wildmane Totem~4~2~250~1~Mulgore
754~Winterhoof Cleansing~4~2~250~1~Mulgore
9433~A Dip in the Moonwell~24~2~150~1~Thousand Needles
833~A Sacred Burial~7~~150~1~Mulgore
2863~Alpha Strike~39~2~150~1~Feralas
5386~Catch of the Day~32~2~150~1~Desolace
6301~Cycle of Rebirth~17~2~150~1~Stonetalon Mountains
5361~Family Tree~32~2~150~1~Thousand Needles
6401~Kaya's Alive~12~2~150~1~Stonetalon Mountains
883~Lakota'mani~10~2~150~1~The Barrens
884~Owatanka~10~2~150~1~The Barrens
772~Rite of Vision~3~~150~1~Mulgore
763~Rites of the Earthmother~1~~150~1~Red Cloud Mesa
14437~Rites of the Earthmother~1~~150~1~Red Cloud Mesa
870~The Forgotten Pools~10~2~150~1~The Barrens
749~The Ravaged Caravan~5~~150~1~Mulgore
751~The Ravaged Caravan~5~~150~1~Mulgore
764~The Venture Co.~5~~150~1~Mulgore
3063~Vengeance on the Northspring~45~2~150~1~Feralas
2862~War on the Woodpaw~39~2~150~1~Feralas
885~Washte Pawne~10~2~150~1~The Barrens
4767~Wind Rider~25~2~150~1~Thousand Needles
752~A Humble Task~1~~75~1~Red Cloud Mesa
5881~Calling in the Reserves~23~2~75~1~Stonetalon Mountains
14041~Cranberry Chutney~1~2~75~1~Pilgrim's Bounty
3092~Etched Note~1~2~75~1~Hunter
775~Journey into Thunder Bluff~3~~75~1~Mulgore
14439~Journey into Thunder Bluff~3~~75~1~Mulgore
769~Kodo Hide Bag~4~2~75~1~Thunder Bluff
6362~Ride to Thunder Bluff~10~2~75~1~The Barrens
3093~Rune-Inscribed Note~1~2~75~1~Shaman
4865~Serpent Wild~24~2~75~1~Thousand Needles
3091~Simple Note~1~2~75~1~Warrior
3094~Verdant Note~1~2~75~1~Druid
2902~Woodpaw Investigation~39~2~75~1~Feralas
6361~A Bundle of Hides~10~2~25~1~The Barrens
1656~A Task Unfinished~1~~25~1~Red Cloud Mesa
1064~Forsaken Aid~13~2~25~1~Thunder Bluff
1489~Hamuul Runetotem~10~2~25~1~Wailing Caverns
854~Journey to the Crossroads~9~2~25~1~Mulgore
874~Mahren Skyseer~9~2~25~1~The Barrens
4542~Message to Freewind Post~23~2~25~1~Thousand Needles
767~Rite of Vision~3~~25~1~Mulgore
6363~Tal the Wind Rider Master~10~2~25~1~The Barrens
6382~The Ashenvale Hunt~20~2~25~1~The Barrens
1196~The Sacred Flame~20~2~25~1~Thunder Bluff
13694~A Valiant Of Thunder Bluff~77~2~10~1~Argent Tournament
936~Assisting Arch Druid Runetotem~47~2~10~1~Orgrimmar
3762~Assisting Arch Druid Runetotem~47~2~10~1~Thunder Bluff
3784~Assisting Arch Druid Runetotem~47~2~10~1~Undercity
3261~Jorn Skyseer~10~2~10~1~The Barrens
3782~Morrowgrain Research~47~2~10~1~Thunder Bluff
1490~Nara Wildmane~10~2~10~1~Wailing Caverns
2965~Portents of Uldum~45~2~10~1~Thunder Bluff
2967~Return to Thunder Bluff~45~2~10~1~Thunder Bluff
860~Sergra Darkthorn~10~2~10~1~The Barrens
235~The Ashenvale Hunt~20~2~10~1~Orgrimmar
742~The Ashenvale Hunt~20~2~10~1~Thunder Bluff
886~The Barrens Oases~10~2~10~1~The Barrens
1000~The New Frontier~54~2~10~1~Thunder Bluff
1004~The New Frontier~54~2~10~1~Undercity
1018~The New Frontier~54~2~10~1~Orgrimmar
2440~The Platinum Discs~40~2~10~1~Thunder Bluff
13709~Valiant Of Thunder Bluff~77~2~10~1~Argent Tournament
13773~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13776~A Valiant's Field Training~77~2~250~2~Argent Tournament
13774~A Worthy Weapon~77~2~250~2~Argent Tournament
13858~At The Enemy's Gates~77~2~250~2~Argent Tournament
13775~The Edge Of Winter~77~2~250~2~Argent Tournament
13777~The Grand Melee~77~2~250~2~Argent Tournament
14060~Easy As Pie~1~2~150~2~Pilgrim's Bounty
7362~Ally of the Tauren~200~2~500~5~Alterac Valley
7738~Perfect Yeti Hide~40~2~250~5~Feralas
8825~Ten Commendation Signets~1~2~150~5~Reputation
8843~Ten Commendation Signets~1~2~150~5~Reputation
7825~Additional Runecloth~50~2~75~5~Thunder Bluff
3804~Morrowgrain to Thunder Bluff~47~2~75~5~Thunder Bluff
2750~A Bad Egg~42~~10~5~Tanaris
2747~An Extraordinary Egg~42~~10~5~Tanaris
2749~An Ordinary Egg~42~~10~5~Tanaris
7422~Tuft it Out~200~2~10~5~Alterac Valley
8818~One Commendation Signet~1~2~5~5~Reputation
8842~One Commendation Signet~1~2~5~5~Reputation
]] },
{ "Timbermaw Hold", 0, 0,
[[
Ragepaw~Felwood, Morlos'Aran~100~8~~51
Xandivious~No fixed spawn~100~8~~62
Grizzle Snowpaw~Winterspring, Everlook~100~8~~59
Overlord Ror~Felwood, Morlos'Aran~60~8~~51
Chieftain Bloodmaw~Winterspring, West~60~8~~56
High Chief Winterfall~Winterspring, Everlook~40~8~~59
Deadwood Gardener, Deadwood Pathfinder, Deadwood Warrior~Felwood, Morlos'Aran~20~6~~50
Winterfall Ambusher, Winterfall Totemic~No fixed spawn~20~6~~57
Winterfall Den Watcher, Winterfall Pathfinder, Winterfall Runner~Winterspring~20~6~~57
Winterfall Shaman, Winterfall Ursa~Winterspring, Everlook~20~6~~58
Deadwood Avenger, Deadwood Den Watcher, Deadwood Shaman~Winterspring, West~20~6~~55
]], [[
8481~The Root of All Evil~45~~2000~1~Timbermaw Hold
8470~Deadwood Ritual Totem~45~~1400~1~Felwood
8461~Deadwood of the North~45~~1400~1~Timbermaw Hold
8460~Timbermaw Ally~45~~1400~1~Felwood
8464~Winterfall Activity~45~~1400~1~Timbermaw Hold
8471~Winterfall Ritual Totem~50~~1400~1~Winterspring
6031~Runecloth~50~~1000~1~Timbermaw Hold
6032~Sacred Cloth~50~~1000~1~Timbermaw Hold
6221~Deadwood of the North~45~~600~1~Timbermaw Hold
6241~Winterfall Activity~52~1~600~1~Timbermaw Hold
8462~Speak to Nafien~45~~100~1~Felwood
8465~Speak to Salfa~45~~100~1~Felwood
6131~Timbermaw Ally~45~~1000~5~Felwood
8469~Beads for Salfa~50~~300~5~Felwood
8466~Feathers for Grazle~45~~300~5~Felwood
8467~Feathers for Nafien~45~~300~5~Felwood
]] },
{ "Tranquillien", 2, 0,
[[

]], [[
9167~The Traitor's Destruction~15~2~8000~1~Ghostlands
9164~Captives at Deatholme~17~2~3000~1~Ghostlands
9170~Dar'Khan's Lieutenants~17~2~3000~1~Ghostlands
9156~Wanted: Knucklerot and Luzran~9~2~3000~1~Ghostlands
9220~War on Deatholme~17~2~3000~1~Ghostlands
9140~Windrunner Village~9~2~3000~1~Ghostlands
9193~Investigate the Amani Catacombs~14~2~2000~1~Ghostlands
9176~The Twin Ziggurats~15~2~2000~1~Ghostlands
9275~A Little Dash of Seasoning~16~2~1000~1~Ghostlands
9315~Anok'suten~9~2~1000~1~Ghostlands
9281~Clearing the Way~15~2~1000~1~Ghostlands
9171~Culinary Crunch~12~2~1000~1~Ghostlands
9169~Deactivate An'owyn~11~2~1000~1~Ghostlands
9155~Down the Dead Scar~10~2~1000~1~Ghostlands
9157~Forgotten Rituals~9~2~1000~1~Ghostlands
9139~Goldenmist Village~9~2~1000~1~Ghostlands
9163~Into Occupied Territory~11~2~1000~1~Ghostlands
9160~Investigate An'daroth~11~2~1000~1~Ghostlands
9173~Retaking Windrunner Spire~15~2~1000~1~Ghostlands
9150~Salvaging the Past~9~2~1000~1~Ghostlands
9138~Suncrown Village~9~2~1000~1~Ghostlands
9147~The Fallen Courier~9~2~1000~1~Ghostlands
9175~The Lady's Necklace~15~2~1000~1~Ghostlands
9149~The Plagued Coast~10~2~1000~1~Ghostlands
9152~Tomber's Supplies~9~2~1000~1~Ghostlands
9199~Troll Juju~14~2~1000~1~Ghostlands
9192~Trouble at the Underlight Mines~11~2~1000~1~Ghostlands
9207~Underlight Ore Samples~11~2~1000~1~Ghostlands
9174~Vanquishing Aquantion~9~2~1000~1~Ghostlands
9216~Rotting Hearts~15~2~500~1~Ghostlands
9218~Spinal Dust~15~2~500~1~Ghostlands
9877~A Restorative Draught~17~2~250~1~Ghostlands
9166~Deliver the Plans to An'telas~11~2~250~1~Ghostlands
9148~Delivery to Tranquillien~9~2~250~1~Ghostlands
9133~Fly to Silvermoon City~10~2~250~1~Ghostlands
9130~Goods from Silvermoon City~10~2~250~1~Ghostlands
9172~Report to Magister Kaendris~15~2~250~1~Ghostlands
9758~Return to Arcanist Vandril~9~2~250~1~Ghostlands
9135~Return to Quartermaster Lymel~10~2~250~1~Ghostlands
9134~Skymistress Gloaming~10~2~250~1~Ghostlands
9327~The Forsaken~9~2~250~1~Ghostlands
9329~The Forsaken~9~2~250~1~Ghostlands
9151~The Sanctum of the Sun~17~2~250~1~Ghostlands
9217~More Rotting Hearts~15~2~500~5~Ghostlands
9219~More Spinal Dust~15~2~500~5~Ghostlands
]] },
{ "Undercity", 2, 2,
[[

]], [[
451~A Recipe For Death~9~~500~1~Silverpine Forest
1014~Arugal Must Die~18~2~500~1~Shadowfang Keep
3341~Bring the End~33~2~500~1~Razorfen Downs
1098~Deathstalkers in Shadowfang~18~2~500~1~Shadowfang Keep
524~Elixir of Agony~24~2~500~1~Hillsbrad Foothills
4974~For The Horde!~55~2~500~1~Blackrock Spire
1109~Going, Going, Guano!~22~2~500~1~Razorfen Kraul
1113~Hearts of Zeal~30~2~500~1~Scarlet Monastery
1048~Into The Scarlet Monastery~30~2~500~1~Scarlet Monastery
14355~Into The Scarlet Monastery~30~2~500~1~Scarlet Monastery
6163~Ramstein~56~2~500~1~Stratholme
2937~Summoning Shadra~40~2~500~1~The Hinterlands
1013~The Book of Ur~16~2~500~1~Shadowfang Keep
4768~The Darkstone Tablet~57~~500~1~Blackrock Spire
5511~The Key to Scholomance~55~2~500~1~Western Plaguelands
7201~The Last Element~48~2~500~1~Blackrock Depths
7783~The Lord of Blackrock~60~2~500~1~Orgrimmar
7784~The Lord of Blackrock~60~2~500~1~Orgrimmar
5725~The Power to Destroy...~9~2~500~1~Ragefire Chasm
14356~The Power to Destroy...~9~2~500~1~Ragefire Chasm
382~The Red Messenger~2~2~500~1~Deathknell
4061~The Rise of the Machines~52~2~500~1~Burning Steppes
2938~Venom to the Undercity~40~2~500~1~The Hinterlands
1051~Vorrel's Revenge~25~2~500~1~Scarlet Monastery
7817~A Donation of Mageweave~40~2~350~1~Undercity
7818~A Donation of Runecloth~50~2~350~1~Undercity
7814~A Donation of Silk~26~2~350~1~Undercity
7813~A Donation of Wool~12~2~350~1~Undercity
442~Assault on Fenris Isle~10~~350~1~Silverpine Forest
515~Elixir of Agony~24~~350~1~Hillsbrad Foothills
553~Helcular's Revenge~29~2~350~1~Hillsbrad Foothills
547~Humbert's Sword~26~2~350~1~Hillsbrad Foothills
4642~Melding of Influences~48~2~350~1~Undercity
1383~Nothing But The Truth~37~2~350~1~Duskwood
544~Prison Break In~30~2~350~1~Hillsbrad Foothills
864~Return to Apothecary Zinge~38~2~350~1~Undercity
6324~Return to Podrig~10~2~350~1~Silverpine Forest
3902~Scavenging Deathknell~2~2~350~1~Deathknell
546~Souvenirs of Death~20~2~350~1~Hillsbrad Foothills
1657~Stinking Up Southshore~25~~350~1~Seasonal
520~The Crown of Will~34~2~350~1~Hillsbrad Foothills
1086~The Flying Machine Airport~13~2~350~1~Thunder Bluff
426~The Mills Overrun~6~2~350~1~Tirisfal Glades
364~The Mindless Ones~1~2~350~1~Deathknell
6148~The Scarlet Oracle, Demetria~56~~350~1~Eastern Plaguelands
491~Wand to Bethor~12~~350~1~Silverpine Forest
4294~... and a Batch of Ooze~48~2~250~1~Undercity
530~A Husband's Revenge~10~~250~1~Silverpine Forest
367~A New Plague~6~2~250~1~Tirisfal Glades
368~A New Plague~6~2~250~1~Tirisfal Glades
492~A New Plague~6~2~250~1~Tirisfal Glades
447~A Recipe For Death~9~~250~1~Silverpine Forest
450~A Recipe For Death~9~~250~1~Silverpine Forest
4293~A Sample of Slime...~48~2~250~1~Undercity
5098~All Along the Watchtowers~50~2~250~1~Western Plaguelands
479~Ambermill Investigations~10~~250~1~Silverpine Forest
99~Arugal's Folly~9~~250~1~Silverpine Forest
422~Arugal's Folly~9~~250~1~Silverpine Forest
423~Arugal's Folly~9~~250~1~Silverpine Forest
424~Arugal's Folly~9~~250~1~Silverpine Forest
370~At War With The Scarlet Crusade~5~2~250~1~Tirisfal Glades
371~At War With The Scarlet Crusade~5~2~250~1~Tirisfal Glades
372~At War With The Scarlet Crusade~5~2~250~1~Tirisfal Glades
427~At War With The Scarlet Crusade~5~2~250~1~Tirisfal Glades
527~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
528~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
529~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
532~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
539~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
541~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
14351~Battle of Hillsbrad~19~2~250~1~Hillsbrad Foothills
1434~Befouled by Satyr~25~2~250~1~Orgrimmar
1066~Blood of Innocents~13~2~250~1~Thunder Bluff
477~Border Crossings~10~~250~1~Silverpine Forest
557~Bracers of Binding~30~2~250~1~Hillsbrad Foothills
7281~Brotherly Love~51~2~250~1~Alterac Valley
4506~Corrupted Sabers~49~2~250~1~Felwood
567~Dangerous!~17~2~250~1~Hillsbrad Foothills
354~Deaths in the Family~7~2~250~1~Tirisfal Glades
5482~Doom Weed~5~2~250~1~Tirisfal Glades
6135~Duskwing, Oh How I Hate Thee...~56~~250~1~Eastern Plaguelands
509~Elixir of Agony~24~2~250~1~Hillsbrad Foothills
501~Elixir of Pain~21~2~250~1~Hillsbrad Foothills
499~Elixir of Suffering~19~2~250~1~Hillsbrad Foothills
435~Escorting Erland~10~~250~1~Silverpine Forest
365~Fields of Grief~4~2~250~1~Tirisfal Glades
848~Fungal Spores~10~2~250~1~The Barrens
358~Graverobbers~4~2~250~1~Tirisfal Glades
552~Helcular's Revenge~29~2~250~1~Hillsbrad Foothills
9177~Journey to Undercity~15~~250~1~Undercity
9180~Journey to Undercity~15~2~250~1~Undercity
2995~Lines of Communication~42~2~250~1~Undercity
6395~Marla's Last Wish~3~2~250~1~Deathknell
380~Night Web's Hollow~2~2~250~1~Deathknell
1470~Piercing the Veil~1~2~250~1~Warlock
374~Proof of Demise~5~2~250~1~Tirisfal Glades
421~Prove Your Worth~9~~250~1~Silverpine Forest
452~Pyrewood Ambush~12~~250~1~Silverpine Forest
3901~Rattling the Rattlecages~1~2~250~1~Deathknell
2342~Reclaimed Treasures~33~2~250~1~Uldaman
443~Rot Hide Ichor~10~~250~1~Silverpine Forest
1358~Sample for Helbrim~10~~250~1~Undercity
5096~Scarlet Diversions~50~2~250~1~Western Plaguelands
3570~Seeping Corruption~45~~250~1~Undercity
962~Serpentbloom~14~2~250~1~Wailing Caverns
7321~Soothing Turtle Bisque~28~2~250~1~Cooking
556~Stone Tokens~30~2~250~1~Hillsbrad Foothills
654~Tanaris Field Sampling~38~2~250~1~Tanaris
5231~Target: Dalson's Tears~50~2~250~1~Western Plaguelands
5229~Target: Felstone Field~50~2~250~1~Western Plaguelands
5235~Target: Gahrron's Withering~50~2~250~1~Western Plaguelands
5233~Target: Writhing Haunt~50~2~250~1~Western Plaguelands
1435~The Burning of Spirits~25~2~250~1~Orgrimmar
375~The Chill of Death~7~2~250~1~Tirisfal Glades
6136~The Corpulent One~56~2~250~1~Eastern Plaguelands
1481~The Corrupter~25~2~250~1~Desolace
1482~The Corrupter~25~2~250~1~Desolace
14350~The Crimson Courier~56~2~250~1~Eastern Plaguelands
518~The Crown of Will~34~2~250~1~Hillsbrad Foothills
519~The Crown of Will~34~2~250~1~Hillsbrad Foothills
521~The Crown of Will~34~2~250~1~Hillsbrad Foothills
376~The Damned~2~2~250~1~Deathknell
437~The Dead Fields~10~~250~1~Silverpine Forest
408~The Family Crypt~7~2~250~1~Tirisfal Glades
5049~The Jeremiah Blues~50~2~250~1~Undercity
411~The Prodigal Lich Returns~5~2~250~1~Tirisfal Glades
6133~The Ranger Lord's Behest~54~~250~1~Eastern Plaguelands
381~The Scarlet Crusade~2~2~250~1~Deathknell
12787~The Undercity~65~2~250~1~Special
13729~The Valiant's Challenge~77~2~250~1~Argent Tournament
13721~The Valiant's Charge~77~2~250~1~Argent Tournament
480~The Weaver~10~~250~1~Silverpine Forest
6022~To Kill With Purpose~54~~250~1~Eastern Plaguelands
1164~To Steal From Thieves~27~2~250~1~Undercity
6042~Un-Life's Little Annoyances~54~2~250~1~Eastern Plaguelands
2934~Undamaged Venom Sac~40~2~250~1~The Hinterlands
2933~Venom Bottles~40~2~250~1~The Hinterlands
566~WANTED: Baron Vardus~17~2~250~1~Hillsbrad Foothills
549~WANTED: Syndicate Personnel~17~2~250~1~Hillsbrad Foothills
398~Wanted: Maggot Eye~4~2~250~1~Tirisfal Glades
4505~Well of Corruption~49~2~250~1~Felwood
361~A Letter Undelivered~4~2~150~1~Tirisfal Glades
404~A Putrid Task~4~2~150~1~Tirisfal Glades
853~Apothecary Zamah~10~2~150~1~The Barrens
516~Beren's Peril~16~~150~1~Silverpine Forest
545~Dalaran Patrols~30~2~150~1~Hillsbrad Foothills
445~Delivery to Silverpine Forest~9~2~150~1~Tirisfal Glades
502~Elixir of Pain~21~2~150~1~Hillsbrad Foothills
425~Ivar the Foul~10~~150~1~Silverpine Forest
493~Journey to Hillsbrad Foothills~19~~150~1~Silverpine Forest
478~Maps and Runes~10~~150~1~Silverpine Forest
1391~Nothing But The Truth~37~2~150~1~Duskwood
409~Proving Allegiance~5~2~150~1~Tirisfal Glades
356~Rear Guard Patrol~6~2~150~1~Tirisfal Glades
430~Return to Quinn~10~~150~1~Silverpine Forest
1067~Return to Thunder Bluff~13~2~150~1~Thunder Bluff
379~Slake That Thirst~38~2~150~1~Tanaris
438~The Decrepit Ferry~10~~150~1~Silverpine Forest
357~The Lich's Identity~5~2~150~1~Undercity
383~Vital Intelligence~2~2~150~1~Deathknell
590~A Rogue's Deal~1~2~75~1~Deathknell
513~Elixir of Agony~24~2~75~1~Hillsbrad Foothills
517~Elixir of Agony~24~2~75~1~Hillsbrad Foothills
3096~Encrypted Scroll~1~~75~1~Rogue
9621~Envoy to the Horde~15~2~75~1~Undercity
9812~Envoy to the Horde~15~2~75~1~Undercity
11449~Fire Training~1~~75~1~Seasonal
3098~Glyphic Scroll~1~~75~1~Mage
5481~Gordo's Task~5~2~75~1~Tirisfal Glades
3097~Hallowed Scroll~1~~75~1~Priest
243~Into the Field~38~2~75~1~Tanaris
8273~Oran's Gratitude~42~~75~1~The Hinterlands
441~Raleigh and the Undercity~10~~75~1~Silverpine Forest
448~Report to Hadrec~10~~75~1~Silverpine Forest
460~Resting in Pieces~12~~75~1~Silverpine Forest
366~Return the Book~5~2~75~1~Tirisfal Glades
6147~Return to Nathanos~56~2~75~1~Eastern Plaguelands
5230~Return to the Bulwark~50~2~75~1~Western Plaguelands
5232~Return to the Bulwark~50~2~75~1~Western Plaguelands
5234~Return to the Bulwark~50~2~75~1~Western Plaguelands
5236~Return to the Bulwark~50~2~75~1~Western Plaguelands
360~Return to the Magistrate~6~2~75~1~Tirisfal Glades
6323~Ride to the Undercity~10~2~75~1~Silverpine Forest
2782~Rin'ji's Secret~42~2~75~1~The Hinterlands
363~Rude Awakening~1~2~75~1~Deathknell
3568~Seeping Corruption~45~2~75~1~Undercity
3095~Simple Scroll~1~~75~1~Warrior
14037~Spice Bread Stuffing~1~2~75~1~Pilgrim's Bounty
3099~Tainted Scroll~1~~75~1~Warlock
1480~The Corrupter~25~2~75~1~Desolace
449~The Deathstalkers' Report~10~~75~1~Silverpine Forest
440~The Engraved Ring~10~~75~1~Silverpine Forest
362~The Haunted Mills~7~2~75~1~Tirisfal Glades
461~The Hidden Niche~12~~75~1~Silverpine Forest
494~Time To Strike~19~2~75~1~Hillsbrad Foothills
14044~Undersupplied in the Undercity~1~2~75~1~Pilgrim's Bounty
429~Wild Hearts~10~~75~1~Silverpine Forest
369~A New Plague~6~2~25~1~Tirisfal Glades
8~A Rogue's Deal~1~2~25~1~Deathknell
496~Elixir of Suffering~19~2~25~1~Hillsbrad Foothills
407~Fields of Grief~4~2~25~1~Tirisfal Glades
359~Forsaken Duties~6~2~25~1~Tirisfal Glades
428~Lost Deathstalkers~10~~25~1~Silverpine Forest
6322~Michael Garrett~10~2~25~1~Silverpine Forest
1372~Nothing But The Truth~37~2~25~1~Duskwood
1388~Nothing But The Truth~37~2~25~1~Duskwood
439~Rot Hide Clues~10~2~25~1~Silverpine Forest
444~Rot Hide Origins~10~~25~1~Silverpine Forest
6321~Supplying the Sepulcher~10~2~25~1~Silverpine Forest
5961~The Champion of the Banshee Queen~54~2~25~1~Undercity
405~The Prodigal Lich~5~2~25~1~Tirisfal Glades
446~Thule Ravenclaw~10~~25~1~Silverpine Forest
5093~A Call to Arms: The Plaguelands!~50~2~10~1~Western Plaguelands
5094~A Call to Arms: The Plaguelands!~50~2~10~1~Western Plaguelands
5095~A Call to Arms: The Plaguelands!~50~2~10~1~Western Plaguelands
10374~A Call to Arms: The Plaguelands!~50~2~10~1~Western Plaguelands
6605~A Strange One~49~2~10~1~Winterspring
13695~A Valiant Of Undercity~77~2~10~1~Argent Tournament
481~Dalar's Analysis~10~~10~1~Silverpine Forest
482~Dalaran's Intentions~10~~10~1~Silverpine Forest
232~Errand for Apothecary Zinge~38~2~10~1~Undercity
238~Errand for Apothecary Zinge~38~2~10~1~Undercity
14036~Pilgrim's Bounty~1~~10~1~Pilgrim's Bounty
3221~Speak with Renferrel~10~~10~1~Silverpine Forest
355~Speak with Sevren~7~2~10~1~Tirisfal Glades
14349~The Call to Command~56~~10~1~Eastern Plaguelands
5228~The Scourge Cauldrons~50~2~10~1~Western Plaguelands
13710~Valiant Of Undercity~77~2~10~1~Argent Tournament
4769~Vivian Lagrave and the Darkstone Tablet~57~~10~1~Blackrock Spire
1359~Zinge's Delivery~10~~10~1~Undercity
13778~A Blade Fit For A Champion~77~2~250~2~Argent Tournament
13781~A Valiant's Field Training~77~2~250~2~Argent Tournament
13779~A Worthy Weapon~77~2~250~2~Argent Tournament
13860~At The Enemy's Gates~77~2~250~2~Argent Tournament
13780~The Edge Of Winter~77~2~250~2~Argent Tournament
13782~The Grand Melee~77~2~250~2~Argent Tournament
14058~She Says Potato~1~2~150~2~Pilgrim's Bounty
14059~We're Out of Cranberry Chutney Again?~1~2~150~2~Pilgrim's Bounty
7363~The Human Condition~200~2~500~5~Alterac Valley
3911~The Last Element~48~~250~5~Blackrock Depths
8826~Ten Commendation Signets~1~2~150~5~Reputation
8833~Ten Commendation Signets~1~2~150~5~Reputation
7819~Additional Runecloth~50~2~75~5~Undercity
7423~I've Got A Fever For More Bone Chips~200~2~10~5~Alterac Valley
8817~One Commendation Signet~1~2~5~5~Reputation
8832~One Commendation Signet~1~2~5~5~Reputation
]] },
{ "Valiance Expedition", 1, 0,
[[

]], [[
24710~Deliverance from the Pit~78~1~500~1~Pit of Saron
24499~Echoes of Tortured Souls~78~1~500~1~The Forge of Souls
12019~Last Rites~68~1~500~1~Borean Tundra
13347~Reborn From The Ashes~71~1~500~1~Dragonblight
12499~Return To Angrathar~71~1~500~1~Dragonblight
13377~The Battle For The Undercity~71~1~500~1~Dragonblight
24498~The Path to the Citadel~78~1~500~1~Pit of Saron
12301~The Truth Shall Set Us Free~71~1~500~1~Dragonblight
13364~Tirion's Gambit~77~2~500~1~Icecrown
13403~Tirion's Gambit~77~1~500~1~Icecrown
12474~To Fordragon Hold!~71~1~500~1~Dragonblight
12249~Ursoc, the Bear God~73~1~500~1~Grizzly Hills
24500~Wrath of the Lich King~78~1~500~1~Halls of Reflection
12246~A Possible Link~73~1~350~1~Grizzly Hills
11250~All Hail the Conqueror of Skorn!~68~1~350~1~Howling Fjord
11326~Alpha Worg~69~1~350~1~Howling Fjord
11701~Back to the Airstrip~68~1~350~1~Borean Tundra
12467~Chasing Icestorm: Thel'zan's Phylactery~71~1~350~1~Dragonblight
11359~Demolishing Megalith~69~1~350~1~Howling Fjord
11723~Deploy the Shake-n-Quake!~68~1~350~1~Borean Tundra
12478~Frostmourne Cavern~71~1~350~1~Dragonblight
11673~Get Me Outa Here!~69~1~350~1~Borean Tundra
11873~Give Fizzcrank the News~68~1~350~1~Borean Tundra
11421~It Goes to 11...~68~1~350~1~Howling Fjord
11670~It Was The Orcs, Honest!~69~1~350~1~Borean Tundra
12277~Leave Nothing to Chance~71~1~350~1~Dragonblight
11788~Lefty Loosey, Righty Tighty~68~1~350~1~Borean Tundra
11494~Lightning Infused Relics~68~1~350~1~Howling Fjord
11730~Master and Servant~68~1~350~1~Borean Tundra
11332~Mission: Plague This!~68~1~350~1~Howling Fjord
12464~My Old Enemy~71~1~350~1~Dragonblight
11236~Necro Overlord Mezhen~68~1~350~1~Howling Fjord
12326~Steamtank Surprise~71~1~350~1~Dragonblight
11249~Stop the Ascension!~68~1~350~1~Howling Fjord
12457~The Chain Gun And You~71~1~350~1~Dragonblight
11495~The Delicate Sound of Thunder~68~1~350~1~Howling Fjord
11238~The Frost Wyrm and its Master~68~1~350~1~Howling Fjord
11798~The Gearmaster~68~1~350~1~Borean Tundra
12169~The High Cultist~71~1~350~1~Dragonblight
11452~The Slumbering King~68~1~350~1~Howling Fjord
11470~There Exists No Honor Among Birds~68~1~350~1~Howling Fjord
12441~Wanted: High Shaman Bloodpaw~71~1~350~1~Dragonblight
12438~Wanted: Kreug Oathbreaker~71~1~350~1~Dragonblight
12442~Wanted: Onslaught Commander Iustus~71~1~350~1~Dragonblight
11718~A Bot in Mammoth's Clothing~68~1~250~1~Borean Tundra
12067~A Letter for Home~71~1~250~1~Dragonblight
11726~A Little Bit of Spice~68~1~250~1~Borean Tundra
12321~A Righteous Sermon~71~1~250~1~Dragonblight
13370~A Royal Coup~71~1~250~1~Dragonblight
12310~A Swift Response~73~1~250~1~Grizzly Hills
12473~An End And A Beginning~71~1~250~1~Dragonblight
12295~An Exercise in Diplomacy~73~1~250~1~Grizzly Hills
11344~Anguish of Nifflevar~68~1~250~1~Howling Fjord
12462~Breaking Off A Piece~71~1~250~1~Dragonblight
11247~Burn Skorn, Burn!~68~1~250~1~Howling Fjord
11938~Buying Some Time~68~1~250~1~Borean Tundra
11965~Call to Arms!~68~1~250~1~Borean Tundra
12143~Canyon Chase~72~1~250~1~Dragonblight
11443~Daggercap Divin'~68~1~250~1~Howling Fjord
11235~Dealing With Gjalerbron~68~1~250~1~Howling Fjord
11889~Death From Above~68~1~250~1~Borean Tundra
11645~Dirty, Stinkin' Snobolds!~69~1~250~1~Borean Tundra
11269~Down to the Wire~69~1~250~1~Howling Fjord
11290~Dragonflayer Battle Plans~68~1~250~1~Howling Fjord
11429~Drop It then Rock It!~68~1~250~1~Howling Fjord
12217~Eagle Eyes~73~1~250~1~Grizzly Hills
11795~Emergency Protocol: Section 8.2, Paragraph C~68~1~250~1~Borean Tundra
11796~Emergency Protocol: Section 8.2, Paragraph D~68~1~250~1~Borean Tundra
11792~Enemies of the Light~68~1~250~1~Borean Tundra
12308~Escape from Silverbrook~73~1~250~1~Grizzly Hills
13524~Escape from Silverbrook~73~1~250~1~Grizzly Hills
11468~Falcon Versus Hawk~68~1~250~1~Howling Fjord
13369~Fate, Up Against Your Will~71~1~250~1~Dragonblight
11956~Finding the Phylactery~68~1~250~1~Borean Tundra
12237~Flight of the Wintergarde Defender~71~1~250~1~Dragonblight
11904~Fruits of Our Labor~68~1~250~1~Borean Tundra
11715~Fueling the Project~68~1~250~1~Borean Tundra
13314~Get the Message~77~1~250~1~Icecrown
11237~Gjalerbron Attack Plans~68~1~250~1~Howling Fjord
11246~Gruesome, But Necessary~68~1~250~1~Howling Fjord
11653~Hah... You're Not So Big Now!~69~1~250~1~Borean Tundra
11430~Harpoon Master Yavus~68~1~250~1~Howling Fjord
11329~I'll Try Anything!~69~1~250~1~Howling Fjord
11699~I'm Stuck in this Damned Cage... But Not For Long!~68~1~250~1~Borean Tundra
11243~If Valgarde Falls...~68~1~250~1~Howling Fjord
12282~Imprints on the Past~71~1~250~1~Dragonblight
11239~In Service to the Light~68~1~250~1~Howling Fjord
11333~Into the World of Spirits~68~1~250~1~Howling Fjord
11903~It's Time for Action~68~1~250~1~Borean Tundra
12226~Just Passing Through~73~1~250~1~Grizzly Hills
11650~Just a Few More Things...~69~1~250~1~Borean Tundra
12167~Kill the Cultists~71~1~250~1~Dragonblight
12292~Local Support~73~1~250~1~Grizzly Hills
11426~Locating the Mechanism~68~1~250~1~Howling Fjord
11728~Lupus Pupus~68~1~250~1~Borean Tundra
11355~March of the Giants~69~1~250~1~Howling Fjord
11698~Might As Well Wipe Out the Scourge~68~1~250~1~Borean Tundra
11202~Mission: Eternal Flame~68~1~250~1~Howling Fjord
11327~Mission: Package Retrieval~68~1~250~1~Howling Fjord
12269~Not In Our Mine~71~1~250~1~Dragonblight
11231~Of Keys and Cages~68~1~250~1~Howling Fjord
11693~Oh Great... Plagued Magnataur!~68~1~250~1~Borean Tundra
11190~One Size Does Not Fit All~68~1~250~1~Howling Fjord
11477~Out of My Element?~68~1~250~1~Howling Fjord
12142~Pest Control~72~1~250~1~Dragonblight
11658~Plan B~69~1~250~1~Borean Tundra
11897~Plug the Sinkholes~68~1~250~1~Borean Tundra
12465~Plunderbeard's Journal~71~1~250~1~Dragonblight
11255~Prisoners of Wyrmskull~68~1~250~1~Howling Fjord
11697~Rats, Tinky Went into the Necropolis!~68~1~250~1~Borean Tundra
11712~Re-Cursive~68~1~250~1~Borean Tundra
12212~Replenishing the Storehouse~73~1~250~1~Grizzly Hills
12035~Repurposed Technology~68~1~250~1~Borean Tundra
12253~Rescue from Town Square~71~1~250~1~Dragonblight
11244~Rescuing the Rescuers~68~1~250~1~Howling Fjord
11278~Return to Valgarde~68~1~250~1~Howling Fjord
11154~Scare the Guano Out of Them!~69~1~250~1~Howling Fjord
12455~Scattered To The Wind~71~1~250~1~Dragonblight
11713~Scouting the Sinkholes~68~1~250~1~Borean Tundra
12222~Secrets of the Flamebinders~73~1~250~1~Grizzly Hills
13387~Securing the Perimeter~77~1~250~1~Icecrown Citadel
11155~Shoveltusk Soup Again?~68~1~250~1~Howling Fjord
13397~Sindragosa's Fall~77~1~250~1~Icecrown
11432~Sleeping Giants~68~1~250~1~Howling Fjord
12092~Strengthen the Ancients~71~1~250~1~Dragonblight
11300~Stunning Defeat at the Ring~68~1~250~1~Howling Fjord
11944~Surrounded!~68~1~250~1~Borean Tundra
11913~Take No Chances~68~1~250~1~Borean Tundra
12216~Take Their Rear!~73~1~250~1~Grizzly Hills
12272~The Bleeding Ore~71~1~250~1~Dragonblight
11322~The Cleansing~69~1~250~1~Howling Fjord
11157~The Clutches of Evil~68~1~250~1~Howling Fjord
11277~The Depths of Depravity~68~1~250~1~Howling Fjord
11343~The Echo of Ymiron~68~1~250~1~Howling Fjord
12219~The Failed World Tree~73~1~250~1~Grizzly Hills
12258~The Fate of the Dead~71~1~250~1~Dragonblight
12291~The Forgotten Tale~71~1~250~1~Dragonblight
11794~The Hunt is On~68~1~250~1~Borean Tundra
12166~The Liquid Fire of Elune~71~1~250~1~Dragonblight
11358~The Lodestone~69~1~250~1~Howling Fjord
12290~The Murkweed Elixir~71~1~250~1~Dragonblight
12311~The Noble's Crypt~71~1~250~1~Dragonblight
11410~The One That Got Away~68~1~250~1~Howling Fjord
12477~The Path of Redemption~71~1~250~1~Dragonblight
11420~The Path to Payback~68~1~250~1~Howling Fjord
11465~The Ransacked Caravan~68~1~250~1~Howling Fjord
12276~The Search for Slinkin~71~1~250~1~Dragonblight
11288~The Shining Light~68~1~250~1~Howling Fjord
11797~The Siege~68~1~250~1~Borean Tundra
12086~The Son of Karkut~68~1~250~1~Borean Tundra
12255~The Thane of Voldrune~73~1~250~1~Grizzly Hills
11284~The Yeti Next Door~68~1~250~1~Howling Fjord
11694~There's Something Going On In Those Caves~68~1~250~1~Borean Tundra
12223~Thinning the Ranks~73~1~250~1~Grizzly Hills
11475~Tools to Get the Job Done~68~1~250~1~Howling Fjord
11245~Towers of Certain Doom~68~1~250~1~Howling Fjord
11460~Trust is Earned~68~1~250~1~Howling Fjord
11188~Two Wrongs...~68~1~250~1~Howling Fjord
12248~Vordrassil's Sapling~73~1~250~1~Grizzly Hills
12250~Vordrassil's Seeds~73~1~250~1~Grizzly Hills
11483~We Can Rebuild It~68~1~250~1~Howling Fjord
11484~We Have the Technology~68~1~250~1~Howling Fjord
12475~What Secrets Men Hide~71~1~250~1~Dragonblight
11710~What's the Matter with the Transmatter?~68~1~250~1~Borean Tundra
11942~Words of Power~68~1~250~1~Borean Tundra
12302~Words of Warning~73~1~250~1~Grizzly Hills
11789~A Soldier in Need~68~1~150~1~Borean Tundra
11276~And Then There Were Two...~68~1~150~1~Howling Fjord
12227~Doing Your Duty~73~1~150~1~Grizzly Hills
11603~In Wine, Truth~68~1~150~1~Borean Tundra
11901~Military?  What Military?~68~1~150~1~Borean Tundra
11908~Reference Material~68~1~150~1~Borean Tundra
11600~The Late William Allerton~68~1~150~1~Borean Tundra
12215~Them or Us!~73~1~150~1~Grizzly Hills
11418~We Call Him Steelfeather~68~1~150~1~Howling Fjord
11330~Absholutely... Thish Will Work!~68~1~75~1~Howling Fjord
11932~Cowards and Fools~68~1~75~1~Borean Tundra
11790~Cultists Among Us~68~1~75~1~Borean Tundra
11920~Cultists Among Us~68~1~75~1~Borean Tundra
12105~Descent into Darkness~73~1~75~1~Grizzly Hills
13386~Exploiting an Opening~77~1~75~1~Icecrown
13396~Futility~77~1~75~1~Icecrown
11289~Guided by Honor~68~1~75~1~Howling Fjord
13362~Knowledge is a Terrible Burden~77~2~75~1~Icecrown
11601~Lost and Found~68~1~75~1~Borean Tundra
12225~Mmm... Amberseeds!~73~1~75~1~Grizzly Hills
13087~Northern Cooking~65~1~75~1~Cooking
13088~Northern Cooking~65~1~75~1~Cooking
11902~Pernicious Evidence~68~1~75~1~Borean Tundra
12463~Plunderbeard Must Be Found!~71~1~75~1~Dragonblight
13392~Return to the Surface~77~1~75~1~Icecrown
11604~A Deserter~68~1~25~1~Borean Tundra
12294~A Tentative Pact~73~1~25~1~Grizzly Hills
12466~Chasing Icestorm: The 7th Legion Front~71~1~25~1~Dragonblight
12293~Close the Deal~73~1~25~1~Grizzly Hills
11793~Further Investigation~68~1~25~1~Borean Tundra
12918~Gem Perfection~65~1~25~1~Jewelcrafting
13004~Gem Perfection~65~1~25~1~Jewelcrafting
12325~Into Hostile Territory~71~1~25~1~Dragonblight
13341~Joining the Assault~77~1~25~1~Icecrown
11962~One Last Delivery~68~1~25~1~Borean Tundra
12287~Orik Trueheart and the Forgotten Shore~71~1~25~1~Dragonblight
11478~Outpost Over Yonder...~68~1~25~1~Howling Fjord
12305~Parting Thoughts~71~1~25~1~Dragonblight
13418~Preparations for War~77~1~25~1~Icecrown
12109~Report to Gryan Stoutmantle... Again~73~1~25~1~Grizzly Hills
12312~Secrets of the Scourge~71~1~25~1~Dragonblight
12088~Thassarian, the Death Knight~68~1~25~1~Borean Tundra
12511~The Hills Have Us~73~1~25~1~Grizzly Hills
11273~The Human League~68~1~25~1~Howling Fjord
12157~The Lost Courier~71~1~25~1~Dragonblight
13225~The Skybreaker~77~1~25~1~Icecrown
11291~To Westguard Keep!~68~1~25~1~Howling Fjord
11963~Weapons for Farshire~68~1~25~1~Borean Tundra
11274~Zedd's Probably Dead~68~1~25~1~Howling Fjord
12439~A Disturbance In The West~71~1~10~1~Dragonblight
11727~A Time for Heroes~68~1~10~1~Borean Tundra
12495~Audience With The Dragon Queen~71~1~10~1~Dragonblight
11692~Check in With Bixie~68~1~10~1~Borean Tundra
11707~Distress Call~68~1~10~1~Borean Tundra
11672~Enlistment Day~68~1~10~1~Borean Tundra
11406~Everything Must Be Ready~68~1~10~1~Howling Fjord
11928~Farshire~68~1~10~1~Borean Tundra
12472~Finality~71~1~10~1~Dragonblight
12309~Find Durkon!~71~1~10~1~Dragonblight
11725~Finding Pilot Tailspin~68~1~10~1~Borean Tundra
13296~Get to Ymirheim!~77~1~10~1~Icecrown
12174~High Commander Halford Wyrmbane~71~1~10~1~Dragonblight
12298~High Commander Halford Wyrmbane~71~1~10~1~Dragonblight
11489~Iron Rune Constructs and You: Collecting Data~68~1~10~1~Howling Fjord
11485~Iron Rune Constructs and You: Rocket Jumping~68~1~10~1~Howling Fjord
11491~Iron Rune Constructs and You: The Bluff~68~1~10~1~Howling Fjord
11700~Let Bixie Know~68~1~10~1~Borean Tundra
11436~Let's Go Surfing Now~68~1~10~1~Howling Fjord
11187~Mage-Lieutenant Malister~68~1~10~1~Howling Fjord
11427~Meet Lieutenant Icehammer...~68~1~10~1~Howling Fjord
11328~Mission: Forsaken Intel~68~1~10~1~Howling Fjord
12319~Mystery of the Tome~71~1~10~1~Dragonblight
12235~Naxxramas and the Fall of Wintergarde~71~1~10~1~Dragonblight
11501~News From the East~68~1~10~1~Howling Fjord
11791~Notify Arlos~68~1~10~1~Borean Tundra
12171~Of Traitors and Treason~71~1~10~1~Dragonblight
12297~Of Traitors and Treason~71~1~10~1~Dragonblight
11248~Operation: Skornful Wrath~68~1~10~1~Howling Fjord
11474~Problems on the High Bluff~68~1~10~1~Howling Fjord
11199~Report to Scout Knowles~68~1~10~1~Howling Fjord
12251~Return to the High Commander~71~1~10~1~Dragonblight
12766~Speak with your Ambassador~71~1~10~1~Dragonblight
11448~The Explorers' League Outpost~68~1~10~1~Howling Fjord
12168~The Favor of Zangus~71~1~10~1~Dragonblight
13371~The Killing Time~71~1~10~1~Dragonblight
11708~The Mechagnomes~68~1~10~1~Borean Tundra
11299~The Ring of Judgement~68~1~10~1~Howling Fjord
11729~The Ultrasonic Screwdriver~68~1~10~1~Borean Tundra
12440~To Stars' Rest!~71~1~10~1~Dragonblight
12320~Understanding the Language of Death~71~1~10~1~Dragonblight
12281~Understanding the Scourge War Machine~71~1~10~1~Dragonblight
11331~You Tell Him ...Hic!~68~1~10~1~Howling Fjord
12275~The Demo-gnome~71~1~5~1~Dragonblight
13309~Assault by Air~77~1~250~2~Icecrown
13284~Assault by Ground~77~1~250~2~Icecrown
12444~Blackriver Skirmish~73~1~250~2~Grizzly Hills
13336~Blood of the Chosen~77~1~250~2~Icecrown
11153~Break the Blockade~68~1~250~2~Howling Fjord
13333~Capture More Dispatches~77~1~250~2~Icecrown
12289~Kick 'Em While They're Down~73~1~250~2~Grizzly Hills
13280~King of the Mountain~77~1~250~2~Icecrown
12296~Life or Death~73~1~250~2~Grizzly Hills
]] },
{ "Warsong Offensive", 2, 0,
[[

]], [[
13242~Darkness Stirs~71~2~500~1~Dragonblight
24712~Deliverance from the Pit~78~2~500~1~Pit of Saron
24511~Echoes of Tortured Souls~78~2~500~1~The Forge of Souls
11705~Foolish Endeavors~68~2~500~1~Borean Tundra
11916~Hellscream's Champion~68~2~500~1~Borean Tundra
12500~Return To Angrathar~71~2~500~1~Dragonblight
12097~Sarathstra, Scourge of the North~71~2~500~1~Dragonblight
13267~The Battle For The Undercity~71~2~500~1~Undercity
12431~The Conquest Pit: Final Showdown~73~2~500~1~Grizzly Hills
24507~The Path to the Citadel~78~2~500~1~Pit of Saron
11652~The Plains of Nasam~68~2~500~1~Borean Tundra
12136~The Translated Tome~71~2~500~1~Dragonblight
13364~Tirion's Gambit~77~2~500~1~Icecrown
13403~Tirion's Gambit~77~1~500~1~Icecrown
12236~Ursoc, the Bear God~72~2~500~1~Grizzly Hills
24802~Wrath of the Lich King~78~2~500~1~Halls of Reflection
12229~A Possible Link~72~2~350~1~Grizzly Hills
13058~Changing the Wind's Course~77~2~350~1~The Storm Peaks
11664~Escaping the Mist~68~2~350~1~Borean Tundra
13285~Forging the Keystone~77~2~350~1~The Storm Peaks
12126~In Service of the Unholy~71~2~350~1~Dragonblight
11638~Return My Remains~69~2~350~1~Borean Tundra
12091~Wanted: Dreadtalon~71~2~350~1~Dragonblight
12089~Wanted: Magister Keldonus~71~2~350~1~Dragonblight
11592~We Strike!~68~2~350~1~Borean Tundra
12220~A Dark Influence~73~1~250~1~Grizzly Hills
12085~A Letter for Home~71~2~250~1~Dragonblight
12257~A Show of Strength~73~2~250~1~Grizzly Hills
11930~Across Transborea~71~2~250~1~Borean Tundra
12140~All Hail Roanauk!~71~2~250~1~Dragonblight
12882~Ancient Relics~77~2~250~1~The Storm Peaks
12413~Attack on Silverbrook~73~2~250~1~Grizzly Hills
12039~Black Blood of Yogg-Saron~71~2~250~1~Dragonblight
12072~Blightbeasts be Damned!~71~2~250~1~Dragonblight
13313~Blinding the Eyes in the Sky~77~2~250~1~Icecrown
11690~Bring 'Em Back Alive~68~2~250~1~Borean Tundra
11608~Bury Those Cockroaches!~68~2~250~1~Borean Tundra
12145~Canyon Chase~72~2~250~1~Dragonblight
12100~Containing the Rot~71~2~250~1~Dragonblight
13349~Cradle of the Frostbrood~77~2~250~1~Icecrown
11602~Cutting Off the Source~68~2~250~1~Borean Tundra
11688~Damned Filthy Swine~68~2~250~1~Borean Tundra
12241~Destroy the Sapling~72~2~250~1~Grizzly Hills
13038~Distortions in Time~77~2~250~1~The Storm Peaks
13000~Emergency Measures~77~2~250~1~The Storm Peaks
11635~Farseer Grimwalker's Spirit~69~2~250~1~Borean Tundra
12036~From the Depths of Azjol-Nerub~71~2~250~1~Dragonblight
11721~Gammothra the Tormentor~68~2~250~1~Borean Tundra
13257~Herald of War~71~2~250~1~Borean Tundra
12102~In Search of the Ruby Lilac~71~2~250~1~Dragonblight
12125~In Service of Blood~71~2~250~1~Dragonblight
12127~In Service of Frost~71~2~250~1~Dragonblight
11978~Into the Fold~71~2~250~1~Dragonblight
11637~Kaganishu~69~2~250~1~Borean Tundra
12056~Marked for Death: High Cultist Zangus~71~2~250~1~Dragonblight
11724~Massive Moth Omelet?~68~2~250~1~Borean Tundra
13037~Memories of Stormhoof~77~2~250~1~The Storm Peaks
11676~Merciful Freedom~68~2~250~1~Borean Tundra
11643~Mobu's Pneumatic Tank Transjigamarig~68~2~250~1~Borean Tundra
11606~Patience is a Virtue that We Don't Need~68~2~250~1~Borean Tundra
12144~Pest Control~72~2~250~1~Dragonblight
11717~Pollen from the Source~68~2~250~1~Borean Tundra
12073~Pounding the Iron~73~2~250~1~Grizzly Hills
11980~Pride of the Horde~71~2~250~1~Dragonblight
11594~Put Them to Rest~68~2~250~1~Borean Tundra
12048~Scourge Armaments~71~2~250~1~Dragonblight
12917~Speaking with the Wind's Voice~77~2~250~1~The Storm Peaks
11644~Super Strong Metal Plates!~68~2~250~1~Borean Tundra
12436~Supplemental Income~73~2~250~1~Grizzly Hills
11611~Taken by the Scourge~68~2~250~1~Borean Tundra
11598~Taking Back Mightstone Quarry~68~2~250~1~Borean Tundra
12213~The Darkness Beneath~72~2~250~1~Grizzly Hills
12256~The Flamebinders' Secrets~73~2~250~1~Grizzly Hills
12057~The Flesh-Bound Tome~71~2~250~1~Dragonblight
11593~The Honored Dead~68~2~250~1~Borean Tundra
12053~The Might of the Horde~71~2~250~1~Dragonblight
12895~The Missing Bronzebeard~77~2~250~1~The Storm Peaks
12132~The Power to Destroy~71~2~250~1~Dragonblight
12259~The Thane of Voldrune~73~2~250~1~Grizzly Hills
11686~The Warsong Farms~68~2~250~1~Borean Tundra
13034~The Witness and the Hero~77~2~250~1~The Storm Peaks
11716~The Wondrous Bloodspore~68~2~250~1~Borean Tundra
13056~There's Always Time for Revenge~77~2~250~1~The Storm Peaks
11714~Vermin Extermination~68~2~250~1~Borean Tundra
12207~Vordrassil's Fall~72~2~250~1~Grizzly Hills
12242~Vordrassil's Seeds~73~2~250~1~Grizzly Hills
11632~What the Cold Wind Brings...~68~2~250~1~Borean Tundra
13048~Where Time Went Wrong~77~2~250~1~The Storm Peaks
12111~Where the Wild Things Roam~71~2~250~1~Dragonblight
12008~Agmar's Hammer~71~2~150~1~Dragonblight
11983~Blood Oath of the Horde~71~2~150~1~Dragonblight
12247~Children of Ursoc~73~1~150~1~Grizzly Hills
11711~Coward Delivery... Under 30 Minutes or it's Free~68~2~150~1~Borean Tundra
12453~Eyes Above~73~2~150~1~Grizzly Hills
12033~Message from the West~71~2~150~1~Dragonblight
12231~The Bear God's Offspring~72~2~150~1~Grizzly Hills
11722~Trophies of Gammoth~68~2~150~1~Borean Tundra
13348~Futility~77~2~75~1~Icecrown
12424~Gorgonna~73~2~75~1~Grizzly Hills
12423~Mikhail's Journal~73~2~75~1~Grizzly Hills
13090~Northern Cooking~65~2~75~1~Cooking
13258~Opportunity~77~2~75~1~Icecrown
13054~The Missing Tracker~77~2~75~1~The Storm Peaks
13002~Gem Perfection~65~2~25~1~Jewelcrafting
24506~Inside the Frozen Citadel~78~2~25~1~The Forge of Souls
13340~Joining the Assault~77~2~25~1~Icecrown
11616~Message to Hellscream~68~2~25~1~Borean Tundra
11615~Nerub'ar Secrets~68~2~25~1~Borean Tundra
13224~Orgrim's Hammer~77~2~25~1~Icecrown
13419~Preparations for War~77~2~25~1~Icecrown
11618~Reinforcements Incoming...~68~2~25~1~Borean Tundra
12422~Tactical Clemency~73~2~25~1~Grizzly Hills
11651~Tanks a lot...~68~2~25~1~Borean Tundra
12224~The Kor'kron Vanguard!~71~2~25~1~Dragonblight
11614~Untold Truths~68~2~25~1~Borean Tundra
13266~A Life Without Regret~71~2~10~1~Orgrimmar
11977~A Tauren Among Taunka~71~2~10~1~Dragonblight
12071~Attack by Air!~71~2~10~1~Dragonblight
12496~Audience With The Dragon Queen~71~2~10~1~Dragonblight
11703~Get to Getry~68~2~10~1~Borean Tundra
13293~Get to Ymirheim!~77~2~10~1~Icecrown
11585~Hellscream's Vigil~68~2~10~1~Borean Tundra
11586~Hellscream's Vigil~68~2~10~1~Borean Tundra
12115~Koltira and the Language of Death~71~2~10~1~Dragonblight
11636~Magic Carpet Ride~68~2~10~1~Borean Tundra
11709~Nork Bloodfrenzy's Charge~68~2~10~1~Borean Tundra
12104~Return to Soar~71~2~10~1~Dragonblight
11629~Return to the Spirit Talker~69~2~10~1~Borean Tundra
12913~Speak Orcish, Man!~77~2~10~1~The Storm Peaks
12767~Speak with your Ambassador~71~2~10~1~Dragonblight
11642~Tank Ain't Gonna Fix Itself~68~2~10~1~Borean Tundra
11595~The Defense of Warsong Hold~68~2~10~1~Borean Tundra
11596~The Defense of Warsong Hold~68~2~10~1~Borean Tundra
11597~The Defense of Warsong Hold~68~2~10~1~Borean Tundra
11929~The Fall of Taunka'le Village~71~2~10~1~Borean Tundra
12101~The Good Doctor...~71~2~10~1~Dragonblight
11720~The Invasion of Gammoth~68~2~10~1~Borean Tundra
12909~The Nose Knows~77~2~10~1~The Storm Peaks
11979~The Taunka and the Tauren~71~2~10~1~Dragonblight
12486~To Bor'gorok Outpost, Quickly!~69~2~10~1~Borean Tundra
12487~To Conquest Hold, But Be Careful!~73~2~10~1~Grizzly Hills
12095~To Dragon's Fall~71~2~10~1~Dragonblight
12034~Victory Nears...~71~2~10~1~Dragonblight
11631~Vision of Air~69~2~10~1~Borean Tundra
11634~Wind Master To'bor~68~2~10~1~Borean Tundra
13426~Xarantaur, the Witness~77~2~10~1~The Storm Peaks
13310~Assault by Air~77~2~250~2~Icecrown
13301~Assault by Ground~77~2~250~2~Icecrown
13330~Blood of the Chosen~77~2~250~2~Icecrown
12284~Keep 'Em on Their Heels~73~2~250~2~Grizzly Hills
13331~Keeping the Alliance Blind~77~2~250~2~Icecrown
13283~King of the Mountain~77~2~250~2~Icecrown
12280~Making Repairs~73~2~250~2~Grizzly Hills
12288~Overwhelmed!~73~2~250~2~Grizzly Hills
12270~Shred the Alliance~73~2~250~2~Grizzly Hills
]] },
{ "Warsong Outriders", 2, 0,
[[

]], [[
8295~Quell the Silverwing Usurpers~10~~500~1~Warsong Gulch
8295~Quell the Silverwing Usurpers~10~~500~1~Warsong Gulch
8295~Quell the Silverwing Usurpers~10~~500~1~Warsong Gulch
8295~Quell the Silverwing Usurpers~10~~500~1~Warsong Gulch
8368~Battle of Warsong Gulch~10~2~250~1~Warsong Gulch
8426~Battle of Warsong Gulch~20~2~250~1~Warsong Gulch
8427~Battle of Warsong Gulch~30~2~250~1~Warsong Gulch
8428~Battle of Warsong Gulch~40~2~250~1~Warsong Gulch
8429~Battle of Warsong Gulch~50~2~250~1~Warsong Gulch
8430~Battle of Warsong Gulch~60~2~250~1~Warsong Gulch
8296~Mark of Honor~10~~75~1~Warsong Gulch
8268~Ribbons of Sacrifice~10~1~75~1~Warsong Gulch
8269~Ribbons of Sacrifice~10~1~25~1~Warsong Gulch
7868~Outrider Advanced Care Package~45~2~10~1~Ashenvale
7866~Outrider Basic Care Package~25~2~10~1~Ashenvale
7867~Outrider Standard Care Package~35~2~10~1~Ashenvale
7789~Quell the Silverwing Usurpers~20~2~500~5~Warsong Gulch
7789~Quell the Silverwing Usurpers~20~2~500~5~Warsong Gulch
7789~Quell the Silverwing Usurpers~20~2~500~5~Warsong Gulch
7789~Quell the Silverwing Usurpers~20~2~500~5~Warsong Gulch
7874~Quell the Silverwing Usurpers~30~2~500~5~Warsong Gulch
7874~Quell the Silverwing Usurpers~30~2~500~5~Warsong Gulch
7874~Quell the Silverwing Usurpers~30~2~500~5~Warsong Gulch
7874~Quell the Silverwing Usurpers~30~2~500~5~Warsong Gulch
7875~Quell the Silverwing Usurpers~40~2~500~5~Warsong Gulch
7875~Quell the Silverwing Usurpers~40~2~500~5~Warsong Gulch
7875~Quell the Silverwing Usurpers~40~2~500~5~Warsong Gulch
7875~Quell the Silverwing Usurpers~40~2~500~5~Warsong Gulch
7876~Quell the Silverwing Usurpers~50~2~500~5~Warsong Gulch
7876~Quell the Silverwing Usurpers~50~2~500~5~Warsong Gulch
7876~Quell the Silverwing Usurpers~50~2~500~5~Warsong Gulch
7876~Quell the Silverwing Usurpers~50~2~500~5~Warsong Gulch
8294~Quell the Silverwing Usurpers~60~2~500~5~Warsong Gulch
8294~Quell the Silverwing Usurpers~60~2~500~5~Warsong Gulch
8294~Quell the Silverwing Usurpers~60~2~500~5~Warsong Gulch
8294~Quell the Silverwing Usurpers~60~2~500~5~Warsong Gulch
7922~Mark of Honor~50~2~75~5~Warsong Gulch
7923~Mark of Honor~40~2~75~5~Warsong Gulch
7924~Mark of Honor~30~2~75~5~Warsong Gulch
7925~Mark of Honor~20~2~75~5~Warsong Gulch
8293~Mark of Honor~60~2~75~5~Warsong Gulch
]] },
{ "Wintersaber Trainers", 1, 0,
[[

]], [[
5981~Rampaging Giants~58~1~350~5~Winterspring
4970~Frostsaber Provisions~58~1~250~5~Winterspring
5201~Winterfall Intrusion~58~1~250~5~Winterspring
]] },
{ "Zandalar Tribe", 0, 0,
[[
Hakkar~Zul'Gurub~400~8~~63
Bloodlord Mandokir, Jin'do the Hexxer~Zul'Gurub~200~8~~63
High Priestess Arlokk~No fixed spawn~100~8~~63
High Priest Thekal, High Priest Venoxis, High Priestess Jeklik and 1 more~Zul'Gurub~100~8~~63
Gri'lek, Ohgan~No fixed spawn~25~8~~63
Sandfury Speaker, Vilebranch Speaker, Witherbark Speaker~Zul'Gurub~15~8~~61
Zulian Guardian~No fixed spawn~5~7~~63
Gurubashi Blood Drinker, Gurubashi Champion, Gurubashi Headhunter and 16 more~Zul'Gurub~5~7~~61
Atal'ai Mistress, Gurubashi Axe Thrower, Gurubashi Bat Rider and 5 more~Zul'Gurub~3~7~~62
]], [[
8201~A Collection of Heads~58~~500~1~Zul'Gurub
8183~The Heart of Hakkar~58~~500~1~Zul'Gurub
8240~A Bijou for Zanza~58~~350~1~Zul'Gurub
8074~Paragons of Power: The Augur's Belt~58~~350~1~Zul'Gurub
8056~Paragons of Power: The Augur's Bracers~58~~350~1~Zul'Gurub
8075~Paragons of Power: The Augur's Hauberk~58~~350~1~Zul'Gurub
8070~Paragons of Power: The Confessor's Bindings~58~~350~1~Zul'Gurub
8071~Paragons of Power: The Confessor's Mantle~58~~350~1~Zul'Gurub
8061~Paragons of Power: The Confessor's Wraps~58~~350~1~Zul'Gurub
8076~Paragons of Power: The Demoniac's Mantle~58~~350~1~Zul'Gurub
8077~Paragons of Power: The Demoniac's Robes~58~~350~1~Zul'Gurub
8059~Paragons of Power: The Demoniac's Wraps~58~~350~1~Zul'Gurub
8053~Paragons of Power: The Freethinker's Armguards~58~~350~1~Zul'Gurub
8054~Paragons of Power: The Freethinker's Belt~58~~350~1~Zul'Gurub
8055~Paragons of Power: The Freethinker's Breastplate~58~~350~1~Zul'Gurub
8064~Paragons of Power: The Haruspex's Belt~58~~350~1~Zul'Gurub
8057~Paragons of Power: The Haruspex's Bracers~58~~350~1~Zul'Gurub
8065~Paragons of Power: The Haruspex's Tunic~58~~350~1~Zul'Gurub
8068~Paragons of Power: The Illusionist's Mantle~58~~350~1~Zul'Gurub
8069~Paragons of Power: The Illusionist's Robes~58~~350~1~Zul'Gurub
8060~Paragons of Power: The Illusionist's Wraps~58~~350~1~Zul'Gurub
8063~Paragons of Power: The Madcap's Bracers~58~~350~1~Zul'Gurub
8072~Paragons of Power: The Madcap's Mantle~58~~350~1~Zul'Gurub
8073~Paragons of Power: The Madcap's Tunic~58~~350~1~Zul'Gurub
8066~Paragons of Power: The Predator's Belt~58~~350~1~Zul'Gurub
8062~Paragons of Power: The Predator's Bracers~58~~350~1~Zul'Gurub
8067~Paragons of Power: The Predator's Mantle~58~~350~1~Zul'Gurub
8058~Paragons of Power: The Vindicator's Armguards~58~~350~1~Zul'Gurub
8078~Paragons of Power: The Vindicator's Belt~58~~350~1~Zul'Gurub
8079~Paragons of Power: The Vindicator's Breastplate~58~~350~1~Zul'Gurub
8110~Enchanted South Seas Kelp~58~~250~1~Zul'Gurub
8111~Enchanted South Seas Kelp~58~~250~1~Zul'Gurub
8112~Enchanted South Seas Kelp~58~~250~1~Zul'Gurub
8106~Kezan's Taint~58~~250~1~Zul'Gurub
8107~Kezan's Taint~58~~250~1~Zul'Gurub
8108~Kezan's Taint~58~~250~1~Zul'Gurub
8109~Kezan's Unstoppable Taint~58~~250~1~Zul'Gurub
8148~Maelstrom's Wrath~58~~250~1~Zul'Gurub
8113~Pristine Enchanted South Seas Kelp~58~~250~1~Zul'Gurub
8041~Strength of Mount Mugamba~58~~250~1~Zul'Gurub
8042~Strength of Mount Mugamba~58~~250~1~Zul'Gurub
8043~Strength of Mount Mugamba~58~~250~1~Zul'Gurub
8052~The All-Seeing Eye of Zuldazar~58~~250~1~Zul'Gurub
8049~The Eye of Zuldazar~58~~250~1~Zul'Gurub
8050~The Eye of Zuldazar~58~~250~1~Zul'Gurub
8051~The Eye of Zuldazar~58~~250~1~Zul'Gurub
8045~The Heathen's Brand~58~~250~1~Zul'Gurub
8046~The Heathen's Brand~58~~250~1~Zul'Gurub
8047~The Heathen's Brand~58~~250~1~Zul'Gurub
8048~The Hero's Brand~58~~250~1~Zul'Gurub
8104~The Jewel of Kajaro~58~~250~1~Zul'Gurub
8145~The Maelstrom's Tendril~58~~250~1~Zul'Gurub
8146~The Maelstrom's Tendril~58~~250~1~Zul'Gurub
8147~The Maelstrom's Tendril~58~~250~1~Zul'Gurub
8101~The Pebble of Kajaro~58~~250~1~Zul'Gurub
8102~The Pebble of Kajaro~58~~250~1~Zul'Gurub
8103~The Pebble of Kajaro~58~~250~1~Zul'Gurub
8044~The Rage of Mugamba~58~~250~1~Zul'Gurub
8119~The Unmarred Vision of Voodress~58~~250~1~Zul'Gurub
8116~Vision of Voodress~58~~250~1~Zul'Gurub
8117~Vision of Voodress~58~~250~1~Zul'Gurub
8118~Vision of Voodress~58~~250~1~Zul'Gurub
8144~Zandalarian Shadow Mastery Talisman~58~~250~1~Zul'Gurub
8141~Zandalarian Shadow Talisman~58~~250~1~Zul'Gurub
8142~Zandalarian Shadow Talisman~58~~250~1~Zul'Gurub
8143~Zandalarian Shadow Talisman~58~~250~1~Zul'Gurub
9210~The Savage Guard - Arcanum of Focus~58~~500~5~Zul'Gurub
9208~The Savage Guard - Arcanum of Protection~58~~500~5~Zul'Gurub
9209~The Savage Guard - Arcanum of Rapidity~58~~500~5~Zul'Gurub
8192~Animist's Caress~58~~250~5~Zul'Gurub
8186~Death's Embrace~58~~250~5~Zul'Gurub
8187~Falcon's Call~58~~250~5~Zul'Gurub
8190~Hoodoo Hex~58~~250~5~Zul'Gurub
8184~Presence of Might~58~~250~5~Zul'Gurub
8189~Presence of Sight~58~~250~5~Zul'Gurub
8191~Prophetic Aura~58~~250~5~Zul'Gurub
8185~Syncretist's Sigil~58~~250~5~Zul'Gurub
8188~Vodouisant's Vigilant Embrace~58~~250~5~Zul'Gurub
8238~Gurubashi, Vilebranch, and Witherbark Coins~58~~25~5~Zul'Gurub
8239~Sandfury, Skullsplitter, and Bloodscalp Coins~58~~25~5~Zul'Gurub
8195~Zulian, Razzashi, and Hakkari Coins~58~~25~5~Zul'Gurub
]] },
}
