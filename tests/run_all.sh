#!/bin/bash
# Runs every check and writes docs/test-log.txt. Exit status is 0 only if all pass.
cd "$(dirname "$0")/.." || exit 1
root=$PWD; tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
log=docs/test-log.txt; fail=0
names=("TempoBars, MapReadout, ReadyWatch (mage)" "TempoBars, ReadyWatch (death knight runes)" \
       "LodeMap and BloomMap" "DungeonPin" "ItemCode" "IDLens" "SpellCode" "ObjectCode" "DungeonPin with Atlas-format sample data" "DungeonPin without Atlas" "DungeonPin with server positions" "StaffPanel" "CraftFinder" "ReadyWatch on action bars" "ReadyWatch on action bars (death knight runes)" "LootLedger" "ShopFinder" "RareFinder" "RareFinder map pins (made-up map file)" "RareFinder with the included maps, and the meow" "QuestFinder" "PortFinder" "EventBoard" "TempoBars 2: look and options page" "WoW look and options pages of the addon windows" "TempoBars channel ticks" "ReadyWatch look and options page" "GearGuide" "ItemGiver" "PlayerCard" "EventHost" "AltTracker" "KickWatch" "PullCheck" "RepPlanner" "DungeonGuide" "FightMeter" "FightMeter, more measurements" "FightMeter, menus and the measurements of Recount" "FightMeter, DPS against a second calculator" "Drop-down lists, and TempoBars' sounds" "TempoBars, moving the bars" "MapLayers with the other map addons" "QuestFinder, shaded quest areas" "PartyPins between four clients" "BestInSlot" "BestInSlot, sets for warrior, priest and druid" "BestInSlot, sets for paladin, rogue and mage" "BestInSlot, sets for the other classes" "BestInSlot, your own talents" "BestInSlot, limits" "BestInSlot, every healing set" "BestInSlot, gear rules for warrior, paladin, hunter and rogue" "BestInSlot, gear rules for the other classes" "BestInSlot, original items of level 60 and 70" "BestInSlot, original items: sets for warrior and paladin" "BestInSlot, original items: sets for death knight, hunter and rogue" "BestInSlot, original items: sets for priest, shaman and druid" "BestInSlot, original items: sets for mage and warlock" "MatFinder" "Macro guide" "StatSmith" "TalentPlanner" "PetFinder" "TrainerPlan" "SetTracker" "MorphBox" "StepOut" "Functions that the 3.3.5a client has")
cmds=("lua5.1 tests/run.lua" "CLASS=DEATHKNIGHT lua5.1 tests/run.lua" "lua5.1 tests/nodemap.lua" \
      "lua5.1 tests/dungeonpin.lua" "lua5.1 tests/itemcode.lua" "lua5.1 tests/idlens.lua" "lua5.1 tests/spellcode.lua" "lua5.1 tests/objectcode.lua" "lua5.1 tests/dungeonpin_atlas.lua" "ATLAS=0 lua5.1 tests/dungeonpin_atlas.lua" "lua5.1 tests/dungeonpin_server.lua" "lua5.1 tests/staffpanel.lua" "lua5.1 tests/craftfinder.lua" "lua5.1 tests/readywatch_bars.lua" "CLASS=DEATHKNIGHT lua5.1 tests/readywatch_bars.lua" "lua5.1 tests/lootledger.lua" "lua5.1 tests/shopfinder.lua" "lua5.1 tests/rarefinder.lua" "python3 tests/test_rare_maps.py" "lua5.1 tests/rarefinder_map.lua" "lua5.1 tests/questfinder.lua" "lua5.1 tests/portfinder.lua" "lua5.1 tests/eventboard.lua" "lua5.1 tests/tempobars.lua" "lua5.1 tests/style.lua" "lua5.1 tests/ticks.lua" "lua5.1 tests/readywatch_options.lua" "lua5.1 tests/gearguide.lua" "lua5.1 tests/itemgiver.lua" "lua5.1 tests/playercard.lua" "lua5.1 tests/eventhost.lua" "lua5.1 tests/alttracker.lua" "lua5.1 tests/kickwatch.lua" "lua5.1 tests/pullcheck.lua" "lua5.1 tests/repplanner.lua" "lua5.1 tests/dungeonguide.lua" "lua5.1 tests/fightmeter.lua" "lua5.1 tests/fightmeter_more.lua" "lua5.1 tests/fightmeter_menus.lua" "lua5.1 tests/fightmeter_dps.lua" "lua5.1 tests/dropdowns.lua" "lua5.1 tests/tempobars_moving.lua" "lua5.1 tests/maplayers.lua" "lua5.1 tests/questfinder_areas.lua" "lua5.1 tests/partypins.lua" "lua5.1 tests/bestinslot.lua" "BIS='WARRIOR PRIEST DRUID' lua5.1 tests/bis_solver.lua" "BIS='PALADIN ROGUE MAGE' lua5.1 tests/bis_solver.lua" "BIS='HUNTER SHAMAN WARLOCK DEATHKNIGHT' lua5.1 tests/bis_solver.lua" "lua5.1 tests/bis_talents.lua" "lua5.1 tests/bis_limits.lua" "lua5.1 tests/bis_healers.lua" "CLASSES='WARRIOR PALADIN HUNTER ROGUE' lua5.1 tests/bis_sets.lua" "CLASSES='PRIEST DEATHKNIGHT SHAMAN MAGE WARLOCK DRUID' lua5.1 tests/bis_sets.lua" "lua5.1 tests/bis_original.lua" "CLASSES='WARRIOR PALADIN' lua5.1 tests/bis_original_sets.lua" "CLASSES='DEATHKNIGHT HUNTER ROGUE' lua5.1 tests/bis_original_sets.lua" "CLASSES='PRIEST SHAMAN DRUID' lua5.1 tests/bis_original_sets.lua" "CLASSES='MAGE WARLOCK' lua5.1 tests/bis_original_sets.lua" "lua5.1 tests/matfinder.lua" "lua5.1 tests/macros_guide.lua" "lua5.1 tests/statsmith.lua" "lua5.1 tests/talentplanner.lua" "lua5.1 tests/petfinder.lua" "lua5.1 tests/trainerplan.lua" "lua5.1 tests/settracker.lua" "lua5.1 tests/morphbox.lua" "lua5.1 tests/stepout.lua" "python3 tests/client_api.py")
[ ${#names[@]} = ${#cmds[@]} ] || { echo "${#names[@]} names for ${#cmds[@]} commands"; exit 1; }
for i in "${!cmds[@]}"; do
  ( s=$(date +%s%N); eval "${cmds[$i]} \"$root\"" >"$tmp/$i.out" 2>&1; echo $? >"$tmp/$i.rc"
    echo $(( ($(date +%s%N) - s) / 1000000 )) >"$tmp/$i.ms" ) &
done; wait
{
  echo "TEST LOG - WoW 3.3.5a addons"
  echo "Date (UTC):   $(date -u '+%Y-%m-%d %H:%M:%S')"
  echo "Interpreter:  $(lua5.1 -v 2>&1)"
  echo "Environment:  simulated client (tests/mock.lua). NOT run in the WoW client."
  echo; echo "== Syntax (luac5.1 -p) and file checksums"
  for a in TempoBars MapReadout ReadyWatch LodeMap DungeonPin ItemCode IDLens SpellCode ObjectCode BloomMap StaffPanel CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard GearGuide ItemGiver PlayerCard EventHost AltTracker KickWatch PullCheck RepPlanner DungeonGuide FightMeter MapLayers PartyPins BestInSlot StatSmith TalentPlanner PetFinder TrainerPlan SetTracker MorphBox MatFinder StepOut; do
    if luac5.1 -p $a/*.lua 2>&1; then r=PASS; else r=FAIL; echo 1 >"$tmp/bad"; fi
    printf '%-5s %-28s sha256 %.16s\n' $r "$a/$a.lua" "$(sha256sum <$a/$a.lua)"
  done
  total=0
  for i in "${!cmds[@]}"; do
    n=$(grep -c '^ok ' "$tmp/$i.out"); total=$((total + n))
    if [ "$(cat "$tmp/$i.rc")" = 0 ]; then r=PASS; else r=FAIL; echo 1 >"$tmp/bad"; fi
    echo; echo "== $r: ${names[$i]} - $n checks, $(cat "$tmp/$i.ms") ms"
    echo "   \$ ${cmds[$i]}"; sed 's/^/   /' "$tmp/$i.out"
  done
  echo; if [ -f "$tmp/bad" ]; then echo "RESULT: FAIL ($total checks passed)"; else echo "RESULT: PASS ($total checks passed, 0 failed, 39 of 39 files parse)"; fi
} >$log
cat $log; [ ! -f "$tmp/bad" ]
