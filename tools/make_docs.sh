#!/bin/bash
# Rebuilds the simulated screenshots and feature PDFs. Needs lua5.1, python3, node + Playwright.
cd "$(dirname "$0")/.." || exit 1
root=$PWD; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
scenes="tempobars mapreadout readywatch lodemap dungeonpin_exact dungeonpin_estimated dungeonpin_atlas dungeonpin_server itemcode idlens_npc idlens_quest spellcode_spell spellcode_buff objectcode_exact objectcode_shared staffpanel_buttons staffpanel_commands craftfinder_recipe craftfinder_tooltip lootledger_boss lootledger_search lootledger_tooltip shopfinder_vendor shopfinder_item shopfinder_tooltip rarefinder_list rarefinder_map questfinder_list questfinder_map portfinder_list eventboard_now eventboard_soon"
mkdir -p docs/screenshots docs/pdf; cp tools/*.svg tools/*.js "$work"
for s in $scenes; do lua5.1 tools/render.lua "$root" $s >"$work/$s.html" || exit 1; done
node "$work/shoot.js" "$root/docs/screenshots" $scenes || exit 1
python3 tools/make_pdfs.py "$root" "$work" && node "$work/pdf.js" "$work" "$root/docs/pdf"
