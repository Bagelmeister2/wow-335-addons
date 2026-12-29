#!/bin/bash
# Copies the shared window style into every addon that uses it.
cd "$(dirname "$0")/../.." || exit 1
new="GearGuide ItemGiver PlayerCard EventHost AltTracker KickWatch PullCheck RepPlanner DungeonGuide FightMeter"
for a in CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel ReadyWatch $new; do cp tools/ui/Style.lua "$a/Style.lua"; done
for a in $new; do cp tools/ui/Window.lua "$a/Window.lua"; done
