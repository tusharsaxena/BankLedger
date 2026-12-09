# 03 Decisions

No interview: no owner is present. The run lead's rulings decide (Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`, the P4 follow-up): adopt every candidate `GAPS.md` names for BankLedger in a consumer list, plus any other whose value clearly beats its cost; decline the rest with a reason here; never a GitHub issue. Each decline is a row in this repo's `docs/declines.md`; none was worth a side-findings row of its own (the one side finding this run filed is unrelated doc drift, 05_SUMMARY.md). Decisions recorded as each landed.

| # | Decision | Source | Commit |
|---|---|---|---|
| B1 | adopt | lead (G-37 names BankLedger; options-ui-§2 MUST at this re-vendor) | 3677701 |
| B5 | adopt | lead (G-03 names BankLedger: delete TS-2, cite the waiver at CHECKS and in the simulator spec) | 4fc3a92 |
| B4 | adopt | lead (G-23 names BankLedger) | 3e1c35b |
| B6 | adopt | lead (G-39 names every Options host; a standing case beats a one-off look) | 7d5b3c9 |
| B3 | adopt | lead (G-11 names BankLedger, optional) | 564b28b |
| B2 | adopt | lead (G-21 names BankLedger, MAY) | 2022ff8 |
| B7, B8, B10 | decline | lead: nothing to retire and no surface to draw (02_CANDIDATES.md) | rows only |
| B9 | decline | lead (G-29: "BankLedger: no change needed") | row only |
| C1, C2 | decline | lead: no call-out or waypoint surface | rows only |

**G-02 re-read** (its consumer line: "re-read its host spec's H5, H7 and H8 restatement at re-vendor"). This addon's restatement agrees with the corrected document: H7, the three surfaces onto one handler and no key binding (`docs/ARCHITECTURE.md`, the paragraph after *Purge is refused during a simulation*, which also names the `settings.sim.stepDelay` row the narrowed C.11 now allows); H8, the docked strip and never the title badge (`docs/windows.md`, *A simulation is marked by the simulation strip, never the badge*); a library-absent load draws no named sample person (`core/SimSetup.lua`, `NS.SampleCharacters` answers `{}` without the library). H5's waiver is B5. No edit owed.

**Named with nothing to do:** G-17 (already compliant, `modules/SessionWindow.lua`'s amber strip), G-29 and G-47 (no composed group).

**Mandated items not applicable:** none. Every LG item whose *What a consumer owes* names BankLedger (LG-01 re-read, LG-02 MAY, LG-03 may-drop, LG-04 already compliant, LG-07 sweep, LG-09 open each page, LG-13 map sentence) is above.
