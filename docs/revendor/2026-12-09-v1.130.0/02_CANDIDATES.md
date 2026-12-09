# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.129.0..v1.130.0`, the CHANGELOG block v1.130.0 (line numbers below are LibKa0s@v1.130.0 `CHANGELOG.md`), its *What a consumer owes* lines, the Options page `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md` and the Sim page `docs/api/Sim/version-8.3.13.6-docs.md`, and every consumer list in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md` that names BankLedger (G-02, G-03, G-11, G-17, G-21, G-23, G-29, G-37, G-39, G-47). The release was cut with WowAddonStandards v2.129.0, and two of the gaps that name this addon are standard rulings with no library surface (G-03, and G-23's map half); they are listed here because the run's ruling adopts every gap that names it. The contract change that needed a host fix is 01_DELTA.md's Blocker, not a candidate.

## Class A: reached the addon on the copy alone (delivered, not offered)
- Kit 73's prose gate skips `docs/test-sim/` and `docs/settings-rework/` (LG-13, `:93-97`): this addon keeps both stores and carried no `skipDirs` waiver for them, so its gate now reads them as the standard says (frozen) with no host change.
- The Sim 7.3.12.5 document's host contract corrected in place (LG-01, G-02, `:19-23`): docs only. The G-02 re-read of this addon's restatement is in 03_DECISIONS.md.
- OptionsComposeMaster 2's `default = false` on the Test mode row (LG-03, `:31-35`): already supplied by this addon's `defaults.testMode`; B3 retires the host copy.
- OptionsFlow 4's stray-row report (LG-09, `:68-72`): fires on no page here (01_DELTA.md 3g); B6 keeps it so.
- OptionsCompose 22's skin tooltip wording (LG-05, G-47, `:43-47`): no composed `FontGroup` or `BarGroup` here, so nothing to pick up.
- Kit 73's `Kit.expose` of the secret simulator (LG-12, `:87-91`): published only where the runner left the key nil; no suite here uses those names.

## Class B: host change required
| # | Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|---|
| B1 | `O.RefuseInCombat` on the four settings-page confirmations' press and `OnAccept` (LG-07, G-37 names BankLedger; standard v2.129.0 options-ui-§2 MUST, anti-pattern #132) | CHANGELOG `:56-60`; Options page `:40-48` | `settings/Slash.lua`, `settings/Panel.lua`, `settings/Schema.lua` | Adopt: a live defect (a Yes accepted after the pull ran its act) and a MUST from this re-vendor | Additive: a refusal before existing acts; no act changes out of combat |
| B2 | Sim `d.panel.close = "session"` in place of `false` (LG-02, G-21 names BankLedger as MAY) | CHANGELOG `:25-29`; Sim page | `modules/Sim.lua` | Adopt: the idle panel gets its close mark and Escape back, the running one stays pinned (TS-3) | One descriptor value; idle behavior moves (closable) |
| B3 | Drop `defaults.testMode` now the composer declares it (LG-03, G-11 names BankLedger, optional) | CHANGELOG `:31-35`; Options page `:85-95` | `settings/Schema.lua` | Adopt: retires a host copy of a library default | Replaces one host table entry; same row default |
| B4 | Name `docs/settings-rework/` in the Documentation map's out-of-scope sentence (LG-13 / G-23 names BankLedger; standard v2.129.0 documentation-§3) | CHANGELOG `:97`; GAPS.md G-23 *Consumers* | `docs/ARCHITECTURE.md` | Adopt: the store has existed since 2026-12-09 and the map omitted it | Docs and one test |
| B5 | Take preview-mode's instance and group waiver and retire deviation TS-2 (G-03, prompted by this addon; standard v2.129.0) | GAPS.md G-03 *Consumers*; WowAddonStandards `standards/standards/preview-mode.md:63` | `docs/ARCHITECTURE.md`, `modules/Sim.lua` (comment) | Adopt: TS-2's own re-check trigger fired | Docs, a comment and two tests; no behavior change |
| B6 | Keep OptionsFlow 4's report silent: open every settings page headless with a recording handler (LG-09, G-39 names every Options host) | CHANGELOG `:72` | `tests/test_panel.lua` | Adopt: the release asks every host to open each page; a case keeps it done | Test-only, additive |
| B7 | `O.PageHeader{ layout }` (OptionsHeader 2, LG-06) | CHANGELOG `:49-54` | none | Decline: no page here draws a header band | n/a |
| B8 | `O.Section(ctx, label, { parent })` (OptionsWidgets 48, LG-08) | CHANGELOG `:62-66` | none | Decline: no bespoke editor | n/a |
| B9 | Composer `needs` (OptionsCompose 22, LG-04, G-29) | CHANGELOG `:37-41` | none | Decline: no composed group under a switch; the hand-written skin companions already carry the inverse wording (G-29 says so for this addon) | n/a |
| B10 | Kit `Kit.installSecretValue(env)` on the mock, `Kit.installSecretType(env)` (kit 73, LG-12) | CHANGELOG `:87-91` | none | Decline: no suite simulates secret values | n/a |

## Class C: whole-module adoption
| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Callout-1.0` (Callout 8's tag line, LG-10) | `:74-79` | Decline: no call-out surface; a ledger records bank movements and says nothing on screen |
| C2 | `LibKa0s-WaypointArrow-1.0` (WaypointArrow 4's `sampleStrip`, LG-11) | `:81-85` | Decline: no waypoint or arrow surface |

Settled and not re-offered: `LibKa0s-Perf-1.0` (the ratified performance-§12 exemption, `docs/performance.md`; no combat path, a premise this range does not move), and the v1.129.0 declines of Export and Recipes (`docs/declines.md`; nothing in this range touches either).

Named for this addon with nothing to do: G-17 (the `/bl session` preview already wears the amber TestStrip, `modules/SessionWindow.lua`), G-29 (as B9), G-47 (as class A).
