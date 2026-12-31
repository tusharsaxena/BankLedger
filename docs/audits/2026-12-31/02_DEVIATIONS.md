# 02 · Deviations: Ka0s Bank Ledger, 2026-12-31

Measured against v2.154.0. `BL-45` recurs at new sites. `BL-63` is new.

## Tally

| Grade | Roots | Total with dependents |
|---|---|---|
| High | 0 | 0 |
| Medium | 0 | 0 |
| Low | 2 | 2 |
| **All** | **2** | **2** |

**Headline (roots only): 2. Total including `derived from` dependents: 2**, since none was filed.
**MUST failures: 2 of 2**, on the same basis. Both are Low because nothing a player does goes wrong; the
rules are still MUSTs. Info rows are outside both numbers.

## Open

| ID | Section | Strength | Grade | Summary | Fix direction |
|---|---|---|---|---|---|
| **BL-63** | `standalone-windows` (*Title text*) | MUST | Low | Three window titles are in neither form the rule allows. The session window joins its name and view with a hyphen, and the export dialog and its copy window leave out the addon's name. | Write each as `Bank Ledger · <View>`, or record a register row. |
| **BL-45** | `documentation-§5`, `documentation-§6` | MUST / SHOULD | Low | `docs/testing.md` says the launcher menu has four entries, where the suite it describes pins five. The hub's map row counts "thirty-five rows" with no date. | Drop both counts. |

### BL-63 · Three window titles outside the title rule

**Rule.** Every window title bar, the export dialog's and the copy window's included, reads the addon's
bare name. It MAY be followed by a view: `<Name> · <View>`, with a middle dot. A sim word such as
"Bank Ledger - SIM" stays as it is.

| Window | Reads today | Set at |
|---|---|---|
| Session window | Bank Ledger - Current Banking Session | `modules/SessionWindow.lua:32` |
| Export dialog | Export History, Export Insights | `modules/Browser.lua:907`, defaults at `modules/Export.lua:297` and `:307` |
| Export copy window | Export — Ctrl+C, then Esc | `modules/Export.lua:420` |

**Not #136.** None carries the `Ka0s` brand word, so the anti-pattern itself is not met. The title run of
2026-12-18 fixed the brand and pinned the hyphen in a test (`tests/test_sessionwindow.lua:689`), and the owner passed
smoke row LEDG-83, which quotes it. Earlier audits checked only for the brand. Neither is a register row,
so the deviation is not ratified.

**Impact.** Cosmetic. The export dialog's title does not say which addon it belongs to.

### BL-45 · Two counts in live documents

| Site | Says | Measured |
|---|---|---|
| `docs/testing.md:418` | the options menu's "four entries" | five: `tests/test_launcher.lua:365` asserts Enabled, Locked, Test mode, Sim mode, Show window |
| `docs/ARCHITECTURE.md:480` | "the thirty-five rows", undated | 35, right today; it was 32 on 2026-12-30 |

The sites the previous audit listed are all fixed.

## Info (outside both tallies)

| ID | Section | Basis |
|---|---|---|
| BL-62 | `performance-§10`, `automated-tests-§4` | **Closed as a deviation, now tracked.** Both peels landed and the other eight files name this id, an owner and a line trigger. No trigger has fired: the nearest is `modules/Ledger.lua`, 1217 lines against 1300. |
| BL-58 | `documentation-§3` | **Closed.** *Settings Schema* is 14 lines, *Launcher* 9 and *The stand-down* 8. The hub is 557 lines against a SHOULD of roughly 400. Every mandated section that owed a spill has made it, so the playbook files nothing. *Tooltip placement* (60) and *Simulator* (51) are the next to move if it grows. |
| BL-51 | `events-frames-taint-§8` | `settings/Slash.lua:322` and `:417` still concatenate addon-owned or typed text into the printer. Outside the MUST's trigger set. |
| none | `options-ui-§29` | The row tint reads the profile for every row painted (`core/Util.lua:325`, reading at `:309`). The rule binds settings added after v2.138.0 (2026-12-24); these date from 2026-11-20. The new `Util.ResolveTableSettings` is the natural home if the file is touched. |
| none | `performance-§13` | A History sort at 5,000 rows is still over 16 ms offline, inside the kit's machine factor, as `docs/performance.md` records. |
| none | upstream, LibKa0s | `docs/automated-tests/RESULTS.md:90` links a `perf.json` the bundle does not hold. The kit's runner writes that link whether or not the file exists (`tests/_kit/run-automated-tests.sh:1151`). Not this addon's to fix. |
| BL-04, BL-11 to BL-17, BL-28 | register | Accepted. Three ratified rows, no trigger fired. |
