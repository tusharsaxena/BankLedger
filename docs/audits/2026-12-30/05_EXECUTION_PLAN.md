# 05 · Execution plan: Ka0s Bank Ledger, 2026-12-30

**3 roots** (0 High, 0 Medium, 3 Low), 0 dependents, 3 MUST failures. None blocks a release under
`releasing-§2.B17`; all three count for the W6 warning. Green gate after each step: both suites with 0
failed, and `luacheck .` at 0/0.

## 1 · Documents

- [ ] **BL-45**: correct or date the nine figures listed in `02_DEVIATIONS.md`, and date the verb count at `docs/ARCHITECTURE.md:352`.
- [ ] **BL-58**: cut *Settings Schema* to a summary and one link, after moving what `docs/schema.md` lacks. Move *Launcher* and *The stand-down* to their own pages, add map rows, fix anchors.
- [ ] Green gate.

## 2 · Size watch list

- [ ] **BL-62**: peel the mode strips out of `modules/Browser.lua`. New TOC line, `module-map.md` row, `.luacheckrc` stanza.
- [ ] **BL-62**: peel the migration cases out of `tests/test_profiles.lua`. Declare the new suite in `tests/run.lua` and regenerate `docs/test-cases.md`.
- [ ] **BL-62**: point the other eight dispositions at this id, each with an owner and a trigger.
- [ ] Green gate, then the complexity suite: 0 warnings, max CCN at or under 15.

Do BL-45 before BL-58, since both edit *Settings Schema*. BL-62 is independent of both.

## Not in this plan

- `BL-51` (two concatenated printer calls): advisory, on the next touch of `settings/Slash.lua`.
- The History sort's cost on very large ledgers: watch it, no action now.
- The three ratified register rows: no trigger fired.
