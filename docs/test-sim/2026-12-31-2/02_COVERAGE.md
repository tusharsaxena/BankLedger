# Test and sim mode re-look 2026-12-31, second pass: coverage and standards check

Marks as the playbook defines them. The rows of the six earlier bundles stand: no data set and no scenario
changed.

## The new rows (the same on both clients)

| # | Row | Test mode | Sim | Suites | Smoke |
|---|---|---|---|---|---|
| W1 | Day axes of both day strips, in the four date forms | `T` | `S`, same charts | `K:test_table_settings` | `M:INS-27` |
| W2 | Day hover texts and the *busiest day* card, in the four forms | `T` | `S`, same charts | `K:test_table_settings` | `M:INS-27` |
| W3 | Hour axis and hover texts, 24-hour and 12-hour, midnight and noon included | `T` | `S`, same charts | `K:test_table_settings` | `M:INS-27` |
| W4 | Heatmap axis, column and cell hover texts, both clocks | `T` | `S`, same charts | `K:test_table_settings` | `M:INS-27` |
| W5 | The Insights export keeps its own day and hour forms | `T` | `S`, same export | `K:test_table_settings` | `M:INS-27` |

`S, same charts` means the Insights tab draws a simulation through the same code; no scenario changes the setting.

Five rows, five covered, no gap. Whether `12 PM` fits under its bar is INS-27's to say: the headless run measures
no text.

## Older rows still open

Export's *Preparing* state and Insights' loading state, the keyring and socketed-bag steps, and the store-to-store
and second-character steps. The owner answered `leave` to all three on 2026-12-31 and their evidence has not changed.

No event-driven feature was added, so none lacks a step on that account.

## Standards check (v2.154.0)

`preview-mode` has not changed since the last check, and neither has any code it governs.

| Rule (preview-mode) | Status |
|---|---|
| Test mode, its marker (anti-patterns #97, #118), the simulator (#112, #126) and the sample characters (#128) | Compliant, unchanged |
| Kept current, *Coverage* | Compliant: every new row is drawn by test mode |
| Kept current, *Currency* | Compliant; same live builds as the last read |
| Kept current, *Fidelity* | Compliant; every scenario plays to its end on both clients |
