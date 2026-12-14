Delta: LibKa0s v1.132.0 -> v1.133.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.133.0 LibKa0s testkit tools` into a private scratch extract (commit 07813e50). The tag is local only: `git -C ../LibKa0s ls-remote --tags origin v1.133.0` prints nothing, because the M6 release of the 2026-12-13 issue batch is not pushed yet. Run on `feat/2026-12-13-issue-batch`, item RV133-BL of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`. No owner interview: the run lead decides adoption, and the window adoption is the separate MIN-BL item.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-13-v1.132.0`, line 1 `Delta: LibKa0s v1.131.1 -> v1.132.0`. The commit that rolled the line to v1.132.0 is `4f66ea0`; its parent's CLAUDE.md names v1.131.1 (`git show 4f66ea0^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: `BankLedger  2026-12-13-v1.132.0  base v1.131.1  vendored-before v1.131.1@4f66ea0  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.132.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit`, is `4f66ea0` ("RV-BL: re-vendor LibKa0s v1.132.0 (kit revision 75)"); its CLAUDE.md names v1.132.0. They agree.
- Payload before the copy equals the library at v1.132.0: `diff -rq --strip-trailing-cr <v1.132.0 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons, unshipped sounds); the same diff for `testkit` against `tests/_kit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.132.0..v1.133.0`: 4 commits, all LK-139 (`183b1cdf` characterization, `cd765532` the console fold, `39231f1e` v1.133.0, `07813e50` the release record). `git -C ../LibKa0s diff --stat v1.132.0 v1.133.0 -- LibKa0s testkit`: 1 file changed (`LibKa0s/DebugLogWindow.lua`), 93 insertions(+), 10 deletions(-).

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. The one row that differs:

| File | old | new |
|---|---|---|
| `DebugLogWindow.lua` | `WINDOW_MINOR = 5` | `6` |

Every other file at its v1.132.0 minor. The 3b claim (v1.132.0) and the fact agree. No file added, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.133.0 extract: `diff -r --strip-trailing-cr` and `diff -r` print nothing for either payload. After the prune, only the `Only in <extract>/LibKa0s/media/...` lines remain (the declaration working). No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing removed upstream survives here.

## 3e Consumption map
Unchanged since the v1.132.0 bundle. The moved major, DebugLog, is consumed: `core/DebugLogSetup.lua:23` (`LibStub("LibKa0s-DebugLog-1.0", true)`); the addon wires the console (`/bl debug`, the diagnostics report).

## 3f Kit revision
```
new: testkit/framework.lua:20:Kit.VERSION = 75
old: tests/_kit/framework.lua:20:Kit.VERSION = 75
```
The kit did not move. Both payloads are still copied whole in one commit (the pairing rule: `vendor_sync.lua` compares both against the one tag the provenance line names).

## 3g Contract delta and Blockers
Moved majors intersected with consumed majors: DebugLog (key 24.17.2.6, `docs/api/DebugLog/version-24.17.2.6-docs.md`).

- **DebugLogWindow 6** (LK-139): the console's title bar passes `HeaderButtons` the stock `spec.minimize`, so it reads Copy | Clear | minimize | settings | close, and one `W.Fold` folds it to its title bar. The tag's CHANGELOG *What a consumer owes*: nothing to adopt; a suite pinning `titleBarOffsets` re-pins Clear and Copy one slot further in, naming this addon's `tests/test_libka0s.lua`.
- Re-pin owed and made in the re-vendor commit: `tests/test_libka0s.lua` "LibKa0s-DebugLog ... titleBarOffsets" case, Clear -54 -> -78 and Copy -78 -> -102 (the fallback word's figure -102 -> -126 in its message and comment).
- The mark draws its `minimise` / `expand` faces through `lib.HeaderButton` with the console's `owner`, so from the host's copy (`WidgetsHeader.lua` `buildMinimize`, `icon = "minimise"`; `setMinimized` swaps to `expand`). The tag's *Library-drawn icons are the host's to declare* table does not list them yet, but a host that wires the console draws them, the same way it draws `copy` and `clear`. Not declaring them would leave the console's new mark blank (a pruned icon still resolves to a path). Fixed in the re-vendor commit: both names added to the declaration (3i), and `tests/test_mediasetup.lua` lists them among the marks the library draws for this addon.
- `grep -rnE 'WINDOW_MINOR|DebugLogWindow' tests --include='*.lua' | grep -v /_kit/`: no minor pin (the `DebugLogWindow` hits are comments).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host call site.

**Blockers:** the console offset pin and the two undeclared icons above, both fixed in the re-vendor commit. Baseline gate before the copy: Retail 1927 passed, 0 failed, 4 skipped; Forever 1905 passed, 0 failed, 26 skipped; luacheck 0/0 in 138 files.

The prose gate (localization-§5) flags `minimis` in CLAUDE.md and `tests/test_mediasetup.lua`: the library's catalog key `minimise`. Waived per file and per word in `tests/prose_waivers.lua`, with the reason, in the re-vendor commit.

## 3h Span
The audit's walk against every bundle's recorded tag (`grep -vxF -f recorded.txt vendored.txt`) prints nothing: v1.131.1 has its span bundle (`2026-12-13-v1.131.1-v1.131.1`) and v1.132.0 its own. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line. Decided by the run: 19 names plus `expand` and `minimise`, 21 names, for the debug console's mark (3g) and, from MIN-BL, the ledger window's and the session window's marks. The tag's `media/icons/CREDITS.txt` names only `dash.tga` as non-Open-Iconic, so both new files are Open Iconic marks. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line, so the prune removes every voice pack again (`prune-icons: .: sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`). `git status` after the prune shows only `expand.tga` and `minimise.tga` added under `libs/LibKa0s/media/icons/`.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua`. No mirror.
