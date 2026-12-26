# Test and sim mode re-look 2026-12-26: fix list

Phase 2a (propose). Nothing here has been executed; Phase 2b waits for the owner's approval.

## Coverage now

The sample ledger and the four scenarios need no regeneration: the span changed no data set, step or
driver, the sample's item ids are each client's own, and the new view caches re-read on every test
or sim swap. The gate is green (Retail 2020, Forever 1998 passed, luacheck 0/0). The release's move
of Export onto the library's `ExportWindow` puts one gap in view. In test mode the dialog and its copy
window draw the sample ledger, and during a simulation they draw the sim log, but neither window
carries a mode marker. The gap is older than this release; the three earlier bundles never listed the
export windows as surfaces. Two lesser items: one smoke row's text, and three big-ledger states that
neither mode reaches. Span rows: 10 (3 drawn and correct, 3 drawn but unmarked, 3 `K`+`M` only, 1
`n/a`), the same on both clients.

## The fix list

| ID | Priority | Gap | Cells | Fix kind | Files | Characterization test (red without the fix) | Smoke row owed | Clients | Effort |
|---|---|---|---|---|---|---|---|---|---|
| TS-1 | **P1, marker** | The Export dialog and the copy window draw the active dataset (`modules/Export.lua` `allRows` → `Database:Query` → `ActiveLedger`, `core/Database.lua:512-515`, `:738-740`), so they show the sample ledger in test mode and the sim log in a simulation, and they have no strip or word (preview-mode, *A test mode MUST say so on the display* and *Where the strip sits*; the simulator's strip bullet; anti-pattern #97). **Recommended shape:** dock the library's `TestStrip` (`kind = "test"` or `"sim"`, the same text as the ledger window's, `modules/Browser.lua:767`, `:815`) under the dialog's title bar through the public `win:GetFrame()` (`libs/LibKa0s/ExportWindow.lua:950`), shown while `Database:DatasetKind()` answers `test` or `sim`, refreshed in `onShow` and on the mode's switch. On the copy window, until U-1 lands, put the mode word in the title (`copyTitle`, e.g. *Export (TEST) — Ctrl+C, then Esc*), because the copy frame is the library's. The other way out is to refuse Export in either mode with one line, which takes away a path the 2026-12-09 TS-1 relies on (the export naming the sample's real ids, `tests/test_testmode_client.lua`). | X1, X2, X3 | **standard** (marker) | `modules/Export.lua` (`E:Open` / `onShow`: strip on `GetFrame()`, mode-tagged copy title); `modules/Browser.lua` (`B:UpdateTestStrip` also refreshes the export strip on a mode switch); `locales/enUS.lua` if a new tag string | `tests/test_export.lua`: *Export in test mode marks the dialog and the copy window, and live Export marks neither*: `LT:SetTestMode(true)`, `E:Open({ tab = "History" })` → a shown `TestStrip` (kind `test`) on `E:GetWindow()`; export → the copy window's title carries the test word; `LT:SetTestMode(false)` with the dialog open → strip hidden; the same under a `bank` session for kind `sim`. `-- red under: Export opened under a mode with no strip on its frame` | **LEDG-91**: `/bl test`, open History → Export: the amber TEST strip sits under the dialog's title bar; *Export to CSV* → the copy window's title says TEST. Turn test mode off → the strip goes. `/bl sim start bank`, open Export → the cyan SIM strip; stop → gone. With no mode, neither shows. Both clients | both | M |
| TS-2 | P3, fidelity (smoke text) | LEDG-85 asks for "a ledger of several thousand rows (a long-played account, or `/bl test` for the sample)" (`docs/smoke-tests.md:1040-1041`); the sample is about 60 rows, so `/bl test` cannot run the row. INS-21 already says `/bl test` is smaller. | X6 | **smoke** (doc) | `docs/smoke-tests.md` (LEDG-85) | none (doc only); `tests/test_docs.lua` stays green | LEDG-85's steps change, so its Result is cleared and it owes a new sign-off (playbook step 5) | both | S |
| TS-3 | P3, depth (recommend: record the *why not* and defer) | Three big-ledger states are reachable only with a real ledger past the thresholds: Export's *Preparing... N%* (past 1,000 rows), Insights' loading state (past 3,000, `modules/Insights.lua:203`) and History's kept views at scale. A player with a young ledger, or a new WoW Forever character, cannot see them before meeting them. A held state word `/bl test large` (a seeded sample of about 3,500 rows from the same builder, session-only) would show all three. | X4, X5, X6 | **state** word | `modules/LedgerTable_TestMode.lua` (a `large` flavor of `BuildTestData`), `settings/Slash.lua` or the test verb's row, `locales/enUS.lua`, `docs/slash-dispatch.md` | `tests/test_ledgertable.lua`: *test large: a seeded sample past Insights' STEP_ROWS, the same on every build, never saved*. `-- red under: BuildTestData ignoring the large flavor` | LEDG-92 (blank Results) if taken | both | M |

## Claude's calls

- **TS-1 shape: a strip on the dialog plus a word on the copy window, not a refusal.** Export in test
  mode is how a player sees what the CSV will look like, and the 2026-12-09 TS-1 case relies on it. The dialog's frame
  is public through `GetFrame`, so the strip can be the host's. The copy window is built inside the
  library, so a word in its title is the interim marker. U-1 asks for both strips upstream.
- **TS-1 is P1 although it predates the release.** A missing marker is a MUST on the
  preview surfaces (the playbook's P1). The owner may instead rule that the export windows are not
  displays: text the player asked for, opened by a button on a window that already carries the strip.
  If so, record it under `## Documented deviations` rather than leave it unrecorded.
- **TS-3: recommend deferring, with the reason recorded.** These states last a moment, the cases pin
  them headless (`K`) and the smoke rows ran them on a real ledger. A 3,500-row sample adds load to a
  test-mode start that `tests/perf_budgets.lua` holds to 16 ms. If taken, the sample is a held state
  word (the playbook's preference), never the default.
- **No new scenario.** A store move that writes thousands of rows is not a story a player watches.

## Trade-offs

- **One data set against many states:** TS-3 would be a state word, not a bigger default sample.
- **Overflow without noise:** the default sample stays about 60 rows, tuned to the default window size.
- **Determinism:** TS-3's sample would be seeded like the default one.
- **A scenario against a suite case:** TS-1 gets a case and a smoke row; no scenario.
- **Per-client:** TS-1 and TS-2 are the same on both; TS-3's sample would use each client's own ids.
- **Test churn:** TS-1 adds a case to `tests/test_export.lua` (55 cases); the README badge and
  `docs/test-cases.md` move with it.

## Side findings (reported, left alone)

- None new.

## Upstream items (LibKa0s)

- **U-1. `ExportWindow` has no mode marker.** A host that opens it in test mode or a simulation cannot
  put the library's `TestStrip` on the **copy window**, and on the dialog only by reaching its frame.
  Ask for a descriptor `marker = { mode = function() return "test" | "sim" | nil end, text = … }` that
  docks the strip under both windows' title bars and refreshes on `Open` and on a host call, the way
  `W.Fold`'s `spec.marker` does for folded windows. File on LibKa0s; BankLedger's TS-1 is the
  interim.

## Deferred carry-overs (for the owner)

| Row | From | Reason |
|---|---|---|
| TS-8 | 2026-12-09 | No step for a WoW Forever keyring deposit: needs a world container, drivers and a Forever-only step; FOREVER-6 checks it in game |
| TS-9 | 2026-12-09 | Steps for a store-to-store move and a second character on Forever: world and driver changes for paths a case or smoke row already reaches |
| TS-12 | 2026-12-09 | A row with no cached name (`Item <id>`) only a case reaches: a sample row drawing `Item 12345` reads as a broken addon |

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): TS-1 Deferred to LibKa0s#171 (ExportWindow marker); TS-2 not taken (wording only, would clear an owner pass); TS-3 deferred (held large sample).
