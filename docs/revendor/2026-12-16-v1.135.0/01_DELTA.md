Delta: LibKa0s v1.134.0 -> v1.135.0

Reads taken before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.135.0 LibKa0s testkit tools` into a private scratch extract (commit ec4c6d03). The tag is local only: `git -C ../LibKa0s ls-remote --tags origin v1.135.0` prints nothing (the R8B-LK1/LK2 release of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` is not pushed). Run on `feat/2026-12-16-owner-feedback-r8b`, item R8B-RV1. No owner interview: the run decides adoption (the binding `plan-data/grip-brief.md`), recorded in 03_DECISIONS.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-15-v1.134.0`, line 1 `Delta: LibKa0s v1.133.0 -> v1.134.0`. The commit that rolled the line to v1.134.0 is `5bfd3c8` ("FF-1: re-vendor LibKa0s v1.134.0"); its parent's CLAUDE.md names v1.133.0 (`3ae3954`). Result: `BankLedger  2026-12-15-v1.134.0  base v1.133.0  vendored-before v1.133.0@5bfd3c8  ok`. No correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.134.0 (CLAUDE.md:49).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `5bfd3c8`; its CLAUDE.md names v1.134.0. They agree.
- `git -C ../LibKa0s log --oneline v1.134.0..v1.135.0`: `c6f27cd2` R8B-LK1 (a locked window hides its resize grip), `07386942` / `ec4c6d03` R8B-LK2 (the release and its record), over the merge `a4124ae9`. `git -C ../LibKa0s diff --stat v1.134.0 v1.135.0 -- LibKa0s testkit`: 4 files changed, 103 insertions(+), 41 deletions(-).

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. The rows that differ:

| File | old | new |
|---|---|---|
| `Core.lua` | 21 | 22 |
| `Widgets.lua` | 32 | 33 |
| `WidgetsHeader.lua` | `HEADER_MINOR = 6` | 7 |
| `OptionsComposeMaster.lua` | `MASTER_MINOR = 3` | 4 |

Every other file at its v1.134.0 minor. The 3b claim (v1.134.0) and the fact agree. No file added, no major new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.135.0 extract: `diff -r --strip-trailing-cr` and `diff -r` print nothing for either payload. After the prune, only `Only in <extract>/LibKa0s/media/...` lines remain (the declaration working). No `Only in libs/LibKa0s` or `Only in tests/_kit` line.

## 3e Consumption map
Unchanged since the v1.134.0 bundle. Moved majors this addon consumes: Core (`core/CoreSetup.lua:58`, `NS.MakeResizable`), Widgets (`modules/Browser.lua:5`, `modules/SessionWindow.lua:573`, `modules/Browser_Chrome.lua:171`, `core/Util.lua:294`; `W.Footer`, `W.Fold`), Options (`settings/OptionsSetup.lua:26`; the composed Master controls).

## 3f Kit revision
```
new: testkit/framework.lua:20:Kit.VERSION = 76
old: tests/_kit/framework.lua:20:Kit.VERSION = 76
```
No kit revision in this range. Both payloads copied whole in one commit regardless.

## 3g Contract delta and Blockers
Moved majors intersected with consumed majors: Core (22.3), Widgets (33.4.7.19.3.8.8.9.7.2.3.1.1), Options (41.5.48.4.7.2.9.19.3.2.4.22.4.13.7.5.8.9.14.3.1.2.5.2).

- **Lock frame's plain tooltip** (OptionsComposeMaster 4) now reads "Stop the frame being dragged or resized." `tests/test_schema.lua` pinned the old sentence plus this addon's `notes.locked` tail; **re-pinned in the re-vendor commit** (the composed words lead, the note follows, unchanged).
- **Footer inset follows the grip** (Widgets 33): this addon never hides its footer grip by hand (`grep -rn "SetGrip\|gripShown" core modules settings` prints nothing), so nothing changes until R8B-GRIP passes `isLocked`.
- **Fold with no `gripShown`** (WidgetsHeader 7): both windows pass `spec.grip` and no `gripShown`; a grip without `isLocked` behaves as before.
- **Core stub of the library table**: this addon's degraded Core arm publishes flat `NS.*` members, never a Core-table stub, so `SyncResizeGrips` is owed to no stub (`tests/test_surface_parity.lua` compares the namespace). Not a blocker.
- `grep -rnE 'Core.*21|HEADER_MINOR|WIDGETS_MINOR|MASTER_MINOR' tests --include='*.lua' | grep -v /_kit/`: no minor pin of a moved file.
- `grep -rn '__Attach[A-Za-z]*' core modules settings`: no host call site.

Baseline gate before the copy: Retail 1963 passed, 0 failed, 4 skipped; Forever 1941 / 0 / 26; luacheck 0/0 in 140 files.

## 3h Span
The audit's walk against every bundle's recorded tag prints nothing: v1.134.0 has its bundle. No span bundle owed.

## 3i Icon declaration
`CLAUDE.md:50`, directly under the provenance line, kept as is (21 names). The release draws no new art. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. No `LibKa0s sounds:` line: `prune-icons: .: sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`.

## 3j Whole-icon-folder tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: declared names only, as at v1.134.0. No blocker.

## Dead stub mirrors
`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: the one history comment in `settings/OptionsSetup.lua`. No mirror.
