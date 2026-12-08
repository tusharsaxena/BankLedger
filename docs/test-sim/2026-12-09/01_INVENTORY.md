# Test and sim mode re-look, 2026-12-09: 01 Inventory

Bank Ledger, branch `feat/2026-12-09-addon-polish`, HEAD `38c5a37`. Run by
`/dev-copilot:wow-test-sim-mode-data` (Phase 1 and Phase 2a, no focus area). Frozen from the owner's
approval of `03_FIX_LIST.md` on; only a later `04_PLAN.md` ledger moves.

## Inputs read

| Input | Value |
|---|---|
| Standard | Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from `raw.githubusercontent.com` `master`: `STANDARDS.md` and, through its Sections list, `preview-mode`, `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`, `frame-layering`, `compat`, `clients`, `client-quirks`, `forever-quirks`, `events-frames-taint`, `localization`, `savedvariables`, `library-stack`, `testing`, `automated-tests`, `documentation`, `anti-patterns` |
| Vendored LibKa0s | **v1.129.0** (root `CLAUDE.md` provenance line), kit revision 72 |
| Sim API document | `../LibKa0s` at tag `v1.129.0`, `docs/api/Sim/version-7.3.12.5-docs.md`, matching the vendored minors (`Sim.lua` 7, `SimPanel.lua` 12, `SimPanelRender.lua` 5, `SimTimeline.lua` 3). Read: *The host contract (H1–H10)*, *What the library enforces, and what it only documents*, the descriptor table, *Sample characters* |
| Clients | `retail+forever` (`scripts/roster_clients.py BankLedger`) |
| Documented deviations | `docs/ARCHITECTURE.md` → `## Documented deviations`: `performance-§12`, `localization-§1` (English only, recorded), `standalone-windows` (host close factory). None touches a preview or sim surface except `localization-§1`, which ratifies the English-only test and sim strings. |
| Last release answer | None. No `docs/automated-tests/<run>/ANALYSIS.md` carries `## Preview and simulation data`: the last release bundle (1.3.0, `20261009-191733`) predates the rule's commencement (preview-mode, *Kept current at every release*: first release after v2.87.0). The next release owes it. |
| Last deep re-look | None: this is the first `docs/test-sim/` bundle. No deferred carry-overs. |
| Fresh audit | `docs/audits/2026-12-08/` carries no preview-mode finding. |

## 1.1 What the addon draws

Bank Ledger has two windows of its own (the ledger window with its History and Insights tabs, and the
Current Banking Session window), the export modal and copy window, the launcher tooltip and menu, the
library's sim step panel, and no HUD display (`docs/windows.md`). Rows are the matrix's row axis
(`02_COVERAGE.md`); the list below is grouped by surface with the states kept.

### Ledger window, History tab (`modules/Browser.lua`, `modules/LedgerTable.lua`)

- **Amount:** typical; overflow (the virtualized table scrolls); first-run empty
  (`No bank movements recorded yet. Open your bank and move something.`,
  `modules/LedgerTable.lua:863-864`); filtered empty (`No movements match your filters.`).
- **Values:** every store (Character Bank, Warband Bank on Retail, Guild Bank); both directions; item
  and gold rows; a gold amount in the Qty cell (92 px, the one cell `LT.AddMoneyTooltip` exists to
  untruncate, `modules/LedgerTable.lua:620-623`), up to the largest plausible amount; a long item name
  (the flex column); an item with no cached name (`Item <id>`, `modules/LedgerTable.lua:92`);
  quality 0 to 5 and the other qualities (`modules/LedgerTable.lua:458`: artifact, heirloom);
  a guild name on guild rows.
- **Variety:** class icon and class color per character (`modules/LedgerTable.lua:121`), 13 classes
  on Retail and 9 on WoW Forever; cross-realm (`Name-Realm`, Retail); `First Surname` (WoW Forever);
  own character against others (the Character dropdown's Current scope).
- **Interaction states:** hover tooltip of an item row (needs `itemLink`,
  `modules/LedgerTable.lua:612-619`); gold row tooltip; shift-click link and *Link to chat*
  (`modules/LedgerTable.lua:643-647, 978`); the row menu's writing entries disabled on a synthetic
  dataset (`modules/LedgerTable.lua:975-990`); sort by every column; every Group option; search
  suggestions; the saved view (ignored on a synthetic dataset, `modules/Browser_Views.lua:29, 248`);
  date filters across the range.
- **Rendering options:** `settings.rowStripeAlpha`, `rowHoverAlpha` and their `FromSkin` toggles;
  `settings.windowScale` and `settings.alpha` (min, max); `settings.appearance.*` (skin, font,
  texture, outline, ignore panel, ignore fonts); `settings.locked`; `settings.visibility`.
- **Export:** CSV of either tab, with the trailing `wowhead` column built from the row's id and link
  (`modules/Export.lua:57`, `core/Util.lua:127-136`).

### Ledger window, Insights tab (`modules/Insights.lua`, `modules/Insights_Render.lua`, `core/DatabaseStats.lua`)

Headline cards and the charts (hour curve, top items, top zones three ways, per store, per quality,
per type), the GOLD block shown only when the slice holds coin (`modules/Insights.lua:545`), the empty
slice (`modules/Insights.lua:294-324`), a large gold total in a card.

### Current Banking Session window (`modules/SessionWindow.lua`)

Empty (`Nothing has moved yet this session.`, `:633`), typical, overflow (more rows than its default
height), item and gold rows per store (the Warband Bank on Retail only), the simulation strip
(`:484-535`), and the `/bl session` preview (`:199-275`).

### Mode and marker states

Test mode on (amber `TestStrip` docked under the title bar, `modules/Browser.lua:702-765`; the red
`TEST MODE` badge only without the Widgets library, `:721`); a simulation (the cyan strip on both
windows, `modules/Sim.lua:398-413`, and the library's step panel); locked and unlocked; stood down;
combat ending test mode and stopping a simulation (`core/BankLedger.lua:329-341`); every skin the
picker offers; the launcher tooltip's `Test mode:` line (`core/LauncherSetup.lua:250-252, 280`).

### Client

Retail only: the Warband Bank store, its gold and the `warband` scenario
(`C.FEATURE.warbandBank`, `NS.Constants.FEATURE_CLIENTS.warbandBank`); quality 6 and 7 items.
WoW Forever only: the keyring counted as carried (README FAQ; smoke FOREVER-6), a socketed bank bag
recording nothing (scope.md; FOREVER-8), the `First Surname` identity with no realm. Drawn differently
per client: the identity shape, the zones, the Wowhead base URL (`core/Util.lua:116-122`).

### Combat and restriction

Every capture event that can fire in combat returns at the `NS.State.openContext` nil check
(`docs/performance.md`; the `performance-§12` deviation row). No render path receives a value that
Retail combat makes secret: the ledger draws stored rows, and the only secret-capable reads are the
character-name parts, which `core/CompatClient.lua:19-35` never answers or joins when secret. There is
no restriction model (the addon sends nothing).

### Event-driven features (what a scenario step can exercise)

1. A deposit and a withdrawal at the character bank are recorded.
2. A warband deposit whose store half lands late is held, then settles (Retail).
3. Gold put in and taken out at the warband bank (Retail) and the guild bank.
4. A second character withdrawing what the first deposited, stamped with its own name and class.
5. Guild-bank data arriving while the player is away arms nothing (issue #12).
6. A one-sided change (a loot, a repair) records nothing; a held change is dropped at close.
7. The observed variant's link (bonus ids) is kept.
8. Current Banking Session opens with a bank, lists its moves and closes with it.
9. The capture gate: blacklist, whitelist, minimum quality, excluded stores, Track items and Track gold.
10. A key moved from the keyring into the bank is a deposit (WoW Forever).
11. A bag socketed into a WoW Forever bank tab records nothing.
12. A store-to-store move (bank to warband tab) records nothing.
13. The login backfill fills a row recorded before the item was cached.
14. Retention drops rows older than **Keep history for** at login.

## 1.2 Inventory of test and sim data

Discovery ran both commands of the spec over tracked files outside `libs/`, `tests/_kit/` and `docs/`.
Name hits: `core/SimSetup.lua`, `modules/LedgerTable_TestMode.lua`, `modules/Sim.lua`,
`modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, and the suites listed
under F. The switch-and-builder grep added `modules/SessionWindow.lua` (the `PREVIEW_ROWS` data set),
`modules/Browser.lua` (both strips), `core/SkinSetup.lua` (the picker's preview), `modules/Probe.lua`
(`P.SAMPLE_COPPER`, a probe argument, not drawn sample data) and `modules/Diagnostics.lua` (the dump's
test-mode and preview lines, `:63-82, 246`).

### A. Test mode

| Part | Where |
|---|---|
| The one handler | `LT:SetTestMode(on)` `modules/LedgerTable_TestMode.lua:331-354`; `LT:ToggleTestMode` `:357` |
| Surfaces onto it | `/bl test` `settings/Schema.lua:1029-1041`; Master controls `state.testMode` `settings/Schema.lua:507-516`; launcher `isTestMode` `core/LauncherSetup.lua:250-252`; skin picker `enter`/`exit` and the eye `core/SkinSetup.lua:419-466`; the strip's right-click `onEnd` `modules/Browser.lua:763` |
| Refusals | a running simulation, combat, General visibility `modules/LedgerTable_TestMode.lua:300-313` |
| What ends it | combat start `core/BankLedger.lua:333-336`; its own switch; *Reset all settings* `core/Database.lua:424`; not the lock |
| Store | `NS.State.testRecords`, session-only (`core/State.lua:32`); read first by `Database:ActiveLedger` after `simLog` `core/Database.lua:514-521` |
| Surfaces filled | the ledger window, both tabs; export. Never the session window (`modules/SessionWindow.lua:493-494`; smoke LEDG-25) |
| **Data set** | `LT:BuildTestData` `modules/LedgerTable_TestMode.lua:260-268`: a 21-or-more-row coverage seed (`:213-224`), 220 weighted item rows (`:228-237`) and 30 gold rows (`:242-258`), **271 rows**, deterministic (Park-Miller PRNG, seed `0x0BA17ED9`, `:119-126, 262`), per client by `TEST_SEEDS_BY_CLIENT` (`:30-63`) |
| Its item data | 30 names, `TEST_ITEM_NAMES` `:103-112`, one list for both clients; ids are **synthetic**, `190000 + index` (`:203`), and no row carries an `itemLink` |
| Its people | the library's (`testCharName` `:160-167`: `NS.SampleCharacterOf`, else `NS.SampleCrowdCharacterOf(cls, 104)`); guild `Sample Company` `:156` |
| State words | none: `/bl test` takes no argument |

### B. The unlock preview

Not applicable: unlocking only frees the windows to drag (`settings.locked`); the windows show their
real content unlocked. The addon ships an explicit test mode (A).

### C. The simulator

| Part | Where |
|---|---|
| Setup file | `core/SimSetup.lua`, TOC slot straight after `core\CompatClient.lua` with its LOAD-BEARING comment (`BankLedger.toc`); `Sim:NewSeam` `:184`; inert stub without the library `:82-133` |
| Descriptor | `modules/Sim.lua:432-450`: `refusal` (`:104-143`), `gate` (`:214-226`), `prepare` (`:154-165`), `play` (`:171-176`), `deliver` = `NS.Ledger:Dispatch`, `stepDelay` = `Host.DelayAfter` (the `settings.sim.stepDelay` slider raised to a step's `settle`, `:61-87`), `stopText` (`:418-422`), `L` (`STARTED`), `panel` (`:377-393`, no `close` field), no host `verbs` |
| Guarded members | `QueryGuildBankTab` (`core/SimSetup.lua`; `tests/test_sim_seam.lua` "a guarded QueryGuildBankTab never reaches the client") |
| World | `NS.SimWorld.Build` `modules/SimWorld.lua`: main is the real player, alt the library's sample paladin or warrior (`:162-189`), the item pool the player's real bag items, or with fewer than four distinct the **fixed fallback ids `{ 2589, 194863, 171276, 6948 }`, one list for both clients** (`:56, 147-158`); the guild the real one or `Sample Company` (`:193-201`); per-client bank tab sizes (`:42-46`) |
| Drivers | `modules/SimDrivers.lua` (`D.DRIVERS`, `D.EVENTS`) |
| Refusals | stood down, test mode, combat, a real bank open, General visibility (`modules/Sim.lua:104-131`). **Not** an instance, **not** a group: `:101-103` says nothing the engine computes reads them |
| Marker | `Host.MarkerText` `modules/Sim.lua:400-405`: `SIM: <label>. Nothing here is saved. /bl sim stop ends it.`, on both windows' cyan strips |
| Three surfaces | `/bl sim` `settings/Schema.lua:1104-1110`; launcher `toggleSim` `core/LauncherSetup.lua:277`; Master controls `state.sim` (`spec.isSimMode`, `spec.toggleSim`, `settings/Schema.lua:543`) |

Scenario table (`modules/SimScenario.lua:103-109`):

| Scenario | Label | Clients | Steps (kind) | Records |
|---|---|---|---|---|
| `bank` | Personal bank | both | OpenBank, Deposit A ×20, Deposit B (bonus link) ×1, Withdraw C ×5, CloseBank | 3 BANK rows |
| `warband` | Warband transfer | **Retail only**, registered through `NS.Compat.ForClient(FEATURE_CLIENTS.warbandBank)` (`:113-119`) | OpenBank, Deposit A ×20 (lag 1.5 s, settle 3), Money +1,000 g, CloseBank, Switch to alt, OpenBank, Withdraw A ×10, Money −500 g, CloseBank | 4 WARBAND_BANK rows |
| `guild` | Guild bank | both | GuildDataAway, OpenGuild, Withdraw D ×5, Deposit A ×3, Money −200 g, CloseGuild | 3 GUILD_BANK rows |
| `onesided` | One-sided change | both; its warband step Retail only (`:95-98`) | OpenBank, Loot E ×2 (settle 6.5), Spend 25 g, [Deposit A ×5 lag never], CloseBank (holdOK) | 0 rows |

No scenario is listed on a client that lacks it.

### D. One-shot previews and showcases

- **`/bl session`**: `SW:TogglePreview` `modules/SessionWindow.lua:258-275` fills the session window
  from `SW:BuildPreviewSession` (`:218-240`): five item rows from `PREVIEW_ROWS` (`:209-215`; ids
  2589 Linen Cloth, 194863 Serevite Ore, 171276 Spectral Flask, 19019 Thunderfury, 6948 Hearthstone,
  **the same ids on both clients**) and one 123 g 45 s 67 c gold row, all keyed to the real player.
  No `itemLink`. **No marker** while it shows. Refused over a real session.
- **The skin picker's preview**: enters test mode over a hidden ledger window (A).
- No `debug hold`.

### E. Sample people

| Source | People |
|---|---|
| Test mode | `Sim.Sample` protagonists for MAGE, PALADIN, PRIEST, WARRIOR; `Sim.SampleCrowd(client, 64, 104)` for ROGUE, DRUID, SHAMAN and EVOKER (Retail) or WARLOCK (WoW Forever) |
| Simulator | main is the real player; alt `Sim.Sample`'s PALADIN, or WARRIOR when main is a paladin |
| `/bl session` | the real player only |
| Guild | `Sample Company` (data, rules 1 to 5), test mode and the unguilded sim world |

No `Sample…`/`Mock…` person literal outside `tests/` (`tests/test_sample_characters.lua` "no Sample or
Mock name literal lives in the shipped source", falsifiable twin beside it). No real realm, no
real-looking `Name-Realm` pair.

### F. Suites

| Suite | What it asserts | Red if data stopped reaching the renderer? |
|---|---|---|
| `tests/test_testmode_client.lua` (8 cases) | per-client seed rows picked once, Forever classes and zones, every class has a library character, determinism and the pinned byte-identical Retail and Forever datasets | Yes for the builder; the renderer is `test_ledgertable`'s and `test_browser`'s |
| `tests/test_ledgertable.lua` (37 test-mode references) | the one handler, refusals, stop never opens the window, row menu disabled (`:665`) | Yes |
| `tests/test_browser.lua` | the strips per dataset, badge only without Widgets, panes shift, combat ending test mode hides the strip (`:851-898, 1067`) | Yes |
| `tests/test_sample_characters.lua` (12) | rules 1 to 6 for test mode and the sim alt; library-absent degrade; the literal scan and its falsifiable twin | Yes |
| `tests/test_sessionwindow.lua` (`:285-313`) | the preview goes through the real render path; refused over a real session; never pruned; replaced by a real session | Yes |
| `tests/test_skin_picker_preview.lua` (12) | the picker enters and leaves test mode through `LT:SetTestMode` | Yes |
| `tests/test_sim_seam.lua` (12) | 13 wrapped keys, `Unwrapped()` empty (H2), guarded query, the TOC slot, no captured member | Yes |
| `tests/test_sim_session.lua` (24) | refusals and their order, step delay, saved data untouched, stops (real bank, combat, stand-down), purge refused | Yes |
| `tests/test_sim_scenario.lua` (9) | scenario list per client, pure timelines, driver arguments, the gate | Yes |
| `tests/test_sim_e2e.lua` (9) | each scenario end to end headless, Restart, pacing | Yes |
| `tests/test_sim_panel.lua` (26) | the step panel on every start route, idle rows from real items, session-only position | Yes |
| `tests/test_sim_checkbox.lua` (11) | the Master controls *Sim mode* box, launcher pair, repaint | Yes |
| `tests/test_sim_world.lua`, `tests/test_sim_drivers.lua` | the world model and drivers | Yes |
| `tests/test_warband_client.lua`, `tests/test_wowhead_client.lua` | per-client warband absence, the Forever Wowhead base | Yes |

No case asserts that test-mode or preview item ids exist on the client that draws them, or that the
test-mode export's `wowhead` column names the drawn item.

### G. Smoke rows

| Rows | Client | Sign-off |
|---|---|---|
| LEDG-20 to LEDG-27, LEDG-52 to LEDG-58, LEDG-70 (test mode, strips, sample people) | Retail | signed but LEDG-58 (owed) |
| SIM-1 to SIM-17 | Retail | SIM-1 signed 2026-10-23 |
| SESS-1 to SESS-18 (the session window, its preview and the sim strip) | Retail | signed |
| COMBAT-4 (combat ends test mode) | Retail | signed 2026-10-10 |
| DEGRADED rows (the badge as only marker) | Retail | signed |
| FOREVER-3, FOREVER-4, FOREVER-12 | WoW Forever | FOREVER-4 PASS 2026-11-24 |

Three rows no longer match the code: **LEDG-58** and **SIM-1** expect the strip line
`Simulation: Personal bank - nothing here is saved.`, which `a620380` (2026-11-07) changed to
`SIM: Personal bank. Nothing here is saved. /bl sim stop ends it.`; SIM-1 also places the strip
"under the filter bar" and names the panel *Ka0s Bank Ledger - Simulation* (it is
`NS.BRAND_NAME .. " - SIM"`, `modules/Sim.lua:378`). **LEDG-23** expects *Link to chat* available on a
sample row; the entry is enabled only with an `itemLink` (`modules/LedgerTable.lua:978`), which no
sample row carries. FOREVER-4 expects "Bags rows" in the sample; the data set has no bags store.

### H. Docs

README *Usage* (test mode, `/bl session`, the simulator paragraph, which calls the simulation strip
**amber**: it is cyan); `docs/windows.md:122` (strip line, stale as above); `docs/slash-dispatch.md`;
`docs/debug.md`; `docs/testing.md`; `modules/Browser.lua:702-705` header comment (stale strip line).

## 1.4 The client split

| Source | Retail | WoW Forever |
|---|---|---|
| Test mode stores | BANK, WARBAND_BANK, GUILD_BANK; gold at WARBAND_BANK and GUILD_BANK | BANK, GUILD_BANK; gold at GUILD_BANK (`modules/LedgerTable_TestMode.lua:73-80`) |
| Test mode classes | 8 of 13 (no HUNTER, WARLOCK, DEATHKNIGHT, MONK, DEMONHUNTER) | 8 of 9 (no HUNTER) |
| Test mode identity | `Name-Realm` | `First Surname` |
| Test mode zones | Valdrakken 2112, Dornogal 2339, Orgrimmar 85, Stormwind City 84, Silvermoon City 110, Boralus 1161 | the six classic capitals, 1453-1458 |
| Test mode item names | Dragonflight and The War Within names (Serevite Ore, Primal Chaos, Weavercloth, Null Stone, …) and an invented one (*Dragon Isles Herb*); no Midnight content | **the same Retail names**: Serevite Ore, Awakened Fire, Writhebark, Hochenblume, Khaz'gorite Ore, Bismuth, Weavercloth, Null Stone and more do not exist on WoW Forever |
| Test mode item ids | synthetic `190001`-`190030`, drawn by nobody but exported in the `wowhead` column, where they name other items or none | the same synthetic ids, exported against `wowhead.com/forever/item=` |
| `/bl session` ids | all five exist | **194863 (Serevite Ore) and 171276 (Spectral Flask) are Retail-only** (Dragonflight, Shadowlands) |
| Sim fallback pool | all four exist | **194863 and 171276 do not resolve**: with fewer than four distinct bag items, the panel and the recorded rows carry bare ids |
| Scenarios | bank, warband, guild, onesided | bank, guild, onesided (warband absent, not hidden) |
| Scenario steps with a second character | warband#5 Switch | none |

Ids checked against known content: 2589 Linen Cloth, 6948 Hearthstone and 19019 Thunderfury exist on
both clients; 194863 and 171276 are Retail expansion items. The addon has no seed data and no
`docs/validate-seeds.md`; the Retail ids 190001-190030 and Retail map id 110 against the 12.1.5 client
cannot be checked offline and are owed as a smoke read (`03_FIX_LIST.md`).

## 1.5 Secret values and combat

| Surface | Renders in combat | Secret values | Headless coverage |
|---|---|---|---|
| Ledger window | yes, if open | none reach it: stored rows only | n/a |
| Session window | only with a bank open | none: bag and bank counts, out of combat | n/a |
| Character names | at a capture | the name parts can be secret on Retail; never answered or joined (`core/CompatClient.lua:19-35`) | `tests/test_compat_client.lua` uses the kit's secret simulator |

Combat transitions: test mode ending on combat start (`tests/test_browser.lua:884`, smoke COMBAT-4);
test mode refused in combat (`tests/test_debug_coverage.lua`, `tests/test_skin_picker_preview.lua` "in combat the enter is refused", COMBAT-4); a simulation refused in combat
and stopped by it (`tests/test_sim_session.lua`, SIM-2, SIM-6). No scenario step simulates
`PlayerInCombat`: the engine reads no combat state beyond the stop. No restriction model.

## 1.7 Baseline

Run once, output in the session scratchpad, before any change:

| Gate | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 136 files |
| `ka0s-bounded lua tests/run.lua` (Retail) | 1901 passed, 0 failed, 3 skipped, 1904 total |
| `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 1878 passed, 0 failed, 26 skipped, 1904 total |

Green on both clients; the README badge (1901/1901) matches.
