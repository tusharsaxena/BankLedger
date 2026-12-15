# 05 Summary: LibKa0s v1.133.0 -> v1.134.0

- **Tag:** v1.133.0 -> v1.134.0 (local tag, commit e977ef52), base from the provenance line (CLAUDE.md:49), agreeing with the last payload commit `3ae3954`. Per-file minors: WaypointArrow 4->5, WidgetsCopyWindow 8->9, WidgetsHeader 5->6, WidgetsFade new at 1, ExportWindow 1->2, DebugLog 24->25, OptionsAppearance 8->9, OptionsSkinPicker 13->14, IconBrowser 4->5, PerfPanel 14->15, SimPanelRender 7->8; kit revision 75->76.
- **Span bundle:** none owed. No base correction owed (Step 0 `ok`).
- **Free (class A):** the debug console, its copy box, the sim step panel and the skin picker fade, with the defaults until FF-2 registers this addon's setting.
- **Blocker (fixed in the re-vendor commit):** the Options degraded stub lacked `FadeRows`; it answers no rows.
- **Icons:** the `LibKa0s icons:` line kept at 21 names; nothing added. The prune removed every undeclared icon and every voice pack again. No README credit change.
- **Adopted:** the fader and the General > Window tab (FF-2) and the fold's mode marker (FF-3), on `feat/2026-12-15-fade-fold-marker`.
- **Declined / unreached:** none.
- **Gates:** before the copy, Retail 1951 passed / 0 failed / 4 skipped, Forever 1929 / 0 / 26, luacheck 0/0 in 139 files. After the copy and the stub fix, the same figures.
