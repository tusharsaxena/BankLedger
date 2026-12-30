# Test and sim mode re-look 2026-12-30: coverage and standards check

Marks as the playbook defines them. The rows of the four earlier bundles stand, because neither the
simulator nor the session preview changed; the exceptions are named below.

## The span's rows (the same on both clients)

| # | Row | Test mode | Sim | Suites | Smoke | Note |
|---|---|---|---|---|---|---|
| Y1 | Export dialog marked while its rows are samples | `T` | — | `K:test_export` | `M:LEDG-91` | covered; was a P1 |
| Y2 | Export dialog marked in a simulation | — | `S:bank` | `K:test_export` | `M:LEDG-91` | covered; was a P1 |
| Y3 | Copy window keeps the marker its text was made under | `T` | `S:bank` | `K:test_export` (the text carries no marker line) | `M:LEDG-92` | covered; was a P1 |
| Y4 | The heatmap, with quiet, busy and empty hours | `T` | `S` | `K:test_insights` | `M:INS-24` | drawn, but **its shape moved with the clock** (TS-1) |
| Y5 | Movements By Hour Of Day leans to the evening | `T` | — | **—** | `M:LEDG-22` | **the same fault** (TS-1) |
| Y6 | The heatmap hides on an empty slice | `T` with a filter | — | `K:test_insights` | `M:INS-24` | covered |
| Y7 | Figure-box cards | `T` | `S` | `K:test_skin_chrome` | `M:INS-23` | covered; Result blank |
| Y8 | No line under the tabs | `T` | `S` | `K:test_skin_chrome` | `M:SKIN-35` | covered |
| Y9 | Tool window scale at 0.5 and 2 | `T` (Export) | `S` (step panel) | `K:test_export` | `M:PANEL-38` | covered |
| Y10 | The 90-day window | `n/a` | `n/a` | `K:test_profiles` | `M:CAPT-22` | live data only |
| Y11 | The day strip across the end of daylight saving | `T` on those weeks | — | — | — | **render fault** (TS-2) |

| | Rows | Covered | Drawn wrong | `n/a` |
|---|---|---|---|---|
| Before | 11 | 7 | 3 (Y4, Y5, Y11) | 1 |
| After TS-1 | 11 | 9 | 1 (Y11) | 1 |

## Older rows still open

| Row | State |
|---|---|
| X4 to X6 of 2026-12-26: Export's *Preparing* state, Insights' loading state, History on a big ledger | `K` and `M` only (TS-3) |
| 10 and 11 of 2026-12-09: a keyring deposit and a socketed bank bag on WoW Forever | no step (TS-4) |
| 4 (WoW Forever) and 12 of 2026-12-09: a second character, a store-to-store move | no step (TS-5) |
| 12 of 2026-12-09's feature list: an uncached `Item <id>` row | `K` only on purpose, approved then; it would look like a broken addon in the sample. Closed, not carried again |

No event-driven feature was added since the last release, so none lacks a step on that account.

## Standards check (v2.153.1)

| Rule (preview-mode) | Status |
|---|---|
| Test mode: session-only, ended by combat, refused in it, its row, launcher entry and skin picker | Compliant, unchanged |
| A marker on every display drawing test data (anti-patterns #97, #118) | **Compliant**: the export windows now carry the library's strip |
| Simulator: seam, refusals, nothing sent or saved, clean stop, panel on every start (#126), three surfaces (#112) | Compliant, unchanged |
| Sample characters, rules 1 to 6 (#128) | Compliant |
| No invented id reaches the client | Compliant; every sample id is the client's own |
| Kept current, *Coverage* | Compliant for this release's features |
| Kept current, *Currency* | Compliant at 12.1.7.71586 and 1.60.1.71619 |
| Kept current, *Fidelity* | **Not compliant until TS-1**: the sample promised an evening-leaning day and drew another |
