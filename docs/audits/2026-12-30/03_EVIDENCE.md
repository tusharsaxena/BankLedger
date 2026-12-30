# 03 · Evidence: Ka0s Bank Ledger, 2026-12-30

Commands ran from the repo root at `28e83dd`, tree clean. Every count states its scope.

## E-01 · Standard and scope

```
$ git -C ../WowAddonStandards status --porcelain          # (no output)
$ git -C ../WowAddonStandards rev-parse HEAD
2a41941c8c3a2b9353ee26bb52b428234448a5c8                  # equals ls-remote origin refs/heads/master
$ git ls-files | wc -l
1148
```

## E-02 · Size census (tracked authored Lua; `libs/` and `tests/_kit/` out, `tests/` in)

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -11
   1010 tests/test_disabled.lua
   1030 tests/test_panel_filters.lua
   1045 tests/test_ledger.lua
   1091 tests/test_schema.lua
   1156 tests/test_profiles.lua
   1159 settings/Schema.lua
   1162 modules/LedgerTable.lua
   1187 modules/Ledger.lua
   1211 tests/test_browser.lua
   1333 modules/Browser.lua
  57191 total
```

## E-03 · Gates (all through `ka0s-bounded`; none exited 124 or 137)

```
lua tests/run.lua                              2047 passed, 0 failed, 4 skipped, 2051 total   exit 0
KA0S_KIT_CLIENT=forever lua tests/run.lua      2025 passed, 0 failed, 26 skipped, 2051 total  exit 0
luacheck .                                     0 warnings / 0 errors in 144 files             exit 0
run-automated-tests.sh --suite complexity --no-bundle
  pass, 0 warnings, 39270 NLOC / 6263 funcs, avg CCN 2.1 (max 15)                             exit 0
lua tests/perf.lua                             38 checks, 0 over (factor 2)                   exit 0
KA0S_KIT_CLIENT=forever lua tests/perf.lua     38 checks, 0 over (factor 2)                   exit 0
```

## E-04 · Vendored payloads, against `../LibKa0s` at tag `v1.150.0` (`git archive`)

`diff -r <tag>/testkit tests/_kit`: exit 0, no output. `diff -r <tag>/LibKa0s libs/LibKa0s`: only
`Only in <tag>` lines, for 206 undeclared icons, the callout sounds and the 10 Forever data files. No
`differ` line and no addon-only file. The working-tree check over all tracked files printed 0.

## E-05 · The conformance suite, step by step

| Step | Line in `tests/test_disabled.lua` |
|---|---|
| 1, 2, 3 | `:160`, baseline non-empty and the set emptied through the write seam; `red under` at `:163` |
| 4 | `:210` timers and `OnUpdate`; `:236` the prune; `:261` the skin notice |
| 5 | `:373` every shown frame hidden, the show ladder shut |
| 6 | `:399`, reach summed at `:450` and asserted at `:454`; `red under` at `:410` and `:446`; control case `:468` |
| 7 | `:531` live verbs, `:612` diagnostics, `:642` profile, `:672` feature verbs refuse once |
| 8 | `:744` launcher clicks and menu, `:807` the key binding, `:845` the tooltip |
| 9 | `:903` re-enable rebuilds from the settings as they are now |
| 10 | `:935` both hold orders; `red under` at `:942` |

## E-06 · BL-45, the lines as they read

```
docs/ARCHITECTURE.md:93  **Thirty-one** schema rows in `settings/Schema.lua` (nineteen without the library, whose Master-controls
docs/ARCHITECTURE.md:103  **Interface** · **History** · **Window** (the fade's three composed rows, `S:ComposeWindow`) · **Skin**,
docs/ARCHITECTURE.md:352  page read one table. Twenty-four verbs; `settings/Slash.lua` is the LibKa0s-Slash-1.0
docs/settings-panel.md:123  LibKa0s#98 and #167, FF-2). Its four rows are composed, never hand-written: `S:ComposeWindow`
docs/settings-panel.md:259  emits the canonical set from one declaration, so nine addons cannot drift into nine orders.
docs/settings-panel.md:550  The thirty-one schema rows all live on the **General** page, which is **tabbed** (`options-ui-§13`): `group` names a tab,
docs/settings-panel.md:552  **Capture** (4) · **Filters** · **Interface** (6) · **History** (1) · **Window** (3, composed by `S:ComposeWindow`) · **Skin** (8, the Appearance
docs/testing.md:60  files linted at the time (61 once `M4c-06` itself added `tests/test_lintconfig.lua`; 143 today). Eighteen
.luacheckrc:15  -- the spelling: a top-level ignore reaches every linted file (60 at the time; 61 today), so it
.luacheckrc:24  -- each naming one file and the one variable that earns it: 12 then, 14 today, as later files of the
tests/test_schema.lua:371  assertEqual(live.schema, 32, "live #S.Schema")
tests/test_slash.lua:314  assertEqual(#NS.Schema.Schema, 32, "the schema still carries thirty-two rows")
settings/Schema.lua:589  local rows = O.FadeRows({ base = "settings", owner = addonName, toolScale = TOOL_SCALE })
docs/ARCHITECTURE.md:671  (one long row) "... the thirty-one rows, the single `Schema:Set` write seam ..."
$ grep -cE '^files\["(core|modules|settings)/' .luacheckrc      # one of these, CompatClient, has no 212/self
17
```

## E-07 · BL-58, section sizes of `docs/ARCHITECTURE.md` (lines, start, heading)

```
$ awk '/^## /{if(n)print NR-s, s, n; n=$0; s=NR} END{print NR-s+1, s, n}' docs/ARCHITECTURE.md
12 8 ## At a glance
15 20 ## Overview
56 35 ## Module Map
64 91 ## Settings Schema
23 155 ## Profiles
51 178 ## Simulator
85 229 ## Launcher
35 314 ## Message bus
14 349 ## Slash Commands
75 363 ## The stand-down — what *disabled* means
11 438 ## Event Subscriptions
27 449 ## Taint notes
60 476 ## Tooltip placement
28 536 ## Frame layering
6 564 ## Skins
38 570 ## Stepped and kept work (performance-§13)
41 608 ## Known Limitations
64 649 ## Documentation map
34 713 ## Documented deviations
$ grep -nE "db.global.(probe|bankShape|skinNotice)` is" docs/schema.md
444:state). `db.global.probe` is `{ active, client, build, startedAt, stoppedAt, dropped, entries }`, the
452:non-setting state). `db.global.bankShape` is `{ [<record key>] = { [bagID] = slots } }`, the slot
460:non-setting state). `db.global.skinNotice` is a number, account-wide: the `SKIN_NOTICE_VERSION` this
$ grep -cE "global\.(probe|bankShape|skinNotice)" (hub lines 91-154)
0
```

## E-08 · BL-62, the watch list

Release runs, from `grep '"release"' docs/automated-tests/*/manifest.json`: 1.1.0, 1.2.0, 1.3.0, 2.0.0
(`20261210-233338`), 2.1.0 (`20261217-223434`), 2.1.1 (`20261226-115422`), 2.2.0 (`20261226-134106`).

```
$ sed -n 165,174p docs/automated-tests/RESULTS.md       # first 4 cells, then the start of the disposition
| 1000–1500 (on notice) | `modules/Browser.lua` | 1345 | **Accepted — already tracked as `BL-24`** (`docs/audits/2026-08-04/02_DEVIATIONS.md`). In the band at every release run (1.1.0 12
| 1000–1500 (on notice) | `modules/Ledger.lua` | 1187 | **Accepted**, second consecutive release run in the band (867 at 1.3.0, 1187 at 2.0.0, 1187 at 2.1.0, unchanged): one capture engine
| 1000–1500 (on notice) | `modules/LedgerTable.lua` | 1162 | **Accepted**, second consecutive release run in the band (back in at 2.0.0 at 1067, 1067 at 2.1.0, unchanged): one pooled-row t
| 1000–1500 (on notice) | `settings/Schema.lua` | 1146 | **Accepted**, second consecutive release run in the band (896 at 1.3.0, 1115 at 2.0.0, 1146 at 2.1.0): declarative row tables, grow
| 1000–1500 (on notice) | `tests/test_browser.lua` | 1211 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Third consecutive release run in the band (1103 at
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | **Newly crossed** (981 at 2.0.0, 1010 at 2.1.0): **Accepted**, first release run in the band. The stand-down conformance suite 
| 1000–1500 (on notice) | `tests/test_ledger.lua` | 1045 | **Accepted**, second consecutive release run in the band (849 at 1.3.0, 1045 at 2.0.0, 1045 at 2.1.0, unchanged): case count over
| 1000–1500 (on notice) | `tests/test_panel_filters.lua` | 1030 | **Accepted**, second consecutive release run in the band (928 at 1.3.0, 1030 at 2.0.0, 1030 at 2.1.0, unchanged): one suit
| 1000–1500 (on notice) | `tests/test_profiles.lua` | 1098 | **Accepted ×3 — owed a fix or a tracked deviation ID (anti-pattern #53).** Third consecutive release run in the band (1010 a
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1089 | **Accepted**, second consecutive release run in the band (840 at 1.3.0, 1082 at 2.0.0, 1089 at 2.1.0): flat schema-row assertions
```

`:173` states its trigger as "1200 LOC, or a new migration step". `core/Database.lua:286` is the new step, `[9]`.

## E-09 · Closure quotes

```
modules/LedgerTable.lua:1021  rowMenu:SetClampedToScreen(true)
modules/LedgerTable.lua:1142  NS.RegisterEventSafely(m, "GLOBAL_MOUSE_DOWN")
settings/Schema.lua:1149  { "probe", NS.L["Record what this client answers: /bl probe start | stop | status | clear"],
modules/Probe.lua:450  D:Report("Probe", "probe status", function(out)
tests/test_disabled.lua:450  reached[event] = (reached[event] or 0) + mocks.__fireUnconditional(target, event)
tests/test_disabled.lua:454  assertTrue(messages[event] or (reached[event] or 0) >= 1,
core/Database.lua:286  [9] = function(g)
core/Database.lua:288  if type(s) ~= "table" or rawget(s, "retentionDays") ~= 30 then return 0 end
core/BankLedger.lua:275  function NS.StandDown()
settings/Slash.lua:265  local HOST_LIVE_VERBS = { "profile", "probe" }
settings/Slash.lua:322  function Sl:CliVersion() print("v" .. tostring(Sl:Version())) end
settings/Slash.lua:417  print("unknown command", "'" .. verb .. "'")
modules/Ledger.lua:922  frame:HookScript("OnShow", function()
modules/Ledger.lua:923  if NS.IsStoodDown and NS.IsStoodDown() then return end
settings/Panel.lua:285  if O.RefuseInCombat("clear", listKey) then return end
settings/Slash.lua:23  if data ~= Sl.FROM_PANEL then return false end
modules/Browser.lua:1088  local divider = CreateFrame("Frame", nil, frame)
modules/Browser_Chrome.lua:53  function B:MakeCloseButton(parent, onClick)
core/CompatClient.lua:43  return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
docs/automated-tests/RESULTS.md:170  | 1000–1500 (on notice) | `tests/test_disabled.lua` | 1010 | **Newly crossed** (981 at 2.0.0, 1010 at 2.1.0): **Accepted**, first release run in the
```
