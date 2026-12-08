# 04 Execution plan

One commit per adopted candidate, each gated on `ka0s-bounded luacheck .` (0/0), `ka0s-bounded lua tests/run.lua` and `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` (both 0 failed), with `docs/test-cases.md` and the README badge regenerated when the count moves.

| # | Files | Test written first | The assertion that proves it | Commit |
|---|---|---|---|---|
| B1 | `core/SkinSetup.lua`, `docs/performance.md`, `docs/schema.md`, `tests/test_skinsetup.lua` | Three characterization cases (one 5 s retry however many combat asks, re-armed in combat, recorded once out of combat; `NS.CancelSkinNotice` puts it out and the next ask re-arms; stood down records only), green on the host block and after | the existing `tests/test_disabled.lua` stand-down case stays green, and a proof case that `core/SkinSetup.lua` has no `NOTICE_RETRY` and answers `"unavailable"` without `O.SkinNoticeArm` | 6276af8 |
| B2 + B15 | `settings/Panel.lua`, `tests/test_panel.lua`, `docs/smoke-tests.md` (PANEL-35) | Red: `T.flushNotes` over every General tab (History's read-out was flush); the Filters note's spacer is `ROW_VSPACER`; one spacer, not two, above Clear all | the three cases green; the Filters note still painted for the owner (`tests/test_skin_tools.lua`) | 43cbe5a |
| B3 | `modules/Sim.lua`, `tests/test_sim_checkbox.lua`, `docs/module-map.md`, `docs/settings-panel.md` | The R7-SIM case rewritten to count: one repaint per show and per hide, a direct frame hide included, none for a hidden window (the show half red under the hook in the headless kit) | plus a source proof: no `HookScript` and no `BankLedgerSimPanel` in `modules/Sim.lua`, and the descriptor carries `onShown` | 2bd5365 |
