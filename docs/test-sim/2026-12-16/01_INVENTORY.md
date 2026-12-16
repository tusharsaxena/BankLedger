# Test and sim mode re-look, 2026-12-16: 01 Inventory

Bank Ledger, branch `feat/2026-12-16-pre-release`, HEAD `69fd480` (the merge of owner feedback
round 9). Run by `/dev-copilot:wow-test-sim-mode-data`, Phase 1 and Phase 2a, before the release
that carries everything on `master` since the tag `2.0.0-release`. Whole-addon scope; the rows the
release adds or changes are the focus of the fix list. Frozen from the owner's approval of
`03_FIX_LIST.md` on.

## Inputs read

| Input | Value |
|---|---|
| Standard | Ka0s WoW Addon Standard **v2.134.0** (2026-12-16). Read from the sibling `../WowAddonStandards` checkout, clean, on `master`, HEAD `4d318fe` equal to `git ls-remote origin master` (the spec's stand-in rule). Sections reached through the Sections list: `preview-mode` whole, `standalone-windows` (*The minimize mark*, *Locking*, *Fading in and out*), `anti-patterns` (#97, #118, #126, #128, #133, #134, #135), `client-quirks`, `testing`, and the rest of the spec's neighbor list as each row needed them |
| Vendored LibKa0s | **v1.135.0** (root `CLAUDE.md:49`) |
| Sim API document | `../LibKa0s` at tag `v1.135.0`, `docs/api/Sim/version-9.3.13.8-docs.md`, matching the vendored minors (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 8). Read for the host contract H1-H10, *What the library enforces*, *Sample characters* and the 9.3.13.8 change (the step panel fades, `IsPanelShown` logical) |
| Clients | `retail+forever` (`scripts/roster_clients.py BankLedger`) |
| Documented deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: the fold's two profile keys and the fade's three keys are ordinary profile settings, not carve-outs; `localization-§1` (English only) still ratifies the English mode words. No row touches test or sim data |
| Last release answer | `docs/automated-tests/20261210-233338/ANALYSIS.md` → `## Preview and simulation data`: **Refreshed** (2.0.0), citing the 2026-12-09 bundle |
| Last deep re-looks | `docs/test-sim/2026-12-09/` (whole addon; all approved rows done; TS-8, TS-9 deferred, TS-12 left K-only) and `docs/test-sim/2026-12-14/` (focus MIN-BL, the fold; TS-1 to TS-8 all done, `04_PLAN.md` ledger) |

## What the release adds (`git log 2.0.0-release..HEAD`)

| Commit(s) | Player-visible change | Test/sim reach | Covered by an earlier re-look? |
|---|---|---|---|
| `be22664` RV-BL | The simulator's main character and the `/bl session` preview draw the **sample "you"** (`NS.SampleYouAs`, `core/SimSetup.lua:187`; `modules/SimWorld.lua:163`; `modules/SessionWindow.lua:238-243`), never the player's real name | sim, preview | Yes: landed with `tests/test_sample_characters.lua`, `tests/test_sim_e2e.lua`, `tests/test_sessionwindow.lua` under `T.assertNoRealName`, smoke SESS-21, SIM-19 |
| `79cb235`, `f728883`, `64a8561` MIN-BL, BL-M6REV | The ledger and session windows **fold to their title bar**; the Insights pane repaints on expand | every mode, by the player's click | Yes: the 2026-12-14 bundle, whole |
| `79e2e62` FF-3, `bd669b8` R8-BL1 | The folded **mode word is the fold's own** (`B.FoldMarker`, `modules/Browser_Chrome.lua:322`; `W.Fold`'s `spec.marker`), in the strip's color (amber TEST MODE / SAMPLE, cyan SIM) and the title's own font and size; the hand-built session `modeBadge` deleted | test, preview, sim | Yes in substance: FF-3 kept every state the 2026-12-14 cases pinned and re-read them through `fold:MarkerShown()` / `fold:Marker()` (`tests/test_minimize.lua`), the skin facts surface moved to the fold's marker (`tests/skin_facts.lua`), smoke LEDG-81, SESS-25 (amended LEDG-77/78, SESS-22/23) |
| `79eecb8` FF-2 | **Window fade** (LibKa0s#98): the ledger window, the session window and the Export dialog fade in and out through `NS.Util.FadeShow` / `FadeHide` / `FadeShown` (`core/Util.lua:337-398`); the General > **Window** tab (`settings.fade`, `fadeIn`, `fadeOut`); the library's windows (console, copy box, **step panel**, skin picker) follow it | test mode and sim open and close these windows | **No.** New since 2026-12-14. Its cases (`tests/test_fade.lua`, 11) open the windows by their own verbs; none drives a mode's route under a live fade |
| `763e534` R8B-GRIP, `c3f50d2` R8B-RV1 | A **locked window hides its resize grip** (both windows, `isLocked = NS.Util.IsFrameLocked`, `modules/Browser.lua:1155`, `modules/SessionWindow.lua:754`; the degraded grip, `core/CoreSetup.lua`) | none: the lock is chrome, no mode reads or writes it | n/a for data; see 1.1 below |
| `4f66ea0`, `3ae3954`, `5bfd3c8`, `c3f50d2` | Re-vendors v1.132.0, v1.133.0, v1.134.0, v1.135.0 | the step panel fades (SimPanelRender 8) | The panel's own fade is the library's (DIAG-35 checks it in game) |
| `3b84bb2` R9-SMOKE | Smoke results only | — | — |

## 1.1 What the addon draws

The whole-addon row list is the 2026-12-09 bundle's `01_INVENTORY.md` (53 rows across the History
tab, the Insights tab, the session window and the modes), unchanged by this release except for the
rows below. Every state category was walked for each new or changed row.

### Window fade (FF-2), per window: ledger, session, Export

- **Surfaces.** The three windows as whole units; rows, bars and strips inside them never fade
  (standalone-windows, *Fading in and out*, C8). The library's step panel, console, copy box and
  skin picker fade by the library.
- **States.** Fading in (from 0 to Master alpha), fading out (logically hidden from its first
  frame), reversed by a second press, at 0 s and switched off (instant), Master alpha below 1 (the
  resting alpha), Escape (instant), General visibility hiding and re-showing a fading window, in
  combat (none of the windows is secure, so they fade both ways).
- **Mode routes that show or hide these windows** (each a show or hide the rule says goes through
  the fader):
  - test mode on opens the ledger window: `LT:SetTestMode(true)` → `NS.Browser:Show()`
    (`modules/LedgerTable_TestMode.lua:358-369`) → `NS.Util.FadeShow` (`modules/Browser.lua:1215`);
  - the skin picker's preview reads the ledger window's logical state to know whether its enter
    opened it, and its exit closes it through `B:Hide` (`core/SkinSetup.lua:444-470`);
  - a simulation's `prepare` opens the ledger window (`modules/Sim.lua:164-175`, `:168`), and the
    step panel docks beside it only while it is logically shown (`Host.PanelAnchor`,
    `modules/Sim.lua:380-384`);
  - every scenario's `OpenBank` step opens the session window through the real session path
    (`SW:StartSession` → `SW:Show` → `FadeShow`, `modules/SessionWindow.lua:126-135`, `:850`); its
    `CloseBank` step and the stop's `DropContext` close it (`SW:EndSession` → `SW:Hide` →
    `FadeHide`, `:147-156`, `:854`);
  - the `/bl session` preview opens and closes the session window (`SW:TogglePreview`, `:290-310`).
- **Event-driven.** The `OpenBank` and `CloseBank` steps are the event-driven edges (a bank frame
  event opening and closing the session window). Both have steps in every scenario.
- **Client.** One code path on both clients.

### Locked window hides its grip (R8B-GRIP)

- **States.** Locked and unlocked; folded and expanded while locked; first built while locked; every
  lock route; the degraded grip.
- **Mode reach.** None: test mode, the preview and the simulator neither read nor write
  `settings.locked`, and a mode opening a window reaches the same `B:Show` / `SW:Show` that
  `tests/test_grip_lock.lua` drives ("locked while the window is closed, the grip stays hidden when it
  opens"). The player can lock and unlock in any mode.

### The folded mode word (FF-3, R8-BL1) and the sample "you" (RV-BL)

Rows as the 2026-12-14 bundle (ledger L1-L14, session S1-S9) and the 2026-12-09 bundle's sample
rows; the word's look moved from a red hand-built badge to the fold's own marker in the strip color
and the title's font. No new state.

## 1.2 Inventory of test and sim data

Both discovery commands of the spec were run over tracked files outside `libs/`, `tests/_kit/` and
`docs/`. The release added **no data set, state word, scenario, step, sample person or one-shot
preview**; the only data-side change is RV-BL's sample "you".

- **A. Test mode.** One handler, `LT:SetTestMode` (`modules/LedgerTable_TestMode.lua:358`), driven by
  `/bl test`, the Master-controls *Test mode* row, the launcher entry and the skin picker's preview.
  Data set `LT:BuildTestData`, seeded, per client, session-only (`NS.State.testRecords`); people from
  the library (`NS.SampleCharacterOf`, `NS.SampleCrowdCharacterOf`, seed `LT.TEST_CROWD_SEED = 104`,
  `:153-170`). Ended by its switch, by combat start (`core/BankLedger.lua:331-344`) and by the
  stand-down. State words: none. Opens the ledger window (now with a fade-in).
- **B. Unlock preview.** Not applicable (unchanged).
- **C. Simulator.** Seam setup `core/SimSetup.lua`; host `modules/Sim.lua` (refusals `:100-140`,
  prepare `:164`, panel `:386-412`, marker `:417-430`); world `modules/SimWorld.lua`; drivers
  `modules/SimDrivers.lua`; scenarios `modules/SimScenario.lua`: `bank`, `warband` (Retail only),
  `guild`, `onesided`, unchanged. The step panel now fades in and out (SimPanelRender 8) and
  `sim:IsPanelShown()` is logical.
- **D. One-shot previews.** `/bl session` (`SW:TogglePreview`), unchanged except the sample "you"
  and the fade. The skin picker's preview (`core/SkinSetup.lua:437-470`), unchanged except that it
  reads `FadeShown`.
- **E. Sample people.** All from the library: the five protagonists, the seeded crowd, and from
  RV-BL the sample "you" (`Sim.SampleYouAs`) for the sim's main character and the preview. No
  `Sample…`/`Mock…` person literal outside `tests/` (guild `Sample Company` is addon data under
  rules 1-5).
- **F. Suites.** As the 2026-12-14 inventory, plus:
  - `tests/test_fade.lua` (11 cases): each window under instant and live fades, the toggle's
    reversal, 0 s and off, Master alpha, General visibility, the library console. Opens each window
    by its own verb (`B:Show`, `SW:Show`, `Export:Open`); **no case reaches a window through
    `LT:SetTestMode`, `Host.Prepare`, an `OpenBank`/`CloseBank` step or the skin picker's preview
    under `W.FadeMode("live")`**.
  - `tests/test_sim_panel.lua:220-226` pins `Host.PanelAnchor` against `B:Hide` / `B:Show` in the
    kit's instant mode only: a fade-out never runs there, so the logical read is not distinguished
    from `frame:IsShown()`.
  - `tests/test_grip_lock.lua` (8 cases) and a degraded case in `tests/test_surface_parity.lua`.
  - `tests/test_minimize.lua` (FF-3 re-pins and R8-BL1's font case), `tests/skin_facts.lua`.
- **G. Smoke rows added or changed since 2.0.0-release**, all signed off by the owner on 2026-12-16
  (R9-SMOKE): SESS-21, SIM-19 (sample "you"); LEDG-77, LEDG-78, SESS-22, SESS-23, DIAG-34 (fold);
  LEDG-81, SESS-25 (the fold's marker); PANEL-37, LEDG-79, LEDG-80, SESS-24, DIAG-35 (fade);
  STATE-13, STATE-14, DEGRADED-18 (grip). DIAG-35 fades the step panel by `/bl sim` and
  `/bl sim stop`; SESS-24 fades the session window by a real bank and by `/bl session`. **No row
  watches a fade on a window a mode opens or closes: test mode opening the ledger window, a
  simulation's start opening it, its OpenBank/CloseBank steps fading the session window, or a
  simulation started while the ledger window is still fading out.**
- **H. Docs.** `docs/windows.md:59-77` (*Fading in and out*; names the skin picker's preview and the
  step panel's dock as logical readers, but not the mode routes that show and hide the windows);
  `docs/windows.md` fold and lock sections; `docs/testing.md:403-410`; README Usage.

## 1.4 The client split

| Source | Retail | WoW Forever |
|---|---|---|
| Fade helpers and every mode route above | one path | the same path; no client branch in `core/Util.lua`'s fade helpers, `LT:SetTestMode`, `Host.Prepare` or the session window |
| Test mode data | the Retail set (`Name-Realm`) | the Forever set (`First Surname`) |
| Scenarios | bank, warband, guild, onesided | bank, guild, onesided (`warband` hidden by its client gate) |
| Sample "you" | `Sampleself-Samplerealm` | `Sampleself Mockmirror` |
| Grip lock | one path | one path (STATE-13/14, DEGRADED-18 say *Retail and WoW Forever*) |
| Suites | every suite runs under both kit profiles | same |

Currency: the release names no new game content. The item pools (`modules/SampleItems.lua`) were
checked per client by the 2026-12-09 bundle and have not changed since (`git log 2.0.0-release..HEAD
-- modules/SampleItems.lua` is empty).

## 1.5 Secret values and combat

| Surface | In combat | Secret values | Coverage |
|---|---|---|---|
| Window fade | the three windows are not secure, so they fade both ways in combat; a combat start finishes every fade-out under way (library) | none: the fade reads its own alpha and the profile's durations | K: `tests/test_fade.lua` (plain values; no secret reaches the path) |
| Test mode and a simulation | combat ends test mode and stops a simulation; neither can start in combat | none new | K: `tests/test_browser.lua:884`, `tests/test_minimize.lua` (folded combat case), `tests/test_sim_*`; M: COMBAT-4 |
| Grip lock | the grip is not secure; the lock applies in and out of combat | none | K: `tests/test_grip_lock.lua` |
| The fold's geometry guard | unchanged since 2026-12-14 TS-7 | `IsSecret` guard | K under kit secrets |

No combat-only state is newly drawn by the release, so no new secret path.

## 1.7 Baseline

Run once before any change, output in the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 141 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 1972 passed, 0 failed, 4 skipped, 1976 total |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1950 passed, 0 failed, 26 skipped, 1976 total |

Green on both clients. The README badge (1972/1972) and `docs/test-cases.md` agree.
