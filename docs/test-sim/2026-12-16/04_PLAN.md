# Test and sim mode re-look, 2026-12-16: 04 Plan and ledger

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` over `03_FIX_LIST.md` (the window fade, FF-2, before
the release that carries everything on `master` since `2.0.0-release`). Branch
`feat/2026-12-16-pre-release`. Files 01 to 03 are frozen; only the ledger below moves.

## Approved rows

All four rows are approved under the owner's instruction of 2026-12-16 ("update test/sim mode data (we'll
be releasing changes soon) for all addons that support it"), as `03_FIX_LIST.md`'s *Owner approval*
records: TS-1, TS-2, TS-3 and TS-4. Every row is P3 (depth) and applies to both clients.

## Owner's answers

No open question was put to the owner; the instruction above approves every row on a feature changed
since `2.0.0-release`.

## Claude's calls

- **No new data set, state word or scenario,** as `03_FIX_LIST.md` decided: the fade draws no data, and
  coverage comes from cases that drive the existing modes through a live fade, plus smoke rows.
- **TS-1 lands in `tests/test_fade.lua`** on that suite's own fresh load (`fresh` / `live`), so its
  preview case reaches `core/SkinSetup.lua`'s `spec.preview` enter and exit on a private copy of the
  module's `previewOpened` flag.
- **TS-2 lands in `tests/test_sim_panel.lua`**, in the shared environment through
  `tests/sim_support.lua`'s `withSession`, because one seam binds one session for good and the addon's
  own `NS.Sim` is the one the real start route drives. Its `liveFade` helper sets the profile's three
  fade keys to on / 0.2 / 0.2 and puts them, and the fader's mode, back whatever the case raised, so the
  suite stands alone in any shard.
- **Scenario:** `bank` (*Personal bank*), on both clients.
- **Smoke IDs:** LEDG-82 and SIM-20, as `03_FIX_LIST.md` names them.
- **Commits:** TS-1 and TS-2 land together (two suites, one gate); TS-3 and TS-4 each alone, TS-4 with the
  regenerated `docs/test-cases.md` and badge.
- **Red seen before green.** Each new case was run against a planted defect in a scratch copy of the tree
  (never in the repo) and failed, then passed on the real tree: `LT:SetTestMode` popping the window in
  at full alpha (TS-1 first case; the second fails with it too); `previewShown` reading
  `frame:IsShown()` (TS-1 second case); `Host.PanelAnchor` reading `frame:IsShown()` (TS-2 first case);
  `SW:EndSession` hiding the frame directly (TS-2 second case).

## Rows left for later

None of the approved rows. The older-feature carry-overs (2026-12-09 TS-8, TS-9, TS-12) stay DEFERRED as
`03_FIX_LIST.md` records.

## Result

- **Baseline before TS-1:** Retail 1972 passed, 0 failed, 4 skipped; WoW Forever 1950 passed, 0 failed,
  26 skipped; `luacheck` 0 warnings / 0 errors in 141 files.
- **Gate after TS-1 + TS-2:** Retail 1976 passed, 0 failed, 4 skipped; WoW Forever 1954 passed, 0 failed,
  26 skipped; `luacheck` 0 / 0 in 141 files.
- **Gate after TS-3 and after TS-4:** the same numbers (docs only): Retail 1976 passed, 0 failed,
  4 skipped; WoW Forever 1954 passed, 0 failed, 26 skipped; `luacheck` 0 / 0 in 141 files.
- **Matrix (the fade's 11 rows):** before, 5 with a case and a smoke row and 6 (F1-F6) with neither;
  after, all 11 with a headless case and a smoke check (F1-F6 by TS-1 / TS-2 and LEDG-82 / SIM-20).
- **Smoke rows owed:** LEDG-82 and SIM-20 (Client: both, Results blank).
- **`docs/ARCHITECTURE.md` Documentation map:** `docs/test-sim/` already registered; no edit.
- **Side finding (reported, left alone):** `lua tests/run.lua --jobs auto` (16 shards) fails 6 cases on
  Retail that pass in the serial run, the same 6 with and without this run's cases (seen on the stashed
  tree): *LedgerTable row menu Delete repaints the History table once*, *Schema:Set on a session-only
  row ... stores nothing*, *OnEnterWorld arms the retention prune once per session*, and three
  `disabled:` launcher cases. Each leans on state an earlier suite in the serial order leaves; none is
  a test/sim case. The new cases pass in their shards.

## Ledger

| ID | Priority | What | Status | Commit |
|---|---|---|---|---|
| TS-1 | P3 | Cases: test mode fades a closed ledger window in; the skin picker's preview entered during a fade-out treats the window as closed and its exit closes it | Done | aa51f74 |
| TS-2 | P3 | Cases: a `bank` start during the ledger window's fade-out reverses it and docks the panel; OpenBank / CloseBank fade the session window | Done | aa51f74 |
| TS-3 | P3 | Smoke rows LEDG-82 and SIM-20 (Client: both, Results blank, listed in *Pending sign-off*; the Index ranges move to LEDG-1 – 82 and SIM-1 – 20) | Done | a938ab5 |
| TS-4 | P3 | Doc lines (windows.md *Fading in and out*, testing.md rows for `test_fade.lua` and a new `test_sim_panel.lua` row), regenerated test-cases.md (1976) and the README badge (1976/1976), Documentation map confirmed (`docs/test-sim/` already registered, no edit) | Done | TS2-3 commit (this ledger's last update) |
