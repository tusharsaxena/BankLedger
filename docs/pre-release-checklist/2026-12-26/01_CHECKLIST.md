# BankLedger: pre-release checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 50 commits since (plus 13 merges). HEAD a544f87 on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | `git fetch` ok; branch master = default; `branch.dirty` empty (record left out); ahead 0, behind 0 |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:51 v1.142.0 = newest tag v1.142.0 (`git ls-remote`); byte-identity half rides B4 |
| releasing-§2.B3 | Standard reference current | pass | 3 places present (TOC X-Standard, README badge, CLAUDE.md Standards compliance); quirks stamps v2.142.0 = current v2.142.0 |
| releasing-§2.B4 | Four-suite battery | pass | Check: `ka0s-bounded lua tests/run.lua` 2020 passed, 0 failed, 4 skipped; `KA0S_KIT_CLIENT=forever` 1998 passed, 0 failed, 26 skipped; both again with `--jobs auto`, the same totals; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 143 files. Bump: docs/automated-tests/20261226-134106/manifest.json (release 2.2.0, committed in a544f87, after the tag): lint, tests, perf, complexity all `pass`, complexity warnings 0, blindFiles 0, verdict green |
| releasing-§2.B5 | Interface numbers current | pass | BankLedger.toc `## Interface: 120107, 16001` (retail+forever shape); Retail 120107 = the owner's confirmed Live number (`interface=120107`); Forever 16001 = clients.md:18; badges 12.1.7 / 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present and expected, both stamped v2.142.0 |
| releasing-§2.B7 | Dual-client load clean | pass | docs/smoke-tests.md:2621 REL-LOAD-1, Result at :2625 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`; both on/after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since tag | pass | `smoke.blocking` empty: 13 checks new since 2.1.0-release, all cleared |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/BankLedger --state open --label bug --label severity:critical` and `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` null, diff read: NS.SCHEMA_VERSION 8 at tag and HEAD (core/Namespace.lua:13); core/Database.lua and core/DatabaseStats.lua add runtime memos, a stepped Stats job and byte totals, no stored shape or migration step; the bump touched only a version string in a core/Database.lua comment (:484) |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | No hot path changed (diffs read from 2.1.0-release). core/BankLedger.lua OnCombatChanged (PLAYER_REGEN) gains a flag check that re-arms the held login prune on a 1 s timer, once per combat end, not the combat log or UNIT_* kind; Export, Insights, LedgerTable and Browser changes are window paths; core/DebugLogSetup.lua's long-frame watch is debug-gated (DebugLogTiming.lua). No perf bundle in the repo; vendored hot-marker files: majors not consumed or OnUpdate bodies unchanged. The bump 89677ba and the re-version a544f87 changed only `NS.version` (core/Namespace.lua:7) and a comment (core/Database.lua:484) in code |
| releasing-§2.B12 | Version named everywhere | pass | BankLedger.toc:5 `## Version: 2.2.0`; README.md:216 Version History top row `2.2.0 / 2026-12-26`; core/Namespace.lua:7 `NS.version = "2.2.0"`; core/Database.lua:484 sample line names v2.2.0; no README version badge; `git grep 2.1.1` outside frozen bundles: nothing (the 2.1.1 row was retitled 2.2.0) |
| releasing-§2.B13 | No doc drift outside README | pass | Report-only sync-docs analysis: the pre-bump run's 0 findings (comment citations, Documentation map both ways, docs half of slash parity, module-map line counts) stand; since c121bff the re-version a544f87 changed only version strings (TOC, core/Namespace.lua, the core/Database.lua:484 comment, line counts unchanged), retitled the README row and added the release bundle 20261226-134106 and its RESULTS.md row |
| releasing-§2.B14 | CurseForge page matches repo | pass | Published (TOC `## X-Curse-Project-ID: 1629058`), docs/curseforge.json tracked. Evidence: Ka0sAddonsCommonTasks/docs/2026-12-26-RELEASE/CF_SYNC.md (eaa958b), *Second pass, after every addon was re-versioned to 2.2.0*: the lead's `/dev-copilot:wow-update-curseforge-project apply` after the push of a544f87, the save PUT answered 200 carrying the new `2.2.0` row, the public page shows 2.2.0 dated 2026-12-26 at the top of Version History, name/slug/summary equal the repo (README H1, `ka0s-` slug, TOC Notes), and no other managed source changed since the 2026-12-24/25 sync. README unchanged since a544f87 (only this record moved). No browser opened by this run |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20261226-134106/ANALYSIS.md:78-87 `## Preview and simulation data`: Release anyway (Deferred), carried from the 2.1.1 run (the re-version re-versions the same tree), files reviewed; the 2026-12-26 re-look (docs/test-sim/2026-12-26/) found everything current but the export marker, Deferred to LibKa0s#171 (lead ruling, TEST_SIM_RULINGS.md) |
| releasing-§2.B16 | README passes wow-readme check | pass | 231 lines; counter: lead 0, Getting started 134, The ledger window 270, The History tab 125, Insights and export 59, History retention and profiles 115, Test mode and looks 213, The simulator 218, configuration line (README.md:147) 28, total 1162; section order unchanged; no angle-bracket placeholder, no numbered list; Tests badge 2020/2020 = docs/test-cases.md Total 2020; Version History top row 2.2.0 = TOC; since the earlier record only that row's version cell changed (2.1.1 to 2.2.0) |
| releasing-§2.W1 | Older smoke debt | warn | 16 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | medium 0, low 0 bugs; 1 enhancement: #1 Capture store-to-store transfers (bank → warband tab) |
| releasing-§2.W3 | Screenshots older than the look | warn | Screenshots 2026-12-12; visual commits since: 6dd32ff window titles "Bank Ledger" without Ka0s, a833831 search boxes on the library clear mark, 1552630 export onto the library ExportWindow. Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

## Smoke checks new since 2.1.0-release (B8)

- COMBAT-10 (docs/smoke-tests.md:537, new since tag): cleared
- LEDG-83 (docs/smoke-tests.md:1023, new since tag): cleared
- LEDG-84 (docs/smoke-tests.md:1030, new since tag): cleared
- LEDG-85 (docs/smoke-tests.md:1040, new since tag): cleared
- LEDG-86 (docs/smoke-tests.md:1049, new since tag): cleared
- LEDG-87 (docs/smoke-tests.md:1059, new since tag): cleared
- LEDG-88 (docs/smoke-tests.md:1065, new since tag): cleared
- LEDG-89 (docs/smoke-tests.md:1078, new since tag): cleared
- LEDG-90 (docs/smoke-tests.md:1089, new since tag): cleared
- INS-21 (docs/smoke-tests.md:1158, new since tag): cleared
- INS-22 (docs/smoke-tests.md:1165, new since tag): cleared
- DIAG-36 (docs/smoke-tests.md:1488, new since tag): cleared
- REL-LOAD-1 (docs/smoke-tests.md:2621, new since tag): cleared

## Older open smoke checks (W1), by theme

Each is not cleared (blank, failed or no Result line) at HEAD.

- SLASH (1): SLASH-12
- PANEL (2): PANEL-5, PANEL-35
- PROFILE (1): PROFILE-14
- STATE (3): STATE-10, STATE-11, STATE-12
- COMBAT (1): COMBAT-9
- LEDG (4): LEDG-20, LEDG-52, LEDG-54, LEDG-57
- SESS (1): SESS-14
- SKIN (3): SKIN-9, SKIN-35, SKIN-40

## Files changed since the base 2.1.0-release (B11)

Newest perf bundle: none, so the base is the tag.

- core/BankLedger.lua
- core/CoreSetup.lua
- core/Database.lua
- core/DatabaseStats.lua
- core/DebugLogSetup.lua (debug-named) markers in diff: OnUpdate; in file: OnUpdate
- core/LauncherSetup.lua
- core/MediaSetup.lua
- core/Namespace.lua (the version string, 89677ba and a544f87)
- core/State.lua
- core/Util.lua
- libs/LibKa0s/Callout.lua (vendored); in file: OnUpdate
- libs/LibKa0s/CalloutSettings.lua (vendored)
- libs/LibKa0s/CoreIcon.lua (vendored)
- libs/LibKa0s/DebugLog.lua (vendored) (debug-named)
- libs/LibKa0s/DebugLogDiagnostics.lua (vendored) (debug-named)
- libs/LibKa0s/DebugLogTiming.lua (vendored) (debug-named) markers in diff: OnUpdate; in file: OnUpdate
- libs/LibKa0s/Export.lua (vendored)
- libs/LibKa0s/ExportChat.lua (vendored)
- libs/LibKa0s/ExportWindow.lua (vendored)
- libs/LibKa0s/Feed.lua (vendored); in file: OnUpdate
- libs/LibKa0s/FeedInput.lua (vendored)
- libs/LibKa0s/FeedModel.lua (vendored)
- libs/LibKa0s/FeedPreview.lua (vendored)
- libs/LibKa0s/FeedRow.lua (vendored)
- libs/LibKa0s/ForeverDB.lua (vendored)
- libs/LibKa0s/GatherNodes.lua (vendored)
- libs/LibKa0s/IconBrowser.lua (vendored)
- libs/LibKa0s/IconBrowserSources.lua (vendored)
- libs/LibKa0s/IconBrowserWindow.lua (vendored)
- libs/LibKa0s/Options.lua (vendored)
- libs/LibKa0s/OptionsFlow.lua (vendored)
- libs/LibKa0s/OptionsIconChooser.lua (vendored)
- libs/LibKa0s/OptionsIdList.lua (vendored)
- libs/LibKa0s/OptionsIdSuggest.lua (vendored)
- libs/LibKa0s/OptionsMedia.lua (vendored)
- libs/LibKa0s/OptionsNav.lua (vendored)
- libs/LibKa0s/OptionsScroll.lua (vendored)
- libs/LibKa0s/OptionsSkinPicker.lua (vendored); in file: OnUpdate
- libs/LibKa0s/OptionsSkinPickerQueue.lua (vendored)
- libs/LibKa0s/OptionsTabbed.lua (vendored)
- libs/LibKa0s/Recipes.lua (vendored)
- libs/LibKa0s/RecipesForever.lua (vendored)
- libs/LibKa0s/Skin.lua (vendored); in file: OnUpdate
- libs/LibKa0s/SkinEUI.lua (vendored)
- libs/LibKa0s/SkinPaintControls.lua (vendored)
- libs/LibKa0s/SkinPaintExtras.lua (vendored)
- libs/LibKa0s/SkinPaintTitle.lua (vendored)
- libs/LibKa0s/Stepper.lua (vendored)
- libs/LibKa0s/Toast.lua (vendored)
- libs/LibKa0s/TooltipBlock.lua (vendored); in file: tooltip fill
- libs/LibKa0s/TooltipBlockRoles.lua (vendored)
- libs/LibKa0s/VerdictGear.lua (vendored)
- libs/LibKa0s/VerdictScore.lua (vendored)
- libs/LibKa0s/WaypointArrow.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WaypointArrowProvider.lua (vendored)
- libs/LibKa0s/WaypointArrowSettings.lua (vendored)
- libs/LibKa0s/Widgets.lua (vendored)
- libs/LibKa0s/WidgetsAutocomplete.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WidgetsHeader.lua (vendored)
- libs/LibKa0s/WidgetsLoading.lua (vendored)
- libs/LibKa0s/WidgetsReorder.lua (vendored); in file: OnUpdate
- libs/LibKa0s/WidgetsReorderPool.lua (vendored)
- libs/LibKa0s/WidgetsSearchBox.lua (vendored)
- libs/LibKa0s/WidgetsVirtualBand.lua (vendored)
- libs/LibKa0s/WidgetsVirtualList.lua (vendored)
- modules/Backfill.lua
- modules/Browser.lua
- modules/Browser_Chrome.lua
- modules/Browser_Views.lua
- modules/Diagnostics.lua (debug-named)
- modules/Export.lua
- modules/Insights.lua
- modules/LedgerTable.lua
- modules/SessionWindow.lua
- modules/Sim.lua
- settings/OptionsSetup.lua
- settings/Panel.lua

