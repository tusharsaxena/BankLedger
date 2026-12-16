# Test and sim mode re-look, 2026-12-16: 03 Fix list

Before the release that carries everything on `master` since `2.0.0-release`. Matrix cells are
`02_COVERAGE.md`'s row numbers. Every row applies to **both clients** (one code path; the suite runs
under both kit profiles; smoke rows *Client: both*).

## Coverage now

The release adds four player-visible changes: the sample "you" in the simulator and the session
preview (RV-BL), the fold and its mode word (MIN-BL, FF-3, R8-BL1), the window fade (FF-2) and the
locked window's hidden grip (R8B-GRIP). The first two were re-looked when they landed (2026-12-14
bundle, RV-BL's own cases and smoke rows) and have no gap left. The grip is chrome no mode reads or
writes (G1-G3 covered). The **window fade** is new since the last re-look: 11 rows, all reachable by
the player in test mode, the preview or a scenario, 5 with a case and a smoke row, and **6 (F1-F6)
with neither**, the routes by which a mode shows or hides a window. No P1, no P2. The release adds
no data, so **no new test-mode data set, state word or scenario** is proposed (Claude's calls,
below).

## P1: wrong or unsafe

None. Every mode route goes through the fader and reads the logical state (`02_COVERAGE.md`,
standards check).

## P2: player-visible gaps

None.

## P3: depth

### TS-1. Test mode and the skin picker's preview reach the ledger window's fader unpinned (APPROVED)

- **Closes:** F1, F2 (K). **Fix kind:** suite-only.
- **Files:** `tests/test_fade.lua` (two new cases, its own `live` helper).
- **Characterization tests:**
  - "fade: test mode turned on fades a closed ledger window in, and turned off leaves it up":
    under `W.FadeMode("live")`, `LT:SetTestMode(true)` on a closed window, assert
    `W.FadeIsFading(f) == "in"` and alpha 0, step to the end, assert shown at Master alpha;
    `LT:SetTestMode(false)`, assert still shown, no fade. `-- red under:` `LT:SetTestMode` opening
    the window with a bare `frame:Show()` (`modules/LedgerTable_TestMode.lua:369`).
  - "fade: the skin picker's preview entered during the ledger window's fade-out treats it as closed
    and its exit closes it": show, finish, `B:Hide()` (fade-out under way), enter the preview
    (through `NS.SkinPickerPreview` or the seam the existing skin suites use), assert the window
    reversed to shown; exit, step to the end, assert hidden. `-- red under:` `previewShown`
    reading `frame:IsShown()` (`core/SkinSetup.lua:446`), which counts the fading window as open, so
    the exit leaves it up.
- **Test churn:** none; existing cases unchanged.

### TS-2. A simulation's routes into the fader are unpinned (APPROVED)

- **Closes:** F3, F4, F5, F6 (K). **Fix kind:** suite-only.
- **Files:** `tests/test_fade.lua` or `tests/test_sim_panel.lua` (the executor's choice; the cases
  need `tests/sim_support.lua`'s `withSession`, so the second is the likelier home).
- **Characterization tests:**
  - "fade: a simulation's start fades the ledger window in and docks the panel beside it, even
    while the window was fading out": live mode; show, finish, `B:Hide()` (fade-out under way),
    assert `Host.PanelAnchor() == nil` (F5); start `bank` through `NS.Sim` (the real start route),
    assert the ledger window's fade reversed (`"in"`), `Host.PanelAnchor()` the window (F4), the
    panel's first point docked to it; step to the end, assert shown. `-- red under:`
    `Host.PanelAnchor` reading `frame:IsShown()` (`modules/Sim.lua:382`): it answers the window
    during the fade-out, so the first assertion fails.
  - "fade: a scenario's OpenBank step fades the session window in and its CloseBank step fades it
    out": live mode; in the `bank` session, drive the `OpenBank` step, assert the session window
    fading `"in"`; drive the `CloseBank` step (or stop the session), assert `"out"` and
    `SW:IsShown()` false at once, the frame hidden only after the step. `-- red under:`
    `SW:EndSession` hiding the frame directly (`modules/SessionWindow.lua:154` → a bare Hide).
- **Test churn:** none; `test_sim_panel:220`'s instant-mode case stays.

### TS-3. Smoke rows for a fade a mode starts (APPROVED)

- **Closes:** F1-F6 (M). **Fix kind:** smoke.
- **Files:** `docs/smoke-tests.md`, Results blank, both listed in `## Pending sign-off`:
  - **LEDG-82** under `## LEDG` after LEDG-81, *Client: both*. **Test mode and the skin picker's
    preview open the ledger window with a fade.** Window tab: both durations at 1.0. With the ledger
    window closed, tick Master controls → *Test mode* → the window fades in slowly with the amber
    strip; untick it → the window stays open on your ledger. Close the window and, while it is still
    fading out, open the skin picker and pick a skin's preview → the window fades back in with test
    mode's rows; leave the preview → the window fades out and is gone. **Fail:** a pop-in, a window
    left open after the preview it was opened for, or a Lua error.
  - **SIM-20** under `## SIM` after SIM-19, *Client: both*. **A simulation's windows fade in and
    out.** Window tab: both durations at 1.0; Lock frame ticked. With the ledger window closed,
    `/bl sim start bank` → the ledger window fades in and the step panel docks beside it; the first
    step opens the session window with a slow fade-in and no resize grip; the bank-closing step fades
    it out. `/bl sim stop`. Close the ledger window and, while it is still fading out,
    `/bl sim start bank` → the window fades back to full and the panel docks beside it, not floating.
    Untick Lock frame. **Fail:** a pop-in, a panel left floating beside a shown window or docked to
    one fading out, a grip on the locked session window, or a Lua error.

### TS-4. Doc lines for the mode routes through the fader (APPROVED)

- **Closes:** the documentation row of `02_COVERAGE.md`'s standards check. **Fix kind:** doc.
- **Files:**
  - `docs/windows.md` *Fading in and out* (`:59-77`): one sentence that test mode, the skin
    picker's preview and a simulation open and close the windows through the same `B:Show`/`B:Hide`
    and `SW:Show`/`SW:Hide`, so they fade, and which cases pin it;
  - `docs/testing.md` suite rows for `test_fade.lua` (and `test_sim_panel.lua` if TS-2 lands there);
  - the generated `docs/test-cases.md` and the README `[Tests]` badge, regenerated for the new cases;
  - `docs/ARCHITECTURE.md` `## Documentation map`: `docs/test-sim/` already registered
    (`:607-609`); confirm, no edit.

## Owner approval

The owner, 2026-12-16: **"update test/sim mode data (we'll be releasing changes soon) for all addons
that support it"**. Under it, every P1 row and every P2/P3 row that closes a gap on a feature changed
since `2.0.0-release` is **APPROVED**: TS-1, TS-2, TS-3 and TS-4 (all P3, all on FF-2's window fade;
there is no P1 or P2 row). Rows about older, unchanged features are **DEFERRED** for the owner: the
carry-overs below.

## Claude's calls (open decisions, decided)

- **No new test-mode data set, held state word or scenario.** None of the release's changes draws
  data: the fade and the fold act on whole windows, the lock on chrome, and the sample "you" already
  landed in the data with its cases. A state word that held a window mid-fade would show nothing a
  player can judge (a fade lasts 0.2 s by default), and one that locked or folded a window would
  write `settings.locked` / `settings.windowMinimized` from test mode, which must stay session-only.
  Coverage comes from cases that drive the existing modes through a live fade, and smoke rows.
- **No grip-lock row.** G1-G3 are covered: no mode reads or writes the lock, and every mode opens the
  windows through the routes `tests/test_grip_lock.lua` drives. SIM-20 carries one locked-profile
  step as a cheap in-game check, without a case of its own.
- **Scenario used by the cases and smoke rows:** `bank` (*Personal bank*), on both clients.
- **Smoke row IDs:** LEDG-82 and SIM-20, the next free numbers in each section. No signed-off row is
  edited.
- **Durations in the smoke rows:** 1.0 s, so the fades are plainly visible (LEDG-79's own setting).
- **Commits:** TS-1 and TS-2 may land together (both suites, one gate); TS-3 and TS-4 each alone, TS-4
  with the regenerated `docs/test-cases.md` and badge.

## Trade-offs

- **One data set against many states:** no new data; the existing data sets reach every fade state.
- **Overflow without noise:** n/a (a fade changes no row count).
- **Determinism:** the cases step the fader by hand (`W.FadeStep`) and use the seeded test data and
  the scripted `bank` scenario; nothing depends on wall time.
- **A scenario against a suite case:** cases plus smoke rows; a fade has no event of its own for a
  step to fire.
- **Per-client scenarios:** `bank` exists on both; nothing one-client is added.
- **Test churn:** new cases only; the README badge and `docs/test-cases.md` move by the new count.

## Side findings (reported, left alone)

- None found. Every routed frame's show and hide in a mode goes through the fader; the two bare
  `frame:Hide()` calls left (`modules/Browser.lua:1193`, `modules/SessionWindow.lua:781`) are at
  build time, before a fader is attached.

## Upstream items (LibKa0s)

- **None to file.** The 2026-12-14 candidate (the folded marker carried by `W.Fold` itself) landed
  upstream as WidgetsHeader minor 6 (LibKa0s v1.134.0) and was adopted here by FF-3. The step
  panel's fade is the library's and DIAG-35 checks it.

## Deferred carry-overs (older features; DEFERRED for the owner)

| Row | From | Reason |
|---|---|---|
| 2026-12-09 TS-8 | No step for a WoW Forever keyring deposit | Needs a world container, drivers and a Forever-only step; FOREVER-6 checks it in game |
| 2026-12-09 TS-9 | Steps for a store-to-store move and a second character on WoW Forever | World and driver changes for paths a case or smoke row already reaches |
| 2026-12-09 TS-12 | A row with no cached name (`Item <id>`) only a case reaches | Left K-only: a sample row drawing `Item 12345` reads as a broken addon |
