"""Writes CraftFinder/Recipes.lua from docs/WoW-335-Recipe-List.xlsx.

    python tools/recipes/make_addon_data.py

Needs openpyxl.
"""
from pathlib import Path

from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[2]


def lua(text):
    return '"' + str(text).replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def copy_for_matfinder():
    """MatFinder shows the same recipes. Its copy is private to the addon, so both can be installed."""
    text = (ROOT / "CraftFinder/Recipes.lua").read_text()
    for name in ("Professions", "Places", "Materials", "Recipes"):
        assert text.count(f"\nCraftFinder{name} = ") == 1, name
        text = text.replace(f"\nCraftFinder{name} = ", f"\nshared.{name.lower()} = ")
    first, rest = text.split("\n", 1)
    (ROOT / "MatFinder/Recipes.lua").write_text(first + "\nlocal _, shared = ...\n" + rest)


def main():
    book = load_workbook(ROOT / "docs/WoW-335-Recipe-List.xlsx", data_only=True, read_only=True)

    def rows(sheet):
        lines = book[sheet].iter_rows(values_only=True)
        head = next(lines)
        return [dict(zip(head, line)) for line in lines]

    recipes, used, names = rows("Recipes"), {}, {}
    for r in rows("Used in"):
        used.setdefault(r["Recipe Spell ID"], []).append((r["Material ID"], r["Amount"]))
        names[r["Material ID"]] = r["Material"]
    index = lambda values: {v: i for i, v in enumerate(sorted(values), 1)}
    professions = index({r["Profession"] for r in recipes})
    places = index({r["Where to Learn It"].replace(" | ", "\n") for r in recipes})
    out = ["-- Written by tools/recipes/make_addon_data.py. Do not edit by hand.",
           "CraftFinderProfessions = { " + ", ".join(map(lua, professions)) + " }", "",
           "-- Where recipes are learned; each recipe points at one of these.",
           "CraftFinderPlaces = {", *(f"{lua(p)}," for p in places), "}", "",
           "-- Material names by item ID.", "CraftFinderMaterials = {",
           *(f"[{i}]={lua(n)}," for i, n in sorted(names.items())), "}", "",
           "-- spell ID ~ profession ~ skill ~ name ~ makes (if different) ~ item ID ~ amount ~ quality ~ materials ~ how",
           "-- ~ place ~ trainer cost ~ yellow ~ green ~ gray ~ stand at ~ tool ~ cooldown ~ also needs",
           "CraftFinderRecipes = {"]
    for r in recipes:
        spell = r["Recipe Spell ID"]
        fields = [spell, professions[r["Profession"]], r["Skill Needed"], r["Recipe"],
                  r["Makes"] if r["Makes"] != r["Recipe"] else None, r["Makes Item ID"], r["How Many"] if r["How Many"] != 1 else None,
                  r["Quality"], ",".join(f"{i}:{n}" for i, n in used.get(spell, [])), r["How You Learn It"],
                  places[r["Where to Learn It"].replace(" | ", "\n")], r["Trainer Cost (gold)"], r["Yellow At"], r["Green At"],
                  r["Gray At"], r["Where to Stand"], r["Tool Needed"], r["Cooldown"], r["Also Needs"]]
        fields = ["" if f is None else str(f) for f in fields]
        assert not any("~" in f or "|" in f for f in fields), fields
        out.append(lua("~".join(fields)) + ",")
    text = "\n".join(out + ["}", ""])
    text.encode("ascii")
    (ROOT / "CraftFinder/Recipes.lua").write_text(text)
    copy_for_matfinder()
    print(len(recipes), "recipes,", len(places), "places,", len(names), "materials,", len(text) // 1024, "KB")


if __name__ == "__main__":
    main()
