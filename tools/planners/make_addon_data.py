"""Writes the data of BestInSlot's stats page, TalentPlanner, PetFinder, TrainerPlan, SetTracker and MorphBox.

    python tools/planners/make_addon_data.py path/to/data/sql/base/db_world path/to/dbc path/to/GatherMate_Data path/to/pfQuest

The first folder is in your AzerothCore source, the second is the "dbc" folder of the server's data. GatherMate_Data
and pfQuest are explained in tools/layers/make_addon_data.py. Run the gear and layers builders first. Needs openpyxl.
"""
import importlib.util
import re
import struct
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from common import lua, sheet, spells, table, write


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gear, layers = load("gear", "tools/gear/make_addon_data.py"), load("layers", "tools/layers/make_addon_data.py")
CLASSES = {1: "WARRIOR", 2: "PALADIN", 3: "HUNTER", 4: "ROGUE", 5: "PRIEST", 6: "DEATHKNIGHT", 7: "SHAMAN", 8: "MAGE", 9: "WARLOCK", 11: "DRUID"}
TYPES = {1: "Beast", 2: "Dragonkin", 3: "Demon", 4: "Elemental", 5: "Giant", 6: "Undead", 7: "Humanoid", 8: "Critter", 9: "Mechanical", 13: "Gas cloud"}
OUTDOORS = (0, 1, 530, 571)
HEAD = "-- Written by tools/planners/make_addon_data.py. Do not edit by hand.\nlocal _, shared = ...\n"


class DBC:
    def __init__(self, folder, name):
        data = (Path(folder) / f"{name}.dbc").read_bytes()
        magic, count, _, size, _ = struct.unpack_from("<4s4I", data)
        assert magic == b"WDBC", name
        self.rows = [struct.unpack_from(f"<{size // 4}i", data, 20 + i * size) for i in range(count)]
        self.floats = [struct.unpack_from(f"<{size // 4}f", data, 20 + i * size) for i in range(count)]
        self.strings = data[20 + count * size:]

    def text(self, at):
        return self.strings[at:self.strings.index(b"\0", at)].decode("utf-8", "replace")


def clean(text):
    return str(text).strip().replace("~", "-")


def lines(name, rows):
    return f"shared.{name} = {{\n" + ",\n".join(lua("~".join(map(str, r))) for r in rows) + "\n}\n"


def statsmith(folder):
    """What one agility, intellect and spirit do, for every class and level."""
    text = HEAD + "-- class = { base crit, base spell crit, haste factor, { crit from 1 agility at each level }, { spell crit from 1 intellect }, { mana from spirit } }\nshared.growth = {\n"
    crit, spell, mana = (DBC(folder, n).floats for n in ("gtChanceToMeleeCrit", "gtChanceToSpellCrit", "gtRegenMPPerSpt"))
    base, spell_base = (DBC(folder, n).floats for n in ("gtChanceToMeleeCritBase", "gtChanceToSpellCritBase"))
    factor = DBC(folder, "gtOCTClassCombatRatingScalar").floats
    for number, name in CLASSES.items():
        row = lambda t: "{ " + ", ".join(f"{t[(number - 1) * 100 + level][-1]:.7g}" for level in range(80)) + " }"
        text += f"{name} = {{ {base[number - 1][-1]:.6g}, {spell_base[number - 1][-1]:.6g}, {factor[(number - 1) * 32 + 17][-1]:.3g}, {row(crit)}, {row(spell)}, {row(mana)} }},\n"
    write("BestInSlot/Growth.lua", text + "}\n")
    ratings = [r[-1] for r in DBC(folder, "gtCombatRatings").floats]
    # The addon calculates these. This makes sure it is right.
    for index, at60 in ((5, 10), (7, 8), (8, 14), (17, 10), (23, 2.5), (1, 1.5), (2, 13.8), (3, 13.8), (4, 5)):
        for real in range(1, 81):
            level = max(real, 34) if index < 5 else real      # defense, dodge, parry and block start at level 34
            scale = max(level - 8, 2) / 52 if level <= 60 else 82 / (262 - 3 * level) if level <= 70 else 82 / 52 * (131 / 63) ** ((level - 70) / 10)
            assert abs(ratings[index * 100 + real - 1] / (at60 * scale) - 1) < 0.002, (index, real)
    return ratings


def talents(folder, dbc, text_of, rows, listed):
    tabs, all_ = DBC(folder, "TalentTab"), DBC(folder, "Talent").rows
    trees = defaultdict(list)
    for r in all_:
        trees[r[1]].append(r)
    out = defaultdict(list)
    for tab in tabs.rows:
        found = sorted(trees[tab[0]], key=lambda r: (r[2], r[3]))
        order = {r[0]: i + 1 for i, r in enumerate(found)}
        packed = []
        for r in found:
            ranks = [s for s in r[4:13] if s]
            packed.append(f"{r[2]}:{r[3]}:{'/'.join(map(str, ranks))}:{order.get(r[13], '')}:{r[16] + 1 if r[13] else ''}")
        name = tabs.text(tab[1])
        key = next((c for n, c in CLASSES.items() if tab[20] == 1 << (n - 1)), None) or "PET" + name.upper()
        out[key].append((tab[22], name, tabs.text(tab[23]), packed))
    text = HEAD + "-- class = trees: { name, background, talents \"row:column:spell of each rank:number of the talent it needs:rank of that\" }\nshared.trees = {\n"
    for key in sorted(out):
        text += f"{key} = {{\n" + "".join(f"{{ {lua(n)}, {lua(b)}, {lua(' '.join(p))} }},\n" for _, n, b, p in sorted(out[key])) + "},\n"
    glyph = {r[0]: r for r in DBC(folder, "GlyphProperties").rows}
    glyphs = []
    for r in rows.values():
        if r["class"] != 16 or r["entry"] not in listed and r["Quality"] > 1 or r["name"].startswith(("Test", "zz", "Deprecated")):
            continue
        spell = dbc.get(r["spellid_1"])
        property_ = next((glyph.get(spell[110 + e]) for e in range(3) if spell and spell[71 + e] == 74), None)
        name = CLASSES.get(next((n for n in CLASSES if r["AllowableClass"] == 1 << (n - 1)), 0))
        if property_ and name:
            glyphs.append((r["entry"], clean(r["name"]), name, "minor" if property_[2] else "major", property_[1], r["RequiredLevel"]))
    glyphs.sort(key=lambda g: (g[2], g[3], g[1]))
    text += "}\n-- item~name~class~major or minor~spell~level\n" + lines("glyphs", glyphs)
    write("TalentPlanner/Trees.lua", text)
    print({k: [len(p) for _, _, _, p in v] for k, v in out.items()}, len(glyphs), "glyphs")


def pets(db, folder, dbc, text_of, templates, spawns, zone, zones):
    family = DBC(folder, "CreatureFamily")
    foods = DBC(folder, "ItemPetFood")
    lines_of = defaultdict(list)
    for r in DBC(folder, "SkillLineAbility").rows:
        lines_of[r[1]].append(r[2])
    families, wanted = [], {}
    for r in family.rows:
        if r[8] < 0 or r[7] == 0:
            continue
        names = list(dict.fromkeys(text_of(dbc[s][136]) for s in sorted(lines_of[r[5]]) if s in dbc and "Passive" not in text_of(dbc[s][136])))
        food = [foods.text(f[1]) for f in foods.rows if r[7] & 1 << (f[0] - 1)]
        wanted[r[0]] = family.text(r[10])
        families.append((r[0], wanted[r[0]], ("Ferocity", "Tenacity", "Cunning")[r[8]], ", ".join(food), ", ".join(names), family.text(r[27]).split("\\")[-1]))
    where = {r["Map ID"]: r["Dungeon or Raid"] for r in sheet("AzerothCore-Voted-Lists.xlsx", "Dungeon access")}
    seasonal = {r["guid"] for r in table(db, "game_event_creature") if r["eventEntry"] > 0}
    places = defaultdict(lambda: defaultdict(list))
    for r in spawns:
        t = templates.get(r["id"])
        if not t or t["type"] != 1 or not t["type_flags"] & 1 or t["family"] not in wanted or r["guid"] in seasonal:
            continue
        if r["map"] in OUTDOORS:
            file = zone(r["map"], r["position_x"], r["position_y"], r["position_z"])
            if file:
                _, _, left, right, top, bottom = zones[file]
                places[r["id"]][file].append((round((left - r["position_y"]) / (left - right) * 1000), round((top - r["position_x"]) / (top - bottom) * 1000)))
        elif r["map"] in where:
            places[r["id"]]["@" + where[r["map"]]].append(None)
    beasts = []
    for id_, found in places.items():
        t = templates[id_]
        parts = []
        for file, spots in sorted(found.items(), key=lambda f: -len(f[1])):
            if file[0] == "@":
                parts.append(file)
                continue
            kept = []           # one mark for each group of spawns, the biggest groups first
            left_ = list(spots)
            while left_ and len(kept) < 10:
                best = max(left_, key=lambda p: sum(abs(p[0] - q[0]) < 45 and abs(p[1] - q[1]) < 60 for q in left_))
                group = [q for q in left_ if abs(best[0] - q[0]) < 45 and abs(best[1] - q[1]) < 60]
                kept.append(f"{round(sum(q[0] for q in group) / len(group))}:{round(sum(q[1] for q in group) / len(group))}")
                left_ = [q for q in left_ if q not in group]
            parts.append(f"{file}={len(spots)}={','.join(kept)}")
        flags = ("x" if t["type_flags"] & 65536 else "") + ("e" if t["rank"] == 1 else "r" if t["rank"] in (2, 4) else "")
        beasts.append((id_, clean(t["name"]), t["minlevel"], t["maxlevel"], t["family"], flags, ";".join(parts)))
    beasts.sort(key=lambda b: (b[2], b[1]))
    write("PetFinder/Beasts.lua", HEAD + "-- number~name~talents~food~abilities~icon\n" + lines("families", sorted(families, key=lambda f: f[1]))
          + "-- creature~name~lowest level~highest~family~x exotic e elite r rare~map file=how many=places in tenths of a percent;... @ is a dungeon\n" + lines("beasts", beasts))
    print(len(families), "families,", len(beasts), "beasts")


def trainers(db, dbc, text_of, templates, spawns, side_of, zones):
    kinds = {r["Id"]: r for r in table(db, "trainer")}
    by_trainer = defaultdict(list)
    for r in table(db, "trainer_spell"):
        by_trainer[r["TrainerId"]].append(r)
    exists = {r["id"] for r in spawns}
    sides = defaultdict(set)
    for r in table(db, "creature_default_trainer"):
        if r["CreatureId"] in templates and r["CreatureId"] in exists:
            sides[r["TrainerId"]].add(side_of.get(templates[r["CreatureId"]]["faction"], 0))
    found = defaultdict(dict)
    for id_, kind in kinds.items():
        if not sides[id_]:
            continue
        team = next(iter(sides[id_])) if len(sides[id_]) == 1 else 0
        for r in by_trainer[id_]:
            spell = dbc.get(r["SpellId"])
            if not spell:
                continue
            # A trainer's spell often only teaches another one. That is the one in your spellbook.
            learned = next((spell[116 + e] for e in range(3) if spell[71 + e] == 36 and spell[116 + e] in dbc), r["SpellId"])
            if kind["Type"] == 0 and kind["Requirement"] in CLASSES:
                key = CLASSES[kind["Requirement"]]
            elif r["ReqSkillLine"] in layers.PROFESSIONS:
                key = layers.PROFESSIONS[r["ReqSkillLine"]]
            elif kind["Type"] == 2:             # the first rank of a profession asks for nothing
                skills = Counter(s["ReqSkillLine"] for s in by_trainer[id_] if s["ReqSkillLine"] in layers.PROFESSIONS)
                key = layers.PROFESSIONS[skills.most_common(1)[0][0]] if skills else None
            elif kind["Type"] == 1:
                key = "Riding"
            else:
                key = None
            if not key:
                continue
            old = found[key].get(learned)
            if old:
                old[-1] = old[-1] if old[-1] == team else 0
                continue
            rank = re.search(r"\d+", text_of(dbc[learned][153]) or "")
            needs = [r[f"ReqAbility{n}"] for n in range(1, 4) if r[f"ReqAbility{n}"]]
            found[key][learned] = [learned, clean(text_of(dbc[learned][136])), rank[0] if rank else "", r["ReqLevel"], r["ReqSkillRank"] or "", r["MoneyCost"], "/".join(map(str, needs)), team]
    text = HEAD + "-- spell~name~rank~level~skill~cost in copper~spells it needs~1 Alliance 2 Horde\nshared.lessons = {\n"
    for key in sorted(found):
        rows = sorted(found[key].values(), key=lambda r: (r[3], r[4] or 0, r[1], int(r[2] or 0)))
        text += f"[{lua(key)}] = {{\n" + ",\n".join(lua("~".join(str(v or "") for v in r)) for r in rows) + "\n},\n"
    # Where they stand comes from MapLayers.
    source = (ROOT / "MapLayers/Layers.lua").read_text(encoding="utf-8")
    text += "}\n-- what~name~map file~tenths of a percent across~down~1 Alliance 2 Horde\nshared.trainers = {\n"
    spots = []
    for layer in ("class", "profession"):
        part = source[source.index(f"\n{layer} = {{"):]
        part = part[:part.index("\n},\n")]
        for file, block in re.findall(r'\["(\w+)"\] = \[\[\n(.*?)\n\]\]', part, re.S):
            for line in block.split("\n"):
                x, y, team, name, what = line.split("~")
                if what != "Weapon Master":
                    spots.append((what, name, file, x, y, team))
    text_edges = "}\n-- map file = { map, left, right, top, bottom }\nshared.edges = {\n" + "".join(f"{f} = {{ {', '.join(f'{v:g}' for v in z[1:])} }},\n" for f, z in sorted(zones.items())) + "}\n"
    write("TrainerPlan/Lessons.lua", text + ",\n".join(lua("~".join(s)) for s in sorted(spots)) + "\n" + text_edges)
    print({k: len(v) for k, v in found.items()}, len(spots), "trainers")


def sets(folder, rows, listed, bosses):
    names, members = DBC(folder, "ItemSet"), defaultdict(list)
    for r in rows.values():
        if r["itemset"] and r["entry"] in listed and listed[r["entry"]]["Main Source"] != "Not found" and gear.SLOTS.get(r["InventoryType"]):
            members[r["itemset"]].append(r)
    order = ["Head", "Neck", "Shoulder", "Back", "Chest", "Wrist", "Hands", "Waist", "Legs", "Feet", "Finger", "Trinket"]
    out, pieces, places = [], [], {}
    for s in names.rows:
        found = members.get(s[0])
        slots = {gear.SLOTS[r["InventoryType"]] for r in found or ()}
        if len(slots) < 2 and len(found or ()) < 2:
            continue
        steps = sorted({s[43 + n] for n in range(8) if s[35 + n] and s[43 + n]})
        bonus = sorted((s[43 + n], s[35 + n]) for n in range(8) if s[35 + n] and s[43 + n])
        masks = {r["AllowableClass"] for r in found if r["AllowableClass"] > 0 and r["AllowableClass"] & 1535 != 1535}
        mask = next(iter(masks)) if len(masks) == 1 else ""
        skill = layers.PROFESSIONS.get(s[51], "")
        teams = {gear.side(r) for r in found}
        out.append((s[0], clean(names.text(s[1])), len(slots), mask, max(r["RequiredLevel"] for r in found), max(r["ItemLevel"] for r in found), max(r["Quality"] for r in found),
                    ",".join(f"{n}:{b}" for n, b in bonus), skill, next(iter(teams)) if len(teams) == 1 and 0 not in teams else ""))
        for r in sorted(found, key=lambda r: (order.index(gear.SLOTS[r["InventoryType"]]) if gear.SLOTS[r["InventoryType"]] in order else 99, r["ItemLevel"], r["entry"])):
            where = bosses.get(r["entry"]) or re.sub(r" for special currency$", ", for tokens or emblems", str(listed[r["entry"]]["Where to Get It"]).split(" | ")[0].split("; ")[0])
            pieces.append((s[0], r["entry"], clean(r["name"]), gear.SLOTS[r["InventoryType"]], r["ItemLevel"], r["Quality"], gear.side(r) or "", "h" if r["Flags"] & 8 else "", places.setdefault(where, len(places) + 1)))
    write("SetTracker/Sets.lua", HEAD + "-- set~name~slots~classes~level~item level~quality~pieces:spell of each bonus~profession for the bonuses~side\n" + lines("sets", out)
          + "-- set~item~name~slot~item level~quality~side~heroic~place\n" + lines("pieces", pieces) + "shared.places = {\n" + ",\n".join(map(lua, places)) + "\n}\n")
    print(len(out), "sets,", len(pieces), "pieces")


def models(db, dbc, templates):
    mounts = {spell[110 + e] for spell in dbc.values() for e in range(3) if spell[71 + e] == 6 and spell[95 + e] == 78}
    best = {}
    for r in sorted(table(db, "creature_template_model"), key=lambda r: (r["CreatureID"], r["Idx"])):
        t = templates.get(r["CreatureID"])
        if not t or not r["CreatureDisplayID"]:
            continue
        name = clean(t["name"])
        bad = bool(re.search(r"(?i)\[|\btest\b|trigger|invisible|\bdnd\b|bunny|unused|\bpvp\b.*flag|^world ", name))
        entry = (bad, r["CreatureID"] not in mounts, len(name) > 40, r["CreatureID"], name, t["type"], r["CreatureID"] in mounts)
        if r["CreatureDisplayID"] not in best or entry < best[r["CreatureDisplayID"]]:
            best[r["CreatureDisplayID"]] = entry
    groups = defaultdict(list)
    for display, (bad, _, _, creature, name, kind, mount) in best.items():
        if not bad:
            groups["Mount" if mount else TYPES.get(kind, "Other")].append((name.lower(), f"{display}~{creature}~{name}"))
    text = HEAD + "-- One long text for each kind, one look per line: display~creature~name\nshared.looks = {\n"
    for kind in sorted(groups):
        text += f"[{lua(kind)}] = [[\n" + "\n".join(l for _, l in sorted(groups[kind])) + "\n]],\n"
    write("MorphBox/Looks.lua", text + "}\n")
    print({k: len(v) for k, v in groups.items()})


def main():
    if len(sys.argv) != 5:
        sys.exit(__doc__)
    db, folder = sys.argv[1], sys.argv[2]
    dbc, text_of = spells(Path(folder) / "Spell.dbc")
    zones = layers.edges()
    zone = layers.zone_finder(zones, layers.labels(sys.argv[3], zones))
    templates = {r["entry"]: r for r in table(db, "creature_template")}
    rows = {r["entry"]: r for r in table(db, "item_template")}
    listed = {r["Item ID"]: r for r in sheet("WoW-335-Item-List.xlsx", "Items")}
    spawns = list(table(db, "creature"))
    bosses = {}
    for r in sheet("WoW-335-Boss-Loot.xlsx", "Boss loot"):
        hard = r["Difficulty"] not in ("Normal", "World boss")
        bosses.setdefault(r["Item ID"], f'{r["Boss"]} ({r["Dungeon or Raid"]}' + (f', {r["Difficulty"]})' if hard else ")"))
    statsmith(folder)
    talents(folder, dbc, text_of, rows, listed)
    pets(db, folder, dbc, text_of, templates, spawns, zone, zones)
    trainers(db, dbc, text_of, templates, spawns, layers.sides(db, sys.argv[4], templates), zones)
    sets(folder, rows, listed, bosses)
    models(db, dbc, templates)


if __name__ == "__main__":
    main()
