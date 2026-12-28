# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. The prune left the 21 declared icons and removed 362 sound files and the
  ten Forever files. No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`settings.toolScale`), in the re-vendor's own commit.
- **Later items:** BL-169 (heatmap) and BL-171 (export marker and scale, which ships with this one: until it lands, the
  export dialog keeps the Master scale alone). Nothing declined, so no issue was filed.
- **Owed in game:** PANEL-38 and PANEL-39, not run yet.
- **Gate:** `lua tests/run.lua` 2026 passed, 0 failed, 4 skipped on Retail; 2004, 0, 26 on WoW Forever; the same with
  `--jobs`. `luacheck` 0/0. Complexity: none over CCN 15.
- **Offline perf:** `exportFirstOpen` and `reportPanel` byte ceilings raised for the payload and the extra row (figures
  beside them in `tests/perf.lua`). `insightsFirst` was over by 1,525 bytes on Retail and 11,453 on WoW Forever before
  this re-vendor and is unchanged; BL-169 re-pins it.
