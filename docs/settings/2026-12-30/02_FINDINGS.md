# Settings review findings: Ka0s Bank Ledger, 2026-12-30

Anti-patterns #141 and #145 to #147 bind this addon's existing rows only once this bundle's rulings are applied. Until then each finding below is a review item, not a violation.

## Coverage now

42 elements and knobs: 23 with a control, 19 with none. The totals are the same on both clients. `docs/settings-panel.md` has no `## Fixed by design` section, so none of the 19 is recorded as a choice (options-ui-§27).

## Missing (SC)

No P1 item. The one open issue, BankLedger#1, asks for a capture feature and not a setting, and the CurseForge journal holds no comments for this addon.

| Id | Priority | Element | Where | Today | Rule | Decision |
|---|---|---|---|---|---|---|
| SC-1 | P2 | Date and time as written | core/Util.lua:22, core/Util.lua:27 | 11-Jul-2026, 24-hour clock | options-ui-§25 | D-4 |
| SC-2 | P2 | Table row height, in both windows | modules/LedgerTable.lua:11, modules/SessionWindow.lua:26 | 18 px | options-ui-§25 | D-5 |
| SC-3 | P2 | Which columns the ledger and session tables show | modules/LedgerTable.lua:70, modules/SessionWindow.lua:39 | ten and seven, all shown | options-ui-§25 | D-6 |
| SC-4 | P3 | The session window closes with the bank and forgets its list | modules/SessionWindow.lua:148 | closes | options-ui-§25, §27 | D-7 |
| SC-5 | P3 | The tab the ledger opens on after a login | modules/Browser.lua:74 | History | options-ui-§25, §27 | D-7 |
| SC-6 | P3 | How many bars, list rows, days and segments Insights draws | modules/Insights.lua:20, modules/InsightsWidgets.lua:46 | 12, 10, 60, 9 | options-ui-§25, §27 | D-7 |
| SC-7 | P3 | Row tooltip hint, row menu, search suggestions, export format | modules/LedgerTable.lua:700, modules/Browser.lua:539, modules/Export.lua:32 | fixed | options-ui-§25, §27 | D-7 |
| SC-8 | P3 | Geometry inside the windows, their layer, and the internal timings | see the register draft | fixed | options-ui-§25, §27 | D-7 |

## Misplaced (SL)

| Id | Place | Finding | Rule | Decision |
|---|---|---|---|---|
| SL-1 | General > Interface > Windows | The section *Windows* sits two tabs from a tab named *Window*, which holds fade and tool scale. A player told to look under "Window" has two places to look. | options-ui-§31 | D-2 |

Every other row sits where its section's name says, and the fixed tabs are in order.

## Badly worded (SR)

### Capture (D-1)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-1 | *Record items*, *Record gold*, *Minimum quality* | No "Default: ..." sentence. | options-ui-§32 |
| SR-2 | *Minimum quality* (`settings.qualityThreshold`, settings/Schema.lua:62) | It does nothing while *Record items* is off (modules/Ledger.lua:330), yet stays live: no `disabledIf`. | options-ui-§21, §32 |
| SR-3 | *Minimum quality* | "Needs Record items." stands mid-tooltip with two sentences after it. | options-ui-§32 |
| SR-4 | The bank check boxes (settings/Panel.lua:95) | No tooltip in the panel. The schema's tooltip is never drawn. | options-ui-§32 |

### Interface (D-2)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-5 | *Show session window* | Opens "Opens the ..." where the glossary has "Show <the thing> <where or when>."; no default. | options-ui-§33, §32 |
| SR-6 | *Row stripe opacity*, *Row hover opacity* (settings/Schema.lua:121, :130) | Read out as 0.08 and 0.16 with no unit, where the glossary asks for percent; "How strongly ..." is not its pattern; no default. | options-ui-§33, §32 |
| SR-7 | *Use the skin's stripe opacity*, *Use the skin's hover opacity* | No default. | options-ui-§32 |
| SR-8 | *Simulation step delay (seconds)* | No default. | options-ui-§32 |

### History (D-3)

| Id | Row | Finding | Rule |
|---|---|---|---|
| SR-9 | *Keep history for* | No default; the entry *Always* is in quotation marks. | options-ui-§32 |

Master controls, Filters, Window, Skin and Keybindings have no finding against a rule.

## Upstream items

None.

## Side findings

- The Skin tab's rows carry schema tooltips that the panel never shows, because the library draws that tab with its own words. They are harmless.
- `/bl get settings.alpha` prints 1.00 while the slider reads 100%. The value is the stored one.

## Taste notes

- *Interface* is a broad tab name. Loot History uses the same one, so changing it here alone would split the pair.
- The skin companions sit below the sliders they gray. The standard fixes no order for them.
- **Clear all…** on Filters does not name the list, though the selected tab above it does.

## For another part

None.

## Carried forward

- The long *Test mode* and *Sim mode* tooltips, and the "Settings >" prefix of the row menu's chat route, were left as they read on 2026-12-09 and are not asked again.
- Stale counts in `docs/settings-panel.md` and `docs/ARCHITECTURE.md` are audit row BL-45, open under the `fixes` step.
