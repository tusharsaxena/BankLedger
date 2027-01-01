# 02 · Deviations: Ka0s Bank Ledger, 2026-12-30

Measured against v2.153.1. `BL-45` and `BL-58` recur at new sites. `BL-62` is new.

## Tally

| Grade | Roots | Total with dependents |
|---|---|---|
| High | 0 | 0 |
| Medium | 0 | 0 |
| Low | 3 | 3 |
| **All** | **3** | **3** |

**Headline (roots only): 3. Total including `derived from` dependents: 3**, since none was filed.
**MUST failures: 3 of 3**, on the same basis. All are Low because no player can reach a document or a
watch list; the rules are still MUSTs. Info rows are outside both numbers.

## Open

| ID | Section | Strength | Grade | Summary | Fix direction |
|---|---|---|---|---|---|
| **BL-62** | `performance-§10`, `automated-tests-§4`, `anti-patterns` #53 | MUST | Low | Nine files have been *Accepted* on the size watch list for three or more release runs in a row, with no fix and no tracked id. `modules/Browser.lua`, tracked as BL-24, is past its own 1300-line trigger. | Peel the two files whose own triggers fired. Track the other eight under this id, with an owner and a line trigger each. |
| **BL-58** | `documentation-§3` (spill rule) | MUST (spill), SHOULD (~400 lines) | Low | `## Settings Schema` in the hub is 64 lines and has not spilled to `schema.md`. It also names only part of the state `schema.md` names. The hub is 746 lines. | Leave a summary and one link; `schema.md` already holds the names. Move *Launcher* and *The stand-down* to their own pages. |
| **BL-45** | `documentation-§5`, `documentation-§6` | MUST / SHOULD | Low | Live docs give wrong counts: 31 schema rows where the suite pins 32, three Window rows where there are four, and stale figures in `.luacheckrc` and `docs/testing.md`. | Correct them, and write each as a rule or a dated figure. |

### BL-62 · Nine watch-list entries have outlived "accepted"

**Rule.** An entry carried as accepted across three consecutive release runs MUST be fixed or converted
into a tracked deviation with an ID and a named owner.

**State.** Release runs 2.0.0, 2.1.0, 2.1.1 and 2.2.0 are recorded. `modules/Ledger.lua`,
`modules/LedgerTable.lua`, `settings/Schema.lua`, `tests/test_browser.lua`, `tests/test_ledger.lua`,
`tests/test_panel_filters.lua`, `tests/test_profiles.lua` and `tests/test_schema.lua` were in the band at all
four. `tests/test_disabled.lua` was in it at the last three. Eight of the nine rows already say the
peel or the id is owed (`docs/automated-tests/RESULTS.md:166-169`, `:171-174`); the ninth (`:170`) says
"second release run" and then "unchanged" at 2.2.0, which makes three.

Two triggers have fired. `modules/Browser.lua` is 1333 lines against 1300. `tests/test_profiles.lua`'s
trigger includes "a new migration step", and schema v9 added one (it is now 1156 lines).

**Impact.** None for a player. No file is over the 1500 cap, and no function is above CCN 15.

### BL-58 · Settings Schema has not spilled

**Rule.** A mandated section over roughly 60 lines MUST spill into its canonical doc, leaving a summary
and one link. The names it owes have one home and are never split.

**State.** `docs/ARCHITECTURE.md:91-154` is 64 lines, measured the way the previous audit measured 72 for
*Event Subscriptions*, which has since spilled. It is close to the line, and the clearer fault is the
split: the hub calls the list "six storage carve-outs", while `docs/schema.md` also names
`db.global.probe`, `db.global.bankShape` and `db.global.skinNotice`, which the hub omits.
The hub fell from 903 to 746 lines, still well over ~400. Its two longest sections are *Launcher* (85)
and *The stand-down* (75), neither with a mandated spill target.

### BL-45 · Wrong and undated counts

| Site | Says | Measured |
|---|---|---|
| `docs/ARCHITECTURE.md:93` | "**Thirty-one** schema rows" | 32 (`tests/test_schema.lua:371`) |
| `docs/ARCHITECTURE.md:671` | "the thirty-one rows" | 32 |
| `docs/settings-panel.md:550` | "The thirty-one schema rows" | 32 |
| `docs/ARCHITECTURE.md:103` | "the fade's three composed rows" | 4, with Tool window scale |
| `docs/settings-panel.md:552` | "**Window** (3, composed by …" | 4; the same page says four at `:123` |
| `docs/settings-panel.md:259` | "nine addons cannot drift" | an undated count of the collection |
| `docs/testing.md:60` | "143 today" | 144 linted files |
| `.luacheckrc:15` | "61 today" | 144 linted files |
| `.luacheckrc:24` | "14 today" | 16 `212/self` stanzas |

`docs/ARCHITECTURE.md:352` ("Twenty-four verbs") is right but undated.

## Info (outside both tallies)

| ID | Section | Basis |
|---|---|---|
| BL-24 | `layout-§1` | `modules/Browser.lua` is 1333 lines, under the cap. Its overdue peel is handled in BL-62. |
| BL-51 | `events-frames-taint-§8` | `settings/Slash.lua:322` and `:417` still concatenate addon-owned or typed text into the printer. Outside the MUST's trigger set. |
| none | `performance-§13` | `docs/performance.md` records that a History sort at 5,000 rows measures 18 ms offline against 16 ms, and will exceed the budget at 20,000. The checks pass at the kit's machine factor. The 90-day default lets ledgers grow larger, so this is the first surface to watch. |
| none | `performance-§13` (techniques) | The diagnostics report is up to 138 lines on the test fixture and is written in one frame, inside budget. `stepReports` is an option, not owed. |
| BL-04, BL-11 to BL-17, BL-28 | register | Accepted. Three ratified rows, no trigger fired. |

## Closed since 2026-12-08, each read at HEAD

| ID | Evidence |
|---|---|
| BL-54 | The skin notice retry is an AceTimer handle (`core/SkinSetup.lua`, `scheduleRetry` and `cancelRetry`), and `tests/test_disabled.lua:261` pins the cancel. |
| BL-55 | `modules/LedgerTable.lua:1021`: `rowMenu:SetClampedToScreen(true)` |
| BL-56 | `settings/Schema.lua:1149` registers `probe`; its status goes through `D:Report` (`modules/Probe.lua:450`). |
| BL-57 | The Conditional table holds `forever-probes.md`, `known-limitations.md` and `taint.md`. |
| BL-59 | `docs/schema.md:15` and `:460` name `skinNotice`, its owner and its writer. |
| BL-60 | `modules/LedgerTable.lua:1142`: `NS.RegisterEventSafely(m, "GLOBAL_MOUSE_DOWN")` |
| BL-61 | `tests/test_disabled.lua:450` sums the count and `:454` asserts it. |
| BL-45, BL-58 (old sites) | `.pkgmeta` comment, shim counts and registration count corrected; *Event Subscriptions* is 11 lines. |
