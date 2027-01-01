# 04 · Technical design: Ka0s Bank Ledger, 2026-12-31

Two Low findings.

## BL-63 · Window titles

**Before.** "Bank Ledger - Current Banking Session", "Export History" / "Export Insights", and
"Export — Ctrl+C, then Esc".

**After.** "Bank Ledger · Current Banking Session", "Bank Ledger · Export History" /
"Bank Ledger · Export Insights", and "Bank Ledger · Export (Ctrl+C, then Esc)".

1. `modules/SessionWindow.lua`, `TITLE`: join with `" \194\183 "`. The simulation step panel keeps
   "Bank Ledger - SIM", which the rule names as correct.
2. `modules/Export.lua`: build every title from `NS.BRAND_SHORT`, the two defaults in `E:View` and
   `copyTitle` included. Let `modules/Browser.lua`, `B:OpenExport` pass the tab alone, so one file owns
   the words.
3. Tests: change the session case, and add a case for the export dialog and one for its copy window.
4. Docs: `docs/windows.md`, and in `docs/smoke-tests.md` the rows that quote these titles, each with a
   blank Result.

**Risk.** The library remembers the last dataset under the view's title, for the session only, so nothing
stored is lost. The session window is the narrowest titled window: check that the title clears its marks
at the smallest width. The middle dot is in `localization-§7`'s safe set and is no wider than the hyphen.

**Alternative.** Keep the titles and add one `## Documented deviations` row naming `standalone-windows`,
the three titles and what would reopen it.

## BL-45 · Two counts

**Before.** "the options menu's four entries" and "the thirty-five rows".

**After.** "the options menu's entries", and "every schema row". Neither number helps the reader, and the
suites already pin both.
