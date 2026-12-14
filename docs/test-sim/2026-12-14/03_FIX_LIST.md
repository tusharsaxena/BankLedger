# Test and sim mode re-look, 2026-12-14: 03 Fix list

Focus: MIN-BL (the ledger and session windows fold to their title bar; the marker stays visible in
the folded layout). Matrix cells are `02_COVERAGE.md`'s row numbers. Every row below applies to
**both clients** (one code path; the suite runs under both kit profiles; smoke rows *Client: both*).

## Coverage now

23 focus rows (14 ledger, 9 session). Every mode state is reachable by the player (test mode, the
`/bl session` preview or any scenario, plus the player's own click on the minimize mark), so there is
**no P1 and no P2 gap**: the folded marker is compliant with preview-mode's *A minimized window keeps
a marker* on both windows. The gaps are depth: 14 rows with no headless case (L3-L9, S3-S9), 11 with
no smoke check (L4-L9, S3, S5, S6, S8, S9), one guard tested with plain numbers only (L13), and two
doc lines.

The batch added no data, so no new test-mode data set, state word or scenario step is proposed, and
the reasons are recorded (Claude's calls, below). The owner's instruction ("add test mode/sim mode
data for all the new features") is met for this addon by pinning that every existing data set and
scenario keeps its marker through the fold, and by the smoke rows that let the owner see it.

## P1: wrong or unsafe

None.

## P2: player-visible gaps

None.

## P3: depth

### TS-1. The ledger window folded under a simulation has no case (APPROVED)

- **Closes:** L6, L7, L8, L9 (K). **Fix kind:** suite-only.
- **Files:** `tests/test_minimize.lua` (new case; the sim harness from `tests/sim_support.lua`).
- **Characterization test:** "minimize: a simulation on a folded ledger window says SIM in the title
  bar, the expand brings its strip back, and the stop clears the word". Fold the ledger window,
  start the `bank` scenario through `NS.Sim` (the real start route), assert the cyan strip hidden,
  `testBadge` shown reading `SIM`; expand, assert the strip shown with `Host.MarkerText()`'s line
  and the badge hidden; fold again, `/bl sim stop`, assert the badge hidden and, on expand, no
  strip. `-- red under:` dropping `kind ~= "live"` from the badge's folded clause
  (`modules/Browser.lua:730`) or `Host.RepaintMarkers` skipping the ledger window
  (`modules/Sim.lua:427`).
- **Smoke:** owed by TS-6 (LEDG-78).

### TS-2. The session window folded under a simulation has no case (APPROVED)

- **Closes:** S4, S5, S6, S7 (K). **Fix kind:** suite-only.
- **Files:** `tests/test_minimize.lua`.
- **Characterization test:** "minimize: a simulation opens the session window folded on a folded
  profile, says SIM, and the stop clears the word". Set `sessionWindowMinimized = true`, start
  `bank`, drive its `OpenBank` step (the real `BANKFRAME_OPENED` path), assert the window shown,
  folded (title-bar height), the cyan strip hidden and `modeBadge` reading `SIM`; expand, assert the
  strip back with its line and no badge; fold, stop, assert no badge. `-- red under:`
  `SW:UpdateTestStrip`'s badge ignoring `on` (`modules/SessionWindow.lua:626`).
- **Smoke:** owed by TS-6 (SESS-23).

### TS-3. A mode entered or left while already folded is pinned only by a hand-called repaint (APPROVED)

- **Closes:** L1 and S1 (the live badge assertion), L3, L4, S3 (K). **Fix kind:** suite-only.
- **Files:** `tests/test_minimize.lua` (new cases; the existing ledger case keeps its steps).
- **Characterization tests:**
  - "minimize: test mode turned on and off while the ledger window is folded moves only the title-bar
    word": fold a live window (assert no badge), `LT:SetTestMode(true)` (the one handler every
    surface drives), assert badge `TEST MODE` and no strip; `LT:SetTestMode(false)`, assert no badge;
    expand, assert no strip. `-- red under:` `B:OnDatasetChanged` no longer calling
    `UpdateTestStrip` (`modules/Browser_Views.lua:303`).
  - "minimize: the session preview opened on a folded profile opens folded and says SAMPLE": set
    `sessionWindowMinimized = true`, `SW:TogglePreview()`, assert the window folded, `testStrip`
    hidden, `modeBadge` `SAMPLE`; toggle off, assert the window hidden and the badge down.
    `-- red under:` `SW:Show` laying the strip before the fold (`modules/SessionWindow.lua:850`).
- **Test churn:** none; existing cases unchanged.

### TS-4. Combat ending test mode on a folded ledger window has no case or smoke step (APPROVED)

- **Closes:** L5 (K, M). **Fix kind:** suite-only and smoke.
- **Files:** `tests/test_minimize.lua`.
- **Characterization test:** "minimize: combat start ends test mode on a folded ledger window and the
  title-bar word goes with it". Test mode on, fold, fire `PLAYER_REGEN_DISABLED` through
  `addon:OnCombatChanged`, assert test mode off, badge hidden; leave combat, expand, assert no strip.
  `-- red under:` the combat path ending test mode without a repaint (`core/BankLedger.lua:334`).
- **Smoke:** a step in LEDG-78 (TS-6).

### TS-5. The session window's mode badge is not a skin surface (APPROVED)

- **Closes:** S8 (K). **Fix kind:** suite-only.
- **Files:** `tests/skin_facts.lua` (one `surface(...)` beside "the ledger's test badge", `:206`).
- **Characterization test:** the skin-facts suites then assert, per skin, that "the session window's
  mode badge" takes `sem.modeTest` like the ledger's. `-- red under:` the badge created without
  `NS.Skin.Text` (`modules/SessionWindow.lua:683`).
- **Test churn:** the skin suites' surface counts move by one; `docs/test-cases.md` regenerated.

### TS-6. Smoke rows for the folded marker across a simulation, mode changes and combat (APPROVED)

- **Closes:** L4-L9, S3, S5, S6, S8, S9 (M). **Fix kind:** smoke.
- **Files:** `docs/smoke-tests.md`: **LEDG-78** under `## LEDG` after LEDG-77, **SESS-23** under
  `## SESS` after SESS-22, both *Client: both*, Results blank, and both in `## Pending sign-off`.
  LEDG-77 and SESS-22 stay as written (unsigned, steps unchanged).
  - **LEDG-78. The folded ledger window keeps its marker through a simulation and every mode change.**
    Fold the window (live: no red word). `/bl sim` and start Personal bank → the title bar says SIM
    in red, no cyan strip. Expand → the cyan strip reads `SIM: Personal bank. …`, no red word. Fold,
    `/bl sim stop` → the red word goes; expand → no strip. Fold, tick Test mode → TEST MODE; untick →
    gone. Tick Test mode, fold, pull a training dummy → test mode ends, the red word goes; out of
    combat expand → no strip. Repeat the SIM step under two other skins → the word stays red and
    legible. **Fail:** a folded window in test mode or a simulation with no red word, a red word left
    after the mode ended, a strip over a folded window, or a Lua error.
  - **SESS-23. The folded session window keeps its marker when a mode opens it.** Fold the session
    window and close it. Away from a bank, `/bl session` → it opens folded with SAMPLE in red;
    `/bl session` closes it. `/bl sim`, start Personal bank → the session window opens folded with SIM
    in red; expand → the cyan strip; fold, `/bl sim stop` → the red word goes. Drag the session window
    to its narrowest and fold the preview → SAMPLE sits between the title and the minimize mark,
    overlapping neither. Switch skin while folded → the word stays red. **Fail:** a window opened by a
    mode with no red word, the word under the marks, or a Lua error.

### TS-7. The fold's geometry guard is tested with plain numbers only (APPROVED)

- **Closes:** L13 (K with secrets). **Fix kind:** suite-only.
- **Files:** `tests/test_minimize.lua` (using the kit's `tests/_kit/secrets.lua`, `Kit.secret`).
- **Characterization test:** "minimize: a secret geometry read never reaches the fold's arithmetic".
  Stub the title bar's `GetTop`/`GetBottom` and the frame's `GetLeft`/`GetTop` to answer a kit
  secret; assert `B.FoldedHeight` answers the 32 px fallback and `B.PinTop` leaves the anchor alone,
  with no error. `-- red under:` `coord` losing its `IsSecret` check
  (`modules/Browser_Chrome.lua:250`). The window never receives a secret in practice (stored rows
  only); this pins the guard client-quirks-§2's *secret geometry* entry asks for.

### TS-8. Doc lines for the folded marker (APPROVED)

- **Closes:** documentation rows of `02_COVERAGE.md`. **Fix kind:** doc.
- **Files:**
  - `README.md:57`: "in test mode, the `/bl session` preview or a simulation its title bar says so in
    red";
  - `locales/enUS.lua` header (`:8-18`): add the session window's folded mode word (`SIM`, `SAMPLE`)
    in `modules/SessionWindow.lua` to the list of `NS.L` call sites;
  - `docs/windows.md:83-84`: `tests/test_minimize.lua` also pins the mode word through a simulation,
    a mode entered or left while folded, combat, and the secret guard;
  - `docs/testing.md` suite row and the generated `docs/test-cases.md` and README badge, regenerated
    for the new cases;
  - `docs/ARCHITECTURE.md` `## Documentation map`: `docs/test-sim/` already registered (2026-12-09);
    confirm, no edit.

## Owner approval

The owner's instruction in this conversation, 2026-12-14: **"add test mode/sim mode data for all the
new features you added - e.g. in AbsorbTracker, add sim mode data for the new heal absorbs."** Under
it, every P1 row and every P2/P3 row that closes a gap on a focus feature is **APPROVED**: TS-1,
TS-2, TS-3, TS-4, TS-5, TS-6, TS-7 and TS-8 (there is no P1 or P2 row). Rows about older features are
**DEFERRED** for the owner to choose later: the carry-overs below.

## Claude's calls (open decisions, decided)

- **No new test-mode data set, state word or scenario.** MIN-BL draws no data: it hides the body that
  draws the existing data and moves the marker into the title bar. A held state word that folded a
  window (`/bl test folded`) would write `settings.windowMinimized`, a profile key, from test mode,
  which must stay session-only; a scenario step that folded a window would drive a player control
  and write the same key from a simulation, which must save nothing. Both are ruled out; coverage
  comes from cases that run the existing modes through a fold, and smoke rows.
- **Scenario used by the cases and smoke rows:** `bank` (*Personal bank*), on both clients, because
  its first step opens the session window and it exists on WoW Forever (`warband` is Retail only).
- **Smoke row IDs:** LEDG-78 and SESS-23, the next free numbers in each section.
- **No new mode words.** The badges keep `TEST MODE`, `SIM` and `SAMPLE`, already through `NS.L`.
- **One commit per row or one for the run** is the executor's choice; TS-1 to TS-4 and TS-7 touch the
  same file and may land together.

## Trade-offs

- **One data set against many states:** no new data; the existing sets cover every folded state.
- **Overflow without noise:** n/a (the fold shows no rows); the narrow-width badge check is SESS-23.
- **Determinism:** unchanged; the cases use the seeded test data and the scripted `bank` scenario.
- **A scenario against a suite case:** cases plus smoke rows, no scenario (reason above).
- **Per-client scenarios:** `bank` is on both clients; nothing one-client is added.
- **Test churn:** TS-5 moves the skin suites' surface counts by one; no existing case changes.

## Side findings (reported, left alone)

None found in the focus area. The folded badge shows only the mode word; the scenario name and the
stop hint ride the strip and are hidden while folded. preview-mode allows "the mode word or a badge",
so this is compliant, noted for the owner.

## Upstream items (LibKa0s)

- **Candidate, not filed:** `W.Fold` (or `TestStrip`) could carry the folded marker itself, since the
  strip knows its mode and the fold knows the title bar; today each host hand-builds a badge and two
  `and not folded` clauses (`modules/Browser.lua:714-733`, `modules/SessionWindow.lua:611-630`). For
  the owner to weigh across the collection's M6 rollout before filing.

## Deferred carry-overs (older features; DEFERRED for the owner)

| Row | From | Reason |
|---|---|---|
| 2026-12-09 TS-8 | No step for a WoW Forever keyring deposit | Needs a world container, drivers and a Forever-only step; FOREVER-6 checks it in game |
| 2026-12-09 TS-9 | Steps for a store-to-store move and a second character on WoW Forever | World and driver changes for paths a case or smoke row already reaches |
| 2026-12-09 TS-12 | A row with no cached name (`Item <id>`) only a case reaches | Left K-only: a sample row drawing `Item 12345` reads as a broken addon |
