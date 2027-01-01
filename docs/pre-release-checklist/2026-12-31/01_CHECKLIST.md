# BankLedger: release checklist (2026-12-31, check, standard v2.153.1)

Last release: 2.2.0-release (2026-12-26), 24 commits since (plus 12 merges). HEAD 7d61242 on feat/2026-12-30-pre-release.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:51 v1.150.0 = newest tag v1.150.0 (`git ls-remote`); the byte-identity test passes in B4's commit gate |
| releasing-§2.B3 | Standard reference current | pass | All three places present; both quirks stamps v2.153.1 = current v2.153.1 |
| releasing-§2.B4 | Four-suite battery | block | **The gate is green, the battery is missing.** Commit gate at HEAD, all through the bounded runner: Retail 2048 passed, 0 failed, 4 skipped; Forever 2026 passed, 0 failed, 26 skipped; both with `--jobs auto`, the same totals; luacheck 0 warnings / 0 errors in 144 files. Battery: `prerelease.py holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0 under docs/automated-tests/". The tests step ran a green trial and held the recorded run back, waiting for `DEBUG:unsafe:modules/Ledger.lua:OpenContext` and `DEBUG:missing:modules/Ledger.lua:settleBaseline` |
| releasing-§2.B5 | Interface numbers current | pass | BankLedger.toc:1 `120107, 16001`, the shape for Retail and Forever; Retail 120107 = `retail=120107`, passed by the chain (worked out by the command, no owner confirmation on file); Forever 16001 = clients.md:18; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, expected and stamped v2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:2698 REL-LOAD-1, Result at :2702 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`: both dates are before the tag's, 2026-12-26, so this build has no load check on either client |
| releasing-§2.B8 | No smoke debt since the tag | block | 3 of the 9 checks new since the tag have a blank Result: PANEL-40 (docs/smoke-tests.md:390), INS-23 (:1202), INS-25 (:1216) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/BankLedger --state open --label bug` with `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | NS.SCHEMA_VERSION 8 at the tag, 9 at HEAD (core/Namespace.lua:13). tests/test_profiles.lua:515 seeds a store stamped 8 holding `settings.retentionDays`, the one stored value the step changes, runs `NS:RunMigrations` and asserts the stored value; its four `Migrate v9` cases (:526, :532, :540, :547) pass on both clients in B4's gate |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | The addon holds the performance-§12 exemption (docs/ARCHITECTURE.md:727), and its trigger has not fired: the diff of core/, modules/, settings/ and libs/ since the tag adds or removes no line with OnUpdate, an event registration or a tooltip hook |
| releasing-§2.B12 | Version named everywhere | owed | After the bump |
| releasing-§2.B13 | No doc drift outside the README | block | Four findings of the docs step, each an unanswered question, plus the stale counts in `.luacheckrc` that `BL-45` covers and one dead link in a generated file (list below). Re-read at HEAD: the docs step's result still `holds`; relative links and anchors of the 32 live documents, `file:line` citations and the Documentation map checked again, with nothing else found |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is tracked; published as project 1629058 (BankLedger.toc:13). After the bump: `/dev-copilot:wow-update-curseforge-project apply` |
| releasing-§2.B15 | Test and sim data re-looked at | block | It is read from B4's release bundle, which does not exist yet. The re-look itself is done: docs/test-sim/2026-12-30/03_FIX_LIST.md has no P1, and `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes its check | block | Two unanswered questions: `README:tool-window-scale` (README.md:77) and `README:insights-hours-and-weekdays` (README.md:97). Nothing else found: 232 lines; Usage 1168 words, longest part 270, configuration line at :148; no numbered list, no angle-bracket placeholder; badge 2048/2048 = docs/test-cases.md:2444; every player-facing verb is named |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | docs/audits/2026-12-30 (standard v2.153.1): 0 High, 0 Medium, 3 Low. The Low rows are W6 |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | block | docs/debug-coverage/2026-12-30 still covers the tree (`holds`). Two blocking rows are open, both read at HEAD: `DEBUG:unsafe:modules/Ledger.lua:OpenContext` (modules/Ledger.lua:967, modules/Export.lua:431) and `DEBUG:missing:modules/Ledger.lua:settleBaseline` (modules/Ledger.lua:640) |
| releasing-§2.W1 | Older smoke debt | warn | 17 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | 0 medium and 0 low bugs; 1 enhancement, #1 Capture store-to-store transfers (bank → warband tab) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest commit under media/screenshots/ 2026-12-27; visible changes since: 3ee9fe0 (a new Insights chart), 4ca7550 (a new Window tab row), 43de216 (a marker on sample exports). Showcase: captured at 9136e7d (2026-12-12), 41 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists against the current build | n/a | No docs/validate-seeds.md, so no seed contract |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 3: BL-62 (size watch list), BL-58 (the Settings Schema section has not spilled), BL-45 (wrong or undated counts; d343d76 fixed the documents, `.luacheckrc`:15 and :24 are still stale) |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | 6 open rows: 1 noise, 4 missing, and 1 unsafe line inside LibKa0s (list below). Lines, Retail and Forever: normal session 92 and 80, steady state 2 and 1, report 128 and 133 |

## Smoke checks new since 2.2.0-release (B8)

- PANEL-38 (docs/smoke-tests.md:377, new since tag): cleared
- PANEL-39 (docs/smoke-tests.md:385, new since tag): cleared
- PANEL-40 (docs/smoke-tests.md:390, new since tag): blank
- CAPT-22 (docs/smoke-tests.md:635, new since tag): cleared
- LEDG-91 (docs/smoke-tests.md:1121, new since tag): cleared
- LEDG-92 (docs/smoke-tests.md:1126, new since tag): cleared
- INS-23 (docs/smoke-tests.md:1202, new since tag): blank
- INS-24 (docs/smoke-tests.md:1210, new since tag): cleared
- INS-25 (docs/smoke-tests.md:1216, new since tag): blank

## Doc drift (B13)

- `DOCS:.luacheckrc:DebugLog.lua-lines` (.luacheckrc:144): Correct the .luacheckrc comment that cites line numbers past the end of the library's debug log file (comment only)? Unanswered.
- `DOCS:tests/test_surface_parity.lua:DebugLog.lua-lines` (tests/test_surface_parity.lua:230): Correct the test comment that cites line numbers past the end of the library's debug log file (comment only)? Unanswered.
- `DEAD:modules/Browser.lua:_openTimer` (modules/Browser.lua:118): Remove the export B._openTimer, which nothing reads? Unanswered.
- `DEAD:modules/Sim.lua:RepaintMarkers` (modules/Sim.lua:430): Remove the export Host.RepaintMarkers, which no code reads? Unanswered.
- `BL-45`, the part still open: `.luacheckrc`:15 says "61 today" and lints 144 files; `.luacheckrc`:24 says "14 today" where the audit counts 16 stanzas. Unanswered.
- docs/automated-tests/RESULTS.md:90 links to 20261226-134106/perf.json, which does not exist. The file is generated, so the next recorded battery rewrites it.

## Older open smoke checks (W1), by theme

Line numbers are docs/smoke-tests.md's.

- SLASH (1): SLASH-12 (:158)
- PANEL (2): PANEL-5 (:189), PANEL-35 (:348)
- PROFILE (1): PROFILE-14 (:440)
- STATE (3): STATE-10 (:477), STATE-11 (:489), STATE-12 (:499)
- COMBAT (1): COMBAT-9 (:549)
- LEDG (4): LEDG-20 (:684), LEDG-52 (:836), LEDG-54 (:843), LEDG-57 (:850)
- SESS (1): SESS-14 (:1309)
- SKIN (4): SKIN-9 (:1839), SKIN-35 (:2002), SKIN-40 (:2033), SKIN-43 (:2044)

## Open debug rows that do not block (W7)

- `DEBUG:noise:modules/Ledger.lua:CloseContext` (modules/Ledger.lua:1011)
- `DEBUG:missing:settings/Schema.lua:SchemaRuntime:settings.excludedStores` (settings/Schema.lua:924)
- `DEBUG:missing:modules/Filters.lua:_notify` (modules/Filters.lua:72)
- `DEBUG:missing:diagnostics:view` (modules/Diagnostics.lua:272)
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (core/SkinSetup.lua:537)
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (libs/LibKa0s/DebugLogTiming.lua:121)

## Files changed since 2.2.0-release (B11)

No perf bundle in the repo, so the base is the tag.

- core/ChartsSetup.lua
- core/Database.lua
- core/DatabaseStats.lua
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
- libs/LibKa0s/WidgetsToolScale.lua (vendored)
- modules/Browser.lua
- modules/Browser_Views.lua
- modules/Export.lua
- modules/Insights.lua
- modules/InsightsWidgets.lua
- modules/LedgerTable_TestMode.lua
- modules/SampleItems.lua
- settings/OptionsSetup.lua
- settings/Panel.lua
- settings/Schema.lua
- settings/Slash.lua
