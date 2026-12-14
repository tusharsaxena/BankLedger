# Test and sim mode re-look, 2026-12-14: 04 Plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` over `03_FIX_LIST.md` (focus MIN-BL: the ledger and
session windows fold to their title bar, and the title-bar word keeps the mode marker). Branch
`feat/2026-12-14-test-sim`. Files 01 to 03 are frozen; only the ledger below moves.

## Approved rows

All eight rows are approved under the owner's instruction of 2026-12-14 ("add test mode/sim mode data
for all the new features you added"), as `03_FIX_LIST.md`'s *Owner approval* records: TS-1, TS-2,
TS-3, TS-4, TS-5, TS-6, TS-7 and TS-8. Every row is P3 (depth) and applies to both clients.

## Owner's answers

No open question was put to the owner; the instruction above approves every focus row.

## Claude's calls

- **No new data set, state word or scenario.** A fold state word or a sim step that folded a window
  would write the profile keys `settings.windowMinimized` / `settings.sessionWindowMinimized` from
  test or sim mode, which must stay session-only and save nothing. Coverage comes from cases that run
  the existing modes through a fold, and smoke rows.
- **Scenario:** `bank` (*Personal bank*), on both clients.
- **Smoke IDs:** LEDG-78 and SESS-23.
- **Simulation cases run in the shared environment** (`tests/sim_support.lua`'s `withSession`), because
  one seam binds one session for good and the addon's own `NS.Sim` is the one the real start route
  drives. Each case puts both windows back expanded and the two profile keys back to `false`.
- **The secret guard case (TS-7)** installs both `Kit.installSecretValue` and `Kit.installSecretType`
  on a fresh load's env, so a `coord` without its `IsSecret` check would hand the wrapper to the
  arithmetic (where the kit traps it) rather than being caught by the plain `type` check.
- **Commits:** TS-1, TS-2, TS-3, TS-4 and TS-7 touch the one suite and land together; TS-5, TS-6 and
  TS-8 each land alone, TS-8 with the regenerated `docs/test-cases.md` and badge.
- **Red seen before green.** Each new case was run against a planted defect and failed, then the
  defect was reverted: the ledger badge's folded clause narrowed to test mode (TS-1); the session
  badge ignoring the simulation (TS-2) or the preview (TS-3, second case); `B:OnDatasetChanged`
  without its marker repaint (TS-3 first case, TS-4); `coord` without its `IsSecret` check (TS-7); the
  session badge built without `NS.Skin.Text` (TS-5, both skin-switch cases).

## Rows left for later

None of the approved rows. The older-feature carry-overs stay DEFERRED as `03_FIX_LIST.md` records.

## Result

- **Gate after the last fix:** `luacheck` 0 warnings / 0 errors in 139 files; Retail 1951 passed,
  0 failed, 4 skipped; WoW Forever (`KA0S_KIT_CLIENT=forever`) 1929 passed, 0 failed, 26 skipped.
  Baseline before TS-1: Retail 1943 passed, WoW Forever 1921 passed, both 0 failed.
- **Focus matrix (23 rows):** headless cases now reach L3-L9 and S3-S8 (13 of the 14 rows that were
  without one; S9, the badge at the minimum width, is a layout check covered by smoke
  row SESS-23 alone);
  every focus row has a smoke check (LEDG-77/78, SESS-22/23); L13 is tested under kit secrets.
- **Smoke rows owed:** LEDG-78 and SESS-23 (Client: both, Results blank).
- **Side finding fixed in passing:** the README `[tests]` badge read 1922 while `docs/test-cases.md`
  said 1943; TS-8's regeneration sets both to 1951.
- **`docs/ARCHITECTURE.md` Documentation map:** `docs/test-sim/` already registered; no edit.
- **Upstream candidate (not filed):** the folded marker carried by `W.Fold` itself, as `03_FIX_LIST.md`
  records.

## Ledger

| ID | Priority | What | Status | Commit |
|---|---|---|---|---|
| TS-1 | P3 | Case: folded ledger window under the `bank` simulation (SIM word, strip on expand, stop clears) | Done | 5725cd3 |
| TS-2 | P3 | Case: session window opened folded by the `bank` simulation's OpenBank step | Done | 5725cd3 |
| TS-3 | P3 | Cases: test mode on/off through `LT:SetTestMode` while folded; `/bl session` preview on a folded profile | Done | 5725cd3 |
| TS-4 | P3 | Case: combat start ends test mode on a folded ledger window | Done | 5725cd3 |
| TS-5 | P3 | Skin facts: the session window's mode badge as a surface | Done | b44748e |
| TS-6 | P3 | Smoke rows LEDG-78 and SESS-23 | Done | 4ac7170 |
| TS-7 | P3 | Case: the fold's geometry guard under kit secrets | Done | 5725cd3 |
| TS-8 | P3 | Doc lines, testing.md, regenerated test-cases.md and badge | Done | TS-8 commit (this ledger's last update) |
