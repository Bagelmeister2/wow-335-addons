"""Checks tools/rares/make_map_data.py with a made-up WorldMapArea.dbc, then the pins drawn from it."""
import struct, subprocess, sys, tempfile
from pathlib import Path
root = Path(__file__).resolve().parents[1]; tool = root / "tools/rares/make_map_data.py"
def dbc(rows):
    text = b"\0"; body = b""
    for i, (area, zone, name, *edges) in enumerate(rows, 1):
        body += struct.pack("<4i4f3i", i, area, zone, len(text), *edges, -1, 0, 0); text += name.encode() + b"\0"
    return struct.pack("<4s4I", b"WDBC", len(rows), 11, 44, len(text)) + body + text
with tempfile.TemporaryDirectory() as t:
    src, out = Path(t) / "WorldMapArea.dbc", Path(t) / "Maps.lua"
    run = lambda: subprocess.run([sys.executable, str(tool), str(src), "--out", str(out)], capture_output=True, text=True)
    good = dbc([(1, 0, "Kalimdor", 17000., -19000., 12000., -11000.), (1, 14, "Durotar", -1960., -7250., 1800., -1720.), (0, 12, "Elwynn", 1535., -1935., -7939., -10254.)])
    src.write_bytes(good); r = run(); assert r.returncode == 0 and "2 zone maps" in r.stdout, r
    print("ok 0 reads the zone maps in WorldMapArea.dbc"); lua = subprocess.run(["lua5.1", str(root / "tests/rarefinder.lua"), str(root), str(out)], capture_output=True, text=True); print("\n".join(l for l in lua.stdout.splitlines())); assert lua.returncode == 0, lua.stderr
    src.write_bytes(dbc([(571, 4395, "Dalaran", 0., 0., 0., 0.), (571, 206, "UtgardeKeep", 0., 0., 0., 0.)])); r = run(); text = out.read_text(); assert r.returncode == 0 and '["Dalaran"] = { 571, 1052.51, 222.49, 6066.67, 5513.33 }' in text and "Utgarde" not in text, text; print("ok 9 Dalaran keeps its edges, although the table leaves them empty")
    for number, (name, bad) in enumerate((("a cut-off file", good[:-9]), ("another file", b"nope" + good), ("the wrong table", good[:8] + struct.pack("<I", 10) + good[12:])), 10):
        out.unlink(missing_ok=True); src.write_bytes(bad); r = run(); assert r.returncode and not out.exists(), name; print("ok", number, "refuses", name)
