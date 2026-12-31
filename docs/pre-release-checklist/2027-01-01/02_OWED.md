# BankLedger: owed before the release, 2027-01-01

## The owner, in game

- **REL-LOAD-1** (docs/smoke-tests.md:2791), Retail and WoW Forever: log in and `/reload` with Lua errors on. Both results are dated 2026-12-25, before the 2026-12-26 tag, so B7 needs a new dated result from each client.

15 checks new or rewritten since the tag have a blank Result (B8):

- **PANEL-7** (docs/smoke-tests.md:202): Interface tab. Blank, id line changed since tag.
- **PANEL-40** (docs/smoke-tests.md:389): Tool window scale names this addon's windows (R2-BL, LibKa0s#179). Blank, new since tag.
- **PANEL-41** (docs/smoke-tests.md:394): Row height reaches both tables at once. Blank, new since tag.
- **PANEL-42** (docs/smoke-tests.md:402): Date and time format. Blank, new since tag.
- **PANEL-43** (docs/smoke-tests.md:411): Capture's hover texts and the grayed quality row. Blank, new since tag.
- **PANEL-44** (docs/smoke-tests.md:417): Interface's hover texts and the percent read-outs. Blank, new since tag.
- **PANEL-45** (docs/smoke-tests.md:423): History's hover text. Blank, new since tag.
- **LEDG-83** (docs/smoke-tests.md:1078): The title bars read the bare name (WT-BL, BL-63). Blank, id line changed since tag.
- **INS-23** (docs/smoke-tests.md:1239): The cards wear the figure-box look. Blank, new since tag.
- **INS-25** (docs/smoke-tests.md:1253): The sample's busy hours do not move with the clock (TS-1 of `docs/test-sim/2026-12-30/`). Blank, new since tag.
- **INS-26** (docs/smoke-tests.md:1260): The per-day strip keeps today after the clocks go back (TS-2 of `docs/test-sim/2026-12-30/`). Blank, new since tag.
- **INS-27** (docs/smoke-tests.md:1265): The charts follow Date format and Time format (SC-1 of `docs/settings/2026-12-31/`). Blank, new since tag.
- **DIAG-37** (docs/smoke-tests.md:1603): A held change is named, and a guild close is one line (DC-2, DC-3). Blank, new since tag.
- **DIAG-38** (docs/smoke-tests.md:1610): Settings, lists and the view are named (DC-4, DC-5, DC-6). Blank, new since tag.
- **DIAG-39** (docs/smoke-tests.md:1617): The skin picker is in the log (DC-7). Blank, new since tag.

## The owner, a decision

- The version: 2.3.0 (minor) and its release notes, in 03_VERSION.md.
- Warnings to read: W1 (20 older smoke checks), W2 (enhancement #1), W3 (screenshots older than the look), W7 (two debug rows, both already ruled on).

No question is open in the attempt file.

## A command

`/dev-copilot:sync-docs`, committed, for B13:

- docs/smoke-tests.md:64, INSTALL-5: says the minimap menu has four checkboxes. It has five; *Sim mode* sits between *Test mode* and *Show window* (tests/test_launcher.lua:365).
- docs/smoke-tests.md:1330, SESS-1: calls the session window *Ka0s Bank Ledger - Current Banking Session*. Its title is *Bank Ledger · Current Banking Session* (modules/SessionWindow.lua:32).
- docs/smoke-tests.md:1632, SIM-1: calls the step panel *Ka0s Bank Ledger - SIM*. Its title is *Bank Ledger - SIM* (modules/Sim.lua:387).

Run it by hand: the last docs sync still counts as current, so `/dev-copilot:wow-pre-release` would skip that step. Correcting INSTALL-5 and SESS-1 changes the line that opens each check, so both then count as new since the tag and need a fresh result in game. Do it before the smoke run. SIM-1's wrong words are not on its opening line.

`/dev-copilot:wow-screenshot-showcase` refreshes the screenshots (W3), if wanted.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this record is ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
