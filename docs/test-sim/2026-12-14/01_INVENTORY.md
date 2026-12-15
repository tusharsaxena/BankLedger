# Test and sim mode re-look, 2026-12-14: 01 Inventory

Bank Ledger, branch `feat/2026-12-14-test-sim`, HEAD `83a8737` (the merge of
`feat/2026-12-13-issue-batch`). Run by `/dev-copilot:wow-test-sim-mode-data` (Phase 1 and Phase 2a)
with a **focus area**: the features the 2026-12-13 issue batch added, merged 2026-12-14. For Bank
Ledger that is one feature, **MIN-BL: the ledger and session windows fold to their title bar** (the
stock minimize mark), whose preview-mode duty is that the marker stays on screen in the folded
layout. Frozen from the owner's approval of `03_FIX_LIST.md` on; only a later `04_PLAN.md` ledger
moves.

## Inputs read

| Input | Value |
|---|---|
| Standard | Ka0s WoW Addon Standard **v2.132.0** (2026-12-14). Read from the sibling `../WowAddonStandards` checkout, which was clean with HEAD `8980ee5` equal to `git ls-remote origin master` (the spec's stand-in rule). Sections read through the Sections list: `preview-mode`, `standalone-windows`, `anti-patterns`, `client-quirks`, `testing`, and the rest of the spec's neighbor list as each row needed them |
| Vendored LibKa0s | **v1.133.0** (root `CLAUDE.md` provenance line) |
| Sim API document | `../LibKa0s` at tag `v1.133.0`, `docs/api/Sim/version-9.3.13.7-docs.md`, matching the vendored minors (`Sim.lua` 9, `SimTimeline.lua` 3, `SimPanel.lua` 13, `SimPanelRender.lua` 7). Read for the host contract H1-H10 and *What the library enforces*; nothing in the focus area touches the descriptor |
| Clients | `retail+forever` (`scripts/roster_clients.py BankLedger`) |
| Documented deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`. The fold's two profile keys are recorded as storage carve-outs beside the window geometry (`docs/ARCHITECTURE.md:137-139`); `localization-§1` (English only) still ratifies the English mode words. No row touches the folded marker |
| Last release answer | `docs/automated-tests/20261210-233338/ANALYSIS.md` → `## Preview and simulation data`: **Refreshed** (2.0.0), citing the 2026-12-09 bundle. It predates MIN-BL |
| Last deep re-look | `docs/test-sim/2026-12-09/`: all approved rows done. Carried forward: TS-8 and TS-9 (deferred) and TS-12 (left K-only), with their reasons, in `03_FIX_LIST.md` |
| Batch record | Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md` (rulings D1-D9); commits `79cb235` (characterization), `f728883` (MIN-BL), `64a8561` (BL-M6REV, Insights repaint on expand). The same batch's `be22664` (the sample "you", LibKa0s#138) already landed with its own cases and smoke rows (SESS-21, SIM-19) and is outside this focus |

## 1.1 What the addon draws (focus rows)

The focus narrows the rows to the two folding windows and the marker states the fold touches. No
state category is dropped from the rows kept. The full-addon row list is the 2026-12-09 bundle's
`01_INVENTORY.md`, unchanged by the batch except as below.

### The fold (`modules/Browser_Chrome.lua:230-337`, `modules/Browser.lua:741-756`, `modules/SessionWindow.lua:611-638`)

- **Surfaces.** The ledger window (`lock · minimize · settings · close`) and the Current Banking
  Session window (`minimize · settings · close`), each folding through one `W.Fold`
  (`B:NewFold`, `modules/Browser_Chrome.lua:317`; laid at `modules/Browser.lua:1073` and
  `modules/SessionWindow.lua:703`). The Export modal and the copy window carry no mark (D7). The
  debug console's own mark is the library's (DIAG-34), out of scope here.
- **Folded body.** Ledger: tab strip, filter bar, active pane, footer and grip
  (`modules/Browser.lua:1155-1156`). Session: the rows' pane and grip (`modules/SessionWindow.lua:765-766`).
- **The folded marker.** The mode strips hide with the body; the title bar carries the mode word in
  red (`sem.modeTest`):
  - ledger window `frame.testBadge` (`modules/Browser.lua:1046-1051`), shown by
    `B:UpdateTestStrip` (`modules/Browser.lua:714-733`) when `folded and kind ~= "live"`, reading
    `TEST MODE` (test) or `SIM` (simulation); it is also the degraded test-mode marker with no
    Widgets library (where no fold exists);
  - session window `frame.modeBadge` (`modules/SessionWindow.lua:681-685`), shown by
    `SW:UpdateTestStrip` (`modules/SessionWindow.lua:611-630`) when folded and the simulation or
    the `/bl session` preview is on, reading `SIM` or `SAMPLE`.
- **States kept, per window.**
  - **Mode:** folded × {live, test mode (ledger), `/bl session` preview (session), simulation};
    expanded after a fold in each mode (the strip comes back with its current line, the badge goes).
  - **Transitions while folded:** a mode **entered** while folded (test mode ticked, a simulation
    started, the preview opened, a simulation opening the session window on a folded profile); a
    mode **left** while folded (test mode ended by its switch or by combat start, a simulation
    stopped by `/bl sim stop`, by combat or by a real bank, the preview ended).
  - **Persistence:** folded across hide, bank close, `/reload` and a profile switch (live data;
    `tests/test_minimize.lua`).
  - **Skin:** the badge's red follows every skin (the ledger badge is a skin-facts surface,
    `tests/skin_facts.lua:206`; the session badge is not).
  - **Width:** the badge sits `LEFT` of the title's right edge + 10 px, between the title and the
    marks; at the session window's minimum width (`SW:MinFrameWidth`, `modules/SessionWindow.lua:67`)
    `SAMPLE` must clear the three marks.
  - **Combat:** both windows fold in combat (no secure child). Test mode ends and a simulation stops
    on combat start (`core/BankLedger.lua:329-341`), so no folded *combat* state shows sample data.
  - **Client:** identical on both clients; no per-client branch in the fold or the badge.
- **Event-driven.** None. The fold is a player click on chrome; the only event-driven edges in the
  focus are the existing dataset changes (test mode, sim start and stop, combat), which now also
  repaint the folded badge.

## 1.2 Inventory of test and sim data (focus delta)

Discovery ran both commands of the spec. The batch added **no new data set, state word, scenario,
step, sample person or one-shot preview**: the fold draws no data of its own, it hides the body that
draws the existing data. What changed is where the existing modes' marker goes.

- **A. Test mode.** Handler `LT:SetTestMode` (`modules/LedgerTable_TestMode.lua`), which calls
  `B:OnDatasetChanged` (`:374-375`) and so `B:UpdateTestStrip` (`modules/Browser_Views.lua:297-305`);
  combat start ends it (`core/BankLedger.lua:333-336`). Data set unchanged (`LT:BuildTestData`,
  seeded). State words: none; `/bl test` takes no argument. **A held state word that folds the
  window is ruled out:** the folded state is the profile's (`settings.windowMinimized`,
  `defaults/Profile.lua:54`), so a test verb that folded the window would write SavedVariables from
  test mode (preview-mode, *Preview / test mode*: session-only).
- **B. Unlock preview.** Not applicable (unchanged).
- **C. Simulator.** Scenarios unchanged (`bank`, `warband` Retail only, `guild`, `onesided`). The sim
  reaches the folded marker through `datasetChanged` → `B:OnDatasetChanged` (`modules/Sim.lua:156-159`)
  and `Host.RepaintMarkers` → both windows' `UpdateTestStrip` (`modules/Sim.lua:426-430`). Every
  scenario whose first step is `OpenBank` (`BANKFRAME_OPENED`, `modules/SimDrivers.lua:42, 115`)
  opens the session window through the real session path, so on a folded profile it opens folded.
  **No step can fold a window:** a step fires game events into the capture engine (Sim document, H1
  and the descriptor's `play`/`deliver`); the minimize mark is a chrome click, and a scenario that
  drove it would also write the profile's folded state.
- **D. One-shot previews.** `/bl session` (`SW:TogglePreview`, `modules/SessionWindow.lua:290-310`)
  now shows `SAMPLE` in a folded title bar. The skin picker's preview enters test mode over a hidden
  ledger window, unchanged.
- **E. Sample people.** Unchanged by MIN-BL (the batch's LibKa0s#138 change is pinned by
  `tests/test_sample_characters.lua`, `tests/test_sim_e2e.lua` and smoke SESS-21, SIM-19).
- **F. Suites.** `tests/test_minimize.lua`, 16 cases. Those touching a mode:
  - "minimize (characterization): the session preview's test strip shows under the title bar and
    goes with the preview" and "(characterization): test mode shows the ledger window's amber strip"
    (expanded, before the fold);
  - "minimize: the ledger window's mode strip hides with the body and the title bar says the mode":
    test mode turned on **before** the fold; the "dataset change while folded" step calls
    `B:UpdateTestStrip()` by hand, not through `LT:SetTestMode` or the simulator;
  - "minimize: the session window's preview strip hides with the body and the title bar says SAMPLE":
    preview turned on before the fold.
  - No case folds a window under a **simulation** (either window), enters a mode **while folded**
    through its real handler, or leaves one while folded (test-mode switch, combat, sim stop).
  - `tests/test_browser.lua:1067-1090` pins the expanded ledger window under a simulation (cyan
    strip, no `TEST MODE` badge); `tests/test_browser.lua:884-912` the degraded badge and combat
    ending test mode, expanded.
  - `tests/skin_facts.lua:206` makes the ledger's `testBadge` a skin surface; the session window's
    `modeBadge` is in no surface list.
  - The fold's geometry guard (`coord`, `modules/Browser_Chrome.lua:249-254`) refuses a secret, but
    every case feeds the mock's plain numbers.
- **G. Smoke rows.** `LEDG-77` (`docs/smoke-tests.md:927`): folds the ledger window, ticks Test mode
  while folded (TEST MODE in red), expands; no simulation step. `SESS-22` (`:1141`): folds the
  preview (SAMPLE) and the window during `/bl sim` (SIM). `DIAG-34` (`:1285`): the console's mark.
  All three Results blank (added 2026-12-14, owed).
- **H. Docs.** `docs/windows.md:58-84` (the fold, the mode words per window, `test_minimize`'s
  scope); README Usage `README.md:55-57` ("in test mode or a simulation its title bar says so in
  red": the `/bl session` preview's `SAMPLE` is not named); `locales/enUS.lua:8-18` header lists the
  `NS.L` call sites but not the session window's mode badge (`SIM`, `SAMPLE`); `docs/skins.md:80-83`;
  `docs/schema.md` (the two keys).

## 1.4 The client split

| Source | Retail | WoW Forever |
|---|---|---|
| Fold and badge code | one path | the same path; no `ForClient` or `IsRetail` branch in `Browser_Chrome.lua`'s fold or either `UpdateTestStrip` |
| Test mode under a fold | the Retail data set | the Forever data set (seeded per client); the fold hides both alike |
| Scenarios under a fold | bank, warband, guild, onesided | bank, guild, onesided |
| Suite | `tests/test_minimize.lua` runs under both kit profiles | same |
| Smoke | LEDG-77, SESS-22 say *Client: both* | same |

No game content is named by the focus feature, so the currency check has nothing new to read; the
data sets the fold hides were checked per client by the 2026-12-09 bundle.

## 1.5 Secret values and combat

| Surface | Renders in combat | Secret values | Headless coverage |
|---|---|---|---|
| The fold (both windows) | yes: neither window has a secure child, so a fold or expand runs in combat | no secret reaches these windows (stored rows only); the fold reads its own geometry back (`B.FoldedHeight`, `B.PinTop`) and guards each read with Compat's `IsSecret` (`modules/Browser_Chrome.lua:249-254`), the client-quirks-§2 *secret geometry* entry | "neither window hosts a secure child, so each folds in combat" (plain numbers). No case feeds the guard a secret |
| The folded badge | only outside combat with a mode on: combat ends test mode and stops a simulation; the preview is refused over a real session | none | none for the combat edge while folded |

Combat transitions in focus: combat start on a **folded** ledger window in test mode must leave no
badge (the mode ended) and no strip on expand. Covered expanded only (`tests/test_browser.lua:884`,
COMBAT-4); folded, uncovered.

## 1.7 Baseline

Run once before any change, output in the session scratchpad:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 139 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 1943 passed, 0 failed, 4 skipped, 1947 total |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1921 passed, 0 failed, 26 skipped, 1947 total |

Green on both clients.
