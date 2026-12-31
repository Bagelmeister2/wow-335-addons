#!/usr/bin/env python3
"""Generate the ProfessionLedger Lua database.

Inputs: a world DB holding AzerothCore base+updates with mod-individual-progression's
base SQL applied, the stock 3.3.5a DBC/maps set, and the module's optional DBCs.

  build_db.py --socket DB.sock --db w --dbc DIR --maps DIR --ipdbc DIR --ipspell Spell.dbc --omarion omarion.cpp --out DIR
"""
import argparse, collections, math, os, re, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dbc, pymysql

ap = argparse.ArgumentParser()
for a in ('socket', 'db', 'dbc', 'maps', 'ipdbc', 'ipspell', 'omarion', 'out'): ap.add_argument('--' + a, required=True)
A = ap.parse_args()
cx = pymysql.connect(unix_socket=A.socket, user='root', database=A.db, charset='utf8mb4')
def q(sql):
    c = cx.cursor(); c.execute(sql); return c.fetchall()
def dl(name, d=None): return dbc.load(os.path.join(d or A.dbc, name + '.dbc'))
i32 = dbc.i32
ALL = 99          # "no upper tier bound"

PROF = {171: 'Alchemy', 164: 'Blacksmithing', 185: 'Cooking', 333: 'Enchanting', 202: 'Engineering', 129: 'First Aid',
        773: 'Inscription', 755: 'Jewelcrafting', 165: 'Leatherworking', 186: 'Mining', 197: 'Tailoring'}

# ---------------------------------------------------------------- progression tiers
# (min,max) from IndividualProgressionAwareness.cpp (CanBeSeen)
SCRIPT = {'preaq': (3, ALL), 'zg': (3, ALL), 'we': (3, 3), 'aq': (5, ALL), 'aqwewar': (3, 4), 'aqwar': (4, 4), 'si': (6, 6),
          'pre_naxx40': (0, 5), 'naxx40': (6, ALL), 'pre_tbc': (0, 7), 'tbc': (8, ALL), 'tbc_pre_t3': (0, 9), 'tbc_t3': (10, ALL),
          'za': (12, ALL), 'pre_wotlk': (0, 12), 'wotlk': (13, ALL), 'wotlk_ulduar': (14, ALL), 'wotlk_totc': (15, ALL),
          'wotlk_icc': (16, ALL), 'ds2': (3, ALL), 'tbc_t4': (12, ALL)}
def script_tier(s):
    m = re.match(r'(?:npc|gobject)_ipp_(\w+)$', s or '')
    if not m: return (0, ALL)
    k = m.group(1)
    if k in SCRIPT: return SCRIPT[k]
    return (13, ALL) if k.startswith('wotlk') else (8, ALL) if k.startswith('tbc') else (0, ALL)
# map gates from OnPlayerBeforeTeleport
MAPT = {469: 1, 309: 3, 531: 4, 509: 4, 568: 12, 548: 9, 550: 9, 534: 10, 564: 10, 580: 12, 585: 12, 603: 14, 649: 15, 650: 15,
        631: 16, 632: 16, 658: 16, 668: 16, 724: 17}
STARTZONES = {3430, 3433, 3487, 3524, 3525, 3557}
# phase gates from checkIPPhasing, by zone
def phase_tier(ph, zone):
    if ph < 65536 or ph & 1: return (0, ALL)
    b1, b2 = ph & 65536, ph & 131072
    if zone == 1377: return (4, 4) if b1 else (5, ALL)
    if zone == 148: return (4, 4)
    if zone in (331, 47, 357, 10): return (2, ALL)
    if zone == 3487: return (0, 11)
    if zone == 4080: return (12, ALL)
    if zone == 210: return (15, ALL)
    if zone == 4: return (7, 7) if b2 else (6, 6)
    if zone == 28: return (0, 5) if b1 else (6, ALL)
    if zone == 361: return (0, ALL)
    if b1: return (6, 6)
    return (0, ALL)
def meet(*rs): return (max(r[0] for r in rs), min(r[1] for r in rs))

# conditions: tier part only (type 8 = quest 66000+N rewarded); groups are OR-ed
def condtiers():
    out = {}; g = collections.defaultdict(lambda: collections.defaultdict(lambda: (0, ALL)))
    for st, sg, se, eg, t, v, neg in q("select SourceTypeOrReferenceId,SourceGroup,SourceEntry,ElseGroup,ConditionTypeOrReference,ConditionValue1,NegativeCondition from conditions where SourceTypeOrReferenceId in (1,4,5,10,19,23,28)"):
        k = (st, sg, se) if st != 19 else (19, 0, se)
        r = g[k][eg]
        if t == 8 and 66000 < v <= 66018:
            g[k][eg] = meet(r, (0, v - 66001) if neg else (v - 66000, ALL))
    for k, d in g.items(): out[k] = (min(r[0] for r in d.values()), max(r[1] for r in d.values()))
    return out
COND = condtiers()
def ct(*k): return COND.get(k, (0, ALL))

# ---------------------------------------------------------------- geography
ar, as_ = dl('AreaTable'); AREA = {r[0]: (r[2], dbc.s(as_, r[11])) for r in ar}
mr, ms = dl('Map'); MAP = {r[0]: (r[2], dbc.s(ms, r[5]), r[63]) for r in mr}
wr, ws = dl('WorldMapArea'); WMA = {}
for r in wr:
    if r[2]: WMA[r[2]] = (r[1], *[dbc.f32(x) for x in r[4:8]])
for r in dl('DungeonMap')[0]:                                    # Dalaran's map rectangle lives in DungeonMap.dbc
    if r[1] == 571 and r[2] == 1:
        y0, y1, x0, x1 = [dbc.f32(v) for v in r[3:7]]; WMA[4395] = (571, max(y0, y1), min(y0, y1), max(x0, x1), min(x0, x1))
_grid = {}
def zone_at(m, x, y):
    gx, gy = 32 - x / 533.33333, 32 - y / 533.33333
    k = (m, int(gx), int(gy))
    if k not in _grid:
        try:
            b = open(os.path.join(A.maps, '%03d%02d%02d.map' % k), 'rb').read()
            o = struct.unpack_from('<I', b, 12)[0]; fl, ga = struct.unpack_from('<HH', b, o + 4)
            _grid[k] = ga if fl & 1 else struct.unpack_from('<256H', b, o + 8)
        except FileNotFoundError: _grid[k] = 0
    g = _grid[k]
    if isinstance(g, tuple): g = g[int((gx % 1) * 16) * 16 + int((gy % 1) * 16)]
    while g in AREA and AREA[g][0]: g = AREA[g][0]
    return g
def coords(z, x, y):
    if z not in WMA: return None
    m, l, r, t, b = WMA[z]
    if l == r: return None
    X, Y = (l - y) / (l - r) * 100, (t - x) / (t - b) * 100
    return (X, Y) if 0 <= X <= 100 and 0 <= Y <= 100 else None

class Spawn:
    __slots__ = 'map zone xy t ev n'.split()
# Cities inside WMOs: the terrain grid reports the zone around/below them. (zone, map, zmin, zmax)
CITY = ((4395, 571, 400, 9e9), (1497, 0, -200, 45), (1537, 0, 300, 9e9), (3557, 530, -200, 9e9))
def inrect(z, m, x, y):
    if z not in WMA or WMA[z][0] != m: return False
    _, l, r, tp, b = WMA[z]; return r <= y <= l and b <= x <= tp
def refine(zone, m, x, y, h):
    for z, cm, a, b in CITY:
        if m == cm and a <= h <= b and inrect(z, m, x, y): return z
    if zone not in AREA or re.search(r'\bSea\b|Ocean', AREA[zone][1]):
        c = [z for z in WMA if z in AREA and inrect(z, m, x, y)]
        if c: return min(c, key=lambda z: (WMA[z][1] - WMA[z][2]) * (WMA[z][3] - WMA[z][4]))
    return zone
def place(m, x, y, h=0):
    s = Spawn(); s.map = m; s.n = 1; s.ev = None
    inst = MAP.get(m, (1, '?', 0))[0]
    s.zone = -m if inst in (1, 2) else refine(zone_at(m, x, y), m, x, y, h)
    s.xy = coords(s.zone, x, y) if s.zone > 0 else None
    e = MAP.get(m, (0, '', 0))[2]; lo = {0: 0, 1: 8, 2: 13}.get(e, 0)
    if m == 530 and s.zone in STARTZONES: lo = 0
    if m == 609: lo = 0
    if s.zone == 4080: lo = 12
    s.t = (max(lo, MAPT.get(m, 0)), ALL)
    if m == 249: s.t = (13, ALL)
    if m == 533: s.t = (13, ALL)
    return s
def zname(z): return MAP[-z][1] if z < 0 else AREA.get(z, (0, 'Unknown zone'))[1]

EVN = dict(q("select eventEntry,description from game_event"))
def evname(e):
    n = EVN.get(e, ''); n = re.sub(r' Building', '', n)
    if n.startswith("Sun's Reach"): return None
    return n or None
cev = {g: e for e, g in q("select eventEntry,guid from game_event_creature") if e > 0}
gev = {g: e for e, g in q("select eventEntry,guid from game_event_gameobject") if e > 0}

CT = {}
for r in q("select entry,name,subname,minlevel,maxlevel,faction,npcflag,`rank`,type_flags,lootid,skinloot,pickpocketloot,difficulty_entry_1,difficulty_entry_2,difficulty_entry_3,ScriptName,type from creature_template"):
    CT[r[0]] = r
BASE = {}
for e, r in CT.items():
    for i in (12, 13, 14):
        if r[i]: BASE[r[i]] = (e, i - 11)
SP = collections.defaultdict(list)
for g, e, m, x, y, h, sm, ph, sc, tag in q("select guid,id,map,position_x,position_y,position_z,spawnMask,phaseMask,ScriptName,npcflag from creature"):
    if e not in CT or m not in MAP or m in (13, 451, 169, 37, 598, 606, 605, 582, 584, 586, 587, 588, 589, 590, 591, 592, 593, 594, 596, 610, 612, 613, 614, 620, 621, 622, 623, 641, 642, 647, 672, 673, 712, 713, 718): continue
    s = place(m, x, y, h)
    if m == 533 and sm == 4: s.t = (6, 12)
    if m == 249 and sm == 4: s.t = (0, 12)
    s.t = meet(s.t, script_tier(CT[e][15]), script_tier(sc), phase_tier(ph, s.zone))
    if g in cev:
        s.ev = evname(cev[g])
        if s.ev and 'War Effort' in s.ev: s.t = meet(s.t, (3, 3))
    if s.t[0] <= s.t[1]: SP[e].append(s)
# Creatures and chests spawned by scripts have no spawn rows; place them by hand. (map id) or ('z', zone, map)
FALL = {}
for m, es in {469: (11583,), 409: (11502,), 531: (15517,), 309: (15114,), 509: (15471,), 229: (10264, 10339), 329: (10813,), 230: (9437, 9442, 9438),
              560: (18096, 17862), 269: (17839, 21104, 21140, 21148, 17879), 552: (20880,), 532: (16152,), 534: (17767, 17808, 17842, 17888, 17908), 564: (23420,),
              575: (26668,), 608: (31134, 30660, 30666, 30667, 30668, 30695, 30892, 30893, 32191), 604: (29932, 29573), 578: (27645, 27647), 595: (27743, 27744, 27732),
              649: (34564, 34797, 34780, 34496, 34497), 603: (33288,), 576: (26798,)}.items():
    for e in es: FALL[e] = (m, m, None)
for z, m, lo, es in ((3522, 530, 8, (22275, 22281, 23061, 23261, 23281, 23282, 23353, 23354, 23355, 23390)), (3520, 530, 8, (22076,)), (130, 0, 0, (2060, 2063, 2064, 2065, 2067, 2068, 3529, 3531))):
    for e in es: FALL[e] = (m, None, (z, lo))
def manual(m, z, ev=None):
    s = Spawn(); s.map = m; s.n = 1; s.ev = ev; s.xy = None
    s.zone = z[0] if z else -m; s.t = (z[1] if z else max({0: 0, 1: 8, 2: 13}.get(MAP[m][2], 0), MAPT.get(m, 0)), ALL)
    return s
for e, (m, _, z) in FALL.items():
    if e not in SP and e in CT: SP[e].append(manual(m, z))
GT = {r[0]: r for r in q("select entry,type,name,Data0,Data1,Data2,Data3,ScriptName from gameobject_template")}
GS = collections.defaultdict(list)
for g, e, m, x, y, h, sm, ph, sc in q("select guid,id,map,position_x,position_y,position_z,spawnMask,phaseMask,ScriptName from gameobject"):
    if e not in GT or m not in MAP: continue
    s = place(m, x, y, h)
    if m == 533 and sm == 4: s.t = (6, 12)
    s.t = meet(s.t, script_tier(GT[e][7]), script_tier(sc), phase_tier(ph, s.zone))
    if g in gev: s.ev = evname(gev[g])
    if s.t[0] <= s.t[1]: GS[e].append(s)

for m, ev, es in ((547, 'Midsummer Fire Festival', (187892, 188192)), (429, None, (179564,)), (595, None, (190663, 193597)), (649, None, (195632, 195633, 195635)),
                  (603, None, (194314, 194315, 194324, 194325, 194326, 194327, 194329, 194331, 194822, 194956, 194958, 195047))):
    for e in es:
        if e in GT and not GS.get(e): GS[e].append(manual(m, None, ev))

# ---------------------------------------------------------------- factions
fr, _ = dl('FactionTemplate'); FT = {r[0]: r for r in fr}
fa, fs = dl('Faction'); FN = {r[0]: dbc.s(fs, r[23]) for r in fa}
RANK = ['Hated', 'Hostile', 'Unfriendly', 'Neutral', 'Friendly', 'Honored', 'Revered', 'Exalted']
def side(e):
    r = FT.get(CT[e][5])
    if not r: return 0
    a, h = not r[5] & 3, not r[5] & 5
    return 0 if a == h else 1 if a else 2
def qside(m):
    a, h = m == 0 or m & 1101, m == 0 or m & 690
    return 0 if bool(a) == bool(h) else 1 if a else 2

# ---------------------------------------------------------------- spells
STK = dl('Spell'); IPP = dbc.load(A.ipspell)
def index(d): return {r[0]: r for r in d[0]}
S0, S1 = index(STK), index(IPP)
NAME, DESC = 136, 170
def sname(i, which=1):
    if which and i in S1: return dbc.s(IPP[1], S1[i][NAME])
    return dbc.s(STK[1], S0[i][NAME]) if i in S0 else ''
DUR = {r[0]: i32(r[1]) for r in dl('SpellDuration')[0]}
RAD = {r[0]: dbc.f32(r[1]) for r in dl('SpellRadius')[0]}
def reag(r): return [(i32(r[52 + i]), r[60 + i]) for i in range(8) if i32(r[52 + i]) > 0 and r[60 + i]]
def fx(r): return [(r[71 + i], i32(r[107 + i]), i32(r[110 + i]), r[116 + i]) for i in range(3)]
def bp(r, i): return i32(r[80 + i]) , i32(r[74 + i])

def fmtdur(ms):
    if ms < 0: return 'until cancelled'
    s = ms / 1000
    if s >= 3600: v, u = s / 3600, 'hr'
    elif s >= 60: v, u = s / 60, 'min'
    else: v, u = s, 'sec'
    return '%g %s' % (round(v, 1), u)
def describe(i, depth=0):
    """Resolve the common $-variables of a spell description; '' when something is left unresolved."""
    r, st = (S1[i], IPP[1]) if i in S1 else (S0[i], STK[1]) if i in S0 else (None, None)
    if not r: return ''
    t = dbc.s(st, r[DESC])
    if not t: return ''
    def val(m):
        op, num, sid, c, k = m.group(1), m.group(2), m.group(3), m.group(4), m.group(5)
        x = r
        if sid:
            x = S1.get(int(sid)) or S0.get(int(sid))
            if not x: return m.group(0)
        k = int(k or 1) - 1
        if k > 2: return m.group(0)
        b, d = bp(x, k)
        lo, hi = b + (1 if d else 0), b + d
        if c in 'sSmMo' and c.lower() != 'o' or c == 'o':
            if c == 'm': v = (abs(lo),)
            elif c == 'M': v = (abs(hi),)
            else: v = tuple(sorted({abs(lo), abs(hi)}))
            if c == 'o':
                per = x[98 + k] or 5000; n = max(DUR.get(x[40], 0), 0) // per; v = tuple(a * n for a in v)
        elif c in 'dD': return fmtdur(DUR.get(x[40], 0))
        elif c in 'tT': v = (x[98 + k] / 1000,)
        elif c in 'aA': v = (RAD.get(x[92 + k], 0),)
        elif c == 'h': v = (x[35],)
        elif c == 'n': v = (x[36],)
        elif c in 'xX': v = (x[104 + k],)
        elif c == 'q': v = (i32(x[110 + k]),)
        elif c == 'u': v = (x[49],)
        else: return m.group(0)
        if op: v = tuple(a / float(num) if op == '/' else a * float(num) for a in v)
        return ' to '.join('%g' % round(a, 1) for a in v)
    t = re.sub(r'\$(?:([/*])(\d+);)?(\d+)?([sSmMoOdDtTaAhnxXqu])([1-3])?(?![a-zA-Z])', val, t)
    def ex(m):
        e = m.group(1)
        if not re.fullmatch(r'[\d.+\-*/() ]+', e): return m.group(0)
        try: return '%g' % round(eval(e, {'__builtins__': {}}), 1)
        except Exception: return m.group(0)
    t = re.sub(r'\$\{([^}]*)\}(?:\.\d)?', ex, t)
    t = re.sub(r'(\d+)([^$\d]*)\$[lL]([^:;]*):([^;]*);', lambda m: m.group(1) + m.group(2) + (m.group(3) if m.group(1) == '1' else m.group(4)), t)
    t = re.sub(r'\$[gG]([^:;]*):([^;]*);', r'\1', t)
    if '$' in t: return ''
    return re.sub(r'\s+', ' ', re.sub(r'\|c[0-9a-fA-F]{8}|\|r', '', t)).strip()

# ---------------------------------------------------------------- items
IT = {}
STATS = {3: 'Agi', 4: 'Str', 5: 'Int', 6: 'Spi', 7: 'Sta', 12: 'Defense', 13: 'Dodge', 14: 'Parry', 15: 'Block', 16: 'Melee Hit', 17: 'Ranged Hit',
         18: 'Spell Hit', 19: 'Melee Crit', 20: 'Ranged Crit', 21: 'Spell Crit', 28: 'Melee Haste', 29: 'Ranged Haste', 30: 'Spell Haste', 31: 'Hit',
         32: 'Crit', 35: 'Resilience', 36: 'Haste', 37: 'Expertise', 38: 'AP', 39: 'Ranged AP', 41: 'Healing', 42: 'Spell Dmg', 43: 'MP5', 44: 'ArP',
         45: 'SP', 46: 'HP5', 47: 'Spell Pen', 48: 'Block Value', 0: 'Mana', 1: 'Health'}
SLOT = {1: 'Head', 2: 'Neck', 3: 'Shoulder', 4: 'Shirt', 5: 'Chest', 6: 'Waist', 7: 'Legs', 8: 'Feet', 9: 'Wrist', 10: 'Hands', 11: 'Finger', 12: 'Trinket',
        13: 'One-Hand', 14: 'Shield', 15: 'Ranged', 16: 'Back', 17: 'Two-Hand', 18: 'Bag', 19: 'Tabard', 20: 'Chest', 21: 'Main Hand', 22: 'Off Hand',
        23: 'Held In Off-hand', 24: 'Ammo', 25: 'Thrown', 26: 'Ranged', 28: 'Relic'}
WPN = ['Axe', 'Axe', 'Bow', 'Gun', 'Mace', 'Mace', 'Polearm', 'Sword', 'Sword', '', 'Staff', '', '', 'Fist Weapon', '', 'Dagger', 'Thrown', '', 'Crossbow', 'Wand', 'Fishing Pole']
ARM = ['', 'Cloth', 'Leather', 'Mail', 'Plate']
CONS = {0: 'Consumable', 1: 'Potion', 2: 'Elixir', 3: 'Flask', 4: 'Scroll', 5: 'Food & Drink', 6: 'Item Enhancement', 7: 'Bandage', 8: 'Consumable'}
TRADE = {1: 'Parts', 2: 'Explosive', 3: 'Device', 4: 'Jewelcrafting material', 5: 'Cloth', 6: 'Leather', 7: 'Metal & Stone', 8: 'Cooking material', 9: 'Herb', 10: 'Elemental', 12: 'Enchanting material'}
itcols = ("entry,class,subclass,name,Quality,InventoryType,ItemLevel,RequiredLevel,RequiredSkill,RequiredSkillRank,requiredspell,RequiredReputationFaction,"
          "RequiredReputationRank,BuyPrice,BuyCount,bonding,armor,dmg_min1,dmg_max1,delay,ContainerSlots,DisenchantID,startquest,lockid,"
          + ','.join('stat_type%d,stat_value%d' % (i, i) for i in range(1, 11)) + ',' + ','.join('spellid_%d,spelltrigger_%d' % (i, i) for i in range(1, 6))
          + ',AllowableRace,holy_res,fire_res,nature_res,frost_res,shadow_res,arcane_res,SellPrice,GemProperties')
IC = {c: i for i, c in enumerate(itcols.split(','))}
for r in q("select %s from item_template" % itcols): IT[r[0]] = r
def I(e, c): return IT[e][IC[c]]
team = collections.defaultdict(set)
for it, v, neg in q("select SourceEntry,ConditionValue1,NegativeCondition from conditions where SourceTypeOrReferenceId in (1,4,10) and ConditionTypeOrReference=6"):
    team[it].add((1 if v == 469 else 2) if not neg else (2 if v == 469 else 1))
def iside(e):
    a = I(e, 'AllowableRace')
    if a > 0 and qside(a): return qside(a)
    return next(iter(team[e])) if len(team.get(e, ())) == 1 else 0
def ispells(e): return [(I(e, 'spellid_%d' % i), I(e, 'spelltrigger_%d' % i)) for i in range(1, 6) if I(e, 'spellid_%d' % i) > 0]
gemr = {r[0]: r for r in dl('GemProperties')[0]}; enr, ens = dl('SpellItemEnchantment'); ENC = {r[0]: dbc.s(ens, r[14]) for r in enr}
def iteminfo(e):
    c, sc, inv = I(e, 'class'), I(e, 'subclass'), I(e, 'InventoryType'); p = []
    if c == 2: p.append(((SLOT.get(inv, '') + ' ') if inv not in (15, 25, 26) else '') + (WPN[sc] if sc < len(WPN) else ''))
    elif c == 4: p.append((ARM[sc] + ' ' if 0 < sc < 5 and inv != 16 else '') + SLOT.get(inv, 'Armor'))
    elif c == 1: p.append('%d-slot Bag' % I(e, 'ContainerSlots'))
    elif c == 0: p.append(CONS.get(sc, 'Consumable'))
    elif c == 3: p.append('Gem')
    elif c == 7: p.append(TRADE.get(sc, 'Trade good'))
    elif c == 6: p.append('Ammunition')
    elif c == 16: p.append('Glyph')
    elif c == 11: p.append('Quiver')
    if c in (2, 4) and I(e, 'ItemLevel'): p.append('iLvl %d' % I(e, 'ItemLevel'))
    if I(e, 'RequiredLevel') > 1: p.append('Req lvl %d' % I(e, 'RequiredLevel'))
    st = []
    if c == 4 and I(e, 'armor'): st.append('%d Armor' % I(e, 'armor'))
    if c == 2 and I(e, 'delay'): st.append('%.1f DPS' % ((I(e, 'dmg_min1') + I(e, 'dmg_max1')) / 2 / I(e, 'delay') * 1000))
    for i in range(1, 11):
        v = I(e, 'stat_value%d' % i)
        if v: st.append('%+d %s' % (v, STATS.get(I(e, 'stat_type%d' % i), '?')))
    for k in ('fire', 'nature', 'frost', 'shadow', 'arcane'):
        v = I(e, k + '_res')
        if v: st.append('+%d %s Res' % (v, k.title()))
    if c == 3 and I(e, 'GemProperties') in gemr: st.append(ENC.get(gemr[I(e, 'GemProperties')][1], ''))
    eff = []
    for s, t in ispells(e):
        if t == 6: continue
        d = describe(s)
        if d: eff.append({1: 'Equip: ', 2: 'Hit: ', 0: 'Use: '}.get(t, '') + d)
    out = ' - '.join(x for x in (', '.join(x for x in p if x.strip()), ', '.join(x for x in st if x)) if x)
    if eff: out += ('. ' if out else '') + ' '.join(eff)
    return re.sub(r'\s+', ' ', out)[:420].strip()

# ---------------------------------------------------------------- recipes
sla = {r[0]: r for r in dl('SkillLineAbility')[0]}; slb = {r[0]: r for r in dl('SkillLineAbility', A.ipdbc)[0]}
for r in q("select ID,SkillLine,Spell,RaceMask,ClassMask,ExcludeRace,ExcludeClass,MinSkillLineRank,SupercededBySpell,AcquireMethod,TrivialSkillLineRankHigh,TrivialSkillLineRankLow,CharacterPoints_1,CharacterPoints_2 from skilllineability_dbc"): sla[r[0]] = slb[r[0]] = r
foc, focs = dl('SpellFocusObject'); FOC = {r[0]: dbc.s(focs, r[1]) for r in foc}
tot, tots = dl('TotemCategory'); TOT = {r[0]: dbc.s(tots, r[1]) for r in tot}
CREATE = {24, 157, 59, 66}; ENCH = {53, 54, 156}
R = {}
for r in slb.values():
    if r[1] not in PROF or r[2] not in S1: continue
    sp = S1[r[2]]; e = fx(sp)
    if not any(x[0] in CREATE | ENCH for x in e) or not sp[4] & 0x20: continue
    n = sname(r[2])
    if re.search(r'\b(zz|test|DND|UNUSED|OLD|DEBUG|PH)\b|^zz|\(old\)|QA', n, re.I if False else 0): continue
    o = sla.get(r[0], r)
    R[r[2]] = dict(id=r[2], prof=r[1], name=n, acq=r[9], minr=r[7], g=(r[11], r[10]), g0=(o[11], o[10]), src=[], items=[], spec=set(), learn=None)
print('candidate recipes', len(R))
def product(sp):
    for i, x in enumerate(fx(sp)):
        if x[0] in (24, 157) and x[1] in IT:
            b, d = bp(sp, i); return x[1], max(1, b + (1 if d else 0)), max(1, b + d)
    return None
for i, r in R.items():
    sp = S1[i]; r['prod'] = product(sp); r['reag'] = reag(sp)
    st = S0.get(i); r['reag0'] = reag(st) if st else r['reag']
    p0 = product(st) if st else r['prod']
    r['tools'] = ', '.join(x for x in [FOC.get(sp[18], '')] + [TOT.get(sp[k], '') for k in (222, 223)] + [IT[sp[k]][3] for k in (50, 51) if sp[k] in IT] if x)
    r['info'] = iteminfo(r['prod'][0]) if r['prod'] else describe(i)

# teaching spells: spell -> recipes learned
TEACH = collections.defaultdict(list)
for i, sp in list(S0.items()) + [(i, s) for i, s in S1.items() if i not in S0]:
    for x in fx(sp):
        if x[0] == 36 and x[3] in R: TEACH[i].append(x[3])
def taught(s): return [s] if s in R else TEACH.get(s, [])
RI = collections.defaultdict(set)   # item -> recipes
for e in IT:
    for s, t in ispells(e):
        if t == 6 and s in R: RI[e].add(s)
        elif t == 0 and s in TEACH: RI[e].update(TEACH[s])
SPECN = lambda s: sname(s) if s else ''

MATS = set()
for r in R.values(): MATS |= {x for x, _ in r['reag'] + r['reag0'] if x in IT}

# items obtained by using/combining another item (motes, shards, essences)
COMB = collections.defaultdict(list)
for e in IT:
    for s, t in ispells(e):
        sp = S1.get(s) or S0.get(s)
        if t != 0 or not sp or s in R: continue
        p = product(sp)
        if p and p[0] in MATS and p[0] != e:
            rg = reag(sp) or [(e, 1)]
            COMB[p[0]].append((', '.join('%dx %s' % (n, IT[x][3]) for x, n in rg if x in IT), [x for x, _ in rg if x in IT], p[1]))
for v in COMB.values():
    for _, xs, _ in v: MATS |= set(xs)

# ---------------------------------------------------------------- loot
def table(name, wide=False):
    d = collections.defaultdict(list)
    for r in q("select Entry,Item,Reference,Chance,QuestRequired,GroupId,MinCount,MaxCount from %s" % name): d[r[0]].append(r[1:])
    return d
REF = table('reference_loot_template'); memo = {}
def expand(tab, entry, st, depth=0):
    """-> {item: (probability, mean count, lo, hi)}"""
    if tab is REF and entry in memo: return memo[entry]
    rows = tab.get(entry, ()); grp = collections.defaultdict(list); out = {}
    for r in rows: grp[r[4]].append(r)
    def add(it, p, n, t):
        o = out.get(it)
        if o: t = (min(o[2], t[0]), max(o[3], t[1])); n = (o[1] * o[0] + n * p) / (o[0] + p or 1); p = 1 - (1 - o[0]) * (1 - p)
        out[it] = (p, n, *t)
    for g, rs in grp.items():
        zero = [r for r in rs if r[2] == 0]; left = max(0, 100 - sum(r[2] for r in rs))
        for it, ref, ch, qr, _, mn, mx in rs:
            if qr: continue
            p = min(1, (ch if ch else left / len(zero) if g else 100) / 100)
            if ref:
                if depth > 6: continue
                for i2, (p2, n2, lo, hi) in expand(REF, abs(ref), 10, depth + 1).items():
                    pp = 1 - (1 - p2) ** max(1, mx); add(i2, p * pp, n2, meet((lo, hi), ct(st, entry, abs(ref))))
            else: add(it, p, (mn + mx) / 2, ct(st, entry, it))
    if tab is REF: memo[entry] = out
    return out
WANT = MATS | set(RI)
# containers holding wanted items
IL = table('item_loot_template'); CONT = collections.defaultdict(list)
for e in IL:
    if e not in IT: continue
    for it, (p, n, lo, hi) in expand(IL, e, 5).items():
        if it in WANT and p > 0.0005: CONT[it].append((p, e, lo, hi))
CL = table('creature_loot_template'); SK = table('skinning_loot_template'); PP = table('pickpocketing_loot_template'); GL = table('gameobject_loot_template'); FL = table('fishing_loot_template')
bylid = collections.defaultdict(list); bysk = collections.defaultdict(list); bypp = collections.defaultdict(list)
for e, r in CT.items():
    if r[9]: bylid[r[9]].append(e)
    if r[10]: bysk[r[10]].append(e)
    if r[11]: bypp[r[11]].append(e)
MD = {1: ['', 'Heroic'], 2: ['', '25-player', '10-player Heroic', '25-player Heroic']}
def spawns(e):
    """(display creature, spawns, mode)"""
    if e in SP: return e, SP[e], ''
    if e in BASE:
        b, k = BASE[e]
        if b in SP:
            it = MAP[SP[b][0].map][0]; return b, SP[b], (MD.get(it, ['', '', '', '', ''])[k:k + 1] or [''])[0]
    return e, [], ''
DROP = collections.defaultdict(list)     # item -> (creature, p, n, lo, hi, kind)
for tab, by, st, kind in ((CL, bylid, 1, 'drop'), (SK, bysk, 11, 'skin'), (PP, bypp, 8, 'pick')):
    for lid, es in by.items():
        for it, (p, n, lo, hi) in expand(tab, lid, st).items():
            if it in WANT and p > 0:
                for e in es: DROP[it].append((e, p, n, lo, hi, kind))
lk, _ = dl('Lock'); LOCK = {r[0]: r for r in lk}
def gather(lock):
    r = LOCK.get(lock)
    if r:
        for i in range(8):
            if r[1 + i] == 2 and r[9 + i] in (1, 2, 3): return {1: 'Lockpicking', 2: 'Herbalism', 3: 'Mining'}[r[9 + i]], r[17 + i]
    return None, 0
OBJ = collections.defaultdict(list)
for e, g in GT.items():
    if g[1] in (3, 25) and g[4] and GS.get(e):
        for it, (p, n, lo, hi) in expand(GL, g[4], 4).items():
            if it in WANT and p > 0.0005: OBJ[it].append((e, p, n, lo, hi))
FISH = collections.defaultdict(list)
for z in FL:
    for it, (p, n, lo, hi) in expand(FL, z, 3).items():
        if it in WANT and p > 0.005: FISH[it].append((z, p, lo, hi))

# ---------------------------------------------------------------- shared NPC references
NPC = {}
def title(e): return CT[e][1] + (' <%s>' % CT[e][2] if CT[e][2] else '')
def lvl(e):
    a, b = CT[e][3], CT[e][4]; return ('%d' % a if a == b else '%d-%d' % (a, b)) + {1: ' Elite', 2: ' Rare Elite', 3: ' Boss', 4: ' Rare'}.get(CT[e][7], '')
def spanz(ss): return (min(s.t[0] for s in ss), max(s.t[1] for s in ss))
def npcref(e, mob=False, mode=''):
    k = (e, mob, mode)
    if k in NPC: return NPC[k]
    ss = SP.get(e, []); byz = collections.Counter(s.zone for s in ss); zs = []
    for z, n in byz.most_common(3):
        s = [x for x in ss if x.zone == z]; c = s[0].xy
        zs.append(zname(z) + (' (%.1f, %.1f)' % c if c and (not mob or n <= 3) else ''))
    if len(byz) > 3: zs.append('+%d more zones' % (len(byz) - 3))
    evs = {s.ev for s in ss}; ev = next(iter(evs)) if ss and len(evs) == 1 else None
    t = (CT[e][1] + ' (lvl %s%s)' % (lvl(e), ', ' + mode if mode else '') if mob else title(e)) + (' - ' + '; '.join(zs) if zs else '')
    if ev: t += ' [event: %s]' % ev
    lo, hi = spanz(ss) if ss else (0, ALL)
    NPC[k] = dict(id=len(NPC) + 1, f=0 if mob else side(e), lo=lo, hi=hi, t=t, cap=any(s.zone in CAP for s in ss)); return NPC[k]
CAP = {1519, 1537, 1657, 1637, 1638, 1497, 3557, 3487, 3703, 4395}

# ---------------------------------------------------------------- vendors, quests, trainers
ecr = {r[0]: r for r in dl('ItemExtendedCost')[0]}
def money(c):
    g, s, k = c // 10000, c // 100 % 100, c % 100
    return ' '.join(x for x in ('%dg' % g if g else '', '%ds' % s if s else '', '%dc' % k if k else '') if x) or 'free'
def ecost(i):
    r = ecr.get(i)
    if not r: return None
    p = []
    if r[1]: p.append('%d Honor' % r[1])
    if r[2]: p.append('%d Arena points' % r[2])
    p += ['%dx %s' % (r[9 + k], IT[r[4 + k]][3] if r[4 + k] in IT else 'item %d' % r[4 + k]) for k in range(5) if r[4 + k]]
    return ', '.join(p)
VEN = collections.defaultdict(list); vref = collections.defaultdict(list)
rows = [r + (None,) for r in q("select entry,item,maxcount,ExtendedCost from npc_vendor")]
g2e = dict(q("select guid,id from creature"))
rows += [(g2e[g], it, mc, ec, ev) for ev, g, it, mc, ec in q("select eventEntry,guid,item,maxcount,ExtendedCost from game_event_npc_vendor") if g in g2e]
vd = collections.defaultdict(list)
for r in rows: vd[r[0]].append(r)
def vitems(e, d=0):
    for r in vd.get(e, ()):
        if r[1] < 0 and d < 3: yield from vitems(-r[1], d + 1)
        else: yield r
for e in list(vd):
    if e not in SP or not (CT[e][6] & 0xF80 or e in FALL): continue
    for _, it, mc, ec, ev in vitems(e):
        if it in WANT: VEN[it].append((e, mc, ec, ev, ct(23, e, it)))
def vendor_src(it, cap=6):
    g = collections.defaultdict(list)
    rep = ''
    if I(it, 'RequiredReputationFaction'): rep = '%s: %s' % (FN.get(I(it, 'RequiredReputationFaction'), '?'), RANK[min(7, I(it, 'RequiredReputationRank'))])
    for e, mc, ec, ev, t in VEN.get(it, ()):
        cost = ecost(ec) if ec else None
        cost = cost or money(I(it, 'BuyPrice') // max(1, I(it, 'BuyCount')))
        note = ', '.join(x for x in (rep, 'limited stock' if mc else '', ('event: ' + evname(ev)) if ev and evname(ev) else '') if x)
        n = npcref(e); lo, hi = meet(t, (n['lo'], n['hi']))
        if lo <= hi: g[(cost, note, lo, hi)].append(n)
    out = []
    for (cost, note, lo, hi), ns in g.items():
        ns = sorted({n['id']: n for n in ns}.values(), key=lambda n: (not n['cap'], n['id'])); keep = []; cnt = collections.Counter()
        for n in ns:
            if cnt[n['f']] < cap: keep.append(n); cnt[n['f']] += 1
        out.append(dict(k='V', lo=lo, hi=hi, c=cost + ('; ' + note if note else ''), npc=[n['id'] for n in keep], more=len(ns) - len(keep)))
    return out
DIS = {r[0] for r in q("select entry from disables where sourceType=1")}
qst = collections.defaultdict(list)
for i, e in q("select quest,id from creature_queststarter"):
    if e in SP: qst[i].append(('c', e))
for i, e in q("select quest,id from gameobject_queststarter"):
    if e in GS: qst[i].append(('g', e))
for e in IT:
    if I(e, 'startquest'): qst[I(e, 'startquest')].append(('i', e))
ml = table('mail_loot_template')
QS = {}; QITEM = collections.defaultdict(list); QSP = collections.defaultdict(list)
qskill = dict(q("select ID,RequiredSkillPoints from quest_template_addon where RequiredSkillPoints>0"))
mailq = dict(q("select ID,RewardMailTemplateID from quest_template_addon where RewardMailTemplateID>0"))
for r in q("select ID,LogTitle,QuestLevel,MinLevel,AllowableRaces,RewardSpell,RewardDisplaySpell,RewardItem1,RewardItem2,RewardItem3,RewardItem4," + ','.join('RewardChoiceItemID%d' % i for i in range(1, 7)) + ",RequiredItemId1 from quest_template"):
    if r[0] in DIS or r[0] not in qst or not r[1] or r[1].startswith(('zz', '<', 'REUSE')) or 66000 <= r[0] < 66200: continue
    QS[r[0]] = r
    its = {x for x in r[7:17] if x}
    if r[0] in mailq: its |= set(expand(ml, mailq[r[0]], 6))
    for x in its & WANT: QITEM[x].append(r[0])
    for s in {r[5], r[6]}:
        for t in taught(s): QSP[t].append(r[0])
def quest_src(qids):
    out = []
    for i in qids:
        r = QS[i]; f = qside(r[4]); t = ct(19, 0, i); giver = None
        for k, e in qst[i]:
            if k == 'c': n = npcref(e); giver = giver or n
        if giver:
            t = meet(t, (giver['lo'], giver['hi'])); f = f or giver['f']; w = giver['t']
        else:
            k, e = qst[i][0]
            if k == 'g': s = GS[e]; t = meet(t, spanz(s)); w = GT[e][2] + ' - ' + zname(s[0].zone)
            else: w = 'item: ' + IT[e][3]
        if t[0] <= t[1]: out.append(dict(k='Q', f=f, lo=t[0], hi=t[1], t='"%s" (lvl %d) from %s' % (r[1], max(r[2], r[3], 1), w)))
    seen = {}
    for s in out: seen.setdefault((s['f'], s['lo'], s['hi'], s['t']), s)
    return sorted(seen.values(), key=lambda s: s['lo'])[:8]
TRN = {}; ctr = collections.defaultdict(list)
for e, t in q("select CreatureId,TrainerId from creature_default_trainer"):
    if e in SP and CT[e][6] & 0x10: ctr[t].append(e)
treq = {i: (t, r) for i, t, r in q("select Id,Type,Requirement from trainer")}
rt = collections.defaultdict(dict)
for t, s, c, rk, a1, lv in q("select TrainerId,SpellId,MoneyCost,ReqSkillRank,ReqAbility1,ReqLevel from trainer_spell"):
    if t in ctr:
        for i in taught(s): rt[i][t] = (rk, c, lv, a1)
def trainer_npcs(ts):
    """merge the NPC lists of a set of trainer tables into one shared list"""
    k = tuple(sorted(ts))
    if k not in TRN: TRN[k] = (len(TRN) + 1, [n['id'] for n in sorted({npcref(e)['id']: npcref(e) for t in k for e in ctr[t]}.values(), key=lambda n: (not n['cap'], n['id']))])
    return TRN[k][0]

# ---------------------------------------------------------------- source assembly
def pct(p):
    p *= 100
    return '%d%%' % round(p) if p >= 10 else '%.1f%%' % p if p >= 1 else '%.2g%%' % p
def zonelines(kind, recs, top=6, fmt=None):
    """recs: (label, zone, weight, p, lo, hi, ev) -> one X source per (tier window, event), top zones by weight"""
    g = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, collections.Counter(), {}]))
    for lab, z, w, p, lo, hi, ev in recs:
        b = g[(lo, hi, ev)][z]; b[0] += w; b[1][lab] += w; b[2][lab] = max(b[2].get(lab, 0), p)
    out = []
    for (lo, hi, ev), zs in sorted(g.items(), key=lambda x: (x[0][0], x[0][1], x[0][2] or '')):
        o = sorted(zs.items(), key=lambda x: -x[1][0])
        for z, (w, c, ps) in o[:top]:
            labs = [('%s, %s' % (l[:-1], pct(ps[l])) + ')' if l.endswith(')') else '%s (%s)' % (l, pct(ps[l]))) if kind not in ('H', 'M') else l for l, _ in c.most_common(3)]
            out.append((w, dict(k=kind, p=max(ps.values()), f=0, lo=lo, hi=hi, t=zname(z) + ': ' + ', '.join(labs) + (' [event: %s]' % ev if ev else ''))))
    return out
def drops(it, isrecipe):
    ds = collections.defaultdict(list); out = []
    for e, p, n, lo, hi, kind in DROP.get(it, ()):
        if kind == 'skin': tf = CT[e][8]; kind = 'herb' if tf & 0x100 else 'mine' if tf & 0x200 else 'engi' if tf & 0x8000 or CT[e][16] == 13 else 'skin'
        ds[kind].append((e, p, n, lo, hi))
    for kind, l in ds.items():
        mobs = {}
        for e, p, n, lo, hi in l:
            b, ss, mode = spawns(e)
            if not ss: continue
            t = meet((lo, hi), spanz(ss))
            if t[0] > t[1]: continue
            mobs[(b, mode)] = (p, n, lo, hi, ss)
        if isrecipe:
            by = collections.defaultdict(list)
            for (b, mode), v in mobs.items(): by[b].append((mode, v))
            mobs = {(b, '/'.join(m for m, _ in l) if all(m for m, _ in l) else ''): max((v for _, v in l), key=lambda v: v[0]) for b, l in by.items()}
        if isrecipe and kind == 'drop':
            if len(mobs) > 12:
                for a, b2 in ((0, 7), (8, 12), (13, ALL)):
                    m = [(k, v) for k, v in mobs.items() if a <= max(v[2], min(s.t[0] for s in v[4])) <= b2]
                    if not m: continue
                    ps = sorted(v[0] for _, v in m); L = [CT[k[0]][3] for k, _ in m] ; H = [CT[k[0]][4] for k, _ in m]
                    best = sorted(m, key=lambda kv: -kv[1][0])[:3]
                    lo = min(meet((v[2], v[3]), spanz(v[4]))[0] for _, v in m)
                    out.append(dict(k='W', f=0, lo=lo, hi=ALL, t='Mobs lvl %s in %s (about %s each); best: %s' % ('%d-%d' % (min(L), max(H)) if min(L) != max(H) else max(H), {0: 'Azeroth', 8: 'Outland', 13: 'Northrend'}[a], pct(ps[len(ps) // 2]), ', '.join('%s (%s)' % (CT[k[0]][1], pct(v[0])) for k, v in best))))
            else:
                for (b, mode), (p, n, lo, hi, ss) in sorted(mobs.items(), key=lambda kv: -kv[1][0])[:8]:
                    r = npcref(b, True, mode); t = meet((lo, hi), (r['lo'], r['hi']))
                    out.append(dict(k='D', lo=t[0], hi=t[1], c=pct(p), npc=[r['id']], more=0))
        else:
            recs = []
            for (b, mode), (p, n, lo, hi, ss) in mobs.items():
                lab = '%s (lvl %s%s)' % (CT[b][1], lvl(b), ', ' + mode if mode else '')
                for s in ss:
                    t = meet((lo, hi), s.t)
                    if t[0] <= t[1]: recs.append((lab, s.zone, p * n, p, *t, s.ev))
            kk = {'drop': 'D', 'skin': 'S', 'pick': 'P', 'herb': 'H', 'mine': 'M', 'engi': 'G'}[kind]
            if recs:
                z = zonelines(kk, recs, 5 if kind != 'pick' else 2); best = max(w for w, _ in z)
                best0 = {}
                for w, s in z: best0[s['lo']] = max(best0.get(s['lo'], 0), w)
                out += [s for w, s in z if w > best0[s['lo']] * 0.08]
    return out
def objects(it):
    g = collections.defaultdict(list)
    for e, p, n, lo, hi in OBJ.get(it, ()):
        sk, rk = gather(GT[e][3]); kind = 'F' if GT[e][1] == 25 else {'Herbalism': 'H', 'Mining': 'M'}.get(sk, 'O')
        lab = GT[e][2] + (' [%s %d]' % (sk, rk) if sk and rk > 1 and kind != 'F' else '')
        for s in GS[e]:
            t = meet((lo, hi), s.t)
            if t[0] <= t[1]: g[kind].append((lab, s.zone, p * n, p, *t, s.ev))
    out = []
    for kind, recs in g.items(): out += [s for _, s in zonelines(kind, recs, 6 if kind in 'HMF' else 4)]
    return out
def fishing(it):
    g = collections.defaultdict(list)
    for z, p, lo, hi in FISH.get(it, ()):
        if z not in AREA: continue
        a = z
        while AREA[a][0]: a = AREA[a][0]
        m = next((r[1] for r in ar if r[0] == z), 0); base = {0: 0, 1: 8, 2: 13}.get(MAP.get(m, (0, '', 0))[2], 0)
        if a in STARTZONES: base = 0
        if a == 4080: base = 12
        nm = AREA[z][1] + (' (%s)' % AREA[a][1] if a != z else '')
        g[(max(lo, base, MAPT.get(m, 0)), hi)].append((p, nm))
    return [dict(k='F', f=0, lo=lo, hi=hi, t='Open water: ' + ', '.join('%s %s' % (n, pct(p)) for p, n in sorted(v, reverse=True)[:6])) for (lo, hi), v in g.items()]
QN = ['Poor', 'Common', 'Uncommon', 'Rare', 'Epic', 'Legendary']
DE = table('disenchant_loot_template'); degrp = collections.defaultdict(list)
for e in IT:
    if I(e, 'DisenchantID') > 0: degrp[I(e, 'DisenchantID')].append(e)
DEI = collections.defaultdict(lambda: collections.defaultdict(list))
for d, es in degrp.items():
    for it, (p, n, lo, hi) in expand(DE, d, 0).items():
        if it in MATS:
            for c, nm in ((2, 'weapons'), (4, 'armor')):
                l = [I(e, 'ItemLevel') for e in es if I(e, 'class') == c]
                if l: DEI[it][(I(es[0], 'Quality'), nm)].append((min(l), max(l), p))
PRO = collections.defaultdict(list)
for tn, nm in (('prospecting_loot_template', 'Prospect'), ('milling_loot_template', 'Mill')):
    tb = table(tn)
    for e in tb:
        if e in IT:
            for it, (p, n, lo, hi) in expand(tb, e, 0).items():
                if it in MATS and p > 0.01: PRO[it].append((p, '%s 5x %s (%s)' % (nm, IT[e][3], pct(p))))
def itemtier(e): return 13 if e > 33400 and I(e, 'ItemLevel') > 65 else 0
def misc(it):
    out = []
    for p, e, lo, hi in sorted(CONT.get(it, ()), reverse=True)[:4]: out.append(dict(k='C', f=0, lo=lo, hi=hi, t='Inside %s (%s)' % (IT[e][3], pct(p))))
    return out
CRAFT = {}
def matsrc(it):
    out = [s for s in objects(it)] + vendor_src(it, 4) + drops(it, False) + fishing(it)
    if it in DEI:
        for (ql, nm), v in sorted(DEI[it].items()):
            v = [x for x in v if x[2] >= .02]
            if v: out.append(dict(k='E', f=0, lo=0, hi=ALL, t='%s %s, iLvl %d-%d (%s)' % (QN[ql], nm, min(x[0] for x in v), max(x[1] for x in v), pct(max(x[2] for x in v)))))
    for p, t in sorted(PRO.get(it, ()), reverse=True)[:5]: out.append(dict(k='R', f=0, lo=0, hi=ALL, t=t))
    for t, xs, n in COMB.get(it, ())[:3]: out.append(dict(k='B', f=0, lo=0, hi=ALL, t='Use / combine ' + t))
    cr = [r for r in R.values() if r['prod'] and r['prod'][0] == it and r['src']]
    for r in sorted(cr, key=lambda r: ('Transmute' in r['name'], r['learn'] or 0))[:3]:
        out.append(dict(k='A', f=0, lo=min(s['lo'] for s in r['src']), hi=ALL, t='%s: %s (%d)' % (PROF[r['prof']], r['name'], r['learn'] or 1)))
    out += quest_src(QITEM.get(it, ()))[:3] + misc(it)
    # drop noise: incidental drops when a dedicated source exists for that tier
    hide = I(it, 'class') == 7 and I(it, 'subclass') == 6 or not any(s['k'] == 'D' and s['p'] >= .15 for s in out)   # cloth from sheep: drops come first
    def main(s): return s['k'] in 'HMREG' or s['k'] == 'S' and hide and s['p'] >= .15 or s['k'] == 'V' and 'limited' not in s['c'] or s['k'] in 'DF' and s.get('p', 0) >= .15
    lows = [s['lo'] for s in out if main(s) and s['k'] not in 'DF' and s['hi'] == ALL]
    top = max([s['p'] for s in out if s.get('p')] or [0])
    def keep(s):
        p = s.get('p')
        if main(s) or p is None and s['k'] != 'C': return True
        if any(l <= s['lo'] for l in lows): return p is not None and p >= .20 and s['k'] not in 'CP'
        return p is None or p >= top * .05
    out = [s for s in out if keep(s)]
    out.sort(key=lambda s: ('HMGFVSDOEBRAQPC'.index(s['k']) if main(s) or s['k'] not in 'VSDO' else 20, s['lo']) if s['k'] in 'HMGFVSDOEBRAQPC' else (30, 0))
    good = any(s['k'] in 'HMVSFO' for s in out) or any(p >= .15 for e, p, *_ in DROP.get(it, ()) if e in SP)
    for r in cr:
        if 'Transmute' in r['name'] or it in dict(r['reag']): continue
        if r['prof'] == 186 or r['name'].startswith('Bolt of') or not good:
            CRAFT[it] = r['id']; break
    return out

for i, r in R.items():
    srcs = []
    # trainers
    g = collections.defaultdict(list)
    for t, v in rt.get(i, {}).items(): g[v].append(t)
    for (rk, c, lv, a1), ts in sorted(g.items()):
        ids = trainer_npcs(ts); ns = [n for n in NPC.values() if n['id'] in set(TRN[tuple(sorted(ts))][1])]
        if not ns: continue
        lo, hi = min(n['lo'] for n in ns), max(n['hi'] for n in ns); sp = treq[ts[0]]
        if a1 and a1 not in R and sname(a1) not in PROF.values(): r['spec'].add(sname(a1))
        srcs.append(dict(k='T', lo=lo, hi=hi, tr=ids, c=money(c) + (', lvl %d' % lv if lv > 1 else ''), rk=rk))
    for it in [e for e, s in RI.items() if i in s]:
        ss = vendor_src(it) + drops(it, True) + objects(it) + fishing(it) + quest_src(QITEM.get(it, ())) + misc(it)
        if not ss: continue
        for s in ss:
            s['it'] = it
            if iside(it): s['f'] = iside(it)
        mg = {}; ss2 = []
        for s in ss:                                             # merge equal drop lines
            k = (s['lo'], s['hi'], s.get('f'), s.get('c'))
            if s['k'] == 'D' and s.get('npc') and k in mg: mg[k]['npc'] += s['npc']
            else:
                ss2.append(s)
                if s['k'] == 'D' and s.get('npc'): mg[k] = s
        r['items'].append(it); srcs += ss2
        if I(it, 'requiredspell') and I(it, 'requiredspell') not in R: r['spec'].add(sname(I(it, 'requiredspell')))
    for it in [e for e, s in RI.items() if i in s]:            # schematics crafted by another recipe
        for o in R.values():
            if o['prod'] and o['prod'][0] == it: srcs.append(dict(k='A', f=0, lo=0, hi=ALL, it=it, t='%s: %s' % (PROF[o['prof']], o['name']))); r['items'].append(it)
    srcs += quest_src(QSP.get(i, ()))
    r['src'] = srcs
disc = collections.defaultdict(list)
for s, rq, sk, ch in q("select spellId,reqSpell,reqSkillValue,chance from skill_discovery_template"):
    if s in R: disc[s].append((rq, sk, ch))
for s, l in disc.items():
    sk = max(x[1] for x in l); via = sorted({sname(x[0]) for x in l if x[0]})
    t = 'Random discovery ' + ('when using ' + ', '.join(via[:3]) + (' (+%d more)' % (len(via) - 3) if len(via) > 3 else '') if via else 'when crafting in this profession') + (' (skill %d+)' % sk if sk else '')
    lo = 13 if R[s]['prof'] == 773 and sk > 300 or (R[s]['g'][0] or 0) > 375 or sk > 375 else 8 if s in S0 and ((R[s]['g'][0] or 0) > 300 or sk >= 300) else 0
    R[s]['src'].append(dict(k='I', f=0, lo=lo, hi=ALL, t=t)); R[s]['disc'] = sk
# NPCs / objects teaching through SmartAI gossip
SAIREQ = {}
for g, o, t, v, v2 in q("select SourceGroup,SourceEntry,ConditionTypeOrReference,ConditionValue1,ConditionValue2 from conditions where SourceTypeOrReferenceId=15 and ConditionTypeOrReference in (7,17,25) and NegativeCondition=0"):
    SAIREQ.setdefault((g, o), []).append((t, v, v2))
ACH = {1288: 'Northrend Dungeonmaster', 41: 'Loremaster of Northrend', 1360: 'Loremaster of Northrend'}
for e, st, sp, menu, opt in q("select entryorguid,source_type,action_param1,event_param1,event_param2 from smart_scripts where action_type in (11,85,86,134) and source_type in (0,1) and entryorguid>0"):
    for i in taught(sp) if sp not in R else []:
        if st == 0 and e in SP: n = npcref(e); f, lo, hi, w = n['f'], n['lo'], n['hi'], n['t']
        elif st == 1 and e in GS: (lo, hi), f = spanz(GS[e]), 0; w = GT[e][2] + ' - ' + zname(GS[e][0].zone)
        else: continue
        rq = SAIREQ.get((menu, opt), []); sk = max([v2 for t, v, v2 in rq if t == 7] or [0]); note = []
        if sk: note.append('skill %d' % sk); R[i]['rk'] = sk
        note += sorted({'achievement ' + ACH.get(v, str(v)) for t, v, _ in rq if t == 17})
        for t, v, _ in rq:
            if t == 25 and sname(v): R[i]['spec'].add(sname(v))
        if i in (22813, 22815): note.append('after quest The Gordok Ogre Suit')
        R[i]['src'].append(dict(k='N', f=f, lo=lo, hi=hi, t=w + (' (%s)' % ', '.join(note) if note else '')))
if 14891 in R and 9037 in SP:
    n = npcref(9037); R[14891]['rk'] = 230
    R[14891]['src'].append(dict(k='N', f=0, lo=n['lo'], hi=n['hi'], t=n['t'] + ' (Mining 230, after paying his tribute)'))
# Omarion (Naxx40) teaches by script
om = open(A.omarion).read()
for m in re.finditer(r'\bLEARN_(\w+)\s*=\s*(\d+)', om):
    for i in taught(int(m.group(2))):
        n = npcref(16365); R[i]['src'].append(dict(k='N', f=0, lo=6, hi=12, t=n['t'] + ' (Argent Dawn: Revered or Exalted, skill 300)')); R[i]['rk'] = 300
for i, r in R.items():
    if r['acq'] in (1, 2) and not r['src']: r['src'].append(dict(k='L', f=0, lo=0, hi=ALL, t='Learned automatically' + (' at skill %d' % r['minr'] if r['minr'] > 1 else ' with the profession')))
    c = [s['rk'] for s in r['src'] if s.get('rk')] + [I(it, 'RequiredSkillRank') for it in r['items'] if I(it, 'RequiredSkillRank')] + ([r['rk']] if r.get('rk') else [])
    if r.get('disc') and not c: c = [r['disc']]
    if not c: c = [qskill[x] for x in QSP.get(i, ()) if x in qskill]
    # nothing in the DB states the skill: estimate it from the yellow threshold and flag it
    r['est'] = not c and r['g'][0] > 25 and not any(s['k'] == 'L' for s in r['src'])
    r['learn'] = min(c) if c else max(1, r['g'][0] - 15) if r['est'] else max(1, r['minr'])
    # skill above 300 / 375 needs the Outland / Northrend ranks, which live behind tiers 8 / 13
    lo = 13 if r['learn'] > 375 else 8 if r['learn'] > 300 else 0
    for s in r['src']: s['lo'] = max(s['lo'], lo)
    r['src'] = [s for s in r['src'] if s['lo'] <= s['hi']]
M = {it: matsrc(it) for it in sorted(MATS)}

# ---------------------------------------------------------------- Lua output
def L(v):
    if v is None: return 'nil'
    if isinstance(v, (int, float)): return '%d' % v
    return '"' + str(v).replace('\\', '\\\\').replace('"', '\\"').replace('\n', ' ') + '"'
def src(s):
    p = ['k=' + L(s['k'])]
    if s.get('f'): p.append('f=%d' % s['f'])
    if s['lo']: p.append('lo=%d' % s['lo'])
    if s['hi'] != ALL: p.append('hi=%d' % s['hi'])
    if s.get('it'): p.append('it=%d' % s['it'])
    if s.get('c'): p.append('c=' + L(s['c']))
    if s.get('tr'): p.append('tr=%d' % s['tr'])
    if s.get('rk'): p.append('rk=%d' % s['rk'])
    if s.get('npc'): p.append('n={%s}' % ','.join(map(str, s['npc'])))
    if s.get('more'): p.append('more=%d' % s['more'])
    if s.get('t'): p.append('t=' + L(s['t']))
    return '{' + ','.join(p) + '}'
rg = lambda l: '{' + ','.join('%d,%d' % x for x in l) + '}'
os.makedirs(A.out, exist_ok=True)
used = set(MATS)
HDR = '-- Generated by tools/ledger/build_db.py from AzerothCore + mod-individual-progression. Do not edit.\nlocal D = ProfessionLedgerDB_Static\n'
for sk, pn in PROF.items():
    with open(os.path.join(A.out, pn.replace(' ', '') + '.lua'), 'w') as f:
        f.write(HDR + 'local R = {}\nD.recipes[%d] = R\n' % sk)
        for r in sorted((r for r in R.values() if r['prof'] == sk), key=lambda r: (r['learn'], r['name'])):
            p = ['n=' + L(r['name']), 's=%d' % r['learn'], 'y=%d' % r['g'][0], 'g=%d' % r['g'][1]]
            if r['est']: p.append('e=1')
            if r['prod']:
                p.append('i=%d' % r['prod'][0]); used.add(r['prod'][0])
                if r['prod'][2] > 1: p.append('c=%d' % r['prod'][1]); p.append('x=%d' % r['prod'][2])
            p.append('m=' + rg(r['reag0']))
            if r['reag'] != r['reag0']: p.append('p=' + rg(r['reag']))
            if r['tools']: p.append('t=' + L(r['tools']))
            if r['spec']: p.append('sp=' + L(', '.join(sorted(r['spec']))))
            if r['info']: p.append('d=' + L(r['info']))
            used |= set(r['items'])
            f.write('R[%d]={%s,src={%s}}\n' % (r['id'], ','.join(p), ','.join(src(s) for s in r['src'])))
with open(os.path.join(A.out, 'Shared.lua'), 'w') as f:
    f.write('-- Generated by tools/ledger/build_db.py from AzerothCore + mod-individual-progression. Do not edit.\nProfessionLedgerDB_Static = { recipes = {}, npc = {}, trainers = {}, items = {}, craft = {} }\nlocal D = ProfessionLedgerDB_Static\nlocal N, T, I, C = D.npc, D.trainers, D.items, D.craft\n')
    for n in sorted(NPC.values(), key=lambda n: n['id']):
        f.write('N[%d]={%s}\n' % (n['id'], ','.join(x for x in ('f=%d' % n['f'] if n['f'] else '', 'lo=%d' % n['lo'] if n['lo'] else '', 'hi=%d' % n['hi'] if n['hi'] != ALL else '', 't=' + L(n['t'])) if x)))
    for i, ns in TRN.values(): f.write('T[%d]={%s}\n' % (i, ','.join(map(str, ns))))
    for e in sorted(used): f.write('I[%d]={%s,%d,%d}\n' % (e, L(IT[e][3]), I(e, 'Quality'), I(e, 'bonding')))
    for it, r in sorted(CRAFT.items()):
        r = R[r]; f.write('C[%d]={c=%d,m=%s%s}\n' % (it, r['prod'][1], rg(r['reag0']), ',p=' + rg(r['reag']) if r['reag'] != r['reag0'] else ''))
with open(os.path.join(A.out, 'Materials.lua'), 'w') as f:
    f.write(HDR + 'local M = {}\nD.materials = M\n')
    for it, ss in M.items(): f.write('M[%d]={%s}\n' % (it, ','.join(src(s) for s in ss)))
for sk, pn in PROF.items():
    l = [r for r in R.values() if r['prof'] == sk]; print('%-15s %4d recipes, %3d without source, %3d patched reagents' % (pn, len(l), sum(not r['src'] for r in l), sum(r['reag'] != r['reag0'] for r in l)))
print('materials', len(M), 'without source', [(k, IT[k][3]) for k, v in M.items() if not v])
print('missing', {PROF[k]: [r['name'] for r in R.values() if r['prof'] == k and not r['src']][:60] for k in PROF})
