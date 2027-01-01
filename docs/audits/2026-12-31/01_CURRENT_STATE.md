# 01 · Current state: Ka0s Bank Ledger, 2026-12-31

## Run facts

| | |
|---|---|
| Standard | **Ka0s WoW Addon Standard v2.154.0 (2026-12-31)**. Source: **network fetch** (`curl`, raw GitHub `master`) of `AUDIT.md`, `STANDARDS.md`, `ADDONS.md` and all 33 section files the index links. The sibling checkout at `e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60` was clean, equal to `origin/master`, and identical to the fetched section files and `AUDIT.md`. |
| How the rules were read | `AUDIT.md` in full. The section files as the diff from v2.153.1, the version the previous audit used, plus the sections a check needed. Rules that did not change were not re-read word for word; the addon was measured against them again by command. |
| Repo kind | **Addon** (`dev-copilot-profile`: `profile=wow kind=addon`). Roster row `standards/ADDONS.md:21`: Clients `Retail · Forever`; launcher entries Enabled · Locked · Test mode · Sim mode · Show window. |
| Checkout | Branch `feat/2026-12-30-pre-release`, HEAD `01f8c50ce77759a5a107cd1a704377054b620fc9`, clean at the start. 1199 tracked files. |
| Tags | Newest `2.2.0-release`. 64 commits since. TOC `## Version: 2.2.0`. |
| Prior bundle | `docs/audits/2026-12-30/`, against v2.153.1. |
| Prefix | `BL-`, highest used `BL-62`. This run reuses `BL-45` and adds `BL-63`. |

What is new in the code since the previous audit: the peels for `BL-62`, three settings (Row height, Date
format, Time format), reworded hover texts, the debug lines of the 2026-12-30 debug review, a fix to the
per-day chart, the sample ledger's clock, and LibKa0s v1.152.0. All of it was read as a diff.

## Layout, TOC, clients (`layout`, `toc-file`, `clients`)

- 51 authored `.lua` files in the TOC load list. The new `modules/Browser_Strips.lua` is listed with a position comment.
- Census: 147 authored Lua files, 58,491 lines, **0** over the 1500 cap, **9** in the 1000-1500 band. The census heading in the hub says nothing is over the cap, which is right.
- `## Interface: 120107, 16001`; `EllesmereUI` in `## OptionalDeps`; `libs\LibKa0s\LibKa0s.xml` listed once.
- `WOW_PROJECT_*` is read only in `core/CompatClient.lua:43` and `:47`, the library-absent stub `clients-§3` excepts.
- The 128 px logo is an uncompressed 32-bit TGA, 128 by 128.

## Library wiring (`library-stack`, `testing-§1`)

- `CLAUDE.md` names LibKa0s **v1.152.0** with 21 icons and `LibKa0s forever: no.`.
- Against that tag, `tests/_kit` is identical to `testkit`, and `libs/LibKa0s` differs only by what the declarations leave out: 206 undeclared icon files, the callout sounds and the ten Forever data files. No file differs and none is addon-only.
- The console, options toolkit, dispatcher and test framework are the library's, each reached through a setup file with a library-absent branch. The combat performance harness is declined by the ratified `performance-§12` row; `tests/perf.lua` carries the frame budgets.
- Every re-vendored tag has a bundle. None is unrecorded.

## Save boxes (`standalone-windows`, `options-ui-§36`; new in v2.154.0)

The addon's own code builds one text box, the ledger's item search (`modules/Browser.lua:215`), a search
box, which the rule exempts. The export and copy windows' boxes are the library's and hold output. The two
`EditBox` schema rows (`settings/Schema.lua:272`, `:277`) are not drawn; the page's lists are the
library's. No settings page builds a save box. **Compliant, nothing to adopt.**

## The disabled state (`slash-commands-§7`), checked twice

- **It is a total stand-down, not a draw gate.** `NS.StandDown` (`core/BankLedger.lua:275`) stops the simulator, cancels every timer, unregisters every event, disarms the probe, drops the capture context and the four bus targets, and hides the windows. It runs through the one `LibKa0s-Lifecycle-1.0` latch.
- **Proved by breaking it.** In a scratch copy, each of three steps was removed in turn and the suites run. `tests/test_disabled.lua` went red each time (E-05), so the clean result does not rest on an earlier bundle.
- What survives is setup: AceDB's profile callbacks, the settings page's refresh subscriptions, and two `HookScript` bodies on Blizzard's guild bank frame that check the latch first (`modules/Ledger.lua:949-954`).
- None of the new code registers an event, arms a timer or writes SavedVariables from an event.
- The reserved verbs, `config`, the bare `/bl` and the schema CLI all answer while disabled; `profile` and `probe` are added to that set (`settings/Slash.lua:265`). Feature verbs print one refusal line.

## Settings (`options-ui`)

- 35 schema rows on the General page: Master controls 9, Capture 4, Interface 9, History 1, Window 4, Skin 8, with Filters and Keybindings drawn by the library. 24 verbs.
- The three new settings are complete under `options-ui-§28`: default equal to the old literal, path in the defaults and on the row, range and unit, `docs/schema.md` line, tests (`tests/test_table_settings.lua`), smoke rows PANEL-41 and PANEL-42 with blank results, and live apply. All three are resolved once into file locals (`core/Util.lua:375`) and refreshed by their rows and by every profile event, as `options-ui-§29` asks.
- `## Fixed by design` ends `docs/settings-panel.md` with 14 rows, every *Why* and *Re-open when* filled. Its `file:line` pointers were read one by one and all resolve.

## Windows, art, skin

- Both windows fold, clamp and set toplevel; the row menu clamps. No literal strata or level.
- Titles use `BRAND_SHORT`; three of them are not in a form the rule allows (`BL-63`).
- No private copy of library art: `media/` holds the logo and the showcase captures. No control draws an atlas or a glyph where the catalog has a mark. The filter bar's Save, Reset, Clear and Export are labeled text buttons; the Direction column's ▲ and ▼ are data in the mono face.

## Gates

| Check | Result |
|---|---|
| `lua tests/run.lua --jobs 4` | 2081 passed, 0 failed, 4 skipped, 2085 total |
| same, `KA0S_KIT_CLIENT=forever` | 2059 passed, 0 failed, 26 skipped, 2085 total |
| `luacheck .` | 0 warnings, 0 errors, 147 files |
| Complexity suite | 0 warnings, max CCN 15, avg 2.1, 40,245 NLOC, 6,428 functions |
| `lua tests/perf.lua`, both clients | 38 checks, 0 over |
| Line endings against the pin | 0 files disagree |

The newest automated-test bundle is `20261226-134106` (release 2.2.0), 66 commits behind. Drift since:
NLOC 38,815 to 40,245; functions 6,194 to 6,428; max CCN 15 to 15; band files 10 to 9
(`tests/test_profiles.lua` left).

## Documents (`documentation`)

- README: H1 `# Bank Ledger (Retail and Forever)`, linked badges, Tests badge 2081/2081, Usage about 1,200 words in seven sections, none over 300.
- `docs/`: all six Tier 1 files. Both quirks blocks are stamped v2.154.0 and identical to the section files. The Documentation map has its four tables and a row for every live page.
- The hub fell from 746 to **557** lines. No mandated section is over 60 lines except the two registers, which never spill.

## Register and issues

| Rule | Decided | Evidence | Trigger |
|---|---|---|---|
| `performance-§12` | 2026-08-05 | issue #9 | Not fired: no `OnUpdate`, no repeating ticker |
| `localization-§1` | 2026-07-31 | issue #3, BL-04 | Not fired: only `enUS` ships. Its count of 88 keys is right |
| `standalone-windows` (close control) | 2026-08-06 | issue #5, BL-28 | Not fired: one factory, `modules/Browser_Chrome.lua:53`, and its two calls |

24 issues, all labeled, one open (#1). Every `state:will-not-do` issue has a row in the register or in
`docs/declines.md`.
