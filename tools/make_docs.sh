#!/bin/bash
# Rebuilds the simulated screenshots and feature PDFs. Needs lua5.1, python3, node + Playwright.
cd "$(dirname "$0")/.." || exit 1
root=$PWD; work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
scenes="tempobars tempobars_options tempobars_ticks readywatch_options readywatch_icons tempotheme_gold tempotheme_frost tempotheme_fel tempotheme_dragon tempotheme_moon mapreadout readywatch lodemap bloommap maplayers questfinder_areas partypins_list partypins_map bestinslot bestinslot_menu bestinslot_totals bestinslot_gems bestinslot_priorities bestinslot_upgrades bestinslot_stats talentplanner petfinder trainerplan professionledger professionledger_raw settracker morphbox dungeonpin_exact dungeonpin_estimated dungeonpin_atlas dungeonpin_server itemcode idlens_npc idlens_quest spellcode_spell spellcode_buff objectcode_exact objectcode_shared staffpanel_buttons staffpanel_commands matfinder matfinder_tooltip craftfinder_recipe craftfinder_tooltip lootledger_boss lootledger_search lootledger_tooltip shopfinder_vendor shopfinder_item shopfinder_tooltip rarefinder_list rarefinder_map questfinder_list questfinder_map portfinder_list eventboard_now eventboard_soon itemgiver playercard eventhost alttracker kickwatch stepout pullcheck repplanner dungeonguide dungeonguide_boss fightmeter fightmeter_menu fightmeter_fights fightmeter_group fightmeter_player fightmeter_both fightmeter_deaths fightmeter_uptime fightmeter_instance"
mkdir -p docs/screenshots docs/pdf; cp tools/*.svg tools/*.js "$work"
python3 tools/tempobars/make_art.py --png "$work/art" || exit 1; export ART="$work/art"
for s in $scenes; do lua5.1 tools/render.lua "$root" $s >"$work/$s.html" || exit 1; done
node "$work/shoot.js" "$root/docs/screenshots" $scenes || exit 1
python3 - "$root/docs/screenshots" <<'PY' || exit 1
import sys
from pathlib import Path
from PIL import Image
# One picture of all the TempoBars themes
folder = Path(sys.argv[1]); parts = [folder / f"tempotheme_{n}.png" for n in ("gold", "frost", "fel", "dragon", "moon")]
images = [Image.open(p).convert("RGB") for p in parts]; w, h = images[0].size
sheet = Image.new("RGB", (w, h * len(images)))
for i, image in enumerate(images): sheet.paste(image, (0, h * i))
sheet.save(folder / "tempobars_themes.png")
for p in parts: p.unlink()
PY
python3 tools/make_pdfs.py "$root" "$work" && node "$work/pdf.js" "$work" "$root/docs/pdf"
