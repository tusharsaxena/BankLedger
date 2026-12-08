# Settings rework 2026-12-09 — proposal

Phase 2a of `/dev-copilot:wow-settings-rework`. Inputs: [01_INVENTORY.md](01_INVENTORY.md) and the
**Ka0s WoW Addon Standard v2.128.0**. This proposal edits no addon code. Phase 2b runs only after the
owner approves it.

**In short:** the panel's structure is sound and stays as it is: two sub-pages, seven tabs, every
row already on the tab of the surface it changes. The rework is small. It adds one subsection
heading on Capture and fixes two tooltips. No row changes tab or page, and no schema path moves.

## 1. What is confusing now

1. **Capture opens on three unheaded rows (D1).** *Record items*, *Minimum quality* and *Record gold*
   (`settings/Schema.lua:45`, `:60`, `:52`, Capture tab) sit above the tab's only heading,
   *Banks to record*. A player reads the heading as covering the whole tab, or reads the top three as
   the tab's own controls with the grid as something separate. Each row changes the capture decision
   (`modules/Ledger.lua`).
2. ***Minimum quality* does not say it needs *Record items* (D2).** With *Record items* off the
   dropdown does nothing, and its tooltip (`settings/Schema.lua:61-63`) does not say so.
3. **The Whitelist blurb points at "(Capture)" (D3).** It names its parent tab as `(Capture)`
   (`settings/Panel.lua:450`) instead of the location form the rest of the panel and the chat route
   use (`General > Filters > Whitelist`, `settings/Schema.lua:63`).

## 2. The proposed layout

**Landing page**: unchanged (options-ui-§5).

**General**, the strip unchanged: Master controls · Capture · Filters · Interface · History · Skin · Keybindings.

| Tab | Subsection | Rows, in page order | Change |
|---|---|---|---|
| Master controls | — | composed set: Enable Bank Ledger · General visibility / Master scale · Master opacity / Lock frame · Debug console / Minimap button · Test mode / Sim mode / Reset position · Reset all settings | **stays** (options-ui-§15) |
| Capture | **Items and gold** *(new)* | Record items · Minimum quality / Record gold | **new heading** on three rows. Their `subgroup` changes; the order and `S.CAPTURE_PAGE_ORDER` stay |
| Capture | Banks to record | the store grid (`settings.excludedStores`, host-drawn) | stays |
| Filters | (sub-strip) Blacklist · Whitelist | IdList, Clear all… | stays. **Words:** the Whitelist blurb's `(Capture)` becomes `(General > Capture)` |
| Interface | Windows | Show session window / Row stripe opacity · Row hover opacity / Use the skin's stripe opacity · Use the skin's hover opacity | stays |
| Interface | Simulator | Simulation step delay (seconds) | stays (options-ui-§21 *Shared family names*) |
| History | — | Keep history for, read-out, Purge history… | stays (options-ui-§21 *Shared family names*) |
| Skin | (the library's) | O.AppearanceTab | stays (skinning-§3) |
| Keybindings | — | Toggle ledger window | stays (options-ui-§20) |

**Words on rows that stay:**

- *Minimum quality* tooltip: append `Needs Record items.` after its first sentence, giving
  "Only record items at or above this quality. Needs Record items. Gold is not affected. Items on
  General > Filters > Whitelist are always recorded." (options-ui-§21 *Dependent rows*: the parent is
  on the same tab, so the location tail is not added.)

**Profiles**: unchanged (options-ui-§3).

What Phase 2b touches: `subgroup = "Items and gold"` on three rows in `settings/Schema.lua`, two
tooltip strings, then the cases, docs and smoke rows that pin them (*Test churn* below). There is no
`page`, `group` or `solo` change and no declaration-order change, so no `afterGroup` hook moves. The
Capture `afterGroup` still fires on `settings.excludedStores`, the tab's last row.

## 3. Why it stays inside the standard

| Check | Rule | Status after the change |
|---|---|---|
| Landing page | options-ui-§5 | Not touched. The library's `BuildLandingPage` |
| General page, first tab, canonical set | options-ui-§15, anti-pattern #68 | Master controls first and composed. No `extra`, no reorder |
| Keybindings tab | options-ui-§20, anti-pattern #98 | Last, the library's tab, no `spec.intro` |
| Profiles page | options-ui-§3 | AceDBOptions, vetoed from the global reset (`S.VetoedFromResetAll`) |
| Tab strip | options-ui-§13, anti-pattern #69 | 7 labels against a ceiling of 8. Every row carries a `group`. Defaults stays page-wide and is the global reset, and its tooltip is `O.ResetAllTooltip(O.KEYBINDS_UNCHANGED)` (options-ui-§12). The active tab and sub-tab are session state |
| Subsection headings | options-ui-§7, anti-pattern #71 | **Fixes D1**: every Capture row headed. *Items and gold* does not restate *Capture*, and its rows stay contiguous (one heading). *Simulator* keeps its one row under options-ui-§21's named heading. No hand-drawn heading |
| Sub-page count | options-ui-§4 | 2 sub-pages (General, Profiles), under 5 |
| Labels | options-ui-§21 | **Fixes D2 and D3**. *Items and gold* is sentence case and joins two subjects with "and" |
| Hidden sections | options-ui-§22 | No selector-driven groups. Not applicable |
| Color swatches | options-ui-§17 | No host color rows. Not applicable |
| Reorder lists | options-ui-§18, anti-pattern #75 | None |
| Skin tab | skinning-§3 | `Skin`, keyed `Appearance`, before Keybindings |
| Test mode switch | preview-mode, options-ui-§15 | Composed, on Master controls |
| Default keys | launcher-§6 | Not touched |
| Defaults | savedvariables-§2 | No path moves, so no migration and no `NS.SCHEMA_VERSION` change |
| Case inventory and badge | testing-§5 | Phase 2b regenerates `docs/test-cases.md` and the README badge if the count moves |
| Doc homes | documentation-§3 | `docs/settings-panel.md` (Tier 1) holds the page table. `docs/smoke-tests.md` holds PANEL-6 |

Nothing proposed deviates, so no register row is needed.

## 4. The trade-offs

- **Page count against the load-on-demand threshold.** No page is added. Choice: keep two sub-pages.
- **What each Defaults button resets.** No row changes page, so the Defaults set is unchanged.
  General's Defaults stays the global reset. It does not reach the account-wide retention window or the
  minimap button (`S.RESET_EXEMPT`), so a player resetting looks cannot prune history.
- **Cross-addon consistency.** Ka0s Loot History's Capture tab heads its rows *Ledger* and *Loot*. The
  new *Items and gold* heading names BankLedger's own subjects, so the two Capture tabs now share a
  shape (every row headed) but not their heading words. The tab names stay identical.
- **Library-owned words.** None touched. The Skin and Keybindings tabs and the composed Master
  controls rows keep the library's words, and the `notes` side finding (5.2) is left alone.
- **Tabs against subsections.** A split into *Capture* and *Banks* tabs was considered and rejected.
  The grid is one subject of what is recorded, and a second tab would add a label for four checkboxes.
  A subsection keeps the decision on one scroll.
- **Test churn.** These cases change: `tests/test_schema.lua`'s Capture page-order case (`:476`, plus
  a subgroup assertion) and the Banks-to-record case (`:495`); `tests/test_panel_filters.lua`'s heading
  check (`:880-910`), which then sees two declared Capture headings; and the cases pinning the two
  tooltips (`tests/test_schema.lua:489-491` for Minimum quality, `tests/test_panel_filters.lua:223` for the
  Whitelist blurb). Phase 2b adds one case pinning Capture's strip-and-heading order
  (*Items and gold* then *Banks to record*, with a `-- red under:` comment). No case was found that
  exercised only the first tab and would miss this. Every Capture case already selects the tab by
  name (`renderTab("General", "Capture")`).
- **Smoke records.** PANEL-6 (the Capture tab's layout, `docs/smoke-tests.md:194`) is rewritten and
  owes a new sign-off. The PANEL row at `:307-311`, which quotes both tooltips, keeps its sign-off,
  and Phase 2b updates its quoted text.

## 5. Side findings (reported, not changed)

1. **`logoSize` restated.** `settings/Panel.lua:43` and `:554` pass `logoSize = 300`, and the comment
   at `:41-42` says the library's default is "unpublished". options-ui-§5 says a host **SHOULD**
   omit `logoSize`, because `lib.LAYOUT.LANDING_LOGO` (300) is published.
2. **Composed-row `notes` longer than one sentence.** `notes.testMode` (`settings/Schema.lua:409`,
   four sentences) and `notes.simMode` (`:415`, three) go beyond options-ui-§15's
   `notes = { <leaf> = "One sentence." }`. They are host words appended through the sanctioned slot,
   so this is not anti-pattern #106. It is a length overrun for the owner or a later audit to weigh.
3. **Stale header comment.** `settings/Panel.lua:22` still says the strip includes "the two
   host-drawn filter tabs". Since 1.1.0 it is one Filters tab with a secondary strip.
4. **Chat route prefix.** The row menu's route (`modules/LedgerTable.lua:969`) reads
   `Settings > General > Filters > <list>`. The leading `Settings >` is outside options-ui-§21's
   `<Page> > <Tab>[ > <Subsection>]` form. It reads well in chat, so this is flagged rather than changed.

## 6. Open decisions

This proposal ran unattended inside a workflow, so the questions below are recorded for the owner
rather than asked through AskUserQuestion. Each carries the recommendation Phase 2b will follow unless
the owner says otherwise.

| # | Question | Options | Recommendation |
|---|---|---|---|
| Q1 | The heading for Capture's first block | **Items and gold** · *What to record* · *Kinds* | **Items and gold**: it names the two subjects the rows switch, and it shares no word with *Banks to record* |
| Q2 | Should Phase 2b also fix side findings 5.1 (drop `logoSize`) and 5.3 (the stale comment)? | yes · no | **Yes**: both are one-line, presentation-neutral changes inside `settings/` |
| Q3 | Should the Whitelist blurb tail read `(General > Capture)` or name the row's full location `(General > Capture > Items and gold)`? | tab · subsection | **Tab**: options-ui-§21 makes the subsection optional, and the row label already says *Minimum quality* |

Everything else above is decided.
