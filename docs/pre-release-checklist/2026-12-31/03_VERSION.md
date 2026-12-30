# BankLedger: version proposal, 2026-12-31

- Base: 2.2.0
- Proposed: **2.3.0** (minor); the owner confirms it
- Set by: 4ca7550 "RV-BL: re-vendor LibKa0s v1.148.0 and add Tool window scale" (a new setting, default key `toolScale`) and 3ee9fe0 "BL-169: Insights shows when the bank is used" (a new chart)
- Flags (default keys removed): none
- Breaking changes: none found. The one changed default, history kept 90 days instead of 30 (c8a8a41), has migration step v9.

## Every commit since 2.2.0-release

- 7d61242 README: correct test mode's gold rows; 2 questions saved: patch (player files changed, nothing new named)
- d343d76 Sync docs with the code 2026-12-30: counts, Window rows; 4 questions saved: none (touches only paths .pkgmeta ignores)
- 7b5ac7c TS-1: the sample ledger's busy hours no longer move with the clock: patch (player files changed, nothing new named)
- c8dd511 docs(debug-coverage): check the debug output, 2026-12-30: none (touches only paths .pkgmeta ignores)
- 260f42f Settings review 2026-12-30: 7 decisions await the owner: none (touches only paths .pkgmeta ignores)
- ea08cc4 Audit 2026-12-30 against standard v2.153.1: 3 Low findings: none (touches only paths .pkgmeta ignores)
- 28e83dd Re-vendor LibKa0s v1.150.0 (test kit 84): none (touches only paths .pkgmeta ignores)
- eb71141 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call: none (touches only paths .pkgmeta ignores)
- 39110c6 Smoke: the owner passed the 90-day retention check: none (touches only paths .pkgmeta ignores)
- c8a8a41 BL-01: keep history for 90 days by default: patch (player files changed, nothing new named)
- 87f5f7f R2-BL: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows: patch (reads as a fix, re-vendor or wording change)
- 94486f9 Smoke: the owner passed the 5 checks of the 2026-12-28 issue batch: none (touches only paths .pkgmeta ignores)
- 43de216 BL-171: mark sample exports and scale the export window with both settings: patch (player files changed, nothing new named)
- 3ee9fe0 BL-169: Insights shows when the bank is used: **minor** (raised from patch: a new Insights chart is something new a player can use)
- 4ca7550 RV-BL: re-vendor LibKa0s v1.148.0 and add Tool window scale: minor (adds default key(s) toolScale)
- a1e4a17 Link the README's License, Standard and Tests badges (LibKa0s#174): patch (player files changed, nothing new named)
- 493ee5d Re-vendor LibKa0s v1.145.0: no change in game: patch (reads as a fix, re-vendor or wording change)
- 00332e5 Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game: none (touches only paths .pkgmeta ignores)
- 011ac06 Showcase: publish to CurseForge: patch (player files changed, nothing new named)
- 623c521 Showcase: render the deck: none (touches only paths .pkgmeta ignores)
- b2df2c8 Re-vendor LibKa0s v1.143.0: no visible change: patch (reads as a fix, re-vendor or wording change)
- 82e99d0 Docs: the figure box in insights.md, and smoke check INS-23: none (touches only paths .pkgmeta ignores)
- ceb7fd7 Insights cards: the figure box look, a muted caption over a white figure on the skin's plain Card: patch (player files changed, nothing new named)
- abf5de9 Ledger window: no line under its tabs: patch (player files changed, nothing new named)

## Release notes

Drafted by the version step of this chain from the 24 commits above, de-AI pass done there. The owner has not edited them.

- Added an Insights chart, When The Bank Is Used, that shows the weekdays and hours you use the bank most<br>- Added **Tool window scale** to the **Window** tab in the settings. It sizes the export, simulator, skin picker and debug windows<br>- History is kept for 90 days by default, up from 30. If yours was set to 30 days, this update moves it to 90 once, and you can pick 30 again<br>- The export window tells you when its rows are test mode samples or come from the simulator

Perf sentence: none. The addon has a perf suite and it ran in the trial.
