# 05 · Execution plan: Ka0s Bank Ledger, 2026-12-31

**2 roots** (0 High, 0 Medium, 2 Low), 0 dependents, 2 MUST failures. Neither blocks a release under
`releasing-§2.B17`; both count for the W6 warning. Green gate after each step: both suites with 0 failed,
and `luacheck .` at 0/0.

## 1 · Documents

- [ ] **BL-45**: drop the count at `docs/testing.md:418` and at `docs/ARCHITECTURE.md:480`.

## 2 · Window titles

- [ ] **BL-63**: the session window's title, then the export dialog's and the copy window's, all from `NS.BRAND_SHORT`.
- [ ] **BL-63**: the three title cases, `docs/windows.md`, the smoke rows, and a regenerated `docs/test-cases.md`.
- [ ] Green gate.

The two are independent.

## Not in this plan

- `BL-51`: advisory, on the next touch of `settings/Slash.lua`.
- The row tint's profile read and the hub's length: Info, no action now.
- The `perf.json` link in `RESULTS.md`: LibKa0s's to fix.
- Open questions of the settings and debug reviews: they belong to those steps.
