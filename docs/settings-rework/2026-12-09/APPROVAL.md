# Settings rework 2026-12-09: lead approval

**Decision: approve.** Phase 2b may run on [02_PROPOSAL.md](02_PROPOSAL.md) as written, with the
recommendations in its section 6 taken as the answers.

Approved by the run lead's delegate on the owner's behalf, under the owner's ruling in the
2026-12-09 addon-polish plan (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`).
Checked against the Ka0s WoW Addon Standard v2.128.0 (options-ui-§7, options-ui-§21, options-ui-§5).

## Why

- **It makes settings easier to find, and does no more than that.** The panel's shape is already
  right: two sub-pages, seven tabs, and every row on the tab of the thing it changes. The proposal
  leaves all of that alone. Its one structural change heads the three rows that open Capture, so the
  tab reads as two subjects (*Items and gold*, then *Banks to record*). Today *Banks to record* reads
  as a heading for the whole tab.
- **It fixes a MUST, so it is not churn.** I checked D1 against the code. `settings/Schema.lua:45`,
  `:52` and `:60` carry no `subgroup`, and `:80` carries `Banks to record`. options-ui-§7 lets only a
  leading master switch sit unheaded, and none of the three is one, since *Enable Bank Ledger* moved to
  Master controls. D3 is a MUST too: `settings/Panel.lua:450` reads `(Capture)`, and
  options-ui-§21's location form is `<Page> > <Tab>`. D2 is a SHOULD that costs one sentence.
- **Every schema path stays.** No `path`, `group`, `page` or `solo` changes. The only field that
  changes is `subgroup` on three rows. `S.CAPTURE_PAGE_ORDER` and the declaration order stay, so the
  Capture `afterGroup` hook still fires on `settings.excludedStores`, and `/bl list` is unchanged.
  There is no migration and no `NS.SCHEMA_VERSION` bump.
- **Muscle memory is untouched.** No row moves tab, line or position. A player gets one new heading
  line and two longer tooltips.
- **The rejected alternative is the right call.** A separate *Banks* tab would fill the strip to its
  ceiling of eight for four checkboxes, and split one decision across two clicks.

## Answers to the open decisions

| # | Answer | Note |
|---|---|---|
| Q1 | **Items and gold** | Sentence case, joins two subjects with "and" (options-ui-§21), and does not restate *Capture* (options-ui-§7) |
| Q2 | **Yes**: drop `logoSize` (side finding 5.1) and fix the stale header comment (5.3) | options-ui-§5 says a host SHOULD omit `logoSize`. When `LOGO_SIZE` goes, remove the comment at `settings/Panel.lua:41-42` that calls the default "unpublished", as well as both `logoSize = LOGO_SIZE` uses |
| Q3 | **Tab**: `(General > Capture)` | The subsection is optional in options-ui-§21, and the blurb already quotes *Minimum quality* by its label |

## Side findings left as recorded

- **5.2 (`notes.testMode` and `notes.simMode` run past one sentence)**: leave them for the next audit.
  They are host words in the sanctioned slot, and trimming them is not a layout question.
- **5.4 (the chat route's `Settings >` prefix)**: leave it. `manage it in Settings > General > Filters`
  reads as English, with *Settings* as the place and not as a page name, and changing it would move
  three cases in `tests/test_ledgertable.lua` (`:750`, `:760`, `:771`) and a smoke row for no gain to
  the player.

## Conditions on Phase 2b

These are the gate the proposal already promises. They are not amendments:

- The new case pinning Capture's heading order (*Items and gold*, then *Banks to record*) carries its
  `-- red under:` line, and it must fail against today's `settings/Schema.lua`.
- PANEL-6 (`docs/smoke-tests.md`) is rewritten and marked as owing a new in-game sign-off. The PANEL
  row that quotes both tooltips gets the new wording but keeps its sign-off.
- `docs/settings-panel.md` shows the new subsection, and `docs/test-cases.md` plus the README badge
  are regenerated if the case count moves.
