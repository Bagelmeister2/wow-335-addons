"""Makes the client patch that lets flying mounts be used in Kalimdor and the Eastern Kingdoms.

    python make_client_patch.py path/to/dbc/AreaTable.dbc
    python make_client_patch.py path/to/dbc/AreaTable.dbc --out patch-enUS-5.MPQ

AreaTable.dbc is in the "dbc" folder of the server's data directory. It is only read.
The patch holds one file, the same table with every area of both continents marked as
flyable. It needs nothing but Python 3.8 or later.
"""
import argparse
import struct
import sys
from pathlib import Path

INSIDE = "DBFilesClient\\AreaTable.dbc"
COLUMNS, MAP, FLAGS = 36, 1, 4
OLD_WORLD = (0, 1)
FLYABLE = 0x400 | 0x4000        # both marks are on the areas of Outland


def open_areas(data):
    """The table with the marks added, and how many areas changed."""
    magic, rows, columns, size, strings = struct.unpack_from("<4s4I", data)
    if magic != b"WDBC" or columns != COLUMNS or size != COLUMNS * 4 or len(data) != 20 + rows * size + strings:
        sys.exit("This is not the AreaTable.dbc of game version 3.3.5a.")
    out, changed = bytearray(data), 0
    for row in range(rows):
        at = 20 + row * size
        area_map, flags = struct.unpack_from("<I", data, at + MAP * 4)[0], struct.unpack_from("<I", data, at + FLAGS * 4)[0]
        if area_map in OLD_WORLD and flags & FLYABLE != FLYABLE:
            struct.pack_into("<I", out, at + FLAGS * 4, flags | FLYABLE)
            changed += 1
    return bytes(out), changed


# The archive format of the game: a header, the files, then two scrambled tables.
def scramble_table():
    table, seed = [0] * 1280, 0x00100001
    for i in range(256):
        for j in range(5):
            seed = (seed * 125 + 3) % 0x2AAAAB
            high = (seed & 0xFFFF) << 16
            seed = (seed * 125 + 3) % 0x2AAAAB
            table[i + j * 256] = high | seed & 0xFFFF
    return table


TABLE = scramble_table()


def digest(text, kind):
    """kind: 0 place in the table, 1 and 2 check values, 3 key"""
    one, two = 0x7FED7FED, 0xEEEEEEEE
    for char in text.upper().encode("latin-1"):
        one = TABLE[kind * 256 + char] ^ (one + two) & 0xFFFFFFFF
        two = (char + one + two + (two << 5) + 3) & 0xFFFFFFFF
    return one


def encrypt(data, key):
    out, two = [], 0xEEEEEEEE
    for value in struct.unpack(f"<{len(data) // 4}I", data):
        two = (two + TABLE[0x400 + (key & 0xFF)]) & 0xFFFFFFFF
        out.append(value ^ (key + two) & 0xFFFFFFFF)
        key = ((~key << 21) + 0x11111111 | key >> 11) & 0xFFFFFFFF
        two = (value + two + (two << 5) + 3) & 0xFFFFFFFF
    return struct.pack(f"<{len(out)}I", *out)


def archive(files):
    slots = 16
    places, blocks, body = [struct.pack("<4I", 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF)] * slots, [], b""
    for number, (name, data) in enumerate(files):
        blocks.append(struct.pack("<4I", 32 + len(body), len(data), len(data), 0x80000000))     # stored as it is
        body += data
        at = digest(name, 0) % slots
        while places[at][12:] != b"\xff\xff\xff\xff":
            at = (at + 1) % slots
        places[at] = struct.pack("<2I2HI", digest(name, 1), digest(name, 2), 0, 0, number)
    hashes, table = 32 + len(body), 32 + len(body) + slots * 16
    header = struct.pack("<4s2I2H4I", b"MPQ\x1a", 32, table + len(blocks) * 16, 0, 3, hashes, table, slots, len(blocks))
    return header + body + encrypt(b"".join(places), digest("(hash table)", 3)) + encrypt(b"".join(blocks), digest("(block table)", 3))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("dbc", help="AreaTable.dbc from the server's dbc folder")
    parser.add_argument("--out", default="patch-enUS-4.MPQ", help="name of the patch (default: %(default)s)")
    args = parser.parse_args()
    out = Path(args.out)
    if out.exists():
        sys.exit(f"{out} is already there. Move it away or choose another name with --out.")
    data, changed = open_areas(Path(args.dbc).read_bytes())
    if not changed:
        sys.exit("Every area is marked as flyable already.")
    out.write_bytes(archive([(INSIDE, data), ("(listfile)", (INSIDE + "\r\n").encode())]))
    print(f"{out}: {changed} areas opened to flying, {out.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
