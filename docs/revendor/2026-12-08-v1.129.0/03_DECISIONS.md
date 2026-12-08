# 03 Decisions

No interview. The run (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/01_SPEC.md` §6) pre-decides the mandated adoptions and leaves the rest to the run lead's standing rule: adopt a clear win (retires host code or a deviation, no behavior regression, testable headlessly). Every decline is a row in the run's `DECLINES.md` (via `plan-data/declines/BankLedger.md`) and in this repo's `docs/declines.md`, never a GitHub issue (owner ruling).

| # | Decision | Source | Commit |
|---|---|---|---|
| B1 | adopt (mandated) | spec §6, LIB-PCS-25 | 6276af8 |
| B2 | adopt Tier A (`settings/Panel.lua` storage read-out) and Tier C (Filters note, the doubled gap after IdList); keep the trailing `4` after Clear all (decline) | spec §6, ISS-LK127 | 43cbe5a |
| B15 | adopt, with B2 | lead | 43cbe5a |
| B3 | adopt | lead: retires `Host.WatchPanel` and its `HookScript` on a library frame | 2bd5365 |
| B4 to B14, B16 | decline | lead: nothing to retire (see 02_CANDIDATES.md) | rows only |
| C1 | decline | owner's #122 scope | row only |
| C2 | decline | lead | row only |

No mandated item was inapplicable: this addon has no `LIB-*` finding of its own (its findings, BLS-1 to BLS-17, were M5's), and none of the repo-specific mandates (LootHistory, AuraMaster, TradeCraft, PGFE, ItemSearch, CharacterLedger) names it.
