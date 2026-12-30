# 01 · Current state: Ka0s Bank Ledger, 2026-12-30

## Run facts

| | |
|---|---|
| Standard | **Ka0s WoW Addon Standard v2.153.1 (2026-12-30)**. Source: **sibling checkout** `../WowAddonStandards` at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`. `git status --porcelain` printed nothing and `rev-parse HEAD` equals `git ls-remote origin refs/heads/master`. No network copy exists for this run (the `curl` loop failed in the shell), so the third check, a diff against a fetched copy, did not apply. |
| How the rules were read | `AUDIT.md` in full. The section files as the diff from v2.127.0 (`969d90b`), the version the previous audit used, to v2.153.1, plus the sections a check needed. The rules that did not change since v2.127.0 were read by the previous audit and re-measured here by command, not re-read word for word. |
| Repo kind | **Addon** (`dev-copilot-profile`: `profile=wow kind=addon`). Roster row `standards/ADDONS.md:21`: Clients `Retail · Forever`; launcher entries Enabled · Locked · Test mode · Sim mode · Show window. |
| Checkout | Branch `feat/2026-12-30-pre-release`, HEAD `28e83dd0a476c2815abeb9920354bcbcbc45717e`, clean at the start. 1148 tracked files. |
| Tags | Newest `2.2.0-release` (`9adbcff`, on origin). 30 commits since. TOC `## Version: 2.2.0`. |
| Prior bundle | `docs/audits/2026-12-08/`, against v2.127.0. |
| Prefix | `BL-`, highest used `BL-61`. This run reuses `BL-24`, `BL-45`, `BL-51`, `BL-58` and adds `BL-62`. Release and issue commits also use ids such as `BL-169`; those are not deviations. |

## Layout, TOC, clients (`layout`, `toc-file`, `clients`)

- 50 authored `.lua` files in the TOC load list, under `core/ defaults/ locales/ modules/ settings/`.
- Census: 144 authored Lua files, 57,191 lines, **0** over the 1500 cap, **10** in the 1000-1500 band.
- `## Interface: 120107, 16001`, one TOC, `EllesmereUI` in `## OptionalDeps`, `libs\LibKa0s\LibKa0s.xml` listed once.
- The `WOW_PROJECT_*` reads outside the library are `core/CompatClient.lua:43` and `:47`, the library-absent stub that `clients-§3` now excepts.
- `Bindings.xml` holds one `CLICK` binding, outside the TOC.

## Library wiring (`library-stack`, `testing-§1`)

- `CLAUDE.md` names LibKa0s **v1.150.0** with 21 icons and `LibKa0s forever: no.`.
- Against the tag: `testkit` is identical to `tests/_kit` (kit revision 84). `libs/LibKa0s` differs only by files the declarations leave out (undeclared icons, the callout sounds, the Forever data files). Nothing differs, and nothing is addon-only.
- Every shared module is wired by a setup file with a library-absent branch. The addon carries no console, dispatcher, widget maker or test framework of its own.
- The simulator, exporter, fader and stepper are the library's. No re-vendor tag is unrecorded.

## Runtime rules (`architecture`, `events-frames-taint`, `savedvariables`, `performance`)

- Bus literals at call sites: none. Every event registration goes through `NS.RegisterEventSafely`, the row menu included (`modules/LedgerTable.lua:1142`).
- Retention defaults to 90 days, and migration `[9]` moves a stored 30 only (`core/Database.lua:286-291`), as `savedvariables-§6` asks.
- `NS.StandDown` (`core/BankLedger.lua:275-293`) stops the simulator, cancels timers, drops events, disarms the probe, drops the capture context and the four bus targets, and hides the windows.
- No `OnUpdate` and no repeating ticker in addon code. The `performance-§12` exemption trigger has not fired.

## The disabled state (`slash-commands-§7`)

- This is a total stand-down, not a draw gate. What survives is setup: AceDB profile callbacks, the panel's refresh subscriptions, and the two `GuildBankFrame` `HookScript` bodies that check the latch first (`modules/Ledger.lua:922-929`).
- `tests/test_disabled.lua` has 21 cases and covers all ten steps (E-05). Step 6 now counts and asserts reach per event.
- Every reserved verb, `config`, the bare `/bl` and the schema CLI answer while disabled. `profile` and `probe` are added to that set (`settings/Slash.lua:265`). Feature verbs print one refusal line.

## Settings, windows, skin (`options-ui`, `standalone-windows`, `skinning`)

- 32 schema rows, 24 verbs. General strip: Master controls, Capture, Filters, Interface, History, Window, Skin, Keybindings.
- Window tab: four composed rows (`O.FadeRows` with `toolScale`, `settings/Schema.lua:589`).
- Titles use `BRAND_SHORT`. Both windows fold, clamp and set toplevel; the row menu clamps (`modules/LedgerTable.lua:1021`).
- There is no line under the title band or the tab strip: `dividerBar` is a frame with nothing drawn on it (`modules/Browser.lua:1088`).
- Destructive acts opened from the settings page refuse in combat on the press and on the accept (`settings/Panel.lua:285`, `settings/Slash.lua:23-26`).
- No private copy of catalog art. No control draws a word or an atlas where the catalog has a mark. The Direction column's ▲ and ▼ are data, pinned to the mono face.

## Gates

| Check | Result |
|---|---|
| `lua tests/run.lua` | 2047 passed, 0 failed, 4 skipped, 2051 total |
| same, `KA0S_KIT_CLIENT=forever` | 2025 passed, 0 failed, 26 skipped, 2051 total |
| `luacheck .` | 0 warnings, 0 errors, 144 files |
| Complexity suite | 0 warnings, max CCN 15, avg 2.1, 39,270 NLOC, 6,263 functions |
| `lua tests/perf.lua`, both clients | 38 checks, 0 over |
| Line endings against the pin | 0 files disagree |

The newest automated-test bundle is `20261226-134106` (release 2.2.0). Drift since: NLOC 38,815 to 39,270; functions 6,194 to 6,263; max CCN 15 to 15; the same 10 files in the band.

## Documents (`documentation`)

- README: H1 `# Bank Ledger (Retail and Forever)`, linked License, Standard and Tests badges, 2047/2047 matching `docs/test-cases.md`. Supported-clients sentence closes the description.
- `docs/`: all six Tier 1 files, both quirks files with their blocks stamped v2.153.1 and identical to the section files. The Documentation map has one row for every live page.
- The hub is **746** lines, and `## Settings Schema` is **64** (`BL-58`).
- No `path:line` citation of the addon's own code in live docs. No dangling relative link.

## Register and issues

| Rule | Decided | Evidence | Trigger |
|---|---|---|---|
| `performance-§12` | 2026-08-05 | issue #9 | Not fired |
| `localization-§1` | 2026-07-31 | issue #3, BL-04 | Not fired: only `enUS` ships |
| `standalone-windows` (close control) | 2026-08-06 | issue #5, BL-28 | Not fired: one factory, `modules/Browser_Chrome.lua:53`, and its two calls |

24 issues, all labeled, one open (#1). Every `state:will-not-do` issue has a row in the register or in `docs/declines.md`.
