# 02 Candidates

Sources: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0`, the tag's `CHANGELOG.md` v1.134.0 block (*What a consumer owes*), `docs/api/Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md` and `docs/api/Options/version-41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2-docs.md`.

## A. Reached the addon on the re-vendor alone (delivered, not offered)

- **The library's own windows fade** (DebugLog 25, WidgetsCopyWindow 9, SimPanelRender 8): the debug console, its copy box and the sim step panel fade in and out with the defaults, and with this addon's setting once FF-2 registers it.
- **IconBrowser 5, OptionsSkinPicker 14**: the skin picker fades in.
- ExportWindow 2, PerfPanel 15 and WaypointArrow 5 arrive with the copy; this addon does not draw any of them.

## B. Host change required

1. **The fader and the Window tab** (WidgetsFade 1, `W.RegisterFade`, `W.FadeShow` / `W.FadeHide` / `W.FadeShown`; OptionsAppearance 9, `O.FadeRows`). Touches `defaults/Profile.lua`, `settings/Schema.lua`, `core/BankLedger.lua`, `modules/Browser.lua`, `modules/SessionWindow.lua`, `modules/Export.lua`. Additive (three new rows, new routing). Recommendation: adopt (plan call C8).
2. **The fold's mode marker** (WidgetsHeader 6, `W.Fold` `spec.marker`). Touches `modules/Browser.lua`, `modules/SessionWindow.lua`, `modules/Browser_Chrome.lua`. Replaces the hand-built red `testBadge` / `modeBadge` folded words. Recommendation: adopt (plan call C6).
