# Test and sim mode re-look, 2026-12-09: 02 Coverage

Rows from `01_INVENTORY.md` §1.1. Columns: **T** the test-mode data set (`LT:BuildTestData`) per
client, **P** the `/bl session` preview per client, **S** the scenarios (`scenario#step`, steps counted
from 1), **K** headless cases, **M** smoke rows. Marks as the command defines them; `✗` marks a source
that draws the row **wrongly** (a currency or fidelity break) and counts as a gap. A cell left blank
means the source does not draw that surface at all.

## Ledger window, History tab

| # | Row | T Retail | T Forever | S | K | M | Status |
|---|---|---|---|---|---|---|---|
| 1 | Typical rows | T | T | S:bank#2 | K:test_ledgertable | M:LEDG-20, FOREVER-4 | covered |
| 2 | Overflow: the table scrolls | T (271 rows) | T | — | K:test_ledgertable | M:LEDG-22 | covered |
| 3 | First-run empty text | — | — | — | — | M:INS-18 (Insights' twin) | **K/M only**: the live view of a fresh install, no case pins the History text |
| 4 | Filtered empty text | T (any filter) | T | — | — | M:INS-18 | covered |
| 5 | Every store | T: bank, warband, guild | T: bank, guild | S:bank#2, warband#2 (Retail), guild#3 | K:test_warband_client | M:LEDG-22, FOREVER-4 | covered |
| 6 | Both directions | T | T | S:bank#2, bank#4 | — | M:LEDG-22 | covered |
| 7 | Gold rows, Qty in coins | T: 1-500 g | T | S:warband#3, guild#5 | — | M:SESS-5 | covered |
| 8 | Gold, largest plausible amount (Qty truncation, the tooltip that untruncates it) | — | — | — (max 1,000 g) | — | — | **gap** |
| 9 | Long item name (flex column) | T | T | — | — | — | covered |
| 10 | Quality 0-5 colors | T | T | S (real items) | — | M:LEDG-22 | covered |
| 11 | Quality 6 and 7 (artifact, heirloom), the non-skin path | — | n/a (no such items) | — | — | — | **gap** (Retail) |
| 12 | Uncached item, `Item <id>` | — | — | — | K:test_ledgertable:83, test_backfill | — | **K only** |
| 13 | Item row hover tooltip | — (no `itemLink`) | — | S (real bag links) | — | — | covered by S; T gap folded into TS-1 |
| 14 | Gold row hover tooltip | T | T | S | — | — | covered |
| 15 | Shift-click link, *Link to chat* | — (disabled, no link) | — | S | — | M:LEDG-23 ✗ (expects it available) | covered by S; smoke row stale (TS-4) |
| 16 | Synthetic rows refuse the writing menu entries | T | T | S | K:test_ledgertable:665 | M:LEDG-23 | covered |
| 17 | Class icon and color for every class | T: 8 of 13 | T: 8 of 9 | S: main and one alt | K:test_testmode_client | M:LEDG-70 | **gap** (partial) |
| 18 | Cross-realm `Name-Realm` | T (Mockrealm) | n/a (no realm) | — | K:test_sample_characters | M:LEDG-70 | covered |
| 19 | `First Surname` identity | n/a | T | — (no Forever step names an alt) | K:test_sample_characters | M:FOREVER-4, FOREVER-9 | covered |
| 20 | Own character among others | — | — | S (main is the player) | — | — | covered |
| 21 | Guild name on guild rows | T (Sample Company) | T | S:guild#3 | — | — | covered |
| 22 | Sort by every column | T | T | — | K:test_ledgertable | M:LEDG | covered |
| 23 | Every Group option | T | T | — | K:test_browser | M:LEDG | covered |
| 24 | Search suggestions | T | T | — | K:test_autocomplete | M:LEDG (line 745) | covered |
| 25 | Saved view ignored on synthetic data | T | T | S | K:test_browser_views | M:LEDG-21 | covered |
| 26 | Date filters across a range over 14 days | T (21 days) | T | — | K:test_testmode_client | M:LEDG-22 | covered |
| 27 | Row stripe and hover alpha, from skin or not | T | T | — | K:test_panel | M:PANEL | covered |
| 28 | Window scale and alpha at min and max | T | T | — | K:test_schema | M:PANEL | covered |
| 29 | Skin, font, texture, outline | T (the picker enters it) | T | — | K:test_skin_picker_preview | M:SKIN | covered |
| 30 | Export CSV, the `wowhead` column | ✗ (synthetic ids: wrong item or none) | ✗ | S (real links) | — | M:LEDG-70 (exports the sample) | **gap** (fidelity) |

## Ledger window, Insights tab

| # | Row | T Retail | T Forever | S | K | M | Status |
|---|---|---|---|---|---|---|---|
| 31 | Cards and charts, typical | T | T | S (3-4 rows) | K:test_insights | M:INS | covered |
| 32 | Top zones, per client | T | T | S | K:test_testmode_client | M:LEDG-22, FOREVER-4 | covered (Retail map 110 currency: TS-1 smoke) |
| 33 | The GOLD block | T | T | S:warband, guild | K:test_insights | M:INS-14 | covered |
| 34 | A large gold total in a card | — | — | — | — | — | **gap** (with row 8) |
| 35 | Empty slice | T (filter) | T | — | K:test_insights | M:INS-18 | covered |

## Current Banking Session window

| # | Row | P Retail | P Forever | S | K | M | Status |
|---|---|---|---|---|---|---|---|
| 36 | Typical rows | P | P | S:bank#2-#4 | K:test_sessionwindow:285 | M:SESS-4 | covered |
| 37 | Empty, `Nothing has moved yet this session.` | — | — | S:bank#1 (open, before a move) | — | M:SESS-1 | covered |
| 38 | Overflow: more rows than its default height | — (6 rows) | — | — (at most 4) | — | — | **gap** |
| 39 | Gold row | P | P | S:warband#3, guild#5 | — | M:SESS-5 | covered |
| 40 | Every row's item exists on the client | P | ✗ (194863, 171276) | ✗ on Forever with the fallback pool | — | M:FOREVER-4 (does not read the names) | **gap** (currency, Forever) |
| 41 | The cyan simulation strip | | | S (every scenario) | K:test_sessionwindow | M:SESS | covered |
| 42 | A marker while the `/bl session` preview shows | — | — | | — | — | **gap** (TS-5) |

## Modes, markers and the simulator

| # | Row | T | S | K | M | Status |
|---|---|---|---|---|---|---|
| 43 | Amber test strip under the title bar, panes shifted | T | | K:test_browser:851 | M:LEDG-52, LEDG-57 | covered |
| 44 | `TEST MODE` badge only without Widgets | T (degraded) | | K:test_browser:898 | M:DEGRADED | covered |
| 45 | Cyan simulation strip on the ledger window | | S (every scenario) | K:test_browser:1067 | M:LEDG-58 ✗, SIM-1 ✗ (stale line) | covered; smoke rows stale (TS-4) |
| 46 | Locked and unlocked | T | S | K | M:LEDG | covered |
| 47 | Stood down: both refused | n/a | n/a | K:test_disabled, test_sim_session | M:SLASH-4, STATE-1 | **K/M only** |
| 48 | Combat ends test mode | n/a (combat-only) | | K:test_browser:884 | M:COMBAT-4 | **K/M only** |
| 49 | Combat stops a simulation | | n/a | K:test_sim_session | M:SIM-6 | **K/M only** |
| 50 | Step panel on every start route | | S | K:test_sim_panel | M:SIM-17 | covered |
| 51 | The session stays marked for its whole run | | ✗: the panel has a close mark and Escape (`modules/Sim.lua:377-393`, no `close = false`) and the ledger window closes too, so a running session can show neither | K:test_sim_checkbox:136 pins the panel hidden mid-run | — | **gap** (standard, TS-3) |
| 52 | Launcher tooltip `Test mode:` line | T | | K:test_launcher | M:INSTALL | covered |
| 53 | Simulation refused in an instance and in a group | | ✗: not refused (`modules/Sim.lua:101-103`) | — | — | **gap** (standard, TS-2) |

## Totals

| | Retail | WoW Forever | Rows |
|---|---|---|---|
| Rows | 53 | 53 | 53 |
| Covered by T, U, S or P | 37 | 37 | 38 (row 18 Retail only, row 19 Forever only) |
| K or M only | 5 (3, 12, 47, 48, 49) | 5 | 5 |
| Gaps (`—` or `✗`) | 9 (8, 11, 17, 30, 34, 38, 42, 51, 53) | 9 (8, 17, 30, 34, 38, 40, 42, 51, 53) | 10 |
| n/a | 2 (19, 40) | 2 (11, 18) | — |

No `U` column: unlocking is not this addon's preview (`01_INVENTORY.md`, B).

## Event-driven features and their steps

| # | Feature | Step | Or why not |
|---|---|---|---|
| 1 | Character-bank deposit and withdrawal | S:bank#2-#4 | |
| 2 | A lagged warband half, held then settled | S:warband#2 (Retail) | |
| 3 | Gold at the warband and guild banks | S:warband#3, #8; guild#5 | |
| 4 | A second character's withdrawal | S:warband#5-#7 (Retail) | **no step on WoW Forever**, where the warband scenario is absent; the guild bank is shared between characters there too (P3, TS-9) |
| 5 | Guild data while away arms nothing | S:guild#1 | |
| 6 | One-sided change; held change dropped at close | S:onesided#2-#5 | |
| 7 | The observed variant's link kept | S:bank#3 | |
| 8 | The session window follows the visit | S:bank#1-#5 (every scenario) | |
| 9 | The capture gate (lists, quality, stores, Track toggles) | any scenario, after the player changes the setting | `modules/SimScenario.lua:22-23` says so; no fixed step, by design |
| 10 | Keyring deposit (WoW Forever) | **none** | the world has no keyring container (`modules/SimWorld.lua` builds BACKPACK, bank and guild only); a step needs a world change (P2, TS-8) |
| 11 | A socketed Forever bank bag records nothing | none | needs the socket container (-2) in the world; deferred with TS-8 |
| 12 | Store-to-store move records nothing | none | needs a store-to-store driver; a natural `onesided` step (P3, TS-9) |
| 13 | Login backfill | none | runs at login, outside any session; K:test_backfill |
| 14 | Retention prune | none | runs at login, outside any session; K:test_database |

## 1.6 The standards check (v2.128.0)

| Rule | Status | Evidence |
|---|---|---|
| preview-mode: a test mode, session-only, ended by combat, refused in it, not cleared by re-locking, ended by *Reset all settings* | compliant | `modules/LedgerTable_TestMode.lua:300-354`; `core/BankLedger.lua:333-336`; `core/Database.lua:424`; `core/State.lua:32` |
| preview-mode / options-ui-§15: the Master-controls *Test mode* row onto the one handler | compliant | `settings/Schema.lua:507-516` |
| preview-mode / launcher-§2: the launcher's *Test mode* entry, grayed while disabled | compliant | `core/LauncherSetup.lua:250-252`; smoke STATE-1 |
| preview-mode / skinning-§10: the picker enters test mode and puts it back | compliant | `core/SkinSetup.lua:419-466`; `tests/test_skin_picker_preview.lua` |
| preview-mode, *A test mode MUST say so*; *Where the strip sits* (window: directly under the title bar, library docking); *One marker per mode*; anti-patterns #97, #118 | compliant | `modules/Browser.lua:756-765` (`dock = "title"`), `:721` (badge only without a strip). The ledger window has no minimized or header-hidden layout |
| preview-mode: the same render path as live data | compliant | `NS.State.testRecords` read through `Database:ActiveLedger` (`core/Database.lua:514`); the preview through the session window's receivers (`modules/SessionWindow.lua:270-273`) |
| preview-mode, the simulator: built on `LibKa0s-Sim-1.0` | compliant | `modules/Sim.lua:430-451` |
| preview-mode / compat: every client read and outward action through `NS.Compat`; `seam:Unwrapped()` empty in a suite | compliant | `core/SimSetup.lua:184`; `tests/test_sim_seam.lua` (H2) |
| preview-mode: refuse stood down, in test mode, in combat | compliant | `modules/Sim.lua:105-118` |
| preview-mode: refuse **in an instance, or in a group** | **not compliant** (MUST, no ratified deviation) | `modules/Sim.lua:101-103` refuses neither. The Sim document reads these as "the world rules that apply to the host" (H5, `version-7.3.12.5-docs.md:1047`; table row `:1021`); the standard reads them unconditionally. **TS-2**, and a standard gap row |
| preview-mode / events-frames-taint-§11: nothing sent, no real player acted on | compliant | the addon sends nothing; `QueryGuildBankTab` guarded |
| preview-mode / savedvariables: no SavedVariables written | compliant | `NS.State.simLog` (`modules/Sim.lua:157, 462`); `tests/test_sim_e2e.lua` "the saved ledger untouched" (H4) |
| preview-mode: a clean stop | compliant | `modules/Sim.lua:458-465` |
| preview-mode: the step panel on every start (anti-pattern #126; binds from LibKa0s v1.113.0, vendored v1.129.0) | compliant | the library's start; `tests/test_sim_panel.lua` (FB2-BL-01 cases) |
| preview-mode: **the session marked for its whole run**; the panel "stays on screen for the whole session", with `close = false` for a host whose session no window strip marks | **not compliant in one state** | the panel keeps its close mark (`modules/Sim.lua:377-393`, no `close`), and the ledger window that carries the strip can be closed; with both closed a session runs unmarked (`tests/test_sim_checkbox.lua:136` hides the panel mid-run). **TS-3**, and a standard gap row on the wording |
| preview-mode: three surfaces onto one handler, no key binding; anti-pattern #112 | compliant | `settings/Schema.lua:543, 1104-1110`; `core/LauncherSetup.lua:277`; `tests/test_sim_checkbox.lua` |
| preview-mode: host members off the library instance | compliant | `NS.SimHost` (`modules/Sim.lua:44`) |
| preview-mode, sample characters, rules 1 to 5 | compliant | `tests/test_sample_characters.lua`; `Sample Company` for the guild |
| preview-mode, sample characters, rule 6 (binds at LibKa0s v1.113.0; vendored v1.129.0); anti-pattern #128 | compliant | `modules/LedgerTable_TestMode.lua:160-167`; `modules/SimWorld.lua:162-189`; the literal scan |
| preview-mode, *Kept current*: **coverage** | 10 gap rows | the matrix above |
| preview-mode, *Kept current*: **currency** | **not compliant on WoW Forever**; Retail stale | Forever draws Retail item names in test mode and Retail ids in the preview and fallback pool (`01_INVENTORY.md` §1.4). Retail's names are Dragonflight and The War Within, none Midnight's (toc-file-§3 names 12.1.5). **TS-1** |
| preview-mode, *Kept current*: **fidelity** | **not compliant** | the test-mode export's `wowhead` column built from synthetic ids (`modules/LedgerTable_TestMode.lua:203`, `core/Util.lua:127-136`); three smoke rows expect what the code no longer draws (LEDG-23, LEDG-58, SIM-1). **TS-1**, **TS-4** |
| preview-mode, *Kept current*: the `ANALYSIS.md` answer | not yet owed | the last release (1.3.0) predates the rule; the next release owes `## Preview and simulation data` |
| slash-commands-§7: the test and sim verbs refused while disabled | compliant | smoke SLASH-4; the dispatcher |
| localization: new labels through `L`, names never | compliant under `localization-§1`'s ratified row | `docs/ARCHITECTURE.md` deviation row |
| testing: the case inventory and the badge | compliant | badge 1901/1901 = the Retail baseline |
| documentation: where the re-look is recorded | owed at Phase 2b | `docs/test-sim/` is not yet in `docs/ARCHITECTURE.md` → `## Documentation map` |
