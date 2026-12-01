# 04 Execution plan (BankLedger): LibKa0s v1.114.0 -> v1.124.0

Run: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, branch
`feat/2026-12-01-revendor-libka0s-v1-124`. Git is the state: an item is done when a commit whose
subject starts `<ID>: ` exists on the branch.

| Order | Item | Milestone | What | Depends on | Smoke |
|---|---|---|---|---|---|
| 1 | RV124-BL | M1 | Re-vendor LibKa0s v1.114.0 -> v1.124.0 (blockers: kit suite `test_toc_paths`, the `BankLedger.toc:64` comment, the five IconChooser names in the surface-parity IGNORE, CLAUDE.md's kit revision) | - | SM-01 |
| 2 | RV124A-BL | M2 | Clear-win adoptions `followgrowth`, `hidefor`, `placeor`, `headersetart` (Tooltip minor 2 and WidgetsHeader 3); this bundle's 02-05 and the 01_DELTA corrections land with it | RV124-BL | LEDG-72, LEDG-73, STATE-12 |
| 3 | SD124-BL | M3 | Comprehensive sync-docs | M2 | - |

Each item: characterization tests first (asserting what is drawn or stored), then the new-behaviour
test, then the adoption. Gate per commit: `ka0s-bounded luacheck .` 0/0, `ka0s-bounded lua
tests/run.lua` and `KA0S_KIT_CLIENT=forever` both 0 failed, the 1500-line cap (no `tests/perf.lua`:
the addon's `performance-§12` exemption); `docs/test-cases.md` regenerated and the README badge in step.
