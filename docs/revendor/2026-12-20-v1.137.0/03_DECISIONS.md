# 03 Decisions: LibKa0s v1.135.0 -> v1.137.0

No interview: a cross-repo run whose bundle pre-decides adoption (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, M4 and `M4_REVENDOR_STEP.md`). No GitHub issue filed.

| Candidate | Decision | Source |
|---|---|---|
| B1 search box stacked debounce | adopt: PL-R-BankLedger | 04_EXECUTION_PLAN M4; owner rulings |
| B2 search box clear mark | adopt: PL-R-BankLedger | owner ruling (the bar's whole-view Clear stays) |
| B3 Stepper / LoadingState / OpenTimer | adopt: PL-R-BankLedger | 01_AUDIT section 5 items 4, 6, 9; section 6 |
| B4 VirtualList | adopt: PL-R-BankLedger | 01_AUDIT section 6 X-6 |
| B5 stepReports | adopt: PL-R-BankLedger | 01_AUDIT section 6 X-9 |
| B6 kept tabs | adopt: PL-R-BankLedger | 01_AUDIT section 6 X-1 |
| B7 fontPreload / skinPickerWarm idle, WhenIdle | adopt: PL-R-BankLedger | 01_AUDIT section 6 X-7, X-8, S-2 |
| B8 perf_budget.lua + tests/perf.lua | adopt: PL-R-BankLedger | 01_AUDIT section 5 item 10 |
| Any other v1.136.0 surface (creature lookups, ItemVendors, QuestsSourcingItem) | deferred, out of scope for this run | not reached by this addon |
| Perf major | settled decline, unchanged | earlier bundles |
