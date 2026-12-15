# Test and sim mode re-look, 2026-12-14: 02 Coverage

Focus: MIN-BL, the two windows folding to their title bar, and the marker in the folded layout. Rows
from `01_INVENTORY.md` 1.1. The addon is `retail+forever`; the fold and the badge have one code path
on both clients and the suite runs under both kit profiles, so every row below holds the same marks
in the Retail and WoW Forever columns. The per-client column pair is shown once, at the end.

Marks: `T` test mode (with the player's own click on the minimize mark), `P` the `/bl session`
preview, `S:<scenario>#<step>` a scenario through the real engine, `K:<file>:<case>` a headless
case only, `M:<ID>` a smoke row, `—` not covered, `n/a` cannot apply.

The fold itself is a player action on chrome, never data: test mode, the preview and every scenario
can be folded by the player at any point, so "reachable in a mode" (`T`, `P`, `S`) is true for every
mode row. The gaps below are therefore in the **K** and **M** columns, plus the docs.

## Ledger window

| # | Row | Mode source | Suites | Smoke |
|---|---|---|---|---|
| L1 | Folded, live: no badge, no strip | n/a (live) | K:test_minimize:"a click folds each window…" (no badge assertion) | M:LEDG-77 |
| L2 | Folded in test mode: strip down, `TEST MODE` in red | T | K:test_minimize:"the ledger window's mode strip hides with the body…" | M:LEDG-77 |
| L3 | Test mode **entered while folded** (the Master-controls box, `/bl test`, the launcher), through `LT:SetTestMode` | T | — (the case calls `B:UpdateTestStrip()` by hand) | M:LEDG-77 |
| L4 | Test mode **left while folded** by its switch: badge goes, no strip on expand | T | — | — |
| L5 | Test mode **ended by combat start** while folded | T | — (expanded only, test_browser:884) | — (COMBAT-4 expanded) |
| L6 | Folded under a **simulation**: cyan strip down, `SIM` in red | S:bank#1 (any scenario) | — (expanded only, test_browser:1067) | — |
| L7 | A simulation **started while folded** | S:any#prepare | — | — |
| L8 | A simulation **stopped while folded** (`/bl sim stop`, combat, a real bank): badge goes | S:any#stop | — | — |
| L9 | Expand under a simulation: the cyan strip returns with the current `SIM: <scenario>…` line | S:any | — | — |
| L10 | Expand in test mode: the amber strip returns, the badge goes | T | K:test_minimize:"the ledger window's mode strip…" | M:LEDG-77 |
| L11 | Tab switch and Insights repaint while folded, in test mode | T | K:test_minimize:"a tab switch while folded…", "an expand repaints the Insights pane…" (live data) | M:LEDG-77 (live) |
| L12 | Badge color under every skin | T | K:skin_facts:"the ledger's test badge" | — |
| L13 | Fold geometry read back under a secret | n/a (no secret reaches the window) | K:test_minimize combat case, plain numbers only | n/a |
| L14 | Degraded (no Widgets library): no fold, badge is the test-mode marker | n/a for the fold | K:test_browser:898 | M:DEGRADED rows |

## Session window

| # | Row | Mode source | Suites | Smoke |
|---|---|---|---|---|
| S1 | Folded, live session at a bank: no badge | n/a (live) | K:test_minimize:"a click folds each window…" (no badge assertion) | M:SESS-22 |
| S2 | Folded preview: strip down, `SAMPLE` in red | P | K:test_minimize:"the session window's preview strip hides…" | M:SESS-22 |
| S3 | Preview **opened on a folded profile** (`/bl session` with `sessionWindowMinimized` true): opens folded with `SAMPLE` | P | — | — |
| S4 | Folded under a **simulation**: cyan strip down, `SIM` in red | S:bank#1 | — | M:SESS-22 |
| S5 | A simulation **opening the session window on a folded profile** (the `OpenBank` step) | S:bank#1, S:guild#2 | — | — |
| S6 | A simulation **stopped while folded**: badge goes | S:any#stop | — | — |
| S7 | Expand under a simulation: the cyan strip returns with its line | S:any | — | M:SESS-22 |
| S8 | Badge color under every skin | P | — (not a skin_facts surface) | — |
| S9 | Badge clears the three marks at the minimum width | P | — | — |

## Totals

| | Rows | Mode-reachable (`T`/`P`/`S`) | K covered | K gap | M covered | M gap | n/a |
|---|---|---|---|---|---|---|---|
| Ledger | 14 | 11 (L2-L12) | 6 (L1, L2, L10, L11, L12, L14; L13 plain numbers only) | 7 (L3-L9) | 6 (L1, L2, L3, L10, L11, L14) | 6 (L4-L9) | L13 smoke, L14 fold |
| Session | 9 | 8 (S2-S9) | 2 (S1, S2) | 7 (S3-S9) | 4 (S1, S2, S4, S7) | 5 (S3, S5, S6, S8, S9) | none |
| Per client | Retail and WoW Forever identical: one code path, both kit profiles, smoke rows *Client: both* | | | | | | |

Every mode state is reachable by the player (no P2 gap); the gaps are depth (cases, smoke rows, docs).

## Event-driven features with no scenario step

None new. The fold is a chrome click, not an event; a scenario step that folded a window would drive
a player control and write the profile's folded state, which a simulation must never do
(preview-mode, *The in-game simulator*: no SavedVariables written). The events the focus does ride
(sim start, `OpenBank`, sim stop) already have steps; the gap is that no case or smoke row watches the
folded badge across them.

## The standards check (v2.132.0)

| Rule | Where | Verdict |
|---|---|---|
| preview-mode, *Preview / test mode*, **A minimized window keeps a marker** | ledger `testBadge` and session `modeBadge` shown while folded in any synthetic mode (`modules/Browser.lua:714-733`, `modules/SessionWindow.lua:611-630`) | Compliant. The badge carries the mode word only; the strip's scenario line is not shown while folded, which the rule allows ("the mode word or a badge") |
| preview-mode, **One marker per mode on screen** (SHOULD NOT, v2.87.0) | the badge hides when the strip shows (expanded) | Compliant; pinned for test mode and the preview, not for a simulation (L9, S7) |
| preview-mode, *Preview / test mode*, session-only | no state word folds the window; the folded state is the profile's | Compliant; the reason no held state word is proposed |
| preview-mode, *The in-game simulator*, nothing saved | no step folds; the fold's profile write is the player's click | Compliant |
| standalone-windows, *The minimize mark* (MUST at adoption, v2.132.0) | stock mark through one `W.Fold` per window, state in the profile, no size or position write, no secure child, D7 carve-outs | Compliant (adopted in MIN-BL; `tests/test_minimize.lua`) |
| anti-patterns #97 (*A test mode that does not say so*) | a layout that hides the strip while sample data stays visible | Compliant: folded, the sample data is hidden too, and the badge still shows |
| anti-patterns #118 (*Window chrome placed or built by hand*) | the strips stay docked under the title bar through the library | Compliant (unchanged) |
| anti-patterns #133 (the minimize mark) | — | Compliant |
| client-quirks-§2, *secret geometry* | the fold reads geometry back and guards with `IsSecret` | Compliant; the guard is tested with plain numbers only (L13, P3) |
| testing, characterization and *a test that cannot fail* | `test_minimize`'s mode cases | Partly: the "dataset change while folded" step calls `UpdateTestStrip` by hand, so it would stay green if `LT:SetTestMode` stopped repainting a folded window (L3) |
| localization-§1 / §2 | `NS.L["SIM"]`, `NS.L["SAMPLE"]`, `NS.L["TEST MODE"]` | Compliant (English-only deviation); the `locales/enUS.lua` header's call-site list omits the session badge (doc) |
| documentation | `docs/windows.md` names both badges; README Usage omits `SAMPLE` | Doc line owed |
