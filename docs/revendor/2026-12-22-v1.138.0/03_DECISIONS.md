# 03 Decisions: LibKa0s v1.137.0 -> v1.138.0

No interview: a cross-repo run whose bundle pre-decides adoption (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, 04_EXECUTION_PLAN M3). No GitHub issue filed.

| Candidate | Decision | Source |
|---|---|---|
| B1 #159 ExportWindow, drop `E:CSVJob` | adopt: this run (IR-R-BankLedger) | adoption matrix, BankLedger row |
| B2 icon crop API and zoom floor | adopt: this run (IR-R-BankLedger) | owner R10, R11, R18 |
| B3 #160 ViewSwitch / KeepProbe check | adopt: this run (IR-R-BankLedger) | owner R17 |
| B4 #154 stepReports | deferred, out of scope | not in the BankLedger row |
| B5 #161 ReorderPool / IsDragging | no site; nothing to adopt | grep finds no ReorderList or `.dragging` |
| B6 #142, #141, #162, `S.Font` role | deferred, out of scope | no site in this addon |
| Perf major | settled decline, unchanged | earlier bundles |
