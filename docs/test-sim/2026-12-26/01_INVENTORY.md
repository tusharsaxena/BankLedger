# Test and sim mode re-look 2026-12-26: inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), Phase 1 (research), run on branch
`feat/2026-12-26-release` at `634626b`, read-only on addon code.

**Why now.** The owner asked on 2026-12-26 to "regenerate test/sim mode data for all addons in the
roster", ahead of a release of every addon. The last deep re-look is `docs/test-sim/2026-12-16/`
(TS2, merged with release 2.1.0 on 2026-12-17). This bundle reads everything since the
`2.1.0-release` tag and re-checks the earlier matrix against today's code.

- **Standard:** Ka0s WoW Addon Standard **v2.142.0 (2026-12-26)**, read from the sibling
  `../WowAddonStandards` checkout, clean, HEAD `10ff37b` equal to `git ls-remote origin master`:
  `standards/STANDARDS.md`, then by its Sections list preview-mode and its neighbors (options-ui,
  launcher, slash-commands, skinning, standalone-windows, frame-layering, compat, clients,
  client-quirks, forever-quirks, events-frames-taint, localization, savedvariables, library-stack,
  testing, automated-tests, documentation, anti-patterns). preview-mode is unchanged in substance
  since v2.133.0.
- **Library:** LibKa0s **v1.142.0**. Vendored Sim minor 9, SimTimeline 3, SimPanel 13,
  SimPanelRender 8: `docs/api/Sim/version-9.3.13.8-docs.md` at tag `v1.142.0`, the document TS2 read
  (no Sim file changed since v1.135.0). New consumer since 2.1.0: `LibKa0s-Export-1.0`'s
  `ExportWindow` (`libs/LibKa0s/ExportWindow.lua`, `GetFrame` `:950`, `GetCopyWindow` `:953`).
- **Clients:** `retail+forever` (`scripts/roster_clients.py BankLedger`).
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations`; the sim's group and
  instance waiver is named in the simulator spec (preview-mode, refusal bullet), not a deviation.
- **Previous answers:**
  - `docs/test-sim/2026-12-16/`: TS-1 to TS-4 (window fade) landed. **Deferred** (from 2026-12-09):
    TS-8 (Forever keyring deposit step), TS-9 (store-to-store and second-character steps on Forever),
    TS-12 (an `Item <id>` row only a case reaches).
  - `docs/automated-tests/20261217-223434/ANALYSIS.md` → `## Preview and simulation data`: the 2.1.0
    answer, **Refreshed**.

## What changed since 2.1.0-release (`2.1.0-release..634626b`)

The diff of `core/`, `modules/`, `settings/`, `locales/` and `defaults/` was read (21 files,
+1114/−529; `modules/Export.lua` and `core/Database.lua` whole).

| Commit(s) | Change | Player-visible? | Test/sim impact |
|---|---|---|---|
| `1552630`, `e120ea7` (IR-R #159) | **Export on the library's `ExportWindow`** with a stepped build (`modules/Export.lua:319-470`): Data set and Format dropdowns, *Preparing... N% (click to cancel)* past 1,000 rows, the copy window | Yes | Export reads `Database:Query` → `Database:ActiveLedger()` (`core/Database.lua:512-515, 738-740`), so **in test mode it exports the sample ledger and in a simulation the sim log**; the dialog and the copy window carry no mode marker (TS-1) |
| `7c11173`, `e6a6c1f`, `1f23c1b`, `2a3389a`, `12ed9b4` (PL-R CACHE/GC) | Views kept under a ledger revision stamp (`core/Database.lua:524-560`): the table's list, filter options, Stats, storage estimate | No (speed) | The stamp keys on the dataset **table** and its length as well as the counter, so a test-mode or sim swap is a new stamp (`K:test_browser_costs` *a delete and a dataset swap each drop the kept views*, *a dataset swap with Insights up runs one Stats pass*) |
| `24b796b` (PL-R STEP) | **Insights steps a Stats pass past `I.STEP_ROWS` 3,000 rows** behind `LibKa0s-Widgets-1.0`'s `LoadingState` (`modules/Insights.lua:170-232`) | Yes, on big ledgers | The sample ledger (about 60 rows) and every scenario stay under the threshold, so neither mode can show the loading state (TS-3) |
| `786b9c8` (PL-R STEP) | Export's CSV built a step a frame past 1,000 rows | Yes, on big ledgers | Same: unreachable from either mode (TS-3) |
| `f94b774`, `a833831` | Search suggestions debounced; search boxes on the library's clear mark | Yes | Same render path in test mode |
| `0ecf632` (PL-R item 9) | The login retention pass waits for combat | No | None (live writes only; never under test or sim) |
| `6dd32ff` (WT-BL) | Window titles read *Bank Ledger* (`NS.BRAND_SHORT`); the sim step panel's title *Bank Ledger - SIM* (`modules/Sim.lua:387`) | Yes | Smoke LEDG-83, passed 2026-12-19 |
| `c38b2bf`, `7144f50` | [TIMING] lines; test mode start and end measured against the transition budget | Debug console | None |
| re-vendors v1.137.0 … v1.142.0, docs | | | None |

## 1.1 What the addon draws

Unchanged since `docs/test-sim/2026-12-16/01_INVENTORY.md` and the 2026-12-09 / 2026-12-14 rows it
carries, plus:

- **The Export dialog** (library `ExportWindow`, DIALOG strata, anchored on the ledger window): Data
  set (*All Data*, *Current View*), Format (CSV, TSV on History), the Export button and its
  *Preparing... N%* state; **the copy window** with the CSV text. Both draw the active dataset.
- **Insights' loading state** while a stepped pass runs (more than 3,000 rows).
- **History on a big ledger** (kept views; no visual change).

Event-driven features: unchanged (bank, warband and guild bank deposits and withdrawals, gold moves,
the reconcile debounce, the session window, the backfill). Scenarios `bank`, `warband`, `guild`,
`onesided` (`modules/SimScenario.lua:104-108`), each with its client gate as recorded in 2026-12-09.

## 1.2 Inventory of test and sim data

Discovery re-run at `634626b` (playbook name pattern and switch/builder grep outside `libs/`,
`tests/_kit/`, `docs/`).

- **A. Test mode.** `LT:SetTestMode` / `LT:ToggleTestMode` (`modules/LedgerTable_TestMode.lua:359-371`),
  driven by `/bl test`, Master controls *Test mode*, the launcher entry and the skin picker's eye;
  ended by its switch, combat start and *Reset all settings* (`core/Database.lua:420-424`);
  session-only (`NS.State.testRecords`). Data set: `LT:BuildTestData()`, seeded (deterministic,
  `tests/test_ledgertable.lua:506`), about 60 rows over 21 days, the client's own item ids
  (`modules/SampleItems.lua`), the library's sample characters and crowd. Surfaces: the ledger window
  (History, Insights), **and, since #159 as before it, the Export dialog and copy window**; never the
  session window. Unchanged by the span.
- **B. Unlock preview.** n/a (windows; test mode is the preview).
- **C. Simulator.** `core/SimSetup.lua` seam; `modules/Sim.lua` descriptor (title now
  `NS.BRAND_SHORT .. " - SIM"`), `modules/SimDrivers.lua`, `modules/SimWorld.lua`,
  `modules/SimScenario.lua`; rows land in `NS.State.simLog` through `Database:Add`, which moves the
  revision (`core/Database.lua:633-639`). Unchanged apart from the title.
- **D. One-shot previews.** The skin picker's eye (test mode); the session window's preview rows as
  2026-12-09 recorded.
- **E. Sample people.** `Sim.Sample(client)`, `Sim.SampleYou`, `Sim.SampleCrowd(client, n, seed)`;
  no `Sample…`/`Mock…` literal outside `tests/`. Unchanged.
- **F. Suites.** New since 2.1.0: `tests/test_browser_costs.lua` (kept views, dataset swaps, stepped
  Insights, timing), additions to `tests/test_export.lua` (ExportWindow, stepped build, Insights
  provider). No case opens the Export dialog with test mode or a sim on and asserts a marker.
- **G. Smoke rows.** New: LEDG-83 to LEDG-90, INS-21, INS-22, COMBAT-10, DIAG-36, REL-LOAD-1, all
  owner-reported pass (PRR3-SMOKE, `304bb04`). **LEDG-85** offers "`/bl test` for the sample" as a
  ledger of "several thousand rows"; the sample is about 60 rows (TS-2). INS-21 says rightly that
  `/bl test` is smaller.
- **H. Docs.** `docs/scope.md`, `docs/slash-dispatch.md`, README Usage (sub-sections, `15a605b`).

## 1.4 The client split

No feature in the span is one-client: ExportWindow, the stepped passes and the caches run the same on
both. The sample's item ids are each client's own (TS-1 of 2026-12-09, `tests/test_testmode_client.lua`
*every row's item id is its client's own, and the export names it*); the span did not touch
`modules/SampleItems.lua`. TOC targets 120107 / 16001.

## 1.5 Secret values and combat

Unchanged: the ledger records out of combat; test mode ends on combat start (COMBAT rows) and the sim
refuses in combat. The Insights and Export steppers pause in combat (Stepper lifecycle). Nothing in
the span adds a combat render path.

## 1.7 Baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs auto` | 2020 passed, 0 failed, 4 skipped (2024) | 1998 passed, 0 failed, 26 skipped (2024) |
| `luacheck .` | 0 warnings / 0 errors in 143 files | (one run) |

Green.
