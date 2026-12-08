# Test and sim mode re-look, 2026-12-09: 03 Fix list

Ranked P1 first. Each row closes cells of `02_COVERAGE.md` (row numbers there). Nothing here has been
executed: Phase 2b waits for the owner's approval of this list. The baseline is green on both clients
(`01_INVENTORY.md` §1.7), so Phase 2b is not blocked by the gate.

## P1: wrong or unsafe

### TS-1. Per-client, real item data for test mode, the session preview and the sim fallback pool

- **Closes:** rows 30 and 40 (and folds in rows 11, 13 and the Retail currency note on row 32).
- **Evidence:** test mode draws one Retail name list on both clients and stamps synthetic ids
  `190000 + i` (`modules/LedgerTable_TestMode.lua:103-112, 203`), which the export's `wowhead` column
  turns into links to other items or to none (`modules/Export.lua:57`, `core/Util.lua:127-136`); on
  WoW Forever the names (Serevite Ore, Awakened Fire, Weavercloth, Null Stone, …) are content the
  client does not have. The `/bl session` preview (`modules/SessionWindow.lua:209-215`) and the sim's
  fallback pool (`modules/SimWorld.lua:56`) use 194863 and 171276 on both clients, Retail expansion
  items WoW Forever cannot resolve. Retail's names are Dragonflight and The War Within (one invented,
  *Dragon Isles Herb*), none of Midnight's, the patch the TOC names (`## Interface: 120105, 16001`).
- **Fix kind:** data.
- **Fix:** one item table per client, `{ id, name, type, subType }` rows of items that exist on that
  client at its `## Interface:`, picked once at load by `NS.SAMPLE_CLIENT` like `TEST_SEEDS_BY_CLIENT`
  already is: the WoW Forever table from classic content, the Retail table led by current (Midnight)
  trade goods and consumables over a timeless tail, and on Retail one heirloom and one artifact row so
  row 11's non-skin quality path draws. Each row stores its real `itemID`; the dataset keeps its
  drawing order (the RNG contract, `modules/LedgerTable_TestMode.lua:140-143`). The preview's and the
  fallback pool's two Retail-only ids become per-client picks from the same tables. Every id is checked
  against the client's wago.tools DB2 before it lands (clients, the section on validating seed data
  against the client's own DB2).
- **Files:** `modules/LedgerTable_TestMode.lua`, `modules/SessionWindow.lua`, `modules/SimWorld.lua`.
- **Characterization test:** `tests/test_testmode_client.lua` "test mode: every row's item id is its
  client's own, and the export names it". `-- red under:` an id outside the running client's table, a
  `190000 + i` id, or `Util.WowheadURL(row)` naming an id the row does not draw. A twin in
  `tests/test_sessionwindow.lua` and `tests/test_sim_world.lua` asserts the preview's and the fallback
  pool's ids are the running client's (red under 194863 or 171276 on Forever).
- **Test churn:** the pinned byte-identical Retail and Forever datasets in
  `tests/test_testmode_client.lua` move once (row ids, names, types); `LEDG-22`'s shape stays.
- **Smoke owed:** a new row per client, `/bl test` and `/bl session` and, with an empty bag,
  `/bl sim start bank`, reading every item name and hovering a few: no *Retrieving item information*,
  no bare id. Results blank.
- **Clients:** both, with different tables.

### TS-2. The simulator does not refuse in an instance or in a group

- **Closes:** row 53.
- **Evidence:** preview-mode, *The in-game simulator*, "**MUST** refuse to start … in combat, in an
  instance, or in a group"; `modules/Sim.lua:101-103` refuses neither, because nothing the engine
  computes reads them. No row in `## Documented deviations` ratifies it. The Sim document reads these
  as the rules "that apply to the host" (H5, `version-7.3.12.5-docs.md:1047`; the enforcement table's
  last row, `:1021`), so the library and the standard disagree on whether a host may waive them.
- **Fix kind:** standard finding. Two ways out, an owner decision (below): add the two refusals to
  `CHECKS` (each with a localized-through-`L` line and a `[Sim]` guard), or record a deviation row
  against preview-mode until standard v2.129.0 settles the wording (gap row filed).
- **Files:** `modules/Sim.lua`, `tests/test_sim_session.lua` (refusals, order); or
  `docs/ARCHITECTURE.md`.
- **Characterization test (refusal route):** `tests/test_sim_session.lua` "Sim session: an instance
  and a group each refuse with their own line". `-- red under:` `CHECKS` without the two entries.
- **Smoke owed (refusal route):** SIM-2 gains the two states; its Results clear.
- **Clients:** both.

### TS-3. A running session can be left with no marker on screen

- **Closes:** row 51.
- **Evidence:** preview-mode, *The in-game simulator*: the step panel "stays on screen for the whole
  session: a host whose session no window strip marks builds it with no close mark (`close = false`)".
  Bank Ledger's strip rides the ledger window, which the player can close mid-run, and the panel keeps
  its close mark and Escape (`modules/Sim.lua:377-393` sets no `close`; Sim minor 7 passes it through,
  `version-7.3.12.5-docs.md:20-42`). With both closed the session runs unmarked;
  `tests/test_sim_checkbox.lua:136` hides the panel mid-run on purpose (R7-SIM).
- **Fix kind:** standard finding, presentation.
- **Fix:** `close = false` in `Host.PANEL`, the remedy the standard names. Unticking *Sim mode*,
  `/bl sim stop` and the Stop row still hide it; the library's `HidePanel` stays for those routes.
- **Files:** `modules/Sim.lua`; `tests/test_sim_panel.lua`.
- **Characterization test:** `tests/test_sim_panel.lua` "sim panel: the descriptor builds the panel
  with no close mark". `-- red under:` `Host.PANEL.close ~= false`.
- **Test churn:** none expected; `test_sim_checkbox.lua:136` still hides through `HidePanel`.
- **Smoke owed:** a new SIM row: start a scenario, close the ledger window, press Escape → the panel
  stays; untick *Sim mode* → it goes. SIM-16's wording about closing the window by its X is checked
  and its Results cleared if it changes. Results blank.
- **Clients:** both.

### TS-4. Smoke rows and docs that describe what the code no longer draws

- **Closes:** rows 15 and 45 (their `✗` smoke marks).
- **Evidence:** LEDG-58 and SIM-1 expect `Simulation: Personal bank - nothing here is saved.`; the
  line is `SIM: Personal bank. Nothing here is saved. /bl sim stop ends it.` since `a620380`
  (2026-11-07, `modules/Sim.lua:404`). SIM-1 also puts the strip "under the filter bar" (it docks under
  the title bar, `modules/Browser.lua:761-764`) and names the panel *Ka0s Bank Ledger - Simulation*
  (`NS.BRAND_NAME .. " - SIM"`, `modules/Sim.lua:378`). LEDG-23 expects *Link to chat* available on a
  sample row; it is enabled only with an `itemLink` (`modules/LedgerTable.lua:978`). FOREVER-4 expects
  "Bags rows" the data set never had. `docs/windows.md:122` and the comment at
  `modules/Browser.lua:702-705` carry the old line; README *Usage* calls the simulation strip amber (it
  is cyan, `modules/Browser.lua:703-704`).
- **Fix kind:** smoke and doc.
- **Fix:** rewrite the four rows' steps and expectations to the code (LEDG-23 to whatever TS-1 leaves
  the link entry doing), clear the Results of each changed signed row (SIM-1, LEDG-23, FOREVER-4;
  LEDG-58 is already owed) and list them under *Pending sign-off*; correct `docs/windows.md`, the
  comment and the README sentence.
- **Characterization test:** none (prose). `tests/test_docs.lua` runs over the edited docs.
- **Clients:** both (FOREVER-4 is Forever's).

## P2: player-visible gaps

### TS-5. The `/bl session` preview draws placeholder rows with no marker

- **Closes:** row 42.
- **Evidence:** `SW:TogglePreview` (`modules/SessionWindow.lua:258-275`) fills a window with sample
  rows keyed to the real player, and nothing on the window says so; the session window builds only the
  simulation strip (`:496-512`). preview-mode's marker rule binds the explicit test mode, which never
  reaches this window, so the standard is silent on a separate preview toggle in a window (gap row
  filed).
- **Fix kind:** state (marker).
- **Fix:** while `SW.previewSession` is on, the session window shows the amber `TestStrip`
  (`kind = "test"`, docked under its title bar like its sim strip), with a localized line saying the
  rows are a sample; the rows move down by its offset.
- **Files:** `modules/SessionWindow.lua`; `tests/test_sessionwindow.lua`.
- **Characterization test:** `tests/test_sessionwindow.lua` "the preview session carries the amber
  test strip, and turning it off hides it". `-- red under:` no test strip on the session window.
- **Smoke owed:** a new SESS row: `/bl session` → the amber strip under the title bar; again → gone.
- **Clients:** both.

### TS-6. No large gold amount anywhere a player can see it before meeting it

- **Closes:** rows 8 and 34.
- **Evidence:** test-mode gold is `rng(500) * 10000`, at most 500 g
  (`modules/LedgerTable_TestMode.lua:254`); the scenarios move at most 1,000 g
  (`modules/SimScenario.lua:55-56`). The Qty cell is 92 px (`modules/LedgerTable.lua:95`) and
  `LT.AddMoneyTooltip` exists because the amount is "the one thing the Qty cell can truncate"
  (`:620-623`).
- **Fix kind:** data.
- **Fix:** two fixed gold rows appended after `goldMovements`, drawing nothing from the stream (the RNG
  contract): one large guild deposit and one near the client's gold cap (Retail 9,999,999 g; WoW
  Forever the classic cap), tuned to overflow at the default width and font and stay readable in the
  tooltip at the largest.
- **Files:** `modules/LedgerTable_TestMode.lua`; `tests/test_testmode_client.lua`.
- **Characterization test:** "test mode: the sample holds a gold amount wider than the Qty column".
  `-- red under:` every test-mode gold amount under 1,000,000 g.
- **Test churn:** the pinned datasets gain two rows (271 → 273).
- **Smoke owed:** LEDG row: `/bl test`, sort Qty descending → the top gold row truncates in the cell and
  its tooltip shows the whole amount; Insights' gold card reads it. Results blank.
- **Clients:** both.

### TS-8. No step for a WoW Forever keyring deposit (recommended: defer)

- **Closes:** event-driven feature 10 (and 11, the socketed bag).
- **Evidence:** the world builds the backpack, the bank tabs and the guild tabs only
  (`modules/SimWorld.lua`); the keyring is a Forever-only container counted as carried (README FAQ,
  smoke FOREVER-6).
- **Fix kind:** scenario step plus a world container.
- **Recommendation:** defer. It needs the world, the drivers and a Forever-only step, for a path FOREVER-6
  already checks in game, and the probe-gated container facts (`docs/forever-probes.md`) are the
  addon's own open question.

## P3: depth

### TS-7. The session window never shows overflow

- **Closes:** row 38. **Evidence:** the preview has six rows (`modules/SessionWindow.lua:209-240`), the
  scenarios at most four moves. **Fix kind:** data. **Fix:** the preview grows to more rows than the
  window's default height shows (per client, from TS-1's tables). **Test:** "the preview overflows the
  default height". `-- red under:` six rows. **Churn:** `tests/test_sessionwindow.lua:285`.
  **Smoke:** SESS row, the list scrolls. **Clients:** both.

### TS-9. Steps a scenario could add: a store-to-store move, and a second character on WoW Forever (recommended: defer)

- **Closes:** event-driven features 12 and 4 (Forever). **Fix kind:** step. **Recommendation:** defer
  both: the store-to-store move needs a new driver and is out-of-scope behavior that records nothing,
  and the Forever alt path is the warband scenario's `Switch` driver, which already plays headless on
  both clients' engines (`tests/test_sim_e2e.lua`).

### TS-10. Test mode draws 8 of 13 classes on Retail and 8 of 9 on WoW Forever

- **Closes:** row 17. **Evidence:** `TEST_SEEDS_BY_CLIENT` (`modules/LedgerTable_TestMode.lua:30-62`);
  no Hunter on either client, though the Hunter is protagonist 1. **Fix kind:** data. **Fix:** every
  class the client has, the new ones at the long-tail weight and their people from the library's crowd
  (seed 104). **Test:** "test mode: every class the client has appears". `-- red under:` a missing
  class. **Churn:** the pinned datasets (once, with TS-1). **Smoke:** LEDG-70's count changes; its
  Results clear. **Clients:** both.

### TS-12. A row with no cached name (`Item <id>`) only a case reaches (recommended: leave)

- **Closes:** row 12. **Recommendation:** leave it K-only. It is a degraded state the login backfill
  exists to remove; a sample row drawing `Item 12345` reads as a broken addon in the view a player
  uses to judge the window.

## Side findings (reported, left alone)

- The test strip's tooltip says *Ended by: combat, /bl test, the launcher menu*
  (`modules/Browser.lua:734`) and omits the Master-controls box, the strip's own right-click (`onEnd`,
  `:763`) and *Reset all settings*. A render string; `/dev-copilot:review` territory.

## Upstream items

- **LibKa0s, the Sim document:** H7 and the C.11 ruling still say the simulator is slash-only with no
  launcher entry and that the step delay is never a schema row (`version-7.3.12.5-docs.md:1053-1055,
  1073-1075`); standard v2.99.0 added the launcher entry and the Master-controls *Sim mode* box
  (preview-mode; launcher-§2; options-ui-§15), and this addon's step delay is the
  `settings.sim.stepDelay` slider (`settings/Schema.lua:159`) at the owner's 2026-10-23 ask. Filed as a
  library gap row for the v1.130.0 release, not an issue here.

## Gap rows filed

Written to Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/gaps/BankLedger.md`:
the instance and group refusal (standard, TS-2), the close-mark condition for a host whose strip rides
a closable window (standard, TS-3), a preview toggle outside the explicit test mode (standard, TS-5),
and the Sim document's stale H7 and C.11 (library).

## Deferred carry-overs

None: this is the first `docs/test-sim/` bundle, and no release answer has deferred anything.

## Trade-offs

- **One data set against many states.** `/bl test` takes no state word, and none is proposed: every
  gap above fits the one deterministic sample (two appended gold rows, more classes, real items)
  without crowding the default view. A state word would add a verb, a locale string and a smoke row per
  state for less than that buys.
- **Overflow without noise.** TS-6's large amounts are two rows of 273, tuned to the Qty column's
  92 px at the default font; TS-7 overflows the session window at its default height only.
- **Determinism.** Every new row is fixed or drawn at its old stream position; the byte-identical pins
  move once, in the TS-1 commit, and stay pinned.
- **A scenario against a suite case.** No new scenario is proposed now: TS-8 and TS-9 are recommended
  deferrals, because each costs a world or driver change for a path a smoke row or a headless case
  already reaches.
- **Per-client scenarios.** No scenario errors on a client that lacks it: `warband` is absent on WoW
  Forever (`modules/SimScenario.lua:113-119`).
- **Test churn.** TS-1, TS-6 and TS-10 move the pinned datasets in `tests/test_testmode_client.lua`
  and the counts in `tests/test_sample_characters.lua`; TS-7 moves `tests/test_sessionwindow.lua:285`.
  Land TS-1, TS-6 and TS-10 together so the pins move once.

## Open decisions for the owner

1. **TS-2: refuse in an instance and a group, or ratify a deviation?** Recommended: a deviation row in
   `docs/ARCHITECTURE.md` until standard v2.129.0 rules on the gap row. Players bank in groups all the
   time, the engine reads no group or instance state and the addon sends nothing, so the refusal would
   block a harmless feature at exactly the bank a party stands at.
2. **Which P2 and P3 rows to take now?** Recommended: TS-5, TS-6, TS-7 and TS-10 now; TS-8, TS-9 and
   TS-12 deferred or left, for the reasons on each row.
3. **TS-1's Retail table: Midnight items or timeless ones?** Recommended: lead with current Midnight
   trade goods and consumables, ids verified against the 12.1.5 DB2, over a timeless tail, so the
   sample reads as this season and the release re-look has something to refresh.
