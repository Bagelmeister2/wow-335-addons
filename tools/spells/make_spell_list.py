"""Makes a spreadsheet of spell names and IDs for WoW 3.3.5a.

    python make_spell_list.py Spell.dbc
    python make_spell_list.py Spell.dbc --sql spell_dbc.sql --out My-Spells.xlsx

Spell.dbc comes from your own client. AzerothCore's map extractor puts it in the
"dbc" folder of the server's data directory. --sql adds the extra spells from
AzerothCore's spell_dbc table. Either source can be used alone.

Needs Python 3.8 or later and openpyxl (pip install openpyxl).
Descriptions are not copied, only names and basic facts.
"""
import argparse, re, struct, sys
from collections import Counter
from pathlib import Path

# Column numbers of the 3.3.5a (12340) spell table; spell_dbc uses the same order.
FIELDS = 234
ID, ATTRIBUTES, LEVEL, POWER, EFFECT, CREATES, NAME, RANK, FAMILY, SCHOOL = 0, 4, 39, 41, 71, 107, 136, 153, 208, 225
LOCALES = 16
FAMILIES = {3: "Mage", 4: "Warrior", 5: "Warlock", 6: "Priest", 7: "Druid", 8: "Rogue", 9: "Hunter", 10: "Paladin",
            11: "Shaman", 13: "Potions", 15: "Death Knight", 17: "Pets"}
SCHOOLS = {1: "Physical", 2: "Holy", 4: "Fire", 8: "Nature", 16: "Frost", 32: "Shadow", 64: "Arcane"}
POWERS = {0: "Mana", 1: "Rage", 2: "Focus", 3: "Energy", 5: "Runes", 6: "Runic Power", -2: "Health"}
PASSIVE = 0x40
CREATE_ITEM = {24, 157}
UNUSED = re.compile(r"(?i:\btest\b|\bunused\b|deprecated|\[ph\]|\bdnd\b|placeholder|\breuse\b|\bnyi\b)|^zz|^ZZ|\bQA")


def record(get, text):
    """Builds one row from a function returning numbers and one returning text."""
    first = lambda start: next((t for t in (text(start + i) for i in range(LOCALES)) if t), "").strip()
    school = get(SCHOOL)
    return {
        "id": get(ID), "name": first(NAME) or "(no name)", "rank": first(RANK), "level": get(LEVEL),
        "family": FAMILIES.get(get(FAMILY), "Other"), "school": ", ".join(n for bit, n in SCHOOLS.items() if school & bit),
        "power": POWERS.get(get(POWER), "Other"), "kind": "Passive" if get(ATTRIBUTES) & PASSIVE else "Active",
        "item": next((get(CREATES + i) for i in range(3) if get(EFFECT + i) in CREATE_ITEM and get(CREATES + i)), None),
    }


def read_dbc(path):
    data = Path(path).read_bytes()
    if data[:4] != b"WDBC":
        sys.exit(f"{path} is not a DBC file.")
    count, fields, size, string_size = struct.unpack_from("<4I", data, 4)
    if fields != FIELDS or size != FIELDS * 4:
        sys.exit(f"{path} has {fields} columns, but the 3.3.5a spell table has {FIELDS}. Is it from another version?")
    if len(data) != 20 + count * size + string_size:
        sys.exit(f"{path} is incomplete. Extract it again.")
    strings = data[20 + count * size:]
    rows = []
    for n in range(count):
        row = struct.unpack_from(f"<{FIELDS}i", data, 20 + n * size)

        def text(column):
            offset = row[column]
            return strings[offset:strings.index(b"\0", offset)].decode("utf-8", "replace") if offset > 0 else ""
        rows.append(record(row.__getitem__, text))
    return rows


def read_sql(path):
    token = re.compile(r"'((?:[^'\\]|\\.|'')*)'|([^,']+)")
    rows = []
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        if not re.match(r"\(\d+,", line):
            continue
        values = [m[1].replace("''", "'") if m[1] is not None else m[2] for m in token.finditer(line.rstrip(",;")[1:-1])]
        values = [re.sub(r"\\(.)", r"\1", v) for v in values]
        if len(values) != FIELDS:
            sys.exit(f"{path} does not look like AzerothCore's spell_dbc table.")
        rows.append(record(lambda c: int(float(values[c])), lambda c: "" if values[c] == "NULL" else values[c]))
    return rows


def write(rows, out, sources, complete):
    from openpyxl import Workbook
    from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
    from openpyxl.utils import get_column_letter as letter
    from openpyxl.worksheet.properties import PageSetupProperties
    font = lambda **k: Font(name="Arial", size=10, **k)
    base, bold, grey = font(), font(bold=True), font(color="7A7A7A", italic=True)
    head_font, fill = font(bold=True, color="FFFFFF"), PatternFill("solid", fgColor="1D4566")
    title, center = Font(name="Arial", size=15, bold=True, color="1D4566"), Alignment(horizontal="center")
    heads = ["Spell ID", "Spell Name", "Rank", "Spell Level", "Used By", "School", "Power", "Kind", "Makes Item ID"]
    keys, widths = ["id", "name", "rank", "level", "family", "school", "power", "kind", "item"], [11, 52, 22, 9, 16, 24, 14, 11, 13]
    book = Workbook()

    def sheet(ws, items):
        ws.append(heads)
        for r in items:
            ws.append([r[k] if r[k] != "" else None for k in keys])
        for row in ws.iter_rows(min_row=2, max_row=len(items) + 1):
            for cell in row:
                cell.font = base
                if isinstance(cell.value, str) and cell.value.startswith("="):
                    cell.data_type = "s"
            row[1].font = bold
            row[3].number_format = '0;-0;"-"'
            for c in (0, 3, 8):
                row[c].alignment = center
        for cell in ws[1]:
            cell.font, cell.fill = head_font, fill
            cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
        ws.row_dimensions[1].height = 30
        for i, width in enumerate(widths, 1):
            ws.column_dimensions[letter(i)].width = width
        ws.freeze_panes, ws.auto_filter.ref = "C2", f"A1:I{len(items) + 1}"
        ws.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)
        ws.page_setup.orientation, ws.page_setup.fitToHeight, ws.print_title_rows = "landscape", 0, "1:1"

    order = lambda r: (r["name"].lower(), r["level"], r["id"])
    main = sorted((r for r in rows if not UNUSED.search(r["name"]) and r["name"] != "(no name)"), key=order)
    other = sorted((r for r in rows if UNUSED.search(r["name"]) or r["name"] == "(no name)"), key=order)
    ws = book.active
    ws.title = "Spells"
    sheet(ws, main)
    sheet(book.create_sheet("Test and unused"), other)

    s = book.create_sheet("Summary")
    s.sheet_view.showGridLines = False
    s["A1"], s["A1"].font = "WoW 3.3.5a spell list: summary", title
    s["A2"], s["A2"].font = ("Complete list from Spell.dbc." if complete else
                             "PARTIAL LIST: only spells in AzerothCore's own database."), grey if complete else font(bold=True, color="A52A2A")
    for col, text in enumerate(["Used by", "Active", "Passive", "Total"], 1):
        cell = s.cell(4, col, text)
        cell.font, cell.fill = head_font, fill
    families = [f for f in FAMILIES.values() if any(r["family"] == f for r in main)] + ["Other"]
    end = len(main) + 1
    for i, family in enumerate(families, 5):
        s.cell(i, 1, family).font = base
        for col in (2, 3):
            cell = s.cell(i, col, f"=COUNTIFS(Spells!$E$2:$E${end},$A{i},Spells!$H$2:$H${end},{letter(col)}$4)")
            cell.font, cell.number_format = base, '#,##0;-#,##0;"-"'
        cell = s.cell(i, 4, f"=B{i}+C{i}")
        cell.font, cell.number_format = bold, "#,##0"
    total = 5 + len(families)
    s.cell(total, 1, "Total")
    for col in range(1, 5):
        cell = s.cell(total, col)
        if col > 1:
            cell.value, cell.number_format = f"=SUM({letter(col)}5:{letter(col)}{total - 1})", "#,##0"
        cell.font, cell.border = bold, Border(top=Side(style="thin"))
    notes = [("Spell ID", "Use it with GM commands such as .learn ID, .cast ID and .aura ID."),
             ("Spell Name", "Many spells share a name: each rank is separate, and the server uses hidden helper spells. Check rank and level."),
             ("Used By", "The class whose talents and gear affect the spell. Other means racial, item, profession, NPC and other spells."),
             ("Makes Item ID", "The item a crafting or creation spell makes. It matches the item list."),
             ("Test and unused", "Spells with no name, or whose names mark them as test or unused."),
             ("Source", sources)]
    for i, (a, b) in enumerate(notes, total + 3):
        s.cell(i, 1, a).font = bold
        s.merge_cells(start_row=i, start_column=2, end_row=i, end_column=9)
        cell = s.cell(i, 2, b)
        cell.font, cell.alignment = base, Alignment(vertical="top", wrap_text=True)
        s.cell(i, 1).alignment = Alignment(vertical="top")
        s.row_dimensions[i].height = 15 * max(1, -(-len(b) // 95))
    s.column_dimensions["A"].width = 24
    for col in range(2, 10):
        s.column_dimensions[letter(col)].width = 13
    s.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)
    book.properties.title, book.properties.creator = "WoW 3.3.5a spell list", ""
    if not complete:
        book.move_sheet("Summary", -2)
        book.active = 0
        for w in book.worksheets:
            w.sheet_view.tabSelected = w.title == "Summary"
    book.save(out)
    return len(main), len(other)


def main():
    p = argparse.ArgumentParser(description="Make a spreadsheet of WoW 3.3.5a spell names and IDs.")
    p.add_argument("dbc", nargs="?", help="Spell.dbc from your 3.3.5a client")
    p.add_argument("--sql", help="AzerothCore's spell_dbc.sql")
    p.add_argument("--out", default="WoW-335-Spell-List.xlsx")
    a = p.parse_args()
    if not a.dbc and not a.sql:
        p.error("give Spell.dbc, --sql, or both")
    rows, sources = {}, []
    if a.dbc:
        rows.update((r["id"], r) for r in read_dbc(a.dbc))
        sources.append("Spell.dbc from your own 3.3.5a client")
    if a.sql:
        rows.update((r["id"], r) for r in read_sql(a.sql))  # the server lets these replace client spells
        sources.append("AzerothCore's spell_dbc table (GPL-2.0), github.com/azerothcore/azerothcore-wotlk")
    kept, other = write(list(rows.values()), a.out, " and ".join(sources) + ".", bool(a.dbc))
    print(f"{a.out}: {kept} spells, plus {other} test or unused.")


if __name__ == "__main__":
    main()
