# Test and sim mode re-look 2026-12-31: coverage and standards check

Marks as the playbook defines them. The rows of the five earlier bundles stand: no data set and no scenario
changed.

## The span's rows (the same on both clients unless the note says otherwise)

| # | Row | Test mode | Sim | Preview | Suites | Smoke | Note |
|---|---|---|---|---|---|---|---|
| Z1 | Row height at 14, 18 and its largest, ledger table | `T` | `S`, same rows | n/a | `K:test_table_settings` | `M:PANEL-41` | covered; 275 rows scroll at every height |
| Z2 | The same, session window | n/a, live rows | `S`, same rows | `P` | `K:test_table_settings` | `M:PANEL-41` | covered |
| Z3 | Scroll position kept across a height change | `T` | — | `P` | `K:test_table_settings` | `M:PANEL-41` | covered |
| Z4 | Four date forms, cells and Day headings | `T` | `S` | n/a, no date column | `K:test_table_settings` | `M:PANEL-42` | covered |
| Z5 | 12-hour clock, morning and evening, one and two digit hours | `T` | `S` | n/a | `K:test_table_settings` | `M:PANEL-42` | covered; the sample has all four |
| Z6 | Insights date range in the chosen form | `T` | `S` | n/a | `K:test_table_settings` | `M:PANEL-42` | covered |
| Z7 | The per-day strip across a clock change | `T` in those weeks | — | n/a | `K:test_insights` | `M:INS-26` | covered; **2026-12-30 Y11 is closed** |
| Z8 | Strips and fold marker after the file split | `T` | `S` | `P` | `K:test_browser`, `K:test_minimize` | older rows | covered |
| Z9 | A held change named in the log, on hold, on timeout and on close | n/a | `S:onesided#2`, `S:onesided#close` | n/a | `K:test_debug_coverage` | `M:DIAG-37`, `M:SIM-5` | played, but **no sim case read the names, and SIM-5 quoted the old ending** (TS-1) |
| Z10 | One line for each guild bank close | n/a | `S:guild#close` | n/a | `K:test_debug_coverage` | `M:DIAG-37` | played, but **no sim case counted the lines** (TS-1) |
| Z11 | The skin picker's lines around test mode | `T` | n/a | n/a | `K:test_skin_picker` | `M:DIAG-39` | covered |

`S, same rows` means a simulation draws through the same table code; no case changes the setting while one runs.

| | Rows | Covered | Played but not pinned | Not covered |
|---|---|---|---|---|
| Before | 11 | 9 | 2 (Z9, Z10) | 0 |
| After TS-1 | 11 | 11 | 0 | 0 |

## Older rows still open

Export's *Preparing* state and Insights' loading state, the keyring and socketed-bag steps, and the store-to-store
and second-character steps. The owner answered `leave` to all three on 2026-12-31 and their evidence has not changed.

No event-driven feature was added, so none lacks a step on that account.

## Standards check (v2.153.1)

| Rule (preview-mode) | Status |
|---|---|
| Test mode: session-only, ended by combat, refused in it, its row, launcher entry and skin picker | Compliant, unchanged |
| A marker on every display drawing test data (anti-patterns #97, #118) | Compliant; the split moved the code only |
| Simulator: seam, refusals, nothing sent or saved, clean stop, panel on every start (#126), three surfaces (#112) | Compliant, unchanged |
| Sample characters, rules 1 to 6 (#128) | Compliant, unchanged |
| Kept current, *Coverage* | Compliant: every new row above is drawn by a mode or the preview |
| Kept current, *Currency* | Compliant; same live builds as the last read |
| Kept current, *Fidelity* | Compliant; every scenario plays to its end on both clients |
