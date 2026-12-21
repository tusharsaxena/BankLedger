Delta: LibKa0s v1.137.0 -> v1.138.0

Reads taken against the tag, never the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools` into a private scratch extract (commit 7ad5fbc1). The tag is local only (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing; Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` pushes it at finalize). Run on `feat/2026-12-21-is-redesign-lk140`, item IR-RV-BankLedger. Non-interactive: no owner interview, adoption is the same run's IR-R-BankLedger (03_DECISIONS), and no GitHub issue is filed. The installed plugin is 2.31.2, older than the 2.32.0 that knows the Forever rule, so the `LibKa0s forever:` line and its prune were applied by hand from the tag's `CHANGELOG.md` v1.138.0 and `tools/prune-icons.lua`.

## Step 0 pre-flight
Scoped to this addon. Newest single-tag bundle `2026-12-20-v1.137.0`, line 1 `Delta: LibKa0s v1.135.0 -> v1.137.0`. The commit that rolled the line to v1.137.0 is `f850954` ("PL-RV-BankLedger: re-vendor LibKa0s v1.137.0"); `git show f850954^:CLAUDE.md` names v1.135.0. Result: `ok`. No base correction owed.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` named v1.137.0 (CLAUDE.md:51).
- Last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is `f850954`; its CLAUDE.md names v1.137.0. They agree.
- Payload check against the claimed tag (`git -C ../LibKa0s archive v1.137.0 LibKa0s testkit`, `diff -rq`): only the `Only in <extract>/LibKa0s/media/...` lines the declarations account for. `payload-matches`.
- `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0`: 22 commits (IR-LK-ICON, IR-LK-140..143, IR-LK-153..162, IR-LK-REV, IR-LK-REL). `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit`: 42 files changed, 4992 insertions, 1255 deletions.

## 3b/3c Per-file minors
Loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml`, each file's `local (MAJOR, )?[A-Z_]*MINOR` line in `libs/LibKa0s/` against the tag. Rows that differ (empty old = new file):

| File | old | new |
|---|---|---|
| `CoreIcon.lua` | (new) | `ICON_MINOR = 1` |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | (new) | `ROLES_MINOR = 1` |
| `FeedModel.lua` | 8 | 9 |
| `FeedRow.lua` | 8 | 9 |
| `WaypointArrowProvider.lua` | (new) | `PROVIDER_MINOR = 1` |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | (new) | `TITLE_MINOR = 1` |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | (new) | `POOL_MINOR = 1` |
| `WidgetsVirtualBand.lua` | (new) | `BAND_MINOR = 1` |
| `Export.lua` | 1 | 2 |
| `ExportWindow.lua` | 2 | 3 |
| `DebugLog.lua` | 26 | 27 |
| `DebugLogDiagnostics.lua` | 18 | 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua` | 4 | 5 |
| `OptionsIdSuggest.lua` | 2 | 3 |
| `OptionsIdList.lua` | 9 | 10 |
| `OptionsTabbed.lua` | 4 | 5 |
| `OptionsScroll.lua` | 14 | 15 |
| `OptionsNav.lua` | 7 | 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua` / `ForeverDBCreatures.lua` / `ForeverDBLoad.lua` | 8 / 2 / 1 | 10 / 3 / 2 (moved to `LibKa0sForever.xml`, pruned here) |
| `Recipes.lua` / `RecipesForever.lua` | 2 / 1 | 3 / 2 (moved to `LibKa0sForever.xml`, pruned here) |

Every other file at its v1.137.0 minor. The 3b claim (v1.137.0) and the fact agree. Six files added, no new major, no `NEEDS_*` floor rises, no cross-major skew.

## 3d Diffs
After the copy and before the prune, against the v1.138.0 extract: `diff -r --strip-trailing-cr` printed nothing for either payload. After the prune, only `Only in <extract>/LibKa0s/media/icons|sounds/...` lines and the seven Forever files (`LibKa0sForever.xml` and the six it lists) remain, the three declarations working. No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing was deleted by hand.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' --exclude-dir=libs --exclude-dir=tests`: Bus, Compat, Core, DebugLog, Env, Item, Launcher, Lifecycle, Media, Options, Pool, Schema, Sim, Skin, Slash, Stepper, Tooltip, Widgets (plus Feed, IconBrowser and Verdict reached through the library's own modules). Moved majors this addon consumes: Core (CoreIcon), Widgets (Header, Autocomplete), Skin (title bounding), DebugLog, Options, IconBrowser, Feed. The host looks up neither LibKa0s-ForeverDB-1.0 nor LibKa0s-Recipes-1.0 (only `DebugLogDiagnostics.lua`, inside the library, probes ForeverDB with `true` and degrades), so `LibKa0s forever: no.` is right. Export, TooltipBlock, WaypointArrow: payload only, no host lookup (Export is #159's adoption, IR-R-BankLedger).

## 3f Kit revision
`Kit.VERSION` 78 -> 81 (`tests/_kit/framework.lua:20`). Both payloads move together in one commit, by construction (the pairing rule).

## 3g Contract delta (Blockers)
Read from the tag's `CHANGELOG.md` v1.138.0 *What a consumer owes* lines for the moved majors this addon consumes:

1. **Options degraded stub parity** (OptionsTabbed 5, LibKa0s#160, CHANGELOG v1.138.0 *Kept tab bodies across every switch*). `tests/test_libka0s.lua`'s `assertSurfaceParity` case went red: `KeepProbe is missing (live: function)`. **Fixed:** `settings/OptionsSetup.lua`'s library-absent stub gains a no-op `KeepProbe` (without the library nothing is kept, so there is nothing to probe).
2. **The Forever data split** (LibKa0s#153, CHANGELOG *The WoW Forever data opt-in*). The copy brought `LibKa0sForever.xml`; the prune removed it and its six files, so the tracked `libs/LibKa0s/ForeverDB.lua` etc. are deleted in this commit (the `eol` and `client globals` gates read every tracked file and were red until the deletions were staged). `BankLedger.toc` lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml`.
3. **`windowFold` transition ceiling** (`tests/perf.lua:149`). The fold now relays the header title through the bounded title (SkinPaintTitle 1, LibKa0s#140) and reads the title role's face (SkinEUI 6, LibKa0s#143): 10053 bytes against a 10000 ceiling, both profiles. **Fixed:** the ceiling moves to 10300 (measured plus about 2%, the file's rule). ms stays at 0.13-0.20 of 32.
4. Header title bounding (Skin, Widgets Header), the icon crop at 0.08 (Core 1 CoreIcon, `W.IconText` exact 0.08, `S.IconBorder` default 0.08), DebugLog 27's stepped reports (opt-in only), ExportWindow 3's Preparing button (BankLedger uses its own window today): no host suite went red; nothing else to fix.

## 3h Span
The audit's listing (horizon 2026-08-25, payload paths plus provenance rolls) against the store, with the three undated early bundles read by their line 1 (v1.15.0, v1.25.0, v1.30.0): no vendored tag is unrecorded. No span bundle owed.

## 3i Declarations
- `LibKa0s icons:` kept as written (21 names, CLAUDE.md:52). The prune: 21 declared, 23 files kept, none removed beyond the tag's undeclared set.
- No `LibKa0s sounds:` line: none ship (362 sound files removed by the prune, as at v1.137.0).
- **New:** `LibKa0s forever: no.` written directly under the icons line (CLAUDE.md:53). The prune removed `LibKa0sForever.xml`, `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua` and `GatherNodes.lua`.

## 3j Whole-folder icon tests
`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_libka0s.lua:739` (declared `info`), `tests/test_mediasetup.lua:155` (declared names only, the whole-catalog loop already gone). No blocker.

## Gate (after the copy, the prune and the fixes)
- `ka0s-bounded lua tests/run.lua`: 2017 passed, 0 failed, 4 skipped (2021); `--jobs auto` the same (16 shards).
- `KA0S_KIT_CLIENT=forever`: 1995 passed, 0 failed, 26 skipped (2021); `--jobs auto` the same.
- `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 143 files.
- `lua tests/perf.lua`, both profiles: exit 0, 38 checks, none over.
- `docs/test-cases.md` regenerated: unchanged (2017 cases).
