# Settings review findings: Ka0s Bank Ledger, 2026-12-31, second pass

This pass follows `docs/settings/2026-12-31/`. It reads every row again from the running schema, because the standard's section changed, and every Lua change since that inventory.

## Coverage now

43 elements and knobs: 26 with a control, 15 on the register, 2 with neither. Those two are the column sets the owner ruled *later*. The totals are the same on both clients.

## Missing (SC)

None. The chart dates and hours, the last open gap, now follow *Date format* and *Time format*.

## Misplaced (SL)

None. No row, tab or section moved since the last pass.

## Badly worded (SR)

None. Only two hover texts changed, *Date format* and *Time format*, to the words the owner approved. Each opens with what it does and ends with its default, and both labels are unchanged.

## Upstream items

None.

## Side findings

None.

## Taste notes

None new.

## For another part

None.

## Checked against the new rule

options-ui-§36 (no save box on a settings page): this addon draws none. Its two `EditBox` rows, Font and Texture, are renderer-only and drawn by the library's Skin tab. The host stubs and the profile hook that v1.151.0 had asked for left with the re-vendor to v1.152.0.

## Carried forward

- **SC-3 of 2026-12-30, ruled *later* on 2026-12-31** (`SETTINGS:gap:modules/LedgerTable.lua:columns`): which columns the ledger and session tables show. Its evidence has not changed, so it is not asked again in this release.
- The taste notes and side findings of 2026-12-30 stand and are not asked.
