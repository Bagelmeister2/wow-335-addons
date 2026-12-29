#!/bin/bash
# Copies the shared window style into every finder addon.
cd "$(dirname "$0")/../.." || exit 1
for a in CraftFinder LootLedger ShopFinder RareFinder QuestFinder PortFinder EventBoard; do cp tools/ui/Style.lua "$a/Style.lua"; done
