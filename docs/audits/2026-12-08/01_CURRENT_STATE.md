# 01 · Current state — Ka0s Bank Ledger — 2026-12-08

## Run facts

| | |
|---|---|
| Standard | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)**. Source: **sibling checkout** `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f` (branch `feat/2026-12-08-collection-sweep`). All three sibling checks passed: `git status --porcelain` printed nothing; `git rev-parse HEAD` equals `git ls-remote origin refs/heads/master` (`969d90b…`); no network copy was fetched, so there was no third diff to run. Read: `AUDIT.md` (1893 lines), `standards/STANDARDS.md`, the 33 section files under `standards/standards/`, and `standards/ADDONS.md`. |
| Repo kind | **Addon.** `dev-copilot-profile` reports `profile=wow`, `kind=addon`, `reason=toc:## Interface`. The repo has `BankLedger.toc`, and `standards/ADDONS.md:21` lists it in the addons table: Clients **`Retail · Forever`**; launcher entries *Enabled · Locked · Test mode · Sim mode · Show window (the ledger browser)*; skin picker preview `test`; Sim mode checkbox *next to Test mode*. The detector and the table agree. The addon rule set applies: every section plus `anti-patterns`. |
| Checkout | `/mnt/d/Profile/Users/Tushar/Documents/GIT/BankLedger`, branch `feat/2026-12-08-collection-sweep`, HEAD `48eb1dc7f70b2bab7f0e04b321c8a53e249772bb` (*CS-00: restamp the vendored quirks catalog block(s) to standard v2.127.0*). The tree was clean at the start of the run. `git ls-files \| wc -l` gives 873 tracked files. |
| Tags | `1.0.0-release` … `1.3.0-release` (`c45b6ce`, 2026-10-09). TOC `## Version: 1.3.0`. No release since. |
| Bounded runner | `~/.claude/dev-copilot/bin/ka0s-bounded` was used for every `lua tests/run.lua`, `luacheck` and complexity-suite run. None exited 124 or 137. |
| Prefix | `BL-` (reused). `BL-01`…`BL-53` exist in earlier bundles. This run reuses `BL-24`, `BL-45` and `BL-51`, and adds **`BL-54`…`BL-61`**. |
| Prior bundle | `docs/audits/2026-10-07/`, audited against v2.76.1. This run re-measures everything from the v2.127.0 section files and inherits no verdict. `git log --oneline --since=2026-10-07 \| wc -l` gives 282 commits since then. |

## Layout (`layout`)

- Source: `core/` (19 files), `defaults/` (2), `locales/` (2), `modules/` (20), `settings/` (5), counted with `git ls-files <dir> | wc -l`. The TOC load list is **48** authored `.lua` files (the `loadlist` command in `03_EVIDENCE.md` §E-02), and the same 48 are tracked under those five folders. There is no loose root Lua. The only root files besides the TOC are `Bindings.xml`, `CLAUDE.md`, `DEPENDENCIES.md`, `LICENSE`, `README.md` and the four dot-files.
- **Authored generators:** `git ls-files '*.py' '*.sh'` returns only the vendored `tests/_kit/run-automated-tests.sh`, so the candidate set is empty.
- **`Bindings.xml`:** it sits at the root. It is not in the TOC (`grep -n Bindings BankLedger.toc` is empty) and not in `.pkgmeta`. It holds one `CLICK BankLedgerToggleWindow:LeftButton` binding with `category="BINDING_HEADER_BANKLEDGER"`, no `header` and no Lua. The labels are assigned in `core/LauncherSetup.lua` (`BINDING_HEADER_BANKLEDGER = NS.BRAND_NAME`, `BINDING_NAME_CLICK …` through `NS.L`), and `NS.BINDINGS` is listed there.
- **Authored-Lua census** (`layout-§1` scope: `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`) covers **136** files and 51,123 lines. **0** are over the 1500 cap. **9** sit in the 1000–1500 band: `modules/Browser.lua` 1240, `modules/Ledger.lua` 1113, `tests/test_browser.lua` 1112, `settings/Schema.lua` 1102, `tests/test_profiles.lua` 1098, `tests/test_schema.lua` 1065, `modules/LedgerTable.lua` 1052, `tests/test_ledger.lua` 1045, `tests/test_panel_filters.lua` 1018.
- The census heading `### Files over the 1500-line cap` is nested under `## Documented deviations` and reads "Nothing is over the cap today". It carries no line figure, and that is correct against the tree. `{ name = "test_layout_cap", dir = "tests/_kit/" }` is declared in `tests/run.lua:40` and is green.

## TOC (`toc-file`, `clients`)

- `## Interface: 120105, 16001`. There is no `AllowLoadGameType` or `ExcludeLoadGameType` line, which is the `Retail · Forever` shape (`toc-file-§3`). The README `[wow]` badge reads `Midnight_12.1.5_and_Forever_1.60.1` (`README.md:3`), matching the TOC.
- `## IconTexture: Interface\AddOns\BankLedger\media\logos\bankledger.logo.128.tga`. Reading the TGA header with `od -An -tu1 -N18` gives type **2**, **128×128**, **32** bpp. Compliant.
- `## X-Curse-Project-ID: 1629058`, matching the CurseForge badge. One SavedVariables global, `BankLedgerDB`. `EllesmereUI` is in `## OptionalDeps` (`skinning-§5`).
- `# Libraries` lists Ace3, LibSharedMedia, LDB, LibDBIcon, then `libs\LibKa0s\LibKa0s.xml` **once**. No individual LibKa0s `.lua` is listed.
- Load-bearing positions carry comments naming what resolves: `core\CompatClient.lua`, `core\SimSetup.lua`, `core\MediaSetup.lua`, `core\SkinSetup.lua`, `modules\Browser_Views.lua`, `modules\Insights.lua`, `modules\Insights_Render.lua` and `settings\Slash.lua`. Conventional positions are marked conventional. `{ name = "test_toc_paths", dir = "tests/_kit/" }` is declared (`tests/run.lua:54`) and green (kit revision 68).
- **Clients:** detection is through `NS.Compat.IsForever` / `IsRetail` / `ClientKey`, routed from `LibKa0s-Compat-1.0` in `core/CompatClient.lua`. The one `WOW_PROJECT_*` read in authored code is that file's library-absent stub (`:42-48`); see the Info row in `02_DEVIATIONS.md`. The per-client feature table is under `### Per-client features (clients-§4)` in `docs/ARCHITECTURE.md`. Both kit profiles are green, and `docs/smoke-tests.md` names Forever 87 times.

## Libraries (`library-stack`)

- **Provenance:** `CLAUDE.md:49` reads `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).` `CLAUDE.md:50` is the icons line, which declares 19 names. There is no sounds line, which means `none`. `README.md` has no provenance line and no library inventory.
- **Both diffs were run against tag `v1.124.1`**, using `git archive v1.124.1 LibKa0s testkit` from `../LibKa0s` (whose HEAD is `v1.128.0-1-ge61a8c7c`, which is a scheduling fact and not a compliance one):
  - `diff -r <tag>/testkit tests/_kit` exits **0** with no output. Kit revision **68** (`tests/_kit/framework.lua:20`).
  - `diff -r <tag>/LibKa0s libs/LibKa0s` prints 209 lines: 208 `Only in <tag>/LibKa0s/media/icons` lines for undeclared icons, plus `Only in <tag>/LibKa0s/media/sounds: callout`, which is the undeclared voice pack. Nothing differs, and nothing is only on the addon side. `libs/LibKa0s/media/icons/` holds exactly the 19 declared `.tga` plus `CREDITS.txt` and `LICENSE-open-iconic.txt`. `media/sounds/` is empty. **No drift, and no partial vendoring.**
- **Seams** (one setup file per wired major, each a `LibStub(…, true)` lookup plus a library-absent branch): Env, Item, Media, Core, DebugLog, Lifecycle, Pool, Launcher, Skin and Sim are in `core/*Setup.lua`; Compat is in `core/CompatClient.lua`; Schema is in `settings/Schema.lua`; Slash is in `settings/Slash.lua`; Options is in `settings/OptionsSetup.lua`. Widgets and Tooltip are resolved at their call sites. There is no host console, widget maker, dispatcher or harness, so anti-pattern #47 does not apply. `tests/test_surface_parity.lua` is green, so the stubs answer every member the parity case lists.
- **Close control:** `grep -rn 'MakeCloseButton(' … | grep -v libs | grep -v tests` returns only `modules/Browser_Chrome.lua:51` (the one host factory), `:170` and `:183`, which are its calls. The ratified `standalone-windows` decline holds on all four conditions (register, below).

## Patterns (`architecture`, `savedvariables`, `compat`, `events-frames-taint`)

- **Bus:** four messages are declared once in `core/Constants.lua` (`Ka0s_BankLedger_EntryAdded`, `…LedgerChanged`, `…SessionChanged`, `…SettingsChanged`), all with PascalCase tails. The call-site literal grep returns nothing.
- **SavedVariables:** AceDB profiles are used, with the ledger, its retention window, `minimap`, `probe` and `bankShape` account-wide. The migration runner is in `core/Database.lua`.
- **Write paths (`architecture-§5`):** the recorded ledger, window geometry, the per-tab saved views, the probe record (`docs/schema.md:408-414`) and `bankShape` (`:417`) are named with their owners. **`db.global.skinNotice` is not named anywhere** (`BL-59`).
- **Compat:** `cat core/Compat*.lua | grep -cE '^\s*function\s+[A-Za-z_][A-Za-z0-9_]*\.'` gives **18** (15 in `core/Compat.lua`, 3 in `core/CompatClient.lua`). `docs/compat-layer.md` is present.
- **Events (`events-frames-taint-§1`):** every addon-object, bus-target and probe registration goes through `NS.RegisterEventSafely` → `lib.SafeRegisterEvent`, which records into `NS.EventRecord`. **One raw registration remains**: the row menu's `m:RegisterEvent("GLOBAL_MOUSE_DOWN")` (`modules/LedgerTable.lua:1032`, `BL-60`).
- **Hooks (`events-frames-taint-§9`):** one hook is on a Blizzard frame, `GuildBankFrame:HookScript("OnShow"/"OnHide")` (`modules/Ledger.lua:848`, `:852`). The frame exists at `wow-ui-source@440c243e015489ff216f2f57a92530ee10643c2d:Interface/AddOns/Blizzard_GuildBankUI/Mainline/Blizzard_GuildBankUI.xml:165`. Every other `HookScript` is on the addon's own frames. `§10`: no hook or handler calls a Blizzard function that writes Blizzard state (the Blizzard globals called are `FauxScrollFrame_Update` and `StaticPopup_Show`, both on the addon's own frames and popups). `§11`: there is no `SendChatMessage` and no `macrotext`.

## Settings (`options-ui`, `skinning`, `localization`)

- **Pages:** the landing page (`O.BuildLandingPage`, `settings/Panel.lua:551`), **General**, and the AceConfig **Profiles** page. The General tab strip is **Master controls · Capture · Filters · Interface · History · Skin · Keybindings** (`tests/panel_support.lua:80`; `docs/settings-panel.md:73`). That is seven tabs, with Skin immediately before Keybindings and Keybindings last.
- **Master controls** is composed from `S.MASTER_SPEC` (`settings/Schema.lua:368`) with `minimapPath`, `testModePath` and `isSimMode`/`toggleSim` (`:540`). `S.MASTER_DECOR` assigns no `label`, `tooltip` or `labels`, so anti-pattern #106 does not apply. The addon is not frameless (`SetMovable(true)` at `modules/Browser.lua:995`, `modules/SessionWindow.lua:553`, `modules/Export.lua:383`).
- There are no color rows, no LSM rows, no reorder arrows and no `SettingsPanel`/`HideUIPanel`/`OpenToCategory` calls. The two `disabledIf` rows are row-tint alphas gated on their own `…FromSkin` companion (`settings/Schema.lua:123`, `:132`). There is no hand-built Keybinding widget and no `SetBinding`.
- **Skins:** `Skin:RegisterOwner(addonName, …)` (`core/SkinSetup.lua:849`). `test_skin_values` and `test_skin_switch` are declared (`tests/run.lua:49-50`) and fed from `tests/skin_facts.lua`. There is no `stockDefault` and no `EllesmereUIDB`. The literal-color grep outside the seam returns only token-resolved tables.
- **Display characters (`localization-§7`):** every non-ASCII display character outside comments is in the safe set (`—`, `–`, `…`, `·`, `×`), except ▲/▼ (`core/Constants.lua:107-108`), which are pinned to the mono face (`modules/LedgerTable.lua:590`). The suite calls the glyph guard (`tests/test_glyphs.lua`).
- **Frame layering:** there is no literal strata and no absolute level. `C.LAYERS` is in `core/Constants.lua:190`. The three movable windows call `SetToplevel(true)` and `SetClampedToScreen(true)`. **The row menu (a transient popup) is not clamped** (`BL-55`).
- **Tooltips:** placement goes through `LibKa0s-Tooltip-1.0` (`core/Util.lua` `TipOwn`/`TipBeside`/`TipAttached`). There is no `ANCHOR_CURSOR` and no corner anchor.
- **Window chrome:** the ledger footer is `W.Footer` (`modules/Browser.lua:1094`), and the body inset reads `FOOTER.HEIGHT` (`:1057`, `:698`). The mode strips are `W.TestStrip` with `dock = "title"` and no host `SetPoint`. The title-bar marks use `W.HeaderButtons` (`modules/Browser_Chrome.lua:168`), and the export modal is `companion = true`.

## Slash (`slash-commands`)

- `/bl`, aliased `/bankledger`. `NS.COMMANDS` (`settings/Schema.lua:969`) holds **23** rows (`awk '/^NS.COMMANDS = \{/,/^\}/' settings/Schema.lua | grep -cE '^  \{ "'`). `enable`/`disable` are aliases onto `settings.enabled` through `Sl:CliEnabled`. `skin` comes directly after `config`. There is one `diagnostics` row, `debug` tests `diagnostics` first (`:1058`), and there is no `diag`/`dump`/`dx` alias.
- **`probe`:** reachable only as `/bl debug probe …` (`:1074-1078`). There is **no top-level `probe` row**, and the probe's read-out is chat lines plus SavedVariables rather than `D:Report` (`BL-56`).

## The disabled state (`slash-commands-§7`)

- **Teardown:** one body, `NS.StandDown` (`core/BankLedger.lua`). It is reached from the `LibKa0s-Lifecycle-1.0` latch's `disabled` hold and from AceAddon `OnDisable`. In order it runs: the sim stop, `CancelAllTimers` plus each module's `CancelPending`, `UnregisterAllEvents`, `Probe:Disarm`, `DropContext`, the four bus targets' `UnregisterAllMessages`/`UnregisterAllEvents`, and the hidden windows, including `NS.HideSkinPicker`, which drops the picker's combat-deferral target. The addon takes no `perf` hold under its exemption.
- **Registration census** (TOC load list, `03_EVIDENCE.md` §E-10): every registration is undone on stand-down. The survivors are the sanctioned ones: two gated `HookScript` bodies on `GuildBankFrame`, the addon's own frame hooks, AceDB profile callbacks (setup) and the panel's refresh subscriptions (`settings/Panel.lua:192-193`, `:524`, held open by `open-evolutions`).
- **Timers:** every AceTimer is canceled. Two `C_Timer.After` calls exist. `core/ItemSetup.lua:87` is on the library-absent arm and only runs when a caller passes a callback, and none does (all three `NS.Item.LoadItem` calls pass an id only). **`core/SkinSetup.lua:585`**, the skin-notice combat retry, cannot be canceled by the stand-down. That is the known instance `AUDIT.md` names, and here it is `BL-54`.
- **Conformance suite:** `tests/test_disabled.lua` (922 lines) is listed in `tests/run.lua:30`. All ten steps are present. Step 6's unconditional loop discards `__fireUnconditional`'s count (`BL-61`). Step-by-step walk in §E-11.

## Launcher (`launcher`)

- One object built by `LibKa0s-Launcher-1.0` (`core/LauncherSetup.lua`), with `label = NS.BRAND_NAME` ("Ka0s Bank Ledger"). `minimap` comes from `db.global.minimap`. The descriptor passes `isEnabled`/`setEnabled`, `isLocked`/`toggleLock`, `isTestMode`/`toggleTestMode`, `isWindowShown`/`toggleWindow` and `isSimMode`/`toggleSim`, which are exactly the five entries `ADDONS.md:21` lists, each a `NS.COMMANDS` handler or the shared sim pair. It also passes `debug` and `debugAtEnable`. The key binding button is a plain `Button` registered `AnyDown` (`:144-146`), and `Kit.assertBindingsXml` is called (`tests/test_keybinds.lua`).

## Debug (`debug-logging`)

- `core/DebugLogSetup.lua` passes `addonName` and the mono face. The reports `debug panel` and `debug scan` go through `D:Report` (`settings/Schema.lua:1071`, `:1082`). Diagnostics is library-built. `docs/debug.md` is present.

## Tests and lint (`testing`, `lint`)

- `ka0s-bounded lua tests/run.lua` gives **1880 passed, 0 failed, 3 skipped, 1883 total**, exit 0.
- `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` gives **1859 passed, 0 failed, 24 skipped, 1883 total**, exit 0.
- The README badge reads `1880/1880` (`README.md:7`). `docs/test-cases.md` Totals reads `Skipped 3`, `Total 1880` (`:2250-2251`), so the two agree and **`BL-53` is closed**.
- `ka0s-bounded luacheck .` gives **0 warnings / 0 errors in 136 files**, the same 136 the census counts. `exclude_files` is `libs/`, `docs/audits/`, `docs/reviews/`, `_dev/` and `tests/_kit/` (`.luacheckrc:10`), so `tests/` is in scope. There is no top-level `ignore`, and the harness global is in `files["tests/"]` (`:91`).

## Performance and complexity (`performance`, `automated-tests`)

- **Exempt** under the ratified `performance-§12` row. Its trigger has not fired: there is no `OnUpdate` and no repeating ticker (`grep -rn 'NewTicker\|ScheduleRepeatingTimer\|OnUpdate'` over `core modules settings` finds none outside comments).
- **Complexity, measured** (`ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`): **34,842 NLOC, 5,540 functions, avg CCN 2.1, max CCN 15, 0 warnings**, pass. **`BL-52` is closed.**
- **Record:** the newest bundle is `docs/automated-tests/20261104-042200/` (`43d690d`, clean, `blindFiles 0`, `crashedFiles 0`). It is **115 commits** behind HEAD and dated 2026-11-04. The newest *release* bundle is `20261009-191733` (1.3.0). That release predates v2.87.0 (2026-10-23), so no `## Preview and simulation data` section is owed. Drift since `20261104-042200`: NLOC 30,413 → 34,842, functions 4,894 → 5,540, max CCN 15 → 15, warnings 0 → 0, band files 7 → 9 (`modules/Ledger.lua` and `tests/test_schema.lua` entered).
- **Watch list:** seven band rows. `modules/Browser.lua` is tracked as `BL-24`, and every other row is *Accepted* on one release run. No entry has carried *Accepted* through three releases, so anti-pattern #53 does not apply.

## Packaging (`packaging`)

- `.pkgmeta` has no `externals`. Checks (a), (b) and (c) from `AUDIT.md` print nothing (§E-05). `.superpowers` (untracked, git-ignored) is listed with a justification comment whose reasoning predates v2.127.0 (`BL-45`).

## `.gitattributes` (`line-endings`)

- The pin is `* text=auto eol=crlf` (`:26`), with `*.sh text eol=lf` (`:36`), `*.py text eol=lf` (`:37`) and 20 `binary` lines. The 84-line body diffs **clean** against `line-endings-§5`'s client-bound body (`line-endings.md:164-247`), and nothing follows it. Check (e) over the whole tracked set prints **0**. The kit's `test_eol` is green.

## Root docs (`documentation-§1/§2/§7`)

- `README.md`: the H1 is `# Bank Ledger` (the brand dropped, permitted by item 1 because the TOC `## Title` and the launcher label both read `Ka0s Bank Ledger`). The five badges are in order, and the standard badge is **bare** (`:6`). The supported-clients sentence opens the description (`:9`). There is no logo, no inventory and no numbered list. `## Usage` names `/bl skin` (`:104-108`). `## Reporting a bug` is verbatim (`:163-169`). The Version History rows are `- `-prefixed. `## Credits` is last and credits Open Iconic, with no font text.
- `CLAUDE.md` is a stub with `## Standards compliance (read first)`, the green-gate line (both clients plus luacheck), the provenance line and the icons line.

## `docs/` (`documentation-§3`)

- **Tier 1:** all six are present under their canonical names.
- **Tier 2:** `slash-dispatch.md` is present (23 verbs), as are `midnight-quirks.md` and `forever-quirks.md`. Each vendored block is stamped v2.127.0 and is byte-identical to the section file (CR stripped), see §E-08. `compat-layer.md` is present (18 shims). `message-bus.md` is N/A (4 messages), `profiles.md` is present, `debug.md` is present, `perf-analysis/README.md` is N/A (exemption), and **`forever-probes.md` is present but registered in the Tier 3 table**. **`known-limitations.md` and `taint.md` have no rows** (`BL-57`). Their triggers have not fired: Known Limitations is 35 lines and Taint notes 27.
- **Documentation map:** there are four tables in order. Verification and record holds exactly the six. The frozen stores are named once. The 23 live `.md` files each have exactly one row, and no row dangles.
- There are no non-canonical Tier 1/2 names, no retired docs, no `docs/perf-runs/` and no `docs/pending/`. `docs/superpowers/` has no file newer than 2026-10-07.
- **Hub shape:** 903 lines. `## Event Subscriptions` is **72** lines and has not spilled (`BL-58`). Long non-mandated sections: *Skins* 178, *Launcher* 85, *The stand-down* 75.
- `documentation-§6`: a `path:line` sweep over the 24 live docs finds **0** hits.

## Deviation register (`docs/ARCHITECTURE.md` → `## Documented deviations`)

The register was read first. It has three rows:

| Rule | Decided | Evidence ids | Trigger, against this tree |
|---|---|---|---|
| `performance-§12` | 2026-08-05 | issue #9 (resolves, `state:will-not-do`); `Ka0sAddonsCommonTasks/docs/2026-11-22-LIBKA0S_101_CONTAINER_READER/inputs/OWNER_RULINGS_FOREVER_FOLLOWUPS.md` (exists) | Not fired. There is no `OnUpdate` and no repeating ticker. The probe's combat-capable writes stay inside the row's own debug-only bound (`P.CAP`, armed by the player). |
| `localization-§1` | 2026-07-31 | issue #3 (closed `state:done`); `BL-04` in `docs/audits/2026-09-07/02_DEVIATIONS.md` (5 hits) | Not fired: `locales/` holds `enUS.lua` and `PostLoad.lua`. |
| `standalone-windows` | 2026-08-06 | issue #5; `BL-28` in `docs/audits/2026-09-07/02_DEVIATIONS.md` (5 hits) | Not fired. One factory (`modules/Browser_Chrome.lua:51`) with its calls only, it uses `NS.Icon("close")` (`:55`), it serves host windows only, and the row exists. |

No row's cited rule has changed so that the recorded behavior is now mandated or permitted outright.

## Issue store (`audit-review-history`)

`gh issue list --state all --limit 200 --json number,title,state,labels` returns **24** issues. Every one carries one `state:` and one `severity:` label, and none has a `[status]` prefix. One is open: **#1** (`state:triaged`). The `state:will-not-do` issues are #4, #6, #7, #8, #9, #10, #15, #5 and #20. #5 and #9 back register rows. The rest decline library adoptions or scope, not a rule, which is the register's own closing sentence. There is no `docs/pending/LEDGER.md`.

## Re-vendor store (`audit-review-history`)

`docs/revendor/` holds 45 bundles, the oldest dated `2026-08-25`. From that horizon the payload walk resolves **80** distinct tags and the bundles record **80**. **Unrecorded: none**, so **`BL-41` is closed.**
