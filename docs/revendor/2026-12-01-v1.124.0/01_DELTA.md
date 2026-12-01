Delta: LibKa0s v1.114.0 -> v1.124.0

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858, pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-BL (its `00_PLAN.md`, M1). That run decided candidates and adoptions upfront, so this re-vendor holds no interview and files no issue. Milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle.

## Step 0 pre-flight
This addon's newest single-tag bundle is `2026-11-25-v1.114.0`, line 1 `Delta: LibKa0s v1.113.0 -> v1.114.0`. The provenance line before that re-vendor (`1604084^`) named v1.113.0. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.114.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `1604084` ("SF-BL-01: Re-vendor LibKa0s v1.114.0"); its CLAUDE.md names v1.114.0. `git log 1604084..HEAD -- CLAUDE.md` lists no later roll. They agree.
- Payload before the copy equals the library at v1.114.0: `diff -rq --strip-trailing-cr` of `libs/LibKa0s` against a v1.114.0 extract prints only `Only in <extract>/LibKa0s/media/...` lines (icons and sounds not declared), and of `tests/_kit` prints nothing (payload-matches).
- `git -C ../LibKa0s log --oneline v1.114.0..v1.124.0`: 85 commits. `git -C ../LibKa0s diff --stat v1.114.0 v1.124.0 -- LibKa0s testkit`: 45 files changed, 12582 insertions(+), 273 deletions(-).

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.124.0)
The constants this addon carried matched v1.114.0's, so the line and the bytes agreed. 3c's loop over the tag's `LibKa0s.xml` (107 files), printing only the files whose constant moved:
```
CorePixel.lua            old: PIXEL_MINOR = 1        new: PIXEL_MINOR = 2
Tooltip.lua              old: Tooltip-1.0, 1         new: Tooltip-1.0, 2
TooltipBlock.lua         old: (none)                 new: TooltipBlock-1.0, 1
ForeverDB.lua            old: ForeverDB-1.0, 1       new: ForeverDB-1.0, 4
Verdict.lua              old: (none)                 new: Verdict-1.0, 3
VerdictConstants.lua     old: (none)                 new: CONSTANTS_MINOR = 1
VerdictClassData.lua     old: (none)                 new: CLASSDATA_MINOR = 1
VerdictTierTokens.lua    old: (none)                 new: TIERTOKENS_MINOR = 1
VerdictEvaluate.lua      old: (none)                 new: EVALUATE_MINOR = 1
VerdictReads.lua         old: (none)                 new: READS_MINOR = 1
VerdictCollect.lua       old: (none)                 new: COLLECT_MINOR = 1
VerdictFacts.lua         old: (none)                 new: FACTS_MINOR = 1
VerdictScore.lua         old: (none)                 new: SCORE_MINOR = 1
VerdictGear.lua          old: (none)                 new: GEAR_MINOR = 2
VerdictSettings.lua      old: (none)                 new: SETTINGS_MINOR = 2
Feed.lua                 old: (none)                 new: Feed-1.0, 3
FeedModel.lua            old: (none)                 new: MODEL_MINOR = 5
FeedRow.lua              old: (none)                 new: ROW_MINOR = 4
FeedRowFit.lua           old: (none)                 new: FIT_MINOR = 1
FeedInput.lua            old: (none)                 new: INPUT_MINOR = 2
FeedPreview.lua          old: (none)                 new: PREVIEW_MINOR = 1
Media.lua                old: Media-1.0, 13          new: Media-1.0, 14
Widgets.lua              old: Widgets-1.0, 30        new: Widgets-1.0, 31
WidgetsDragHandle.lua    old: DRAG_MINOR = 17        new: DRAG_MINOR = 18
WidgetsHeader.lua        old: HEADER_MINOR = 2       new: HEADER_MINOR = 3
WidgetsDragPlace.lua     old: (none)                 new: PLACE_MINOR = 1
DebugLogDiagnostics.lua  old: DIAG_MINOR = 12        new: DIAG_MINOR = 15
Options.lua              old: Options-1.0, 38        new: Options-1.0, 39
OptionsTabs.lua          old: TABS_MINOR = 17        new: TABS_MINOR = 18
OptionsSwitch.lua        old: SWITCH_MINOR = 1       new: SWITCH_MINOR = 2
OptionsIconChooser.lua   old: (none)                 new: CHOOSER_MINOR = 1
IconBrowser.lua          old: BROWSER_MINOR = 2      new: BROWSER_MINOR = 3
Sim.lua                  old: Sim-1.0, 5             new: Sim-1.0, 6
```
New majors: ForeverDB minors 2-4 over this addon's 1, and Verdict, Feed and TooltipBlock new. New secondaries: `WidgetsDragPlace.lua` (after `WidgetsBar.lua`) and `OptionsIconChooser.lua` (after `OptionsMedia.lua`). None is removed. The one new `NEEDS_*` line is `Feed.lua`'s `NEEDS_CORE = 20`, which the tag's own `Core.lua` (minor 20) meets, so no floor rises over what ships. No cross-major skew.

## 3d Diffs
Before the copy, against the v1.124.0 extract (`diff -rq --strip-trailing-cr`, `media/` lines aside): content differs in 14 shipped library files (`CorePixel`, `DebugLogDiagnostics`, `ForeverDB`, `IconBrowser`, `LibKa0s.xml`, `Media`, `Options`, `OptionsSwitch`, `OptionsTabs`, `Sim`, `Tooltip`, `Widgets`, `WidgetsDragHandle`, `WidgetsHeader`) and 7 kit files (`README.md`, `bindings_xml.lua`, `framework.lua`, `inventory.lua`, `mock_foreverdb.lua`, `run-automated-tests.sh`, `vendor_sync.lua`). `Only in <extract>` for the 20 new library files above and for `testkit/test_toc_paths.lua` and `testkit/toc_paths.lua`. Every other line is `Only in <extract>/LibKa0s/media/...` (icons and sounds not declared). No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings`: Bus, Compat, Core, DebugLog, Env, Item, Launcher, Lifecycle, Media, Options, Pool, Schema, Sim, Skin, Slash, Tooltip (`core/Util.lua:403`, `modules/Browser_Chrome.lua:80`) and Widgets. (Corrected in RV124A-BL: an earlier list here also named Callout, Charts, Perf, WaypointArrow and IconBrowser, which only the library's own files look up, and said 21 new library files in 3d where there are 20: TooltipBlock, the eleven Verdict files, the six Feed files, `WidgetsDragPlace.lua` and `OptionsIconChooser.lua`.) Of the majors that moved, this addon looks up Core, DebugLog, Media, Options, Sim, Tooltip and Widgets. ForeverDB, Verdict, Feed and TooltipBlock are unconsumed (this addon removed its ForeverDB feature in the v1.115.0 run; `DebugLogDiagnostics.lua:311` reads ForeverDB inside the library only).

## 3f Kit revision
```
old: tests/_kit/framework.lua:20:Kit.VERSION = 62
new: testkit/framework.lua:20:Kit.VERSION = 68
```
Both payloads copied whole in one commit, as the pairing rule requires. CLAUDE.md's kit sentence rolls 62 -> 68 with the provenance line. Revision 68 adds the `test_toc_paths` gate (`testkit/test_toc_paths.lua`, `testkit/toc_paths.lua`), and its inventory fails until the consumer declares that suite.

## 3g Contract delta and Blockers
- Tooltip 1 -> 2 (`docs/api/Tooltip/version-2-docs.md`, "What a consumer owes at its re-vendor: nothing"): `PlaceOr`, `FollowGrowth`, `HideFor` and `ShowLines` are additions; no existing member changes. Adoption is M2's.
- Options 38 -> 39 (`OptionsIconChooser.lua`): attaches `O.IconChooser`, `O.IconChooserLease`, `O.IconChooserStandDown`, `O.IconChooserStandUp` and `O.IconChooserIsStoodDown` to every Options instance. `tests/run.lua` makes `NS.Helpers` (an Options instance) the live side of the Options surface-parity case, so the degraded `Helpers` stub no longer carries the whole live surface. OptionsTabs 18 lifts the banner act cap from 3 to 4 (no member change; this addon passes no acts).
- Widgets 31, WidgetsDragHandle 18, WidgetsHeader 3, Media 14, Sim 6, CorePixel 2, IconBrowser 3, DebugLogDiagnostics 15: additive per the library CHANGELOG (v1.115.0 to v1.124.0) and its *Re-vendor notes (`REL-01`)*. This addon carries no exact minor pin: `tests/test_libka0s.lua:64` (Core >= 10), `:455` (DebugLog >= 4) and `tests/test_libka0s_slash.lua:69` (Slash >= 5) are floors, there is no majors table, and `tests/run.lua:62` derives the library file list from `LibKa0s.xml` (`Loader.xmlFiles`).
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

**Blockers** (fixed in the re-vendor commit):
1. `tests/run.lua` SUITES (lines 23-52) gains `{ name = "test_toc_paths", dir = "tests/_kit/" }`. Kit 68's inventory fails without it.
2. `BankLedger.toc:64`: the comment names the retired `modules/DebugLog.lua`, and kit 68's `test_toc_paths` fails on it (named by the library's REL-01 notes). Reworded so it names no retired path.
3. `tests/test_surface_parity.lua:281-285` (Options IGNORE): the five `O.IconChooser*` names join the list with a comment. BankLedger calls none of them, so they are ignored rather than stubbed. `O.__iconChooserLease` is skipped by the `__` prefix.
4. `CLAUDE.md:52`: the kit revision sentence rolls 62 -> 68 with the provenance line.

No blocker needs a decision. The discovery's PlaceOr re-pin (`tests/test_tooltip_place.lua:268`) is owed only if M2 adopts PlaceOr, and is not touched here.

## 3h Span
The 3h listing (horizon 2026-08-25, the audit's walk plus the CLAUDE.md rolls) prints nothing: every tag this addon vendored has a bundle. No span bundle.

## 3i Icons
`grep -n 'LibKa0s icons:' CLAUDE.md`: line 50, directly under the provenance line; kept unchanged (19 names). The re-vendor draws no new library icon. The owner's in-client smoke stays the backstop for a forgotten name.

## 3j Whole-folder icon tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua'` (outside `_kit`): `tests/test_libka0s.lua:738` opens the declared `info.tga`, and `tests/test_mediasetup.lua:154` loops over declared names only. Neither is a blocker. Dead stub mirrors: `grep -rn '__releaseChrome'` finds only a history comment (`settings/OptionsSetup.lua:190`).
