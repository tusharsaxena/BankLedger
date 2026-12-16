# Test and sim mode re-look, 2026-12-16: 02 Coverage

Rows from `01_INVENTORY.md` 1.1. The addon is `retail+forever`. Every row below has one code path on
both clients and runs under both kit profiles, so its marks hold in the Retail and the WoW Forever
column alike; the per-client difference (the `warband` scenario on Retail only) is noted where a row
uses a scenario.

Marks: `T` test mode, `P` the `/bl session` preview or the skin picker's preview,
`S:<scenario>#<step>` a scenario through the real engine, `K:<file>:<case>` a headless case only,
`M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply.

## Unchanged rows

The 53 whole-addon rows of the 2026-12-09 bundle keep the marks its `04_PLAN.md` left them with,
and the 23 fold rows of the 2026-12-14 bundle keep theirs. Since 2.0.0-release they changed only as
below:

- **The folded marker rows (2026-12-14 L2-L12, S2-S9)** now read the fold's own marker
  (`fold:MarkerShown()`, `fold:Marker()`, `tests/test_minimize.lua`) in the strip color and the
  title's font; every state they had is still pinned, and FF-3/R8-BL1 added the color, anchor and
  font cases and smoke LEDG-81, SESS-25. Marks unchanged; no gap.
- **The sample rows (2026-12-09 rows on the sim main character and the session preview)** draw the
  sample "you": `S:bank#*`, `S:warband#*` (Retail), `P` (`/bl session`); `K:test_sample_characters`,
  `K:test_sim_e2e`, `K:test_sessionwindow` under `T.assertNoRealName`; `M:SIM-19`, `M:SESS-21`. No gap.

## Window fade × the mode routes (FF-2)

| # | Row | Mode source | Suites | Smoke |
|---|---|---|---|---|
| F1 | Ledger window fades in when **test mode** opens it (`LT:SetTestMode(true)` on a closed window) | T | — (test_fade opens it by `B:Show`; under instant mode only) | — (LEDG-79 opens it by `/bl show`) |
| F2 | Skin picker preview entered while the ledger window is **fading out** counts it as closed, so the preview's exit closes it again | P | — (`previewShown`'s logical read never meets a live fade-out) | — |
| F3 | Ledger window fades in when a **simulation's start** opens it (`Host.Prepare`) | S:bank#prepare (any scenario) | — | — |
| F4 | A simulation started while the ledger window is **fading out**: the start reverses the fade, the window ends shown, the step panel docks beside it | S:any#prepare | — (`test_sim_panel:220` pins the anchor in instant mode, where `FadeShown` and `IsShown` agree) | — |
| F5 | The step panel **floats** (no dock) from the first frame of the ledger window's fade-out (`Host.PanelAnchor` reads the logical state) | S:any | — (same) | — |
| F6 | Session window fades in on a scenario's **OpenBank** step and out on its **CloseBank** step and on the stop's `DropContext` | S:bank#1, S:bank#last, S:guild#2 | — | — (SESS-24 uses a real bank) |
| F7 | Session window fades with the **`/bl session` preview**, second toggle during the fade-out brings it back | P | K:test_fade:"a second press during a fade-out…" (by `SW:Toggle`, not `TogglePreview`) | M:SESS-24 |
| F8 | Step panel fades in and out with the session | S:any | library's (SimPanelRender 8) | M:DIAG-35 |
| F9 | Each window at Master alpha below 1 after a mode's fade-in | T, S | K:test_fade:"each window shows at its resting alpha…" (by verb) | M:LEDG-79 |
| F10 | A fade in combat: test mode ended and a simulation stopped by combat leave the window up, unfaded state intact | T, S | K:test_fade (no combat case needed: not secure) | M:SESS-24 (visibility in combat) |
| F11 | Fade off or 0 s under a mode: instant | T, S | K:test_fade:"0 s is instant…" (by verb) | M:LEDG-79 |

F9 to F11 are the same `FadeShow` / `FadeHide` call whichever route makes it, so the verb-driven
cases cover them: the only thing a mode route adds is **whether it calls the fader at all** and
**whether its reads are logical**, which is F1 to F6.

## Grip lock × the modes (R8B-GRIP)

| # | Row | Mode source | Suites | Smoke |
|---|---|---|---|---|
| G1 | Locked profile, test mode opens the ledger window: no grip | T | K:test_grip_lock:"locked while the window is closed, the grip stays hidden when it opens" (the same `B:Show`) | M:STATE-13 (live data; the grip does not read the dataset) |
| G2 | Locked profile, a simulation's OpenBank step opens the session window: no grip | S:bank#1 | K:test_grip_lock (same `SW:Show`, reached by `SW:StartSession`) | M:STATE-14 (a real bank and `/bl session`) |
| G3 | The fold and the lock in a mode | T, P, S | K:test_grip_lock:"fold and expand while locked…" | M:STATE-13 (3), STATE-14 (3) |

No gap: the lock is chrome that no mode reads or writes, every mode reaches the windows through the
routes the cases drive, and the player can lock in any mode.

## Totals

| | Rows | Mode-reachable (`T`/`P`/`S`) | K covered | K gap | M covered | M gap | n/a |
|---|---|---|---|---|---|---|---|
| Fade × modes | 11 | 11 | 5 (F7-F11; F8 by the library) | 6 (F1-F6) | 5 (F7-F11) | 6 (F1-F6) | none |
| Grip × modes | 3 | 3 | 3 | 0 | 3 | 0 | none |
| Fold marker, sample "you" | as 2026-12-14 and 2026-12-09 | all | all | 0 | all | 0 | as before |
| Per client | Retail and WoW Forever identical; `warband` Retail only, never used by a row above | | | | | | |

Every new state is reachable by the player in test mode, the preview or a scenario, so there is no
P2 gap. The gaps are depth: six mode routes into the fader with no case and no smoke step (F1-F6).

## Event-driven features with no scenario step

None new. The fade has no event of its own; the event-driven edges it rides (OpenBank, CloseBank,
the stop) already have steps in every scenario. The lock is a player control; a step that locked a
window would write `settings.locked`, which a simulation must never do (preview-mode, *The in-game
simulator*: no SavedVariables written).

## The standards check (v2.134.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, *Preview / test mode*, **A display fades in and out** (MUST from the v1.134.0 re-vendor) | test mode, the preview, the skin picker's preview and the simulator show and hide the windows only through `B:Show`/`B:Hide` and `SW:Show`/`SW:Hide`, which route through `NS.Util.FadeShow`/`FadeHide` (`modules/Browser.lua:1215, 1228`; `modules/SessionWindow.lua:850, 854`) | Compliant. Not pinned per route (F1-F6) |
| standalone-windows, *Fading in and out*, **a toggle reads the logical state** | `Host.PanelAnchor` (`modules/Sim.lua:382`), the skin picker's `previewShown` (`core/SkinSetup.lua:446`), `SW:IsShown`, `B:Toggle`, the launcher | Compliant. The two mode readers are pinned only in instant mode (F2, F4, F5) |
| standalone-windows, *Fading in and out*, **Testing** (SHOULD: each routed toggle one live case pressed twice inside a fade-out) | `tests/test_fade.lua` covers `B:Toggle`, `SW:Toggle` | Compliant for the toggles; the mode routes are not toggles of the window and fall outside the SHOULD, so their cases are depth (P3) |
| standalone-windows, *Locking* (MUST from the v1.135.0 re-vendor), **Verification** | `tests/test_grip_lock.lua`, STATE-13, STATE-14, DEGRADED-18 | Compliant |
| preview-mode, **A minimized window keeps a marker**, the fold's own from v1.134.0 | `B.FoldMarker` → `W.Fold` `spec.marker` on both windows; no hand-built `modeBadge` left (`modules/SessionWindow.lua:693`, `modules/Browser.lua:1072`) | Compliant. The ledger's red `testBadge` remains only as the library-absent marker, where no fold exists, which the rule's own hand-built clause does not reach |
| preview-mode, *Sample characters*, rule 6 and the sample "you" (Sim minor 9) | `NS.SampleYouAs`, `NS.SampleCharacterOf`, `NS.SampleCrowdCharacterOf` | Compliant (anti-pattern #128 clear) |
| preview-mode, *The in-game simulator*: refusals, nothing sent or saved, clean stop, step panel on every start (#126), three surfaces onto one handler (#112) | unchanged since 2026-12-09; the panel now fades | Compliant |
| preview-mode, *Kept current at every release*: **coverage** | every display element the release adds is drawn in test mode, the preview or a scenario; the fade and the lock are chrome over the same data | Compliant; recorded here |
| *Kept current*: **currency** | no new game content; `modules/SampleItems.lua` unchanged since the 2026-12-09 per-client check | Compliant |
| *Kept current*: **fidelity** | no field, option or control a data set or step drives was removed; every scenario plays to its end headless (`tests/test_sim_e2e.lua`, both profiles green) | Compliant |
| anti-patterns #97, #118, #133, #134, #135 | as the rows above | Compliant |
| localization-§1 / §2 | no new string in a mode | Compliant |
| testing, *a test that cannot fail* | `test_sim_panel:220`'s anchor case cannot tell `FadeShown` from `frame:IsShown()` under the kit's instant fade | Partly: the case stays green if `PanelAnchor` went back to `IsShown` (F4, F5) |
| documentation | `docs/windows.md` *Fading in and out* names the logical readers but not that the mode routes fade | Doc line owed (P3) |
