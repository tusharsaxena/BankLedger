# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0`, the CHANGELOG blocks v1.125.0 to v1.129.0 (line numbers below are LibKa0s@v1.129.0 `CHANGELOG.md`), the *What a consumer owes* lines, and `docs/adoption-prompt.md`'s majors index. Contract changes that needed a host fix are 01_DELTA.md's Blockers, not candidates.

## Class A: reached the addon on the copy alone (delivered, not offered)
- Test kit revision 72's cheaper `M.__fire` (LIB-ORB-3, `:65`): each fire walks only that event's registrations.
- Every receiver renamed `_` across the LKA-7 files (`:19`): no behavior change.
- The icon browser's pool-safe picker and the library's own flush-note gaps (VerdictSettings, CalloutSettings, OptionsAppearance's Skin tab, `:86`): the Skin tab note this addon draws through the library gains its 8 px gap with no host change.
- Feed, Toast, TooltipBlock, ForeverDB and Recipes fixes: unconsumed here.

## Class B: host change required
| # | Candidate | Evidence | Files here | Recommendation | Blast radius |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm` in place of the hand-rolled `NOTICE_RETRY` block (LIB-PCS-25, mandated) | `:107` | `core/SkinSetup.lua` | Adopt | Replaces host code |
| B2 | `O.TextRow{ gapBelow }` at the #127 sites (ISS-LK127, mandated) | `:86`; run `inputs/issue-LK-127.md` Tier A and C rows for this addon | `settings/Panel.lua` | Adopt Tier A and two Tier C sites; keep the trailing `4` | Replaces copied spacers; 2 px and 6 px moves |
| B3 | Sim `panel.onShown` in place of `HookScript` on the library's `BankLedgerSimPanel` (LIB-ABT-13) | `:127` | `modules/Sim.lua` | Adopt: retires a hook on a frame the host reaches by its unpublished name | Replaces host code |
| B4 | Sim `panel.close = false` | `:134` | none | Decline: the close mark is a wanted route | n/a |
| B5 | Slash `isPerfHeld` | `:121` | none | Decline: no perf hold exists | n/a |
| B6 | DebugLog `unchangedSuffix` | `:140` | none | Decline: no change-gated line | n/a |
| B7 | `Skin.Escape` / `S.Escape` | `:152` | `core/SkinSetup.lua` | Decline: `NS.SkinEscape` is a prefix with a different contract | n/a |
| B8 | Function tooltips | `:94` | none | Decline: every tooltip is static | n/a |
| B9 | `lib.CreateMediaPicker` | `:101` | none | Decline: no host picker | n/a |
| B10 | `Core.PixelStop` / `Footer{ pixelStopAt }` | `:72` | none | Decline: no foreign ancestor | n/a |
| B11 | `place.width` | `:79` | none | Decline: not a place host | n/a |
| B12 | `btn:SetTint` (WidgetsHeader 4) | `:292` | none | Decline: marks rest at the default tint | n/a |
| B13 | IconBrowser `fileIdOnly`, `onPickerOpen` | `:113` | none | Decline: no icon browser | n/a |
| B14 | Kit `__hooks` / `__fireHooks` (rev 72) | `:65` | tests | Decline: the one one-way hook is on the host mock's own `GuildBankFrame` fake | n/a |
| B15 | Kit `Kit.flushNotes` (rev 72) | `:86` | `tests/test_panel.lua` | Adopt with B2 (its red case) | Test-only, additive |
| B16 | Kit `afterSuite` (rev 71) | `:236` | none | Decline: no per-suite resource | n/a |

## Class C: whole-module adoption
| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new) | `:197`; run `inputs/issue-LK-122.md` | Decline: outside the owner's #122 scope (LootHistory only), with CSV byte drift risk; recorded as the run's pre-written row |
| C2 | `LibKa0s-Recipes-1.0` (new) | `:265` | Decline: no recipe or gathering surface |

Settled and not re-offered: `LibKa0s-Perf-1.0` (the ratified performance-§12 exemption, `docs/performance.md`); its premise (no combat path) did not move in this range.
