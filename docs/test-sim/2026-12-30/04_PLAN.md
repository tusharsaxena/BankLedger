# Test and sim mode re-look 2026-12-30: plan and ledger

`release` is the approval (the owner's ruling of 2026-12-28), so nothing was asked before the fix.

## Claude's calls

- **TS-1 changes times only.** The random draws keep their order, so every row keeps its item, character,
  store, amount and zone. Both clients' pinned data sets move once.
- **The pin is taken at a fixed clock in UTC**, so it holds in every time zone.
- **A time still to come today moves to the day before**, so no sample row is in the future and the evening
  shape holds in the morning.
- **A sample row across a daylight-saving switch may sit an hour off.** Only its look is affected.
- **LEDG-22 keeps its pass:** its steps and what it expects ("an evening-leaning hour curve") are unchanged.
  INS-25 is new and blank.
- **TS-4 and TS-5 are not taken**, because the owner approved deferring them and nothing about them changed.

## Gate after the fix

| Check | Retail | WoW Forever |
|---|---|---|
| `lua tests/run.lua`, serial and `--jobs auto` | 2048 passed, 0 failed, 4 skipped | 2026 passed, 0 failed, 26 skipped |
| `luacheck .` | 0 warnings, 0 errors in 144 files | (one run) |
| `lua tests/perf.lua` | 38 budget checks, 0 over | (not run) |

The new case failed on the old builder before the fix (row 1's time of day). It also passes under
`TZ=Asia/Tokyo` and `TZ=America/Los_Angeles`.

## Ledger

| ID | Priority | What | Status | Commit |
|---|---|---|---|---|
| TS-1 | P2 | The sample's times of day count from local midnight | Done | the commit that adds this bundle |
| TS-2 | P2 | The day strip after the clocks go back | Left, asked | |
| TS-3 | P3 | A held large sample | Left, asked | |
| TS-4 | P2 | Keyring and socketed-bag steps on WoW Forever | Left, asked | |
| TS-5 | P3 | Store-to-store and second-character steps | Left, asked | |

Smoke owed: INS-25, both clients.
