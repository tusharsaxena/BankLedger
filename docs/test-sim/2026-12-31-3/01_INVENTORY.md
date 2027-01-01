# Test and sim mode re-look 2026-12-31, third pass: inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `c0bfac3`. The last re-look is
`docs/test-sim/2026-12-31-2/` (`e8dc9af`), from earlier today. This one reads what changed since it.

- **Standard:** Ka0s WoW Addon Standard **v2.154.0 (2026-12-31)**, from the sibling checkout, clean, HEAD
  `e0d5927` equal to its remote. The `preview-mode` section has not changed since 2026-12-28.
- **Library:** LibKa0s **v1.152.0**, unchanged since the last bundle.
- **Clients:** `retail+forever`. **Interface:** 120107, 16001.
- **Owner's answers:** the three `leave` answers of 2026-12-31 stand. None is waiting to be applied.

## What changed since the last bundle

| Commit | Change | Test or sim impact |
|---|---|---|
| `a11278f` (BL-63) | The session window, the export dialog and its copy window read name, middle dot, view (`modules/SessionWindow.lua:32`, `modules/Export.lua:289`) | All three show in test mode, the session preview or a simulation |
| `ecf2f18`, `3c79bc9`, `2077511`, `0957350`, `c0bfac3` | README, docs, the owner's answers and review bundles | None |

No data set, sample item, scenario, step, driver, simulated world or mode strip changed.

## 1.1 What the addon draws

The surfaces and states of the seven earlier bundles, plus rows X1 to X3 of `02_COVERAGE.md`. No event-driven
feature was added.

## 1.2 Test and sim data

- **A. Test mode.** One switch, `LT:SetTestMode`, and one seeded, session-only data set, unchanged. The Export
  button opens the dialog on the sample rows, under the same title code as live rows.
- **B. The session preview** (`/bl session`) opens the session window itself, so it wears the new title.
- **C. The simulator.** Each scenario that opens the session window opens the same one. The step panel's title
  is still *Bank Ledger - SIM* (`modules/Sim.lua:387`).
- **D, E.** One-shot previews and sample people: unchanged.
- **F. Suites.** `test_export` gained two title cases, and `test_sessionwindow`'s title case changed. The strip
  cases for the export dialog and the session window are unchanged and pass.
- **G. Smoke rows.** LEDG-83, LEDG-86, LEDG-88 and LEDG-89 were rewritten with BL-63 and are blank.
- **H. Docs.** They still describe the switch and the four scenarios correctly.

## 1.4 The client split and currency

- The titles are the same on both clients.
- The newest live builds are still Retail `12.1.7.71586` and WoW Forever `1.60.1.71619` (wago.tools, read again
  for this pass), the ones every sample id was read at on 2026-12-30.

## 1.5 Secret values and combat

Unchanged. A title is fixed text and takes no client value.

## 1.7 Baseline

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua --jobs 4` | 2087 passed, 0 failed, 4 skipped | 2065 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 147 files | (one run) |
