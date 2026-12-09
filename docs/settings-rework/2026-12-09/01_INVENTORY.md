# Settings rework 2026-12-09 — inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework`, run read-only against `feat/2026-12-09-addon-polish`
at `db862ac` (LibKa0s v1.129.0 vendored). Checked against the **Ka0s WoW Addon Standard v2.128.0
(2026-12-08)**. The standard was fetched from `tusharsaxena/WowAddonStandards` master: `STANDARDS.md`,
then `options-ui`, `skinning`, `preview-mode`, `launcher`, `savedvariables`, `localization`,
`testing`, `documentation` and `anti-patterns`, reached through its Sections list.

This is the first settings-rework bundle in this repo. There is no earlier `docs/settings-rework/`
bundle to build on. The newest audit (`docs/audits/2026-12-08/02_DEVIATIONS.md`) files no
`options-ui` finding. The deviation register (`docs/ARCHITECTURE.md` → `## Documented deviations`)
holds three rows: `performance-§12`, `localization-§1` and `standalone-windows`. None of them touches
the panel layout.

## The panel today

| Page | Registered by | Tabs, in strip order |
|---|---|---|
| Landing (parent) | the library, body `O.BuildLandingPage` (`settings/Panel.lua:551`) | none (options-ui-§13 exemption) |
| General | `O.RegisterOptionsPage("general", …)` (`settings/Panel.lua:751`) | Master controls · Capture · Filters · Interface · History · Skin · Keybindings |
| Profiles | `O.RegisterOptionsPage("profiles", …)` (`settings/Panel.lua:807`), AceDBOptions | none (options-ui-§13 exemption) |

Two sub-pages, plus the landing page, against options-ui-§4's threshold of five. Seven tab labels
on General, against options-ui-§13's ceiling of eight.

## 1.1 The row inventory

Every row is on the `general` page: `rowsForPage` answers `NS.Schema:PageRows()` for `general` and `{}`
for anything else (`settings/OptionsSetup.lua:73`). No row carries a `page` field. *Read by* lists the
files outside `settings/Schema.lua` that read the path.

### Master controls (composed: `O.MasterControls`, spliced at the head by `S:ComposeMaster`, `settings/Schema.lua:530`)

| Path | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|
| `settings.enabled` | Master controls | — | bool | write-through (`S.WRITE_THROUGH`) | `core/LifecycleSetup.lua`, `settings/Slash.lua`, `modules/Diagnostics.lua` | the whole addon (stand-down latch) |
| `settings.visibility` | Master controls | — | string (dropdown) | — | `core/Util.lua` and every window's Show | both windows' visibility |
| `settings.windowScale` (leaf `scale`) | Master controls | — | number | — | `core/Util.lua` (`ApplyMasterFrame`) | ledger, session and export windows |
| `settings.alpha` | Master controls | — | number | `min` narrowed by the host | `core/Util.lua` | the windows' opacity |
| `settings.locked` | Master controls | — | bool | write-through | `core/Util.lua`, `core/LauncherSetup.lua`, `modules/Browser_Chrome.lua`, `settings/Slash.lua` | the windows' drag lock |
| `state.debugConsole` | Master controls | — | bool | session-only | `core/DebugLogSetup.lua` | the debug console window |
| `minimap.shown` | Master controls | — | bool | own get/set, account-wide, reset-exempt | `core/LauncherSetup.lua` | the minimap button |
| `state.testMode` | Master controls | — | bool | session-only | `modules/LedgerTable_TestMode.lua`, `core/LauncherSetup.lua` | the ledger window (sample ledger) |
| `state.sim` | Master controls | — | bool | session-only, the composer's get/set | `core/SimSetup.lua`, `modules/Sim.lua` | the simulator panel and session |
| (button pair) Reset position · Reset all settings | Master controls | — | act | the `masterTail` afterGroup hook | `core/Util.lua`, `settings/Slash.lua` | window positions; the active profile |

### Hand-declared rows (`S.Schema`, `settings/Schema.lua:44-258`)

| Path | Line | Tab | Subsection | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|
| `settings.trackItems` | 45 | Capture | **none** | bool | — | `modules/Ledger.lua`, `modules/Diagnostics.lua` | a decision: whether item moves become rows |
| `settings.qualityThreshold` | 60 | Capture | **none** | number (dropdown) | — | `modules/Ledger.lua`, `modules/Diagnostics.lua` | a decision: the item quality gate |
| `settings.trackMoney` | 52 | Capture | **none** | bool | — | `modules/Ledger.lua`, `modules/Diagnostics.lua` | a decision: whether gold moves become rows |
| `settings.excludedStores` | 78 | Capture | Banks to record | table | `skipRender`, `wide`, `invert`; drawn by `renderStoreGrid` (Capture afterGroup) | `modules/Ledger.lua`, `settings/Slash.lua`, `modules/Diagnostics.lua` | a decision: which stores are captured |
| (renderer-only) Filters | `S.BespokeRows`, 577 | Filters | — | IdList | `skipRender`, no path, drawn by `buildFiltersTab` (Filters afterGroup) | `modules/Filters.lua` (the lists' one writer), `modules/Ledger.lua` | a decision: per-item exceptions to Capture |
| `settings.showSessionWindow` | 97 | Interface | Windows | bool | `solo` | `modules/SessionWindow.lua` | the session window |
| `settings.rowStripeAlpha` | 118 | Interface | Windows | number | `disabledIf` its companion, `skinValue` | `core/Util.lua` | both windows' tables |
| `settings.rowHoverAlpha` | 127 | Interface | Windows | number | `disabledIf` its companion, `skinValue` | `core/Util.lua` | both windows' tables |
| `settings.rowStripeAlphaFromSkin` | 136 | Interface | Windows | bool | — | `core/Util.lua` | both windows' tables |
| `settings.rowHoverAlphaFromSkin` | 143 | Interface | Windows | bool | — | `core/Util.lua` | both windows' tables |
| `settings.sim.stepDelay` | 156 | Interface | Simulator | number | `validate` | `modules/Sim.lua`, `modules/SimScenario.lua` | the simulator's pace |
| `settings.retentionDays` | 179 | History | — | number (dropdown) | own get/set, account-wide, reset-exempt | `core/Database.lua`, `modules/Diagnostics.lua` | a data source: the shared ledger's lifetime |
| (bespoke) storage read-out and **Purge history…** | `renderStorage`, `settings/Panel.lua` | History | — | act | the History afterGroup hook | `core/Database.lua` | the shared ledger |
| `settings.appearance.source` | 210 | Appearance (drawn as **Skin**) | — | string | `skipRender` | `core/SkinSetup.lua` | every window and panel |
| `settings.appearance.skin` | 215 | Appearance | — | string | `skipRender` | `core/SkinSetup.lua` | every window and panel |
| `settings.appearance.ignorePanel` | 221 | Appearance | — | bool | `skipRender` | `core/SkinSetup.lua` | the settings panel's skin |
| `settings.appearance.ignoreFonts` | 226 | Appearance | — | bool | `skipRender` | `core/SkinSetup.lua` | every font |
| `settings.appearance.font` | 234 | Appearance | — | string | `skipRender` | `core/SkinSetup.lua` | every font |
| `settings.appearance.texture` | 239 | Appearance | — | string | `skipRender` | `core/SkinSetup.lua` | every bar texture |
| `settings.appearance.outline` | 247 | Appearance | — | string | `skipRender` | `core/SkinSetup.lua` | text outline |
| `settings.appearance.pickerSeen` | 254 | Appearance | — | bool | `skipRender`, drawn by nothing | `core/SkinSetup.lua` | the first-run picker's memory |

The page draws Capture in `S.CAPTURE_PAGE_ORDER` (`settings/Schema.lua:585`): *Record items* ·
*Minimum quality* on line 1, *Record gold* alone on line 2, then the grid. `S.Schema` keeps its own
order for `/bl list`.

### Library drop-ins

- **Master controls**: `O.MasterControls` takes the label, tooltip, order and button pair from the
  library. The host supplies `keys`, `notes` (`locked`, `testMode`, `simMode`), paths and reactions
  (`S.MASTER_SPEC`, `S.MASTER_DECOR`). Group `Master controls`, page `general`.
- **Skin**: `O.AppearanceTab` (`settings/Panel.lua:790`). The tab label `Skin` and every word on it
  come from the library (`libs/LibKa0s/OptionsAppearance.lua:116`, `TAB_LABEL = "Skin"`). It is keyed
  `Appearance` and defaults to `before = "Keybindings"` (`OptionsAppearance.lua:854-858`). It takes the
  `Appearance` group's place.
- **Keybindings**: `O.KeybindingsTab({ bindings = NS.BINDINGS })` (`settings/Panel.lua:793`). It has
  no `before` and no `intro`, so it is the last tab and shows only the library's fixed intro.
- **Filters sub-strip**: `O.SubTabStrip` and `O.IdList`. The host owns the sub-tab state (`ctx.activeSubTab`).

### Host tabs and hooks

- `opts.tabs` = `{ Skin (Appearance), Keybindings }`.
- `afterGroup` (`GENERAL_AFTER_TAB`, `settings/Panel.lua:225`): `Master controls` → `S.masterTail`
  (the reset pair); `Capture` → `renderStoreGrid`; `History` → `renderStorage`; `Filters` →
  `buildFiltersTab`.
- `afterSubgroup`: none. `beforeGroup`: none. `beforeClear`: none.
- Defaults: page-wide. The tooltip is `O.ResetAllTooltip(O.KEYBINDS_UNCHANGED)` (`settings/Panel.lua:761`),
  and the button runs the confirm-gated global reset (`P:RestoreDefaults`).
- Registration: the General builder returns nil only when `Settings.RegisterCanvasLayoutSubcategory`
  is absent. No optional library gates it. Profiles registers only while `NS.ProfilesPage` exists.

### Duplicates

None. Each control is drawn once. The header Defaults button, *Reset all settings* and `/bl resetall`
are one act by options-ui-§12, not duplicates. The Interface tab's old *Hide minimap button* row was
retired in favor of the composed *Minimap button* row, as `S.MASTER_SPEC`'s comment records.

### Location strings

| Where | Text | Form |
|---|---|---|
| `settings/Schema.lua:63` (Minimum quality tooltip) | `Items on General > Filters > Whitelist are always recorded.` | options-ui-§21 form; the last step is a sub-tab |
| `settings/Panel.lua:450` (Whitelist blurb) | `Always recorded, even below your Minimum quality (Capture).` | **not** the options-ui-§21 form: `(Capture)` instead of `(General > Capture)` |
| `modules/LedgerTable.lua:969` (row-menu chat route) | `— manage it in Settings > General > Filters > <list>` | ASCII ` > `; leads with `Settings` |

`locales/enUS.lua` carries no location string. The addon is English-only by its `localization-§1` row.

## 1.2 The renderer's rules, read from the vendored library

- **Tab order.** `partition` (`libs/LibKa0s/OptionsTabbed.lua:45-56`) buckets rows by `group` in
  declaration order across every row `rowsForPage` returns. `collectTabs` (`:93-117`) draws one tab per
  group, then the host tabs. A host tab keyed by a group takes that group's place. Any other host tab
  goes before its `before`, or last. The first tab is therefore whatever `S:ComposeMaster` spliced at
  the head (`NS.SchemaRuntime.AddRows(rows, 1)`), and `S:PageRows` puts Filters straight after Capture.
  TOC order (`Schema.lua` → `Slash.lua` → `OptionsSetup.lua` → `Panel.lua`) only matters for when the
  splice happens.
- **Subsection headings.** `startSubgroup` (`libs/LibKa0s/OptionsFlow.lua:107-112`) draws a heading
  whenever `row.subgroup` is set and differs from `ctx.lastSubgroup`. That is per contiguous run, so
  a subgroup that comes back after another draws its heading twice. It runs for a `skipRender` row
  too, which is how *Banks to record* heads the host-drawn grid.
- **Rows with no subgroup.** `startSubgroup` returns early on a nil `subgroup`. No heading is drawn,
  and `ctx.lastSubgroup` keeps its value, which a group boundary resets (`startGroup`, `:91`). So any
  row before a tab's first subgroup sits unheaded.
- **Hooks.** `endSubgroup` (`:181-193`) fires `afterSubgroup[name]` after a subgroup's last row,
  before `endGroup`. `endGroup` (`:165-171`) fires `afterGroup[group]` once per render on the group's
  last row, `skipRender` rows included, because both run after the `skipRender` branch. That is why
  the Capture grid (a `skipRender` last row) and the Filters body still fire.
- **Host tabs.** Placed by `placeTab` (`OptionsTabbed.lua:83-88`) before `before`, else last.
  Skin → before Keybindings, and Keybindings → last.

## 1.3 Diagnosis

| # | Pattern | Evidence | Verdict |
|---|---|---|---|
| D1 | **A tab with more than one subject leaves its first block unheaded** | Capture holds two subjects: *what kinds are recorded* (Record items, Minimum quality, Record gold) and *which banks* (the grid). Only the second carries a `subgroup` (`settings/Schema.lua:45`, `:52`, `:60` have none; `:78` has `Banks to record`). The renderer draws nothing over a row with no subgroup (1.2), so three setting rows sit above the first heading. options-ui-§7 allows exactly one unheaded setting row, a leading master switch (U-05b), and none of the three switches the tab off. Ka0s Loot History's Capture tab, which this one converged with, heads every row (`Ledger`, `Loot`). | **Fix** (MUST, options-ui-§7) |
| D2 | **A dependent row does not say what it needs** | *Minimum quality* does nothing unless *Record items* is on. Its tooltip (`settings/Schema.lua:61-63`) does not say so. | **Fix** (SHOULD, options-ui-§21 *Dependent rows*) |
| D3 | **A location string not in the house form** | The Whitelist blurb names its parent tab as `(Capture)` (`settings/Panel.lua:450`), where options-ui-§21 asks for `<Page> > <Tab>`. | **Fix** (MUST, options-ui-§21 *Location strings*) |
| D4 | One decision's inputs on two tabs | "Why was this item recorded?" reads Capture (kinds, quality, banks) and Filters (the per-item exceptions). Both tabs are on one page, side by side (S:PageRows puts Filters straight after Capture), and each one's words point at the other (D2 and D3 keep that true). | **Keep**: one page, adjacent tabs. A merged tab would bury the editor |
| D5 | A tab name that does not say what it holds | *Interface* holds the windows' rows and the simulator's pace. Both subjects are headed (*Windows*, *Simulator*). Ka0s Loot History uses the same tab and headings (`Interface > History window`, `Interface > Simulator`). | **Keep**: the name is shared across the two addons and every row is headed |
| D6 | A one-row subsection | *Simulator* holds one row. options-ui-§7 lets a one-row subsection stand when its heading says something the row does not. options-ui-§21 *Shared family names* names this heading exactly. | **Keep** |
| D7 | Overloaded tab | No tab scrolls past a screen. The Filters list grows with the player's lists, but it is a host editor behind a secondary strip. | none |
| D8 | Duplicate control | None (1.1 *Duplicates*). | none |
| D9 | Page named for a code module | None. The one settings page is *General*. | none |

No row needs to move between tabs or pages. The confusing part is one tab's headings (D1) and two
tooltips (D2, D3).
