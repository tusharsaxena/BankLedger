# Test and sim mode re-look 2026-12-31: fix list

There is no P1 and no P2.

## Taken

| ID | Priority | Gap | Evidence | Fix | Test | Smoke | Clients |
|---|---|---|---|---|---|---|---|
| TS-1 | P3, suite and smoke | The simulator plays the log lines DC-2 and DC-3 rewrote, but its suite read only their first words, so a held change without its names, or a guild close logged twice, would have passed there. SIM-5 told the tester to look for a line *ending* `held change dropped`, and the line now goes on to name what was dropped. | `tests/test_sim_e2e.lua:272` and `docs/smoke-tests.md:1650` at `029ccd7` | The `onesided` case reads the names on the hold, the timeout and the close; the `guild` case counts one `[Store]` line and one `[Session]` line for its close; SIM-5 quotes the line as it is written | The two cases above. `-- red under:` a line that says only that something was held; an end or a disarm that writes its own line on a close | none new | both |

## Left for later

Nothing new. These keep the owner's `leave` of 2026-12-31 and are not asked again.

| Question id | Priority | Gap |
|---|---|---|
| `SIM:2026-12-26:TS-3` | P3 | A held large sample for the big-ledger states |
| `SIM:2026-12-09:TS-8` | P2 | Keyring and socketed-bag steps on WoW Forever |
| `SIM:2026-12-09:TS-9` | P3 | Store-to-store and second-character steps |

## Closed since the last bundle

- `SIM:2026-12-30:TS-2`, the day strip after the clocks go back: fixed by `9f47a0e`. INS-26 is still to be run.

## Side findings

None.

## Upstream items

None.
