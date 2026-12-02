Delta: LibKa0s v1.124.0 -> v1.124.1

Recorded before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit tools` (tag commit 2189d2e0, pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`, item RV1241-BL (its `00_PLAN.md`). The release adds no surface, so this re-vendor holds no interview, writes no `02_CANDIDATES.md` to `04_EXECUTION_PLAN.md`, and files no issue.

## Step 0 pre-flight
This addon's newest single-tag bundle is `2026-12-01-v1.124.0`, line 1 `Delta: LibKa0s v1.114.0 -> v1.124.0`. The provenance line before that re-vendor (`53b01bc^`) named v1.114.0. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` names v1.124.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `53b01bc`; its CLAUDE.md names v1.124.0. They agree.
- Payload before the copy equals the library at v1.124.0: `diff -rq --strip-trailing-cr` of `libs/LibKa0s` against a v1.124.0 extract prints only `Only in <extract>/LibKa0s/media/...` lines (icons and sounds not declared), and of `tests/_kit` prints nothing (payload matches).
- `git -C ../LibKa0s log --oneline v1.124.0..v1.124.1`: 6 commits (two merges, the SD124-LK docs sync, and the three v1.124.1 commits). `git -C ../LibKa0s diff --stat v1.124.0 v1.124.1 -- LibKa0s testkit`: 8 files changed, 63 insertions(+), 18 deletions(-).

## 3b/3c Per-file minors that moved (old = this addon before the copy, new = v1.124.1)
```
WidgetsDragPlace.lua  old: PLACE_MINOR = 1          new: PLACE_MINOR = 2
Feed.lua              old: Feed-1.0, 3              new: Feed-1.0, 4
FeedModel.lua         old: MODEL_MINOR = 5          new: MODEL_MINOR = 6
FeedRow.lua           old: ROW_MINOR = 4            new: ROW_MINOR = 5
FeedRowFit.lua        old: FIT_MINOR = 1            new: FIT_MINOR = 2
FeedInput.lua         old: INPUT_MINOR = 2          new: INPUT_MINOR = 3
FeedPreview.lua       old: PREVIEW_MINOR = 1        new: PREVIEW_MINOR = 2
Callout.lua           old: Callout-1.0, 6           new: Callout-1.0, 7
```
Widgets itself stays minor 31; its version key becomes 31.4.7.18.3.8.8.7.3.2.2 (the DragPlace secondary 1 -> 2). Feed key 4.6.5.2.3.2, Callout key 7.1.1.6. No file added or removed, no new major or secondary. `NEEDS_*` lines unchanged (`Feed.lua` `NEEDS_CORE = 20`, `Callout.lua` `NEEDS_CORE = 1`), so no floor rises. No cross-major skew.

## 3d Diffs
Before the copy, against the v1.124.1 extract (`diff -rq --strip-trailing-cr`, `media/` lines aside): content differs in exactly the 8 library files above. `tests/_kit` against `testkit`: nothing. No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings`: unchanged since the v1.124.0 bundle (Bus, Compat, Core, DebugLog, Env, Item, Launcher, Lifecycle, Media, Options, Pool, Schema, Sim, Skin, Slash, Tooltip, Widgets). Of the majors that moved, this addon looks up Widgets (whose DragPlace secondary it does not call). Feed and Callout are unconsumed.

## 3f Kit revision
```
old: tests/_kit/framework.lua:20:Kit.VERSION = 68
new: testkit/framework.lua:20:Kit.VERSION = 68
```
Unchanged. Both payloads copied whole in one commit regardless. CLAUDE.md's kit sentence stays at 68.

## 3g Contract delta and Blockers
- Every change is private: each `finite` number reader in WidgetsDragPlace, the six Feed files and Callout asks `issecretvalue` before it compares (a secret number answers `"number"` to `type()` in the client and raises on compare). No member is added, removed or changed in shape or contract.
- Exact-minor pins: none. `grep` over `tests/` (outside `_kit`) finds no pin of a Widgets, WidgetsDragPlace, Feed or Callout minor or version key; the floors (`tests/test_libka0s.lua` Core >= 10, DebugLog >= 4; `tests/test_libka0s_slash.lua` Slash >= 5) do not move, and `tests/run.lua` derives the library file list from `LibKa0s.xml`.
- Doc lines stating the bundled version as current: CLAUDE.md:49 only (the provenance line, rolled by the copy). `docs/smoke-tests.md:2119`, `:2123` and `:2129` name v1.114.0 and v1.124.0 as the run that added a section; they are history and stay.

**Blockers**: none.

## 3h Span
The audit's walk (payload commits plus provenance rolls since the store's horizon) against every bundle's recorded tag lists no unrecorded tag. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line: `LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, export, eye, info, lock, move, reset, search, settings, sort-down, sort-up, unlock, volume-high.` (19 names). Kept as is; the release changes no library-drawn icon. The tag's `tools/prune-icons.lua` prunes after the copy.

## 3j Whole-icon-folder tests
Unchanged since the v1.124.0 bundle: none.
