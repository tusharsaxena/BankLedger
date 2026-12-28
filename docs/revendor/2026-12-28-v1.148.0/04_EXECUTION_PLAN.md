# Execution plan

One commit, RV-BL.

1. The payload whole, the provenance line, the prunes by `tools/prune-icons.lua`. The payload alone left the suite green.
2. Tests first, red without the row: `tests/test_fade.lua` (the fourth row, its default, a write through the schema seam,
   `W.ToolScale`, and an open console resized at once), `tests/test_schema.lua` (the stored path and the row counts),
   `tests/test_slash.lua` (the reset's row count) and `tests/test_panel.lua` (a composed row says its default once).
3. `toolScale = true` in `settings/Schema.lua`, `toolScale = 1` in `defaults/Profile.lua`. An added key, so no schema step.
4. Docs, and smoke rows PANEL-38 and PANEL-39.
