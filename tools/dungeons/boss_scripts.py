"""Reads what AzerothCore's bosses cast, and when: from the C++ scripts and from smart_scripts.

casts(name) gives a list of dictionaries:
  spells   IDs, one for each difficulty if the script names several
  first    (from, to) in ms after the pull, or None
  every    (from, to) in ms between two casts, or None
  health   list of percentages at which it is cast, or None
  when     "pull", "kill", "death", "heal", "" ...
  heroic   True or False if only cast there, else None
  who      tank, random, self, all, near, far or ""
Only what the source states is read. A cast without a time that can be read has neither first nor every.
"""
import re
from collections import defaultdict
from pathlib import Path

PULL = {"JustEngagedWith", "EnterCombat", "ScheduleTasks", "Reset", "InitializeAI", "ScheduleEvents", "AttackStart", "DoAction_Pull"}
IGNORED = {"JustDied", "EnterEvadeMode", "JustReachedHome", "SummonedCreatureDies", "sGossipSelect", "sGossipHello", "sQuestReward", "CorpseRemoved", "~"}
CAST = re.compile(r"\b(DoCast\w*|CastSpell|CastCustomSpell|AddAura|DoSpellAttackIfReady|DoSpellAttackToRandomTargetIfReady)\s*(?:<[^<>()]*>)?\s*\(")
UNIT = {"ms": 1, "s": 1000, "min": 60000, "h": 3600000}
TIME = re.compile(r"\b(\d[\d']*(?:\.\d+)?)(ms|s|min|h)\b")


def blank(text):
    """Comments and strings replaced by spaces, so that every position stays the same."""
    return re.sub(r"//[^\n]*|/\*.*?\*/|\"(?:[^\"\\\n]|\\.)*\"", lambda m: re.sub(r"[^\n]", " ", m[0]) if m[0][0] == "/" else '"' + " " * (len(m[0]) - 2) + '"', text, flags=re.S)


def close(text, at):
    """The position after the bracket that closes the one at `at`."""
    pairs, depth = {"(": ")", "{": "}", "[": "]"}, 0
    left, right = text[at], pairs[text[at]]
    for i in range(at, len(text)):
        if text[i] == left:
            depth += 1
        elif text[i] == right:
            depth -= 1
            if not depth:
                return i + 1
    return len(text)


def split(text):
    """Arguments at the top level of a list."""
    parts, depth, start = [], 0, 0
    for i, c in enumerate(text):
        if c in "({[":
            depth += 1
        elif c in ")}]":
            depth -= 1
        elif c == "," and not depth:
            parts.append(text[start:i].strip())
            start = i + 1
    return parts + [text[start:].strip()] if text.strip() else []


class File:
    def __init__(self, path, shared):
        self.path, self.raw = path, path.read_text(encoding="utf-8", errors="replace")
        self.text = blank(self.raw)
        self.names = dict(shared)
        for header in re.findall(r'#include "(\w+\.h)"', self.raw):
            near = path.parent / header
            if near.exists():
                self.names.update(constants(blank(near.read_text(encoding="utf-8", errors="replace"))))
        self.names.update(constants(self.text))


def constants(text):
    found = {}
    for m in re.finditer(r"\benum\b[^{;]*\{", text):
        last = -1
        for part in split(text[m.end():close(text, m.end() - 1) - 1]):
            name, _, value = part.partition("=")
            name, value = name.strip(), value.strip()
            if not name:
                continue
            if not value:
                last += 1
            elif re.fullmatch(r"(0x[\da-fA-F]+|\d+)[uU]?", value):
                last = int(value.rstrip("uU"), 0)
            elif value in found and isinstance(found[value], int):
                last = found[value]
            else:
                continue
            found[name] = last
    for m in re.finditer(r"^\s*#define\s+(\w+)\s+(.+)$", text, re.M):
        found[m[1]] = int(m[2]) if m[2].strip().isdigit() else m[2].strip()
    for m in re.finditer(r"\bconst(?:expr)?\s+(?:static\s+)?(?:auto|\w+)\s+(\w+)\s*=\s*([^;]+);", text):
        found[m[1]] = int(m[2]) if m[2].strip().isdigit() else m[2].strip()
    for m in re.finditer(r"\b(\w+)\s*\[\w*\]\s*=\s*\{([^{}]*SPELL_[^{}]*)\}", text):        # a list of spells, one of which is cast
        found[m[1]] = "RAND(" + m[2].strip().rstrip(",") + ")"
    return found


class Span:
    def __init__(self, a, b, **data):
        self.a, self.b, self.data = a, b, data


class Script:
    """One creature's AI: the text of its struct and of those it is built on."""

    def __init__(self, file, spans):
        self.file, self.text, self.names = file, "\n".join(file.text[a:b] for a, b in spans), file.names

    # Times -------------------------------------------------------------
    def time(self, text, depth=0):
        """(from, to) in ms, or None if it cannot be told."""
        text = text.strip()
        if not text or depth > 6:
            return None
        whole = TIME.fullmatch(text)
        if whole:
            value = int(float(whole[1].replace("'", "")) * UNIT[whole[2]])
            return value, value
        if re.fullmatch(r"\d+", text):
            return int(text), int(text)
        if re.fullmatch(r"\w+", text):
            value = self.names.get(text)
            return None if value is None else (value, value) if isinstance(value, int) else self.time(value, depth + 1)
        if text[0] == "(" and close(text, 0) == len(text):
            return self.time(text[1:-1], depth + 1)
        level = 0
        for i, c in enumerate(text):        # condition ? a : b
            level += (c in "({[") - (c in ")}]")
            if c == "?" and not level:
                a, _, b = text[i + 1:].partition(" : ")
                a, b = self.time(a, depth + 1), self.time(b, depth + 1)
                return a and b and (min(a[0], b[0]), max(a[1], b[1]))
        for signs in ("+-", "*/"):
            level = 0
            for i in range(len(text) - 1, 0, -1):
                c = text[i]
                level += (c in ")}]") - (c in "({[")
                if c in signs and not level:
                    a, b = self.time(text[:i], depth + 1), self.time(text[i + 1:], depth + 1)
                    if not a or not b:
                        return None
                    if c == "+": return a[0] + b[0], a[1] + b[1]
                    if c == "-": return a[0] - b[1], a[1] - b[0]
                    if c == "*": return a[0] * b[0], a[1] * b[1]
                    return (a[0] // b[1], a[1] // b[0]) if b[0] else None
        call = re.fullmatch(r"([\w:]+)\s*(?:<[^<>]*>)?\s*([({])(.*)[)}]", text, re.S)
        if call:
            inside = [self.time(a, depth + 1) for a in split(call[3])]
            if not inside or None in inside:
                return None
            name = call[1].split("::")[-1]
            if name in ("urand", "randtime", "irand", "RAID_MODE", "DUNGEON_MODE", "RAND"):
                return min(i[0] for i in inside), max(i[1] for i in inside)
            if name in ("Milliseconds", "milliseconds", "uint32", "int32") and len(inside) == 1:
                return inside[0]
            if name in ("Seconds", "seconds") and len(inside) == 1:
                return inside[0][0] * 1000, inside[0][1] * 1000
            if name in ("Minutes", "minutes") and len(inside) == 1:
                return inside[0][0] * 60000, inside[0][1] * 60000
        return None

    def lasting(self, text):
        """Is this argument a time, and not a group or phase?"""
        value = self.names.get(text) if re.fullmatch(r"\w+", text) else None
        return bool(TIME.search(value if isinstance(value, str) else text)) or bool(re.search(r"illiseconds|\burand|randtime|TIMER|econds\(", text))

    def range(self, parts):
        """One or two times at the start of the list, and how many were used."""
        if not parts:
            return None, 0
        first = self.time(parts[0])
        if first and len(parts) > 1 and self.lasting(parts[1]):
            second = self.time(parts[1])
            if second:
                return (min(first[0], second[0]), max(first[1], second[1])), 2
        return first, 1

    # Structure ---------------------------------------------------------
    def read(self):
        text = self.text
        self.functions = []
        for m in re.finditer(r"(?<![\w.>:])(~?\w+)\s*\(", text):
            if m[1] in ("if", "for", "while", "switch", "return", "sizeof", "catch"):
                continue
            end = close(text, m.end() - 1)
            after = re.match(r"\s*(?:const)?\s*(?:override|final)?\s*(?::\s*[^{;]*)?\{", text[end:])
            before = text[max(0, m.start() - 60):m.start()]
            if after and re.search(r"[\w>*&]\s+[*&]?$|[};]\s*$", before) and not re.search(r"\b(return|new|else)\s*$", before):
                body = end + after.end() - 1
                self.functions.append(Span(body, close(text, body), name=m[1]))
        self.spans, self.events = [], defaultdict(list)
        self.lambdas()
        self.cases()
        self.timers()
        self.healths()
        self.starts()

    def lambdas(self):
        text = self.text
        for m in re.finditer(r"\b(Schedule(?:TimedEvent|UniqueTimedEvent|HealthCheckEvent)?)\s*\(", text):
            end = close(text, m.end() - 1)
            parts = split(text[m.end():end - 1])
            at = next((i for i, p in enumerate(parts) if re.match(r"\[[^\]]*\]", p)), None)
            if at is None:
                continue
            data = dict(kind="lambda", first=None, every=None, health=None)
            if m[1] == "ScheduleHealthCheckEvent":
                data["health"] = [int(n) for n in re.findall(r"\d+", parts[0])]
            else:
                data["first"] = self.range(parts[:at])[0]
                if m[1] != "Schedule" and at == 1 and data["first"] and m[1] == "ScheduleTimedEvent":
                    data["first"] = (0, data["first"][1])
                if m[1] == "ScheduleTimedEvent":
                    every, used = self.range(parts[at + 1:])
                    data["every"] = every if every and every[1] else None
            body = text.index("{", m.end() + text[m.end():].index("["))
            self.spans.append(Span(body, close(text, body), **data))
        for span in self.spans:
            for r in re.finditer(r"\.Repeat\s*\(", text[span.a:span.b]):
                at = span.a + r.start()
                if self.inner(at, "lambda") is not span:
                    continue
                inside = split(text[span.a + r.end():close(text, span.a + r.end() - 1) - 1])
                span.data["every"] = self.range(inside)[0] if inside else span.data["first"]

    def inner(self, at, *kinds):
        best = None
        for span in self.spans:
            if span.a <= at < span.b and (not kinds or span.data["kind"] in kinds) and (best is None or span.b - span.a < best.b - best.a):
                best = span
        return best

    def cases(self):
        text = self.text
        for s in re.finditer(r"\bswitch\s*\(", text):
            open_ = text.find("{", close(text, s.end() - 1))
            end = close(text, open_)
            labels, i, depth = [], open_ + 1, 0
            for m in re.finditer(r"[{}]|\bcase\s+([\w:]+)\s*:(?!:)|\bdefault\s*:", text[open_ + 1:end - 1]):
                if m[0] == "{": depth += 1
                elif m[0] == "}": depth -= 1
                elif not depth: labels.append((open_ + 1 + m.start(), open_ + 1 + m.end(), m[1]))
            pending = []
            for n, (a, b, name) in enumerate(labels):
                stop = labels[n + 1][0] if n + 1 < len(labels) else end - 1
                if name: pending.append(name)
                if text[b:stop].strip():
                    if pending:
                        self.spans.append(Span(b, stop, kind="case", events=pending, health=None))
                    pending = []
        # if (eventId == EVENT_X)
        for m in re.finditer(r"\bif\s*\(\s*(?:eventId|event)\s*==\s*(\w+)\s*\)\s*", text):
            stop = close(text, m.end()) if text[m.end()] == "{" else text.index(";", m.end())
            self.spans.append(Span(m.end(), stop, kind="case", events=[m[1]], health=None))

    def timers(self):
        """The old way: if (timer <= diff) { cast; timer = 5000; } else timer -= diff;"""
        text = self.text
        for m in re.finditer(r"\bif\s*\(\s*(\w*[tT]imer\w*)\s*<=?\s*(?:ui)?[dD]iff\s*\)\s*\{", text):
            end = close(text, m.end() - 1)
            sets = [(a.start(), self.time(a[1])) for a in re.finditer(rf"\b{m[1]}\s*=\s*([^;=]+);", text)]
            inside = [t for at, t in sets if m.end() <= at < end and t and t[1]]
            before = [t for at, t in sets if not m.end() <= at < end and t and t[1] and self.function(at) in PULL]
            self.spans.append(Span(m.end(), end, kind="timer", first=before[0] if before else None, every=join(inside), health=None))

    def healths(self):
        text = self.text
        for m in re.finditer(r"\bif\s*\(", text):
            end = close(text, m.end() - 1)
            hit = re.search(r"(?<!!)\b(?:me->)?HealthBelowPct(?:Damaged)?\s*\(\s*(\d+)|!\s*(?:me->)?HealthAbovePct\s*\(\s*(\d+)|GetHealthPct\(\)\s*<=?\s*(\d+)", text[m.end():end])
            if not hit:
                continue
            rest = re.match(r"\s*", text[end:]).end() + end
            stop = close(text, rest) if text[rest] == "{" else text.find(";", rest)
            self.spans.append(Span(rest, stop, kind="health", health=[int(hit[1] or hit[2] or hit[3])]))

    def function(self, at):
        best = None
        for f in self.functions:
            if f.a <= at < f.b and (best is None or f.b - f.a < best.b - best.a):
                best = f
        return best.data["name"] if best else ""

    def starts(self):
        """Which functions run at the pull, and when each event starts and comes again."""
        text = self.text
        self.pull = {f.data["name"] for f in self.functions} & PULL
        for _ in range(2):
            for f in self.functions:
                name = f.data["name"]
                if name in self.pull or name in IGNORED or name in ("UpdateAI", "ExecuteEvent", "DoAction", "SetData"):
                    continue
                for m in re.finditer(rf"(?<![\w>.]){re.escape(name)}\s*\(", text):
                    if self.function(m.start()) in self.pull and not self.inner(m.start(), "lambda", "case"):
                        self.pull.add(name)
        for m in re.finditer(r"\b(?:Schedule|Reschedule)Event\s*\(", text):
            parts = split(text[m.end():close(text, m.end() - 1) - 1])
            if len(parts) < 2:
                continue
            when = self.range(parts[1:])[0]
            here = self.inner(m.start(), "case", "lambda", "timer")
            same = here and here.data["kind"] == "case" and parts[0] in here.data["events"]
            place = "again" if same else "pull" if not here and self.function(m.start()) in self.pull else "later"
            self.events[parts[0]].append((place, when))
        for span in self.spans:
            if span.data["kind"] != "case":
                continue
            for m in re.finditer(r"\bRepeat(?:Event)?\s*\(", text[span.a:span.b]):
                if self.inner(span.a + m.start(), "case", "lambda") is span:
                    when = self.range(split(text[span.a + m.end():close(text, span.a + m.end() - 1) - 1]))[0]
                    for event in span.data["events"]:
                        self.events[event].append(("again", when))

    # Casts -------------------------------------------------------------
    def spells(self, text, depth=0):
        """IDs in an argument. RAID_MODE and "heroic ? a : b" give one for each difficulty."""
        text = text.strip()
        if depth > 4 or not text:
            return []
        if re.fullmatch(r"[\w:]+", text):
            value = self.names.get(text.split("::")[-1])
            if isinstance(value, int):
                return [[value]] if "SPELL" in text.upper() or depth else []
            return self.spells(value, depth + 1) if value else []
        listed = re.fullmatch(r"(\w+)\s*\[[^\]]*\]", text)
        if listed:
            value = self.names.get(listed[1])
            return self.spells(value, depth + 1) if isinstance(value, str) else []
        call = re.fullmatch(r"(\w+)\s*(?:<[^<>]*>)?\s*\((.*)\)", text, re.S)
        if call and call[1] in ("RAID_MODE", "DUNGEON_MODE"):
            ids = [self.spells(a, depth + 1) for a in split(call[2])]
            return [[i[0][0] for i in ids]] if all(ids) else []
        if call and call[1] in ("RAND", "uint32"):
            return [s for a in split(call[2]) for s in self.spells(a, depth + 1)]
        pick = re.fullmatch(r"(.+?)\?(.+?)\s:\s(.+)", text, re.S)
        if pick:
            a, b = self.spells(pick[2], depth + 1), self.spells(pick[3], depth + 1)
            if a and b and re.search(r"IsHeroic|Is25Man", pick[1]) and len(a) == len(b) == 1:
                return [[b[0][0], a[0][0]]]
            return a + b
        return []

    def casts(self):
        found = []
        self.read()
        for m in CAST.finditer(self.text):
            end = close(self.text, m.end() - 1)
            for part in split(self.text[m.end():end - 1]):
                for ids in self.spells(part):
                    found += [dict(c, who=self.who(m[1], self.text[m.end():end - 1], m.start())) for c in self.context(ids, m.start())]
        for m in re.finditer(r"\bScheduleEnrageTimer\s*\(", self.text):
            parts = split(self.text[m.end():close(self.text, m.end() - 1) - 1])
            for ids in self.spells(parts[0]):
                found.append(cast(ids, first=self.time(parts[1])))
        # Spells that are first put in a variable or a list. Not those that are only asked about.
        known = {i for c in found for i in c["spells"]}
        for m in re.finditer(r"\b\w*SPELL_\w+\b", self.text):
            value = self.names.get(m[0])
            if not isinstance(value, int) or value in known or re.search(r"(case\s+|[=!]=\s*)$", self.text[max(0, m.start() - 12):m.start()]):
                continue
            if re.match(r"\s*[=!]=", self.text[m.end():m.end() + 6]):
                continue
            call = self.around(m.start())
            if call is None or not ASKS.search(call):
                found += [dict(c, first=c["first"] if c["every"] else None) for c in self.context([value], m.start())]
        return found

    def around(self, at):
        """The function whose brackets a position is in."""
        depth = 0
        for i in range(at - 1, max(0, at - 400), -1):
            c = self.text[i]
            if c == ")":
                depth += 1
            elif c == "(":
                if not depth:
                    return re.search(r"([\w]*)\s*$", self.text[max(0, i - 60):i])[1]
                depth -= 1
            elif c in ";{}" and not depth:
                return None

    def who(self, call, arguments, at):
        """tank, random, self, all or ""."""
        if call == "DoCastSelf": return "self"
        if call in ("DoCastVictim", "DoCastMaxThreat") or "GetVictim()" in arguments: return "tank"
        if call == "DoCastRandomTarget" or "SelectTargetMethod::Random" in arguments: return "random"
        if call in ("DoCastAOE", "DoCastToAllHostilePlayers"): return "all"
        first = split(arguments)[:1]
        if first and re.fullmatch(r"\w+", first[0]) and first[0] != "me":
            before = self.text[max(0, at - 700):at]
            found = re.findall(rf"\b{first[0]}\s*=\s*[^;)]*?SelectTargetMethod::(\w+)", before)
            if found: return {"Random": "random", "MaxThreat": "tank", "MaxDistance": "far", "MinDistance": "near"}.get(found[-1], "")
        return ""
    def context(self, ids, at, depth=0):
        name = self.function(at)
        if name in IGNORED or name.startswith("~"):
            return []
        spans = sorted((s for s in self.spans if s.a <= at < s.b), key=lambda s: s.b - s.a)
        health = next((s.data["health"] for s in spans if s.data["health"]), None)
        heroic = self.only(at)
        timed = next((s for s in spans if s.data["kind"] != "health"), None)
        if timed and timed.data["kind"] == "case":
            entries = [e for event in timed.data["events"] for e in self.events.get(event, [])]
            first = [w for place, w in entries if place == "pull"]
            every = join([w for place, w in entries if place == "again"])
            first = join(first[:1]) if first else None
            if entries or not name or depth:
                return [cast(ids, first, every, health, "", heroic)]
        elif timed:
            first, every = timed.data["first"], timed.data["every"]
            outer = next((s for s in spans if s is not timed and s.data["kind"] in ("lambda", "case")), None)
            started = not outer and (name in self.pull or timed.data["kind"] == "timer")
            if outer and not every and outer.data["kind"] == "lambda":
                every, first, started = outer.data["every"], outer.data["first"], name in self.pull
            if not started:
                first = None
            return [cast(ids, first, every, health, "", heroic)]
        if health:
            return [cast(ids, health=health, heroic=heroic)]
        if name == "KilledUnit":
            return [cast(ids, when="kill", heroic=heroic)]
        if name in ("JustEngagedWith", "EnterCombat"):
            return [cast(ids, when="pull", heroic=heroic)]
        if name and depth < 2 and name not in ("UpdateAI", "Reset", "InitializeAI", "DoAction", "SetData", "SpellHit", "DamageTaken", "MovementInform", "JustSummoned"):
            calls = [c for m in re.finditer(rf"(?<![\w>.~]){re.escape(name)}\s*\(", self.text) if self.function(m.start()) not in ("", name)
                     for c in self.context(ids, m.start(), depth + 1)]
            if calls:
                return calls
        return [cast(ids, heroic=heroic)] if name not in ("Reset", "InitializeAI") else [cast(ids, when="always", heroic=heroic)]

    def only(self, at):
        """Is it inside if (IsHeroic()) { ... } ?"""
        for m in re.finditer(r"\bif\s*\(\s*(!?)\s*(?:me->GetMap\(\)->|GetMap\(\)->)?IsHeroic\(\)\s*(?:&&[^{;]*)?\)\s*", self.text):
            start = m.end()
            stop = close(self.text, start) if self.text[start:start + 1] == "{" else self.text.find(";", start)
            if start <= at < stop:
                return not m[1]
        return None


def join(times):
    times = [t for t in times if t and t[1] > 0]
    longest = max((t[1] for t in times), default=0)
    times = [t for t in times if t[1] * 2 >= longest]       # short ones only try again when a cast was not possible
    return (min(t[0] for t in times), max(t[1] for t in times)) if times else None


ASKS = re.compile(r"(Remove\w*|Has\w*|Get\w*|Interrupt\w*|Apply\w*|Is\w*|Can\w*|Cancel\w*|Reschedule\w*|Schedule\w*|\w*Immun\w*|SpellFailed|Unlearn\w*|Validate\w*)$")


def cast(spells, first=None, every=None, health=None, when="", heroic=None, who=""):
    return dict(who=who, spells=spells, first=first, every=every, health=health, when=when, heroic=heroic)


class Scripts:
    def __init__(self, source):
        self.files, self.structs, self.classes, self.cache = [], defaultdict(list), {}, {}
        for path in sorted(Path(source).rglob("*.cpp")):
            text = path.read_text(encoding="utf-8", errors="replace")
            if "SPELL" not in text and "CastSpell" not in text:
                continue
            file = File(path, {})
            for m in re.finditer(r"\b(?:struct|class)\s+(\w+)\s*(?:final\s*)?:\s*(?:public\s+)?([\w:]+)[^{;]*\{", file.text):
                self.structs[m[1]].append((file, m.end() - 1, close(file.text, m.end() - 1), m[2]))
            for m in re.finditer(r'\bCreatureScript\("(\w+)"\)', file.raw):
                self.classes[m[1]] = (file, m.start())

    def casts(self, name):
        if name not in self.cache:
            self.cache[name] = self.find(name)
        return self.cache[name]

    def others(self, file):
        """Spells cast anywhere in a file, for example by the script of another spell."""
        script = Script(file, [(0, len(file.text))])
        found = []
        for m in CAST.finditer(script.text):
            for part in split(script.text[m.end():close(script.text, m.end() - 1) - 1]):
                found += [i for ids in script.spells(part) for i in ids]
        return list(dict.fromkeys(found))

    def find(self, name):
        if name in self.classes:
            file, at = self.classes[name]
            spans = [(a, b) for all_ in self.structs.values() for f, a, b, base in all_ if f is file and a <= at < b]
            bases = [base for all_ in self.structs.values() for f, a, b, base in all_ if f is file and spans and spans[0][0] < a < spans[0][1]]
        elif name in self.structs:
            file, a, b, base = self.structs[name][0]
            spans, bases = [(a, b)], [base]
        else:
            return None
        for base in bases[:2]:
            for f, a, b, further in self.structs.get(base, []):
                if f is file:
                    spans.append((a, b))
        return Script(file, spans[:3]).casts() if spans else None


SMART_WHO = {1: "self", 2: "tank", 3: "tank", 5: "random", 6: "random", 17: "all", 18: "all", 24: "all", 21: "near", 28: "far"}
SMART_TIMED = {0: (0, 2), 60: (0, 2)}       # event type -> places of first and repeat times
SMART_REPEAT = {2: 2, 3: 2, 9: 2, 12: 2, 13: 0, 14: 2, 15: 1, 16: 2, 23: 2, 24: 2, 67: 2, 74: 2, 101: 3, 102: 3, 105: 2, 106: 2}
SMART_WHEN = {4: "pull", 5: "kill", 13: "interrupt", 14: "heal", 15: "", 16: "heal", 74: "heal", 67: "behind", 105: "interrupt"}
SMART_IGNORED = {1, 6, 7, 8, 10, 11, 19, 20, 21, 22, 25, 54, 62, 63, 64}


def smart(rows, entry):
    """rows: (entryorguid, source_type) -> smart_scripts rows."""
    own, found = rows.get((entry, 0), []), []
    by_id = {r["id"]: r for r in own}
    source = {r["link"]: r["id"] for r in own if r["link"]}

    def when(row, depth=0):
        kind, p = row["event_type"], [row[f"event_param{i}"] or 0 for i in range(1, 7)]
        if kind in SMART_IGNORED:
            return None
        if kind == 61:
            return when(by_id[source[row["id"]]], depth + 1) if row["id"] in source and depth < 5 else dict()
        data = dict(when=SMART_WHEN.get(kind, ""))
        once = row["event_flags"] & 1
        if kind in SMART_TIMED:
            data["first"] = (p[0], p[1]) if kind == 0 and not row["event_phase_mask"] else None
            data["every"] = None if once else join([(p[2], p[3])])
        elif kind in SMART_REPEAT:
            data["every"] = None if once else join([tuple(p[SMART_REPEAT[kind]:SMART_REPEAT[kind] + 2])])
        if kind == 2 and p[1] < 100:
            data["health"] = [p[1]]
        if kind == 59:
            for other in own:
                if other["action_type"] == 67 and other["action_param1"] == p[0]:
                    data["every"] = join([(other["action_param4"] or 0, other["action_param5"] or 0)])
        flags = row["event_flags"] & 30
        data["heroic"] = True if flags and not flags & 2 else False if flags == 2 else None
        return data

    for row in own:
        context = when(row)
        if context is None:
            continue
        actions = [row]
        lists = [row["action_param1"]] if row["action_type"] == 80 else [row[f"action_param{i}"] for i in range(1, 7)] if row["action_type"] == 87 else []
        for number in lists:
            actions += rows.get((number, 9), [])
        for action in actions:
            if action["action_type"] in (11, 75, 85, 86, 134) and action["action_param1"]:
                found.append(cast([action["action_param1"]], who=SMART_WHO.get(action["target_type"], ""), **context))
    return found
