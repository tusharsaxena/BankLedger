# Test and sim mode re-look, 2026-12-09: 04 Plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run on `feat/2026-12-09-addon-polish` (the
addon-polish run's branch, which takes precedence over a `feat/<date>-test-sim` branch). Files 01 to
03 are frozen from approval on ([APPROVAL.md](APPROVAL.md)); only the ledger below moves.

## Approved fix rows

TS-1, TS-2 (as a deviation row), TS-3, TS-4, TS-5, TS-6, TS-7 and TS-10, as written in
[03_FIX_LIST.md](03_FIX_LIST.md).

## The owner's answers

Recorded in [APPROVAL.md](APPROVAL.md): TS-2 is a deviation row; the P2 and P3 rows taken are TS-5,
TS-6, TS-7 and TS-10; TS-1's Retail table leads with Midnight items.

## Claude's calls

- **Order.** The prose fixes (TS-4) and the two presentation fixes (TS-3, TS-2) land first, because
  they move no pinned dataset. TS-1, TS-6 and TS-10 then land in one commit, so the byte-identical
  pins in `tests/test_testmode_client.lua` move once. TS-5 and TS-7 follow on the session window.
- **Id verification.** Item ids are checked against `ItemSparse` from wago.tools at Retail build
  `12.1.5.70961` (the TOC names 120105) and WoW Forever build `1.60.1.71309` (product `wowf`, the
  newest 1.60.1). An id that is absent from either build's table never lands on that client.

## Rows left for later

| Row | Why |
|---|---|
| TS-8 | Deferred, for the reasons on the row: a Forever keyring step needs a world container, drivers and a Forever-only step for a path FOREVER-6 checks in game, behind the addon's open container probes. |
| TS-9 | Deferred, for the reasons on the row. |
| TS-12 | Left as K-only, for the reasons on the row. |

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-4 | done | `TS: TS-4: smoke rows and docs read what the code draws` |
| TS-3 | done | `TS: TS-3: the step panel is pinned for the whole session` |
| TS-2 | done | `TS: TS-2: ratify the simulator's instance and group waiver` |
| TS-1 | pending | |
| TS-6 | pending | |
| TS-10 | pending | |
| TS-5 | pending | |
| TS-7 | pending | |
