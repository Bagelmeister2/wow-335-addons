"""Shared by the newer data builders: reads AzerothCore SQL files, this repo's spreadsheets and Spell.dbc."""
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VALUE = re.compile(r"'((?:[^'\\]|\\.|'')*)'|([^,']+)")


def table(folder, name):
    """Rows of an AzerothCore SQL file as dictionaries. Files from mysqldump --skip-extended-insert work too."""
    columns, start = [], f"INSERT INTO `{name}` VALUES ("
    with open(Path(folder) / f"{name}.sql", encoding="utf-8") as lines:
        for line in lines:
            column = re.match(r"  `(\w+)`", line)
            if column:
                columns.append(column[1])
                continue
            if line.startswith(start):
                line = line[len(start) - 1:]
            if line.startswith("("):
                values = []
                for text, plain in VALUE.findall(line.rstrip().rstrip(",;")[1:-1]):
                    if not plain:
                        values.append(re.sub(r"\\(.)", r"\1", text.replace("''", "'")))
                    else:
                        values.append(None if plain == "NULL" else float(plain) if "." in plain or "e" in plain.lower() else int(plain))
                if len(values) != len(columns):
                    raise SystemExit(f"{name}.sql: a row has {len(values)} values for {len(columns)} columns.")
                yield dict(zip(columns, values))


def sheet(file, name):
    from openpyxl import load_workbook
    lines = load_workbook(ROOT / "docs" / file, data_only=True, read_only=True)[name].iter_rows(values_only=True)
    head = next(lines)
    return [dict(zip(head, line)) for line in lines]


def spells(path):
    """Spell.dbc rows by ID, and a function that reads its text."""
    data = Path(path).read_bytes()
    magic, count, columns, size, _ = struct.unpack_from("<4s4I", data)
    if magic != b"WDBC" or columns != 234:
        raise SystemExit(f"{path} is not the 3.3.5a spell table.")
    strings = data[20 + count * size:]
    rows = {}
    for i in range(count):
        row = struct.unpack_from("<234i", data, 20 + i * size)
        rows[row[0]] = row
    return rows, lambda at: strings[at:strings.index(b"\0", at)].decode("utf-8", "replace")


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


def write(path, text):
    (ROOT / path).write_text(text, encoding="utf-8", newline="\n")
    print(f"{path}: {len(text) / 1e6:.2f} MB")
