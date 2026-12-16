# Common tasks

Recipes for the changes made most often in this addon. Each one names real files; where a step has a
trap, the trap is stated rather than implied.

## Add a setting

One row, three surfaces. A row in `settings/Schema.lua` drives the panel widget, the
`/bl get|set|list|reset` dispatch and the defaults reset at once — so never write a parallel mutator
for a path that already has a row.

1. Add the shipped value to `defaults/Profile.lua`, under `settings`. That is the **only** place a
   default is hardcoded (`savedvariables-§2`). Every schema path resolves against the active profile;
   `defaults/Global.lua` is for recorded data, the settings that govern it (the retention window,
   owner decision D6: its row carries its own `get`/`set` onto `db.global`) and LibDBIcon's table
   only ([profiles.md](profiles.md)).
2. Add the row to the schema table in `settings/Schema.lua`, at the position you want it to render —
   **rows render in schema order, so the table is also the panel layout** (one exception: the
   Capture tab's page order is `S.CAPTURE_PAGE_ORDER`, and a Capture row it does not name is drawn
   after those). `group` names the **tab**
   the row draws on (`options-ui-§13`), and the array's declaration order is the tab order, so a
   group's rows must stay **contiguous**: a row filed under a group the page has already left prints
   that tab a second time further down. Within a tab, consecutive rows pair **two to a line** —
   pair a mode with the thing it modes, and rest beside hover, so the reader goes across rather than
   down. `solo` breaks a row onto its own line; use it for a genuine pivot, not for spacing;
   `startsLine` flushes the pending line before a row, so a declared pair can never be split. Where
   a tab mixes **kinds** of control, every row on it carries a `subgroup` naming its kind — that
   heading is drawn inside the tab and is deliberately not suppressed (`options-ui-§7`).
   Then update the page → tab → count table (`PARTITION`) in `tests/test_schema.lua`; it is the case
   that catches a row drifting into the wrong tab.
3. **Do not hand-write a canonical block.** A font, border or bar group, a color swatch and its
   `Use class color` companion, or anything on the **Master controls** tab is *composed*
   (`H.FontGroup`, `H.BorderGroup`, `H.BarGroup`, `H.ColorPair`, `H.MasterControls`) — a hand-written
   copy is anti-pattern #73. Pass `keys` and `defaults` so the composer keeps this addon's stored
   paths and values; see `S.MASTER_SPEC` in `settings/Schema.lua` for the shape. Adding the first
   color row also means adding `colorDecode`/`colorEncode` to the descriptor in
   `settings/OptionsSetup.lua`, which has none today.
4. **A slider row must declare its `step`.** `LibKa0s-Options-1.0`'s `makeSlider` assumes `1` when the
   row omits it, which would snap a fractional range to its two endpoints and nothing in between.
   The two tint sliders declare `0.01`; the composed rows carry their own.
5. Give the row an `onChange` if anything must react. By convention it sends
   `Ka0s_BankLedger_SettingsChanged` with a short reason string — that is what makes `modules/Ledger.lua`
   re-cache its capture-gate upvalues.
6. Every write — panel widget or slash line — goes through `NS.Schema:Set`, which validates, writes,
   emits the one debug trace, runs `onChange` and repaints an open panel. Do not write `db.profile`
   directly from a new code path.
7. If the setting has an effect beyond the bus message (a frame to re-anchor, a list to repaint), add
   it to `applyProfileEffects` in `core/Database.lua` too. A profile switch, copy or reset replaces
   the stored value without running any row's `onChange`, and `NS.OnProfileEvent` is where the addon
   catches up.

If the value is window geometry or a remembered view, it is a **carve-out**, not a row. That is
`architecture-§5` named non-setting state, and [schema.md](schema.md) → *Registry, recorded data and named-state writers* must name its
storage key, its one owner and every writer with the act that reaches it. See
[schema.md](schema.md) → *Storage carve-outs*. If it is a collection the player adds to and removes
from, like the filter id-sets, it is a **structural registry** (`architecture-§5`). One module is its
only writer, and [schema.md](schema.md) → *Registry, recorded data and named-state writers* names its storage keys, that writer and its load
pass. Either way, keep it under `db.profile` if a player configures it, so the global reset
(`Sl:ResetEverything`, a profile reset) and every profile switch reach it with no extra line; if its
owner also holds an in-memory copy, add the owner's refresh to `applyProfileEffects` in
`core/Database.lua`, the way `NS.Browser:ClearFilters` is. Recorded data goes under `db.global`, which
no profile event touches.

If the row needs a **bespoke widget** beside it — a picker, a grid, a button pair — draw it from the
tab's `afterGroup` hook (`GENERAL_AFTER_TAB` in `settings/Panel.lua`), never from the page renderer
after the `RenderTabbedSchema` call. A tab click re-renders the schema and nothing else, so anything
the page body drew survives exactly one render and then vanishes the first time the player comes
back to the tab.

## Promote a hardcoded chrome value to a setting

1. **Ship the default as the number it replaced.** If it is not, every existing install is redrawn by
   an upgrade that promised to change nothing. `tests/test_schema.lua` asserts both tint defaults
   against their old literals for exactly that reason.
2. **Clamp it at the read**, not at the write: it arrives from SavedVariables, which a player can
   hand-edit. `NS.Util.RowTintAlpha` is the shape — out-of-range clamps, a non-number falls back to
   the shipped default rather than to zero.
3. **A pair of literals is usually a pair of settings.** A value at rest and a value on hover are two
   answers to two questions; do not collapse them into one slider.
4. **Do not promote a value the skin owns.** A color, face or texture belongs to the player's skin
   (`NS.Skin`, `core/SkinSetup.lua`), chosen on the Skin tab; a setting over one is a second answer to
   the same question. Read the token at the call site (`NS.SkinColor`, `S.Text`, ...) instead, and
   where Ka0s Default needs a value no library token holds exactly, declare an owner token in
   `NS.SKIN_TOKENS` (`bl.*`). The kit's `test_skin_values` refuses a typed color or texture outside that file
   (anti-pattern #107).

## Add a slash command

Append one entry to `NS.COMMANDS` (`settings/Schema.lua`). `/bl help` and the settings landing
page both read from that table, so nothing else needs editing — the README documents no command
list of its own (`documentation-§1` item 7). See [slash-dispatch.md](slash-dispatch.md) for what the
library owns versus what stays the host's.

## Add a tracked store

1. Add the member to `C.Store` in `core/Constants.lua`, plus its label and display order. **The stored
   value equals the key and is part of the CSV export contract** — extend freely, never rename.
2. Add its container-id group, and map it into `L.CONTEXT_STORES` for every frame that can reach it.
   The unit the addon tracks is the open **frame**, not the store — see
   [data-flow.md](data-flow.md) → *Frames, not stores*.
3. If it holds gold, teach `Compat.GetStoreMoney` to read its balance — and make sure the reader
   returns `nil` rather than a number when it cannot answer honestly. A reader that returns `0` for
   "closed" fabricates gold rows; that is exactly the `GetGuildBankMoney()` trap
   ([compat-layer.md](compat-layer.md)).
4. `StoresFor`'s empty-group guard means a store whose containers are absent on this build degrades to
   "not on this build" rather than showing up permanently empty. `tests/test_ledger.lua` drives that
   path directly by emptying a live store's group.

## Retire a store

Which answer is right depends entirely on whether rows exist:

- **No shipped build ever wrote a row against it** — remove the member outright. That is what happened
  to `REAGENT_BANK` and `VOID_STORAGE`; zero reachable rows means nothing to orphan.
- **Rows exist** — the opposite. **Keep the member**, drop it from `CONTEXT_STORES`, and let the
  history keep rendering. Renaming or deleting it orphans stored data that still carries the string.

## Add a migration

1. Bump `NS.SCHEMA_VERSION` in `core/Namespace.lua` — the runner's target. Leave the shipped default
   alone: `defaults/Global.lua` declares `schemaVersion = 0` and it stays 0 (`savedvariables-§1`). A
   default equal to a real version is stripped from the file at logout, which is how the v1 → v2
   ladder once spent a release unreachable (`BANKLEDGER-R-02`).
2. Add the step as `NS.MIGRATIONS[<new version>] = function(g, db) ... return rowsTouched end` in
   `core/Database.lua` (`g` is `db.global`; `db` is the AceDB handle, for a step that has to reach
   `db.sv.profiles`). A step that reshapes data **inside** a profile must walk every stored profile
   or carry a per-profile stamp (`savedvariables-§1`); the account-wide stamp alone runs it once. Do not touch the runner: it walks every step above the stored stamp in order
   and stamps after each one returns. Make the step idempotent, because a step that raises leaves the
   stamp at the last completed version and the next login runs it again.
3. The runner emits the standard `[Migrate]` line via `NS.MigrationSummary`, summing the rows each
   step reports.
4. If the migration changes what the CSV emits, that is a **contract break** and it is recorded as a
   dated, accepted deviation tied to the schema bump — see the schema-v2 precedent in
   [schema.md](schema.md). Do not keep a column and emit blanks: a column with no value behind it is a
   promise the data no longer keeps, and it outlives everyone's memory of why it went empty.

## Add a chart to Insights

1. Add the accumulator to `Database:Stats` as a plain extra pass-through in the **same single O(n)
   loop**. Every breakdown is computed in one pass, which is why the panel got richer without the
   aggregation getting slower.
2. End every comparator on a stable tiebreak (`itemID`, the label, the store key) so a tie cannot
   reorder run to run.
3. Draw it with an existing primitive from `modules/InsightsWidgets.lua` — that file knows nothing
   about ledger entries, which is what keeps its geometry math headlessly testable. Put the "which
   breakdown, which color, which order" decision in `modules/Insights.lua`.
4. Follow the three house rules in [insights.md](insights.md): deposit/withdrawal charts are **back to
   back, never stacked**; color is never decorative; empty is drawn, missing is not.

## Add a locale string

`locales/enUS.lua` publishes `NS.L` with a metatable fallback returning the key itself, so a missing
key never errors. The addon ships **English-only**: every label is hardcoded English, an accepted
scope decision, except four strings that read `NS.L["…"]` at their call site (listed in the
`localization-§1` row of `ARCHITECTURE.md` → `## Documented deviations`). `enUS.lua` overrides no
key, so it carries no `local L` alias and stays luacheck-clean; the first override adds the alias in
the same change.

Match game data on **stable ids and tokens** — `itemID`, `classFile`, `Enum.*` — never on a localized
name. That is why every entry stores `classFile` rather than a class name.

## Register a new event

Use `NS.RegisterEventSafely(target, event, handler)` (`core/CoreSetup.lua`, over `LibKa0s-Core-1.0`'s
`SafeRegisterEvent`), never a bare `RegisterEvent` — on the addon object, a bus target or a frame
alike. Modern retail **raises** on an unknown event name rather than ignoring it, so one retired name
in a bare loop leaves every event after it unbound — a silently deaf addon with no visible error
unless script errors are on. The helper front-gates on `C_EventUtils.IsEventValid` and `pcall`s the
rest; names this build rejected land in `NS.EventRecord.unavailable` and are reported by
`/bl debug scan` and by the `scan` section of `/bl diagnostics`.

## Add a window

Both existing windows are plain non-secure frames sharing one skin seam (`B:ApplySkin`, the
owner's `Shell`; paint the title bar through `NS.Skin.TitleBar` and every other surface through the
facade, so the window follows the Skin tab live) and one close-control factory — `B:MakeCloseButton`, which draws the collection's shared `close` mark and
keeps a 24pt × as the rung below it. Reach for that factory rather than a fourth hand-rolled ×.
Call `NS.Util.ApplyMasterFrame(frame)` once the frame is built, **after** the stock
`SetMovable(true)`: it is the single seam behind master scale, master alpha and `Lock frame`
(`options-ui-§15`), and a window that skips it is the one the Master controls tab silently does not
reach. `NS.Util.ApplyMasterChrome` then has to learn about it too — it walks a fixed list of window
owners. Anchor geometry persistence to the **guaranteed** moments —
`SaveGeometry()` on every `OnHide` and on `PLAYER_LOGOUT`, `ApplyGeometry()` once at frame build.
For the grip, call `NS.MakeResizable(frame, { minWidth = ..., minHeight = ..., onResizeStop = ...,
isLocked = NS.Util.IsFrameLocked })` rather than hand-rolling one (a locked window hides its grip;
`NS.Util.ApplyMasterFrame` syncs it, so add no grip `SetShown` of your own), and save in `onResizeStop`, never in `onResize`, which also runs on
every `OnSizeChanged`. Drag-stop and resize-stop are conveniences on top, not the contract:
releasing a resize grip a pixel outside a 16×16 button never delivers its `OnMouseUp`, and the
in-memory frame then masks the fault for a whole session. See [windows.md](windows.md).

## Add a section to the diagnostics report

The report's frame is the library's (`LibKa0s-DebugLog-1.0`'s helper): the markers, the identity
header, the per-section `pcall`, the cap and the `truncated` line. This addon writes **sections
only**, in `modules/Diagnostics.lua` (`debug-logging-§14`).

1. Write the section as `function X.Name(out)` and add `{ "name", X.Name }` to the list
   `X.Sections()` returns, at the place in the report it belongs. The list is asked for each time the
   report runs, so a module that loads after the console is fine.
2. Write lines only through the writer: `out:add(tag, fmt, ...)` with `%s`-only formats, and
   `out:list` / `out:joined` for lists. Pass values as arguments and never concatenate them first;
   the writer stringifies each through `SafeToString`, so a secret prints as `<secret>`. Test a
   number with `out:readable(v)` before comparing or adding it, and use `out:plain` for text that
   may carry a link or a color code.
3. Keep it **read-only**: no Lifecycle hold, no event registration, no timer, no setting write, no
   server query (`QueryGuildBankTab` included), no `Clear()`. If the section describes runtime
   machinery that stand-down releases, print one `stood down: ...` line when `NS.IsStoodDown()` is
   true, as `X.Capture` and `X.Session` do.
4. Cap anything unbounded: `out:list(tag, lead, items, cap)`, or a fixed tail like the ledger's 20.
5. Add its cases to `tests/test_diagnostics.lua` (the section's lines, its stood-down line if it has
   one, and no raise on a secret-shaped value), then document it in the section table in
   [debug.md](debug.md).

## Before committing

`lua tests/run.lua` and `KA0S_KIT_CLIENT=forever lua tests/run.lua` green, the same two green with `--jobs auto`, **and** `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` clean. Full instructions in [testing.md](testing.md).
