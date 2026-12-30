# Mod manager

`mod-manager.html` is one file that runs in a browser. It installs, updates, turns off and rolls back the
addons of this repository in the game's `Interface\AddOns` folder. There is nothing to install, and it loads no outside scripts.

## Use

1. Download `mod-manager.html` and open it in Chrome or Edge on the computer that has the game.
2. Close the game.
3. Press **Copy** next to the suggested path, `C:\Games\World of Warcraft\Interface`. If your game is somewhere else, change it first; the page remembers it.
   Then press **Choose folder**, paste the path into the address bar at the top of the window, press Enter, choose the folder and allow editing.
   A page cannot open that window at a path by itself. If the folder is the wrong one, a message says so and stays until you choose the right one.
4. Press **Install** or **Update** on an addon, or select several and use the button above the list.
5. Start the game again.

To try it first, press **Try it on a practice folder**. That folder is kept inside the browser, apart from the game.

| Button | What it does |
|---|---|
| Install, Update | Downloads the addon, checks every file, backs up the current folder, then replaces it |
| Replace | The same, for a copy that this page did not install. It asks first |
| Take over | Your copy already equals the repository's. It is only added to the list, and no file changes |
| Restore | Files were changed or deleted on this computer. It puts the repository's files back and asks first |
| On, Off | Moves the folder out of `AddOns`, or back |
| Roll back | Puts an earlier backup in place. The current version becomes a backup too |
| Remove | Takes the folder out of `AddOns` and keeps a backup |
| Download as ZIP | Packs the selected addons, to extract into `Interface\AddOns` by hand |

## Limits

- **Program Files:** Chromium refuses to open any folder under Program Files, Windows or AppData to a page [1].
  Move the game to a folder such as `C:\Games`, or use the ZIP.
- **Browsers:** Firefox and Safari cannot open a folder for editing, and Brave has it behind a flag [2][3]. There the page only makes ZIP files.
- **GitHub's limits:** 60 API requests an hour for each internet address without a sign-in [4]. Each check uses one or two.
  Addon files come from `raw.githubusercontent.com`, which does not count toward the 60 but has a limit of its own [5].
- **Private repository:** the page has no sign-in, so it cannot read a private repository. Use **Use a ZIP file** or **Use a copy** then.
- **Links:** if `AddOns\SomeAddon` is a symbolic link or junction to a checkout, do not manage it here. The browser does not
  show that it is a link, and replacing the folder could empty the checkout. Backups are made all the same.

## How it works

**Versions.** The page compares the git checksum (SHA-1) of every file with the repository, so it also finds files that changed under
the same version number. The version shown comes from the `.toc`. CRLF line ends from a Windows checkout count as equal.

**On and off.** The game keeps its own on and off list for each character in `WTF\Account\<account>\<realm>\<character>\AddOns.txt`.

| | Moving the folder (used here) | Editing `AddOns.txt` |
|---|---|---|
| Applies to | All characters | One character |
| Needs access to `WTF` | No | Yes, where your settings are |
| Can be lost | No | Yes, if the game is running and writes its own list |

For one character, use the AddOns button on the game's character screen.

**Files it writes.** Everything is in `Interface\ModManager`, beside `AddOns`:

| Path | Content |
|---|---|
| `state.json` | The addons this page installed, with version, commit and checksums |
| `journal.json` | The change being made. It exists only during a change |
| `off\` | Addons that are turned off |
| `backups\<addon>\<time>\` | Earlier folders. The three newest are kept, and so is every copy that this page did not install or that was edited |
| `staging\` | New files before they go into place |

**Interrupted changes.** A change runs in this order:

1. Download to memory and compare the checksums. A wrong file stops here.
2. Write the new copy to `staging` and the current one to `backups`, and read both back.
3. Mark the change as started in `journal.json`.
4. Delete the old folder, its `.toc` first. Write the new one, its `.toc` last. The game needs that file to load an addon [6], so it never loads half a folder.
5. Update `state.json` and delete `journal.json`.

Stopping before step 3 has changed nothing. After it, the page finds the journal when the folder is next opened, and offers
**Put the previous version back** or **Finish the change**. If a step fails while the page is open, it puts the previous version back by itself.

**What it leaves alone.** Folders that are not in this repository, the game's own `Blizzard_` folders, and `WTF`, which holds SavedVariables [7].

## Assumptions

- The client reads new folders when it starts, so it must be restarted.
- The client ignores `Interface\ModManager`, because it looks for addons only in `Interface\AddOns`.
- `AddOns.txt` works as described above. This is common knowledge about the client, not from a Blizzard document.

## Tests

| What | Where | Result |
|---|---|---|
| Install, update, on and off, rollback, removal, unknown addons, CRLF copies, unsafe names, damaged records | `tests/test_mod_manager.mjs`: the page's own code on a made-up folder on a Linux disk | 41 of 41 checks pass |
| Stopping at every disk step of six kinds of change, 249 steps, each then undone, finished, or failed with an error | The same test | The old or the new version is always complete, and a half-written addon is never loadable |
| Reading GitHub, install, update, rollback, off, and leaving the page during a bulk install | A Chromium browser, on the practice folder | Works |
| All 37 addons installed, and packed as a ZIP | A simulated browser page and a Linux disk | Works |

Not tested: Windows, the browser's folder window and its permission question, the page opened as a local file (`file://`), and the game client.

    node tests/test_mod_manager.mjs

## Sources

1. Chromium, [`chrome_file_system_access_permission_context.cc`](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/chrome/browser/file_system_access/chrome_file_system_access_permission_context.cc), list of blocked paths
2. Can I use, [showDirectoryPicker](https://caniuse.com/mdn-api_window_showdirectorypicker)
3. Chrome for Developers, [The File System Access API](https://developer.chrome.com/docs/capabilities/web-apis/file-system-access)
4. GitHub Docs, [Rate limits for the REST API](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)
5. GitHub Changelog, [Updated rate limits for unauthenticated requests](https://github.blog/changelog/2025-05-08-updated-rate-limits-for-unauthenticated-requests/)
6. Warcraft Wiki, [TOC format](https://warcraft.wiki.gg/wiki/.toc)
7. Wowwiki archive, [SavedVariables](https://wowwiki-archive.fandom.com/wiki/SavedVariables)

Assisted with Claude
