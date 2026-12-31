# Windows

Two standalone windows, both plain non-secure frames sharing one skin seam (`B:ApplySkin`) and one
close-button factory (`modules/Browser_Chrome.lua`), each with its own persisted geometry carve-out.

**Both wear the player's skin** (skinning-§3; [skins.md](skins.md)).
`B:ApplySkin` hands the frame to the owner's `Shell` (`NS.Skin.Shell`, LibKa0s-Skin-1.0) with
`noTopBar`, and each title bar paints its own fill and title through `NS.Skin.TitleBar`; the export
modal (LibKa0s-Export-1.0's `ExportWindow` since IR-R-BankLedger, LibKa0s#159) gets the same two on
its first open, from the descriptor's `onShow` in `modules/Export.lua`, and its close is the
library's. No window draws a line under its title band (R4-SEP, as the Skin Tester's
showroom): the ledger and session windows keep a 1px `dividerBar` frame under the bar, with nothing
drawn on it, because the ledger's tab strip anchors to it. Each then hands its header to
`NS.Skin.Header` (R5-WIN of the smoke round 5): the bar takes the band's rect (`S.Band`, Shell's own
inset and `title.height`, so no body color shows between the edge and the band in any skin), and the
title (by `title.align`) and the close are anchored to the band at y 0, its middle. Under Ka0s Default that is
the edge these windows always wore (the 1px black border, the 1px light-gray line just inside it and
the gold title) plus the skin's `title.bg` band on the title bars (a dark gold gradient) and
`list.header.bg` on the table headers (DECISIONS BankLedger D6). The ledger window also takes the
skin's `Tab` on its tabs, and its footer is `LibKa0s-Widgets-1.0`'s `Footer` (below), painted for
this owner. Every frame is recorded for this
addon's owner, so a skin switch repaints it live; the pooled rows and the tinted marks are redone by
`NS.Skin.OnLooksChanged` listeners. Without the library the degraded facade's `Shell`
routes to `core/CoreSetup.lua`'s pre-library `NS.ApplySkin`, which draws the same Ka0s Default edge.
`B.SKIN` keeps only the layout heights; no color lives there.

The debug console and its copy box are a third and a fourth standalone frame, but they are the
**library's** — `LibKa0s-DebugLog-1.0` draws them, painted for this addon's skin owner because the
descriptor passes `addonName` and **no** `applySkin` (DebugLog minor 22). What it does not pass
either is a close-button factory: those two windows close with the library's own 18×18 control, not
the 24×24 one `B:MakeCloseButton` builds for the ledger and session windows. `standalone-windows`
draws the line there — the edge is the skin's on every Ka0s window, the close control on a
library-drawn window belongs to the library — and the point of it is that a user comparing two Ka0s
consoles side by side sees one collection's diagnostics surface, not five different ones.

Both factories now draw the **same mark**, from opposite directions. `LibKa0s-Media-1.0` ships the
collection's `close` icon; the library resolves it for its own windows once the descriptor passes
`addonName`, and `B:MakeCloseButton` resolves it through `NS.Icon` for these two. Neither deleted
what it drew before: without LibKa0s the library falls back to a multiplication sign and this addon
falls back to its own 24pt ×, and both windows still close. The sizes still differ on purpose — an
18×18 control on a 30px library title bar, 24×24 on this addon's 30px one. `B:MakeCloseButton` hands
its button to the skin's `CloseButton` the way the library's own control does, with no opts
and no host hover scripts (BL-A1, the owner's ruling): in every skin, Ka0s Default included, the
primitive draws `close.rest` at rest and `close.hot` under the pointer, so the colors match too. See
[media.md](media.md).

**Master scale, master alpha and `Lock frame` are one seam, not per-window settings.** Every movable
frame this addon builds — the ledger window, the session window and the export modal — calls
`NS.Util.ApplyMasterFrame(frame)` at construction, after its own `SetMovable(true)` (the export
modal, built by the library, on every open, from its descriptor's `onShow`), and
`NS.Util.ApplyMasterChrome()` re-applies all three across the set whenever one changes. `Lock frame`
*is* `SetMovable(false)`, which the client makes `StartMoving` a no-op against, so there is no second
guard in any drag handler to keep in step. The export modal passes `keepScale`: the library sets its
scale, Master scale times Tool window scale (BL-171). The same pass syncs each window's resize grip, hidden
while locked (below). Master opacity is clamped up to `NS.Constants.MASTER_ALPHA_MIN`
on the way in — a stored `0` would be an invisible window with no way back to the panel that set it.
The ledger window's title bar carries a lock mark onto the same stored value (`lock` art while
locked, `unlock` while not; its click is `Sl:ToggleLock`), which `ApplyMasterFrame` repaints whenever
it re-applies the chrome; `/bl lock` and `/bl unlock` write it too (AF-HDR-BL, see
[ARCHITECTURE.md](ARCHITECTURE.md) ▸ *The title-bar marks*).
See [settings-panel.md](settings-panel.md) → *Master controls*.

**Fading in and out** (standalone-windows, *Fading in and out*, WowAddonStandards v2.133.0;
LibKa0s#98, FF-2). The ledger window, the session window and the Export dialog show and hide through
LibKa0s-Widgets-1.0's fader, by three helpers in `core/Util.lua` that every show and hide in those
owners goes through: `NS.Util.FadeShow` (a fade-in from 0 to the resting alpha, or the reversal of a
fade-out under way), `NS.Util.FadeHide` (a fade-out, then the real Hide, whose `OnHide` saves the
geometry as before) and `NS.Util.FadeShown` (the **logical** state, false from the first frame of a
fade-out). `B:Toggle`, `SW:Toggle`, `SW:IsShown`, the launcher's *Show window* check, the skin
picker's preview, the step panel's dock and `NS.Util.ApplyVisibility` all read the logical state, so
a second press during a fade-out brings the window back rather than hiding it again, and the
visibility rule never remembers a window the player was already closing. The **resting alpha is
Master alpha**: each fader is attached with `alpha` reading the clamped `settings.alpha`, and
`ApplyMasterFrame` tells a faded window through `SetRestingAlpha` instead of a bare `SetAlpha` (which
the next fade would overwrite). The config is the General > Window tab's three fade rows
(`settings.fade`, `settings.fadeIn`, `settings.fadeOut`), registered once by
`NS.Util.RegisterFadeConfig` from `addon:OnInitialize`; the library's own windows (the debug console,
its copy box, the step panel, the skin picker) read the same config, and take their size from the tab's
fourth row, Tool window scale (`settings.toolScale`, LibKa0s#167). None of these windows is secure,
so each fades both ways in combat too. Escape (`UISpecialFrames`) still hides at once, with no
fade-out. Without the library, or on a copy older than LibKa0s v1.134.0, the three helpers fall back
to a plain Show and Hide. Rows, bars and strips inside a window are not windows and never fade.
Test mode, the skin picker's preview and a simulation open and close the windows through the same
`B:Show` / `B:Hide` and `SW:Show` / `SW:Hide`, so they fade too, and the preview's own check and the
step panel's dock read the logical state: `tests/test_fade.lua`'s two mode-route cases and
`tests/test_sim_panel.lua`'s two fade cases pin it (TS-1 and TS-2, `docs/test-sim/2026-12-16/`).

**Both windows fold to their title bar** (MIN-BL; standalone-windows, *The minimize mark*,
WowAddonStandards v2.132.0). Each title bar carries `LibKa0s-Widgets-1.0`'s stock minimize mark
(`HeaderButtons`' `spec.minimize`), laid by one `W.Fold` per window (`B:NewFold` and `B:HeaderMarks`'
`opts.fold`, `modules/Browser_Chrome.lua`): the ledger window reads lock · minimize · settings · close
and the session window minimize · settings · close. Folded, a window takes its title band's height
and hides its body and its resize grip, and stays on screen and draggable by its title bar; the mark
swaps to the expand face, *Expand window*. The ledger window's body is its tab strip, filter bar,
active pane and footer; the session window's is its rows' pane. Both windows' mode strips hide with
the body, and the fold's own marker says the mode in the title bar instead (`TEST MODE` or `SIM` on
the ledger window, `SIM` or `SAMPLE` on the session window; preview-mode, *A minimized window keeps a
marker*). The marker is `W.Fold`'s `spec.marker` (WidgetsHeader minor 6, LibKa0s v1.134.0; FF-3),
built by `B.FoldMarker` (`modules/Browser_Chrome.lua`) from each window's mode reader and its words
through `NS.L`: the word sits 10 px right of the title in `GameFontNormalLarge`, in the skin's
`strip.test` (amber) or `strip.sim` (cyan) color, repainted on a skin switch, and the fold keeps the
docked strips hidden while it shows. `B:UpdateTestStrip` and `SW:UpdateTestStrip` call
`fold:RefreshMarker()` on every mode change. Neither window builds a word of its own any more; the
ledger window's red `TEST MODE` badge is left as the library-absent marker alone (no Widgets, so no
strip and no fold). A click
first pins the window by its top-left where it stands (`B.PinTop`), so the title bar never moves.

- **The folded state is the profile's, like Lock**: `settings.windowMinimized` and
  `settings.sessionWindowMinimized`, both false by default, so an existing profile opens expanded.
  A window comes back folded after a hide, a bank close and a `/reload`, and a profile switch lays it
  out from the new profile (`ApplyGeometry` re-lays the fold, `B.ReapplyFold`).
- **A fold never changes the saved size or position.** The fold sets no height itself
  (`resize = false`); its `onFold` remembers the expanded height on the frame (`B.FoldHeight`), and
  `SaveGeometry` writes that height while folded (`B.SavedHeight`), so every save in the table below
  keeps the size the player chose.
- **Neither window hosts a secure child**, so both fold and expand in combat.
- **Carved out** (ruling D7): the Export modal, a companion of the ledger window, and the library's
  copy window carry no minimize mark. The library's debug console carries its own (LibKa0s v1.133.0,
  LK-139), with its state kept for the session.

`tests/test_minimize.lua` pins the mark, the fold and expand, the persisted state, the saved geometry,
combat, the strips and the tab panes. It also pins the folded title bar's mode word through every mode
that draws data (`docs/test-sim/2026-12-14/`): a simulation on a folded ledger window, a simulation
opening the session window folded, test mode turned on and off while folded, the session preview
opened on a folded profile, combat ending test mode while folded, and the fold's geometry guard under
kit secrets.

**When geometry is written matters as much as what is written**, and the obvious answer is wrong. The
natural call sites — the end of a drag, the end of a resize — fire at the end of an *interaction*,
and the resize one is easy to miss outright: releasing the grip a pixel outside a 16×16 button never
delivers its `OnMouseUp`. Miss it and the geometry lives only in the frame, which survives every
`Hide`/`Show` — so it looks perfectly persistent for a whole game session and is gone on the first
`/reload`. Worse, the in-memory frame masks the fault: the window keeps its place all session
*without SavedVariables ever being read back*, so the save path is never exercised and never seen to
be broken.

Both windows therefore anchor the save to moments that are **guaranteed**, through the same two
method names:

| Seam | Runs |
|---|---|
| `SaveGeometry()` | Every `OnHide`; `PLAYER_LOGOUT`; plus drag-stop and resize-stop, which keep the stored value current mid-session |
| `ApplyGeometry()` | Once, when the frame is built on first show |

**The resize grip is LibKa0s-Core's.** Both windows call `NS.MakeResizable(frame, { minWidth, minHeight,
onResizeStop, isLocked })`, the `core/CoreSetup.lua` seam over `Core.MakeResizable`. It makes the frame
resizable, bounds it at the window's floor and draws the grip in the bottom-right corner, 1px inside
the edge. The ledger window also passes `gripParent = frame.footer`, so its grip is built on the
footer, in the footer's corner, which is the window's (LibKa0s#89). *Resize-stop* above is the grip's `onResizeStop`, which runs once per release and runs
`SaveGeometry()` and then the table refresh. Neither window passes `onResize`: it also runs on every
`OnSizeChanged`, so a save there would write on every drag tick and make `ApplyGeometry()` and
*Reset position* write geometry. The tables re-flow live through their scroll frames' own
`OnSizeChanged`. **A locked window hides its grip** (R8B-GRIP, the owner's ruling of 2026-12-16;
standalone-windows, *Locking*; Core minor 22): `isLocked = NS.Util.IsFrameLocked`, the same
`settings.locked` read the drag's `SetMovable` takes, so while *Lock frame* is on the grip is hidden
and a press on the corner is refused. `NS.Util.ApplyMasterFrame` calls `grip:Sync()`, so every lock
route (the padlock, `/bl lock` and `/bl unlock`, the launcher's *Locked*, the checkbox, a profile
switch, copy or reset) moves it, and the frame's `OnShow` re-reads it, so a window opened while
locked shows none. `W.Fold` keeps a locked grip hidden on expand, and `W.Footer`'s right inset
follows the grip's shown state. With the library absent, the seam's fallback is the pre-library grip
(2px inset, no pressed art); it still saves on release and honors `isLocked` the same way.

`SaveGeometry()` refuses to write a point-less table — one would make `ApplyGeometry()` fall through
to the default and silently discard a real position — and `ApplyGeometry()` clamps a restored size to
the window's floor on the way *in* as well as out, so a size saved against an older column set (or a
hand-edited SavedVariables) cannot reopen a window too small to read. The ledger window's floor
follows the **Time format** setting: the 12-hour clock's wider Time column raises it by 18 px, and
`B:SyncMinWidth` (`modules/Browser_Chrome.lua`) moves the grip's bounds and widens a window that is
now too narrow.

| Window | Frame | Opened by | Contents |
|---|---|---|---|
| Ledger | `BankLedgerWindow` | `/bl show`, the minimap button | History table + Insights, over one filter bar; each tab keeps its own filter state and saved view |
| Current Banking Session | `BankLedgerSessionWindow` | a bank frame opening (`SessionChanged`), or `/bl session` | One slim table of this visit's movements |

**Every title is the bare name, then the view** (standalone-windows, *Title text*; BL-63), built from
`NS.BRAND_SHORT` and never the brand: *Bank Ledger* on the ledger window, *Bank Ledger · Current Banking
Session*, *Bank Ledger · Export History* or *Bank Ledger · Export Insights* on the export dialog, and
*Bank Ledger · Export (Ctrl+C, then Esc)* on its copy window. `modules/Export.lua` owns both export titles.

**The ledger window's chrome stacks in the standard's order** (`standalone-windows`, *Window chrome
geometry*): the title bar (30), the mode strip while one shows (`TEST_STRIP.HEIGHT`, 18), the tab
strip, the filter bar, both panes, and the footer (`FOOTER.HEIGHT`, 24).

**One strip per mode on the ledger window, and the badge only where no strip was built**
(BankLedger#23, #24, LibKa0s#88). `LibKa0s-Widgets-1.0`'s `TestStrip` (LibKa0s#48; the `kind`
flavor since minor 14) is built twice by `B.BuildModeStrips` (`modules/Browser_Strips.lua`), and both are
**docked by the library directly under the title bar** (`dock = "title"`, `titleBar`, `window`,
Widgets minor 27; `preview-mode`, *Where the strip sits*), full width inside the window's edge; the
host never anchors them. `frame.testStrip` is the amber test flavor with the `info` mark and *TEST
MODE: a sample ledger, not your bank. Combat ends it.*, and `frame.simStrip` the cyan simulation
flavor. Their texts go through `NS.L`. While either shows, `B.AnchorPanes()` moves everything below
the title bar (the tab strip, the filter bar and the History and Insights panes) down by that
strip's `strip:BodyOffset()`, its height, and by 0 otherwise or with no Widgets library; the strip's
`onOffset` and `B:UpdateTestStrip()` (from `B:Show` and `B:OnDatasetChanged`, so `/bl test`, the
Master controls box, the launcher menu and the combat ending all reach it) both run it.
`B:UpdateTestStrip()` shows the dataset's strip and hides the other. Until LibKa0s#88 the strips hung
2px under the filter bar with a host reserve of 22. Each strip's mouse is on for one plain `GameTooltip`, centered above the
strip (the chrome rule, AD-92-BL; ARCHITECTURE.md *Tooltip placement*): *Test mode*,
what it shows, and what ends it. The red `TEST MODE` title badge is the **degraded fallback only**:
it shows in test mode when no strip was built (no Widgets library, so no shift either), and never
beside a strip.

**A simulation is marked by the simulation strip, never the badge** (BankLedger#24, `preview-mode`,
`LibKa0s-Sim-1.0` host contract H8). While `Database:DatasetKind()` is `"sim"`, `B:UpdateTestStrip()`
sets `frame.simStrip`'s text to *SIM: &lt;scenario&gt;. Nothing here is saved. /bl sim stop ends it.*
(the running scenario's label, `NS.SimHost.MarkerText()`) and shows it with the same body offset; the
test strip and the badge stay hidden. Its tooltip (`B.StripTipLines()`) says *SIM*, what it
shows and what ends it (`/bl sim stop`, combat, a real bank window). The **session window** draws the
simulated rows too, so it gets its own `TestStrip` in the simulation flavor (`kind = "sim"`,
`f.simStrip`) with the same line while the dataset is `"sim"`,
docked by the library directly under its title bar (`dock = "title"`, LibKa0s#88; it was 5px in and
2px down), its pane moved down by the strip's `strip:BodyOffset()`, 18 (`SW:UpdateTestStrip()`, also
run on every `SW:Show`, and the strip's `onOffset`). Test mode never marks the session window: its session rows are real.
`/bl session`'s preview does mark it (TS-5): while `SW.previewSession` is on, a second `TestStrip`
in the test flavor (`kind = "test"`, `f.testStrip`) docks in the same place with
*SAMPLE: a placeholder banking session, not a real visit.*, its own tooltip (*Sample session*, what it
shows, and that `/bl session` or a real bank visit ends it), and a right-click that ends the preview;
the pane makes room for whichever strip shows, and the two never show together. Both
strips read the one predicate, and a session listener (`NS.Sim:AddListener` in `modules/Sim.lua`)
repaints both when a simulation starts and when it stops.

**The ledger window's footer is the library's** (LibKa0s#89; `standalone-windows`, *The footer*).
`EnsureFrame` builds it with `W.Footer(frame, { owner, grip = true })`: `FOOTER.HEIGHT` (24) tall
along the window's bottom edge, with no fill of its own, a hairline in the skin's `divider` along its
top, *Showing n of N* on its left line (`B:UpdateFooter`, `foot:SetLeft`) and *Database ~size* on its
right (`B:UpdateDbSize`, `foot:SetRight`), both in `text.muted`; `grip` insets the right line by
`FOOTER.GRIP` (22) to clear the resize grip in its corner. Both panes end `FOOTER.HEIGHT` above the
window's bottom edge, over the hairline. Without the Widgets library `B.BareFooter` builds a frame of
the same height with the same two lines and setters and no hairline. It replaced an 18px band on the
skin's `foot.bg` (`S.Footer`) with its two strings in `text.disabled`.

**The simulation step panel** (`BankLedgerSimPanel`) is `LibKa0s-Sim-1.0`'s, not this addon's: its
rows, states, run controls, scenario picker, click-ahead and placement are the library's.
`modules/Sim.lua` passes only the presentation fields (`NS.SimHost.PANEL`): the title
*Bank Ledger - SIM*, each step's label built from the real item (*Deposit 20 × Linen
Cloth to Warband Bank*, with *(N recorded)* once the engine has recorded rows for it), its tooltip
(what it moves, a lagged warband half, the client events it fires, and once played what it did and
how many rows it recorded), the Start and Stop tooltips, and the `confirm` tick. Every start opens it,
by any path (`/bl sim start`, the panel's Start, a Restart, a host's own Start): the library's Start
shows it once `prepare` has opened the ledger window (LibKa0s v1.113.0, FB2-BL-01). A bare `/bl sim`,
the Master controls *Sim mode* box and the launcher's *Sim mode* open it too; `/bl sim panel` toggles it. While
it is shown the Master controls *Sim mode* box reads ticked, and the descriptor's `onShown` (Sim minor
7) repaints an open settings page each time its shown flag changes (R7-SIM). **While a session runs it
is pinned** (`close = "session"`, Sim minor 8, LibKa0s v1.130.0; TS-3): no close mark and no Escape,
because the session's strip rides the ledger window, which the player can close mid-run, and the panel
is then the one marker left. Idle, it is an ordinary closable window: its close mark and Escape are
back. Unticking *Sim mode*, the launcher's *Sim mode* entry and a stand-down stop hide it either way. It
**docks** right of the ledger window (8px, top edges aligned), or left when the right has no room, and
floats when the ledger window is shut (`NS.SimHost.PanelAnchor()` answers the window only while it is
shown). **Its position is session-only** (OWNER_SCOPE C.11, host contract H10): a dragged point is
held in the library instance's memory and nowhere else, so it is **not** window state, has no schema
row and no default, and a `/reload` forgets it; `NS.Sim:ResetPanelPosition()` redocks it. Nothing a
simulation does writes to SavedVariables. A stand-down stop hides it.

The session window is **not** a second `NS.LedgerTable` instance. That module is a stateful singleton
— one row pool, one display list, one sort/group/filter/collapse state — and the session table has
none of those, so a slim renderer is smaller than the refactor generalizing it would take. What the
two **do** share is the definition of a column: `LedgerTable:Column(key)` hands out the spec (label,
width, align, tooltip, `valueFn`) and `LedgerTable:PaintCell(fs, key, entry, glyph)` sets a cell's
text and color, so a column cannot read one way in one window and another way in the other.

Its column set is the History table's minus `date`, `time` and `char`: every row happened moments
ago, and capture only ever records the logged-in character's own movements, so all three columns
would carry the same value on every row.
