# 04 Execution plan

- **R8B-RV1** (this re-vendor): payload, provenance line, the Lock frame tooltip re-pin (3g), the standards reference refreshed to v2.134.0 (quirks blocks restamped; content unchanged between v2.133.0 and v2.134.0).
- **R8B-GRIP** (candidate 1): characterization cases first for the ledger and session windows (locked: grip hidden and a press refused; unlock: shown; fold and expand while locked: hidden; lock while closed then open: hidden; a profile switch), then `isLocked = Util.IsFrameLocked` on both `NS.MakeResizable` calls, `grip:Sync()` in `Util.ApplyMasterFrame`, and the degraded grip in `core/CoreSetup.lua` honoring `isLocked` with a `Sync`. Smoke rows, docs. Own commit.
