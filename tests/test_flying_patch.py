"""Checks tools/flying/make_client_patch.py with a made-up AreaTable.dbc, and reads the archive back with separate code."""
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
sys.path.insert(0, str(root / "tools/flying"))
import make_client_patch as tool

count = 0


def ok(value, text):
    global count
    count += 1
    assert value, text
    print(f"ok {count} {text}")


def decrypt(data, key):
    out, two = [], 0xEEEEEEEE
    for value in struct.unpack(f"<{len(data) // 4}I", data):
        two = (two + tool.TABLE[0x400 + (key & 0xFF)]) & 0xFFFFFFFF
        plain = value ^ (key + two) & 0xFFFFFFFF
        key = ((~key << 21) + 0x11111111 | key >> 11) & 0xFFFFFFFF
        two = (plain + two + (two << 5) + 3) & 0xFFFFFFFF
        out.append(plain)
    return out


def read(data, name):
    magic, head, size, version, shift, hashes, blocks, slots, number = struct.unpack_from("<4s2I2H4I", data)
    assert (magic, head, size, version) == (b"MPQ\x1a", 32, len(data), 0)
    table = decrypt(data[hashes:hashes + slots * 16], 0xC3AF3770)       # the format's fixed keys
    block = decrypt(data[blocks:blocks + number * 16], 0xEC83B3A3)
    for i in range(slots):
        at = (tool.digest(name, 0) + i) % slots
        if table[at * 4:at * 4 + 2] == [tool.digest(name, 1), tool.digest(name, 2)]:
            start, _, length, flags = block[table[at * 4 + 3] * 4:][:4]
            assert flags == 0x80000000
            return data[start:start + length]


ok(tool.digest("(hash table)", 3) == 0xC3AF3770 and tool.digest("(block table)", 3) == 0xEC83B3A3, "scrambling matches the known keys of the format")
areas = [(12, 0, 0x40), (17, 1, 0x40), (1519, 0, 0x200138), (3430, 530, 0x40), (3483, 530, 0x4440), (65, 571, 0x4444), (99, 0, 0x4440)]
rows = b"".join(struct.pack("<36I", a, m, 0, 0, f, *[7] * 31) for a, m, f in areas)
source = struct.pack("<4s4I", b"WDBC", len(areas), 36, 144, 6) + rows + b"\0Name\0"
with tempfile.TemporaryDirectory() as folder:
    dbc, out = Path(folder) / "AreaTable.dbc", Path(folder) / "patch-enUS-4.MPQ"
    dbc.write_bytes(source)
    run = lambda *a: subprocess.run([sys.executable, root / "tools/flying/make_client_patch.py", *map(str, a)], capture_output=True, text=True)
    done = run(dbc, "--out", out)
    ok(done.returncode == 0 and "3 areas" in done.stdout, "makes the patch: " + done.stdout.strip().split(": ")[-1])
    ok(dbc.read_bytes() == source, "leaves the original alone")
    new = read(out.read_bytes(), "DBFilesClient\\AreaTable.dbc")
    flags = [struct.unpack_from("<I", new, 20 + i * 144 + 16)[0] for i in range(len(areas))]
    ok(flags == [0x4440, 0x4440, 0x204538, 0x40, 0x4440, 0x4444, 0x4440], "opens both old continents, and nothing on the other maps")
    ok(len(new) == len(source) and all(a == b for i, (a, b) in enumerate(zip(new, source)) if i < 20 or (i - 20) % 144 not in range(16, 20) or i >= 20 + len(rows)), "changes nothing else")
    ok(read(out.read_bytes(), "(listfile)") == b"DBFilesClient\\AreaTable.dbc\r\n", "has a list of its files")
    ok("already there" in run(dbc, "--out", out).stderr, "does not overwrite a patch")
    dbc.write_bytes(b"WDBC" + b"\0" * 40)
    ok("not the AreaTable.dbc" in run(dbc, "--out", Path(folder) / "b.MPQ").stderr, "refuses another file")
print("ALL PASS")
