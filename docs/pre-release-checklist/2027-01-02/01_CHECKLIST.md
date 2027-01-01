# BankLedger: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 88 commits since, merges included. HEAD d1d08965 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:51 v1.152.0 = newest tag v1.152.0 (`git ls-remote`). The byte-identity test passed in the gate at 625e10b (B4) |
| releasing-§2.B3 | Standard reference current | pass | All three places present; both quirks stamps v2.154.0 = current v2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD d1d08965, in a clone of that commit: Total: 0 warnings / 0 errors in 147 files; Retail 2087 passed, 0 failed, 4 skipped, 2091 total (4 shards); Forever 2065 passed, 0 failed, 26 skipped, 2091 total (4 shards). The battery, docs/automated-tests/20270101-031041 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | BankLedger.toc:1 `120107, 16001`, the shape for Retail and Forever; Retail 120107 = `retail=120107`, passed by the chain (worked out by the command, no owner confirmation on file); Forever 16001 = clients.md:18; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, expected and stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md REL-LOAD-1, :2805 `Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`; both on or after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | `smoke.blocking` is empty: all 23 checks new since the tag are cleared, 17 of them on the owner's word of 2027-01-01 (list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/BankLedger --state open --label bug` with `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | NS.SCHEMA_VERSION 8 at the tag, 9 at HEAD (core/Namespace.lua:13). tests/test_profiles_migrations.lua:465 seeds a store stamped 8 holding `settings.retentionDays`, runs the migrations and asserts the stored value; its four `Migrate v9` cases passed on both clients in the gate at 625e10b |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | The addon holds the performance-§12 exemption (docs/ARCHITECTURE.md:536) and its trigger has not fired: the diff of core/, modules/, settings/ and libs/ since the tag adds no OnUpdate, ticker or event registration. The scripts it adds are clicks, hovers and edit-box handlers |
| releasing-§2.B12 | Version named everywhere | owed | After the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table. Stale code comments: ruled by the owner 2027-01-02: leave (LibKa0s#193) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is tracked; published as project 1629058. After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20270101-031041/ANALYSIS.md, *Preview and simulation data*: Deferred, for one P2 the owner left (SIM:2026-12-09:TS-8). docs/test-sim/2026-12-31-3/03_FIX_LIST.md has no P1; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes its check | pass | No finding. README.md has not changed since the last record. 235 lines, Usage 1246 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 2 Low, both closed since: BL-45 by 2077511 (read at docs/testing.md:420), BL-63 by a11278f (read at modules/SessionWindow.lua:32 and modules/Export.lua:289) |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | pass | docs/debug-coverage/2026-12-31-3 covers the tree (`holds`), status closed, no blocking row open |
| releasing-§2.W1 | Older smoke debt | warn | 26 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | 0 medium and 0 low bugs; 1 enhancement, #1 Capture store-to-store transfers (bank → warband tab) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest commit under media/screenshots/ 2026-12-27. Visible changes since: 3ee9fe0 (a new Insights chart), 4ca7550 (a Window tab row), 43de216 (a marker on sample exports), 56bc286 and 1241f8e (three Interface rows), 07b584e (chart dates), a11278f (window titles). Showcase: captured at 9136e7d (2026-12-12), 57 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists against the current build | n/a | No docs/validate-seeds.md, so no seed contract |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | None: both Low rows of the newest audit are closed (B17) |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 2 rows left, neither blocking (list below). Lines, Retail and Forever: normal session 90 and 78, steady state 2 and 1, report 131 and 136 |

## What changed since the last record (2027-01-01, at 625e10b2)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- d1d0896 Docs: last sync before 2.3.0 (pure and write-through lists, event and row counts, title-bar marks)

## The last docs sync

- d1d0896 Docs: last sync before 2.3.0 (pure and write-through lists, event and row counts, title-bar marks)

Left by the owner until after 2.3.0, LibKa0s#193: `core/SimSetup.lua:7`

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 625e10b2.

## Smoke checks new since 2.2.0-release (B8)

- INSTALL-5 (docs/smoke-tests.md:64, id line changed since tag): cleared, 2027-01-01
- PANEL-7 (docs/smoke-tests.md:205, id line changed since tag): cleared, 2027-01-01
- PANEL-38 (docs/smoke-tests.md:378, new since tag): cleared, 2026-12-29
- PANEL-39 (docs/smoke-tests.md:386, new since tag): cleared, 2026-12-29
- PANEL-40 (docs/smoke-tests.md:391, new since tag): cleared, 2027-01-01
- PANEL-41 (docs/smoke-tests.md:396, new since tag): cleared, 2027-01-01
- PANEL-42 (docs/smoke-tests.md:404, new since tag): cleared, 2027-01-01
- PANEL-43 (docs/smoke-tests.md:413, new since tag): cleared, 2027-01-01
- PANEL-44 (docs/smoke-tests.md:419, new since tag): cleared, 2027-01-01
- PANEL-45 (docs/smoke-tests.md:425, new since tag): cleared, 2027-01-01
- CAPT-22 (docs/smoke-tests.md:670, new since tag): cleared, 2026-12-30
- LEDG-83 (docs/smoke-tests.md:1081, id line changed since tag): cleared, 2027-01-01
- LEDG-91 (docs/smoke-tests.md:1161, new since tag): cleared, 2026-12-29
- LEDG-92 (docs/smoke-tests.md:1166, new since tag): cleared, 2026-12-29
- INS-23 (docs/smoke-tests.md:1242, new since tag): cleared, 2027-01-01
- INS-24 (docs/smoke-tests.md:1250, new since tag): cleared, 2026-12-29
- INS-25 (docs/smoke-tests.md:1256, new since tag): cleared, 2027-01-01
- INS-26 (docs/smoke-tests.md:1263, new since tag): cleared, 2027-01-01
- INS-27 (docs/smoke-tests.md:1268, new since tag): cleared, 2027-01-01
- SESS-1 (docs/smoke-tests.md:1333, id line changed since tag): cleared, 2027-01-01
- DIAG-37 (docs/smoke-tests.md:1606, new since tag): cleared, 2027-01-01
- DIAG-38 (docs/smoke-tests.md:1613, new since tag): cleared, 2027-01-01
- DIAG-39 (docs/smoke-tests.md:1620, new since tag): cleared, 2027-01-01

## Doc drift (B13)

Ruled, so not counted: `DOCS:core/LauncherSetup.lua:four-menu-entries`. Comments in core/LauncherSetup.lua (:26, :108, :240) and one case's title in tests/test_launcher.lua still list four menu entries, without *Sim mode*. Ruled by the owner 2027-01-01: leave.

Not counted either: docs/automated-tests/RESULTS.md:91 links to 20270101-031041/perf.json, which does not exist. The file is generated, and the kit's runner writes that link whether or not the file is there (tests/_kit/run-automated-tests.sh:1151), so it is LibKa0s's to fix.

## Older open smoke checks (W1), by theme

Line numbers are docs/smoke-tests.md's.

- INSTALL (2): INSTALL-8 (:76), INSTALL-9 (:85)
- SLASH (1): SLASH-12 (:161)
- PANEL (3): PANEL-5 (:192), PANEL-34 (:342), PANEL-35 (:349)
- PROFILE (1): PROFILE-14 (:474)
- STATE (4): STATE-4 (:493), STATE-10 (:512), STATE-11 (:524), STATE-12 (:534)
- COMBAT (1): COMBAT-9 (:584)
- LEDG (7): LEDG-20 (:719), LEDG-52 (:871), LEDG-54 (:878), LEDG-57 (:885), LEDG-86 (:1110), LEDG-88 (:1127), LEDG-89 (:1140)
- SESS (1): SESS-14 (:1365)
- DIAG (1): DIAG-14 (:1499)
- SIM (1): SIM-1 (:1633)
- SKIN (4): SKIN-9 (:1914), SKIN-35 (:2077), SKIN-40 (:2108), SKIN-43 (:2119)

Seven of them, INSTALL-8, INSTALL-9, PANEL-34, PROFILE-14, STATE-4, DIAG-14 and SIM-1, were corrected to match the code by 3a4c5e9, which took the old results off. LEDG-86, LEDG-88 and LEDG-89 lost theirs to a11278f. The owner's word of 2027-01-01 was recorded (c897570) on the release's checks only, so these 26 rows still read as open.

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
