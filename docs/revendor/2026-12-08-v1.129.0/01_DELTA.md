Delta: LibKa0s v1.124.1 -> v1.129.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag object a47890cf, commit 1e8cca11, pushed: `git -C ../LibKa0s ls-remote --tags origin v1.129.0`). Run under Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item RV-BankLedger (its `01_SPEC.md` §6). That run pre-decides the adoptions and routes every decline to its `DECLINES.md` (owner ruling: no GitHub issue). This commit also settles BLS-15 (the shadowed v1.124.1 payload), deferred to this re-vendor by M5.

## Step 0 pre-flight
This addon's newest single-tag bundle is `2026-12-02-v1.124.1`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`. The provenance line before that re-vendor (`git show e9d5594^:CLAUDE.md`) named v1.124.0. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.124.1 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `e9d5594`; its CLAUDE.md names v1.124.1. No CLAUDE.md roll since. They agree.
- Payload before the copy equals the library at v1.124.1: `diff -rq --strip-trailing-cr <v1.124.1 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media/...` lines (icons and sounds not declared); `tests/_kit` against `testkit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`: 69 commits (v1.125.0, v1.126.0, v1.127.0, v1.128.0 and v1.129.0). `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit`: 56 files changed, 3727 insertions(+), 610 deletions(-).

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.129.0)
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line, changed rows only:
```
Core.lua                 20 -> 21        CorePixel.lua            2 -> 3
TooltipBlock.lua          1 -> 2         Lifecycle.lua            3 -> 4
Bus.lua                   2 -> 3         Schema.lua               3 -> 4
ForeverDB.lua             4 -> 6         Recipes.lua              new, 2
RecipesForever.lua      new, 1           GatherNodes.lua          new, 1
Verdict.lua               3 -> 4         VerdictSettings.lua      2 -> 3
Toast.lua                 4 -> 5         Feed.lua                 4 -> 5
FeedModel.lua             6 -> 8         FeedRow.lua              5 -> 8
FeedRowFit.lua            2 -> 3         FeedPreview.lua          2 -> 3
CalloutSettings.lua       6 -> 7         Charts.lua               3 -> 4
Skin.lua                 18 -> 19        SkinAce.lua              9 -> 10
Widgets.lua              31 -> 32        WidgetsDragHandle.lua   18 -> 19
WidgetsCopyWindow.lua     7 -> 8         WidgetsHeader.lua        3 -> 4
WidgetsDragPlace.lua      2 -> 3         Export.lua               new, 1
ExportWindow.lua        new, 1           DebugLog.lua            23 -> 24
DebugLogDiagnostics.lua  15 -> 17        DebugLogGates.lua        1 -> 2
Slash.lua                23 -> 24        Launcher.lua            11 -> 12
Options.lua              39 -> 40        OptionsWidgets.lua      46 -> 47
OptionsAppearance.lua     7 -> 8         OptionsSkinPickerQueue.lua 1 -> 2
OptionsMedia.lua          4 -> 5         OptionsIconChooser.lua   1 -> 2
IconBrowser.lua           3 -> 4         IconBrowserLease.lua     new, 1
Perf.lua                 16 -> 17        Sim.lua                  6 -> 7
SimPanel.lua             11 -> 12        SimPanelRender.lua       4 -> 5
```
New files: `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua` (the new major `LibKa0s-Recipes-1.0`, v1.127.0), `Export.lua`, `ExportWindow.lua` (the new major `LibKa0s-Export-1.0`, v1.129.0) and `IconBrowserLease.lua` (the #128 peel). No file removed. `NEEDS_*` lines: only `Recipes.lua`'s new `NEEDS_CORE = 1` (and a comment line in `ExportWindow.lua` saying it has none); no existing floor rises. No cross-major skew: the copy is whole-folder.

## 3d Diffs
Before the copy, against the v1.129.0 extract (`diff -rq --strip-trailing-cr`, `media/` lines aside): content differs in 42 library files and the six new files are absent. `tests/_kit` against `testkit`: `README.md`, `framework.lua`, `mock_base.lua`, `mock_foreverdb.lua`, `mock_paint.lua` and `mock_record.lua` differ; `flush_notes.lua` and `mock_recipes.lua` are new. No `Only in libs/LibKa0s` and no `Only in tests/_kit` line: nothing removed upstream survives here. After `cp -r` of both payloads, before the prune: `diff -r --strip-trailing-cr` is empty in both directions for both payloads.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings`: unchanged since the v1.124.0 bundle (Bus, Compat, Core, DebugLog, Env, Item, Launcher, Lifecycle, Media, Options, Pool, Schema, Sim, Skin, Slash, Tooltip, Widgets; 17 majors). Of the majors that moved, this addon looks up Core, Lifecycle, Bus, Schema, Skin, Widgets, DebugLog, Slash, Launcher, Options and Sim. Unconsumed and moved: TooltipBlock, ForeverDB, Verdict, Toast, Feed, Callout, Charts, IconBrowser, Perf (declined structurally, `docs/performance.md`), and the new Recipes and Export.

## 3f Kit revision
```
old: tests/_kit/framework.lua:20:Kit.VERSION = 68
new: testkit/framework.lua:20:Kit.VERSION = 72
```
Revisions 69 (the ForeverDB fixture's ore), 70 (`mock_recipes.lua`), 71 (`Kit.run{ afterSuite }`) and 72 (`Kit.flushNotes`, a cheaper `M.__fire`, `M.__hooks` / `M.__fireHooks`, receivers named `_`). Both payloads copied whole in one commit (the pairing rule). CLAUDE.md's kit sentence moves 68 -> 72. No suite here pins `KIT_VERSION`.

## 3g Contract delta and Blockers
Majors read: the eleven of 3e that moved. Sources: the tag's CHANGELOG blocks v1.125.0 to v1.129.0 and their *What a consumer owes* lines.
- **LKA-7 bumps** (Core 21, Lifecycle 4, Bus 3, Schema 4, Skin 19 in part, SkinAce 10, WidgetsDragHandle 19, WidgetsCopyWindow 8, DebugLog 24, DebugLogDiagnostics 17, Slash 24, Launcher 12, Options 40, Perf 17): unread receivers renamed `_`; "No member, argument, return value, string or floor moves". Colon calls land unchanged.
- **Opt-in surfaces, nothing owed unless adopted**: CorePixel 3 `Core.PixelStop` / `RefreshPixels`; Widgets 32 `Footer{ pixelStopAt }`; WidgetsDragPlace 3 `place.width`; WidgetsHeader 4 `btn:SetTint`; OptionsWidgets 47 `TextRow{ gapBelow }`, `Section{ gapAbove }`, function tooltips; OptionsMedia 5 `lib.CreateMediaPicker`; OptionsSkinPickerQueue 2 `O.SkinNoticeArm`; Slash 24 descriptor `isPerfHeld` (and the instance member `Sl:PerfHeldLine`); Sim 7 / SimPanel 12 `panel.onShown`, `panel.close = false`; DebugLogGates 2 descriptor `unchangedSuffix`; Skin 19 `Escape`. These are Step 5's.
- **Function tooltips**: "a host test hard-coding `type(row.tooltip) == "string"` must accept a function answering a string". `tests/test_keybinds.lua:76` and `tests/test_profiles.lua:769` assert host-authored string tooltips this addon writes; no row here passes a function, so neither is wrong.
- **ForeverDB 6** answers `false, "combat"` in combat: no lookup site here (3e).
- **Stub-parity blockers** (found by the gate after the copy, fixed in this commit, both expected by the class 3g describes):
  - Skin 19 adds `Escape` to the owner facade. `tests/test_surface_parity.lua` holds the degraded facade in `core/SkinSetup.lua` to the live one key for key, with nothing ignored, so it went red (`Escape is missing (live: function)`). Fixed by adding `S.Escape` to the degraded facade, from the host copy, writing the library's bytes (`libs/LibKa0s/Skin.lua`, `lib.Escape`); a new case pins `|cffffd100Ledger|r` and the colorless fallback.
  - Options 40 adds `SkinNoticeArm` to every instance. The Options by-name parity case went red (`SkinNoticeArm is missing`). It is live-only: the adoption reaches for it by type before arming, and without the library there is no skin notice to ask. Added to that case's `IGNORE` with the reason.
- Exact-minor pins: none. `grep -n 'KIT_VERSION\|MODULES\|\.MINOR' tests/*.lua` finds only floors (`tests/test_libka0s.lua` Core >= 10; DebugLog's registered-minor read), which hold. `tests/run.lua` derives the library file list from `LibKa0s.xml` (`Loader.xmlFiles`), so the six new files need no hand-typed list here.
- Doc lines stating the bundled version as current: CLAUDE.md:49 (provenance) and CLAUDE.md:52 (kit revision). The "kit revision 68" mentions at `DEPENDENCIES.md:143`, `docs/testing.md:292` and `tests/run.lua:52` name the revision that brought the TOC-path gate; they are history and stay.

**Blockers**: the two stub-parity cases above, fixed in this commit. None needed a decision.

## 3h Span
The audit's walk (payload commits plus provenance rolls since the store's horizon, 2026-08-25) against every bundle's recorded tag lists no unrecorded tag. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line: `LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, export, eye, info, lock, move, reset, search, settings, sort-down, sort-up, unlock, volume-high.` (19 names, every one present at the tag). Kept as is: the tag's *Library-drawn icons are the host's to declare* table (`docs/releasing.md`) adds no name this addon's surfaces draw. The tag's `tools/prune-icons.lua` pruned after the copy.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only. No blocker.
