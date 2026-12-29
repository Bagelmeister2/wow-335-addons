#!/bin/bash
# Copies the shared window style into every addon that uses it.
cd "$(dirname "$0")/../.." || exit 1
for a in CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard StaffPanel ReadyWatch; do cp tools/ui/Style.lua "$a/Style.lua"; done
