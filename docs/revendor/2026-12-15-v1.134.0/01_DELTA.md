Delta: LibKa0s v1.133.0 -> v1.134.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools` into a private scratch extract (commit e977ef52). The tag is local only: `git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing, because the M1 release of the fade and folded-marker run is not pushed. Run on `feat/2026-12-15-fade-fold-marker`, item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (plan calls C1-C8). No owner interview: the run decides adoption (C8), recorded in 03_DECISIONS.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-14-v1.133.0`, line 1 `Delta: LibKa0s v1.132.0 -> v1.133.0`. The commit that rolled the line to v1.133.0 is `3ae3954` ("RV133-BL: re-vendor LibKa0s v1.133.0"); its parent's CLAUDE.md names v1.132.0. Result: `BankLedger  2026-12-14-v1.133.0  base v1.132.0  vendored-before v1.132.0@3ae3954  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.133.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `3ae3954`; its CLAUDE.md names v1.133.0. They agree.
- Payload before the copy equals the library at v1.133.0: `diff -rq --strip-trailing-cr <v1.133.0 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/...` lines (undeclared icons, unshipped sounds); `testkit` against `tests/_kit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`: 7 commits (`dad7f028` LK-FOLD, `0605e005` LK-FADE, `c3d7a6a8` LK-REV, `fda63234` / `c80e28ef` / `a7d4b3a8` LK-REL, plus the merge `c0f12ea0` and `dae90103` LK-139's releasing.md line). `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit`: 15 files changed, 932 insertions(+), 44 deletions(-).

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. The rows that differ:

| File | old | new |
|---|---|---|
| `WaypointArrow.lua` | 4 | 5 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | 9 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | 6 |
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | 2 |
| `DebugLog.lua` | 24 | 25 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | 14 |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | 5 |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | 8 |

Every other file at its v1.133.0 minor. The 3b claim (v1.133.0) and the fact agree. One file added (`WidgetsFade.lua`), no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.134.0 extract: `diff -r --strip-trailing-cr` and `diff -r` print nothing for either payload. After the prune, only `Only in <extract>/LibKa0s/media/...` lines remain (the declaration working). No `Only in libs/LibKa0s` or `Only in tests/_kit` line.

## 3e Consumption map
Unchanged since the v1.133.0 bundle (17 majors looked up from `core/`, `modules/`, `settings/`). Moved majors this addon consumes: Widgets (`modules/Browser.lua:5`), Options (`settings/OptionsSetup.lua:26`), DebugLog (`core/DebugLogSetup.lua:23`), Sim (`core/SimSetup.lua:38`, the step panel). Export, Perf, IconBrowser and WaypointArrow are not looked up here (the export window is the addon's own; no Perf, by the settled `performance-§12` exemption).

## 3f Kit revision
```
new: testkit/framework.lua:20:Kit.VERSION = 76
old: tests/_kit/framework.lua:20:Kit.VERSION = 75
```
Revision 76 sets `LIBKA0S_FADE_MODE = "instant"` in `mock_base.lua`. Both payloads copied whole in one commit (the pairing rule). No suite here pins `KIT_VERSION`.

## 3g Contract delta and Blockers
Moved majors intersected with consumed majors: Widgets (32.4.7.19.3.8.8.9.6.2.3.1.1), Options (41.5.48...5.2), DebugLog (25.17.2.6), Sim (9.3.13.8).

- **Library windows answer a logical IsShown** (DebugLog 25, SimPanelRender 8): `D:IsShown()` and the sim panel's `IsPanelShown` are false from the start of a fade-out. Host readers: `core/Database.lua:426` (`if D:IsShown() then D:Hide() end`, a hide that is harmless to skip once a fade-out runs) and `modules/Diagnostics.lua:277` (a report line). Neither reads it right after its own hide. Not a blocker.
- **Options degraded-stub parity**: `tests/test_surface_parity.lua` "LibKa0s-Options degraded: the stub carries the live surface" goes red after the copy: `FadeRows is missing (live: function)`. **Blocker, fixed in the re-vendor commit**: `settings/OptionsSetup.lua`'s stub answers `FadeRows = function() return {} end`.
- `grep -rnE 'HEADER_MINOR|COPY_MINOR|PANEL_MINOR|RENDER_MINOR' tests --include='*.lua' | grep -v /_kit/`: no minor pin of a moved file.
- `grep -rn '__Attach[A-Za-z]*' core modules settings`: no host call site.

Baseline gate before the copy: Retail 1951 passed, 0 failed, 4 skipped; Forever 1929 / 0 / 26; luacheck 0/0 in 139 files.

## 3h Span
The audit's walk against every bundle's recorded tag prints nothing: v1.133.0 has its bundle. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line, kept as is (21 names). The fade draws no art and the fold's marker is a FontString, so no name is added. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line: `prune-icons: .: sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:739` opens `info.tga` (declared), `tests/test_mediasetup.lua:155` opens declared names only. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua`. No mirror.
