# BankLedger: release checklist (2027-01-01, check, standard v2.154.0)

Last release: 2.2.0-release (2026-12-26), 67 commits since (plus 12 merges). HEAD 51d886b on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:51 v1.152.0 = newest tag v1.152.0 (`git ls-remote`); the byte-identity test passes in B4's commit gate |
| releasing-§2.B3 | Standard reference current | pass | All three places present; both quirks stamps v2.154.0 = current v2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | Commit gate at HEAD, through the bounded runner: Retail 2087 passed, 0 failed, 4 skipped; Forever 2065 passed, 0 failed, 26 skipped; both again in parallel, same totals (run with `--jobs 4`, not `--jobs auto`: this run was limited to four jobs); luacheck 0 warnings / 0 errors in 147 files. Battery: docs/automated-tests/20270101-031041/manifest.json, release 2.3.0, all four suites `pass`, 0 failed, complexity warnings 0, blindFiles 0, crashedFiles 0, max CCN 15; its ANALYSIS.md records the Forever pass at 0 failed; `prerelease.py holds --step tests --version 2.3.0` prints `holds` |
| releasing-§2.B5 | Interface numbers current | pass | BankLedger.toc:1 `120107, 16001`, the shape for Retail and Forever; Retail 120107 = `retail=120107`, passed by the chain (worked out by the command, no owner confirmation on file); Forever 16001 = clients.md:18; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, expected and stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:2791 REL-LOAD-1, Result at :2795 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`: both dates are before the tag's, 2026-12-26, so this build has no load check on either client |
| releasing-§2.B8 | No smoke debt since the tag | block | 15 of the 21 checks new since the tag have a blank Result (list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/BankLedger --state open --label bug` with `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | NS.SCHEMA_VERSION 8 at the tag, 9 at HEAD (core/Namespace.lua:13). tests/test_profiles_migrations.lua:465 seeds a store stamped 8 holding `settings.retentionDays`, the one stored value the step changes, runs the migrations and asserts the stored value; its four `Migrate v9` cases (:475, :481, :489, :496) pass on both clients in B4's gate |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | The addon holds the performance-§12 exemption (docs/ARCHITECTURE.md:536) and its trigger has not fired: the diff of core/, modules/, settings/ and libs/ since the tag adds no OnUpdate, ticker or event registration. The scripts it adds are clicks, hovers and edit-box handlers |
| releasing-§2.B12 | Version named everywhere | owed | After the bump |
| releasing-§2.B13 | No doc drift outside the README | block | Three older smoke rows describe what the code no longer draws (list below). The rest is clean: the last docs sync still holds (`holds --step docs`), only the test bundle changed since, and links, anchors, file and line citations and dead exports checked again found nothing else this repo can fix |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is tracked; published as project 1629058. After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-031041/ANALYSIS.md, *Preview and simulation data*: Deferred, for one P2 the owner left (SIM:2026-12-09:TS-8). docs/test-sim/2026-12-31-3/03_FIX_LIST.md has no P1; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes its check | pass | No finding. 235 lines; Usage 1246 words (cap 1500), longest part 289 (cap 300), configuration line at :151; no numbered list, no angle-bracket placeholder, links resolve; badge 2087/2087 = docs/test-cases.md:2491; top Version History row 2.2.0 = the TOC; every player-facing verb is named |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 2 Low, both closed since: BL-45 by 2077511 (read at docs/testing.md:420), BL-63 by a11278f (read at modules/SessionWindow.lua:32 and modules/Export.lua:289) |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | pass | docs/debug-coverage/2026-12-31-3 covers the tree (`holds`), status closed, no blocking row open |
| releasing-§2.W1 | Older smoke debt | warn | 20 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | 0 medium and 0 low bugs; 1 enhancement, #1 Capture store-to-store transfers (bank → warband tab) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest commit under media/screenshots/ 2026-12-27. Visible changes since: 3ee9fe0 (a new Insights chart), 4ca7550 (a Window tab row), 43de216 (a marker on sample exports), 56bc286 and 1241f8e (three Interface rows), 07b584e (chart dates), a11278f (window titles). Showcase: captured at 9136e7d (2026-12-12), 57 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists against the current build | n/a | No docs/validate-seeds.md, so no seed contract |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | None: both Low rows of the newest audit are closed (B17) |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 2 rows left, neither blocking (list below). Lines, Retail and Forever: normal session 90 and 78, steady state 2 and 1, report 131 and 136 |

## Smoke checks new since 2.2.0-release (B8)

- PANEL-7 (docs/smoke-tests.md:202, id line changed since tag): blank
- PANEL-38 (docs/smoke-tests.md:376, new since tag): cleared
- PANEL-39 (docs/smoke-tests.md:384, new since tag): cleared
- PANEL-40 (docs/smoke-tests.md:389, new since tag): blank
- PANEL-41 (docs/smoke-tests.md:394, new since tag): blank
- PANEL-42 (docs/smoke-tests.md:402, new since tag): blank
- PANEL-43 (docs/smoke-tests.md:411, new since tag): blank
- PANEL-44 (docs/smoke-tests.md:417, new since tag): blank
- PANEL-45 (docs/smoke-tests.md:423, new since tag): blank
- CAPT-22 (docs/smoke-tests.md:667, new since tag): cleared
- LEDG-83 (docs/smoke-tests.md:1078, id line changed since tag): blank
- LEDG-91 (docs/smoke-tests.md:1158, new since tag): cleared
- LEDG-92 (docs/smoke-tests.md:1163, new since tag): cleared
- INS-23 (docs/smoke-tests.md:1239, new since tag): blank
- INS-24 (docs/smoke-tests.md:1247, new since tag): cleared
- INS-25 (docs/smoke-tests.md:1253, new since tag): blank
- INS-26 (docs/smoke-tests.md:1260, new since tag): blank
- INS-27 (docs/smoke-tests.md:1265, new since tag): blank
- DIAG-37 (docs/smoke-tests.md:1603, new since tag): blank
- DIAG-38 (docs/smoke-tests.md:1610, new since tag): blank
- DIAG-39 (docs/smoke-tests.md:1617, new since tag): blank

## Doc drift (B13)

- docs/smoke-tests.md:64, INSTALL-5: says the minimap menu has four checkboxes. It has five; *Sim mode* sits between *Test mode* and *Show window* (tests/test_launcher.lua:365).
- docs/smoke-tests.md:1330, SESS-1: calls the session window *Ka0s Bank Ledger - Current Banking Session*. Its title is *Bank Ledger · Current Banking Session* (modules/SessionWindow.lua:32).
- docs/smoke-tests.md:1632, SIM-1: calls the step panel *Ka0s Bank Ledger - SIM*. Its title is *Bank Ledger - SIM* (modules/Sim.lua:387).

All three rows are marked passed. The 2026-12-31 test and sim look knew about SIM-1 and left it, because a rewrite would take off its pass; the owner has not ruled on it.

Not counted against B13: docs/automated-tests/RESULTS.md:91 links to 20270101-031041/perf.json, which does not exist. The file is generated, and the kit's runner writes that link whether or not the file is there (tests/_kit/run-automated-tests.sh:1151), so it is LibKa0s's to fix.

## Older open smoke checks (W1), by theme

Line numbers are docs/smoke-tests.md's.

- SLASH (1): SLASH-12 (:158)
- PANEL (2): PANEL-5 (:189), PANEL-35 (:347)
- PROFILE (1): PROFILE-14 (:472)
- STATE (3): STATE-10 (:509), STATE-11 (:521), STATE-12 (:531)
- COMBAT (1): COMBAT-9 (:581)
- LEDG (7): LEDG-20 (:716), LEDG-52 (:868), LEDG-54 (:875), LEDG-57 (:882), LEDG-86 (:1107), LEDG-88 (:1124), LEDG-89 (:1137)
- SESS (1): SESS-14 (:1362)
- SKIN (4): SKIN-9 (:1910), SKIN-35 (:2073), SKIN-40 (:2104), SKIN-43 (:2115)

LEDG-86, LEDG-88 and LEDG-89 had passed; a11278f changed the export title they quote and took the pass marks off.

## Debug rows that do not block (W7)

- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued` (core/SkinSetup.lua:586): the owner said leave, 2026-12-31.
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (libs/LibKa0s/DebugLogTiming.lua:121): inside LibKa0s, filed as LibKa0s#184, open.

## Files changed since 2.2.0-release (B11)

No perf bundle in the repo, so the base is the tag.

- core/ChartsSetup.lua
- core/Constants.lua
- core/Database.lua
- core/DatabaseStats.lua
- core/MediaSetup.lua
- core/Namespace.lua
- core/SkinSetup.lua
- core/Util.lua
- defaults/Global.lua
- defaults/Profile.lua
- libs/LibKa0s/CalloutSettings.lua (vendored)
- libs/LibKa0s/Charts.lua (vendored)
- libs/LibKa0s/ChartsHeatmap.lua (vendored)
- libs/LibKa0s/ChartsRender.lua (vendored)
- libs/LibKa0s/DebugLog.lua (vendored)
- libs/LibKa0s/DebugLogWindow.lua (vendored)
- libs/LibKa0s/ExportWindow.lua (vendored)
- libs/LibKa0s/IconBrowser.lua (vendored)
- libs/LibKa0s/Options.lua (vendored)
- libs/LibKa0s/OptionsAppearance.lua (vendored)
- libs/LibKa0s/OptionsCompose.lua (vendored)
- libs/LibKa0s/OptionsComposeMaster.lua (vendored)
- libs/LibKa0s/OptionsDefaultLine.lua (vendored)
- libs/LibKa0s/OptionsSkinPicker.lua (vendored)
- libs/LibKa0s/OptionsWidgets.lua (vendored)
- libs/LibKa0s/OptionsWindowTab.lua (vendored)
- libs/LibKa0s/PerfPanel.lua (vendored)
- libs/LibKa0s/SimPanel.lua (vendored)
- libs/LibKa0s/SimPanelRender.lua (vendored)
- libs/LibKa0s/StepperIndex.lua (vendored)
- libs/LibKa0s/TooltipBlockRoles.lua (vendored)
- libs/LibKa0s/Verdict.lua (vendored)
- libs/LibKa0s/VerdictCollect.lua (vendored)
- libs/LibKa0s/VerdictConstants.lua (vendored)
- libs/LibKa0s/VerdictFacts.lua (vendored)
- libs/LibKa0s/VerdictScore.lua (vendored)
- libs/LibKa0s/VerdictSettings.lua (vendored)
- libs/LibKa0s/WaypointArrowSettings.lua (vendored)
- libs/LibKa0s/WidgetsCopyWindow.lua (vendored)
- libs/LibKa0s/WidgetsMarker.lua (vendored)
- libs/LibKa0s/WidgetsSaveBox.lua (vendored)
- libs/LibKa0s/WidgetsToolScale.lua (vendored)
- locales/enUS.lua
- modules/Browser.lua
- modules/Browser_Chrome.lua
- modules/Browser_Strips.lua
- modules/Browser_Views.lua
- modules/Diagnostics.lua
- modules/Export.lua
- modules/Filters.lua
- modules/Insights.lua
- modules/InsightsWidgets.lua
- modules/Ledger.lua
- modules/LedgerTable.lua
- modules/LedgerTable_TestMode.lua
- modules/Ledger_Diagnose.lua
- modules/SampleItems.lua
- modules/SessionWindow.lua
- modules/Sim.lua
- modules/SimScenario.lua
- settings/OptionsSetup.lua
- settings/Panel.lua
- settings/Schema.lua
- settings/Slash.lua
