"""Says in plain words what a spell does, from Spell.dbc.

The game has its own text for some boss spells. That is used when every number in it can be filled in.
All others are described from their effects.
"""
import re
import struct
from pathlib import Path

SCHOOLS = [(1, "Physical"), (2, "Holy"), (4, "Fire"), (8, "Nature"), (16, "Frost"), (32, "Shadow"), (64, "Arcane")]
CONTROL = {5: "Confuses", 7: "Frightens", 12: "Stuns", 26: "Roots", 27: "Silences", 25: "Pacifies", 60: "Pacifies and silences", 2: "Takes control of", 6: "Charms", 67: "Disarms", 128: "Takes control of"}
POWER = {0: "mana", 1: "rage", 3: "energy", 6: "runic power"}
STATS = {-1: "all stats", 0: "strength", 1: "agility", 2: "stamina", 3: "intellect", 4: "spirit"}
AREA_ENEMY = {15, 16, 28, 53, 8, 7}
CONE = {24, 54, 60, 104, 110}


def dbc(path, kind="i"):
    data = Path(path).read_bytes()
    _, count, columns, size, _ = struct.unpack_from("<4s4I", data)
    return {row[0]: row for row in (struct.unpack_from("<i" + kind * (columns - 1), data, 20 + i * size) for i in range(count))}


def number(value):
    return f"{value:,.1f}".rstrip("0").rstrip(".") if isinstance(value, float) and value != int(value) else f"{int(value):,}"


def seconds(ms):
    if ms >= 60000 and ms % 60000 == 0:
        return f"{ms // 60000} min"
    return f"{number(ms / 1000)} sec"


class Spells:
    def __init__(self, folder, rows, text, creatures):
        self.rows, self.text, self.creatures = rows, text, creatures
        self.durations = {i: r[1] for i, r in dbc(f"{folder}/SpellDuration.dbc").items()}
        self.radii = {i: r[1] for i, r in dbc(f"{folder}/SpellRadius.dbc", "f").items()}
        self.times = {i: r[1] for i, r in dbc(f"{folder}/SpellCastTimes.dbc").items()}

    def name(self, i): return self.text(self.rows[i][136]) if i in self.rows else ""
    def lasts(self, r): return self.durations.get(r[40], 0)
    def amount(self, r, e): return r[80 + e] + 1, r[80 + e] + max(r[74 + e], 1)
    def radius(self, r, e): return self.radii.get(r[92 + e], 0)

    def flags(self, i):
        """I can be interrupted, M C P D magic, curse, poison, disease, E enrage, B bleed."""
        r, found = self.rows[i], ""
        casting = self.times.get(r[28], 0) > 0 and r[31] & 4 or r[33] & 4 and (r[5] & 0x44)
        if casting and r[214] == 1: found += "I"
        found += {1: "M", 2: "C", 3: "D", 4: "P", 9: "E"}.get(r[2], "")
        if r[3] == 15 or 15 in r[83:86]: found += "B"
        return found

    # The game's own text -------------------------------------------------
    def own(self, i):
        r = self.rows[i]
        text = self.text(r[170])
        if not text or len(text) > 420:
            return ""

        def value(m):
            scale, other, letter, index = m[1], m[2], m[3], m[4]
            s = self.rows.get(int(other)) if other else r
            if not s: return "$?"
            e = int(index or 1) - 1
            if e > 2: return "$?"
            low, high = self.amount(s, e)
            low, high = abs(low), abs(high)
            if low > high: low, high = high, low
            if letter in "sS" or letter == "m" or letter == "M":
                pair = (low, low) if letter == "m" else (high, high) if letter == "M" else (low, high)
            elif letter == "o":
                ticks = self.lasts(s) // s[98 + e] if s[98 + e] else 0
                pair = low * ticks, high * ticks
            elif letter == "d":
                return seconds(self.lasts(s)) if self.lasts(s) > 0 else "$?"
            elif letter in "aA": pair = (self.radius(s, e),) * 2
            elif letter == "t": pair = (s[98 + e] / 1000,) * 2
            elif letter == "x": pair = (s[104 + e],) * 2
            elif letter == "h": pair = (s[35],) * 2
            elif letter == "n": pair = (s[36],) * 2
            elif letter == "u": pair = (s[49],) * 2
            elif letter == "i": pair = (s[212],) * 2
            elif letter == "q": pair = (abs(s[110 + e]),) * 2
            else: return "$?"
            if scale:
                sign, by = scale[0], float(scale[1:-1])
                pair = tuple(p / by if sign == "/" else p * by for p in pair)
            if not pair[1]: return "$?"
            self.last = pair[1]
            return number(pair[0]) if pair[0] == pair[1] else f"{number(pair[0])}-{number(pair[1])}"

        self.last = 0
        text = re.sub(r"\$([/*]-?[\d.]+;)?(\d+)?([a-zA-Z])([1-3])?(?![a-z])", value, text)
        text = re.sub(r"\$[lL]([^:;$]*):([^;$]*);", lambda m: m[1] if self.last == 1 else m[2], text)
        text = re.sub(r"\$[gG]([^:;$]*):([^;$]*);", lambda m: m[1] + "/" + m[2], text)
        text = re.sub(r"\|c[\da-fA-F]{8}|\|r", "", re.sub(r"\s+", " ", text)).strip()
        return "" if "$" in text or "{" in text or "|" in text else text

    # From the effects ------------------------------------------------------
    def target(self, r, e):
        a, b, near = r[86 + e], r[89 + e], self.radius(r, e)
        yards = f" within {number(near)} yards" if 0 < near < 100 else ""
        most = f"up to {r[212]} " if r[212] else ""
        if a in CONE or b in CONE:
            return "everyone in front of it"
        if a in AREA_ENEMY or b in AREA_ENEMY:
            return (most + "enemies" if most else "all enemies") + yards
        if a in (30, 31, 20, 33, 56) or b in (30, 31, 20, 33, 56):
            return "its allies" + yards
        if a == 1 and b == 0 or a == 18 and b == 0:
            return "itself"
        if r[104 + e] > 1:
            return f"the target and up to {r[104 + e] - 1} more"
        return "the target"

    def effects(self, i, depth=0, seen=()):
        r, said = self.rows[i], []
        school = " and ".join(name for bit, name in SCHOOLS if r[225] & bit) if bin(r[225] & 127).count("1") < 3 else "magic"
        lasts = self.lasts(r)
        during = f" for {seconds(lasts)}" if 0 < lasts < 3600000 else ""
        for e in range(3):
            effect, aura = r[71 + e], r[95 + e]
            if not effect: continue
            low, high = self.amount(r, e)
            size = number(abs(low)) if low == high else f"{number(min(abs(low), abs(high)))}-{number(max(abs(low), abs(high)))}"
            who, every, misc, more = self.target(r, e), r[98 + e], r[110 + e], r[116 + e]
            line = ""
            if effect == 2 and abs(high) > 1: line = f"{size} {school} damage to {who}"
            elif effect in (31,): line = f"{size}% weapon damage to {who}"
            elif effect in (17, 58, 121):
                line = f"Weapon damage{' plus ' + size if high > 1 else ''} to {who}" if not any(r[71 + o] == 31 for o in range(3)) else f"{size} more damage" if high > 1 else ""
            elif effect == 9: line = f"Drains {size} health from {who}"
            elif effect == 10 and high > 1: line = f"Heals {who} for {size}"
            elif effect == 136: line = f"Heals {who} for {size}% of its health"
            elif effect == 165: line = f"Damages {who} for {size}% of their health"
            elif effect == 1: line = f"Kills {who}"
            elif effect == 8: line = f"Drains {size} {POWER.get(misc, 'power')} from {who}"
            elif effect == 62: line = f"Burns {size} {POWER.get(misc, 'power')} of {who}"
            elif effect == 98: line = f"Knocks back {who}"
            elif effect in (144,): line = f"Knocks back {who}"
            elif effect in (124, 145, 70): line = f"Pulls {who} in"
            elif effect == 96: line = f"Charges {who}"
            elif effect == 19: line = f"Gives {number(high)} more attack{'s' if high > 1 else ''} at once"
            elif effect == 68: line = f"Interrupts {who}"
            elif effect == 38: line = f"Dispels {who}"
            elif effect == 126: line = f"Steals a good effect from {who}"
            elif effect == 63: line = "Changes threat"
            elif effect == 114: line = f"Taunts {who}"
            elif effect == 28 and self.creatures.get(misc): line = f"Summons {self.creatures[misc]}"
            elif effect in (64, 32, 151, 142, 148, 160) and more in self.rows and more not in seen and depth < 2:
                said += self.effects(more, depth + 1, (*seen, i))
            elif effect in (6, 27, 35, 65, 119, 128, 129, 143):
                spot = " in the area" if effect == 27 else ""
                victims = who if effect != 27 else "enemies who stay in the area"
                tick = f" every {seconds(every)}" if every else ""
                sign = "less" if low < 0 else "more"
                if aura == 3 and abs(high) > 1: line = f"{size} {school} damage{tick} to {victims}{during}"
                elif aura == 89: line = f"{size}% of their health as damage{tick} to {victims}{during}"
                elif aura == 53: line = f"Drains {size} health{tick} from {victims}{during}"
                elif aura == 8: line = f"Heals {who} for {size}{tick}{during}"
                elif aura == 20: line = f"Heals {who} for {size}% of its health{tick}{during}"
                elif aura == 64: line = f"Drains {size} mana{tick} from {victims}{during}"
                elif aura == 162: line = f"Burns {size} mana{tick} of {victims}{during}"
                elif aura in CONTROL: line = f"{CONTROL[aura]} {victims}{during}"
                elif aura in (23, 227) and more in self.rows and more not in seen and depth < 2:
                    inner = self.effects(more, depth + 1, (*seen, i))
                    said += [text + (tick if "every" not in text else "") for text in inner]
                elif aura in (42, 231) and more in self.rows and more not in seen and depth < 2:
                    inner = self.effects(more, depth + 1, (*seen, i))
                    chance = f"{r[35]}% chance: " if 0 < r[35] < 100 else ""
                    said += [("When it is triggered: " if not chance else chance) + text[0].lower() + text[1:] for text in inner]
                elif aura in (43, 15): line = f"{size} {school} damage to anyone who hits {who}{during}"
                elif aura == 33 or aura == 11 and False: line = f"Slows {victims} by {size}%{during}"
                elif aura == 31: line = f"{who[0].upper() + who[1:]}: moves {size}% faster{during}"
                elif aura == 87: line = f"{who[0].upper() + who[1:]}: takes {size}% {sign} damage{during}"
                elif aura == 14 and misc != 0: line = f"{who[0].upper() + who[1:]}: takes {size} {sign} damage from each hit{during}"
                elif aura == 79: line = f"{who[0].upper() + who[1:]}: deals {size}% {sign} damage{during}"
                elif aura == 13 and abs(high) > 1: line = f"{who[0].upper() + who[1:]}: deals {size} {sign} damage with each hit{during}"
                elif aura in (138, 192, 193, 216, 217): line = f"{who[0].upper() + who[1:]}: attacks {size}% {'slower' if low < 0 else 'faster'}{during}"
                elif aura == 65: line = f"{who[0].upper() + who[1:]}: casts {size}% {'slower' if low < 0 else 'faster'}{during}"
                elif aura in (118, 115, 283): line = f"{who[0].upper() + who[1:]}: is healed for {size}{'%' if aura != 115 else ''} {sign}{during}"
                elif aura in (69, 97): line = f"Absorbs {size} damage{during}"
                elif aura == 39: line = f"Immune to {'all' if misc == 127 else ' and '.join(n for b, n in SCHOOLS if misc & b)} damage{during}"
                elif aura in (22, 143, 83): line = f"{who[0].upper() + who[1:]}: {size} {'less' if low < 0 else 'more'} {'armor' if misc == 1 else 'resistance'}{during}"
                elif aura in (101, 142): line = f"{who[0].upper() + who[1:]}: {size}% {'less' if low < 0 else 'more'} {'armor' if misc == 1 else 'resistance'}{during}"
                elif aura == 29: line = f"{who[0].upper() + who[1:]}: {size} {sign} {STATS.get(misc, 'stats')}{during}"
                elif aura in (80, 137): line = f"{who[0].upper() + who[1:]}: {size}% {sign} {STATS.get(misc, 'stats')}{during}"
                elif aura in (133, 230, 34): line = f"{who[0].upper() + who[1:]}: {size}{'%' if aura == 133 else ''} {sign} health{during}"
                elif aura in (54, 55): line = f"{who[0].upper() + who[1:]}: {size}% {sign} chance to hit{during}"
                elif aura in (49, 47, 51): line = f"{who[0].upper() + who[1:]}: {size}% {sign} chance to {({49: 'dodge', 47: 'parry', 51: 'block'})[aura]}{during}"
                elif aura in (52, 57, 71, 290): line = f"{who[0].upper() + who[1:]}: {size}% {sign} critical chance{during}"
                elif aura == 99: line = f"{who[0].upper() + who[1:]}: {size} {sign} attack power{during}"
                elif aura in (28, 74): line = f"Reflects {size}% of spells{during}"
                elif aura == 18 or aura == 16: line = f"Turns invisible{during}"
                elif aura == 56 and self.creatures.get(misc) and who != "itself": line = f"Turns {who} into {self.creatures[misc]}{during}"
            if line and line not in said: said.append(line)
        stack = r[49]
        if stack > 1 and said and depth == 0: said.append(f"Stacks up to {stack} times")
        return said

    def describe(self, i):
        own = self.own(i)
        lines = self.effects(i)
        if own:
            # The text often leaves the amount out: "Inflicts Fire damage to an enemy."
            amount = next((m[1] for line in lines if (m := re.match(r"([\d,.-]+) \w+( and \w+)? damage ", line))), None)
            if amount and not re.search(r"\d[\d,]* \w* ?damage|\d%", own) and "damage" in own.lower(): own += f" Damage: {amount}."
            return own
        return ". ".join(line[0].upper() + line[1:] for line in dict.fromkeys(lines)) + "." if lines else ""

    def extra(self, i):
        """Cast time and range, short."""
        cast = self.times.get(self.rows[i][28], 0)
        return seconds(cast) + " cast" if 0 < cast < 60000 else "channeled" if self.rows[i][5] & 0x44 else ""
