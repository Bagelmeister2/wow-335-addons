"""Writes BestInSlot/Items.lua, every piece of gear with its stats, average effects, sockets and raid,
and BestInSlot/Extras.lua, every gem and enchant.

    python tools/bis/make_addon_data.py path/to/data/sql/base/db_world path/to/dbc

The first folder is in your AzerothCore source. The second holds Spell.dbc, SpellItemEnchantment.dbc and
SkillLineAbility.dbc from your client. Needs openpyxl.
"""
import importlib.util
import math
import re
import struct
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from common import lua, sheet, spells, table, write


def builder(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / name / "make_addon_data.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


gear, reputation = builder("gear"), builder("reputation")

# Raid -> expansion and step. The steps of an expansion are its raids in the order they were released.
RAIDS = {"Molten Core": (1, 1), "Blackwing Lair": (1, 2), "Zul'Gurub": (1, 3), "Ruins of Ahn'Qiraj": (1, 4), "Temple of Ahn'Qiraj": (1, 4),
         "Karazhan": (2, 1), "Gruul's Lair": (2, 1), "Magtheridon's Lair": (2, 1), "Serpentshrine Cavern": (2, 2), "Tempest Keep (The Eye)": (2, 2),
         "Hyjal Summit": (2, 3), "Black Temple": (2, 3), "Zul'Aman": (2, 4), "Sunwell Plateau": (2, 5),
         "Naxxramas": (3, 1), "The Obsidian Sanctum": (3, 1), "The Eye of Eternity": (3, 1), "Ulduar": (3, 2), "Trial of the Crusader": (3, 3),
         "Onyxia's Lair": (3, 3), "Icecrown Citadel": (3, 4), "The Ruby Sanctum": (3, 5)}
VAULT = {"Archavon the Stone Watcher": 1, "Emalon the Storm Watcher": 2, "Koralon the Flame Watcher": 3, "Toravon the Ice Watcher": 4}
WORLD = {"Azuregos": (1, 1), "Prince Thunderaan": (1, 1), "Doom Lord Kazzak": (2, 1), "Doomwalker": (2, 1)}       # the others: (1, 2)
# Classic released in six phases. Raid step -> the phase it came with; the other expansions have one raid step for each.
CLASSIC_PHASE = {1: 1, 2: 3, 3: 4, 4: 5}
# Quest weapons that item level alone puts in the wrong place: name -> source, expansion, step, size.
WEAPONS = {"Shadowmourne": ("R", 3, 4, 3), "Val'anyr, Hammer of Ancient Kings": ("R", 3, 2, 3), "Quel'Delar": ("Q", 3, 0, 0), "Lightborn Spire": ("Q", 3, 0, 0),
           "Cudgel of Furious Justice": ("Q", 3, 0, 0), "Hammer of Purified Flame": ("Q", 3, 0, 0)}
MODES = (("10-player Heroic", 2), ("10-player", 1), ("25-player Heroic", 4), ("25-player", 3))

# Spell.dbc names a duration by number (SpellDuration.dbc). These are the ones gear uses, in seconds.
SECONDS = {1: 10, 3: 60, 4: 120, 5: 300, 6: 600, 7: 5000, 8: 15, 9: 30, 18: 20, 21: math.inf, 22: 45, 23: 90, 27: 3, 28: 5, 29: 12, 31: 8, 32: 6, 35: 4, 36: 1, 39: 2, 85: 18}
RATE = 1 / 1.5          # hits or spells each second, for effects that happen by chance
# Effects that a server script picks: spell -> stats, seconds, seconds between two, chance.
# = goes to strength or agility, ^ to the highest of all main stats, whichever the character has more of.
# The last two grow by one step every 2 seconds, up to 10, so they are worth 5.5 steps on average.
SCRIPTED = {57345: ({"^": 300}, 15, 45, 0.35), 71602: ({"W": 577.5}, 20, 45, 0.1), 71645: ({"W": 665.5}, 20, 45, 0.1),
            67702: ({"=": 450}, 15, 45, 0.35), 67771: ({"=": 510}, 15, 45, 0.35),
            71519: ({"=": 600}, 30, 105, 0.35), 71562: ({"=": 700}, 30, 105, 0.35)}
KILL, TAKEN, HARM, HELP = 0x2, 0x8 | 0x20 | 0x80 | 0x200 | 0x2000 | 0x8000 | 0x20000 | 0x80000 | 0x100000, 0x4 | 0x10 | 0x40 | 0x100 | 0x1000 | 0x10000 | 0x40000, 0x400 | 0x4000 | 0x40000


def given(spell):
    """The stats a buff gives while it lasts."""
    total = Counter()
    for e in range(3):
        if spell[71 + e] != 6:
            continue
        aura, value, misc = spell[95 + e], spell[80 + e] + 1, spell[110 + e]
        if aura == 99:
            total["K"] += value
        elif aura == 124 and not any(spell[95 + k] == 99 for k in range(3)):
            total["R"] += value
        elif aura == 13 and misc & 126 == 126 or aura == 135:
            total["W"] = max(total["W"], value)
        elif aura == 85 and misc == 0:
            total["M"] += value
        elif aura == 22 and misc & 1:
            total["J"] += value
        elif aura in (34, 230, 250):            # health, 10 for each stamina
            total["T"] += value / 10
        elif aura == 29:
            for code in "SATIP" if misc == -1 else "SATIP"[misc:misc + 1]:
                total[code] += value
        elif aura == 189 and misc in gear.RATINGS:
            total[gear.RATINGS[misc]] += value
        elif aura == 189 and misc & 1792 and misc & 1792 == misc:
            total["C"] += value
    return total


def effects(row, dbc, procs, text):
    """Average stats of everything on an item that is not always on, and who can trigger it: D attacks, H heals, T being hit."""
    total, who = Counter(), set()
    for i in range(1, 6):
        spell, trigger = dbc.get(row[f"spellid_{i}"]), row[f"spelltrigger_{i}"]
        if not spell or trigger not in (0, 1):
            continue
        if spell[0] in SCRIPTED:
            stats, seconds, pause, chance = SCRIPTED[spell[0]]
            for code, value in stats.items():
                total[code] += value * seconds / (pause + 1 / (RATE * chance))
            who |= {"D"} if "=" in stats else {"D", "H"}
            continue
        chained = [(dbc[spell[116 + e]], spell) for e in range(3) if spell[71 + e] == 6 and spell[95 + e] == 42 and spell[116 + e] in dbc]
        if trigger == 0:
            pause = max(row[f"spellcooldown_{i}"], row[f"spellcategorycooldown_{i}"]) / 1000
            seconds = SECONDS.get(spell[40], 0)
            if pause < 30 or not 0 < seconds < math.inf:
                continue
            for code, value in given(spell).items():
                total[code] += value * seconds / pause
            for buff, _ in chained:         # it grows with every hit while it lasts
                most = max(buff[49], 1)
                stacks = sum(min(most, int(t * 0.5 * RATE) + 1) for t in range(int(seconds * 2))) / (seconds * 2)
                for code, value in given(buff).items():
                    total[code] += value * stacks * seconds / pause
            continue
        for buff, source in chained:
            stats, seconds, rule = given(buff), SECONDS.get(buff[40], 0), procs.get(source[0]) or {}
            if not stats or not seconds or source[34] & KILL:
                continue
            chance = min((rule.get("Chance") or source[35]), 100) / 100
            says = text(source[170]) if source[170] > 0 else ""
            if re.search(r"critical strikes? ", says):
                chance *= 0.35
            often = RATE / 3 if row["InventoryType"] == 28 else RATE        # a relic needs one certain ability
            rate = rule["ProcsPerMinute"] / 60 if rule.get("ProcsPerMinute") else often * chance
            pause = (rule.get("Cooldown") or 0) / 1000
            if not rate:
                continue
            uptime = min(1, seconds / (pause + 1 / rate)) if pause else 1 - math.exp(-rate * seconds)
            stacks = max(buff[49], 1)
            if stacks > 1 and seconds * rate < 2:       # falls off before it can grow
                stacks = 1
            # Conditions that only the description tells.
            if re.search(r"resisted|undead|demons", says, re.I):
                continue
            if "does not critically strike" in says:        # lost with every critical hit, so it stays small
                stacks = min(stacks, 2)
            if re.search(r"below .{0,8}% health", says):
                uptime *= 0.25
            for code, value in stats.items():
                total[code] += value * uptime * stacks
            harm, heal = re.search(r"damag|harmful", says, re.I), re.search(r"\bheal(?!th)|helpful|cast a spell", says, re.I)
            if (harm is None) != (heal is None) and not re.search(r"struck|when hit", says, re.I):
                who.add("D" if harm else "DH" if "cast a spell" in says else "H")
                continue
            flags = rule.get("ProcFlags") or source[34]
            if flags & (HARM | HELP):
                who |= ({"D"} if flags & HARM else set()) | ({"H"} if flags & HELP else set())
            elif flags & TAKEN:
                who.add("T")
    text = "".join(f"{code}{value:.0f}" for code, value in sorted(total.items()) if abs(value) >= 1)
    return ("".join(sorted(set("".join(who)))) if who else "") + ":" + text if text else ""


def read_dbc(path, columns):
    data = Path(path).read_bytes()
    magic, count, found, size, _ = struct.unpack_from("<4s4I", data)
    if magic != b"WDBC" or found != columns:
        raise SystemExit(f"{path} is not the 3.3.5a file.")
    strings = data[20 + count * size:]
    return [struct.unpack_from(f"<{columns}i", data, 20 + i * size) for i in range(count)], lambda at: strings[at:strings.index(b"\0", at)].decode("utf-8", "replace")


def packed(total):
    return "".join(f"{code}{value:.0f}" for code, value in sorted(total.items()) if abs(value) >= 0.5)


def worth_of(enchant, dbc, procs, ppm, text):
    """Always-on stats and average effects of a line of SpellItemEnchantment.dbc."""
    total, moving, who = Counter(), Counter(), ""
    for kind, low, arg in zip(enchant[2:5], enchant[5:8], enchant[11:14]):
        spell = dbc.get(arg)
        if kind == 5 and arg in gear.STATS:
            total[gear.STATS[arg]] += low
        elif kind == 5 and arg == 1:
            total["T"] += low / 10
        elif kind == 2:             # damage of a weapon or scope, as damage per second of an average weapon
            total["G"] += round(low / 2.8, 1)
        elif kind == 4 and arg == 0:
            total["J"] += low
        elif kind == 3 and spell:
            if any(spell[95 + e] == 42 for e in range(3)):
                row = defaultdict(int, {"spellid_1": arg, "spelltrigger_1": 1})
                who, _, more = effects(row, dbc, procs, text).partition(":")
                for code, value in re.findall(r"([A-Z])(-?\d+)", more):
                    moving[code] += int(value)
            else:
                total += given(spell)
        elif kind == 1 and spell and SECONDS.get(spell[40]):        # a chance on every hit
            rule = ppm.get(enchant[0]) or {}
            rate = (rule.get("PPMChance") or 1) / 60 if not rule.get("customChance") else RATE * rule["customChance"] / 100
            for code, value in given(spell).items():
                moving[code] += value * (1 - math.exp(-rate * SECONDS[spell[40]]))
            who = "D"
        elif kind == 7 and spell and SECONDS.get(spell[40], 0) and SECONDS[spell[40]] < 60:       # engineering gadgets, once a minute
            for code, value in given(spell).items():
                moving[code] += value * SECONDS[spell[40]] / 60
    return packed(total), (who + ":" + packed(moving)) if packed(moving) else ""


FACTIONS = {932: "The Aldor", 934: "The Scryers", 989: "Keepers of Time", 946: "Honor Hold", 947: "Thrallmar", 935: "The Sha'tar", 942: "Cenarion Expedition",
            1011: "Lower City", 967: "The Violet Eye", 1077: "Shattered Sun Offensive", 1119: "The Sons of Hodir", 1098: "Knights of the Ebon Blade",
            1106: "Argent Crusade", 1091: "The Wyrmrest Accord", 1090: "Kirin Tor", 1037: "Alliance Vanguard", 1052: "Horde Expedition"}
RANKS = {4: "friendly", 5: "honored", 6: "revered", 7: "exalted"}
COLORS = {0: "R", 1: "B", 2: "Y", 3: "RB", 4: "YB", 5: "RY", 6: "M", 8: "RYB"}
# Enchanting formulas that came later or from a raid: spell -> phase, raid step needed.
LATER = {**{n: (5, 4) for n in range(25072, 25087)}, 22749: (1, 1), 22750: (1, 1), 27984: (1, 1), 27981: (1, 1), 27982: (1, 1), 42974: (4, 4), 64441: (2, 2), 64579: (2, 2)}
CRAFTS = {164: "Blacksmithing", 165: "Leatherworking", 197: "Tailoring", 202: "Engineering", 333: "Enchanting", 755: "Jewelcrafting", 773: "Inscription"}


def extras(db, folder, rows, listed, dbc, text, procs):
    enchants, name_of = read_dbc(Path(folder) / "SpellItemEnchantment.dbc", 38)
    ppm = {r["entry"]: r for r in table(db, "spell_enchant_proc_data")}
    found = lambda item: item in listed and listed[item]["Main Source"] != "Not found"
    gems = []
    for e in enchants:
        r = rows.get(e[33])
        if not r or r["class"] != 3 or not found(r["entry"]) or r["subclass"] not in COLORS:
            continue
        stats, moving = worth_of(e, dbc, procs, ppm, text)
        if "L" in stats or not stats and r["subclass"] != 6:
            continue
        gems.append("~".join(map(str, [r["entry"], r["name"].strip(), r["Quality"], COLORS[r["subclass"]], stats, 3 if r["ItemLevel"] > 70 else 2,
                                       "u" if r["maxcount"] == 1 or r["Flags"] & 0x80000 else "", f"{e[35]}:{e[36]}" if e[35] else ""])))

    by_id = {e[0]: e for e in enchants}
    skills = defaultdict(set)
    for line in read_dbc(Path(folder) / "SkillLineAbility.dbc", 14)[0]:
        skills[line[2]].add(line[1])
    learned = {r["SpellId"] for r in table(db, "trainer_spell")}
    for r in rows.values():
        if r["class"] == 9 and found(r["entry"]):
            learned |= {r[f"spellid_{k}"] for k in range(1, 6)}
    crafted = {}
    for spell in dbc.values():
        for e in range(3):
            if spell[71 + e] == 24 and spell[0] in learned:
                for skill in skills.get(spell[0], set()) & set(CRAFTS):
                    crafted[spell[107 + e]] = CRAFTS[skill]
    names, sold = {r["entry"]: r["name"] for r in table(db, "creature_template")}, {}
    for r in table(db, "npc_vendor"):
        if r["entry"] in names:
            sold.setdefault(abs(r["item"]), names[r["entry"]])
    users = defaultdict(list)
    for r in rows.values():
        if not r["name"].startswith("QA"):
            for k in range(1, 6):
                if r[f"spellid_{k}"] and r[f"spelltrigger_{k}"] == 0:
                    users[r[f"spellid_{k}"]].append(r)
    best = {}
    for spell in dbc.values():
        for k in range(3):
            e = by_id.get(spell[110 + k]) if spell[71 + k] == 53 else None
            if not e:
                continue
            own, need, base, item, side = "", e[37], spell[38], 0, 0
            phase, step = LATER.get(spell[0], (1, 0))
            if 333 in skills.get(spell[0], ()) and spell[0] in learned:
                where, name = "Enchanting", text(spell[136])
                era = 1 if spell[0] < 27800 else 2 if spell[0] < 43000 or spell[0] in (46578, 46594, 47051) else 3
            elif e[35] in CRAFTS and 333 not in skills.get(spell[0], ()) and skills.get(spell[0], set()) & set(CRAFTS):
                where, name, era = CRAFTS[e[35]] + ", only on your own gear", text(spell[136]), 3
            else:
                options = [r for r in users.get(spell[0], ()) if r["entry"] in sold or r["entry"] in crafted or found(r["entry"])]
                if not options:
                    continue
                r = min(options, key=lambda r: (r["entry"] not in sold, r["entry"]))
                name, item, need = r["name"].strip(), r["entry"], max(need, r["RequiredLevel"])
                era = 1 if r["ItemLevel"] <= 62 and r["entry"] < 24000 else 2 if r["entry"] < 36000 else 3
                side = gear.side(r)
                era, phase = release(r)
                step = 3 if era == 1 and phase == 4 else 0
                if r["RequiredReputationFaction"] in FACTIONS:
                    where = f'{FACTIONS[r["RequiredReputationFaction"]]}, {RANKS.get(r["RequiredReputationRank"], "")}'
                elif r["entry"] in crafted:
                    where = crafted[r["entry"]]
                elif found(r["entry"]):
                    where = str(listed[r["entry"]]["Where to Get It"]).split(";")[0].split(" | ")[0]
                else:
                    where = "Sold by " + sold[r["entry"]]
            stats, moving = worth_of(e, dbc, procs, ppm, text)
            if "L" in stats or not stats and not moving:
                continue
            slots = []
            if spell[68] == 4 and spell[69] & 64 and not spell[69] & 30:
                slots = ["SH"]
            elif spell[68] == 4:
                slots = [str(n) for inv, n in ((1, 1), (3, 3), (5, 5), (6, 6), (7, 7), (8, 8), (9, 9), (10, 10), (11, 11), (16, 15)) if spell[70] & 1 << inv]
            elif spell[68] == 2:
                if spell[69] & (1 << 2 | 1 << 3 | 1 << 18) and not spell[69] & (1 << 7 | 1 << 8):
                    slots = ["RG"]
                else:
                    slots = [code for code, bit in (("1H", 7), ("2H", 8), ("ST", 10)) if spell[69] & 1 << bit]
            if e[35]:
                own = f"{e[35]}:{e[36]}"
            if slots:
                line = [e[0], name.replace("~", "-"), ",".join(slots), stats, moving, need or "", base or "", era, side or "", own, item or -spell[0], f"{phase}{step}", where]
                key = (e[0], tuple(slots))
                if key not in best or need < (best[key][5] or 0):
                    best[key] = line
    lines = ["~".join(map(str, l)) for _, l in sorted(best.items())]
    write("BestInSlot/Extras.lua", "-- Written by tools/bis/make_addon_data.py. Do not edit by hand.\nlocal _, shared = ...\n"
          "-- item~name~quality~colors, M is meta~stats~expansion~only one~skill\nshared.gems = {\n" + ",\n".join(map(lua, gems)) + "\n}\n"
          "-- enchant~name~slots, SH shield RG ranged ST staff~stats~average effects~level~item level~expansion~side~skill~item, or minus its spell~phase and raid step~source\nshared.enchants = {\n"
          + ",\n".join(map(lua, lines)) + "\n}\n")
    print(len(gems), "gems,", len(lines), "enchants")
    return {e[0]: packed(Counter({c: float(v) for c, v in re.findall(r"([A-Z])(-?[\d.]+)", worth_of(e, dbc, procs, ppm, text)[0])})) for e in enchants}


PHASES = {int(a): (int(b), int(c)) for a, b, c in (l.split() for l in (ROOT / "tools/bis/phases.txt").read_text().splitlines() if l[0] != "#")}


def release(row):
    """Expansion and phase of an item."""
    entry, level = row["entry"], row["RequiredLevel"]
    if entry in PHASES:
        era, phase = PHASES[entry]
    else:
        era = 1 if entry < 24000 else 2 if entry < 35500 and level <= 70 else 3
        phase = 1
    if era == 1 and phase == 1:
        # The database calls many later items phase 1. Their numbers tell when they were made.
        for first, last, real in ((18250, 18550, 2), (19000, 19135, 3), (19500, 19999, 4), (20000, 20399, 4), (20400, 20578, 5), (20579, 20799, 4), (20800, 22199, 5),
                                  (22200, 22999, 5), (23000, 23999, 6)):
            if first <= entry <= last:
                phase = real
    return era, phase


def raid_needed(row, era, phase, letter, where):
    """The raid step whose loot is needed for something that does not drop there itself, and the raid size: 0 for any."""
    if re.search(r"Alterac|Arathi|Warsong|Battleground", where):
        return 0, 0
    epic, level, tier = row["Quality"] >= 4, row["ItemLevel"], row["itemset"] and row["AllowableClass"] > 0
    named = next((step for raid, (e, step) in RAIDS.items() if e == era and raid.split(" of ")[-1].split(" (")[0] in where), 0)
    if era == 1:
        step = {1: 1, 2: 1, 3: 2, 4: 3, 5: 4, 6: 4}[phase]
        if named or re.search(r"Yojamba|Zandalar", where):
            return max(named, 3 if "Yojamba" in where or "Zandalar" in where else 0), 0
        if letter in "CTQ" and epic and (phase >= 4 or level > 65) or letter in "TC" and phase == 4 and level >= 65:
            return step, 0
    elif era == 2:
        # Quests that need a raid without naming it.
        for words, step in (("Fall of Magtheridon", 1), ("The New Directive", 1), ("Verdant Sphere", 2)):
            if words in where:
                return step, 0
        if row["name"].startswith(("Band of Eternity", "Band of the Eternal ")):
            return 3, 0
        if named or tier and epic and letter == "T" or letter == "C" and epic and level >= 127:
            return named or min(phase, 5), 0
    elif named or tier and letter == "T" and level not in (232, 251) or letter == "C" and epic and level >= 226:
        # Tier 9 and 10 begin with a version for emblems alone. The others need a token.
        return named or phase, {200: 1, 213: 3, 219: 1, 226: 3, 245: 3, 258: 4, 264: 3, 277: 4}.get(level, 0) if tier else 0
    return 0, 0


def quest_rules(db, rows, known=None):
    """What the quests that give an item ask for: item -> (level, classes, side), 0 for no limit. Where Alliance and
    Horde get it from quests of different levels, the level is the later one.
    And item -> the choice it belongs to, for items that cannot be had together.
    And the items that no quest really gives: nobody starts it, or it takes the item back."""
    known = known or {q["Quest ID"]: q for q in sheet("WoW-335-Quest-List.xlsx", "Quests")}
    classes, before = {}, {}
    for q in table(db, "quest_template_addon"):
        classes[q["ID"]], before[q["ID"]] = q["AllowableClasses"] or 0, q["PrevQuestID"] or 0
    started = {r["quest"] for name in ("creature_queststarter", "gameobject_queststarter", "game_event_creature_quest", "game_event_gameobject_quest") for r in table(db, name)}
    started |= {r["startquest"] for r in rows.values()}
    asks, group, given, lent = defaultdict(list), {}, set(), set()

    def opens(quest):
        """The level at which a quest can be reached: the highest that it or a quest before it asks for."""
        level, seen = 0, set()
        while quest in known and quest not in seen and known[quest]["Min Level"] <= 80:
            seen.add(quest)
            level = max(level, known[quest]["Min Level"] or max(known[quest]["Quest Level"] - 5, 1))
            quest = max(before.get(quest, 0), 0)        # below zero: the other quest only has to be in the log
        return level

    def find(item):
        while group.setdefault(item, item) != item:
            item = group[item]
        return item

    for q in table(db, "quest_template"):
        choice = [q[f"RewardChoiceItemID{n}"] for n in range(1, 7) if q[f"RewardChoiceItemID{n}"] in rows]
        fixed = [q[c] for c in ["StartItem"] + [f"RewardItem{n}" for n in range(1, 5)] if q[c] in rows]
        info = known.get(q["ID"])
        if info and info["Min Level"] <= 80:       # 255 is a quest that is switched off
            races = q["AllowableRaces"]
            side = 1 if races & reputation.ALLIANCE and not races & reputation.HORDE else 2 if races & reputation.HORDE and not races & reputation.ALLIANCE else 0
            for item in {*choice, *fixed}:
                if q["ID"] in started:
                    asks[item].append((opens(q["ID"]), classes.get(q["ID"], 0), side))
                if item in choice or item in [q[f"RewardItem{n}"] for n in range(1, 5)]:
                    given.add(item)
                elif item in [q[f"RequiredItemId{n}"] for n in range(1, 7)]:
                    lent.add(item)
        # Of the rewards you choose between, only one can be had. A quest that can be repeated gives the others too,
        # but two for the same slot are of no use. An upgrade takes the old piece away, so both are one group as well.
        old = [q[c] for c in [f"RequiredItemId{n}" for n in range(1, 7)] + ["StartItem"] + [f"RewardItem{n}" for n in range(1, 5)]
               if q[c] in rows and rows[q[c]]["InventoryType"]]
        once = info and info["Repeats"] == "Once"
        for a in choice + old:
            for b in choice + old:
                if gear.SLOTS.get(rows[a]["InventoryType"]) == gear.SLOTS.get(rows[b]["InventoryType"]) or once and a in choice and b in choice \
                        and gear.SLOTS.get(rows[a]["InventoryType"]) and gear.SLOTS.get(rows[b]["InventoryType"]):
                    group[max(find(a), find(b))] = min(find(a), find(b))
    rules = {}
    for item, quests in asks.items():
        level = max(min(q[0] for q in own) for own in ([q for q in quests if q[2] in (0, side)] for side in (1, 2)) if own)
        masks, sides = [q[1] for q in quests], {q[2] for q in quests}
        mask = 0
        for m in masks:
            mask |= m
        rules[item] = level, mask if all(masks) else 0, sides.pop() if len(sides) == 1 else 0
    sizes = Counter(find(i) for i in list(group))
    return rules, {i: find(i) for i in list(group) if sizes[find(i)] > 1}, lent - given


def unusable(r, info, rules, lent):
    """Gear that nobody can have for good: it vanishes after a time, or its quests cannot be started or take it back."""
    return r["duration"] > 0 or info["Main Source"] in ("Quest reward", "Given for a quest") and (r["entry"] not in rules or r["entry"] in lent)


def craft_needed(r, info):
    """Skill line and rank that are needed to have it, or nothing. Crafted gear that binds when it is made is only for
    its crafter. Gear for one kind of smith, tailor or leatherworker asks for a spell. The addon cannot see which kind
    you are, so it asks for the craft and the skill that makes it."""
    if r["requiredspell"] or r["bonding"] == 1 and str(info["Main Source"]).startswith("Crafted"):
        made = re.search(r"Crafted with (\w+) \(skill (\d+)\)", str(info["Where to Get It"]))
        line = made and next((line for line, name in CRAFTS.items() if name == made[1]), None)
        if line:
            return f"{line}:{made[2]}"
    return f'{r["RequiredSkill"]}:{r["RequiredSkillRank"]}' if r["RequiredSkill"] else ""


def limits(r, info, letter, level, classes, team, rules, choices):
    """Level, classes, side and choice of a piece of gear, with those of the quests or the reputation it needs."""
    choice = ""
    if info["Main Source"] in ("Quest reward", "Given for a quest") and r["entry"] in rules:
        need, mask, side = rules[r["entry"]]
        level = max(int(level or 0), need)
        if mask:
            classes = int(classes or 1535) & mask or mask
            classes = classes if classes & 1535 != 1535 else ""
        team = team or side
    if letter in "QR" and r["entry"] in choices:
        choice = f"q{choices[r['entry']]}"
    team = team or reputation.SIDE.get(reputation.NAMES.get(r["RequiredReputationFaction"]), 0)
    return level or "", classes or "", team or "", choice


def gear_lists():
    """GearGuide's list by slot, its places, and what the boss loot list says about each item."""
    # GearGuide's list already knows which gear can be had, for whom and where. PvP gear is left out.
    text = (ROOT / "GearGuide/Gear.lua").read_text(encoding="utf-8")
    where = [w.replace('\\"', '"') for w in re.findall(r'^"(.*)",?$', text[text.index("shared.places"):], re.M)]
    base = defaultdict(list)
    slot = None
    for line in text[:text.index("shared.places")].splitlines():
        head = re.match(r'\["([\w -]+)"\] = \{', line)
        slot = head[1] if head else slot
        if re.match(r'"\d+~', line):
            base[slot].append(line.rstrip(",")[1:-1].replace('\\"', '"').split("~"))
    drops = defaultdict(set)
    for r in sheet("WoW-335-Boss-Loot.xlsx", "Boss loot"):
        place, boss = r["Dungeon or Raid"], r["Boss"]
        mode = next((m for name, m in MODES if str(r["Difficulty"]).startswith(name)), 0)
        if r["Difficulty"] == "World boss":
            drops[r["Item ID"]].add(("R", *WORLD.get(boss, (1, 2)), 0))
        elif place == "Vault of Archavon":
            drops[r["Item ID"]].add(("R", 3, VAULT.get(boss, 4), mode))
        elif place in RAIDS:
            drops[r["Item ID"]].add(("R", *RAIDS[place], mode))
        else:
            drops[r["Item ID"]].add(("D", 0, 0, 0))

    return base, where, drops


def collect(db, rows, listed, base, where, drops, bonuses, dbc, text_of, procs, known=None, fixed={}):
    """Every piece of gear as a line of Items.lua, with the place in words at its end, by slot.
    fixed: item -> source, expansion, raid step and raid size, for those that are known better than the rules here."""
    rules, choices, lent = quest_rules(db, rows, known)

    def shorten(place):
        first = re.split(r"; | and more", place)[0]
        first = re.sub(r"^Sold by (.*) for special currency$", r"Emblems or tokens, \1", first)
        return first if first.startswith("Emblems") else place

    letters = {"1": "D", "2": "R", "3": "V", "4": "T", "5": "C", "6": "Q", "7": "W", "8": "P"}
    out, count, averaged = defaultdict(list), Counter(), Counter()

    def entry(r, slot, kind, level, classes, team, values, source, place):
        era, phase = release(r)
        from_ = {(l, e or era, st, m) for l, e, st, m in drops.get(r["entry"], ())}
        letter = letters[source]
        if r["entry"] in fixed:
            from_ = {fixed[r["entry"]]}
        elif not from_ or letter not in "DRW":
            step, mode = raid_needed(r, era, phase, letter, place)
            if letter == "R" and step == 0:
                step = next((n for n, p in CLASSIC_PHASE.items() if p >= phase), 4) if era == 1 else min(phase, 5)
            from_.add((letter, era, step, mode))
        from_ = {w for name, w in WEAPONS.items() if r["name"].startswith(name)} or from_
        sockets = "".join({1: "M", 2: "R", 4: "Y", 8: "B"}.get(r[f"socketColor_{n}"], "") for n in range(1, 4))
        bonus = bonuses.get(r["socketBonus"], "") if sockets else ""
        values = re.sub(r"[QU]\d+", "", values)
        moving = effects(r, dbc, procs, text_of)
        averaged[slot] += bool(moving)
        limit = f'#{r["ItemLimitCategory"]}' if r["ItemLimitCategory"] else ""
        own = classes
        level, classes, team, choice = limits(r, listed[r["entry"]], letter, level, classes, team, rules, choices)
        limit = limit or choice
        tier = r["itemset"] or ""
        if classes and not own:         # only its quest is for one class, so it is no tier piece
            tier = ""
        only = "u" if r["maxcount"] == 1 or r["Flags"] & 0x80000 or letter == "Q" else ""
        skill = craft_needed(r, listed[r["entry"]])
        out[slot].append("~".join(map(str, [r["entry"], r["name"].strip().replace("~", "-"), r["Quality"], kind, r["ItemLevel"], level, classes, team, values,
                                           moving, ",".join(f"{l}{e}{st}{m}{phase}" for l, e, st, m in sorted(from_)), era, tier, limit, only,
                                           "h" if r["Flags"] & 8 else "", skill, sockets, "" if "L" in bonus else bonus])) + "~" + shorten(place))
        count.update({l + str(e) for l, e, _, _ in from_})

    for slot, items in base.items():
        for id_, _, _, kind, _, level, classes, team, values, source, place in items:
            if re.search(r"L\d", values) or unusable(rows[int(id_)], listed[int(id_)], rules, lent):
                continue
            entry(rows[int(id_)], slot, kind, level, classes, team, values, source, where[int(place) - 1])
    have = {int(l.split("~")[0]) for lines in out.values() for l in lines}
    # Gear whose only worth is its effect, and relics, are not in GearGuide's list.
    for r in rows.values():
        info, slot = listed.get(r["entry"]), gear.SLOTS.get(r["InventoryType"])
        if r["entry"] in have or not info or info["Main Source"] == "Not found" or r["class"] != 4 or slot not in ("Trinket", "Finger", "Neck", "Relic"):
            continue
        values = gear.stats(r, dbc)
        if "L" in values or unusable(r, info, rules, lent) or "Gladiator's" in r["name"] or not (slot == "Relic" or effects(r, dbc, procs, text_of)):
            continue
        kind_of = {"Crafted": "5", "Crafted or created": "5", "Quest reward": "6", "Given for a quest": "6", "Dungeon or raid drop": "1",
                   "Vendor": "4" if "special currency" in str(info["Where to Get It"]).split(";")[0] else "3"}.get(info["Main Source"], "7")
        place = str(info["Where to Get It"]).split(" | ")[0]
        if any(name in place for name in RAIDS) and kind_of in "17":
            kind_of = "2"
        entry(r, slot, gear.ARMOR.get(r["subclass"], "Other"), r["RequiredLevel"] or "",
              r["AllowableClass"] if r["AllowableClass"] > 0 and r["AllowableClass"] & 1535 != 1535 else "", gear.side(r) or "", values, kind_of, "; ".join(place.split("; ")[:2]))
    return out, count, averaged


def blocks(out, places):
    """The lines as Lua tables by slot. Their places are numbered in places."""
    text = ""
    for slot, lines in out.items():
        cut = [l.rpartition("~") for l in lines]
        text += f"[{lua(slot)}] = {{\n" + ",\n".join(lua(f"{line}~{places.setdefault(place, len(places) + 1)}") for line, _, place in cut) + "\n},\n"
    return text


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    db, (dbc, text_of) = sys.argv[1], spells(Path(sys.argv[2]) / "Spell.dbc")
    rows = {r["entry"]: r for r in table(db, "item_template")}
    procs = {r["SpellId"]: r for r in table(db, "spell_proc")}
    listed = {r["Item ID"]: r for r in sheet("WoW-335-Item-List.xlsx", "Items")}
    bonuses = extras(db, sys.argv[2], rows, listed, dbc, text_of, procs)
    base, where, drops = gear_lists()
    out, count, averaged = collect(db, rows, listed, base, where, drops, bonuses, dbc, text_of, procs)
    places = {}
    text = ("-- Written by tools/bis/make_addon_data.py. Do not edit by hand.\n"
            "-- id~name~quality~kind~item level~level needed~classes~side~stats~average effects~from~expansion~set~limit~only one~heroic~skill~sockets~socket bonus~place\n"
            "-- from: D dungeon R raid V gold T token C crafted Q quest W world, then expansion,\n-- the raid step that is needed, size (1 10, 2 10 heroic, 3 25, 4 25 heroic) and the phase it was released in\n"
            "local _, shared = ...\nshared.items = {\n")
    write("BestInSlot/Items.lua", text + blocks(out, places) + "}\nshared.places = {\n" + ",\n".join(map(lua, places)) + "\n}\n")
    print({s: len(l) for s, l in out.items()}, dict(count), "with average effects:", dict(averaged))


if __name__ == "__main__":
    main()
