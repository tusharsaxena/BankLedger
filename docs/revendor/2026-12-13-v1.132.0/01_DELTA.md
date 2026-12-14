Delta: LibKa0s v1.131.1 -> v1.132.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools` into a private scratch extract (commit 0c70eaf4). The tag is local only: `git -C ../LibKa0s ls-remote --tags origin v1.132.0` prints nothing, because the M1 release of the 2026-12-13 issue batch is not pushed yet. Run on `feat/2026-12-13-issue-batch`, item RV-BL of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (M2: re-vendor v1.132.0 into every roster addon, adopt LibKa0s#138 where test or sim shows the player, fix this repo's open LibKa0s#135 rows). No owner interview: the run lead decides adoption, and declines are bundle lines here, never GitHub issues.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-10-v1.131.0`, line 1 `Delta: LibKa0s v1.130.1 -> v1.131.0`. The commit that rolled the line to v1.131.0 is `b58d8d4`; its parent's CLAUDE.md names v1.130.1. Result: `BankLedger  2026-12-10-v1.131.0  base v1.130.1  vendored-before v1.130.1@b58d8d4  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.131.1 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `c276c17` ("RV-1311: re-vendor LibKa0s v1.131.1"); its CLAUDE.md names v1.131.1. They agree.
- Payload before the copy equals the library at v1.131.1: `diff -rq --strip-trailing-cr <v1.131.1 extract>/LibKa0s libs/LibKa0s` prints only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons, unshipped sounds); the same diff for `testkit` against `tests/_kit` prints nothing.
- `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0`: 10 commits (LK-138, LK-137, LK-136, LK-135, LK-FP, LK-TABS, LK-EUI, LK-REV, and the two LK-TAG commits). `git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit`: 11 files changed, 1047 insertions(+), 29 deletions(-).

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. Rows that differ:

| File | old | new |
|---|---|---|
| `SkinEUI.lua` | `EUI_MINOR = 4` | `5` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 4` | `5` |
| `WidgetsFramePick.lua` | (new file) | `FRAMEPICK_MINOR = 1` |
| `OptionsTabs.lua` | `TABS_MINOR = 18` | `19` |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 2` | `3` |
| `Perf.lua` | `MINOR = "LibKa0s-Perf-1.0", 18` | `19` |
| `Sim.lua` | `MINOR = "LibKa0s-Sim-1.0", 8` | `9` |

Every other file at its v1.131.1 minor. The 3b claim (v1.131.1) and the fact agree. One file added (`WidgetsFramePick.lua`, loaded by `LibKa0s.xml` after `WidgetsDragPlace.lua`), no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.132.0 extract: `diff -r --strip-trailing-cr` and `diff -r` print nothing for either payload. After the prune, only the `Only in <extract>/LibKa0s/media/...` lines remain (the declaration working). No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing removed upstream survives here.

## 3e Consumption map
Unchanged since the v1.131.0 bundle (`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v /tests/`). Of the moved majors: Sim (`core/SimSetup.lua:38`, `modules/Sim.lua:447`), Widgets (`modules/Browser.lua:5`, `modules/Export.lua:14`, `modules/SessionWindow.lua:555`, `modules/Browser_Chrome.lua:165`), Options (`settings/OptionsSetup.lua:26`) and Skin (`core/SkinSetup.lua:108`, `core/Database.lua:285`) are consumed. Perf is not: the settled structural decline (`core/LifecycleSetup.lua:31`, the capture engine never runs in combat; `performance-§12`).

## 3f Kit revision
```
new: testkit/framework.lua:20:Kit.VERSION = 75
old: tests/_kit/framework.lua:20:Kit.VERSION = 74
```
Revision 75 adds `testkit/real_name.lua` (`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`). Both payloads move in one commit (the pairing rule: `vendor_sync.lua` compares both against the one tag the provenance line names). CLAUDE.md's kit sentence rolls 74 -> 75.

## 3g Contract delta and Blockers
Moved majors intersected with consumed majors: Sim, Widgets, Options, Skin.

- **Sim 9** (`docs/api/Sim/version-9.3.13.7-docs.md:22-43`): three lib-level members added (`SAMPLE_YOU`, `SampleYou`, `SampleYouAs`); "No existing member, descriptor field or row field moves". This addon's Sim stub (`core/SimSetup.lua`, the library's reference stubs) mirrors the **instance**, which gains nothing (`:612`). Additive; the adoption is LibKa0s#138 (02_CANDIDATES).
- **WidgetsHeader 5** (LK-137): a stock minimize mark and `W.Fold`. Additive; this addon declares no `minimise`/`expand` icon and draws no minimize control.
- **WidgetsFramePick 1** (LK-FP): a new surface. Additive.
- **OptionsTabs 19** (LK-TABS): an optional `muted` tab flag. Additive.
- **OptionsComposeMaster 3** (LK-135): the `lockIsPreview` Lock frame tooltip sentence changes. This addon composes no Lock frame row with `lockIsPreview` (`grep -rn 'lockIsPreview' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` prints nothing), and no suite or smoke row quotes the sentence.
- **SkinEUI 5** (LK-EUI): an optional `borderInset` on `S.Checkbox`. Additive; reaches the addon on the copy.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host call site.
- Exact-minor and kit pins (m1-adoption-notes "Every addon" list): `grep -rnE 'TABS_MINOR|MASTER_MINOR|HEADER_MINOR|EUI_MINOR|KIT_VERSION|Kit.VERSION|WidgetsDragPlace|lockIsPreview' tests --include='*.lua' | grep -v /_kit/` finds no literal pin; no suite loads library files by name, stubs the Widgets table by name, stubs the Sim library table by name, or counts Perf report lines. No re-pin owed.

**Blockers:** none. Baseline gate before the copy: Retail 1922 passed, 0 failed, 4 skipped; Forever 1900 passed, 0 failed, 26 skipped; luacheck 0/0 in 138 files. After the copy, unchanged: the same figures on both clients.

## 3h Span
`horizon=2026-08-25`. The audit's walk against every bundle's recorded tag: `grep -vxF -f recorded.txt vendored.txt` prints `v1.131.1` (vendored by `c276c17`, RV-1311, with no bundle). One consolidated span bundle written beside this one: `../2026-12-13-v1.131.1-v1.131.1/`.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line, 19 names, kept as is. The tag's *Library-drawn icons are the host's to declare* table adds no name a surface this addon wires draws; the new `minimise`/`expand` pair is owed only by a host that draws the minimize mark, and this one draws none. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line, so the prune removes every voice pack again (`sounds none; kept 0 file(s), removed 362`). `git status` after the prune shows no change under `libs/LibKa0s/media/`.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:738` opens `info.tga` (declared) and `tests/test_mediasetup.lua:154` opens declared names only. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua`. No mirror.
