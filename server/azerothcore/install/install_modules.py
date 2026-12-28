#!/usr/bin/env python3
"""Adds five AzerothCore modules that suit a small group, then rebuilds the server.

Preview, changing nothing:
    python install_modules.py --source PATH_TO_AZEROTHCORE --build PATH_TO_BUILD --dry-run

Download and build:
    python install_modules.py --source PATH_TO_AZEROTHCORE --build PATH_TO_BUILD

Also back up the databases and install (stop the server first):
    python install_modules.py --source PATH_TO_AZEROTHCORE --build PATH_TO_BUILD --install

Needs Python 3.8 or later, git, and the tools you already build AzerothCore with.
Run it again at any time to update the modules.
"""
import argparse
import datetime
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

MODULES = {
    "mod-autobalance": "scales dungeons and raids to your group size",
    "mod-solo-lfg": "dungeon finder for one to four players",
    "mod-ah-bot": "keeps the auction house stocked",
    "mod-aoe-loot": "loots all nearby bodies at once",
    "mod-individual-xp": "each player picks their own XP rate",
}
URL = "https://github.com/azerothcore/{}.git"
DATABASES = ("LoginDatabaseInfo", "CharacterDatabaseInfo", "WorldDatabaseInfo")


class Stop(Exception):
    """A problem the user has to sort out."""


def say(text=""):
    print(text, flush=True)


def run(command, dry, capture=False, cwd=None):
    say("  > " + " ".join(f'"{c}"' if " " in str(c) else str(c) for c in command))
    if dry:
        return ""
    result = subprocess.run([str(c) for c in command], cwd=cwd, text=True, errors="replace",
                            stdout=subprocess.PIPE if capture else None,
                            stderr=subprocess.STDOUT if capture else None)
    if result.returncode:
        if capture:
            say(result.stdout[-3000:])
        raise Stop(f"That step failed (exit code {result.returncode}). The messages above say why.")
    return result.stdout or ""


def git(folder, *arguments):
    result = subprocess.run(["git", "-C", str(folder), *arguments], text=True, capture_output=True)
    return result.stdout.strip() if result.returncode == 0 else None


def read_cache(build):
    """Returns the options saved by the last cmake run."""
    text = (build / "CMakeCache.txt").read_text(encoding="utf-8", errors="replace")
    return dict(re.findall(r"^([A-Za-z0-9_.\-]+):[A-Z]+=(.*)$", text, re.M))


def check_folders(source, build):
    if not (source / "modules" / "CMakeLists.txt").is_file() or not (source / "src" / "server").is_dir():
        raise Stop(f"{source} does not look like the AzerothCore source folder.")
    if not (build / "CMakeCache.txt").is_file():
        raise Stop(f"{build} has no CMakeCache.txt. Build AzerothCore once the normal way first, then give that build folder.")
    cache = read_cache(build)
    home = cache.get("CMAKE_HOME_DIRECTORY")
    if home and Path(home).resolve() != source:
        raise Stop(f"That build folder belongs to a different source folder: {home}")
    if cache.get("MODULES", "static") == "none":
        raise Stop(f'Modules are turned off in this build. Turn them on with: cmake -DMODULES=static "{build}"')
    for name in MODULES:
        if cache.get("MODULE_" + name.upper()) == "disabled":
            raise Stop(f'{name} is disabled in this build. Enable it with: cmake -DMODULE_{name.upper()}=default "{build}"')
    return cache


def fetch(source, dry):
    for name, purpose in MODULES.items():
        folder = source / "modules" / name
        say(f"{name}: {purpose}")
        if not folder.exists():
            run(["git", "clone", URL.format(name), folder], dry)
        elif git(folder, "rev-parse", "--show-toplevel") is None or not (folder / ".git").exists():
            say("  Already there, but not downloaded with git. Left as it is.")
        elif git(folder, "status", "--porcelain"):
            say("  Already there, with your own changes. Left as it is.")
        else:
            run(["git", "-C", folder, "pull", "--ff-only"], dry)
    if (source / "modules" / "mod-solocraft").exists():
        say("\nNote: mod-solocraft is also installed. With mod-autobalance, dungeons will probably be too easy. Use one of them.")


def compile_server(source, build, config, jobs, dry):
    output = run(["cmake", "-S", source, "-B", build], dry, capture=True)
    missing = [] if dry else [name for name in MODULES if not re.search(rf"\+- {re.escape(name)}\s*$", output, re.M)]
    if missing:
        raise Stop("cmake did not pick up: " + ", ".join(missing))
    if not dry:
        say("  All five modules found. Building now. This can take a long time.")
    run(["cmake", "--build", build, "--config", config, "--parallel", jobs], dry)


def find_etc(given, cache):
    """Finds the folder that holds worldserver.conf."""
    prefix = Path(cache.get("CMAKE_INSTALL_PREFIX", "."))
    choices = [Path(given)] if given else [Path(cache["CONF_DIR"])] if cache.get("CONF_DIR") else [prefix / "etc", prefix / "configs"]
    for folder in choices:
        if (folder / "worldserver.conf").is_file():
            return folder.resolve()
    raise Stop("Could not find worldserver.conf in " + " or ".join(map(str, choices)) + ". Give its folder with --etc.")


def database_logins(etc):
    text = (etc / "worldserver.conf").read_text(encoding="utf-8", errors="replace")
    for name in DATABASES:
        found = re.search(rf'^\s*{name}\s*=\s*"([^"]*)"', text, re.M)
        parts = found[1].split(";") if found else []
        if len(parts) < 5:
            raise Stop(f"Could not read {name} in {etc / 'worldserver.conf'}.")
        yield parts[:5]


def back_up(etc, folder, program, dry):
    if not dry:
        folder.mkdir(parents=True, exist_ok=True)
    for host, port, user, password, database in database_logins(etc):
        target = folder / f"{database}.sql"
        say(f"  {database} -> {target}")
        if dry:
            continue
        quote = lambda value: '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'
        lines = ["[client]", "user=" + quote(user), "password=" + quote(password)]
        lines += ["host=" + quote(host), "port=" + port] if port.isdigit() else ["socket=" + quote(port)]
        # The password goes in a private temporary file, so it never shows in the process list.
        handle, login = tempfile.mkstemp(suffix=".cnf")
        try:
            with os.fdopen(handle, "w", encoding="utf-8") as file:
                file.write("\n".join(lines) + "\n")
            os.close(os.open(target, os.O_CREAT | os.O_WRONLY, 0o600))  # backups hold account data
            result = subprocess.run([program, f"--defaults-extra-file={login}", "--single-transaction", "--no-tablespaces",
                                     f"--result-file={target}", database], text=True, capture_output=True)
        finally:
            os.unlink(login)
        if result.returncode or target.stat().st_size == 0:
            target.unlink()
            raise Stop(f"The backup of {database} failed, so nothing was installed.\n{result.stderr.strip()}")


def set_option(text, name, value):
    changed, count = re.subn(rf"^(\s*{re.escape(name)}\s*=).*$", rf"\g<1> {value}", text, flags=re.M)
    if count != 1:
        raise Stop(f"Could not find {name} in the module's settings file.")
    return changed


def write_settings(source, etc, account, character, dry):
    folder = etc / "modules"
    if not dry:
        folder.mkdir(exist_ok=True)
    for name in MODULES:
        for original in sorted((source / "modules" / name / "conf").glob("*.conf.dist")):
            target = folder / original.name[:-len(".dist")]
            if target.exists():
                say(f"  {target.name}: already there, not changed")
                continue
            say(f"  {target.name}: created")
            if dry:
                continue
            text = original.read_text(encoding="utf-8")
            if name == "mod-ah-bot" and account:
                for option, value in (("Account", account), ("GUID", character), ("EnableSeller", 1), ("EnableBuyer", 1)):
                    text = set_option(text, "AuctionHouseBot." + option, value)
            target.write_text(text, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description="Add five AzerothCore modules for a small group and rebuild the server.")
    parser.add_argument("--source", required=True, type=Path, help="AzerothCore source folder")
    parser.add_argument("--build", required=True, type=Path, help="folder you already built AzerothCore in")
    parser.add_argument("--install", action="store_true", help="back up the databases, then install the new build")
    parser.add_argument("--etc", help="folder with worldserver.conf, if it is not found by itself")
    parser.add_argument("--backup", type=Path, help="folder for database backups (default: a new one in the current folder)")
    parser.add_argument("--skip-backup", action="store_true", help="install without a backup")
    parser.add_argument("--mysqldump", default="mysqldump", help="where mysqldump is, if it is not on your PATH")
    parser.add_argument("--ahbot-account", type=int, default=0, help="account ID for the auction house bot")
    parser.add_argument("--ahbot-character", type=int, default=0, help="character GUID for the auction house bot")
    parser.add_argument("--config", help="build type (default: the one you used before)")
    parser.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) - 1), help="how many files to compile at once")
    parser.add_argument("--dry-run", action="store_true", help="show the steps without changing anything")
    parser.add_argument("--yes", action="store_true", help="do not ask whether the server is stopped")
    a = parser.parse_args()
    source, build, dry = a.source.expanduser().resolve(), a.build.expanduser().resolve(), a.dry_run

    if bool(a.ahbot_account) != bool(a.ahbot_character):
        raise Stop("Give both --ahbot-account and --ahbot-character, or neither.")
    for tool in ("git", "cmake"):
        if not shutil.which(tool):
            raise Stop(f"{tool} was not found. Install it or add it to your PATH.")
    cache = check_folders(source, build)
    config = a.config or cache.get("CMAKE_BUILD_TYPE") or "RelWithDebInfo"
    etc = None
    if a.install:  # find problems now, not after a long build
        etc = find_etc(a.etc, cache)
        if not a.skip_backup:
            list(database_logins(etc))
            if not shutil.which(a.mysqldump):
                raise Stop("mysqldump was not found. Give its location with --mysqldump, or use --skip-backup if you already have a backup.")
        if not dry and not a.yes and input("Is the world server stopped? Type yes to continue: ").strip().lower() != "yes":
            raise Stop("Stop the world server, then run this again.")
    if dry:
        say("PREVIEW: nothing will be changed.\n")

    say("1. Download or update the modules")
    fetch(source, dry)
    say("\n2. Build the server")
    compile_server(source, build, config, a.jobs, dry)
    if not a.install:
        say("\nBuilt, but not installed. Stop the server and run this again with --install.")
        return
    say("\n3. Back up the databases")
    if a.skip_backup:
        say("  Skipped, as you asked.")
    else:
        stamp = datetime.datetime.now().strftime("%Y-%m-%d_%H%M%S")
        back_up(etc, (a.backup or Path(f"acore-backup-{stamp}")).expanduser().resolve(), a.mysqldump, dry)
    say("\n4. Install")
    run(["cmake", "--install", build, "--config", config], dry)
    say("\n5. Module settings")
    write_settings(source, etc, a.ahbot_account, a.ahbot_character, dry)
    say("\nPreview finished." if dry else "\nDone. Start the server. It adds the modules' database tables by itself.")
    if not a.ahbot_account:
        say("The auction house bot is off until it has an account and character. See the README.")


if __name__ == "__main__":
    try:
        main()
    except Stop as problem:
        sys.exit(f"\nSTOPPED: {problem}")
    except KeyboardInterrupt:
        sys.exit("\nCancelled.")
