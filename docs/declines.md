# Adoption declines

What this addon was offered and declined to take, and why: library surfaces from LibKa0s, plus two
scope and process proposals the same issue sweep closed. One row per decline. This page exists so a
reader can review the whole set in one place without opening each GitHub issue.

None of these is a deviation from the standard. A decline that departs from a rule of the standard is
a row in `ARCHITECTURE.md` → `## Documented deviations`, and only there. Two such rows exist, and
both are linked under *Declines ratified elsewhere* below.

From the 2026-12-08 collection sweep on, a decline is recorded **here** and is never filed as a
GitHub issue (the owner's direction for that sweep). The rows sourced to an issue predate that
direction. Each issue is closed `state:will-not-do` and holds the full argument. Reopening a row needs
new evidence that its reasoning no longer holds, which is what its re-check column describes.

## Register

| Surface (major, member, tag) | Decided | Why declined | Source | Re-check |
|---|---|---|---|---|
| A `CURRENCY` ledger entry kind (scope, not a library surface) | 2026-07-31 | Currencies are permanently out of scope. The reserved `Kind.CURRENCY` member, its label, the ARCHITECTURE field note and the README FAQ answer were removed so nothing implies the feature is coming. | [#4](https://github.com/tusharsaxena/BankLedger/issues/4) (ledger row `DOC-02`) | An owner decision to bring currencies into scope |
| `LibKa0s-Debug-1.0` `D:ConsoleCheckbox()` (tag not recorded; decided in the 2026-08-01 adoption sweep) | 2026-08-01 | Its label matches this addon's but its tooltip does not, so adopting it rewrites a player-visible string nobody asked to change. It also bypasses the `state.debugConsole` schema row (`sessionOnly = true`), which is what makes the checkbox visible to `/bl list`, `/bl get` and the panel's Defaults button. The schema row stays. | [#6](https://github.com/tusharsaxena/BankLedger/issues/6) (ledger row `LIBKA0S-08`) | The library's checkbox learns to bind to a host schema row |
| `LibKa0s-Slash-1.0` `/bl list` grouping: port the host's `LIST_GROUP_ORDER` constant across (tag not recorded) | 2026-08-01 | Deleted rather than ported. The constant was itself the F-007 defect: it named a group that no longer existed and omitted `Master Controls`, so it was inert. The library groups in `allRows()` declaration order, which is the panel's order, so there is no second list to rot. | [#7](https://github.com/tusharsaxena/BankLedger/issues/7) (ledger row `LIBKA0S-14`) | None: the library has no equivalent and needs none |
| An upstream change to the standard or to `LibKa0s-Options-1.0` over the panel-refresh write seam (tag not recorded) | 2026-08-01 | No gap upstream. options-ui already states the rule (a slash `set` and a panel write take the single write seam, which owns the refresh), and the library's Options and Slash descriptors already ship and document the mechanism. This addon was not conforming, and it was fixed here. | [#8](https://github.com/tusharsaxena/BankLedger/issues/8) (ledger row `LIBKA0S-16`) | Evidence that the standard or the library text is actually ambiguous |
| `LibKa0s-Options-1.0` `RestoreAllDefaults`, `InlineButtonPair`, and the internal `runRefreshers` loop (tag not recorded) | 2026-08-01 | (1) This addon's global reset also clears the filter lists and the saved ledger view, which are not schema rows, and it is one implementation shared with `/bl resetall`. (2) `InlineButtonPair` lays out two action buttons. Here the partner is a schema slider, which is the library's `pairWith`. (3) The library's refresher loop does not report a failing refresher. That loss of diagnosability is accepted rather than forking the loop into a host copy (anti-pattern #47). | [#10](https://github.com/tusharsaxena/BankLedger/issues/10) (ledger row `LIBKA0S-22`) | `RestoreAllDefaults` gains a host hook for non-schema state, or the refresher loop starts reporting failures |
| Withdrawing the ratified `performance-§12` exemption (process, not a library surface) | 2026-09-08 | The exemption page's citations had drifted. The argument had not, and it was re-checked against the source and still held. The citations were repaired (`M4-24` of the 2026-09-07 remediation plan) and nothing else changed. | [#15](https://github.com/tusharsaxena/BankLedger/issues/15) (that plan's `M5-07`) | A re-run of `docs/performance.md`'s own sweep that contradicts the argument: an event or timer on a hot path that criterion (a) cannot absorb |
| `LibKa0s-Compat-1.0` (Compat minor 1, LibKa0s v1.55.0) in place of `core/Compat.lua` members | 2026-09-23 | A structural misfit. The major carries the secret seam and six spell and specialization readers. None of this addon's Compat members (guild name, money, store money, the container and guild-bank readers, the item resolver) is among them, and no call site would reach a member of the major. The major's own design spec says so. | [#20](https://github.com/tusharsaxena/BankLedger/issues/20) (`docs/revendor/2026-09-23-v1.55.0/03_DECISIONS.md`, C3) | The first spell, specialization or secret-value reader this addon needs, or a Compat minor that adds a container, guild-bank or money reader |
| `LibKa0s-Export-1.0` `Serialize` + `Window` (new major, v1.129.0) | 2026-12-08 | Outside the owner's #122 adoption scope, which is Loot History alone. `modules/Export.lua`'s CSV contract and its two-data-set modal work and are tested, so a whole-module swap risks CSV byte drift for no defect. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | An owner ruling that brings this addon into the Export adoption |
| `LibKa0s-Recipes-1.0` (new major, v1.127.0) | 2026-12-08 | No recipe, profession or gathering surface: the addon records bank movements. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A feature that needs recipe or gathering data |
| `LibKa0s-Core-1.0` `Core.PixelStop` / `RefreshPixels`, `LibKa0s-Widgets-1.0` `Footer{ pixelStopAt }` (v1.129.0) | 2026-12-08 | Both windows are UIParent-parented, so no chrome sits under a frame this addon does not own and nothing is retired. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A window docked inside a Blizzard or third-party frame |
| `LibKa0s-Widgets-1.0` `place = { width }` (WidgetsDragPlace 3, v1.129.0) | 2026-12-08 | Not a `spec.place` host; there is no width workaround to retire. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A drag handle with a place spec |
| `LibKa0s-Widgets-1.0` header mark `SetTint` (WidgetsHeader 4, v1.126.0) | 2026-12-08 | The marks rest at the skin's `icon.tint`, the library default; no host rest tint exists. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A mark that needs its own rest color |
| `LibKa0s-Options-1.0` function tooltips (OptionsWidgets 47, v1.129.0) | 2026-12-08 | Every settings tooltip is static text. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A tooltip that reads live state |
| `LibKa0s-Options-1.0` `O.ROW_VSPACER` for the `4` after Clear all (#127 Tier C, v1.129.0) | 2026-12-08 | Kept: it ends the Filters tab with nothing below it; the two sites between a note or list and a control were converted. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A control drawn under Clear all |
| `LibKa0s-Options-1.0` `lib.CreateMediaPicker` (OptionsMedia 5, v1.129.0) | 2026-12-08 | No host-built media picker. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A media picker drawn outside a schema row |
| `LibKa0s-Slash-1.0` descriptor `isPerfHeld` (Slash 24, v1.129.0) | 2026-12-08 | No `perf` hold exists under the ratified `performance-§12` exemption, so the refusal could never fire. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | The exemption withdrawn and a perf harness wired |
| `LibKa0s-DebugLog-1.0` descriptor `unchangedSuffix` (DebugLogGates 2, v1.129.0) | 2026-12-08 | No change-gated debug line and no host quiet-pass counter. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A `DebugChanged` call site |
| `LibKa0s-Skin-1.0` `Escape(token, text, owner)` (Skin 19, v1.129.0) | 2026-12-08 | `NS.SkinEscape` answers an opening color prefix (nil for a colorless token) that callers close, and `NS.SkinPanelEscape` adds the panel's Ignore gate; `Escape` wraps text, a different contract. The degraded facade does carry `S.Escape` for parity. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | Call sites moved to whole wrapped strings |
| `LibKa0s-IconBrowser-1.0` `req.fileIdOnly`, `onPickerOpen` / `onPickerClose` (IconBrowser 4, v1.129.0) | 2026-12-08 | No icon browser and no icon-pick setting. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | An icon-pick setting |
| Test kit revision 72 `M.__hooks()` / `M.__fireHooks()` | 2026-12-08 | The one one-way hook (`GuildBankFrame`'s OnShow and OnHide) is on the host mock's own fake, fired by `__openGuildBank` / `__closeGuildBank`; the kit recorder does not see it. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | The guild bank fake moved onto the kit's frames |
| Test kit revision 71 `Kit.run{ afterSuite }` | 2026-12-08 | No suite holds a per-suite resource the leak gate needs released. | [`revendor/2026-12-08-v1.129.0/03_DECISIONS.md`](revendor/2026-12-08-v1.129.0/03_DECISIONS.md) | A suite whose leak check needs a release |

The 2026-12-08 decline of `LibKa0s-Sim-1.0` `panel.close = false` (Sim 7, v1.129.0) was reversed on
2026-12-09 when its re-check fired: the test and sim mode re-look
([`test-sim/2026-12-09/`](test-sim/2026-12-09/03_FIX_LIST.md), item TS-3) pinned the step panel, so a
running session keeps a marker after the ledger window closes.

## Declines ratified elsewhere

Two declines depart from a rule of the standard. Each is therefore a `## Documented deviations` row in
`ARCHITECTURE.md`, which is the only place a deviation is ratified, and is not repeated here:

- `LibKa0s-Perf-1.0` and the performance harness: the `performance-§12` row, argued in
  [#9](https://github.com/tusharsaxena/BankLedger/issues/9).
- `LibKa0s-Core-1.0` window chrome (`MakeCloseButton`): the `standalone-windows` row, argued in
  [#5](https://github.com/tusharsaxena/BankLedger/issues/5).
