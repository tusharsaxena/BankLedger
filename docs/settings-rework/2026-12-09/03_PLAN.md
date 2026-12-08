# Settings rework 2026-12-09: plan and ledger

Phase 2b of `/dev-copilot:wow-settings-rework`, run on [02_PROPOSAL.md](02_PROPOSAL.md) as
[APPROVAL.md](APPROVAL.md) approves it (decision: approve; no amendments). Checked against the Ka0s
WoW Addon Standard v2.128.0 and LibKa0s v1.129.0. The proposal and the approval are frozen; only the
ledger below moves.

Branch: `feat/2026-12-09-addon-polish` (the addon-polish run's branch; the command's own
`feat/<date>-settings-rework` branch is not created, by the run's fences).

## The approved layout

The General strip is unchanged: Master controls · Capture · Filters · Interface · History · Skin ·
Keybindings. No row changes page, tab, line or position, and no schema path moves.

- **Capture** gets a second subsection. *Record items*, *Minimum quality* and *Record gold* carry
  `subgroup = "Items and gold"` (D1, options-ui-§7). *Banks to record* stays over the store grid.
  `S.CAPTURE_PAGE_ORDER` and the declaration order stay, so the Capture `afterGroup` hook still fires
  on `settings.excludedStores`.
- **Minimum quality** tooltip gains `Needs Record items.` after its first sentence (D2,
  options-ui-§21 *Dependent rows*; same tab, so no location tail).
- **The Whitelist blurb** names its parent as `(General > Capture)` (D3, options-ui-§21).

## The owner's answers (APPROVAL.md)

| # | Answer |
|---|---|
| Q1 | The heading is **Items and gold** |
| Q2 | Yes: drop `logoSize` and `LOGO_SIZE` (side finding 5.1, options-ui-§5) and fix the stale header comment (5.3) |
| Q3 | The Whitelist tail names the tab: `(General > Capture)` |

## Claude's calls

- The approval asks to remove "both `logoSize = LOGO_SIZE` uses". The tree held one use
  (`settings/Panel.lua:554`) plus the `local LOGO_SIZE = 300` declaration (`:43`); both went, with
  the comment at `:41-42`. The landing-page case in `tests/test_panel.lua` now pins
  `seen.logoSize == nil`, red under the restated size.
- The stale-comment fix (5.3) rewrites `settings/Panel.lua:22-23` to describe one host-drawn
  Filters tab with a secondary strip.
- Two new cases, each with a `-- red under:` line, both confirmed red against the pre-rework
  `settings/Schema.lua`: one in `tests/test_schema.lua` pins the three toggles' subsection, one in
  `tests/test_panel_filters.lua` pins Capture's drawn heading order (*Items and gold | Banks to
  record*). The count moves 1899 → 1901, so `docs/test-cases.md` and the README badge are regenerated.
- PANEL-6 is rewritten and its `Result:` cleared, owing a new in-game sign-off. PANEL-32, which quotes
  both tooltips, gets the new wording and keeps its sign-off.

## Side findings left alone

- **5.2** `notes.testMode` and `notes.simMode` run past one sentence: left for the next audit.
- **5.4** the chat route's `Settings >` prefix: left as it reads.

## Ledger

| # | Step | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | see step 9 |
| 2 | Rows: `subgroup = "Items and gold"` on three Capture rows, `settings/Schema.lua` | done | see step 9 |
| 3 | Hooks: none move (no declaration-order change) | n/a | — |
| 4 | Duplicates: none | n/a | — |
| 5 | Words: Minimum quality tooltip, Whitelist blurb; side findings 5.1 and 5.3 in `settings/Panel.lua` | done | see step 9 |
| 6 | Tests: tooltip and blurb pins, `logoSize` pin, two new red-under cases; `docs/test-cases.md` and badge regenerated | done | see step 9 |
| 7 | Docs: `docs/settings-panel.md` (Capture row, headings paragraph, row table), `docs/smoke-tests.md` (PANEL-6 rewritten, PANEL-32 quotes) | done | see step 9 |
| 8 | Gate: luacheck 0/0; `lua tests/run.lua` 1901 passed, 0 failed, 3 skipped; `KA0S_KIT_CLIENT=forever` 1878 passed, 0 failed, 26 skipped; every touched file under 1500 lines | done | see step 9 |
| 9 | Commit | done | the `SR: settings rework 2026-12-09` commit |

## Owed

- **PANEL-6** (`docs/smoke-tests.md`) needs a new in-game sign-off.
- No library or standard gap was found: LibKa0s v1.129.0 draws the new subsection from `subgroup`
  with no host code, and the standard covers every call made here.
