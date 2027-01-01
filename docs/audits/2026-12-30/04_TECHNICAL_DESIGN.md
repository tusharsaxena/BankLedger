# 04 · Technical design: Ka0s Bank Ledger, 2026-12-30

Three Low findings. None changes what a player sees.

## BL-62 · Give the watch list real decisions

**Before.** Nine files read *Accepted* across three or more release runs with no fix and no tracked id.
`modules/Browser.lua` and `tests/test_profiles.lua` have passed their own re-check triggers.

**After.** Two peels and one tracked decision:

1. **`modules/Browser.lua` (1333).** Move the mode strips, from `STRIP_GAP` to `buildModeStrip`, into a
   sibling module listed in the TOC after `modules/Browser.lua`. It publishes on `NS.Browser`, as
   `modules/Browser_Chrome.lua` does. No behavior change. Add its rows to `module-map.md` and `.luacheckrc`.
2. **`tests/test_profiles.lua` (1156).** Move the migration-step cases into
   `tests/test_profiles_migrations.lua` and declare it in `tests/run.lua`.
3. **The other eight.** Each keeps its size for a stated reason (one engine, one table, one flat suite).
   Their `RESULTS.md` disposition becomes "tracked as `BL-62`", with the owner's name, the peel seam
   already written there, and a line trigger. Only the Disposition column is edited; the rest is generated.

**Risk.** The Browser peel moves file-local state, so read which locals the strips share first. The
existing strip cases in `tests/test_browser.lua` pin the behavior. The other two are tests and prose.

**Alternative.** Track all ten under `BL-62` and peel nothing now. This meets the rule and costs a prose
edit, but leaves two triggers fired.

## BL-58 · Finish the hub

**Before.** `## Settings Schema` is 64 lines, repeats `schema.md`, and omits three of the states that page
names. The hub is 746 lines.

**After.** The section becomes a short summary: the rows are the one source, every write goes through
`NS.Schema:Set`, two rows are account-wide, and one link to
`schema.md#registry-recorded-data-and-named-state-writers`. Before cutting, move into `schema.md` any
sentence it lacks, the write sink and dataset kinds among them. Then move *Launcher* and *The stand-down*
to `docs/launcher.md` and `docs/stand-down.md`, with a summary and link left behind and a row each in the
map's Addon-specific table.

**Risk.** Anchors into the moved sections. Grep for them, in Lua comments too, and fix each.

## BL-45 · Counts that stay true

**Before.** Nine wrong or undated figures (table in `02_DEVIATIONS.md`).

**After.** Where the number adds nothing, drop it ("every schema row lives on the General page"). Where it
helps, correct and date it ("32 rows, as measured on <date>"). The Window tab says four rows everywhere.
`docs/settings-panel.md:259` becomes "so no two addons can drift into different orders". The two
`.luacheckrc` figures lose "today" and keep only the historical count.

**Optional.** A `tests/test_docs.lua` case comparing any schema-row count the hub states with
`#NS.Schema.Schema`.
