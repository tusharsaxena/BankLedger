# Test and sim mode re-look 2026-12-26: coverage and standards check

Rows are `01_INVENTORY.md` 1.1; marks as the playbook defines them.

## The carried matrix

The 53 whole-addon rows of 2026-12-09, the 23 fold rows of 2026-12-14 and the window-fade rows of
2026-12-16 are re-checked against `634626b`. The test data, the scenarios and the window render paths
are unchanged, so every cell stands, with TS2's fade fixes applied (`K:test_fade`, `M:LEDG-82`,
`M:SIM-20`). The 2026-12-09 row 30 (the export's `wowhead` column) stays closed: the ids are the
client's own and ExportWindow writes the same columns.

## The span's rows

| # | Row | Test mode | Sim | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| X1 | Export dialog opened in test mode: draws the sample ledger's data sets with a mode marker | `T` (data) | — | — | `M:LEDG-88` (live data only) | **gap: no marker** on the dialog (TS-1) |
| X2 | Copy window after an export in test mode: the sample CSV with a mode marker | `T` (data) | — | `K:test_testmode_client` (*the export names it*: content, not marker) | — | **gap: no marker** (TS-1) |
| X3 | Export dialog and copy window during a simulation: the sim log with the cyan marker | — | `S:bank#…` (data) | — | — | **gap: no marker** (TS-1) |
| X4 | Export *Preparing... N% (click to cancel)* past 1,000 rows | — | — | `K:test_export` (stepped build) | `M:LEDG-86`, `M:LEDG-89` (real ledger) | `K`+`M` only: the sample is about 60 rows (TS-3) |
| X5 | Insights loading state past 3,000 rows | — | — | `K:test_browser_costs` (*Insights over a large dataset steps its pass behind the loading state*, *a new filter restarts the stepped pass*) | `M:INS-21`, `M:INS-22` (real ledger) | `K`+`M` only (TS-3) |
| X6 | History on a big ledger (kept views) | — | — | `K:test_browser_costs` | `M:LEDG-85` | LEDG-85 names `/bl test` as a big ledger; it is not (TS-2) |
| X7 | Kept views drop on a test-mode or sim swap, and come back to live data after | `T` | `S` | `K:test_browser_costs` (*a delete and a dataset swap each drop the kept views*) | — | covered (`K`; the swap itself is what every test-mode and sim smoke row starts with) |
| X8 | Search box clear mark, debounced suggestions | `T` | `S` | `K:test_browser_costs` (suggestions) | `M:LEDG-84`, `M:LEDG-87` | covered |
| X9 | Window titles *Bank Ledger*, sim panel *Bank Ledger - SIM* | `T` | `S` | — | `M:LEDG-83` | covered |
| X10 | Login retention pass waits for combat | `n/a` | `n/a` | `K` | `M:COMBAT-10` | live writes only |

## Totals (span rows; same on both clients)

| | Rows | Drawn by `T`/`S`/`P` and correct | Drawn but unmarked | `K`(+`M`) only | `n/a` |
|---|---|---|---|---|---|
| X1–X10 | 10 | 3 (X7–X9) | 3 (X1–X3) | 3 (X4–X6) | 1 |

Carried rows: as `docs/test-sim/2026-12-16/02_COVERAGE.md` after its plan, with the three 2026-12-09
deferrals (TS-8, TS-9, TS-12) still `K` or `M` only.

## Event-driven features with no scenario step

None new. The span adds no game-event feature; Export and the stepped passes answer clicks.

## Standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, test mode (session-only, ends on combat, refused in it; Master controls row; launcher entry; skin picker) | Compliant, unchanged |
| preview-mode, **a test mode MUST say so on the display**: every display drawing placeholder data carries a text marker, and in a window it is the library's strip under the title bar (anti-pattern #97) | **Not compliant for the Export dialog and copy window** (X1–X3): both are windows with a title bar that draw the active dataset, which is the sample ledger under test mode and the sim log under a simulation, with no strip and no word. The ledger window's strip does not cover them (each is its own window, at DIALOG and above). The gap predates 2.1.0 (the addon's own modal had no marker either; none of the three earlier bundles listed it) and the move onto `ExportWindow` (#159) carried it over |
| preview-mode, the simulator: every window drawing simulated data carries the cyan strip | Not compliant for the same two windows (X3) |
| preview-mode, simulator refusals, nothing sent, no SavedVariables, clean stop, step panel on every start (#126), three surfaces (#112), host members off the library | Compliant, unchanged |
| preview-mode, sample characters 1–6 (#128) | Compliant, unchanged |
| preview-mode, invented-id MUST NOT | Compliant: the export's `wowhead` column names the client's own ids |
| *Kept current*: Coverage | X1–X3 owe a marker; X4–X6 are states neither mode reaches (TS-3, recommended as a recorded *why not*) |
| *Kept current*: Currency | Unchanged and pinned per client |
| *Kept current*: Fidelity | Holds for the data and the scenarios (the caches key on the dataset table, so a mode swap re-reads); LEDG-85's text names a sample that cannot do what the row asks (TS-2) |
| frame-layering-§2/§4 (where a strip on the dialog would sit) | n/a until TS-1 lands |
| library-stack (a gap in what the library draws is an upstream issue) | `ExportWindow` has no marker field (`libs/LibKa0s/ExportWindow.lua`: no strip, no mode hook): upstream item U-1 |
| testing (a case that cannot fail) | No case opens Export under a mode, so nothing would go red if a marker went missing |
