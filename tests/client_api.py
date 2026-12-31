"""Every global that an addon takes from the game must be on the list in client_api.txt.

The simulated client can only know what we tell it, so a function that 3.3.5a lacks would pass every other test
(as GetHitModifier once did). Before adding a name to the list, find it in the 3.3.5a interface files,
github.com/wowgaming/3.3.5-interface-files, or in another addon made for 3.3.5a.
"""
import re
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
known = {line.split()[0] for line in (root / "tests/client_api.txt").read_text().splitlines() if line and line[0] != "#"}
unknown, used, addons = [], set(), 0
for toc in sorted(root.glob("*/*.toc")):
    addons += 1
    reads, own = {}, set()
    for file in toc.parent.rglob("*.lua"):
        code = subprocess.run(["luac5.1", "-l", "-p", str(file)], capture_output=True, text=True, check=True).stdout
        own |= set(re.findall(r"SETGLOBAL.*?; (\w+)", code))
        for line, name in re.findall(r"\[(\d+)\]\s+GETGLOBAL.*?; (\w+)", code):
            reads.setdefault(name, f"{toc.parent.name}/{file.name}:{line}")
    for name in sorted(set(reads) - own):
        used.add(name)
        if name not in known:
            unknown.append(f"{reads[name]}: {name}")
if unknown:
    sys.exit("not known to exist in 3.3.5a:\n" + "\n".join(unknown))
print(f"ok 1 the {len(used)} functions and globals that {addons} addons take from the game exist in 3.3.5a")
assert "GetHitModifier" not in known
print("ok 2 GetHitModifier, which it lacks, is not among them")
print("ALL PASS")
