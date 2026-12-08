# Execution plan: Ka0s Bank Ledger review, 2026-12-08

All work lands on `feat/2026-12-08-collection-sweep`, the sweep branch this review ran on, unless the owner directs otherwise (versioning-git). Every commit passes the green gate before it is made:

- `lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua`, both 0 failed
- `ka0s-bounded luacheck .`, 0/0

## Milestones

### M1: Correctness (F-001, F-002, F-003)

Done when C-01, C-02 and C-03 have landed, both profiles are green, and `docs/test-cases.md` plus the README badge equal the new Retail Total.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1.1 | test-author | C-03 (F-003): model the edge as the client does; must go **red** at `48eb1dc` | `tests/test_util.lua`, `tests/test_debug_coverage.lua` |
| T1.2 | lua-refactorer | C-02 (F-002): pass `entering` through `ApplyVisibility` / `VisibilityAllows` | `core/Util.lua`, `core/BankLedger.lua` |
| T1.3 | test-author | C-01 tests (a)–(d), red first | `tests/test_ledger_settling.lua` |
| T1.4 | lua-refactorer | C-01 (F-001): per-id held baseline | `modules/Ledger.lua` |
| T1.5 | doc-sync | regenerate `docs/test-cases.md` (`lua tests/run.lua --list > docs/test-cases.md`) and the badge, **in the same commit as the change that moved the count** | `docs/test-cases.md`, `README.md` |

### M2: Surface fixes (F-004, F-005, F-006)

Done when the three changes have landed and the suites are green.

| Task | Role | Implements | Files |
|---|---|---|---|
| T2.1 | ux-cleanup | C-04 (F-004): clamp the row menu, plus its assertion | `modules/LedgerTable.lua`, `tests/test_ledgertable.lua` |
| T2.2 | ux-cleanup | C-06 (F-006): drop the duplicate `LT:Refresh()` | `modules/LedgerTable.lua` |
| T2.3 | doc-sync | C-05 (F-005) | `docs/data-flow.md` |

### M3: Collection housekeeping (F-007, F-008)

Done when the class-2 loop prints one line across the roster, and the decline register is in the documentation map with `tests/test_docs.lua` green.

| Task | Role | Implements | Files |
|---|---|---|---|
| T3.1 | revendor (cross-repo handoff: the collection sweep) | C-07 (F-007): `/dev-copilot:wow-revendor-libka0s` to the sweep's tag, as its own commit | `libs/LibKa0s/**`, `tests/_kit/**`, `CLAUDE.md` provenance line, `docs/test-cases.md` and the badge if the count moves |
| T3.2 | doc-sync | C-08 (F-008): `docs/declines.md` (Tier 3), the map row, and `docs/ARCHITECTURE.md:888-889` pointing at it | `docs/declines.md`, `docs/ARCHITECTURE.md` |

## Critical path and concurrency map

- **Serialize:**
  - T1.1 → T1.2: red before green on the same behavior.
  - T1.3 → T1.4: the same rule.
  - T2.1 → T2.2: both touch `modules/LedgerTable.lua`.
  - T1.5 must follow T1.2, T1.4 and any count-moving task (T2.1 if it adds a case), and fold into that task's commit.
  - T3.1 touches `docs/test-cases.md` and the badge too, so it serializes after M1 and M2's count changes.
- **Parallelizable:**
  - T1.1/T1.2, T1.3/T1.4 and T2.3 have disjoint file sets.
  - T3.2 is disjoint from everything except `docs/ARCHITECTURE.md`, which no other task touches.
- **Cross-repo:** T3.1 is the sweep's re-vendor. It must land at the same tag LootHistory and TradeCraft settle on, and that tag is set by the sweep coordinator, not here.

## Checkpoints

1. **After T1.1 and T1.3 (red):** a human confirms the new cases fail at `48eb1dc` for the stated reason, before any fix is written.
2. **After M1:** the in-client C-01 and C-02 checks from `03_SMOKE_TESTS.md` (warband overlap, and the pull under both combat modes).
3. **Before T3.1:** confirm the sweep's target tag, then re-run the cross-addon classes 2 and 3 after it lands.

## Commit strategy

One commit per task. Each message carries the finding ID and ends with the session's attribution lines.

- `BL-R1208-01: Combat-edge cases model the client: lockdown is false inside PLAYER_REGEN_DISABLED (F-003)`
- `BL-R1208-02: The visibility pass takes the combat edge from the event (F-002)`
- `BL-R1208-03: Settling cases for overlapping halves (F-001), red`
- `BL-R1208-04: Hold the baseline per item id, so a lagged half survives another movement (F-001)`, with the inventory and badge
- `BL-R1208-05: Clamp the History row menu to the screen (F-004)`
- `BL-R1208-06: Delete repaints History once (F-006)`
- `BL-R1208-07: data-flow.md: one link per id is not exact with two copies present (F-005)`
- `BL-R1208-08: Re-vendor LibKa0s <tag> (F-007)`, through the re-vendor command
- `BL-R1208-09: docs/declines.md, the adoption-decline register (F-008)`
