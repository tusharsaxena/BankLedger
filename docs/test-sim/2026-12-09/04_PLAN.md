# Test and sim mode re-look, 2026-12-09: 04 Plan

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run on `feat/2026-12-09-addon-polish` (the
addon-polish run's branch, which takes precedence over a `feat/<date>-test-sim` branch). Files 01 to
03 are frozen from approval on ([APPROVAL.md](APPROVAL.md)); only the ledger below moves.

## Approved fix rows

TS-1, TS-2 (as a deviation row), TS-3, TS-4, TS-5, TS-6, TS-7 and TS-10, as written in
[03_FIX_LIST.md](03_FIX_LIST.md).

## The owner's answers

Recorded in [APPROVAL.md](APPROVAL.md): TS-2 is a deviation row; the P2 and P3 rows taken are TS-5,
TS-6, TS-7 and TS-10; TS-1's Retail table leads with Midnight items.

## Claude's calls

- **Order.** The prose fixes (TS-4) and the two presentation fixes (TS-3, TS-2) land first, because
  they move no pinned dataset. TS-1, TS-6 and TS-10 then land in one commit, so the byte-identical
  pins in `tests/test_testmode_client.lua` move once. TS-5 and TS-7 follow on the session window.
- **Id verification.** Item ids are checked against `ItemSparse` from wago.tools at Retail build
  `12.1.5.70961` (the TOC names 120105) and WoW Forever build `1.60.1.71309` (product `wowf`, the
  newest 1.60.1). An id that is absent from either build's table never lands on that client.

- **TS-1's shape.** The three readers share one new file, `modules/SampleItems.lua`, read at call
  time, so it adds no load-order dependency. A sample row's item is picked from the pool of its
  drawn quality, so every item carries its real quality, and its type and subtype are the client's
  own ItemClass and ItemSubClass names (`Tradeskill` on Retail, `Trade Goods` on WoW Forever) where the
  old sample used an invented `Tradegoods`. The test-mode draw lost its type draw, so the stream
  changed once, with the pins.
- **Row 13 (the item tooltip on a sample row) stays a T gap.** Sample rows still carry no item link:
  a hand-built link must match the client's localized name and the item's quality or the chat server
  refuses it, and the hover reads only a link. LEDG-23 therefore keeps Link to chat grayed on a
  sample row. Showing a tooltip from the id alone is a render change, outside this command.
- **The WoW Forever dataset is pinned too**, beside Retail's, now that both are real data.
- **LEDG-75 covers both clients** rather than a new FOREVER row: `tests/test_docs.lua` holds the
  FOREVER checks to a gapless 1..N, and the next free number after the retired FOREVER-20 to 23 would
  break that.

## Rows left for later

| Row | Why |
|---|---|
| TS-8 | Deferred, for the reasons on the row: a Forever keyring step needs a world container, drivers and a Forever-only step for a path FOREVER-6 checks in game, behind the addon's open container probes. |
| TS-9 | Deferred, for the reasons on the row. |
| TS-12 | Left as K-only, for the reasons on the row. |

## Ledger

| Row | Status | Commit |
|---|---|---|
| TS-4 | done | `TS: TS-4: smoke rows and docs read what the code draws` |
| TS-3 | done | `TS: TS-3: the step panel is pinned for the whole session` |
| TS-2 | done | `TS: TS-2: ratify the simulator's instance and group waiver` |
| TS-1 | done | `TS: TS-1, TS-6, TS-10: real per-client items, two gold rows near the cap, every class` |
| TS-6 | done | `TS: TS-1, TS-6, TS-10: real per-client items, two gold rows near the cap, every class` |
| TS-10 | done | `TS: TS-1, TS-6, TS-10: real per-client items, two gold rows near the cap, every class` |
| TS-5 | done | `TS: TS-5: the session preview wears the amber test strip` |
| TS-7 | done | `TS: TS-7: the session preview overflows the default height` |
