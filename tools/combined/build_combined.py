#!/usr/bin/env python3
"""Builds docs/WoW-335-All-Lists.xlsx from the separate workbooks in docs/.

Usage: python tools/combined/build_combined.py
Needs openpyxl. Run it again after any separate workbook changes, then open the
result in Excel or LibreOffice once so the formulas are calculated.
"""
import copy
import sys
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter as letter
from openpyxl.worksheet.properties import PageSetupProperties

DOCS = Path(__file__).resolve().parents[2] / "docs"
OUT = DOCS / "WoW-335-All-Lists.xlsx"
ITEM, NPC, QUEST = "WoW-335-Item-List", "WoW-335-NPC-List", "WoW-335-Quest-List"
OBJ, TELE, SPELL = "WoW-335-Object-List", "WoW-335-Teleport-List", "WoW-335-Spell-List"
BOSS, RECIPE, VOTED, CONF = "WoW-335-Boss-Loot", "WoW-335-Recipe-List", "AzerothCore-Voted-Lists", "AzerothCore-Server-Settings"
# group, tab color, [(sheet, workbook, what it shows)]
GROUPS = [
    ("Items and loot", "7B2FA8", [
        ("Items", ITEM, "Green, blue, purple and orange items: level, slot and where to get them"),
        ("Boss loot", BOSS, "What each boss drops, with the chance per kill"),
        ("Bosses", BOSS, "Every boss and boss chest, with the gold it drops"),
        ("Random extras", BOSS, "Boss drops from big shared lists, mostly at tiny chances"),
        ("Vendors", VOTED, "Who sells what, where, the price and stock limits")]),
    ("NPCs, quests and objects", "2E7D32", [
        ("NPCs", NPC, "Every NPC: title, level, role and location"),
        ("Rare spawns", VOTED, "Rare NPCs, where they are and how long they take to return"),
        ("Reputation", VOTED, "Enemies that give reputation, and the rank where it stops"),
        ("Quests", QUEST, "Every quest: level, side, zone, who starts and ends it"),
        ("Objects", OBJ, "Every object: type, location and quests")]),
    ("Places and events", "C77700", [
        ("Teleports", TELE, "Places, with the command to go to each"),
        ("Doorways and portals", TELE, "Where each doorway and instance entrance leads"),
        ("Graveyards", TELE, "Every graveyard, with the command to go there"),
        ("Dungeon access", VOTED, "Level, item level, quests and keys needed to enter"),
        ("World events", VOTED, "Every event, how often it runs, and its commands")]),
    ("Spells and professions", "1565C0", [
        ("Recipes", RECIPE, "Every crafting recipe: skill, materials, what it makes and where to learn it"),
        ("Used in", RECIPE, "Filter by a material to see everything it makes"),
        ("Materials", RECIPE, "Every crafting material and where to get it"),
        ("Discoveries", VOTED, "Profession discoveries and bonus results"),
        ("Spells", SPELL, "Every spell: name, rank, level, class and school")]),
    ("Running the server", "616161", [
        ("Settings", CONF, "Every server setting, its default and what it does")]),
]
# notes to carry over: workbook -> (its notes sheet, heading, rows to leave out)
NOTES = [
    (ITEM, "Summary", "Items"), (BOSS, "Guide", "Boss loot"), (NPC, "Summary", "NPCs"), (QUEST, "Summary", "Quests"),
    (OBJ, "Summary", "Objects"), (TELE, "Summary", "Teleports, doorways and graveyards"), (RECIPE, "Guide", "Recipes and materials"), (SPELL, "Summary", "Spells"),
    (VOTED, "Guide", "Vendors, reputation, rare spawns, events, access and discoveries"), (CONF, "Guide", "Settings")]
FIRST = {ITEM: "Level to Equip", BOSS: "Drop Chance", NPC: "NPC ID", QUEST: "Quest ID", OBJ: "Object ID", TELE: "Type This",
         RECIPE: "Skill Needed", SPELL: "Spell ID", VOTED: "World events", CONF: "Your Value"}
LEFT_OUT = {"Test and unused", "Hidden and test", "Test and disabled", "Unnamed and test", "No way to learn"}

A = lambda **k: Font(name="Arial", **{"size": 10, **k})
PLAIN, BOLD, GREY, LINK = A(), A(bold=True), A(color="7A7A7A", italic=True), A(color="0563C1", underline="single")
HEAD, FILL, INPUT = A(bold=True, color="FFFFFF"), PatternFill("solid", fgColor="1D4566"), PatternFill("solid", fgColor="FFFF99")
TITLE, SUB = A(size=16, bold=True, color="1D4566"), A(size=12, bold=True, color="1D4566")
WRAP, LEFT = Alignment(vertical="top", wrap_text=True), Alignment(horizontal="left", vertical="top")
BOX = Border(*[Side(style="thin", color="8A8A8A")] * 4)


def copy_sheet(source, book, name, color):
    """Copies values, formulas and looks. Each distinct style is translated once."""
    target, styles = book.create_sheet(name), {}
    target.sheet_properties.tabColor = color
    for row in source.iter_rows():
        for cell in row:
            if cell.value is None and not cell.has_style:
                continue
            new = target.cell(cell.row, cell.column, cell.value)
            if cell.data_type == "s" and new.data_type != "s":
                new.data_type = "s"
            if cell.style_id not in styles:
                for part in ("font", "fill", "border", "alignment", "protection", "number_format"):
                    setattr(new, part, copy.copy(getattr(cell, part)))
                styles[cell.style_id] = new._style
            new._style = copy.copy(styles[cell.style_id])
    for key, size in source.column_dimensions.items():
        target.column_dimensions[key].width = size.width
        target.column_dimensions[key].hidden = size.hidden
    target.row_dimensions[1].height = source.row_dimensions[1].height
    target.freeze_panes, target.auto_filter.ref = source.freeze_panes, source.auto_filter.ref
    target.page_setup.orientation, target.page_setup.fitToHeight = "landscape", 0
    target.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)
    target.print_title_rows = "1:1"
    for area in source.conditional_formatting:
        for rule in area.rules:
            target.conditional_formatting.add(str(area.sqref), copy.copy(rule))
    return target


def header(sheet, row, titles, first=1):
    for i, text in enumerate(titles, first):
        cell = sheet.cell(row, i, text)
        cell.font, cell.fill = HEAD, FILL


def go(sheet, cell, target, text=None):
    if text is not None:
        cell.value = text
    cell.hyperlink = f"#'{target}'!A1"
    cell.font = LINK


class Lookup:
    """Writes the Lookup page. Excel 2007 functions only, so it works in every version."""

    def __init__(self, book):
        self.book, self.ws, self.row = book, book.create_sheet("Lookup"), 1
        self.cols, self.last = {}, {}
        for ws in book.worksheets:
            if ws.auto_filter.ref:
                self.cols[ws.title] = {c.value: letter(c.column) for c in ws[1] if c.value}
                self.last[ws.title] = ws.max_row

    def col(self, sheet, name, start=2):
        c = self.cols[sheet][name]
        return f"'{sheet}'!${c}${start}:${c}${self.last[sheet]}"

    def at(self, sheet, name, row):
        """The value in a list row, with empty cells shown as empty instead of 0."""
        got = f"INDEX({self.col(sheet, name, 1)},{row})"
        return f'IF({got}="","",{got})'

    def put(self, row, column, value, font=PLAIN, fmt=None):
        cell = self.ws.cell(row, column, value)
        cell.font, cell.alignment = font, LEFT
        if fmt:
            cell.number_format = fmt
        return cell

    def search(self, title, kind, sheet, id_name, name_name, example, others=()):
        """The yellow box, plus the ID and list row it leads to. Returns (ID cell, row cell)."""
        ws, r = self.ws, self.row
        self.put(r, 1, title, SUB)
        self.put(r + 1, 1, f"{kind} ID or name", BOLD)
        box = self.put(r + 1, 2, example, BOLD)
        box.fill, box.border = INPUT, BOX
        self.put(r + 1, 3, "Type an ID, or part of a name. Capital letters do not matter.", GREY)
        q, ids, names = f"$B${r + 1}", self.col(sheet, id_name), self.col(sheet, name_name)
        # exact name first, then part of a name; the same again in the other lists that have items
        tries = [f"INDEX({ids},MATCH({q},{names},0))", f'INDEX({ids},MATCH("*"&{q}&"*",{names},0))']
        for s, i, n in others:
            tries += [f"INDEX({self.col(s, i)},MATCH({q},{self.col(s, n)},0))", f'INDEX({self.col(s, i)},MATCH("*"&{q}&"*",{self.col(s, n)},0))']
        found = '""'
        for t in reversed(tries):
            found = f"IFERROR({t},{found})"
        self.put(r + 2, 1, f"{kind} ID", BOLD)
        self.put(r + 2, 2, f'=IF({q}="","",IF(ISNUMBER({q}),{q},{found}))')
        self.put(r + 2, 3, f'=IF({q}="","",IF(ISNUMBER({q}),"","Names in the {sheet} list that match: "&COUNTIF({names},"*"&{q}&"*")&IF(COUNTIF({names},"*"&{q}&"*")>1,". An exact match is shown first.","")))', GREY)
        self.put(r + 3, 1, f"Row in {sheet} list", BOLD)
        self.put(r + 3, 2, f'=IF({q}="","",IFERROR(MATCH($B${r + 2},{self.col(sheet, id_name, 1)},0),"Not in list"))')
        c = self.put(r + 3, 3, f'=IF(ISNUMBER($B${r + 3}),HYPERLINK("#\'{sheet}\'!A"&$B${r + 3},"Go to this row"),"")', LINK)
        self.row = r + 4
        return f"$B${r + 2}", f"$B${r + 3}"

    def facts(self, sheet, row_cell, names, special=None):
        for name in names:
            formula = f'IF(ISNUMBER({row_cell}),{self.at(sheet, name, row_cell)},"")'
            if special and name in special:
                formula = special[name].format(formula)
            self.put(self.row, 1, name, BOLD)
            c = self.put(self.row, 2, "=" + formula)
            if name in ("Where to Get It", "Starts With", "Ends With", "Requires First", "Leads To", "Location", "Notes", "Role", "Materials", "Where to Learn It"):
                self.ws.merge_cells(start_row=self.row, start_column=2, end_row=self.row, end_column=7)
                c.alignment = WRAP
                if name in ("Where to Get It", "Where to Learn It", "Materials"):
                    self.ws.row_dimensions[self.row].height = 30 if name == "Materials" else 45
            self.row += 1

    def matches(self, title, sheet, key_name, key, fields, count, formats=None, hint=""):
        """Lists the first rows whose key matches. Each row searches on from the one above it."""
        ws, r = self.ws, self.row
        self.put(r, 1, title, BOLD)
        self.put(r, 2, f'=IF({key}="","",COUNTIF({self.col(sheet, key_name)},{key}))', BOLD)
        self.put(r, 3, f'=IF(N($B${r})>{count},"Showing the first {count}. Filter the {sheet} sheet to see them all.",IF({key}="","","{hint}"))', GREY)
        header(ws, r + 1, ["Row in list", *fields])
        whole, c, last = self.col(sheet, key_name, 1), self.cols[sheet][key_name], self.last[sheet]
        for k in range(count):
            line = r + 2 + k
            if k == 0:
                f = f'=IFERROR(MATCH({key},{whole},0),"")'
            else:
                up = f"$A{line - 1}"
                f = f"=IFERROR({up}+MATCH({key},INDEX({whole},{up}+1):'{sheet}'!${c}${last},0),\"\")"
            self.put(line, 1, f, GREY)
            for j, name in enumerate(fields, 2):
                self.put(line, j, f'=IF(ISNUMBER($A{line}),{self.at(sheet, name, f"$A{line}")},"")', PLAIN, (formats or {}).get(name))
        self.row = r + 2 + count + 1

    def build(self):
        ws = self.ws
        ws.sheet_view.showGridLines = False
        self.put(1, 1, "Lookup", TITLE)
        self.put(2, 1, "Type in a yellow cell. Everything below it updates.", PLAIN)
        jump = {}
        self.row = 5
        jump["Item"] = self.row
        item, row = self.search("Item", "Item", "Items", "Item ID", "Item Name", "Bonereaver's Edge",
                                [("Boss loot", "Item ID", "Item"), ("Vendors", "Item ID", "Item"), ("Recipes", "Makes Item ID", "Makes"),
                                 ("Materials", "Item ID", "Material"), ("Random extras", "Item ID", "Item")])
        name = f'IF(ISNUMBER({row}),INDEX({self.col("Items", "Item Name", 1)},{row}),'
        tail = '""'
        for s, i, n in (("Random extras", "Item ID", "Item"), ("Materials", "Item ID", "Material"), ("Recipes", "Makes Item ID", "Makes"),
                        ("Vendors", "Item ID", "Item"), ("Boss loot", "Item ID", "Item")):
            tail = f'IFERROR(INDEX({self.col(s, n)},MATCH({item},{self.col(s, i)},0)),{tail})'
        self.put(self.row, 1, "Item Name", BOLD)
        self.put(self.row, 2, "=" + name + tail + ")", BOLD)
        self.put(self.row, 3, f'=IF({item}="",IF($B${jump["Item"] + 1}="","","No item found"),IF(ISNUMBER({row}),"","Gray, white, test and removed items are not in the Items list. The lists below may still have it."))', GREY)
        self.row += 1
        self.facts("Items", row, ["Quality", "Level to Equip", "Item Level", "Type", "Slot", "Main Source", "Where to Get It"])
        self.row += 1
        self.matches("Bosses that drop it", "Boss loot", "Item ID", item, ["Boss", "Dungeon or Raid", "Difficulty", "Only When", "Drop Chance", "Who or What It Needs"], 10, {"Drop Chance": "0.0##%"})
        self.matches("Vendors that sell it", "Vendors", "Item ID", item, ["Vendor", "Vendor Title", "Location", "Price (gold)", "Special Currency", "Stock Limit"], 8, {"Price (gold)": "#,##0.00##", "Stock Limit": '0;-0;"No limit"'})
        self.matches("Recipes that make it", "Recipes", "Makes Item ID", item, ["Recipe", "Materials", "Profession", "Skill Needed", "How You Learn It", "Where to Learn It"], 3)
        self.matches("Recipes that use it", "Used in", "Material ID", item, ["Recipe", "Makes", "Profession", "Amount", "Skill Needed"], 10)
        self.put(self.row, 1, "Random extras", BOLD)
        self.put(self.row, 2, f'=IF({item}="","",COUNTIF({self.col("Random extras", "Item ID")},{item}))')
        self.put(self.row, 3, "Rows in the Random extras sheet, usually tiny chances", GREY)
        self.row += 3
        jump["NPC"] = self.row
        npc, row = self.search("NPC", "NPC", "NPCs", "NPC ID", "Name", "Onyxia")
        self.facts("NPCs", row, ["Name", "Title", "Min Level", "Max Level", "Rank", "Type", "Role", "Location", "Placed Copies", "Notes"])
        self.row += 1
        key = f'IF({npc}="","","NPC "&{npc})'
        self.matches("Boss loot it drops", "Boss loot", "Dropped By", key, ["Item", "Quality", "Type", "Slot", "Drop Chance", "Only When"], 15, {"Drop Chance": "0.0##%"},
                     "Harder versions are separate NPCs, and some bosses leave a chest instead. See the Bosses sheet.")
        self.matches("Items it sells", "Vendors", "Vendor ID", npc, ["Item", "Quality", "Level", "Price (gold)", "Special Currency", "Stock Limit"], 10, {"Price (gold)": "#,##0.00##", "Stock Limit": '0;-0;"No limit"'})
        self.matches("Reputation it gives", "Reputation", "NPC ID", npc, ["Faction", "Reputation", "Stops At", "For"], 2)
        self.row += 1
        jump["Quest"] = self.row
        quest, row = self.search("Quest", "Quest", "Quests", "Quest ID", "Quest Name", "The Battle of Darrowshire")
        self.facts("Quests", row, ["Quest Name", "Quest Level", "Min Level", "Side", "Class", "Zone or Category", "Type", "Repeats", "Starts With", "Ends With", "Requires First", "Leads To"])
        self.row += 2
        jump["Recipe"] = self.row
        recipe, row = self.search("Recipe", "Recipe", "Recipes", "Recipe Spell ID", "Recipe", "Arcanite Reaper")
        self.facts("Recipes", row, ["Recipe", "Profession", "Skill Needed", "Makes", "How Many", "Quality", "Materials", "How You Learn It", "Where to Learn It", "Trainer Cost (gold)", "Yellow At", "Green At", "Gray At", "Where to Stand", "Tool Needed", "Cooldown", "Also Needs"])
        for i, (text, line) in enumerate(jump.items(), 1):
            c = self.put(3, i, f"Go to {text}", LINK)
            c.hyperlink, c.font = f"#'Lookup'!A{line}", LINK
        for c, w in zip("ABCDEFG", (24, 40, 36, 30, 26, 18, 44)):
            ws.column_dimensions[c].width = w
        ws.freeze_panes = "A4"
        ws.page_setup.orientation, ws.page_setup.fitToHeight = "landscape", 0
        ws.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)


def text_page(sheet, widths):
    sheet.sheet_view.showGridLines = False
    for i, w in enumerate(widths, 1):
        sheet.column_dimensions[letter(i)].width = w
    sheet.page_setup.fitToHeight = 0
    sheet.sheet_properties.pageSetUpPr = PageSetupProperties(fitToPage=True)


def start_page(sheet, book, left_out):
    text_page(sheet, (26, 11, 72, 36))
    sheet["A1"], sheet["A1"].font = "WoW 3.3.5a: all lists", TITLE
    sheet["A2"], sheet["A2"].font = "For AzerothCore private servers. Select a blue name to open that list.", PLAIN
    go(sheet, sheet["A3"], "Lookup", "Lookup")
    sheet["C3"], sheet["C3"].font = "Type an item, NPC, quest or recipe to see everything about it in one place", PLAIN
    go(sheet, sheet["A4"], "Notes", "Notes")
    sheet["C4"], sheet["C4"].font = "What the columns mean, the limits of each list, and the sources", PLAIN
    r = 6
    for group, color, sheets in GROUPS:
        header(sheet, r, [group, "Rows", "What it shows", "Separate file"])
        for i in range(1, 5):
            sheet.cell(r, i).fill = PatternFill("solid", fgColor=color)
        for name, file, what in sheets:
            r += 1
            go(sheet, sheet.cell(r, 1), name, name)
            for i, v in ((2, f"=COUNTA('{name}'!A2:A{book[name].max_row})"), (3, what), (4, file + ".xlsx")):
                c = sheet.cell(r, i, v)
                c.font, c.alignment = PLAIN, LEFT
            sheet.cell(r, 2).number_format = "#,##0"
        r += 2
    sheet.cell(r, 1, "Good to know").font = SUB
    for a, b in [
        ("Finding a sheet", "Tab colors match the groups above. In Excel, right-click the arrows at the bottom left to list every sheet."),
        ("Searching everything", 'Press Ctrl+F, choose Options, and set "Within" to Workbook.'),
        ("Slow to open?", "Use the separate file named in the last column. It holds the same list."),
        ("Not in this file", f"{left_out:,} test, unused, hidden, unnamed and unlearnable entries. They are in the separate files."),
        ("Your own settings", "If you type in the yellow cells on the Settings sheet, use either this file or the separate one, not both. They are not linked."),
        ("Standard data only", "Custom content on your server is not included, and nothing here was checked in the game.")]:
        r += 1
        sheet.cell(r, 1, a).font, sheet.cell(r, 2, b).font = BOLD, PLAIN
        sheet.merge_cells(start_row=r, start_column=2, end_row=r, end_column=4)
        sheet.cell(r, 2).alignment = sheet.cell(r, 1).alignment = WRAP
        sheet.row_dimensions[r].height = 15 * -(-len(b) // 115)


def notes_page(sheet, sources):
    text_page(sheet, (32, 120))
    sheet["A1"], sheet["A1"].font = "Notes", TITLE
    r = 2
    for file, page, title in NOTES:
        r += 1
        sheet.cell(r, 1, title).font = SUB
        on = False
        for row in sources[file][page].iter_rows(min_row=3, max_col=3):
            a, b = row[0].value, row[1].value
            on = on or a == FIRST[file] and isinstance(b, str) and len(b) > 25
            if not on or not isinstance(b, str) or b.startswith("=") or len(b) < 25:
                if on and a == "Source":
                    break
                continue
            if a in LEFT_OUT:
                b += " In this combined file they are left out."
                b = b.replace("They are kept on their own sheet. In this combined file they are left out.", "They are left out of this combined file.")
            r += 1
            sheet.cell(r, 1, a).font, sheet.cell(r, 2, b).font = BOLD, PLAIN
            sheet.cell(r, 1).alignment = sheet.cell(r, 2).alignment = WRAP
            sheet.row_dimensions[r].height = 15 * -(-len(b) // 118)
            if a == "Source":
                break
        r += 1


def main():
    files = {f for _, _, sheets in GROUPS for _, f, _ in sheets}
    missing = [f for f in files if not (DOCS / f"{f}.xlsx").is_file()]
    if missing:
        sys.exit("Missing from docs/: " + ", ".join(missing))
    sources = {f: load_workbook(DOCS / f"{f}.xlsx") for f in files}
    book = Workbook()
    start = book.active
    start.title = "Start"
    for _, color, sheets in GROUPS:
        for name, file, _ in sheets:
            copy_sheet(sources[file][name], book, name, color)
    look = Lookup(book)
    look.build()
    notes = book.create_sheet("Notes")
    left_out = sum(ws.max_row - 1 for b in sources.values() for ws in b if ws.title in LEFT_OUT)
    start_page(start, book, left_out)
    notes_page(notes, sources)
    for page in (notes, look.ws):
        book.move_sheet(page, 1 - book.index(page))
    for page in (start, look.ws, notes):
        page.sheet_properties.tabColor = "1D4566"
    book.properties.title, book.properties.creator = "WoW 3.3.5a: all lists", ""
    book.active = 0
    book.save(OUT)
    print(f"Saved {OUT.name}: {len(book.sheetnames)} sheets, {left_out} test and unused entries left out")


if __name__ == "__main__":
    main()
