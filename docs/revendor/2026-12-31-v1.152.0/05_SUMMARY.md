# Summary: LibKa0s v1.151.1 -> v1.152.0

- **Base:** v1.151.1, from the provenance line. The minors are in `01_DELTA.md`. Test kit 84, unchanged.
- **Taken out:** the settings save box code this addon carried (`01_DELTA.md`, *Taken out here*).
- **Adopted, declined:** nothing.
- **Owed in game:** nothing new.
- **Gate:** `lua tests/run.lua` 2081 passed, 0 failed, 4 skipped on Retail, `--jobs 4` and `--jobs 1`; 2059, 0, 26 on WoW
  Forever. `luacheck` 0/0. Offline perf 0 over on both. Highest complexity 15.
