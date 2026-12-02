# 02 Candidates (BankLedger): LibKa0s v1.114.0 -> v1.124.0

Source: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry
`"addon": "BankLedger"` (one scan, then one skeptic pass that refuted, corrected and added). Line numbers
below were re-verified against the tree after the re-vendor commit (RV124-BL), before RV124A-BL changed it.

## followgrowth: Tooltip minor 2 `FollowGrowth` for the item-link row tooltips

- **Library:** LibKa0s-Tooltip-1.0 minor 2 (v1.123.0). `libs/LibKa0s/Tooltip.lua` `lib.FollowGrowth`
  (Replace on each `OnSizeChanged` while `el` owns the shown tooltip, plus one next-frame pass through
  `C_Timer.After`; two `HookScript`s per tooltip, ever). `__solveBeside` clamps the top with the height
  it reads at placement time and pins a TOP corner. Docs: `LibKa0s/docs/api/Tooltip/version-2-docs.md`.
- **Evidence (before):** `modules/LedgerTable.lua:612-618` and `modules/SessionWindow.lua:401-405` each
  run `SetHyperlink`, `Show` and one `TipBeside`, and nothing afterwards.
- **Change:** after `TipBeside` in both item-link branches, `NS.Util.TipFollow(tip, self2)`, which calls
  `Tip.FollowGrowth` behind a `type(...) == "function"` check.
- **Defect it fixes (skeptic's correction):** not drift. An uncached item hovered low on the screen grows
  past the bottom edge from a top clamped with the short height, and a refill that widens it can stop
  fitting the side chosen. Replace re-clamps and re-picks the side.
- **User visible:** yes. **Effort:** S. **Risk:** low (the kit's recording `C_Timer.After` is already in
  `tests/wow_mock.lua`). **Both passes:** adopt.

## hidefor: Tooltip minor 2 `HideFor` in the OnLeave handlers

- **Evidence (before):** an unconditional `GameTooltip:Hide()` in `modules/Browser.lua:269-271` and
  `:775`, `modules/LedgerTable.lua:630` and `:772`, `modules/SessionWindow.lua:413`, `:473` and `:509`,
  and `modules/InsightsWidgets.lua:443` (`hideTooltip`, used by 11 `SetScript("OnLeave")` sites).
  Library: `Tooltip.lua` `owns()` (GetOwner by identity, else `IsOwned`) and `lib.HideFor`.
- **Change:** `NS.Util.TipHide(el)` calls `Tip.HideFor(GameTooltip, el)` when the library has it and the
  old unconditional `Hide` otherwise; every leave closure and `hideTooltip` call it with the element.
  Every site's tooltip owner is the element that gets the leave.
- **User visible:** no (a leave no longer hides a tooltip something else has since taken over).
  **Effort:** S. **Risk:** low. **Both passes:** adopt.

## placeor: Tooltip minor 2 `PlaceOr` replaces the host's place-or-attach-above wrapper

- **Evidence (before):** `core/Util.lua:402-447`: `tipLib`, `attachAbove`, `Util.TipBeside` and
  `Util.TipAttached`. Callers: `Browser.lua:266,773`; `InsightsWidgets.lua:433`;
  `LedgerTable.lua:618,627,770`; `SessionWindow.lua:405,410,471,507`. Library: `lib.PlaceOr`
  (body = `PlaceBeside or PlaceAttached`, chrome = `PlaceAttached`, then BOTTOM on TOP + `TIP_GAP`,
  answering `"attached"`, remembered as one call for `Replace`).
- **Change:** `Util.TipBeside` becomes `PlaceOr(tip, el, "body", group)` and `Util.TipAttached`
  `PlaceOr(tip, el, "chrome")`, behind a feature check; the hand chain stays for a Tooltip 1 copy or no
  library. The fallback now answers `"attached"` (one assertion re-pinned; no caller reads it).
- **User visible:** no; placement is identical (skeptic's correction). The gain is one documented rule,
  and `Replace` (which `FollowGrowth` runs) re-runs the whole chain. **Effort:** S. **Risk:** low.
  **Both passes:** adopt.

## headersetart: WidgetsHeader minor 3 `btn:SetArt` for the lock mark's face

- **Evidence (before):** `modules/Browser_Chrome.lua:106-127`: `lockArt()` and a hand-written
  `btn.icon:SetTexture(path)` in `B:PaintLockMark`. Library: `WidgetsHeader.lua` `setArt` (resolves
  through `artOf(owner, icon)`, refits and crops, records `__art`). The Widgets doc forbids setting a
  mark's texture by hand. Coverage: `tests/test_title_bar.lua` reads `lock.icon.__texture`.
- **Change:** `PaintLockMark` calls `btn:SetArt(icon)` when the mark has it, and draws `lockArt` by hand
  only when it does not or `SetArt` answers false. `lockArt` keeps its `NS.Icon("lock")` and
  `NS.Icon("unlock")` literals, which `tests/test_marks.lua`'s name scan reads.
- **User visible:** no. **Effort:** S. **Risk:** low. **Both passes:** adopt.

## showlines: Tooltip minor 2 `ShowLines` for the plain line tooltips

- **Evidence:** `Browser.lua:260-267`, `Browser.lua:744-774` with `SessionWindow.lua:503-507`
  (`B.AddStripTip`), `InsightsWidgets.lua:427-441,479-483` (`besideTip`).
- **Change considered:** build these through `Tip.ShowLines(el, title, lines, kind, opts)`.
- **Both passes:** skip. A degraded install still needs the addon's own fill path, `ShowLines` wraps
  the title where the strip title is an unwrapped line today, and the Insights tips colour from
  `W.TIP_*` rather than a skin owner. Effort M for about 15 lines.

## Checked and not applicable

`Core.PixelSize` (no pixel math outside `libs/`); TooltipBlock (every tooltip the addon fills is one it
owns at `ANCHOR_NONE`; no `TooltipDataProcessor`); `O.IconChooser`, `IB.Lease`, `IB.Resolve` (no icon
setting); the DragHandle place spec and the rest of #120 (no DragHandle; the windows move by their title
bars); `shownWhen {all=}` (no `shownWhen` rows); header mark badge and shown state (the lock mark has
neither); Feed (no toast host); the banner's fourth act (no acts passed); ForeverDB minors 2-4 (the
feature was removed in the v1.115.0 run); Verdict and VerdictSettings (no gear judging); `Sim:Cover`
(one seam table, already wrapped); the kit's `keybindThroughTab` mock (never swapped here).
