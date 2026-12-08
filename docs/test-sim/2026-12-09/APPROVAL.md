# Test and sim mode re-look 2026-12-09: lead approval

**Decision: approve.** Phase 2b may run on [03_FIX_LIST.md](03_FIX_LIST.md), with the
recommendations under its *Open decisions for the owner* taken as the answers.

Approved by the run lead on the owner's behalf, under the owner's ruling in the 2026-12-09
addon-polish plan (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`): this run
executes the audit's fix list. Checked against the Ka0s WoW Addon Standard v2.128.0 (preview-mode)
and LibKa0s v1.129.0 (the Sim document, `docs/api/Sim/version-7.3.12.5-docs.md`).

## Answers to the open decisions

| # | Answer | Note |
|---|---|---|
| 1 | **TS-2: a deviation row**, not the two refusals | The engine reads no group or instance state and the addon sends nothing, so refusing would block a harmless preview at the bank a party stands at. The row's re-check trigger is standard v2.129.0's ruling on the gap row already filed. |
| 2 | **Take TS-1, TS-3, TS-4, TS-5, TS-6, TS-7 and TS-10 now.** Defer TS-8 and TS-9; leave TS-12 | The reasons are on each row of `03_FIX_LIST.md`. |
| 3 | **TS-1's Retail table leads with Midnight items** over a timeless tail | Every id is checked against the Retail 12.1.5 DB2 (`ItemSparse`) and the WoW Forever 1.60.1 DB2 before it lands. |

## Conditions on Phase 2b

- Each fix lands behind its characterization case with a `-- red under:` line, seen failing first
  where the fix is additive.
- TS-1, TS-6 and TS-10 move the pinned datasets together, once.
- Every new or changed smoke row carries a blank Result, and a changed signed row loses its sign-off.
- Files 01 to 03 stay frozen; `04_PLAN.md` carries the ledger.
