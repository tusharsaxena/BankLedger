# Final summary: Ka0s Bank Ledger review-and-fix cycle, 2026-12-08

*Written assuming every check in `03_SMOKE_TESTS.md` passed and the plan in `04_EXECUTION_PLAN.md` was carried out.*

## Headline

The capture engine no longer loses a movement when two transactions overlap at the bank. Previously, a deposit whose second half lagged behind the server was wiped from the held baseline the moment another movement completed, so the ledger silently missed it. The General visibility rule's *Only in combat* and *Only out of combat* modes now act at the pull itself: they used to read the game's lockdown flag one instant too early and keep the out-of-combat look through the fight. The tests that hid that bug now model the client's real timing. Smaller fixes clamp the History row menu to the screen, remove a double repaint on Delete and correct one data-flow claim. The cycle also re-vendored LibKa0s with the rest of the collection and added an in-repo register of declined adoptions.

## Counts

Critical fixed: 0, High fixed: 2, Medium fixed: 1, Low fixed: 5.

None deferred.

## Changes by theme

### A. The settle hold tracks each in-flight transaction

- **What changed:** The baseline now advances per item id. A movement that balances moves forward, and a half still in flight stays held until it lands or the 6 s deadline gives up.
- **Why it mattered:** Overlapping warband or bank moves dropped rows permanently, and nothing told the player.
- **Findings / changes:** F-001 / C-01.
- **Files:**
  - `modules/Ledger.lua`
  - `tests/test_ledger_settling.lua`
  - `docs/test-cases.md`
  - `README.md` (badge)

### B. The combat edge takes its answer from the event

- **What changed:** `OnCombatChanged` passes the edge it received into the visibility pass, and the tests drive that edge with the client's real lockdown timing.
- **Why it mattered:** Both combat-bound visibility modes did the opposite of their name at the pull, and the suite stayed green over it.
- **Findings / changes:** F-002, F-003 / C-02, C-03.
- **Files:**
  - `core/Util.lua`
  - `core/BankLedger.lua`
  - `tests/test_util.lua`
  - `tests/test_debug_coverage.lua`

### C. Surface fixes

- **What changed:** The row menu is clamped to the screen, Delete repaints once, and `docs/data-flow.md` now states the link limitation the Known Limitations list already carried.
- **Why it mattered:** *Delete* could sit off-screen, and the docs contradicted each other.
- **Findings / changes:** F-004, F-005, F-006 / C-04, C-05, C-06.
- **Files:**
  - `modules/LedgerTable.lua`
  - `tests/test_ledgertable.lua`
  - `docs/data-flow.md`

### D. Collection housekeeping

- **What changed:** LibKa0s was re-vendored to the sweep's tag. `docs/declines.md` now collects every declined adoption with its reason and re-check trigger.
- **Why it mattered:** BankLedger was running newer library minors it had never tested whenever it shared a session with Loot History or TradeCraft. Its declines were readable only by opening seven GitHub issues.
- **Findings / changes:** F-007, F-008 / C-07, C-08.
- **Files:**
  - `libs/LibKa0s/**`
  - `tests/_kit/**`
  - `CLAUDE.md`
  - `docs/declines.md`
  - `docs/ARCHITECTURE.md`

## API / behavior changes

- *Only out of combat* now hides the ledger and session windows at the pull, and *Only in combat* shows them at the pull.
- Overlapping bank movements are each recorded.
- No slash command, setting, saved-variable key or locale string was added, renamed or removed.

## Saved-variable / migration notes

None. `NS.SCHEMA_VERSION` is unchanged.

## Deprecated-API migrations

None.

## Test and complexity movement

- **Retail:** 1880 before. The figure after is the regenerated Total, which rises by the new settling cases and by any row-menu case. Fill it in from the regenerated `docs/test-cases.md`.
- **Forever:** 1859 before, rising by the cases that are not `WARBAND_ONLY`.
- `docs/test-cases.md` and the README `[tests]` badge moved in the same commits as the counts.
- **Complexity:** `settleBaseline` grows, and the residual computation sits in its own helper. The next release's regeneration should confirm zero functions above CCN 15. The committed `RESULTS.md` (newest row `20261104-042200`) is not regenerated here.

## Known follow-ups

- **Close-time reconcile:** whether a move made inside the 0.35 s debounce and immediately followed by closing the bank is captured. This depends on whether bank containers still read at `BANKFRAME_CLOSED`, and it is unverified headless. It is worth one in-client probe.
- **Guild-bank overlap with another member's withdrawal** of the same item in one pass. This is a documented limitation ("Guild-bank withdrawals by other players are invisible"). It is not in scope.

## Verification evidence

- `03_SMOKE_TESTS.md`, with its sign-off table filled in.
- The commit range on `feat/2026-12-08-collection-sweep` from `BL-R1208-01` to `BL-R1208-09`.

## Suggested PR description

```
BankLedger: review 2026-12-08 fixes

- F-001 (High): hold the capture baseline per item id, so a lagged half survives another movement
  completing in the same visit (overlapping warband/bank moves were silently dropped)
- F-002 (High) / F-003 (Medium): the General visibility rule's combat edge takes its answer from the
  event; InCombatLockdown() is false inside PLAYER_REGEN_DISABLED (events-frames-taint-§2), and the
  combat-edge cases now model that timing
- F-004/F-005/F-006 (Low): clamp the row menu, one link per id is not exact with two copies, one
  repaint per Delete
- F-007 (Low): re-vendor LibKa0s with the collection sweep
- F-008 (Low): docs/declines.md, the adoption-decline register

Tests: Retail 1880 -> <new>, Forever 1859 -> <new>; docs/test-cases.md and the badge moved with them.
```
