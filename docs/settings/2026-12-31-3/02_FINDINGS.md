# Settings review findings: Ka0s Bank Ledger, 2026-12-31, third pass

This pass follows `docs/settings/2026-12-31-2/`. One change reached Lua since then: three windows had their titles rewritten. It touches no settings row.

## Coverage now

44 elements and knobs: 27 with a control or a fixed meaning, 15 on the register, 2 with neither. The new one is the window titles, which are the addon's own names for its windows. The two with neither are the column sets the owner ruled *later*. The totals are the same on both clients.

## Missing (SC)

None.

## Misplaced (SL)

None. No row, tab or section moved.

## Badly worded (SR)

None. *Show session window* calls the window by the name its title still carries, Current Banking Session. *Lock frame* and *Tool window scale* name the export window in plain words, which the new titles do not change.

## Upstream items

None.

## Side findings

- `docs/settings-panel.md:575` counts "thirty-five schema rows" with no date. The number is right today. The fixes step reported it, and it is not a question.

## Taste notes

None new.

## For another part

None.

## Carried forward

- **SC-3 of 2026-12-30, ruled *later* on 2026-12-31** (`SETTINGS:gap:modules/LedgerTable.lua:columns`): which columns the ledger and session tables show. Its evidence has not changed, so it is not asked again in this release.
- The taste notes and side findings of 2026-12-30 stand and are not asked.
