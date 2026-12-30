#!/bin/bash
# Copies the shared window style into every addon that uses it.
cd "$(dirname "$0")/../.." || exit 1
new="GearGuide ItemGiver PlayerCard EventHost AltTracker KickWatch PullCheck RepPlanner DungeonGuide FightMeter MapLayers PartyPins BestInSlot StatSmith TalentPlanner PetFinder TrainerPlan SetTracker MorphBox MatFinder StepOut"
for a in CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel ReadyWatch LodeMap BloomMap $new; do cp tools/ui/Style.lua "$a/Style.lua"; done
for a in $new; do cp tools/ui/Window.lua "$a/Window.lua"; done
for a in LodeMap BloomMap; do cp tools/ui/NodeMap.lua "$a/NodeMap.lua"; done
for a in PetFinder TrainerPlan MorphBox DungeonGuide; do cp tools/ui/Extra.lua "$a/Extra.lua"; done
