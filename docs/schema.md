# Schema

What Bank Ledger persists: the one saved variable and its two scopes (account-wide and per profile),
one entry per movement, the storage-only carve-outs, the filter id-set registry, and the migration
seam. The controls that write settings are
[settings-panel.md](settings-panel.md); how an entry comes to exist is [data-flow.md](data-flow.md).

## The saved variable

One SavedVariable, `BankLedgerDB`, created with `AceDB:New("BankLedgerDB", NS.defaults, true)`, in
**two scopes** since schema v3 ([profiles.md](profiles.md)):

| Scope | Defaults file | Holds |
|---|---|---|
| `global` (account-wide) | `defaults/Global.lua` | The recorded ledger, the retention window that governs it (`settings.retentionDays`), LibDBIcon's `minimap` table, the `schemaVersion` stamp, the probe record (`probe`, no default: present only once `/bl probe start` has run), the bank readiness guard's remembered shapes (`bankShape`, no default), and the one-time skin notice's record (`skinNotice`, no default) |
| `profile` (the active AceDB profile) | `defaults/Profile.lua` | Every other schema row (`settings.*`, the skin choice `settings.appearance` included), both filter lists, the saved views (one per tab) |

The ledger stays account-wide on purpose: you deposit on one character and withdraw on another, so a
per-character history would split the very record the addon exists to join up. What a player
configures is per profile, and every character starts on the one shared `Default` profile (the
`true` above). The one exception is the retention window: it decides how much of the shared ledger
is kept, so it is account-wide too (owner decision D6), and no profile event changes it or prunes.
Each default value is hardcoded in exactly one of the two files (`savedvariables-§2`).

**The skin choice** (skinning-§2: per addon, per profile) is eight schema rows under
`db.profile.settings.appearance`, all `skipRender` (the library's Skin tab draws them; the rows are in
[settings-panel.md](settings-panel.md#rows)):

```lua
appearance = { source = "ka0s", skin = NS.DEFAULT_SKIN, -- the client's default skin (Skin:DefaultSkin): Ka0s Default on Retail, WoW Forever on Forever
               ignorePanel = true, ignoreFonts = false, -- the Scope: settings pages stay the client's
               font = "", texture = "",                 -- the Font and texture overrides: "" = the skin's own
               outline = "hud",                         -- the Font outline: "all", "hud" or "off"
               pickerSeen = false },                    -- the first-run skin picker was closed here
```

They are written only through `NS.Schema:Set`: `core/SkinSetup.lua`'s write seam,
`NS.WriteSkinChoice`, is what the Skin tab, the first-run picker and another Ka0s addon's
**Copy to every Ka0s addon…** call, and `/bl set settings.appearance.skin <key>` takes the same path
(each row's `onChange` applies only its own half). They are new keys with defaults, so AceDB merges
them into every existing profile and no migration is owed; `pickerSeen` therefore starts `false` on
every profile, old and new, so each shows the picker once (the rollout's ruling O3). This addon has no
HUD, so the rollout's one-time HUD style reset (O2) adds no migration step here, and the schema
version does not move.

**Tool window scale** (the General > Window tab; LibKa0s#167) is `db.profile.settings.toolScale = 1`,
0.5 to 2 in steps of 0.05: the size of the library's own windows for this addon, read through the fade's
source below. A new key with a default, so no migration.

**The fade** (the same tab, `options-ui-§24`; LibKa0s#98, FF-2) is three profile rows
under `db.profile.settings`: `fade = true`, `fadeIn = 0.2` and `fadeOut = 0.2` (seconds, 0 to 1 in
steps of 0.05; 0 is no fade), the library's own defaults restated in `defaults/Profile.lua`. The rows
are `O.FadeRows`' (composed by `S:ComposeWindow`, so they are absent without the library, the
defaults still there). `NS.Util.RegisterFadeConfig` hands LibKa0s-Widgets-1.0's fader a closure over
`db.profile.settings`, read at every show and hide, so a write or a profile switch takes effect at the
next fade. New keys with defaults: AceDB merges them into every profile, no migration, and the schema
version does not move.

**The row height** (the General > Interface tab; the settings review of 2026-12-30) is
`db.profile.settings.rowHeight = 18`, 14 to 28 px, for the ledger and session tables. The default is
the height both tables hardcoded before. A new key with a default, so no migration.

**The date and time forms** (the same tab and review) are `db.profile.settings.dateFormat =
"dd-mmm-yyyy"` and `timeFormat = "24h"`, each a `value` of `C.DATE_FORMATS` or `C.TIME_FORMATS`
(`core/Constants.lua`); a stored value on neither list draws the default. They change how the ledger
window writes `ts`, never what is stored or exported. New keys with defaults, so no migration.

One ledger entry per movement, appended to `db.global.ledger` (oldest first):

| Field | Notes |
|---|---|
| `ts` | Epoch seconds. |
| `char`, `classFile` | `Name-Realm` and the class token, for the per-character views. |
| `kind` | `ITEM` or `MONEY`. Those two are the whole enum; currencies are not recorded. |
| `direction` | `DEPOSIT` (bags → store) or `WITHDRAW` (store → bags). |
| `store` | `BANK`, `WARBAND_BANK`, `GUILD_BANK`. |
| `guild` | Set on guild-bank rows only. |
| `itemID`, `itemLink`, `itemName`, `quality`, `itemType`, `itemSubType` | Item rows. An item the client has not cached yet stores its id alone, until the login backfill (`modules/Backfill.lua`) fills the nil fields in on a later login. `itemLink` is the link the **scan** saw, so it carries the item's bonus IDs (see [Bonus IDs survive the scan](data-flow.md#bonus-ids-survive-the-scan)). |
| `quantity` | Stack size for an item row; copper for a `MONEY` row. |
| `zone`, `subzone`, `mapID` | Where the movement happened. |

Every stored enum **value** equals its key and is part of the CSV export contract — extend the
enums freely, never rename a member.

#### Retired stores

`REAGENT_BANK` and `VOID_STORAGE` were removed from `C.Store` outright rather than kept as dead
members, and the removal deliberately sits outside the rule above.

The rule protects rows that already exist: renaming a member orphans stored data that still carries
the old string. Neither of these could ever have produced one. The addon was Retail-only at Interface
120105 when they went, and Midnight had already removed both — void storage exposes no container or events at
all, and `REAGENT_BANK`'s container group resolved empty, so `StoresFor` dropped it from every scan
before a movement could be attributed to it. There is no installed base either: both were removed
before v1.0.0, the first published release, so no shipped build ever wrote a row against them. Zero
reachable rows, so nothing to orphan.

`StoresFor`'s empty-group guard stays regardless — it is what makes a retired container degrade to
"not on this build" instead of a permanently empty store in every debug line, and Blizzard will
retire another one. `tests/test_ledger.lua` drives it directly by emptying a live store's group.

If a store is ever retired *after* rows exist, the answer is the opposite one: keep the member,
drop it from `CONTEXT_STORES`, and let the history keep rendering.

#### Schema v2 — the value dimension is gone

Schema v2 made `vendorPrice` go. Vendor price was a poor proxy for worth, so the addon stopped
deriving, capturing and persisting it entirely: `Util.EntryValue`/`Util.SignedValue` are deleted,
`Compat.GetItemDetails` returns 5 values (`name, quality, itemType, itemSubType, link`, no vendor
price), and a ledger entry never carries `vendorPrice`. Gold is unaffected — a `MONEY` row's amount
lives in `quantity` and was never vendor-priced.

The v1 → v2 step is `NS.MIGRATIONS[2]` in `core/Database.lua`: it walks `db.global.ledger` once,
sets `e.vendorPrice = nil` on every entry and returns the rows it touched. `NS:RunMigrations` runs it,
stamps `schemaVersion = 2`, and emits the standard `[Migrate]` debug line via `NS.MigrationSummary`.
It is idempotent — a v2 database is skipped entirely, and clearing an already-absent field on a
partially-migrated one is a no-op.

#### Schema v3 — settings move into the profile

The v2 → v3 step is `NS.MIGRATIONS[3]` in
`core/Database.lua`, and it is the load pass that made settings per profile (owner decision D5,
2026-09-29: settings only, recorded data stays account-wide). For each of the four keys in
`NS.PROFILE_LIFT_KEYS` — `settings`, `blacklist`, `whitelist`, `savedView` — it moves whatever
`db.global` stores into the raw `Default` profile (`db.sv.profiles.Default`, created if absent) and
clears it from `db.global`. A `settings` value overwrites the profile's own, key by key; a list or the
saved view replaces the profile's whole. It counts one row per value moved. The account-wide
settings keys, `NS.GLOBAL_SETTINGS` (today `retentionDays` alone, D6), are not lifted: they stay in
`db.global.settings`, where v2 stored them, so the `settings` table is cleared key by key rather
than whole.

- **Why `Default`.** It is the profile every character was already on, because the db has always
  been created with `defaultProfile = true`. An upgrade therefore changes nothing a player sees.
- **Why a present key is a player's choice here.** AceDB's logout strip left only non-default values
  in `db.global`, and the v3 global defaults declare none of these keys, so AceDB fills nothing in
  under them. The runner also runs straight after `AceDB:New`, before anything reads `db.profile`
  (`savedvariables-§1`).
- **Idempotent.** Each global key is cleared the moment it is copied, so a second run moves nothing.
- **Not profile-scoped.** The step lifts **out of** `db.global` into the one profile that existed; a
  profile created later passes through it untouched. So the account-wide stamp is the right gate and
  there is no per-profile stamp.

#### Schema v4 — the retention window goes back to db.global

`db.global.schemaVersion` is now **4**. An earlier build of v3 lifted `retentionDays` into the
profile with every other setting, so a profile could carry its own window and a switch pruned the
history every profile shares. Owner decision D6 (2026-09-29) made the window account-wide, and the
v3 → v4 step, `NS.MIGRATIONS[4]` in `core/Database.lua`, repairs a store that build wrote. It walks
every stored profile raw (`db.sv.profiles`, before anything reads `db.profile`) and removes each
`NS.GLOBAL_SETTINGS` key from it, counting one row per value removed.

- **Which value is kept.** A player choice already in `db.global.settings` (a value off the declared
  default, and off the 30 that build declared) wins; otherwise the `Default` profile's, which is where v3 put the player's pre-profile
  value. No other profile's value is ever promoted. Every profile's copy is cleared either way.
- **A `Default` profile without the key holds 30.** The earlier build declared a 30-day window in
  the profile defaults, and AceDB's logout strip drops a stored value equal to its default, so an
  absent key in that build's `Default` profile *is* 30 (frozen in the step as
  `V3_PROFILE_DEFAULTS`). The step compares against that default rather than testing for the key
  (savedvariables-§1); reading the absence as "no value" would let another profile's shorter window
  become the account's, and the next login prune would delete history `Default` kept. A store with
  no `Default` profile resolves to 30 the same way.
- **Idempotent.** A second run finds the key in no profile and touches nothing. A v2 upgrade runs the
  current v3, which never lifts the key, so v4 has nothing to do for it.
- **Walks the profiles, and still needs no per-profile stamp.** The profile defaults no longer
  declare the key, so a profile created after the step never carries one.

#### Schema v5 — one saved view per ledger-window tab

`db.global.schemaVersion` is now **5**. The ledger window's History and Insights tabs each keep their
own filter state and their own saved view (owner request 2026-10-07), so the profile's single
`savedView` becomes `savedViews = { History = view, Insights = view }`. The v4 → v5 step,
`NS.MIGRATIONS[5]` in `core/Database.lua`, walks every stored profile raw (`db.sv.profiles`, before
anything reads `db.profile`), as v4 does. Counts one row per profile that held the old key.

- **Both slots get the old view.** A table under `savedView` is copied into each slot of
  `savedViews` that is still empty, a separate deep copy per slot, so an in-place edit of one tab's
  view can never reach the other's. The slot names are frozen in the step (`V5_VIEW_TABS`), like
  v4's `V3_PROFILE_DEFAULTS`, so a tab added later does not change what the step wrote.
- **The old key leaves.** `savedView` is removed whatever it held. A value corrupted to a scalar is
  not a view, so it is dropped without making a slot.
- **Nothing saved stays nothing.** A profile with no `savedView` gains no `savedViews` key: "no key"
  is what "nothing saved" means, so an empty table is never seeded.
- **Idempotent.** The old key is cleared as it is read, so a second run finds nothing; a slot that
  already holds a view is never overwritten.
- **After v3.** A v2 store still keeps its view under `db.global.savedView`; v3 lifts it into
  `Default` (it is still in `NS.PROFILE_LIFT_KEYS`), and v5 then splits it. The stamp default stays
  0 (below).

#### Schema v6 — the deleted Friz becomes Ka0s Ubuntu (R3-FRIZ)

`db.global.schemaVersion` is now **6**. LibKa0s v1.85.0 deleted `Ka0s Friz Quadrata TT` (R3-L7) and WoW
Default draws `Ka0s Ubuntu` in its place (R3-L6). The v5 → v6 step, `NS.MIGRATIONS[6]`, walks every
stored profile raw, as v4 does, and `NS.RetireFonts` moves every string naming the deleted face, at any
depth (the skin's Font override is the one this addon stores), to `Ka0s Ubuntu`. Blizzard's own
`Friz Quadrata TT` is another key and stays. The ledger in `db.global` holds no face and is not walked.
Counts one row per value moved; idempotent, since a second run finds no retired face.

#### Schema v7 — a stored row tint pick keeps its slider (SD-SK-BL.1)

`db.global.schemaVersion` is now **7**. The row stripe and hover opacities follow the skin through two
companions defaulting on (`settings.rowStripeAlphaFromSkin`, `settings.rowHoverAlphaFromSkin`; the
owner's R-2 of 2026-11-20), so a profile that never moved a slider follows the skin with no step. The
v6 → v7 step, `NS.MIGRATIONS[7]`, walks every stored profile raw, as v4 does, and `NS.KeepRowTintPicks`
keeps a pick: AceDB stores no value equal to its default, so a slider value stored away from its old
default (`0.03`, `0.10`) is the player's, and its companion is stored `false`. A value stored at the
old default the addon wrote itself, and it follows the skin through LibKa0s-Skin's `ResetToSkin`
(skinning-§9, *Who moves, and the one step*). A companion already stored is never touched, so a second
run finds nothing. Counts one row per companion written.

#### Schema v8 — the retired vendor buy price setting leaves the file (IS-BL-01)

`db.global.schemaVersion` is now **8**. The vendor buy price on WoW Forever's row tooltips (SF-BL-01,
read from the optional ForeverDB) was removed by the Item Search run (Ka0sAddonsCommonTasks
`docs/2026-11-25-ITEM_SEARCH/`, `03_SPEC.md` §6), and its setting `settings.showVendorBuyPrice` with
it. Its default was on, so AceDB stored the key only where a player turned it off. The v7 → v8 step,
`NS.MIGRATIONS[8]`, walks every stored profile raw, as v4 does, and removes the key from each
profile's `settings`. Nothing else is touched. Counts one row per value removed; idempotent, since a
second run finds no key.

#### Schema v9 — a stored 30-day window becomes 90 (BL-01)

`db.global.schemaVersion` is now **9**. *Keep history for* defaults to 90 days since 2026-12-30 (it
was 30). A player who never set it follows the new default with no step, because AceDB stores no value
equal to its default. The v8 → v9 step, `NS.MIGRATIONS[9]`, catches a 30 that is literally stored in
`db.global.settings.retentionDays` (v4 writes one) and writes 90. It never clears the key: AceDB has
copied the defaults into the raw table by then, so a cleared key would read as no window until the next
load. Any other value, *Always* (0) included, stays. A 30 chosen before the step cannot be told from the
old default and moves; one chosen after it stays. Counts one row when it moves the value; idempotent.

#### The SavedVariables stamp — declared as 0 (savedvariables-§1, standard v2.65.0)

`defaults/Global.lua` declares `schemaVersion = 0`, and **0 is never a real version**. That is the
point. AceDB's logout handler re-registers `nil` defaults, which strips every stored key still equal
to its default. Until `BANKLEDGER-R-02` the default read `NS.SCHEMA_VERSION`, so the stamp left the
file at logout and came back at the next login as the runner's own target, and the v1 → v2 ladder
never once ran on a player's store. A real stamp (1, 2, …) never equals 0, so the strip cannot remove
it. The 0 AceDB backfills onto a legacy, unstamped store reads as "unstamped" rather than hiding it.

`NS:RunMigrations` reads `tonumber(g.schemaVersion) or 0` and returns when it is already at or above
`NS.SCHEMA_VERSION` (a future version is never downgraded). It treats 0 and nil alike, as v1, and
then runs `NS.MIGRATIONS[target]` for each version above that, **stamping after each step returns**.
A step that raises propagates, and the stamp stays at the last completed version, so the next login
retries that step. Reading an unstamped store as v1 covers a legacy pre-stamp store (which is v1) and
a fresh install alike: every step over an empty ledger is a no-op, so a fresh install costs one loop
and ends stamped current.

The stamp is account-wide and no reset touches it: the global reset is a profile reset
(`db:ResetProfile()`), which never reaches `db.global`. `NS.OnProfileEvent` runs the runner on every
profile event anyway, where it returns at once while the stamp is current.

A step that reshapes data inside a profile has to walk every stored profile (`db.sv.profiles`) or
carry a per-profile stamp (`savedvariables-§1`): the stamp is account-wide, so a step that touched only
the active profile would never run for the others. Steps v4 to v8 walk the stored profiles raw.

#### Accepted deviation — the CSV export contract broke

`core/Database.lua` and `modules/Export.lua` document the CSV column set as stable, and the schema-v2
bump breaks it — recorded here as an **accepted, deliberate deviation**, versioned by the schema
bump rather than left open-ended:

- The **ledger CSV** loses the `vendorPrice`, `value`, `valueRaw` and `net` columns.
- The **Insights CSV** loses the `Summary / Value moved` row and the whole `Top Items By Value`
  section; `Net by Store` now writes its movement count into the **Count** column instead of a
  value.

Keeping the columns and emitting blanks was considered and rejected: a `value` column with no value
behind it is a promise the data no longer keeps, and it would outlive everyone's memory of why the
column went empty. The break is one-time and tied to `schemaVersion`, not an open-ended contract
violation.

The later `wowhead` column is **not** part of that break: it is appended after `zone`, so every
existing column keeps its index and a sheet keyed on position is unaffected. Growth at the end is
what the stable-column-set promise allows. Its base is per client (`Util.WOWHEAD_ITEM_URL_BY_CLIENT`,
`wowhead.com/item=` on Retail and `wowhead.com/forever/item=` on WoW Forever); the column itself is
the same on both.


## The runtime: `LibKa0s-Schema-1.0`

**The runtime is `LibKa0s-Schema-1.0`** (adopted at LibKa0s v1.55.0; its contract is LibKa0s
`docs/api/Schema/version-1-docs.md`). The rows are this addon's; the path walk, the row index, the
write seam, the bulk bracket and the load-time check are the library's. `settings/Schema.lua` builds
one instance, `NS.SchemaRuntime`, over `S.Schema`, and binds every name callers already used to it:
`S:Set`, `S:Get`, `S:Default`, `S:ApplyDefault`, `S:FindRow`, `S.SameValue`,
`S.BulkBegin`, `S.BulkEnd` and `S:Register` (now the library's `Validate`). The
Options and Slash descriptors take the instance's members directly, as values; there is no gate in
front of the seam for that to bypass. The descriptor supplies what is ours: every stored path
resolves against `NS.db.profile` (resolved per call, because AceDB swaps the table on a switch), the
post-write tail is the panel repaint (`options-ui-§11`), the
`[Set]` line goes to `NS.Debug` only while logging is on, the sweep veto is `S.RESET_EXEMPT`
(`launcher-§3`), and `L` keeps this addon's refusal wording (`unknown path: <path>`,
`invalid value`). Each write runs refuse unknown path, `validate`, store (a table value is copied
in), tally or log, `onChange`, repaint, in that order. The Minimap button row's inversion is the
row's own `set`, so no other code knows which way round its boolean is. `S:Register` now reports a
row whose path is missing from `defaults/Profile.lua` even when the row carries a `default` of its own
(the two `S.GLOBAL_ROWS` resolve against `defaults/Global.lua` instead: the Minimap row against its
`minimap.hide`, the retention row against `settings.retentionDays`, D6);
before the adoption that row passed, although AceDB would still have read it as nil.

## Without the library: the degradation stub and write-through

Without the library, `settings/Schema.lua` builds the same instance from a **runtime-completing,
log-silent** stub (`options-ui-§1`), the shape the major's document prescribes, trimmed to what this
addon calls: reads, writes, reactions, the repaint and the sweep veto work, so the host verbs keep
writing. It also honors the descriptor's `writeThrough` (`S.WRITE_THROUGH`, today `settings.enabled`
and `settings.locked`), so `/bl enable`, `/bl disable`, `/bl lock` and `/bl unlock` keep working with
the composed rows absent (below). It writes no `[Set]` line, keeps no tally and runs no check; the
degraded DebugLog stub would discard the line anyway. `tests/test_surface_parity.lua` holds the stub
to the live instance and the stub library to the major.

With `libs/LibKa0s` missing, `settings/Schema.lua` builds `NS.SchemaRuntime` from its
runtime-completing stub (the paragraph above says what it carries), and the composed
Master controls rows do not exist, because their composer is `LibKa0s-Options-1.0`. Two of them are
paths a host verb writes: `settings.enabled`, written by `/bl enable` and `/bl disable`, and
`settings.locked`, written by `/bl lock` and `/bl unlock` (AF-HDR-BL). So both are
listed in **`S.WRITE_THROUGH`** and handed to the seam as the descriptor's `writeThrough`
(`options-ui-§1` route (a)). A row-less listed path is stored raw (a copy), announced, and refused
only on a missing store; every other row-less path still answers `unknown path`. A path that has a
row always takes the row, so on a full load the checkbox's validate and `onChange` run as before.
The live `LibKa0s-Schema-1.0` minor 2 honors the same field on a partial load (Schema present,
Options absent). A write-through row runs no `onChange`, so both `/bl enable` and `/bl disable` re-run
the latch themselves (`NS.ReevaluateEnabled`; see [slash-dispatch.md](slash-dispatch.md)).
`Sl:CliLocked` re-applies the master chrome (`NS.Util.ApplyMasterChrome`) for the same reason. Test
mode and the debug console are session state switched through `LT:SetTestMode` and `NS.DebugLog`,
never through the seam.

## Registry, recorded data and named-state writers

**One structural registry** (`architecture-§5`): the filter id-sets, which the player adds item ids
to and removes them from.
- **Storage keys.** `db.profile.blacklist` and `db.profile.whitelist`, both shipped empty in
  `defaults/Profile.lua`.
- **Writer.** `NS.Filters` in `modules/Filters.lua`: `F:_move`, `F:_remove` and
  `F:ClearList`, with `AddBlacklist` / `AddWhitelist` / `RemoveBlacklist` / `RemoveWhitelist` over the
  first two. The Filters tab, the ledger's right-click menu and the two clear popups call it, and
  nothing else writes either key.
- **Load pass.** `NS.MIGRATIONS[3]` (`core/Database.lua`), once: it lifted both lists out of
  `db.global` into the `Default` profile (schema v3, above). No other step touches them, and AceDB
  supplies the empty defaults. A profile switch, copy or reset replaces them wholesale, which is not a
  registry write; `NS.OnProfileEvent` then re-caches the capture gate and fires `LedgerChanged`, as
  the writer does after its own writes.

**The movement log is recorded data**, `architecture-§5` named non-setting state. The addon records
every entry, and the player authors none, so it is not a registry, and naming it is the
compliance. It has no `Documented deviations` row.
- **Storage key.** `db.global.ledger`, an array of entries, shipped empty in `defaults/Global.lua`.
- **Owner.** `NS.Database` (`core/Database.lua`). Every runtime write is one of its five functions,
  and nothing outside it writes the key:
  - `Database:Add` appends each movement the capture engine derives (`modules/Ledger.lua`) and
    fires `EntryAdded`.
  - `Database:Delete` removes the entries a predicate matches, reached from the History table's
    right-click *Delete* (`modules/LedgerTable.lua`).
  - `Database:DeleteAt` removes one entry by index. It has no production caller; the tests use it
    as the index-delete seam.
  - `Database:Purge` wipes the log, reached from `/bl purge` and the History tab's *Purge history…*
    button through the confirm-gated `KA0S_BANKLEDGER_PURGE` popup.
  - `Database:PruneOld` drops entries older than the `settings.retentionDays` row allows, read from
    `db.global.settings` (`Database:RetentionDays`; the window is account-wide, owner decision D6).
    It runs from that row's `onChange` and once per session, five seconds after
    `PLAYER_ENTERING_WORLD` (`addon:OnEnterWorld`), on an AceTimer the stand-down cancels. It never
    runs on a profile event ([profiles.md](profiles.md)). The session latch is set when
    the prune runs, so a disable inside those five seconds postpones it to the next
    `PLAYER_ENTERING_WORLD` rather than skipping it.
- **Repair pass.** The login backfill, `NS.Backfill` (`modules/Backfill.lua`), fills fields on rows
  that are already there: an item row's **nil** name, quality, type, sub-type and link. It never
  overwrites a present field and never adds or removes a row. It reports the change through
  `Database:FireLedgerChanged`, so Database stays that message's one sender.
- **Why none of those is a player choice.** Deleting entries, purging the log and pruning it by the
  retention row are the owner's operations on recorded data. The rule allows all three.
- **Load pass.** `NS:RunMigrations` may rewrite entries in place, as its v1 → v2 step does when it
  strips `vendorPrice`, and is not a writer to name. No reset reaches the log: the global reset is a
  profile reset, and the ledger is in no profile. Test mode reads `NS.State.testRecords` and never
  writes the log.
- **The dataset kinds** (BankLedger#24). The read path, `Database:ActiveLedger()`, resolves the
  simulator's rows, then test mode's (`NS.State.testRecords`), then the log, and
  `Database:DatasetKind()` names which in that order (`"sim"`, `"test"`, `"live"`). Every reader that
  must refuse a synthetic dataset asks `DatasetKind() ~= "live"`: the row menu's mutating actions, the
  default character scope, the tab baseline and the test strip. The session window prunes against the
  sink below, never the read path.
- **Session-only sink.** `NS.State.simLog` (`core/State.lua`), **never saved**. While a simulator
  sets it, `Database:Sink()` is that array instead of `db.global.ledger`, so `Database:Add` writes
  there (stamping `sim = true`) and the log is untouched; `Delete`, `DeleteAt`, `Purge` and
  `PruneOld` still act on the log only. It is dropped on `/reload` with the rest of `NS.State`, so it
  is not a writer of any stored key (BankLedger#24). The simulator adds **one** schema row and **no**
  window state: its step delay is the profile row `settings.sim.stepDelay` (default 1 s, Settings >
  General > Interface > Simulator; until the owner's 2026-10-23 ask a fixed 1.5 s constant), and its
  step panel's position is held in the LibKa0s-Sim-1.0 instance's memory for the session only
  (OWNER_SCOPE C.11).

**Named non-setting state** (`architecture-§5`): six **storage carve-outs** that no settings control sets
and no row addresses. Each is written outside `NS.Schema:Set` by the writers named below. That
naming is what makes them compliant, so none has a `Documented deviations` row. A reset below only
empties the state or puts back the shipped default, and *Save* captures what is on screen, so
neither chooses a value. The Master controls tab's *Reset position* is one of those resets.
- **Main window geometry.** Storage key `db.profile.settings.window` (`point`, `x`, `y`, `w`, `h`).
  Owner `NS.Browser` (`modules/Browser_Chrome.lua`). Writers: `B:SaveGeometry`, on the title bar's
  drag-stop, on the resize grip's release (its `onResizeStop`, never on a size change), on every
  `OnHide`, and at `PLAYER_LOGOUT` through `B:OnLogout`. `B:ResetWindow` empties it, reached from
  `NS.Util.ResetWindowPositions` (the Master controls tab's *Reset position*). A profile event
  re-anchors the live frame from the new profile's value through `B:ApplyGeometry`, which writes
  nothing.
- **Session window geometry.** Storage key `db.profile.settings.sessionWindow`, same shape. Owner
  `NS.SessionWindow` (`modules/SessionWindow.lua`). Writers: `SW:SaveGeometry`, on the same four
  occasions (drag-stop, grip release, `OnHide`, and `PLAYER_LOGOUT` through `SW:OnLogout`), and
  `SW:ResetWindow`, which empties it and is reached by the same route as `B:ResetWindow`.
- **The windows' folded states** (MIN-BL; standalone-windows, *The minimize mark*, WowAddonStandards
  v2.132.0). Storage keys `db.profile.settings.windowMinimized` (the ledger window) and
  `db.profile.settings.sessionWindowMinimized` (the session window), booleans, both `false` in
  `defaults/Profile.lua`, so every existing profile opens expanded. Owner `NS.Browser`
  (`modules/Browser_Chrome.lua`'s `B:NewFold`, which builds each window's `W.Fold` with the key as
  its state). Writer: the fold's `set`, run only by the window's own minimize mark on the title bar
  (a click toggles the fold); no settings row, verb or reset writes either key, as no row writes the
  geometry. Kept in the profile like Lock, so a profile event lays each window out from the new
  profile's value (`ApplyGeometry` re-lays the fold through `B.ReapplyFold`), which writes nothing. A
  fold never writes the folded height into the geometry above (`B.SavedHeight`).
- **Saved ledger views.** Storage key `db.profile.savedViews`, one slot per ledger-window tab
  (`History`, `Insights`), absent until the player saves. Owner `NS.Browser`. Writers: `B:SaveView`,
  from the filter bar's **Save** button, which stores the view on screen whole (`B:CaptureView`) in
  the active tab's slot, and `B:ResetView`, which clears that slot (and the table with its last
  slot). The bar's **Reset** button calls `B:ResetView`. Neither touches the other tab's slot. A
  profile event puts every tab back on the new profile's view for it (or stock) through
  `B:ClearAllTabs`, which writes nothing. `NS.MIGRATIONS[5]` made the slots from the old single
  `savedView` once (schema v5).
- **Minimap button position.** Storage key `db.global.minimap.minimapPos`. Owner **`NS.Launcher`**
  (`core/LauncherSetup.lua`), which hands `db.global.minimap` to LibDBIcon at `Register` time.
  Writer: LibDBIcon itself, when the player drags the button
  (`libs/LibDBIcon-1.0/LibDBIcon-1.0.lua`, its drag `onUpdate`). The addon never writes the field. The same table
  holds `hide`, the Minimap button row's stored key (CLI path `minimap.shown`), so the addon never
  replaces the table whole either. AceDB supplies
  it from `defaults/Global.lua`, and the seam has no seed of its own. It was `NS.Browser`'s
  `B:SetupMinimap` until the launcher was adopted (`launcher-§1`).

`NS.MIGRATIONS[3]` lifted the first three out of `db.global` once (schema v3), and
`NS.MIGRATIONS[5]` split the saved view into its per-tab slots once (schema v5); no other step
touches any of the six. AceDB's profile switch, copy and reset replace all but the minimap position along with everything
else in the profile; the standard does not count a wholesale replacement as a writer to name. **The
minimap position is account-wide**: `db.global.minimap` is in no profile, so no profile event reaches it, and
both keys in it are per-installation display preferences rather than settings (`launcher-§3` — see
[launcher.md](launcher.md#the-button-survives-a-reset-and-that-is-a-property-of-the-setting)).

## Storage carve-outs

**Storage carve-outs** are `architecture-§5` **named non-setting state**. No settings control sets them and
no row addresses them, and each is written by its one owner module rather than through
`Schema:Set`:
- `settings.window`, the main window's geometry (owner `modules/Browser_Chrome.lua`);
- `settings.sessionWindow`, the session window's geometry (owner `modules/SessionWindow.lua`);
- `db.profile.savedViews`, the filter bar's saved baseline per tab (owner `modules/Browser_Views.lua`);
- `settings.windowMinimized` and `settings.sessionWindowMinimized`, the two windows' folded states,
  written only by each window's minimize mark (owner `modules/Browser_Chrome.lua`, MIN-BL).

`db.global.minimap.minimapPos` is the sixth, with a different writer: LibDBIcon stores the
button's position there on a drag, in the table **`NS.Launcher`** (`core/LauncherSetup.lua`) hands
it at `Register` time. That table also holds `hide`, the Minimap button row's stored key (CLI path
`minimap.shown`), so the addon never replaces it
whole — and it is account-wide, so *Reset all settings*, a profile reset, never reaches it: both keys
in it are per-installation display preferences rather than settings (`launcher-§3`). It comes from the AceDB default, and the seam has no seed of its own. `B:SetupMinimap` did
this until the launcher was adopted (`launcher-§1`). [Registry, recorded data and named-state writers](#registry-recorded-data-and-named-state-writers)
names every writer of all six and the act that reaches each. That naming is what makes them
compliant, so none has a `Documented deviations` row. A new writer of any of them joins that list.

**The probe record is diagnostic recorded data, not a setting** (`architecture-§5` named non-setting
state). `db.global.probe` is `{ active, client, build, startedAt, stoppedAt, dropped, entries }`, the
entries capped at 200 (`P.CAP`), oldest first. Its one writer is `NS.Probe` (`modules/Probe.lua`),
reached only from `/bl probe start|stop|clear` and from the events a started probe listens to.
It has no default in `defaults/Global.lua`, so it is created by the first `start` and no migration is
owed; it is account-wide and in no profile, so no profile event or reset reaches it, and only
`/bl probe clear` empties it. [forever-probes.md](forever-probes.md) lists the entry fields.

**The bank shapes are the readiness guard's memory, not a setting** (`architecture-§5` named
non-setting state). `db.global.bankShape` is `{ [<record key>] = { [bagID] = slots } }`, the slot
count of every bank container on that character's last ready read. Its one writer is
`NS.Ledger` (`L:ShapeMemory` and `L:ForgetBankShape`, `modules/Ledger.lua`), on every bank read
the guard judges ready or re-anchors. It survives a reload so the first bank open of a session is
guarded too (BL-REV); a simulated world's shape is never stored. It has no default, so no
migration is owed, and no profile event or reset reaches it.

**The skin notice record is the one-time notice's memory, not a setting** (`architecture-§5` named
non-setting state). `db.global.skinNotice` is a number, account-wide: the `SKIN_NOTICE_VERSION` this
account last claimed or recorded, so a profile switch never shows the notice twice. Its owner is
`core/SkinSetup.lua`, and its one writer is that file's `noticeStore.set`, called only by the
library's `O.SkinNotice` (LibKa0s OptionsSkinPicker) through `O.SkinNoticeArm` from
`NS.MaybeShowSkinNotice`, at login or on its combat retry. It writes the version when this addon shows the notice, or when another addon
already claimed it this session; a stood-down addon never shows it, and writes only in that second
case.
It has no default, so no migration is owed, and no profile event or reset reaches it.

**The filter id-sets are a structural registry, not a carve-out** (`architecture-§5`).
`db.profile.blacklist` and `db.profile.whitelist` are item-id sets the player adds to and removes
from, and no row path names them. Their one runtime writer is `NS.Filters` (`modules/Filters.lua`),
which writes copy-on-write, re-caches the capture gate and fires `LedgerChanged`. Their one load pass
is `NS.MIGRATIONS[3]`, which lifted them out of `db.global`. See
[Registry, recorded data and named-state writers](#registry-recorded-data-and-named-state-writers).

**The saved views** — `db.profile.savedViews[tab]` holds, for each ledger-window tab (`History`,
`Insights`), the grouping, sort, date range, search text and the five multi-select column filters,
captured by the filter bar's **Save** button on that tab. A slot is *absent* until the user saves on
that tab: no key is what "nothing saved" means, so an empty table stays available to mean a
deliberately all-cleared save. **Clear** returns the active tab to its own slot (or to `STOCK_VIEW`
when absent); **Reset** discards the active tab's slot only; the global reset
(`Sl:ResetEverything`, behind every reset control) discards them all. Each tab also keeps its own
**live** filter state for the session: a tab switch captures the outgoing tab's view and character
selection and paints the incoming tab's (`B:SwapTabState`), or, on a tab's first visit, its
baseline. The live states are never persisted. The character
scope is deliberately *not* part of a view — it is a per-session default of Current that widens on
demand, so a stale save can never pin the window to one alt. Applied at frame build and again on
every profile event (the new profile's views), so closing and reopening the window mid-session keeps
whatever you were working with.

**The movement log is recorded data, not a carve-out or a registry** (`architecture-§5` named
non-setting state). `db.global.ledger` is owned by `NS.Database`, and only its `Add`, `Delete`,
`DeleteAt`, `Purge` and `PruneOld` write it. `PruneOld` runs off the account-wide
`settings.retentionDays` row.
[Registry, recorded data and named-state writers](#registry-recorded-data-and-named-state-writers) names the act that reaches each
writer.

**Not settings:** the debug *logging* flag is `NS.State.debug` — session-only, off at login, never
written to SavedVariables. The current banking session's movements are `NS.State.sessionEntries` —
references to already-stored entries, held only while a bank frame is open and never persisted.
The sample ledger is `NS.State.testRecords`, never persisted either. Its switch, `state.testMode`
(the Master controls **Test mode** box), is a schema row but a **session-only** one: it answers
through `LT:IsTestMode()` and writes nothing to SavedVariables. The simulator's box, `state.sim`
(Master controls **Sim mode**, R6-SIM), is session-only the same way: the composer's `get` and `set`
read and drive `NS.IsSimMode` / `NS.ToggleSim`, and nothing is stored.
