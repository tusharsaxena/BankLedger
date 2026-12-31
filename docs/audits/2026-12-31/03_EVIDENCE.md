# 03 · Evidence: Ka0s Bank Ledger, 2026-12-31

Commands ran from the repo root at `01f8c50`, tree clean. Every count states its scope.

## E-01 · Standard and scope

```
$ git -C ../WowAddonStandards rev-parse HEAD
e0d5927ba4b214e60a2c6542a2f2ed0e1246ba60                  # equals ls-remote origin refs/heads/master; tree clean
$ diff -rq <fetched sections> ../WowAddonStandards/standards/standards      # no output
$ git ls-files | wc -l
1199
```

## E-02 · Size census (tracked authored Lua; `libs/` and `tests/_kit/` out, `tests/` in)

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -10
   1010 tests/test_disabled.lua
   1045 tests/test_ledger.lua
   1062 tests/test_panel_filters.lua
   1116 tests/test_schema.lua
   1168 modules/LedgerTable.lua
   1209 settings/Schema.lua
   1211 modules/Browser.lua
   1211 tests/test_browser.lua
   1217 modules/Ledger.lua
  58491 total                                            # 147 files
```

## E-03 · Gates (all through `ka0s-bounded`; none exited 124 or 137)

```
lua tests/run.lua --jobs 4                            2081 passed, 0 failed, 4 skipped, 2085 total   exit 0
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs 4    2059 passed, 0 failed, 26 skipped, 2085 total  exit 0
luacheck .                                            0 warnings / 0 errors in 147 files             exit 0
run-automated-tests.sh --suite complexity --no-bundle
  pass, 0 warnings, 40245 NLOC / 6428 funcs, avg CCN 2.1 (max 15)                                    exit 0
lua tests/perf.lua                                    38 checks, 0 over (factor 2)                   exit 0
KA0S_KIT_CLIENT=forever lua tests/perf.lua            38 checks, 0 over (factor 2)                   exit 0
```

Line endings, over every tracked file with `line-endings-§7`'s byte count: `0`.

## E-04 · Vendored payloads, against `../LibKa0s` at tag `v1.152.0` (`git archive`)

`diff -r <tag>/testkit tests/_kit`: no output. `diff -r <tag>/LibKa0s libs/LibKa0s`: only `Only in <tag>`
lines, 206 of them under `media/icons`, one for `media/sounds/callout`, ten for the Forever data files. No
`differ` line and no addon-only file.

## E-05 · The stand-down, broken on purpose

In a scratch copy of HEAD, one call was removed from `NS.StandDown` (`core/BankLedger.lua:275`) at a time
and the whole suite run on the Retail profile. The scratch edit also trips the line-ending case, which is
left out of this table.

| Call removed | `test_disabled` cases that failed |
|---|---|
| `dropEvents(ad)` | the registration set, the timers, the postponed prune, the skin notice, the unconditional fires, the two holds, the hold at load |
| `cancelTimers(ad)` | the timers, the postponed prune, the skin notice, the disarm at the bank |
| `hideWindows()` | the hidden frames and the show ladder |

The ten steps of `slash-commands-§7` in `tests/test_disabled.lua`: 1 to 3 `:160`; 4 `:210`; 5 `:373`;
6 `:399`, reach asserted at `:454`; 7 `:531`, `:612`, `:642`, `:672`; 8 `:744`, `:807`, `:845`; 9 `:903`;
10 `:935`. Steps 3, 6 and 10 carry `red under` comments at `:163`, `:446` and `:942`.

Registration sites were listed over the TOC load list with
`grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback'`, and each undone at:

```
core/BankLedger.lua:208  if ad and ad.UnregisterAllEvents then ad:UnregisterAllEvents() end
core/BankLedger.lua:188  if ad and ad.CancelAllTimers then ad:CancelAllTimers() end
modules/Probe.lua:361  if target and target.UnregisterAllEvents then target:UnregisterAllEvents() end
core/SkinSetup.lua:542  if pickerTarget then pickerTarget:UnregisterAllEvents(); pickerTarget = nil end
settings/Slash.lua:265  local HOST_LIVE_VERBS = { "profile", "probe" }
```

## E-06 · BL-63

```
modules/SessionWindow.lua:32  local TITLE = NS.BRAND_SHORT .. " - Current Banking Session"
modules/Browser.lua:907  tab = lastTab, title = "Export " .. tostring(lastTab),
modules/Export.lua:297  title = cfg.title or "Export Insights",
modules/Export.lua:307  title = cfg.title or "Export History",
modules/Export.lua:420  copyTitle  = "Export \226\128\148 Ctrl+C, then Esc",
tests/test_sessionwindow.lua:689  assertEqual(text, "Bank Ledger - Current Banking Session")
docs/smoke-tests.md:1080  reads **Bank Ledger - Current Banking Session**.
```

The rule, `standalone-windows` *Title text*: the title handed to "the copy and export windows
(`LibKa0s-Widgets-1.0`'s `CopyWindow` and the addon's export modal) [...] is the bare name too", and a
window "**MAY** read `<Name> · <View>`, with a middle dot and a space either side".
No `## Documented deviations` row names a title.

## E-07 · BL-45

```
docs/testing.md:418  menu's four entries and the verb each runs (through
tests/test_launcher.lua:365  assertEqual(table.concat(menu:Texts(), " / "), "Enabled / Locked / Test mode / Sim mode / Show window")
docs/ARCHITECTURE.md:480  the thirty-five rows, the single `Schema:Set` write seam
tests/test_schema.lua:375  assertEqual(live.schema, 35, "live #S.Schema")
```

Counts were swept over the live pages named in the hub's map plus `DEPENDENCIES.md`, bundles left out.

## E-08 · Save boxes

```
$ (TOC load list) | xargs grep -nE 'EditBox|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox|SearchBox'
modules/Browser.lua:215  return W.SearchBox(parent, nil, o)
settings/Schema.lua:272  widget = "EditBox", skipRender = true,
settings/Schema.lua:277  widget = "EditBox", skipRender = true,
```

Comments and the skin seam's list of member names are left out. No `SaveBox`, `OnEditFocusLost` or
`OnEnterPressed` hit.

## E-09 · Closures and Info rows

Section sizes of `docs/ARCHITECTURE.md`, from `awk '/^## /{if(n)print NR-s, s, n; n=$0; s=NR}'`:
Settings Schema 14, Launcher 9, The stand-down 8, Module Map 56, Tooltip placement 60, Simulator 51,
Documentation map 68; the file is 557 lines.

```
docs/automated-tests/RESULTS.md:166  modules/Ledger.lua ... **Tracked as `BL-62`** ... owner Tushar Saxena
docs/automated-tests/RESULTS.md:90  [`20261226-134106/perf.json`](20261226-134106/perf.json).
tests/_kit/run-automated-tests.sh:1151  printf '[`%s/perf.json`](%s/perf.json).\n\n' "$STAMP" "$STAMP"
core/Util.lua:375  function Util.ResolveTableSettings()
settings/Slash.lua:322  function Sl:CliVersion() print("v" .. tostring(Sl:Version())) end
settings/Slash.lua:417  print("unknown command", "'" .. verb .. "'")
modules/Ledger.lua:949  frame:HookScript("OnShow", function()
modules/Browser_Chrome.lua:53  function B:MakeCloseButton(parent, onClick)
```

`git log -S'rowStripeAlphaFromSkin' -- defaults/Profile.lua` ends at `368ff60`, 2026-11-20.
