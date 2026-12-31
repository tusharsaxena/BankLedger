# Test and sim mode re-look 2026-12-31, third pass: coverage and standards check

Marks as the playbook defines them. The rows of the seven earlier bundles stand: no data set and no scenario
changed.

## The new rows (the same on both clients)

| # | Row | Test mode or preview | Sim | Suites | Smoke |
|---|---|---|---|---|---|
| X1 | Session window title, *Bank Ledger · Current Banking Session* | `P`, `/bl session` | `S:bank`, the bank opening | `K:test_sessionwindow` | `M:LEDG-83` |
| X2 | Export dialog title, on History and on Insights | `T`, over the amber strip | `S`, over the cyan strip | `K:test_export` | `M:LEDG-83`, `M:LEDG-88` |
| X3 | Copy window title | `T`, over the amber strip | `S`, over the cyan strip | `K:test_export` | `M:LEDG-83` |

Three rows, three covered, no gap. Whether a title fits at the smallest width is LEDG-83's to say: the headless
run measures no text.

## Older rows still open

Export's *Preparing* state and Insights' loading state, the keyring and socketed-bag steps, and the store-to-store
and second-character steps. The owner answered `leave` to all three on 2026-12-31 and their evidence has not changed.

No event-driven feature was added, so none lacks a step on that account.

## Standards check (v2.154.0)

| Rule | Status |
|---|---|
| preview-mode: test mode, its marker (anti-patterns #97, #118), the simulator (#112, #126), the sample characters (#128) | Compliant, unchanged |
| preview-mode, *Kept current*: *Coverage* | Compliant: test mode or the preview draws every new row |
| preview-mode, *Kept current*: *Currency* | Compliant; same live builds as the last read |
| preview-mode, *Kept current*: *Fidelity* | Compliant; every scenario plays to its end on both clients |
| standalone-windows, *Title text* | Compliant. The step panel keeps the hyphen of *Bank Ledger - SIM*, which the rule allows for a mode word |
