# 03 · Evidence — Ka0s Bank Ledger — 2026-12-08

Every command below ran from the repo root (`/mnt/d/Profile/Users/Tushar/Documents/GIT/BankLedger`) at
HEAD `48eb1dc`, with a clean tree. Each count states its scope. Each `file:line` cited in this bundle was
re-read before writing, and the quoted text is beside it.

## E-01 · Standard source and repo kind

```
$ git -C ../WowAddonStandards status --porcelain            # (no output)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
$ dev-copilot-profile
profile=wow  kind=addon  name=BankLedger  reason=toc:## Interface
$ grep -n 'BankLedger' ../WowAddonStandards/standards/ADDONS.md
21:| Ka0s Bank Ledger | `../../BankLedger/` | … | Retail · Forever | Enabled · Locked · Test mode · Sim mode · Show window (the ledger browser) | test | next to Test mode |
```

## E-02 · Censuses (`layout-§1`; TOC load list)

Default scope: tracked authored Lua, with `libs/` and `tests/_kit/` excluded and `tests/` included.

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l
136
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -10
   1018 tests/test_panel_filters.lua
   1045 tests/test_ledger.lua
   1052 modules/LedgerTable.lua
   1065 tests/test_schema.lua
   1098 tests/test_profiles.lua
   1102 settings/Schema.lua
   1112 tests/test_browser.lua
   1113 modules/Ledger.lua
   1240 modules/Browser.lua
  51123 total
```

0 files are over 1500 and 9 are in the 1000–1500 band. The repo declares no generated-data exemption,
so nothing is subtracted.

The TOC load list is the runtime scope, used for E-10:

```
$ loadlist() { find . -maxdepth 1 -name '*.toc' -exec cat {} + | tr -d '\r' | grep -v '^#' \
    | grep -iE '\.lua[[:space:]]*$' | sed 's|\\|/|g; s/[[:space:]]*$//' | grep -v '^libs/' | sort -u; }
$ loadlist | wc -l
48
$ git ls-files core defaults locales modules settings | wc -l
48
$ git ls-files '*.py' '*.sh'
tests/_kit/run-automated-tests.sh
```

## E-03 · Vendored LibKa0s (`library-stack-§7`, anti-patterns #45/#48/#95)

```
$ grep -n 'Bundles \[LibKa0s\]' CLAUDE.md README.md
CLAUDE.md:49:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
$ grep -n -A1 'Bundles \[LibKa0s\]' CLAUDE.md | tail -1
50-LibKa0s icons: chevron-down, chevron-right, chevron-up, clear, close, confirm, copy, export, eye, info, lock, move, reset, search, settings, sort-down, sort-up, unlock, volume-high.
$ grep -n 'LibKa0s sounds' CLAUDE.md          # (none → `none`)
$ git -C ../LibKa0s archive v1.124.1 LibKa0s testkit | tar -x -C $S/lk
$ diff -r $S/lk/testkit tests/_kit ; echo "exit $?"
exit 0
$ diff -r $S/lk/LibKa0s libs/LibKa0s > $S/diff_lib.txt; grep -v 'media/icons' $S/diff_lib.txt
Only in $S/lk/LibKa0s/media/sounds: callout
$ grep -c 'Only in .*lk/LibKa0s/media/icons' $S/diff_lib.txt
208
$ grep 'media/icons' $S/diff_lib.txt | grep -v "Only in $S/lk"     # (none)
$ find libs/LibKa0s/media/icons libs/LibKa0s/media/sounds | sort
… CREDITS.txt, LICENSE-open-iconic.txt and the 19 declared .tga (chevron-down … volume-high); media/sounds empty
$ sed -n 20p tests/_kit/framework.lua
Kit.VERSION = 68
```

Both payloads match the declared tag. The only lines are undeclared icons and the undeclared voice pack.

## E-04 · Re-vendor store (`audit-review-history`) — `BL-41` closed

The `AUDIT.md` step-4 script, verbatim (horizon `2026-08-25`, `--since="$horizon 00:00"`, walking
`libs/LibKa0s` and `tests/_kit`):

```
vendored tags (payload walk): 80
recorded tags (bundles):      80
bundles in docs/revendor/:    45
unrecorded:                   (none)
```

## E-05 · Packaging (`packaging`)

The `AUDIT.md` (a), (b) and (c) script, verbatim. Output:

```
(a)
(b)
(c)
end
```

```
.pkgmeta:14:  # Agent tooling, and untracked — the directory holds one entry, sdd, and
.pkgmeta:17:  # packaging (its strong-form ignore rule) MUSTs every root dot-entry present in the repo be named or
.pkgmeta:18:  # justified, tracked or not: the check is about an enumeration going stale,
.pkgmeta:22:  - .superpowers   # untracked; listed under packaging (its strong-form ignore rule)
```

That is the `BL-45` site. In (b) the `untracked_ignored` helper skips `.superpowers`, which is the
v2.127.0 reading the comment contradicts.

## E-06 · Line endings (`line-endings`)

```
(a) present
(b) 26:* text=auto eol=crlf
(c) 36:*.sh text eol=lf
    37:*.py text eol=lf
(d) 20
$ wc -l < .gitattributes
84
$ sed -n 164,247p ../WowAddonStandards/standards/standards/line-endings.md > canon_client.txt   # 84 lines
$ tr -d '\r' < .gitattributes | diff - canon_client.txt && echo BODY-CLEAN
BODY-CLEAN
(e) [the prompt's NUL-separated one-liner over `git ls-files -z`, whole tracked set, 873 files]
0
```

## E-07 · Docs shape (`documentation-§3`)

```
$ git ls-files 'docs/*.md' | grep -vE '^docs/(audits|reviews|automated-tests/[0-9-]+|revendor|superpowers)/' | wc -l
23        # live docs/ .md; frozen and generated stores excluded per documentation-§3's list
$ awk '/^## /{if(name)print n" "start" "name; name=$0; start=NR; n=0} {n++} END{print n" "start" "name}' docs/ARCHITECTURE.md
56 35 ## Module Map
59 91 ## Settings Schema
85 215 ## Launcher
35 300 ## Message bus
13 335 ## Slash Commands
75 348 ## The stand-down — what *disabled* means
72 423 ## Event Subscriptions          ← BL-58
27 495 ## Taint notes
178 608 ## Skins
35 786 ## Known Limitations
51 821 ## Documentation map
32 872 ## Documented deviations
$ wc -l docs/ARCHITECTURE.md
903
```

- `docs/ARCHITECTURE.md:869`: `| \`forever-probes.md\` | The WoW Forever port's open in-game facts: the \`/bl debug probe\` verbs, …` sits under `### Addon-specific (documentation-§3, Tier 3)` (`:863`). That is `BL-57`.
- `### Conditional (documentation-§3, Tier 2)` (`:839-850`) has rows for `slash-dispatch`, `midnight-quirks`, `forever-quirks`, `compat-layer`, `message-bus` (N/A), `profiles`, `debug` and `perf-analysis/README` (N/A). It has **no** `known-limitations.md` row and **no** `taint.md` row. That is `BL-57`.
- Each of the 23 live `.md` has exactly one row (the hub's self-row is a MAY and is not filed), and every row resolves.
- `documentation-§6`, path:line sweep over the 24 live docs (the 23 above with `docs/test-cases.md` and `automated-tests/RESULTS.md` dropped as generated, plus `README.md`, `CLAUDE.md` and `DEPENDENCIES.md`):
  `… | xargs grep -nE '\b[A-Za-z_/]+\.(lua|toc|xml|md):[0-9]+' | wc -l` gives **0**.
- `docs/ARCHITECTURE.md:425`: `Fourteen registrations **while the addon is enabled**, plus three transient ones` (`BL-45`).
- `docs/ARCHITECTURE.md:846`: `| \`compat-layer.md\` | Present | \`core/Compat.lua\` carries 16 addon-specific shims beyond LibKa0s, …`. `docs/compat-layer.md:6`: `… — 16 exports`. Against them:
  ```
  $ cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'
  18
  $ grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.' core/Compat.lua core/CompatClient.lua
  core/Compat.lua:15
  core/CompatClient.lua:3
  ```
- `docs/superpowers/`: `git log --since='2026-10-08 00:00' -- docs/superpowers` is empty, so there are no new pairs to grade.

## E-08 · Quirks blocks (`client-quirks-§1`, `forever-quirks-§1`)

```
$ grep -n 'BEGIN VENDORED' docs/midnight-quirks.md docs/forever-quirks.md
docs/midnight-quirks.md:5:<!-- BEGIN VENDORED: quirks catalog v2.127.0 (source: WowAddonStandards) -->
docs/forever-quirks.md:5:<!-- BEGIN VENDORED: forever quirks catalog v2.127.0 (source: WowAddonStandards) -->
$ awk '/^<!-- BEGIN VENDORED/{f=1;next} /^<!-- END VENDORED/{f=0} f' docs/midnight-quirks.md | tr -d '\r' \
    | diff - ../WowAddonStandards/standards/standards/client-quirks.md | wc -l
0
$ (same for docs/forever-quirks.md against forever-quirks.md)
0
```

## E-09 · Probe (`slash-commands-§2`, `documentation-§3`) — `BL-56`

- `settings/Schema.lua:969`: `NS.COMMANDS = {`. `awk '/^NS.COMMANDS = \{/,/^\}/' settings/Schema.lua | grep -cE '^  \{ "'` gives **23**. None of them is `probe`.
- `settings/Schema.lua:1074`: `      elseif arg == "probe" then` (inside the `debug` row). `:1078`: `if NS.Probe then NS.Probe:RunVerb(…) end`.
- `modules/Probe.lua:418-421`: `function P:RunVerb(rest)` … `if verb then verb() else print(USAGE) end`. `VERBS` (`:410-415`) prints `statusLine` lines and nothing goes to `D:Report`.
- `modules/Probe.lua:258`: `if type(g.probe) ~= "table" then g.probe = { entries = {}, dropped = 0 } end`. The store is compliant.
- `docs/forever-probes.md:27-28`: `The lead reads` / `` `_forever_/WTF/Account/<account>/SavedVariables/BankLedger.lua` (the `probe` table under `global`). ``
- `docs/forever-probes.md:78-79`: `Result: WoW Forever: the game lets a key go` / `into the bank (owner, 2026-11-24), so the move is …`. No client build.
- `grep -c 'Result:' docs/forever-probes.md` gives 12: the header sentence at `:8` plus 11 probe lines, ten of them empty.

## E-10 · Registration census (`slash-commands-§7`, `events-frames-taint-§1`)

Scope: the TOC load list (E-02).

```
$ loadlist | xargs grep -nE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall'
core/BankLedger.lua:136/140/141      NS.RegisterEventSafely(self, …)        → UnregisterAllEvents (:201)
core/Database.lua:20-22              NS.db.RegisterCallback(NS, "OnProfile…") (AceDB; setup)
core/SkinSetup.lua:546               NS.RegisterEventSafely(pickerTarget, "PLAYER_REGEN_ENABLED", …) → dropPickerDeferral (:509) via NS.HideSkinPicker
modules/Backfill.lua:182             NS.RegisterEventSafely(ad, EVENT, …)   → UnregisterEvent (:108) / UnregisterAllEvents
modules/Browser.lua:1232-1238        B.__ev RegisterMessage ×3, PLAYER_LOGOUT → dropBusTarget
modules/Insights.lua:738-739         I.__ev RegisterMessage ×2             → dropBusTarget
modules/Ledger.lua:1095/1111         register = NS.RegisterEventSafely; L.__ev message → UnregisterAllEvents / dropBusTarget
modules/LedgerTable.lua:1032         m:RegisterEvent("GLOBAL_MOUSE_DOWN")   ← BL-60 (raw); undone by OnHide (:935)
modules/Probe.lua:351                NS.RegisterEventSafely(target, …)      → Probe:Disarm → UnregisterAllEvents (:359)
modules/SessionWindow.lua:771-782    SW.__ev RegisterMessage ×4, PLAYER_LOGOUT → dropBusTarget
settings/Panel.lua:192-193, :524     panel refresh subscriptions (open in open-evolutions; not filed)
$ loadlist | xargs grep -nE 'C_Timer\.(After|NewTimer|NewTicker)|ScheduleRepeatingTimer|"OnUpdate"'
core/ItemSetup.lua:87:    if cb and C_Timer and C_Timer.After then C_Timer.After(0.4, cb) end
core/SkinSetup.lua:583:    if why == "combat" and not noticeWaiting and type(_G.C_Timer) == "table" and _G.C_Timer.After then
core/SkinSetup.lua:585:        _G.C_Timer.After(NOTICE_RETRY, function()       ← BL-54
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -n 'LoadItem'
modules/Backfill.lua:158:      NS.Item.LoadItem(id)
modules/Ledger.lua:347:        NS.Item.LoadItem(id)
modules/SimWorld.lua:154:    NS.Item.LoadItem(id)
```

No caller passes `cb`, so `core/ItemSetup.lua:87` cannot arm.

The `BL-54` chain, re-read:
- `core/SkinSetup.lua:570`: `    set = function(v) local g = noticeGlobal(); if g then g.skinNotice = v end end,`
- `core/SkinSetup.lua:576-579`: `if NS.IsStoodDown and NS.IsStoodDown() then` … `O.SkinNotice(nil, noticeStore, true)`
- `core/BankLedger.lua:185-186`: `local function cancelTimers(ad)` / `if ad and ad.CancelAllTimers then ad:CancelAllTimers() end` (AceTimer only)
- `libs/LibKa0s/OptionsSkinPicker.lua:1341-1344`: `if lib.__noticeClaimed and lib.__noticeClaimed >= v then` / `store.set(v)` / `return nil, "claimed"` (before `if recordOnly then return nil, "standdown" end`)

The `BL-59` check: `grep -rn skinNotice docs/*.md defaults/*.lua` prints nothing.

## E-11 · `tests/test_disabled.lua`, step by step (`slash-commands-§7`)

| Step | Assertion (file:line) | Verdict |
|---|---|---|
| 1 baseline | `:165-168` `local R_on = baseline()` / `assertTrue(#R_on > 0, …)`; `F_on` at `:338-339` | covered |
| 2 disable through the seam | `:154` `local function disable() S:Set(ENABLED_PATH, false) end` | covered |
| 3 set empty, count and name | `:171-178` `assertEqual(#survivors, 0, …)` then per key; `-- red under:` `:162` | covered |
| 4 no timer | `:209-233`; `-- red under:` `:210`, `:214` | covered (does not exercise the skin-notice retry, `BL-54`) |
| 5 frames hidden | `:332-356`; `-- red under:` `:337` | covered |
| 6 unconditional fires | `:390-392` delivered = 0 via `__fire`; `:396-398` `mocks.__fireUnconditional(target, event)` **count discarded**; zero writes, prints and shows `:400-405`; control `:434` asserts reach for `PLAYER_REGEN_DISABLED` only | **partial, `BL-61`** |
| 7 slash surface | `:472-552` walks every `NS.COMMANDS` row; diagnostics both forms `:553`; `profile` `:583`; feature-verb refusal `:613` | covered |
| 8 launcher and key | `:658-720` Left/RightButton; key `:721-757` | covered |
| 9 re-enable and changed setting | `:817-845` (`trackMoney` changed while disabled) | covered |
| 10 latch, both orders | `:849-879`; `-- red under:` `:856` | covered |

## E-12 · Row menu (`frame-layering-§4`) — `BL-55`

- `modules/LedgerTable.lua:922`: `  rowMenu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")`
- `modules/LedgerTable.lua:923`: `  rowMenu:SetFrameStrata(C.LAYERS.STRATA.POPUP)`. `core/Constants.lua:194`: `POPUP  = "FULLSCREEN_DIALOG",`
- `modules/LedgerTable.lua:1030-1032`: `m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, 0)` / `m:Show()` / `m:RegisterEvent("GLOBAL_MOUSE_DOWN")`
- `grep -n 'Clamp' modules/LedgerTable.lua` prints nothing.
- `modules/Browser.lua:996`: `  frame:SetClampedToScreen(true)` (the opener).

## E-13 · Tests, lint, complexity

```
$ ka0s-bounded lua tests/run.lua                        → 1880 passed, 0 failed, 3 skipped, 1883 total; exit 0
$ KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua → 1859 passed, 0 failed, 24 skipped, 1883 total; exit 0
$ ka0s-bounded luacheck .                               → Total: 0 warnings / 0 errors in 136 files; exit 0
$ ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 34842 NLOC / 5540 funcs, avg NLOC 6.2, avg CCN 2.1 (max 15) …
  record:  newest bundle 20261104-042200 measured 43d690d, 115 commit(s) behind HEAD
$ sed -n 7p README.md        → ![Tests](https://img.shields.io/badge/Tests-1880%2F1880_passing-green)
$ sed -n 2250,2251p docs/test-cases.md → | Skipped | 3 |  /  | **Total** | **1880** |
$ sed -n 10p .luacheckrc     → exclude_files = { "libs/", "docs/audits/", "docs/reviews/", "_dev/", "tests/_kit/" }
$ grep -l '"release": "' docs/automated-tests/*/manifest.json → …/20260910-234511, …/20260927-030326, …/20261009-191733 (1.3.0)
```

## E-14 · Mechanical greps that came back clean

Scope: `core modules settings` (plus `locales defaults` where noted). `libs/` and `tests/` are excluded.

| Check | Command | Result |
|---|---|---|
| Bus literals | `grep -rnE '(Send\|Register)Message\("Ka0s_' …` | none |
| Literal strata / absolute level | `grep -rn 'SetFrameStrata("'`; `grep -rnE 'SetFrameLevel\([0-9]'` | none |
| Settings close in combat | `grep -rnE 'SettingsPanel\|HideUIPanel\|ToggleGameMenu\|OpenToCategory'` | none |
| Chat as the player | `grep -rnE 'SendChatMessage\|macrotext'` | none |
| ForeverDB reads | `grep -rnE '_G\.ForeverDB\|LoadAddOn\(.ForeverDB'` | none |
| Keybinding widgets | `grep -rnE 'Create\("Keybinding"\)\|SetBinding\(\|SaveBindings\|KeybindListener'` | none |
| Old media pickers | `LSM30_`, `ls -d libs/AceGUI-3.0-SharedMediaWidgets` | none / absent |
| `stockDefault`, `EllesmereUIDB`, `DevTools_Dump` | grep | none |
| Cursor or corner tooltips | `grep -rnE 'SetOwner\(\|ANCHOR_\|GetCursorPosition'` | only `ANCHOR_NONE` in `core/Util.lua` (`TipOwn`) |
| Sample identities | `grep -rnE '"(Sample\|Mock)[a-z]+' … \| grep -v '/libs/\|^\./tests/'` | none outside `libs/` |
| `MasterControls` relabeling | `awk '/^S.MASTER_DECOR = \{/,/^\}/' settings/Schema.lua \| grep -nE '\b(label\|tooltip\|labels) *='` | none |
| Pooled AceGUI frames | `grep -nE '\.(frame\|content)(:\|\)\|,)' settings/*.lua` → `settings/Profiles.lua:55` `container.frame:SetParent(ctx.body)` | widget-to-addon direction, not a hit |
| Display characters | `grep -rnE '\\[12][0-9]{2}' … locales defaults` | all in the safe set but ▲/▼, which are mono-pinned (`modules/LedgerTable.lua:590`) |
| Blizzard hook target | `wow-ui-source@440c243e015489ff216f2f57a92530ee10643c2d:Interface/AddOns/Blizzard_GuildBankUI/Mainline/Blizzard_GuildBankUI.xml:165` `<Frame name="GuildBankFrame" …>` | present |

## E-15 · Register and issue store

```
$ gh issue list --state all --limit 200 --json number,title,state,labels   → 24 issues, all with state: and severity: labels
$ gh issue list --state all --label state:will-not-do --json number --jq '[.[].number]'
[20,15,10,9,8,7,6,5,4]
$ grep -c 'BL-04' docs/audits/2026-09-07/02_DEVIATIONS.md → 5 ;  grep -c 'BL-28' … → 5
$ ls ../Ka0sAddonsCommonTasks/docs/2026-11-22-LIBKA0S_101_CONTAINER_READER/inputs/OWNER_RULINGS_FOREVER_FOLLOWUPS.md → exists
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/)' | xargs grep -n 'MakeCloseButton' (code lines)
modules/Browser_Chrome.lua:51:function B:MakeCloseButton(parent, onClick)
modules/Browser_Chrome.lua:170:      makeClose = function(parent, onClick) return B:MakeCloseButton(parent, onClick) end,
modules/Browser_Chrome.lua:183:  local close = B:MakeCloseButton(bar, onClose)
```

## E-16 · Info: client stub (`clients-§3` / #117 / `options-ui-§1`)

- `core/CompatClient.lua:42-44`: `local function isForeverStub()` / `return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT`
- `../WowAddonStandards/standards/standards/anti-patterns.md:146` (#117): "… read in a file other than `LibKa0s-Compat-1.0` (and the addon's library-absent stub in `core/Compat.lua`)".
- `options-ui.md:76`: "**The reader arm** … answers the absent value that section's absent table gives … It copies nothing."
