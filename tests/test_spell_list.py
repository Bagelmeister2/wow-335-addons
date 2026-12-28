"""Checks the spell list tool with a made-up Spell.dbc."""
import struct, subprocess, sys, tempfile
from pathlib import Path
from openpyxl import load_workbook
tool = Path(__file__).parent.parent / "tools/spells/make_spell_list.py"
strings, offsets = bytearray(b"\0"), {}
def s(t):
    if t and t not in offsets: offsets[t] = len(strings); strings.extend(t.encode() + b"\0")
    return offsets.get(t, 0)
def spell(i, name, rank="", locale=0, **f):
    r = [0] * 234; r[0] = i; r[136 + locale] = s(name); r[153 + locale] = s(rank)
    for k, v in f.items(): r[int(k[1:])] = v
    return struct.pack("<234i", *r)
rows = [spell(11, "Sample Bolt", "Rank 2", _39=12, _208=3, _225=4), spell(12, "Glace d'essai", locale=2, _4=0x40, _225=16 | 32, _208=15),
        spell(13, "Make Widget", _72=24, _108=777, _41=-2, _225=1), spell(14, "Old Thing (DND)"), spell(15, ""), spell(16, "=Odd")]
def dbc(rows, fields=234): return b"WDBC" + struct.pack("<4I", len(rows), fields, fields * 4, len(strings)) + b"".join(rows) + bytes(strings)
def run(*a): return subprocess.run([sys.executable, str(tool), *map(str, a)], capture_output=True, text=True)
with tempfile.TemporaryDirectory() as d:
    d = Path(d); (d / "Spell.dbc").write_bytes(dbc(rows)); p = run(d / "Spell.dbc", "--out", d / "o.xlsx"); assert p.returncode == 0, p.stderr
    wb = load_workbook(d / "o.xlsx"); got = {r[0]: r for r in wb["Spells"].iter_rows(min_row=2, values_only=True)}
    assert got[11] == (11, "Sample Bolt", "Rank 2", 12, "Mage", "Fire", "Mana", "Active", None)
    assert got[12][1] == "Glace d'essai" and got[12][4:8] == ("Death Knight", "Frost, Shadow", "Mana", "Passive")
    assert got[13][6] == "Health" and got[13][8] == 777 and wb["Spells"]["B2"].data_type == "s"
    assert {r[0] for r in wb["Test and unused"].iter_rows(min_row=2, values_only=True)} == {14, 15}
    for bad, why in ((b"nope", "not a DBC"), (dbc(rows, 200), "columns"), (dbc(rows)[:-5], "incomplete")):
        (d / "bad").write_bytes(bad); p = run(d / "bad", "--out", d / "x.xlsx"); assert p.returncode and why in p.stderr, (why, p.stderr)
print("ALL PASS")
