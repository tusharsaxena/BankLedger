# In-client smoke tests: Ka0s Bank Ledger review, 2026-12-08

This checklist is for what only the game client can verify. The headless suites ran in the review's measurement step. After the changes land, re-run them once:

- `lua tests/run.lua`
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`

All three must report 0 failed and 0/0.

## Pre-flight

- **Clients:** Retail at interface 120105 (Midnight 12.1.5), and WoW Forever at interface 16001 for the Forever-applicable checks.
- **Character:** a character with an empty bag slot, at least two different stackable items (for example Linen Cloth and any flask), and some gold. On Retail it needs access to the Warband Bank.
- **Setup:** run `/console scriptErrors 1` and `/reload`, then `/bl debug on` so the trace is available. Open the console with `/bl debug`.
- **Settings:** start each test from Settings → General → Master controls → Visibility = *Always* unless the test says otherwise.

## C-01: Overlapping movements are both recorded (F-001)

- **Setup:** Retail, at a banker, with the Warband Bank tab open. Two different stacks (A and B) are in the bags.
- **Steps:**
  1. Shift-right-click stack A into the Warband Bank, then immediately (within about 1 s) right-click stack B into it.
  2. Repeat three times with different pairs, including one pair moved into the character bank.
  3. Withdraw two different stacks from the Warband Bank in quick succession.
  4. Deposit gold into the Warband Bank, then immediately deposit one item stack.
- **Expected:**
  - The session window and `/bl show` History list **every** movement: two rows per pair, each with the right quantity and direction.
  - The console's `[Diff]` lines show no `one-sided change never settled` for these moves.
- **Pass / Fail:** pass if the row count equals the number of stacks and gold moves made, and no movement is missing.

## C-02 and C-03: The visibility rule honors the pull (F-002, F-003)

- **Setup:** out of combat, with a target dummy nearby. Open the ledger window (`/bl show`) and the session window (`/bl session`).
- **Steps:**
  1. Set Visibility = *Only out of combat*. Both windows stay up.
  2. Attack the dummy.
  3. Leave combat and wait for the drop.
  4. Set Visibility = *Only in combat*. Both windows close.
  5. Attack the dummy.
  6. Leave combat.
- **Expected:**
  - Step 2: both windows **hide at the pull**. The console logs `[Combat] entered: visibility outOfCombat, hid 2, re-showed 0`.
  - Step 3: both come back (`re-showed 2`).
  - Step 5: both windows **appear at the pull** (`re-showed 2`).
  - Step 6: they hide again.
  - No Lua error.
- **Pass / Fail:** pass only if the pull itself (not a later click) hides the windows in step 2 and shows them in step 5.

## C-04: The row menu stays on screen (F-004)

- **Setup:** Retail or Forever. The ledger has at least 15 rows (use `/bl test` if needed).
- **Steps:**
  1. Drag the ledger window so that its bottom edge touches the bottom of the screen.
  2. Right-click the last visible History row.
- **Expected:** the 4-entry menu (Link to chat, Blacklist item, Whitelist item, Delete) is fully on screen, pushed up as needed, and every entry is clickable.
- **Pass / Fail:** pass if *Delete* is visible and clickable.

## C-05: Docs only (F-005)

There is no in-client step. Read `docs/data-flow.md` → *Bonus IDs survive the scan* and confirm that it agrees with `docs/ARCHITECTURE.md` → Known Limitations.

## C-06: Delete repaints once (F-006)

- **Setup:** live data. Test mode and sim are off.
- **Steps:**
  1. Run `/bl debug on`.
  2. Right-click a History row and choose Delete.
- **Expected:** the row disappears at once, the footer count drops by one, and there is no Lua error.
- **Pass / Fail:** pass if the row is gone and the count is right.

## C-07: Re-vendor (F-007)

- **Setup:** BankLedger, Ka0s Loot History and Ka0s TradeCraft are all enabled.
- **Steps:**
  1. Log in and run `/bl diagnostics`.
  2. Read the identity header.
- **Expected:** the header names the same LibKa0s majors and minors as `/lh diagnostics` and `/tc diagnostics`.
- **Cross-addon check:** type each roster addon's root and confirm that it reaches its own addon. Then open Settings → AddOns and confirm each addon appears exactly once, and that each multi-page addon's pages appear once each.
- **Pass / Fail:** pass if the three headers agree and every root reaches its own addon.

## C-08: Decline register (F-008)

There is no in-client step. Confirm that the new page is listed in `docs/ARCHITECTURE.md` → `## Documentation map`, and that `tests/test_docs.lua` is green.

## Regression suite

- `/reload` cleanly with no Lua error popup.
- On a fresh profile (Profiles page → New), defaults populate and the first-run skin picker appears about 2 s after login.
- Open and close the bank, then the guild bank. The session window starts and ends with each, and a deposit at each is recorded once.
- Run `/bl disable`, open the bank and move an item: nothing is recorded and no window shows. Run `/bl enable`: the next move is recorded.
- Enter and leave combat with Visibility = *Always*: nothing changes, and `/bl test` mode ends at the pull with `test mode off — combat started.`
- Switch profile (`/bl profile <name>`): the windows re-apply geometry and nothing errors.
- Open the settings panel and toggle every option on Master controls, Capture, Filters, Interface and History at least once.

## Taint-specific tests

- With Visibility = *Only out of combat*, pull a dummy and click an action-bar slot during the fight. There must be no `Interface action failed because of an AddOn` message.
- Run `/bl config` in combat: it refuses. Run `/bl config` out of combat, and open Esc → Options → AddOns → Ka0s Bank Ledger: both open the panel.

## Performance spot-checks

None. No perf-tagged change was proposed, and the addon holds a ratified `performance-§12` exemption.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| C-07 | | | |
| C-08 | | | |
