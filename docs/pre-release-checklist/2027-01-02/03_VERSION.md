# BankLedger: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

- Base: 2.2.0
- Proposed: **2.3.0** (minor); the owner confirms it
- Set by: 1241f8e (new default keys `dateFormat`, `timeFormat`), 56bc286 (`rowHeight`), 4ca7550 (`toolScale`) and 3ee9fe0 (a new Insights chart)
- Raised from the commit words: 3ee9fe0 "BL-169: Insights shows when the bank is used", patch to minor, because a player can use the new chart
- Flags (default keys removed): none
- Breaking changes: none found. The one changed default, history kept 90 days instead of 30 (c8a8a41), has migration step v9.

## Every commit since 2.2.0-release

- 625e10b Record release checklist 2027-01-01: none (touches only paths .pkgmeta ignores)
- c897570 Smoke tests: the open release checks passed, the owner's word 2027-01-01: none (touches only paths .pkgmeta ignores)
- 709200c Pre-release: the owner's answers to the last list, 2027-01-01: none (touches only paths .pkgmeta ignores)
- 3a4c5e9 Sync docs with the code 2027-01-01: nine smoke rows and the minimap menu's entries: none (touches only paths .pkgmeta ignores)
- 1c5d1fb Record release checklist 2027-01-01: none (touches only paths .pkgmeta ignores)
- 51d886b Record automated tests 20270101-031041 for 2.3.0: none (touches only paths .pkgmeta ignores)
- e3a0969 Sync docs with the code 2026-12-31: drop an undated count of the settings rows: none (touches only paths .pkgmeta ignores)
- 6fbb81a Test and sim re-look 2026-12-31, third pass: nothing to fix: none (touches only paths .pkgmeta ignores)
- c0bfac3 Debug coverage 2026-12-31, third pass: nothing to fix: none (touches only paths .pkgmeta ignores)
- 0957350 Settings review 2026-12-31, third pass: the new window titles change no row: none (touches only paths .pkgmeta ignores)
- a11278f BL-63: write the session, export and copy window titles as name, dot, view: patch (player files changed, nothing new named)
- 2077511 BL-45: drop two hand-written counts from the docs: none (touches only paths .pkgmeta ignores)
- 3c79bc9 Pre-release: the owner's answers to the last list, 2026-12-31: none (touches only paths .pkgmeta ignores)
- ecf2f18 README: Date format, Time format and Row height (px) in the History tab section: patch (player files changed, nothing new named)
- c066331 Sync docs with the code 2026-12-31: how the Insights charts write days and hours: none (touches only paths .pkgmeta ignores)
- e8dc9af Test and sim re-look 2026-12-31, second pass: nothing to fix: none (touches only paths .pkgmeta ignores)
- 153152c Debug coverage 2026-12-31, second pass: nothing to fix: none (touches only paths .pkgmeta ignores)
- 77ed11f Settings review 2026-12-31, second pass: nothing missing, misplaced or misworded: none (touches only paths .pkgmeta ignores)
- 07b584e SC-1: the Insights charts follow Date format and Time format: patch (player files changed, nothing new named)
- 02acabc Audit against standard v2.154.0: two Low deviations, BL-45 and BL-63: none (touches only paths .pkgmeta ignores)
- 01f8c50 Docs: quirks catalogs restamped to standard v2.154.0, text unchanged: none (touches only paths .pkgmeta ignores)
- 858a7c5 Pre-release: the owner's answers to the second list, 2026-12-31: none (touches only paths .pkgmeta ignores)
- ddf9cef SB-SET: Re-vendor LibKa0s v1.152.0, and take out what the save box asked for: patch (reads as a fix, re-vendor or wording change)
- b0339b7 README: Tool window scale and the hours and weekdays charts; 2 questions saved: patch (player files changed, nothing new named)
- 81750f4 Sync docs with the code 2026-12-31: window floor, probe status, stale lines: none (touches only paths .pkgmeta ignores)
- 1313cde TS-1: the simulator suite reads what a held change and a guild close say: none (touches only paths .pkgmeta ignores)
- 029ccd7 Debug coverage 2026-12-31: the log explains the five likeliest reports: none (touches only paths .pkgmeta ignores)
- 7a20c6d DC-4 + DC-5 + DC-6 + DC-7: name the stores, the lists, the view and the skin picker: patch (player files changed, nothing new named)
- c241974 DC-1 + DC-2 + DC-3: name what a held bank change was about, one line per close: patch (player files changed, nothing new named)
- 828c951 SR-1: PANEL-32 no longer quotes the hover texts that were reworded: none (touches only paths .pkgmeta ignores)
- 0d46db2 Settings review 2026-12-31: one question about the Insights chart dates: none (touches only paths .pkgmeta ignores)
- cc026ce SR-9: Keep history for says its default: patch (player files changed, nothing new named)
- 38ecf5b SR-5: Interface's hover texts say their defaults, opacities read in percent: patch (player files changed, nothing new named)
- 81979b5 SR-1: Capture's hover texts say their defaults: patch (player files changed, nothing new named)
- c801115 SC-4: The register of what no setting changes: none (touches only paths .pkgmeta ignores)
- 1241f8e SC-1: Date format and Time format for the ledger window: minor (adds default key(s) dateFormat, timeFormat)
- 56bc286 SC-2: Row height (px) for the ledger and session tables: minor (adds default key(s) rowHeight)
- 6a5cf11 SL-1: Interface's Windows section is Ledger and session windows: patch (player files changed, nothing new named)
- c30f305 BL-62: peel two files past their size triggers and track the other eight: patch (player files changed, nothing new named)
- 56cd3a0 BL-58: the hub's Settings Schema, Launcher and stand-down sections spill: none (touches only paths .pkgmeta ignores)
- a50a278 BL-45: the last undated counts in .luacheckrc and docs/testing.md: none (touches only paths .pkgmeta ignores)
- 9f47a0e SIM:2026-12-30:TS-2: the per-day strip keeps today after the clocks go back: patch (player files changed, nothing new named)
- 0dd457e DEAD:modules/Sim.lua:RepaintMarkers: remove an export nothing reads: patch (player files changed, nothing new named)
- 8e12569 DEAD:modules/Browser.lua:_openTimer: remove an export nothing reads: patch (player files changed, nothing new named)
- bb16d07 Re-vendor LibKa0s v1.151.1: unsaved settings text is dropped with its profile: patch (reads as a fix, re-vendor or wording change)
- 8eba140 Pre-release: LibKa0s findings filed upstream: none (touches only paths .pkgmeta ignores)
- 6b9d250 Pre-release: the owner's answers of 2026-12-31: none (touches only paths .pkgmeta ignores)
- cc53503 Record release checklist 2026-12-31: none (touches only paths .pkgmeta ignores)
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
- 3ee9fe0 BL-169: Insights shows when the bank is used: minor (raised by hand: a new chart)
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

Drafted by the version step of 2027-01-01's first run, which also ran the de-AI pass over them. The owner has not edited them.

- Added **Date format** and **Time format** for the ledger window, with four ways to write a date and a 12-hour clock, and **Row height (px)** for the ledger and session tables. All three are on the settings' **Interface** tab
- Added an Insights chart, When The Bank Is Used, that shows which weekdays and hours you use the bank most
- History is now kept for 90 days by default, up from 30. If yours was set to 30 days, this update moves it to 90 once, and you can pick 30 again
- Added **Tool window scale** to the settings' **Window** tab. It sizes the export, copy, simulator, skin picker and debug windows
- Fixed the per-day Insights charts listing one day twice and leaving out the newest day after the clocks go back

The battery ran all four suites, so no perf sentence is needed.
