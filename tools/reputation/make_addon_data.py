"""Writes RepPlanner/Reputation.lua: what gives reputation with each faction.

    python tools/reputation/make_addon_data.py path/to/data/sql/base/db_world

Needs openpyxl. Uses the quest list and the Reputation sheet in docs/.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import lua, sheet, table, write

# Reputation for each reward number a quest can have. The table is in the client, not in AzerothCore's files.
AMOUNT = [0, 10, 25, 75, 150, 250, 350, 500, 1000, 5]
ALLIANCE, HORDE = 1101, 690
NAMES = {21: "Booty Bay", 47: "Ironforge", 54: "Gnomeregan Exiles", 59: "Thorium Brotherhood", 68: "Undercity", 69: "Darnassus", 70: "Syndicate",
         72: "Stormwind", 76: "Orgrimmar", 81: "Thunder Bluff", 87: "Bloodsail Buccaneers", 92: "Gelkis Clan Centaur", 93: "Magram Clan Centaur",
         270: "Zandalar Tribe", 349: "Ravenholdt", 369: "Gadgetzan", 470: "Ratchet", 509: "The League of Arathor", 510: "The Defilers",
         529: "Argent Dawn", 530: "Darkspear Trolls", 576: "Timbermaw Hold", 577: "Everlook", 589: "Wintersaber Trainers", 609: "Cenarion Circle",
         729: "Frostwolf Clan", 730: "Stormpike Guard", 749: "Hydraxian Waterlords", 809: "Shen'dralar", 889: "Warsong Outriders", 890: "Silverwing Sentinels",
         909: "Darkmoon Faire", 910: "Brood of Nozdormu", 911: "Silvermoon City", 922: "Tranquillien", 930: "Exodar", 932: "The Aldor", 933: "The Consortium",
         934: "The Scryers", 935: "The Sha'tar", 941: "The Mag'har", 942: "Cenarion Expedition", 946: "Honor Hold", 947: "Thrallmar", 967: "The Violet Eye",
         970: "Sporeggar", 978: "Kurenai", 989: "Keepers of Time", 990: "The Scale of the Sands", 1011: "Lower City", 1012: "Ashtongue Deathsworn",
         1015: "Netherwing", 1031: "Sha'tari Skyguard", 1037: "Alliance Vanguard", 1038: "Ogri'la", 1050: "Valiance Expedition", 1052: "Horde Expedition",
         1064: "The Taunka", 1067: "The Hand of Vengeance", 1068: "Explorers' League", 1073: "The Kalu'ak", 1077: "Shattered Sun Offensive",
         1085: "Warsong Offensive", 1090: "Kirin Tor", 1091: "The Wyrmrest Accord", 1094: "The Silver Covenant", 1098: "Knights of the Ebon Blade",
         1104: "Frenzyheart Tribe", 1105: "The Oracles", 1106: "Argent Crusade", 1119: "The Sons of Hodir", 1124: "The Sunreavers", 1126: "The Frostborn",
         1156: "The Ashen Verdict"}
SIDES = {1: "Ironforge|Gnomeregan Exiles|Darnassus|Stormwind|Exodar|The League of Arathor|Stormpike Guard|Silverwing Sentinels|Honor Hold|Kurenai|"
            "Alliance Vanguard|Valiance Expedition|Explorers' League|The Silver Covenant|The Frostborn|Wintersaber Trainers",
         2: "Undercity|Orgrimmar|Thunder Bluff|Darkspear Trolls|Silvermoon City|The Defilers|Frostwolf Clan|Warsong Outriders|Thrallmar|The Mag'har|"
            "Horde Expedition|Warsong Offensive|The Taunka|The Hand of Vengeance|The Sunreavers|Tranquillien"}
SIDE = {name: side for side, names in SIDES.items() for name in names.split("|")}
TABARD = {"Argent Crusade", "Kirin Tor", "Knights of the Ebon Blade", "The Wyrmrest Accord"}
CITIES = {"Ironforge", "Gnomeregan Exiles", "Darnassus", "Stormwind", "Exodar", "Undercity", "Orgrimmar", "Thunder Bluff", "Darkspear Trolls", "Silvermoon City"}
RANKS = ["Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted"]
KINDS = {"Once": 1, "Daily": 2, "Weekly": 3, "Monthly": 4, "Repeatable": 5}
SKIP = re.compile(r"(?i)\btest\b|\[ph\]|\bdnd\b|copy$|^reuse$|unused")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    listed = {q["Quest ID"]: q for q in sheet("WoW-335-Quest-List.xlsx", "Quests")}
    # AzerothCore multiplies the reputation of a few factions.
    rates = {NAMES[r["faction"]]: r for r in table(sys.argv[1], "reputation_reward_rate") if r["faction"] in NAMES}
    rate = lambda faction, column: rates[faction][column] if faction in rates else 1
    quests, kills = defaultdict(list), defaultdict(lambda: defaultdict(list))
    for q in table(sys.argv[1], "quest_template"):
        info = listed.get(q["ID"])
        if not info or SKIP.search(info["Quest Name"]):
            continue
        for k in range(1, 6):
            name = NAMES.get(q[f"RewardFactionID{k}"])
            value = q[f"RewardFactionOverride{k}"] / 100 or (AMOUNT[abs(q[f"RewardFactionValue{k}"])] * (1 if q[f"RewardFactionValue{k}"] > 0 else -1))
            if not name or value <= 0:
                continue
            value *= rate(name, {"Once": "quest_rate"}.get(info["Repeats"], f"quest_{info['Repeats'].lower()}_rate"))
            races = q["AllowableRaces"]
            side = 0 if races == 0 or races & ALLIANCE and races & HORDE else 1 if races & ALLIANCE else 2
            quests[name].append((KINDS[info["Repeats"]], -value, info["Quest Name"],
                                 [q["ID"], info["Quest Name"].replace("~", "-"), info["Min Level"], side or "", f"{value:g}", KINDS[info["Repeats"]],
                                  info["Zone or Category"] or ""]))
    for r in sheet("AzerothCore-Voted-Lists.xlsx", "Reputation"):
        if r["Reputation"] <= 0:
            continue
        name, heroic = re.subn(r" \(\d\)$", "", r["Enemy"])
        side = {"Alliance": 1, "Horde": 2}.get(r["For"], 0)
        place = re.sub(r"^near ", "", r["Location"]) + (" (Heroic)" if heroic else "")
        kills[r["Faction"]][(place, r["Reputation"] * rate(r["Faction"], "creature_rate"), RANKS.index(r["Stops At"]) + 1, side)].append((name, r["Max Level"]))

    text = ("-- Written by tools/reputation/make_addon_data.py. Do not edit by hand.\n"
            "-- { faction, side, tabard, enemies, quests }. side: 1 Alliance, 2 Horde. tabard: 1 in level 80 dungeons, 2 a home city's\n"
            "-- enemies: names~place~reputation~rank after which it stops~side~highest level, one per line\n"
            "-- quests: id~name~level needed~side~reputation~1 once 2 daily 3 weekly 4 monthly 5 repeatable~zone, one per line\n"
            "local _, shared = ...\nshared.factions = {\n")
    total = [0, 0]
    unknown = set(kills) - set(NAMES.values())
    for name in sorted(set(quests) | set(kills)):
        enemies = []
        for (place, value, cap, side), found in sorted(kills[name].items(), key=lambda e: (-e[0][1], e[0][0])):
            names = sorted({n for n, _ in found})
            shown = ", ".join(names[:3]) + (f" and {len(names) - 3} more" if len(names) > 3 else "")
            enemies.append("~".join(map(str, [shown, place, f"{value:g}", cap, side or "", max(l for _, l in found)])))
        lines = ["~".join(map(str, e[3])) for e in sorted(quests[name], key=lambda e: e[:3])]
        total[0] += len(enemies); total[1] += len(lines)
        text += (f"{{ {lua(name)}, {SIDE.get(name, 0)}, {1 if name in TABARD else 2 if name in CITIES else 0},\n[[\n" + "\n".join(enemies)
                 + "\n]], [[\n" + "\n".join(lines) + "\n]] },\n")
    write("RepPlanner/Reputation.lua", text + "}\n")
    print(len(set(quests) | set(kills)), "factions,", total[0], "groups of enemies,", total[1], "quest rewards; names not in the table:", unknown)


if __name__ == "__main__":
    main()
