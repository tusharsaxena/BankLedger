# 05 · Execution plan — Ka0s Bank Ledger — 2026-12-08

Hand-off to the remediation engagement. **9 roots** (2 Medium, 7 Low) and 0 dependents. The figures
match `02_DEVIATIONS.md`. Each step names its deviation ID. Run the green gate after every sprint:
`ka0s-bounded lua tests/run.lua`, then `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (both
0 failed), then `ka0s-bounded luacheck .` (0/0).

## Sprint 1 — runtime (the two Medium findings, and the next-release blocker)

- [ ] **BL-55**: add `rowMenu:SetClampedToScreen(true)` in `EnsureRowMenu` (`modules/LedgerTable.lua`). Add a case, and a smoke line in `docs/smoke-tests.md` (a ledger window at the screen's bottom edge, right-click its last row, every entry visible).
- [ ] **BL-54**: re-arm the skin-notice retry as an AceTimer handle on `NS.addon` (`core/SkinSetup.lua`). Clear its handle and `noticeWaiting` from the stand-down (through `NS.HideSkinPicker` or a new `NS.CancelSkinNotice`). Add a `tests/test_disabled.lua` step-4 case with a `-- red under:` comment.
- [ ] **BL-60**: route `GLOBAL_MOUSE_DOWN` in `LT:ShowRowMenu` through the isolating helper, deciding whether it is recorded in `NS.EventRecord`.
- [ ] Green gate.

## Sprint 2 — the probe verb

- [ ] **BL-56**: add the top-level `probe` row to `NS.COMMANDS` (`settings/Schema.lua`), keeping `debug probe` as an alias. Add a `report` word writing the record through `NS.DebugLog:Report`. Decide whether `probe` goes in `liveVerbs` and pin the choice in `tests/test_disabled.lua` step 7.
- [ ] **BL-56**: update `docs/forever-probes.md` (verbs read `/bl probe …`) and `docs/slash-dispatch.md`. Ask the owner to add the client build to P3's `Result:`. An agent does not edit a result.
- [ ] Regenerate `docs/test-cases.md` (`lua tests/run.lua --list > docs/test-cases.md`) and update the README `[tests]` badge in the same change.
- [ ] Green gate.

## Sprint 3 — tests

- [ ] **BL-61**: sum `__fireUnconditional`'s count per event in step 6 (`tests/test_disabled.lua:396-398`) and assert at least 1 per event, with a `-- red under:` comment. Confirm `PLAYER_LOGOUT` reaches a handler, or drop it from the set.
- [ ] Regenerate `docs/test-cases.md` and the badge if the case count moved. Green gate.

## Sprint 4 — documentation (one sync change)

- [ ] **BL-58**: spill `## Event Subscriptions` into `docs/data-flow.md` (summary plus one link left in the hub). Move `## Skins` into a new Tier 3 doc. Re-run the section-size `awk` and confirm every mandated section is under ~60 lines and the hub is materially smaller.
- [ ] **BL-57**: in `## Documentation map`, move `forever-probes.md` to `### Conditional` with its trigger. Add *Not applicable* rows for `known-limitations.md` and `taint.md` with dated section sizes. Register the new Tier 3 doc from BL-58.
- [ ] **BL-59**: name `db.global.skinNotice` in `docs/schema.md` (owner `core/SkinSetup.lua`, writer `noticeStore.set` via `O.SkinNotice`) and add it to the `global` scope row.
- [ ] **BL-45**: reword or drop the `.pkgmeta` `.superpowers` comment. Restate the shim counts (`docs/compat-layer.md:6`, `docs/ARCHITECTURE.md:846`) and "Fourteen registrations" (`docs/ARCHITECTURE.md:425`) as rules or as dated figures with their command.
- [ ] Grep for anchors into moved sections (`grep -rn 'ARCHITECTURE.md#\|ARCHITECTURE ▸' --include='*.lua' --include='*.md' .`, `libs/` and frozen stores excluded) and fix any that dangle.
- [ ] Green gate (`test_docs` and the kit's prose suite read these files).

## Before the next release

- [ ] Record a release run (`/dev-copilot:wow-automated-tests`). It owes dispositions for the two new band rows (`modules/Ledger.lua`, `tests/test_schema.lua`, Info row) and, as the first release after v2.87.0, a `## Preview and simulation data` section in its `ANALYSIS.md` (`preview-mode`, *Kept current at every release*).
- [ ] Confirm `BL-55` is merged. `frame-layering-§7` makes it binding at that tag.

## Not in this plan

- The `clients-§3` / anti-pattern #117 / `options-ui-§1` inconsistency (Info) goes to the next standards harvest, not to this repo.
- `BL-24` (Browser at 1240 lines) and `BL-51` (two pre-formatted printer calls) are advisory, for the next touch of each file.
