Delta: LibKa0s v1.138.0 -> v1.139.0

Reads taken against the tag, never the sibling tree: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools` into a private scratch extract (commit d4f23162). The tag is local only; Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/` pushes it at finalize. Run on `feat/2026-12-22-ir-followups`, item FU-RV-BankLedger. Non-interactive: no owner interview, and no GitHub issue is filed. Ka0sAddonsCommonTasks `03_SPEC.md` section 2 names no item for BankLedger beyond this re-vendor.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-22-v1.138.0`, line 1 `Delta: LibKa0s v1.137.0 -> v1.138.0`. The commit that rolled the line to v1.138.0 is `054fd29` ("IR-RV-BankLedger: re-vendor LibKa0s v1.138.0"); `git show 054fd29^:CLAUDE.md` names v1.137.0. Result: `ok`. No base correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.138.0 (CLAUDE.md:51).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `054fd29`; its CLAUDE.md names v1.138.0. They agree.
- Payload check against the claimed tag (`git -C ../LibKa0s archive v1.138.0 LibKa0s testkit`, `diff -rq`): only the `Only in <extract>/LibKa0s/media/...` and Forever-file lines the declarations account for; `tests/_kit` identical. `payload-matches`.
- `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`: 10 commits (FU-LK-VB, FU-LK-POOL, FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3, plus the v1.138.0 merge). `git -C ../LibKa0s diff --stat v1.138.0 v1.139.0 -- LibKa0s testkit`: 9 files changed, 2153 insertions, 186 deletions.

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. Rows that differ (empty old = new file):

| File | old | new |
|---|---|---|
| `TooltipBlock.lua` | 4 | 5 |
| `TooltipBlockRoles.lua` | 1 | 2 |
| `WidgetsReorder.lua` | 8 | 9 |
| `WidgetsReorderPool.lua` | 1 | 2 |
| `WidgetsVirtualBand.lua` | 1 | 2 |
| `ExportWindow.lua` | 3 | 4 |
| `ExportChat.lua` | (new) | `CHAT_MINOR = 1` |
| `OptionsTabbed.lua` | 5 | 6 |

Every other file at its v1.138.0 minor. `LibKa0sForever.xml` and its six files did not move and stay pruned. The 3b claim (v1.138.0) and the fact agree. One file added, no new major, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.139.0 extract: `diff -r --strip-trailing-cr` printed nothing for either payload. After the prune, `diff -rq` shows only `Only in <extract>/LibKa0s/media/...` lines and the seven Forever files (`LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`), the declarations working. No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing was deleted by hand.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua'` outside `libs/` and `tests/`: Bus, Callout, Charts, Compat, Core, DebugLog, Env, Export, Feed, ForeverDB (one degrading probe), IconBrowser, Item, Launcher, Lifecycle, Media, Options, Perf, Pool, Role, Schema, Sim, Skin, Slash, Stepper, Tooltip, TooltipBlock, Verdict, WaypointArrow, Widgets. Moved majors this addon consumes: Export (ExportWindow 4, ExportChat 1: `modules/Export.lua` opens the library window since IR-R-BankLedger #159), Options (OptionsTabbed 6), Widgets (Reorder 9, ReorderPool 2, VirtualBand 2: no host call of a reorder list or band), TooltipBlock (reached through the library's Tooltip; no host call of the new surfaces).

## 3f Kit revision
`Kit.VERSION` 81 -> 81 (`tests/_kit/framework.lua:20`); the tag carries the v1.138.0 kit. Both payloads still move together in one commit, by construction (the pairing rule).

## 3g Contract delta (Blockers)
Read from the tag's `CHANGELOG.md` v1.139.0 block (lines 13-65) for the moved majors this addon consumes:

1. **Options degraded stub parity** (OptionsTabbed 6, FU-LK-KEEP: `O.KeepOwn`, `O.KeepDefer`). `tests/test_libka0s.lua`'s degraded-stub parity case went red: `KeepDefer is missing (live: function); KeepOwn is missing (live: function)`. **Fixed:** `settings/OptionsSetup.lua`'s library-absent stub gains `KeepOwn` (answers false, records nothing) and `KeepDefer` (a `part` that runs its function at once, a no-op `done`, false), the live ones' answers off a kept draw (`libs/LibKa0s/OptionsTabbed.lua:793-846`).
2. **ExportWindow 4** is opt-in: a descriptor without `memory`, `rows`, `chat`, `available`, `hideSingleFormat` or `chevron` builds the v1.138.0 frame. `tests/test_export.lua` stayed green on both profiles; nothing to fix.
3. WidgetsVirtualBand 2, WidgetsReorder 9, WidgetsReorderPool 2, TooltipBlock 5: no host suite went red.

## 3h Span
No tag vendored since the v1.138.0 bundle other than this one; the store records every vendored tag (the v1.138.0 run found none unrecorded). No span bundle owed.

## 3i Declarations
- `LibKa0s icons:` kept as written (21 names, CLAUDE.md:52); `libs/LibKa0s/media/icons/` holds 23 files after the prune, as before.
- No `LibKa0s sounds:` line: the prune removed 362 sound files.
- `LibKa0s forever: no.` kept (CLAUDE.md:53); the prune removed the seven Forever files the copy brought back. `BankLedger.toc` lists only `libs\LibKa0s\LibKa0s.xml`.

## 3j Whole-folder icon tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: declared names only, as at v1.138.0. No blocker.
