# Review findings: Ka0s Bank Ledger, 2026-12-08

**Verdict: minor issues.** No Critical findings. There are two High functional bugs. One is in the capture engine's settle logic, and the other is in the combat edge of the General visibility rule. Both were reproduced headless in scratch. Neither blocks a session on the default configuration, but the first silently drops ledger rows in an ordinary bank visit.

**Resolved scope:** the whole repository (`all`), at `48eb1dc` on `feat/2026-12-08-collection-sweep` with a clean tree. Vendored `libs/` and `tests/_kit/` were reviewed only where the addon's own seams and descriptors touch them.

Standards cross-check: the standard is v2.127.0, read from the sibling checkout `../WowAddonStandards` at `969d90b`. That checkout's tree is clean and its `HEAD` equals `git ls-remote origin refs/heads/master`.

## Measurement run (re-run from scratch today, output in a scratch path, nothing written to the repo)

Note: `ka0s-bounded` below means `~/.claude/dev-copilot/bin/ka0s-bounded`. The Lua interpreter was `lua5.1`.

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: `0 warnings / 0 errors in 136 files` | `ka0s-bounded luacheck .` |
| Headless suite, Retail | **pass**: `1880 passed, 0 failed, 3 skipped, 1883 total` | `ka0s-bounded lua5.1 tests/run.lua` |
| Headless suite, WoW Forever | **pass**: `1859 passed, 0 failed, 24 skipped, 1883 total` | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` |
| Fresh `--list` inventory | **matches** the committed `docs/test-cases.md` byte for byte, once the runner's one `ka0s-bounded: all 7 slot(s) are in use…` queue line is removed. Total 1880, Skipped 3. The Forever `--list` reads Total 1859, Skipped 24. The committed inventory is the Retail one. | `ka0s-bounded lua5.1 tests/run.lua --list > <scratch>` (and with `KA0S_KIT_CLIENT=forever`) |
| README `[tests]` badge | **matches**: `Tests-1880%2F1880_passing` | read |
| Offline perf runner | **not applicable**: there is no `tests/perf.lua`, under the ratified `performance-§12` exemption (the `docs/ARCHITECTURE.md` register row). The exemption's sweep (`docs/performance.md:39`) was re-run and every hit it prints is a row in that page's table. | `grep -rn 'RegisterEvent\|SetScript("OnUpdate"\|C_Timer' core modules settings defaults locales BankLedger.toc` |
| Complexity (sighted, kit revision 68) | **pass**: 0 warnings, max CCN 15, 5540 funcs, 34842 NLOC, avg CCN 2.1. The run named no blind files and no crashed files. | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: there is no root `Makefile` | n/a |
| Vendor sync, `libs/LibKa0s/` vs LibKa0s `v1.124.1` | **clean.** The `diff -rq` against `git -C ../LibKa0s archive v1.124.1 LibKa0s` prints 209 lines. 208 are icons pruned to the `CLAUDE.md` icon declaration, and 1 is `media/sounds/callout`, pruned because there is no sounds line. No file differs. | `diff -rq <scratch>/lk/LibKa0s libs/LibKa0s` |
| Vendor sync, `tests/_kit/` vs `testkit/` at `v1.124.1` | **clean**: no output | `diff -rq <scratch>/lk/testkit tests/_kit` |
| Cross-addon, class 1 (slash tokens) | **clean**: 40 roots across 21 roster addons, no duplicate, 0 raw `SLASH_*` assignments in TOC-loaded source | the two loops in the review brief, run from `../` (`$@` derived from `WowAddonStandards/standards/ADDONS.md`, `$# = 21`) |
| Cross-addon, class 2 (vendored minors) | **split, two lines.** 19 consumers print the `v1.124.1` line. LootHistory (provenance `v1.128.0`) and TradeCraft (provenance `v1.127.0`) print `Feed:5 ForeverDB:5` plus `Recipes:1`. See F-007. | the class-2 loop |
| Cross-addon, class 3 (payload bytes) | Reference addon: BankLedger, with `-x icons -x sounds`. Only LootHistory and TradeCraft differ, and each differing file carries a bumped per-file minor. For example, `DebugLogDiagnostics.lua` has `local DIAG_MINOR = 15` here against `16` there, and `WidgetsHeader.lua` has `local HEADER_MINOR = 3` against `4`. This is not an in-place edit. | `diff -rq -x icons -x sounds BankLedger/libs/LibKa0s <addon>/libs/LibKa0s` |
| Cross-addon, class 4 (`## Interface:`) | **clean**: one Retail slot value (`120105`) and one Forever slot value (`16001`). BankLedger reads `120105, 16001`, which matches its `Retail · Forever` roster value. | the class-4 loop |
| Library baseline at `v1.124.1` | 29 majors (`tests/majors.lua`), `Kit.VERSION = 68`, 6390 payload files at the tag, and 207 files in BankLedger's pruned copy. The library's newest tag is `v1.128.0`. | `git -C LibKa0s …` rows from the brief |

**Committed artifacts that disagree with the fresh run:**

- `docs/automated-tests/RESULTS.md`: the newest row, `20261104-042200` at `43d690d`, reads Tests `1653/1/1654`, 30413 NLOC and 4894 funcs. The fresh run reads `1880/3/1883`, 34842 NLOC and 5540 funcs. The runner itself says *"newest bundle 20261104-042200 measured 43d690d, 115 commit(s) behind HEAD"*. That record is stale, but stale is not non-compliant: regenerating it belongs to the next release (`automated-tests-§3`), and no finding is raised for it.
- `docs/test-cases.md`, the README badge and `docs/performance.md`'s sweep all agree with today's run.

## Conventions detected (sweep)

- **Printer:** `local print = NS.Print`, a secret-safe printer that adds the `[BL]` prefix (`core/CoreSetup.lua`). `core/BankLedger.lua:13` reclaims it from AceConsole's embed. No bare `print(` bypasses it: every hit in authored source sits in a file that rebinds `print` to `NS.Print`.
- **Dispatcher:** `NS.COMMANDS` in `settings/Schema.lua:970-1101`, consumed by LibKa0s-Slash. **Single write seam:** `Schema:Set`. **Schema:** flat rows in `settings/Schema.lua`.
- **LibKa0s adoption:** one setup file per adopted major, for Core, DebugLog, Lifecycle, Media, Env, Item, Pool, Launcher, Skin, Options and Sim (the `core/*Setup.lua` and `settings/OptionsSetup.lua` files). Degradation stubs are pinned by `tests/test_surface_parity.lua`. Kit revision 68 is at `tests/_kit/`.
- **Lifecycle:** one latch with `disabled` and `perf` holds (`core/LifecycleSetup.lua`) over one teardown body, `NS.StandDown` (`core/BankLedger.lua:268-286`).
- **Evidence:** `tests/run.lua` with suites derived from the TOC and XML, the generated `docs/test-cases.md`, and `docs/automated-tests/` bundles. There is no perf harness, by ratified exemption.
- **Line endings:** `.gitattributes` carries the client-bound CRLF pin, the `*.sh`/`*.py` LF carve-outs and the binary markings. `git ls-files --eol` shows 782 `i/lf w/crlf`, 90 binary and 1 `i/lf w/lf` (the `.sh`). This is an observation only, and the kit's `test_eol` is green.
- **Localization:** English only, ratified as a `localization-§1` deviation row. No locale findings are raised.

## High

### F-001: A movement completing in the same visit as another's lagged half wipes the held half, and that row is never recorded `[correctness]`

- **Where:** `modules/Ledger.lua:567-573`, in `settleBaseline`:
  - line 568: `if found > 0 or not L.SnapshotsDiffer(before, after) then`
  - line 571: `NS.State.lastSnapshot = after`
- **Problem:** The held-baseline rule is all-or-nothing. As soon as any store finds one complete movement (`found > 0`), the whole `after` snapshot becomes the new baseline. That includes the bag half of a different item whose store half has not landed yet. When that store half arrives, the diff sees `store +N, bags 0`, and `itemMove` (`modules/Ledger.lua:127-135`) rejects it as one-sided.
- **Impact:** The deposit or withdrawal is permanently missing from the ledger, with no trace line except a hold that never settles. The same applies to a lagged gold half (`moneyMove`, `:146-157`) when an item movement completes in between. This is the failure the hold was written to end (`docs/data-flow.md:144-146`), and it is still present whenever two transactions overlap.
- **Reachability:** Any Retail player who moves two or more different stacks into or out of the Warband Bank, or the character bank, in quick succession while the server round-trip lags one store half by more than the 0.35 s debounce. The repo documents this lag as "over a second" for warband tabs, `docs/data-flow.md:142-143`.
- **Evidence (measured):** A scratch copy of the tree had one added case, never committed. Its steps:
  1. Open `BANK_FRAME` with item A (`171276` ×9) and item B (`2589` ×5) in the bags.
  2. Drop A from the bags and reconcile.
  3. Move B bags→warband in one pass and reconcile.
  4. Land A in warband and reconcile.

  It printed `REPRO recorded rows: 1 (expected 2)`.
- **Coverage:** `tests/test_ledger_settling.lua:317` (*"a movement whose halves are SECONDS apart is still recorded"*) and `:451` cover only an isolated lagged half. No case overlaps a lagged half with a second, complete movement, so the inventory's settle coverage does not reach this path.
- **Fix direction:** Advance the baseline per item id (and per money pair) rather than wholesale. A balanced id takes `after`, and an id with an unbalanced delta keeps its `before` counts while `_settleSince` runs. Keep the timeout re-anchor and the "a refused movement settles" rule (BL-11) unchanged.

### F-002: The General visibility rule's combat edge reads `InCombatLockdown()` inside `PLAYER_REGEN_DISABLED`, so both combat modes act on the out-of-combat answer at the pull `[correctness]` `[taint]`-adjacent `[ux]`

- **Where:**
  - `core/Util.lua:341`: `local inCombat = (InCombatLockdown and InCombatLockdown()) and true or false`
  - reached synchronously from `core/BankLedger.lua:335` (`local hid, shown = NS.Util.ApplyVisibility()`) in `addon:OnCombatChanged`
  - that handler is registered for `PLAYER_REGEN_DISABLED` and `PLAYER_REGEN_ENABLED` at `core/BankLedger.lua:140-141`
- **Problem:** `PLAYER_REGEN_DISABLED` fires before lockdown begins, so `InCombatLockdown()` reads false inside its handler. events-frames-taint-§2, *The combat-start edge*, says: *"A combat-start handler that decides what to draw by asking `InCombatLockdown()` draws the out-of-combat state at the one moment it was called to change it"*.
- **Impact:**
  - **Only out of combat:** at the pull the ledger and session windows are judged still allowed, so they stay up for the whole fight. This is exactly what the comment at `core/BankLedger.lua:137-139` says these registrations exist to prevent.
  - **Only in combat:** windows the rule took are never put back on the pull. They reappear only on some later settings change made in combat.
  - The `PLAYER_REGEN_ENABLED` half is correct, because lockdown has ended by then.
- **Reachability:** Any player who sets Settings → General → Master controls → Visibility to *Only in combat* or *Only out of combat* (not the default `always`), on every pull.
- **Evidence (measured):** A scratch case, never committed, had `InCombatLockdown` returning false as the client does, then fired `OnCombatChanged("PLAYER_REGEN_DISABLED")`. It printed `outOfCombat window shown after the pull: true (expected false)` and `inCombat window re-shown on the pull: false (expected true)`.
- **Fix direction:** Take the answer from the event and pass it explicitly. `OnCombatChanged` already computes `entering`, and `ApplyVisibility(inCombat)` / `VisibilityAllows(inCombat)` would carry it through. Alternatively, read `UnitAffectingCombat("player")` for this display gate, as events-frames-taint-§2 allows. See F-003 for the tests that hid this.

## Medium

### F-003: The combat-edge cases model the client wrongly: they hold `InCombatLockdown()` true while firing `PLAYER_REGEN_DISABLED`, so they pass against F-002 `[tests]`

- **Where:**
  - `tests/test_util.lua:423` (*"ApplyVisibility hides only open windows and re-shows exactly those on the way back"*): it sets `local inCombat = true` and `mocks.InCombatLockdown = function() return inCombat end` (`:429-430`) to stand for "entering combat".
  - `tests/test_debug_coverage.lua:145`: it wraps `NS.addon:OnCombatChanged("PLAYER_REGEN_DISABLED")` in `withCombat(true, …)` (`:83-85`, `:150-152`).
- **Problem:** The pull is modeled as "lockdown already true". The client answers false at that moment (events-frames-taint-§2). Every case in this area therefore exercises a timing the client never produces. This is the `testing-§12` class: the cases go green and count toward the 1880 while covering none of the path F-002 breaks.
- **Impact:** The suite claims combat-edge coverage, and a High defect sits under it. A future fix has no case to turn green.
- **Reachability:** Only the test inventory. The shipped defect is F-002.
- **Fix direction:** Model the edge as the client does: lockdown false inside the `PLAYER_REGEN_DISABLED` handler, false inside `PLAYER_REGEN_ENABLED`. Assert the window states through `addon:OnCombatChanged(event)` rather than by flipping the mock around a bare `ApplyVisibility()`. Add `-- red under:` lines naming the `InCombatLockdown`-read regression. This makes the cases falsifiable. It does not weaken them.

## Low

### F-004: The History row context menu is not clamped to the screen `[frame-layering]`

- **Where:** `modules/LedgerTable.lua:922` (`rowMenu = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")`). It is anchored `TOPLEFT` to the row's `BOTTOMLEFT` (`:1030`) and shown with `m:RegisterEvent("GLOBAL_MOUSE_DOWN")` (`:1032`). There is no `SetClampedToScreen(true)`.
- **Problem:** frame-layering-§4 requires a transient popup to be clamped as its opener is, and the ledger window is clamped (`modules/Browser.lua:996`). The menu's other obligations are met: `FULLSCREEN_DIALOG` strata via `C.LAYERS.STRATA.POPUP`, `GLOBAL_MOUSE_DOWN` dismissal, and closing on the opener's `OnHide` (`modules/Browser.lua:1132`).
- **Impact:** A right-click on a row near the bottom of a ledger window parked at the screen's bottom edge opens a 4-row menu that runs off-screen. Its last entry, *Delete*, can be unreachable.
- **Reachability:** Any player who parks the ledger window low and right-clicks one of its bottom rows.

### F-005: `docs/data-flow.md` says one link per id is "exact for gear", contradicting the Known Limitations entry that says it is not `[docs]`

- **Where:** `docs/data-flow.md:47-48`: *"one id resolves to one link per snapshot, which is exact for gear (it does not stack)"*. It contradicts `docs/ARCHITECTURE.md:803-805`: *"Two variants of one itemID in a single snapshot resolve to the same link"*.
- **Impact:** Gear does not stack, but two copies of one itemID across the bags and an open store (an upgraded and a base copy, for example) do coexist. `L:Snapshot` (`modules/Ledger.lua:281-303`) scans the stores before the bags and keeps the first link seen. A reader of the data-flow page is told the recorded link is exact when it is not.
- **Reachability:** A doc. It has no runtime effect, and the behavior itself is a documented limitation.

### F-006: Deleting a row repaints the History table twice `[perf]`

- **Where:** `modules/LedgerTable.lua:983-984`: `NS.Database:Delete(function(r) return r == entry end)   -- fires LedgerChanged`, then `LT:Refresh()`.
- **Problem:** `Database:Delete` already fires `LedgerChanged`. `B:OnLedgerChanged` (`modules/Browser.lua`) calls `NS.LedgerTable:Refresh()` while History is the visible tab, which it always is when a row menu is open. The explicit `LT:Refresh()` is a second full regroup and repaint of the same data.
- **Reachability:** Any player who deletes a row from the History context menu, once per delete. It is cheap but wasted work.

### F-007: The collection is mid re-vendor. BankLedger's `v1.124.1` payload is shadowed by LootHistory's and TradeCraft's newer per-file minors whenever they share a session `[cross-addon]`

- **Where:** the class-2 and class-3 measurements above. The repositories involved are **BankLedger** (`v1.124.1`), **LootHistory** (`v1.128.0`) and **TradeCraft** (`v1.127.0`). BankLedger's provenance is `CLAUDE.md`: *"Bundles [LibKa0s](…) v1.124.1 (MIT)."*
- **Problem:** LibStub admits the highest minor whatever the load order. In a shared session, BankLedger therefore runs `Feed` 5, `ForeverDB` 5, `DebugLogDiagnostics` 16 and `WidgetsHeader` 4, none of which its own suite tested. The bytes are legitimately versioned and no copy was edited in place, so the hazard is latent and properly ordered rather than live.
- **Reachability:** Any player running BankLedger together with Ka0s Loot History or Ka0s TradeCraft. The newer minors win regardless of alphabetical order. The visible surfaces are BankLedger's diagnostics report header and its title-bar marks.
- **Fix direction:** Re-vendor BankLedger to the sweep's target tag as its own commit (`/dev-copilot:wow-revendor-libka0s`). The current branch, `feat/2026-12-08-collection-sweep`, is that sweep. Never edit `libs/` in place.

### F-008: Adoption declines are recorded only as GitHub issue numbers. No in-repo page collects what was declined and why `[docs]`

- **Where:** `docs/ARCHITECTURE.md:888-889`: *"the `state:will-not-do` issues #4, #6, #7, #8, #10, #15 and #20 decline library adoptions or scope"*. The rationale for each decline lives off-repo in those issues.
- **Problem:** The owner's current direction for this sweep is not to file issues for adoption declines and to collate them in documentation for later review. This repo's existing declines have no such page: a reader has to open seven issues to learn what the addon declined.
- **Impact:** Reviewing the collection's declines means a web round-trip per decline. A decline whose reason has expired has no in-repo place to be noticed.
- **Reachability:** Maintainers only. This has no runtime effect.
- **Fix direction:** A decline register is a documentation matter. Keep it within documentation-§3's map, for example as a Tier 3 page listed in `## Documentation map`, and do not turn declines into `## Documented deviations` rows: the register itself says these are not departures from the standard.

## Upstream

None. No defect was found in `libs/` or `tests/_kit/`. F-007 is a sweep-timing split resolved by this repo's own re-vendor, not a library defect.

## Checked and clean (not findings)

- Stand-down completeness. `NS.StandDown` cancels every AceTimer and each module's remembered handle, unregisters the addon object's events, disarms the probe, drops the capture context before the bus targets, and hides windows at the source (`core/Util.lua:336`). `tests/test_disabled.lua` asserts on the registration set and on `__fireUnconditional`, and carries `-- red under:` comments.
- The `GuildBankFrame` `HookScript` pair is the sanctioned, un-hookable gate (`modules/Ledger.lua:848-855`). Each body checks `IsStoodDown` first, and `_guildHooked` survives the latch to prevent double hooks.
- Event registration goes through `NS.RegisterEventSafely` per event. No `OnUpdate` handler and no repeating ticker exist. The only `C_Timer.After` calls are the Item stub's one-shot (`core/ItemSetup.lua:87`, no caller passes a callback) and the owner-ruled skin-notice retry (`core/SkinSetup.lua:583-588`, `docs/performance.md` ruling of 2026-11-06).
- No deprecated globals are called: item and container reads go through `C_Item` / `C_Container`. `GetBuildInfo` appears only in the probe's recorder (`modules/Probe.lua:224`). No `WOW_PROJECT_*` constant is read outside `core/CompatClient.lua`.
- Strata and levels: no literal `SetFrameStrata("…")` and no numeric `SetFrameLevel(n)` in authored source. `C.LAYERS` exists (`core/Constants.lua:190-199`).
- Secret-value handling: the addon reads container, money and guild facts, none of which are secret. The probe stringifies its event arguments through `NS.SafeToString` (`modules/Probe.lua`, `onEvent`).
- Files over 1000 lines (`layout-§1`'s on-notice band), measured with `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000'`, scoped to authored Lua with `tests/` included:
  - source: `modules/Browser.lua` 1240, `modules/Ledger.lua` 1113, `settings/Schema.lua` 1102, `modules/LedgerTable.lua` 1052
  - tests: `tests/test_browser.lua` 1112, `tests/test_profiles.lua` 1098, `tests/test_schema.lua` 1065, `tests/test_ledger.lua` 1045, `tests/test_panel_filters.lua` 1018

  None is over 1500. The previous review's F-002 (`Browser.lua` at 1427) has been resolved by the peels.
