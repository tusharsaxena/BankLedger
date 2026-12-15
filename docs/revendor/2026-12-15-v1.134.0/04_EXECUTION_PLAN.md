# 04 Execution plan

- **FF-1** (this re-vendor): payload, provenance line, kit revision 76, the Options stub's `FadeRows` (3g blocker), the standards reference refreshed to v2.133.0 (quirks blocks restamped; content unchanged).
- **FF-2** (candidate 1): characterization cases first, in instant and stepped fade mode, for the ledger window, the session window and the export modal (shown at resting alpha, hidden after fade-out, reversal, toggle reads the logical state); then `general` fade keys in `defaults/Profile.lua`, the Window tab rows from `O.FadeRows`, `W.RegisterFade` in OnInitialize, every show and hide of the three windows through the fader. Own commit.
- **FF-3** (candidate 2): the ledger window's and session window's folded mode words move to `W.Fold`'s `spec.marker`; the hand-built badges deleted; the existing fold-marker cases adjusted to the library's surface. Own commit.
