# Launcher

The minimap button, the broker plugin and the Show window key binding. The settings row that shows and
hides the button is in [settings-panel.md](settings-panel.md); its stored key is in
[schema.md](schema.md#registry-recorded-data-and-named-state-writers).

One object, registered twice (`launcher-§1`). `core/LauncherSetup.lua` is the
**LibKa0s-Launcher-1.0 seam**: it builds a single LibDataBroker-1.1 launcher object and hands it to
LibDBIcon-1.0, so the minimap button and any broker display the player runs draw from the same
object with the same `OnClick`, the same icon and the same name. Owner **`NS.Launcher`**; registered
once from `addon:OnEnable` (`core/BankLedger.lua`), idempotently, because the disable/enable cycle
re-enters it.

| | |
|---|---|
| Registration name | `BankLedger` — the **folder** name, for both registrations. LibDBIcon and a broker display key the identity by it. It was `Ka0s Bank Ledger` before adoption. |
| Broker label | `Ka0s Bank Ledger` — the **brand name in plain text** (`launcher-§1`), which is what a broker display prints in its row beside the collection's other ten. Deliberately **not** the TOC's `## Title` (a Title may carry color escapes) and **not** the folder name (that is the registration name above). It read `Bank Ledger` until the v2.54.0 amendment. |
| Icon | `Interface\AddOns\BankLedger\media\logos\bankledger.logo.128.tga`, the same file `## IconTexture` names (`launcher-§4`, `layout-§4`): 128×128, uncompressed 32-bit |
| Left-click | Opens the settings panel (`openSettings`, `NS.Panel:Open`), always and in either state (`launcher-§2` as of standard v2.67.0; Launcher minor 4, LibKa0s v1.58.0). Until v1.58.0 this addon was **rung (a)** and its left click toggled the ledger; the rungs are retired and that toggle is the menu's *Show window*. |
| Right-click | Opens the **options menu**, the client's own context menu (`MenuUtil.CreateContextMenu`), built by the library and titled `Ka0s Bank Ledger`: **Enabled** (`isEnabled` / `setEnabled` → `/bl enable` or `/bl disable`, `Sl:CliEnabled`), **Locked** (`isLocked` / `toggleLock` → `/bl lock` or `/bl unlock`, `Sl:CliLocked`, the seam the ledger window's lock mark calls too; AF-HDR-BL), **Test mode** (`isTestMode` / `toggleTestMode` → `/bl test`, `LT:ToggleTestMode`), **Sim mode** (`isSimMode` / `toggleSim` → `NS.IsSimMode` / `NS.ToggleSim` in `core/SimSetup.lua`, the pair the Master controls *Sim mode* checkbox takes) and **Show window** (`isWindowShown` / `toggleWindow` → `/bl toggle`, `B:Toggle`). Each toggle but Sim mode is looked up in `NS.COMMANDS` at click time and runs that verb's own handler, messages and refusals included. Two plain entries follow the checkboxes: **Open settings** and, from `openSkinPicker`, **Open skin selector** (`NS.RunSkinVerb`). While disabled the library grays Locked, Test mode, Sim mode, Show window and Open skin selector with `(enable the addon first)`; Enabled and Open settings stay live. The entries match the row the standard's `ADDONS.md` records for this addon. On a client without `MenuUtil` the right click opens the settings panel. |
| Tooltip | **Drawn by the library** (Launcher minor 3, LibKa0s v1.57.0; `launcher-§1` as of standard v2.66.0), on every hover and **while disabled**: `Ka0s Bank Ledger  v<version>` (the TOC's, through `NS.Version`), `Enabled: Yes\|No` (from `isEnabled`), `Locked: Yes\|No` (from `isLocked`, the stored `settings.locked` the *Lock frame* row writes), `Test mode: On\|Off` (from `isTestMode`, `LT:IsTestMode`, the *Test mode* row's own `get`), then this addon's one extra line — the live movement count, the only thing its `onTooltipShow` draws — then `Left-click: Open settings` and `Right-click: Options menu`, fixed in both states since Launcher minor 4 (v1.57.0's `Left-click: Toggle ledger window` and its disabled hint are gone with the rungs). Every value is read on each show, never cached. Until v1.57.0 the host hook drew the whole tooltip, title and click hints included. |
| Visibility | The **Minimap button** row on General ▸ Master controls: CLI path `minimap.shown` (`/bl get minimap.shown`), stored at LibDBIcon's `db.global.minimap.hide` |
| Resets | **Neither reset reaches the row** (`launcher-§3`). Both did before the v2.54.0 amendment. |

**The row's sense is the inverse of the key's**, and that inversion lives in exactly one place:
`NS.Schema:Set` and `NS.Schema:Get`, the single write seam (`options-ui-§1`). The row says *shown*;
LibDBIcon's `hide` says hidden, and `hide` is the library's own field — it writes it itself from the
button's right-click menu, which is why there is one boolean and not a second one beside it
(`launcher-§3`). The button follows the row from the row's `onChange`, so a slash write, a panel
click and a reset all move it.

**The CLI path reads in the row's own sense** since standard v2.65.0 (`launcher-§3`):
`/bl set minimap.shown false` hides the button. The path is the name a player types and nothing
more — the stored key is still `db.global.minimap.hide`, so the rename moved no SavedVariables and
needed no migration, and nothing is ever stored at `minimap.shown` (a stored `shown` key would be the
second boolean anti-pattern #81 forbids). The old CLI path `minimap.hide` answers `Setting not found`.
`S:Register` resolves this one row against the declared `hide` default rather than a `shown` key.

## Show window key binding

`launcher-§6`: the root `Bindings.xml` declares one `CLICK BankLedgerToggleWindow:LeftButton`
binding in the addon's own category, `BINDING_HEADER_BANKLEDGER`, with **no `header=`** (the category
is the section title on Options → Keybindings, and a header inside it would draw a blank row), **no
default key** (the player picks one under Options → Keybindings → Ka0s Bank Ledger, or on General >
Keybindings) and no Lua; the TOC does not list it.
`core/LauncherSetup.lua` creates the button at load, above the degradation stub's early return so a
degraded install has it too: a plain, named, hidden, **non-secure** `Button` registered `AnyDown`, so
one press is one toggle and a press in combat taints nothing (the ledger window is non-secure). Its
`OnClick` runs `verb("toggle")`, the very call the descriptor's `toggleWindow` makes, so the key, the
menu's *Show window* and `/bl toggle` are one handler (`B:Toggle`). `verb` skips the dispatcher's
disabled gate and a key cannot be grayed, so while `NS.IsStoodDown()` the press prints
`NS.Slash:DisabledLine()`, the line `/bl toggle` answers with, and does nothing else. This addon takes
no `perf` hold (`performance-§12`), so that is the only refusal by hold a press can owe. The labels
are set beside the button: `BINDING_HEADER_BANKLEDGER = NS.BRAND_NAME` (the section title) and the
action label `Toggle ledger window` through `NS.L`, by `rawset`. So is **`NS.BINDINGS`**, the one
bindings table (`{ command, tooltip }` per `Bindings.xml` line, in file order, Show window first),
which `settings/Panel.lua` hands to `O.KeybindingsTab` for the General page's last tab
(`options-ui-§20`) and `tests/test_keybinds.lua` checks `Bindings.xml` against through
`Kit.assertBindingsXml`. **The button name is permanent**: the client stores a player's key against
the binding's name, which embeds it, so a rename unbinds every player's key; item 015 moved the
category and dropped the header and kept the name, so no key was lost.

## The button survives a reset, and that is a property of the setting

Whether the button is shown is a **per-installation display preference**, in the same class as the
angle the player dragged it to — which LibDBIcon keeps in the very same table, as
`minimap.minimapPos`, and which no reset in the collection touches. `launcher-§3` therefore requires
the row (`minimap.shown`, stored as `minimap.hide`) to survive **both** *Reset all settings* and a page-scoped **Defaults** button, and
neither may re-hide a shown one either.

Until standard v2.54.0 that section *derived* the conclusion — *Reset all settings* is a profile
reset, the table is global, so the reset cannot reach it. **Until schema v3 neither half of that
argument held here, and both of this addon's reset implementations reached the row.** Since
BankLedger-A-02 there is one global reset (`options-ui-§12`), and since schema v3 it is a profile
reset; the walk below survives as the library's, which no host route runs:

| Reset | Route | Why it reached the row | The carve-out |
|---|---|---|---|
| *Reset all settings*, **Defaults** and `/bl resetall` (all confirm-gated), and the Profiles page's Reset Profile | `Sl:ResetEverything` → `db:ResetProfile()` | **Until schema v3 this addon had no profile**, so the reset emptied `db.global` wholesale and merged the declared defaults back, and `minimap = { hide = false }` was one of them: a hidden button came back, at the default angle. | None needed since schema v3: the reset is a profile reset, and the `minimap` table is in `db.global`, which no profile event reaches. Until then the table was held and restored around the wipe. |
| The library's row walk (**Defaults** and `/bl resetall` until BankLedger-A-02; `O.RestoreDefaults` if ever called) | `applyDefault` over every schema row | The Minimap button row **is** a schema row — the Master controls composer emits it — and the walk rewrites every row carrying a `default`. This reaches the row even where the profile reasoning does hold, which is why the amended rule names it. | `NS.Schema.RESET_EXEMPT`, honored in `S:ApplyDefault`, the one seam the Slash and Options descriptors' `applyDefault` write through, so any library walk inherits the veto. |

The veto is **bracket-scoped**: it fires only while a bulk bracket is open, which a sweep opens and a
single-row reset does not. So a targeted `/bl reset minimap.shown` is still the player naming that
exact row and still works. The cases that pin all of it are in `tests/test_panel.lua` and
`tests/test_reset_routes.lua`, beside the other destructive-reset cases, and they read the stored byte back after running the real act.

`modules/Browser.lua` owned all of this until adoption (`B:SetupMinimap`, `B:SetMinimapHidden`);
both are gone, and `tests/test_launcher.lua` fails if either comes back.
