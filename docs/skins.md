# Skins — Ka0s Bank Ledger

How Bank Ledger wears the collection's skins: the `LibKa0s-Skin-1.0` seam, what each surface paints,
the gate's facts and the intentional exceptions. The Skin tab's rows are in
[settings-panel.md](settings-panel.md) and the stored keys in [schema.md](schema.md); the hub's
summary is [ARCHITECTURE.md → Skins](ARCHITECTURE.md#skins). This page was the hub's `## Skins`
section until 2026-12-08, when it moved out under documentation-§3's hub rule.

Bank Ledger wears the collection's skins (skinning-§3; Ka0sAddonsCommonTasks
`docs/2026-10-29-SKINNING_ROLLOUT/`, items BL-01 to BL-04). Every visual element paints through the
`LibKa0s-Skin-1.0` facade with this addon as its **owner**, on Ka0s Loot History's pattern, member
for member.

- **The seam.** `core/SkinSetup.lua` registers the owner `"BankLedger"` (the folder name) at file
  load with its read and write seams (`NS.SkinChoice`, `NS.WriteSkinChoice`, both through
  `NS.Schema`), publishes `NS.Skin` (the owner's facade) and the call-site helpers `NS.SkinColor`,
  `NS.SkinRGB`, `NS.SkinEscape`, `NS.SkinPanelEscape` (the same escape for settings-page markup,
  gated on `Skin:GetIgnore`), `NS.SkinBar` (a bar of data in the skin's bar texture),
  `NS.QualityColor`, `NS.SkinPaintAce` / `NS.SkinPaintAceTree` / `NS.SkinOnRelease`. Its degraded arm
  answers every facade name from `NS.SKIN_FALLBACK`, a host copy of the Ka0s Default tokens this
  addon reads, which `tests/test_surface_parity.lua` holds to the library's values. It also
  registers two **owner tokens** (`NS.SKIN_TOKENS`, skinning-§1), colors this addon drew under Ka0s
  Default that no library token holds exactly, each following the nearest library role token in
  every other skin: `bl.gold` (a gold movement's pale gold, follows `sem.gold`) and
  `bl.qualityUnknown` (the Insights fallback for a quality the client has no color for, follows
  `sem.unknown`). The close control has none: BL-A1 retired `bl.closeRest` (and the stock look it
  served, which LibKa0s v1.81.0 retired from the library too). The choice is eight profile
  keys under `settings.appearance` ([schema.md](schema.md)): `.source` and `.skin`; the Scope's
  `.ignorePanel` (**Ignore settings panel**, on in a new profile) and `.ignoreFonts`
  (**Ignore fonts**), applied through `NS.ApplySkinIgnore` (`Skin:SetIgnore`, live both ways); the
  Font and texture overrides `.font` and `.texture` (an LSM key each, `""` for the skin's own),
  applied through `NS.ApplySkinOverride` (`Skin:SetOverride`, live); the Font outline `.outline`
  (`"all"` text, `"hud"` text only, the default since LibKa0s v1.83.0, or `"off"`; LibKa0s v1.82.0, ruling D-06), applied
  through `NS.ApplySkinOutline` (`Skin:SetOutline`, live, at load and on every profile event); and
  `.pickerSeen`, the first-run picker's memory. The library's Skin tab (key `Appearance`) on the
  General page, after History and before Keybindings, draws the first seven ([settings-panel.md](settings-panel.md)).
- **The first-run skin picker.** `NS.MaybeShowSkinPicker` shows the library's picker
  (`O.SkinPicker`, LibKa0s OptionsSkinPicker 1) while the profile's `pickerSeen` is false (on every
  profile, old and new: the rollout's ruling O3): two seconds after login on an AceTimer handle the
  stand-down cancels, and after every profile event. Never while the addon stands down; in combat it
  waits on a one-shot `PLAYER_REGEN_ENABLED` registration (see [data-flow.md → Event subscriptions](data-flow.md#event-subscriptions)). A pick only
  previews, and so do the Skin tab's font, texture, outline and Scope rows the picker repeats
  (LibKa0s v1.83.0); **Apply** and the gear save them through `NS.WriteSkinChoice`, and the close
  control and Escape put the stored look back. Its preview is test mode (`spec.preview`, LibKa0s
  OptionsSkinPicker 11, R6-PV): a picker that shows with test mode off and the ledger window closed
  turns test mode on (`LT:SetTestMode(true)`, which opens the window with the sample ledger), the
  eye turns it off and on, and every close (Apply, the gear, the close control, Escape,
  `NS.HideSkinPicker`) puts back the state the picker opened on. `enter` and `exit` are
  `LT:SetTestMode`, the path the Master controls checkbox and `/bl test` take, so the checkbox and the
  launcher follow and test mode's refusals apply (in combat it prints its own line); `exit` closes the
  ledger window only when the preview's own `enter` opened it, so a window the player opened stays
  open, and the close takes down a window the preview opened that is still up (a pull that ended
  test mode under the picker, or a restore whose start reopened a window the player had closed). `NS.HideSkinPicker` (the stand-down, and early in every profile event, before the new skin) takes it down without
  setting `pickerSeen`.
- **Repaint flow.** `NS.ApplySkinChoice` runs right after `NS:InitDB` (`addon:OnInitialize`) and on
  every profile event (`NS.OnProfileEvent`, `core/Database.lua`), applying the stored Scope and
  overrides with the stored skin, and from each Skin tab row with only its own half. It calls
  `Skin:SetChoice`, which resolves the skin, repaints every frame recorded for this owner and then
  fires `NS.Skin.OnLooksChanged`. What no primitive records subscribes there: the History table's
  cached cell, header and direction colors, its four tinted marks and the row tints' RGB and alpha, then a
  rebind of both pooled tables (`LT:Reskin`, which calls `SW:Reskin`); the filter bar's colored
  Direction and Quality option lists; Insights' palette and colors (`I:Reskin`). Nothing keys off `SETTINGS_CHANGED`. No reload, no OnUpdate, no events;
  `settings.alpha` stays whole-window opacity.
- **What paints what.** The three host windows (ledger, session, export modal) wear the skin's `Shell`
  with `noTopBar` and a `TitleBar` on their own bar, no line under it (R4-SEP), `Button` on the flat buttons,
  `Tab` on the ledger window's tabs with no line under the strip (standalone-windows), the library's `W.Footer` for its footer
  (no fill, the `divider` hairline, both lines `text.muted`; LibKa0s#89),
  `ScrollBar` on every scroll bar, `SortHeaderBar` on both tables' headers, `MenuFrame` (alt edge) on the
  row menu, and `Card` / `Panel` / `Divider` (`section.rule`) / `NS.SkinBar` in Insights. The row
  tints take `list.stripe` / `list.hover` RGB, and their alpha too while *Use the skin's stripe
  opacity* and *Use the skin's hover opacity* are on (the default, SD-SK-BL.1, the owner's R-2 of
  2026-11-20); unticked, the player's slider gives the alpha, and schema v7 kept every stored pick on
  its slider. Every tooltip line the addon writes takes a `gtip.*` token. On the ledger and session
  windows the close control is the host's own button (`B:MakeCloseButton`, 24×24) handed to `S.CloseButton` the way every other Ka0s close
  control is, with no opts and no host hover scripts (BL-A1, the owner's ruling): in every
  skin, Ka0s Default included, it takes `close.rest` at rest and `close.hot` under the pointer (Ka0s
  Default's gray and red), and a skin switch repaints it.
- **The title-bar marks (AD-86-BL, LibKa0s#86; standalone-windows, *Title-bar controls*).** All three
  windows build their marks with `LibKa0s-Widgets-1.0`'s `W.HeaderButtons`: the ledger and session
  windows through one helper, `B:HeaderMarks` (`modules/Browser_Chrome.lua`), and the export modal
  inside the library's `ExportWindow` (LibKa0s#159), with the library's own close. Left to right they read **minimize · settings · close**
  on the session window, **lock · minimize · settings · close** on the ledger window, the primary
  window (AF-HDR-BL; standalone-windows, *Which marks a window owes*, v2.115.0), and **close** alone on
  the export modal; the minimize mark is the library's stock one, laid by each window's fold (MIN-BL,
  see [windows.md](windows.md)), right-aligned from the bar's corner, `HEADER.PAD` (6) in and `HEADER.GAP` (6) apart, and
  `S.Header` places them on the band at the strip's own offsets (`hb.right`). On the ledger and
  session windows the close is `B:MakeCloseButton`, handed to the strip as its `makeClose`. It stays 24 px under the decline in
  *Documented deviations*, so the settings mark sits 36 px in from the corner. The settings mark is
  the library's, in an 18 px slot with the 12 px `settings` art: `icon.tint` at rest, `text.link`
  under the pointer and "Open settings" above it. Its click goes through LibKa0s-Core-1.0's
  `OpenSettings("BankLedger")`, which reaches the launcher's `openSettings` (`NS.Panel:Open`). No
  window opts out. The ledger window's lock mark is a `HeaderButtons` extra (`B:LockMark`), in an 18 px
  slot one `HEADER.GAP` (6 px) inward of settings: the `lock` art while `settings.locked` is true and `unlock` while it is false,
  "Unlock the windows" or "Lock the windows" above it, and its click `Sl:ToggleLock`, which runs
  `Sl:CliLocked`, the seam `/bl lock`, `/bl unlock` and the launcher's *Locked* entry reach.
  `HeaderButtons` reads a mark's art and words once, so `NS.Util.ApplyMasterFrame` repaints this one
  through the window's `paintLockMark` (`B:PaintLockMark`) every time the master chrome is applied:
  at build, on the *Lock frame* row's `onChange`, after either verb, on a profile switch. The art
  swaps through the mark's own `SetArt` (WidgetsHeader minor 3, RV124A-BL), which refits and crops it
  and keeps `GetArt` in step; only a mark without `SetArt`, or one whose `SetArt` cannot resolve the
  name, has its texture set by hand. The session
  window and the export modal are secondary windows and carry no lock (the lock still covers them).
  The addon builds no `DragHandle`, so the drag strip's marks do not apply. Degraded, with no
  `HeaderButtons`, each window keeps its close alone, 6 px in, and the lock is the checkbox's, the
  verbs' and the launcher's. `tests/test_title_bar.lua` pins the order, the offsets, the click, the
  lock mark's art, words and repaint, and the colors, and the degraded rung too: the close alone,
  `RIGHT` 6 px in, and no settings mark recorded.
- **The EllesmereUI provider.** The library's (`SkinEUI.lua`). With source `eui` and its gate holding
  (EllesmereUI's `RegisterSkin` and `EllesmereUIBlizzardSkin` loaded, third-party skins on, this
  addon not switched off in its list), EllesmereUI's facade paints the vocabulary it has; otherwise
  the addon wears its Ka0s skin and the Skin tab names the failing condition. Ka0s to EllesmereUI
  applies live; EllesmereUI back to Ka0s asks for a reload (the tab raises the library's popup; a
  profile event leaving an EllesmereUI that painted this session prints one `NS.L` line instead).
  The TOC's `OptionalDeps` names `EllesmereUI`, so it loads first when present. The read of
  `EllesmereUIDB` is the library's documented deviation, not this addon's.
- **Owners on every library surface.** Each LibKa0s factory is handed the owner in the form it reads:
  `opts.owner` for the filter-bar and export dropdowns (and the shared menu they open), the search
  box, its autocomplete list and both mode strips (`modules/Browser_Strips.lua`, `modules/SessionWindow.lua`);
  the descriptor's `addonName` for the debug console and its copy window (`core/DebugLogSetup.lua`)
  and the export modal and its copy window (`modules/Export.lua`); the Sim descriptor's `name` for the sim panel
  (`modules/Sim.lua`); the Options instance's `addonName` for the settings chrome. The console and
  the export copy window pass **no `applySkin`**, because a host hook owns the whole job and the
  library never paints over it. The settings page's own AceGUI acquisitions go through
  `NS.SkinPaintAce`, and the Profiles page's tree through `NS.SkinPaintAceTree`. The addon has no
  perf panel (`performance-§12`) and no HUD, so the rollout's one-time HUD style reset (O2) has
  nothing to reset here. `tests/test_skin_tools.lua` pins the tool surfaces.
- **The value gate.** The kit's `tests/_kit/test_skin_values.lua` (kit revision 50) fails on a typed
  color or client texture in every tracked file under `core/`, `modules/` and `settings/` that no kit
  category takes and no host row names (anti-pattern #107). `core/SkinSetup.lua` is out of scope, and
  a row that matches nothing fails. `tests/skin_facts.lua` holds this addon's facts: six rows (below),
  and `NS.SkinBar` as its one paint call of its own.
- **The switch test.** The kit's `tests/_kit/test_skin_switch.lua` flips each surface
  `tests/skin_facts.lua` declares between Ka0s Default and a probe skin that gives every token its
  own value, and fails a surface that draws the same. From kit revision 58 (LibKa0s v1.108.0) each
  setter family a surface draws (texture, color, font, shadow) has to move on its own, and a face
  that moves while no color is set on it fails. Every Insights data fill (the ranked bar's fill, a
  stacked segment, a back-to-back side, a split side, a strip column) is a plain Texture in the
  skin's bar texture and declares `expect = "texture"`, so a fill whose texture stops following
  fails even while its tint moves, and so does the window shell, which draws the skin's edge and art.
  The Insights bars and list rows are drawn through the pane's own renderers
  (`modules/Insights_Render.lua`), which set every label's color. The History store cell holds its
  color (`hold`): its hue is `C.StoreRGB`'s meaning, kept under every skin (skinning-§9), so only its
  face follows. The two row tint surfaces carry their `FromSkin` companions. Coverage is that list.

## Intentional exceptions

The gate's host rows (`tests/skin_facts.lua`): the four `C.StoreRGB` entries (`core/Constants.lua`,
cause `MC`, a meaning table under skinning-§9), the palette's guard for a skin with no
`chart.series` (`modules/InsightsWidgets.lua`, kit category `unreachable default`) and the panel
dump's vertex-color placeholder (`settings/Panel.lua`, kit category `not a color`). The kit's own
categories take every other typed value this addon keeps.

| File | What | Kit category |
|---|---|---|
| `core/Constants.lua` | `qualityHex(q)` in the Minimum quality option labels, the client's color on a stock settings page (on a skinned one `NS.SkinPanelQualityHex` answers the skin's `q.*`) | Hyperlink or quality color |
| `core/Namespace.lua` | `NS.PREFIX`, the cyan `[BL]` | Chat line (L13) |
| `settings/Slash.lua` | `\|cFFFFFF00` in the disabled-line fallback | Chat line (L13) |
| `core/CoreSetup.lua` | The fallback resize grip's art | A6 Blizzard art |
| `core/Util.lua`, `modules/LedgerTable.lua` | The class sheet, and the arrows and plus and minus art the marks fall back to | L10 art |

Outside the gate's reach, also on purpose:

- **Game-meaning colors** (the rollout's gap policy, rung 4): item quality (`q.*`, the client's values
  under Ka0s Default, byte for byte since LibKa0s v1.81.0), class colors on the Character column
  and the Insights per-character labels, and the coin and class art in text.
- **The store identity palette** `C.StoreRGB` (bank gold, warband cyan, guild magenta, bags gray):
  which store a row is, the same under every skin, the way Combat Trail's race window keeps its per-player colors. No
  token holds three of the four values (DECISIONS BankLedger D3; skinning-§9's meaning colors, the
  skin-defaults audit of 2026-11-20 recording it as an override).
- **Alpha literals** over token components (`NS.SkinBar(fill, r, g, b, 0.95)` in the Insights bars):
  the surface's opacity, the same under every skin, a fades-and-dims Leave (the owner's U-13 of
  2026-11-20). The legend chips stay flat colors, not bars.
- **Fonts.** The skin's face reaches every text the addon shows: the primitives draw their own and
  the addon's `GameFont*` FontStrings take it through `S.Font`, face only, at sizes relative to Ka0s
  Default's. Ka0s Default's face is Prototype (Oxanium until LibKa0s v1.82.0), so the addon's strings
  no longer read in Friz Quadrata; the skin's Font outline (`settings.appearance.outline`) outlines them
  on All text only, since its default is HUD text only and this addon has no HUD;
  with **Ignore fonts** on every string keeps its own face and size, the library's controls and tool
  windows included (their menus, strips, suggestion rows and labels; LibKa0s v1.81.0). The direction
  glyph keeps the mono face (`C.FONT_MONO`, for its ▲/▼, `debug-logging-§2`) under every skin; the
  close button's fallback × takes the skin's face like any other string (the skinning rollout's BL-02).
- **Blizzard's own frames stay stock** (skinning-§7): `GameTooltip`'s frame (only the lines are the
  addon's), the reset and purge `StaticPopup`s, the Settings window's chrome and footer Defaults
  button and the minimap button (LibDBIcon). Both resize grips name the owner, so their art is the skin's;
  the Blizzard grip art in `core/CoreSetup.lua` is the fallback's. The launcher tooltip's one host line, the record count, takes `gtip.subtle` (the 0.7 gray
  it drew).
