# BankLedger: owed before the release, 2026-12-31

## The owner, in game

- **REL-LOAD-1** (docs/smoke-tests.md:2698), Retail and WoW Forever: log in and `/reload` with Lua errors on. Both results are dated 2026-12-25, before the 2026-12-26 tag, so B7 needs a new one from each client.
- **PANEL-40** (docs/smoke-tests.md:390), both clients: Tool window scale names this addon's windows. Blank, new since the tag (B8).
- **INS-23** (docs/smoke-tests.md:1202), both clients: the Insights cards wear the figure-box look. Blank, new since the tag (B8).
- **INS-25** (docs/smoke-tests.md:1216), both clients: the sample's busy hours do not move with the clock. Blank, new since the tag (B8).

If accepted answers below change code, run these on the build that has those changes.

## The owner, a decision

### Open questions (28)

A question that changes files keeps the verdict blocked until it is answered and any accepted work is done.

#### Audit

- `BL-62` (docs/automated-tests/RESULTS.md:166) Peel the two files past their own size triggers and track the other eight watch-list files under BL-62 (05_EXECUTION_PLAN.md step 2; performance-§10 MUST; Low)? Recommended: Yes. If you want no code moved this close to a release, answer that all ten should only be tracked, which also meets the rule.
- `BL-58` (docs/ARCHITECTURE.md:91) Shorten the Settings Schema section of docs/ARCHITECTURE.md to a summary with one link, and move Launcher and The stand-down to their own pages (05_EXECUTION_PLAN.md step 1; documentation-§3 MUST; Low)? Recommended: Yes. Documents only.
- `BL-45` (docs/ARCHITECTURE.md:93) Correct the wrong and undated counts in the live docs and .luacheckrc (05_EXECUTION_PLAN.md step 1; documentation-§5 MUST and documentation-§6 SHOULD; Low)? Recommended: Yes. Documents and comments only.

#### Settings

- `SETTINGS:words:General/Capture` (settings/Schema.lua:62) Fix the wording on the Capture tab and gray Minimum quality while Record items is off? Recommended: Yes.
- `SETTINGS:words:General/Interface` (settings/Schema.lua:121) Fix the wording on the Interface tab, show the two row opacities in percent, and rename its Windows section to Ledger and session windows? Recommended: Yes.
- `SETTINGS:words:General/History` (settings/Schema.lua:182) Reword the Keep history for tooltip so it says the default? Recommended: Yes.
- `SETTINGS:gap:core/Util.lua:date-and-time-format` (core/Util.lua:22) Add Date format and Time format settings for the ledger window? Recommended: Yes. Both show on every row of the ledger.
- `SETTINGS:gap:modules/LedgerTable.lua:row-height` (modules/LedgerTable.lua:11) Add a Row height setting for the ledger and session tables? Recommended: Yes. Loot History already has the same setting.
- `SETTINGS:gap:modules/LedgerTable.lua:columns` (modules/LedgerTable.lua:70) Let the player choose which columns the ledger and session tables show? Recommended: Leave it for later. Sorting, grouping, saved views and the smallest window width depend on the full list, so it needs its own design.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings-panel.md:1) Record the 14 things that stay fixed, such as the session window closing with the bank and the Insights limits, in a Fixed by design table? Recommended: Yes. Documents only. Name any row you would rather have as a setting.

#### Debug output

- `DEBUG:unsafe:modules/Ledger.lua:OpenContext` (modules/Ledger.lua:967) **Blocks the release.** Stop two debug sites building their text while logging is off? Recommended: Yes. The cost is tiny, but the rule allows none.
- `DEBUG:missing:modules/Ledger.lua:settleBaseline` (modules/Ledger.lua:640) **Blocks the release.** Say which item or gold a held or dropped bank change was about? Recommended: Yes. "My deposit was not recorded" is the likeliest report, and this is where the log stops short.
- `DEBUG:noise:modules/Ledger.lua:CloseContext` (modules/Ledger.lua:1011) Write one close and one session end per guild bank visit, not two of each? Recommended: Yes. Debug lines only; the doubled message behind them is listed as a side finding.
- `DEBUG:missing:settings/Schema.lua:SchemaRuntime:settings.excludedStores` (settings/Schema.lua:924) Show the store names in the log when the excluded stores change? Recommended: Yes. The library already takes a format function for this; the addon passes none.
- `DEBUG:missing:modules/Filters.lua:_notify` (modules/Filters.lua:72) Name the item when the blacklist or whitelist changes? Recommended: Yes. The report shows the lists as they are now; only the trace can show when an item went on one.
- `DEBUG:missing:diagnostics:view` (modules/Diagnostics.lua:272) Show in the diagnostics report which filters and tab the ledger window is on? Recommended: Yes. It answers "rows are missing from my ledger".
- `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker` (core/SkinSetup.lua:537) Say in the log when the skin picker is held for combat, shown or closed? Recommended: Yes. It explains sample rows nobody asked for.
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` (libs/LibKa0s/DebugLogTiming.lua:121) Report on LibKa0s that the open timer builds its log text while logging is off? Recommended: Yes, as a low-severity issue. A yes files a public issue on LibKa0s; nothing changes in this addon.

#### Test and sim data

- `SIM:2026-12-30:TS-2` (docs/test-sim/2026-12-30/03_FIX_LIST.md:15) Fix the Insights day strip, which loses today's bar after the clocks go back? Recommended: Yes. It is a small fix in one function (modules/InsightsWidgets.lua:208) and players in the US and Europe see the fault now, in winter.
- `SIM:2026-12-26:TS-3` (docs/test-sim/2026-12-30/03_FIX_LIST.md:16) Add a /bl test large sample of about 3,500 rows, to show the loading states of a big ledger? Recommended: Leave it. The states last a moment, the suite covers them and you have passed them in game on a real ledger.
- `SIM:2026-12-09:TS-8` (docs/test-sim/2026-12-30/03_FIX_LIST.md:17) Add simulator steps for a keyring deposit and a socketed bank bag on WoW Forever? Recommended: Leave it, as you approved on 2026-12-09. The real move works and FOREVER-6 passed in game.
- `SIM:2026-12-09:TS-9` (docs/test-sim/2026-12-30/03_FIX_LIST.md:18) Add simulator steps for a move between two banks, and for a second character on WoW Forever? Recommended: Leave it, as you approved on 2026-12-09.

#### Docs and dead code

- `DOCS:.luacheckrc:DebugLog.lua-lines` (.luacheckrc:144) Correct the .luacheckrc comment that cites line numbers past the end of the library's debug log file (comment only)? Recommended: Yes. Comment only; dropping the line numbers keeps it true after the next re-vendor.
- `DOCS:tests/test_surface_parity.lua:DebugLog.lua-lines` (tests/test_surface_parity.lua:230) Correct the test comment that cites line numbers past the end of the library's debug log file (comment only)? Recommended: Yes. Comment only; no test changes.
- `DEAD:modules/Browser.lua:_openTimer` (modules/Browser.lua:118) Remove the export B._openTimer, which nothing reads? Recommended: Yes. Remove the line and keep the local function.
- `DEAD:modules/Sim.lua:RepaintMarkers` (modules/Sim.lua:430) Remove the export Host.RepaintMarkers, which no code reads? Recommended: Yes. Remove the line and keep the local function.

#### README

- `README:tool-window-scale` (README.md:77) Mention the Tool window scale setting in the README's section on the ledger window? Recommended: Yes. The setting is new in this release, and the section stays under its 300-word cap.
- `README:insights-hours-and-weekdays` (README.md:97) Mention the new Insights charts of the hours and weekdays you bank in the README? Recommended: Yes. It is new in this release, and that section is only 59 words long.

### The version

2.3.0 (minor) is the proposal; `03_VERSION.md` has the reasons and the release notes. The notes need another draft if accepted work adds something players see.

### Warnings to read

- W1: 17 older smoke checks have no passing result (`01_CHECKLIST.md`).
- W2: one open enhancement, #1 Capture store-to-store transfers (bank → warband tab).
- W3: the screenshots are older than the new Insights chart and the new Window tab row.
- W6: three Low deviations, BL-62, BL-58 and BL-45, all among the questions above.
- W7: six small debug rows, all among the questions above.

## A command

- Everything accepted above, then the release battery (B4, B15) and this checklist: `/dev-copilot:wow-pre-release BankLedger`, once the answers are saved. The battery waits on the two debug questions that block the release (B18).
- README findings (B16), README.md:77 and :97: `/dev-copilot:wow-readme apply`, for the ones accepted.
- Doc and dead-code findings (B13): `/dev-copilot:sync-docs` for the comments, `/dev-copilot:wow-apply-fixes` for the two dead exports.
- Screenshots (W3), if wanted: `/dev-copilot:wow-screenshot-showcase`.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this checklist reads ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then `/dev-copilot:wow-release-checklist after-bump`.
