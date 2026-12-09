# Notes: gap-triage consumer items and the standards refresh (2026-12-09)

Written 2026-12-09 by the LG consumer pass of the 2026-12-09 addon polish (Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/GAPS.md`), on `feat/2026-12-09-addon-polish`, after standard v2.129.0
and LibKa0s v1.130.0. Nothing pushed, no GitHub write. The run's own `docs/test-sim/2026-12-09/`
(every approved row `done`, closed in `94b4170`) and `docs/settings-rework/2026-12-09/` (every ledger
step done, `38c5a37`) bundles are complete, so they are frozen (documentation-§3 from v2.129.0), and
this pass records its outcomes here instead.

## Per-item outcome

Every GAPS cluster whose consumer list or member rows name BankLedger, plus the *Late rows* table.
The re-vendor (`01_DELTA.md` to `05_SUMMARY.md` in this folder) had already adopted most of them, and
those count as done.

| Gap | Consumer note for this addon | Outcome |
|---|---|---|
| G-02 | No code change: the `settings.sim.stepDelay` row and the launcher Sim mode entry are now endorsed by the Sim document. Re-read the host spec's H5, H7 and H8 restatement at re-vendor | Re-read; nothing owed. The corrected Sim 7.3.12.5 document arrived with the copy (`5842dd7`). Every restatement here already reads as the corrected contract: H7 (`settings/Schema.lua`, the `sim` verb comment) names the verb, the launcher entry and the Master controls checkbox and no key binding; H8 (`modules/Sim.lua`, *the marker*; `docs/windows.md`) is the docked sim strip, never a title word; H5's refusals (`modules/Sim.lua`, *refusals*) cite preview-mode's waiver (G-03 below); the step delay is the `settings.sim.stepDelay` row (`modules/Sim.lua`, *the step delay*). No doc restates the old "copy of the rows above" fallback. |
| G-03 | Delete deviation row TS-2, cite the preview-mode waiver in the CHECKS comment of `modules/Sim.lua`, name the waiver in the sim spec | Done by the re-vendor: `4fc3a92`. TS-2 is gone from `## Documented deviations`; the CHECKS comment and `docs/ARCHITECTURE.md`'s simulator section (this repo's sim spec; the original req-bl-sim plan lives outside the repo) name the waiver and its condition; `tests/test_sim_session.lua` pins both the behavior and the condition. |
| G-11 | May drop `defaults.testMode` (optional) | Done by the re-vendor: `564b28b`. The Master controls spec no longer carries `testMode = false`; the composer's own `default = false` ends test mode on Reset all settings (`settings/Schema.lua`, the comment above the spec). |
| G-17 | Already compliant (the amber strip naming the sample session, with an end action). Record it at the next release re-look | Nothing owed; recorded here. `/bl session`'s sample preview docks the amber `TestStrip` naming the sample session, with its end action (`modules/SessionWindow.lua`, landed as TS-5 in `c8bbb04`). |
| G-21 | Compliant with `close = false`; MAY switch to `close = "session"` and update `tests/test_sim_checkbox.lua` | Done by the re-vendor: `2022ff8`. `PANEL.close = "session"` (`modules/Sim.lua`), the host pin retired, the TS-3 case replaced (and made able to fail on its Escape half); smoke SIM-16 and SIM-18 amended. |
| G-23 | Pick up kit 73 at the re-vendor; name both stores in the Documentation map's out-of-scope sentence | Done. Kit revision 73 came with `5842dd7`; `3e1c35b` names `docs/settings-rework/` beside `docs/test-sim/` (`docs/ARCHITECTURE.md`, the Documentation map's frozen-store sentence). There was no local skipDirs waiver to retire. |
| G-24 | Body mention only (BankLedger hand-rolls the History readout and purge); the cluster is declined, consumer DropWatcher | Nothing owed. The readout and Purge history stay host-built on `O.TextRow` and `O.InlineButtonPair` (`settings/Panel.lua`). |
| G-29 | No change needed: the hand-written FromSkin companions already carry the inverse wording | Nothing owed. Composer `needs` was declined at the re-vendor (`docs/declines.md`, OptionsCompose 22 row): no composed group sits under a feature switch. |
| G-35 | Body mention only (composer extras across the collection); all other addons: no change expected | Nothing owed. BankLedger passes nothing through a composer's `extra` slot (no `extra` in `settings/`), so no row can vanish or be re-registered on a library-absent load. |
| G-37 | Settings-page StaticPopup sweep at the re-vendor | Done by the re-vendor: `3677701`. All four settings-page confirmations (`KA0S_BANKLEDGER_PURGE`, `_RESETALL`, `_CLEAR_BLACKLIST`, `_CLEAR_WHITELIST` in `settings/Slash.lua`) refuse at `OnAccept` through `O.RefuseInCombat`, and the degraded stub carries it. |
| G-02 (late row, joined) | Names AbsorbTracker only | Nothing owed; see G-02 above. |
| G-48 (late row) | Names AbsorbTracker; the simulator refusal under the unlock-is-preview exception | Nothing owed. BankLedger does not take the unlock-is-preview exception: its test mode is a sample ledger in the window, and its simulator already refuses while test mode is on (`modules/Sim.lua`, CHECKS). |

## Standards refresh (`/dev-copilot:wow-revendor-standards`, this repo only)

- Standard resolved: **v2.129.0, 2026-12-09**, from the run branch
  (`https://raw.githubusercontent.com/tusharsaxena/WowAddonStandards/feat/2026-12-09-addon-polish`;
  v2.129.0 is not on `master` yet). `STANDARDS.md` plus the 32 section files its Sections list links
  were fetched.
- 3a, the three-place reference: the TOC `## X-Standard:` URL (`BankLedger.toc:12`), the bare README
  badge (`README.md:6`) and the `CLAUDE.md` *Standards compliance (read first)* block (stop-and-flag
  and the two-way classification intact) all match documentation-§6. No edit. None of them carries a
  version, and none should; the version the repo records is the vendored quirks stamps (3d).
- 3b sweep: `grep -rEn '§[0-9]+\.[0-9]' . --exclude-dir=.git --exclude-dir=libs --exclude-dir=_kit
  --exclude-dir=audits --exclude-dir=reviews --exclude-dir=automated-tests` gives 4 hits. None cites the
  standard: 1 sits in the frozen `docs/revendor/2026-11-16-v1.105.0/` bundle (a design document's
  section) and 3 in the frozen `docs/test-sim/2026-12-09/` bundle (that bundle's own inventory). All are
  left as they are. A range check of every `filename-§N` against the fetched heading counts found no
  out-of-range, unknown or malformed citation outside `libs/` and the frozen `docs/audits/` bundles. No
  code or config hit needed confirmation.
- 3c: the root set is `README.md`, `CLAUDE.md`, `DEPENDENCIES.md` and `LICENSE`. The `docs/` canonical
  trio, the four verification-and-record docs the performance-§12 exemption leaves (`test-cases.md`,
  `performance.md`, `automated-tests/README.md`, `automated-tests/RESULTS.md`) and the six Tier 1 docs
  are all present. No retired name, no bare doc-set count and no drop-in wording was found.
- 3d: Clients is `retail+forever` (from `roster_clients.py`), so the addon carries
  `docs/midnight-quirks.md` and `docs/forever-quirks.md`. Both vendored blocks were already
  byte-identical to v2.129.0's `client-quirks` and `forever-quirks`, so the refresh moves only their
  stamps, v2.127.0 -> v2.129.0. Nothing in either own section was pruned or misfiled.
- 3e: there is no `docs/agent-context.md`.
- 3f: the gate statements in `docs/testing.md` (its suite table and the two-checkpoint paragraphs) and
  `docs/automated-tests/README.md` already name the commit and release checkpoints. No edit. The
  `docs/automated-tests/RESULTS.md` lead-in is written by the runner, so this sweep does not touch it.
- 3g: `.gitattributes` is byte-identical to line-endings-§5's client body. Worktree stragglers: 0, from
  the line-endings-§7 check command. No renormalization was run.
