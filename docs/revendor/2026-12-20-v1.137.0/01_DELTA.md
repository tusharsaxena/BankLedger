Delta: LibKa0s v1.135.0 -> v1.137.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools` into a private scratch extract (commit 3a37d229). The tag is local only: `git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing (the PL-LK release of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` is not pushed). Run on `feat/2026-12-19-perf-loads-windows`, item PL-RV-BankLedger (that bundle's `M4_REVENDOR_STEP.md`). Non-interactive: no owner interview, adoption is the same run's PL-R-BankLedger (03_DECISIONS), and no GitHub issue is filed.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-16-v1.135.0`, line 1 `Delta: LibKa0s v1.134.0 -> v1.135.0`. The commit that rolled the line to v1.135.0 is `c3f50d2` ("R8B-RV1: re-vendor LibKa0s v1.135.0; standard reference v2.134.0"); `git show c3f50d2^:CLAUDE.md` names v1.134.0. Result: `ok`. No base correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.135.0 (CLAUDE.md:50).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `c3f50d2`; its CLAUDE.md names v1.135.0. They agree.
- Payload check against the claimed tag (`git -C ../LibKa0s archive v1.135.0 LibKa0s testkit`, `diff -rq`): only the `Only in <extract>/LibKa0s/media/icons` and `media/sounds/callout` lines the declarations account for.
- `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`: 41 commits, v1.136.0 (NS-LK-01, NS-FIX-2/5/7/11, NS-REV) and v1.137.0 (PL-LK-146..152, PL-LK-KIT, PL-LK-REL/REL2, PL-LK-R, PL-LK-X1/X2/X3/X5/X6/X7/X8/X9/X13, PL-LK-R2). `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit`: 33 files changed, 5520 insertions, 417 deletions. v1.136.0 was never vendored here; the range covers it.

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. The rows that differ (empty old = new file):

| File | old | new |
|---|---|---|
| `Stepper.lua` | (new) | `LibKa0s-Stepper-1.0` 1 (new major) |
| `ForeverDB.lua` | 6 | 8 |
| `ForeverDBCreatures.lua` | (new) | `CREATURES_MINOR = 2` |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR = 1` |
| `VerdictScore.lua` | 1 | 3 |
| `VerdictGear.lua` | 2 | 4 |
| `FeedPreview.lua` | 3 | 4 |
| `Skin.lua` | 19 | 20 |
| `Widgets.lua` | 33 | 34 |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR = 1` |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR = 1` |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR = 1` |
| `DebugLog.lua` | 25 | 26 |
| `DebugLogDiagnostics.lua` | 17 | 18 |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR = 1` |
| `Options.lua` | 41 | 42 |
| `OptionsTabbed.lua` | 3 | 4 |
| `OptionsScroll.lua` | 13 | 14 |
| `OptionsSkinPicker.lua` | 14 | 15 |
| `OptionsSkinPickerQueue.lua` | 3 | 4 |
| `OptionsMedia.lua` | 5 | 6 |
| `IconBrowserSources.lua` | 1 | 2 |
| `IconBrowser.lua` | 5 | 6 |

Every other file at its v1.135.0 minor. The 3b claim (v1.135.0) and the fact agree. Seven files added, one major new (Stepper), no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.137.0 extract: `diff -r --strip-trailing-cr` and `diff -r` print nothing for either payload. After the prune, only `Only in <extract>/LibKa0s/media/icons/...` and `media/sounds/...` lines remain (the declarations working). No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing was deleted by hand.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)'` outside `libs/` and `tests/`: unchanged since the v1.135.0 bundle. Moved majors this addon consumes: Widgets (SearchBox through `B:MakeSearchBox`, `modules/Browser.lua:203`), Skin (30 sites), DebugLog (`core/DebugLogSetup.lua:23`, `modules/Diagnostics.lua`), Options (26 sites), IconBrowser (4 sites), Feed (5 sites), Verdict (10 sites, through the library's own modules). ForeverDB is looked up only inside the library (`DebugLogDiagnostics.lua`); the host reads no ForeverDB and loads none (the kit's new `test_foreverdb_loads` passes). Stepper: payload only, no lookup (adoption candidate).

## 3f Kit revision
`Kit.VERSION` 76 -> 78 (`tests/_kit/framework.lua:20`). Both payloads move together in one commit, by construction (the pairing rule).

## 3g Contract delta (Blockers)
Read for the moved majors this addon consumes, from the tag's `CHANGELOG.md` v1.137.0 *What a consumer owes* lines and `docs/api/`:

1. **Widgets SearchBox typing debounce** (PL-LK-X2, CHANGELOG v1.137.0 *The search box's typing debounce*; `LibKa0s/WidgetsSearchBox.lua:65`, `:294` `lib.SearchFlush`). `onChange` now runs 0.15 s after the last typed key. The host's own 0.2 s `ScheduleApplyFilter` (`modules/Browser.lua:479`) sits behind `onChange` (`:893-897`), so in the client a typed key now applies after both (0.15 s + 0.2 s). Not a breakage on screen, but a slower filter: recorded for PL-R-BankLedger (drop the host's timer or pass `debounce = 0` deliberately). Headless: `tests/test_autocomplete.lua`'s `typeText` fired the mock timers once, which ran the library's debounce and left the host's newly armed one queued; `Search: a query with stray whitespace…` read 7 rows for 2. **Fixed in the re-vendor commit:** `typeText` calls `SearchFlush(B._search)` before the timers run (never `debounce = 0` to keep a test green).
2. **Skin:Repaint paints only shown frames** (PL-LK-X3, CHANGELOG *A skin change paints what is shown*). No host suite reads a hidden frame's paint after a skin change; both profiles stay green. Nothing to fix.
3. **DebugLog degraded stub parity** (DebugLog 26 / DebugLogDiagnostics 18 / DebugLogTiming 1). `tests/test_libka0s.lua`'s `assertSurfaceParity` case went red: `CancelReport`, `OpenTimer`, `TimingNote`, `TimingSection`, `Timings`, `WatchLongFrames` missing. **Fixed:** no-op members in `core/DebugLogSetup.lua`'s library-absent stub (the cancel answers 0, the timer a handle whose `Mark`/`Done` do nothing).
4. **Options degraded stub parity** (Options 42 / OptionsTabbed 4). `ViewSwitch`, `ForgetTabs` missing. **Fixed:** `settings/OptionsSetup.lua`'s stub gains both (ViewSwitch runs its function).
5. **Kit suite inventory** (PL-LK-KIT): `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` added to `tests/run.lua`.
6. ForeverDB `vendorInfo` limit (PL-LK-146) and Verdict scorer TTL (PL-LK-152): not reached by this addon. Nothing to fix.

No `__Attach*` member the host supplies changed its call site.

## 3h Span
The audit's listing (horizon 2026-08-25, payload paths plus provenance rolls) against the store: no vendored tag is unrecorded. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:51`, directly under the provenance line, kept as is (21 names). The release draws no new art this addon declares. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line (no line means none).

## 3j Whole-folder icon tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests` outside `_kit/`: `tests/test_mediasetup.lua:155,166` and `tests/test_libka0s.lua:739` read declared names only. No blocker.
