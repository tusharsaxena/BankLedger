# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_util.lua (45)

- Util.PlayerKey is the player's record key on this client
- Util.PlayerKey on regional names is the character key, so two Traxexes do not collide
- Util.PlayerKey without regional names joins name and realm, realm spaces stripped
- Util.RecordKey is the one join: Name-Realm with a realm, the whole name without one
- Util.FormatDate uses the locale-unambiguous DD-MMM-YYYY form
- Util.FormatClock renders HH:MM
- Util.PlainMoney always renders gold, silver and copper parts
- Util.PlainMoney renders zero rather than an empty string
- Util.PlainMoney renders nil as empty
- Util.FormatMoney is blank for nothing and compact for a real amount
- Util.FormatMoney prefers C_CurrencyInfo.GetCoinTextureString and passes the glyph height
- Util.FormatMoney falls back to GetMoneyString when C_CurrencyInfo has no coin string
- Util.FormatMoney never reads the bare GetCoinTextureString global
- Util.EntryType is the stored item type for an item movement
- Util.EntryType is Gold for a gold movement, which stores no type
- Util.EntryType is blank for an uncached item and for nothing at all
- Util.ClassIconMarkup carries the class's slice of the icon sheet
- Util.ClassIconMarkup honors a requested size
- Util.ClassIconMarkup is empty for an unknown or missing class
- Util.FormatBytes steps through B, kB and MB
- Util.RangeFrom returns nil for the no-bound 'all' range
- Util.RangeFrom windows are ordered today > 7d > 30d
- NS.IsConcatSafe accepts an ordinary value
- NS.IsConcatSafe rejects a value table.concat would refuse
- NS.SafeToString substitutes a sentinel for an unconcatenable value
- NS.SafeToString passes nil and booleans through unmasked
- NS.Print prefixes the cyan [BL] tag and space-joins its arguments
- NS.Print never raises on a value that would break table.concat
- NS.Print survives the AceConsole embed (architecture-§2)
- Util.WowheadURL carries every bonus id from the item link
- Util.WowheadURL stops at the declared bonus count
- Util.WowheadURL omits the bonus query for an item that has none
- Util.WowheadURL falls back to the stored item id when there is no link
- Util.WowheadURL accepts a bare item string as well as a full hyperlink
- Util.WowheadURL returns nothing for a row with no item at all
- Util.ApplyMasterFrame applies scale, alpha AND the lock to one frame
- Util.ApplyMasterFrame with keepScale applies all but the scale
- Util.ApplyMasterFrame clamps a master alpha that would hide the addon outright
- Util: every stop the Master alpha slider offers is a stop the drawing code draws
- Util.VisibilityAllows answers all four modes against the combat state
- Util.ApplyVisibility hides only what was up, and re-shows only what IT hid
- Browser:Show refuses while General visibility says no
- Util.ResetWindowPositions clears BOTH windows' stored geometry
- ApplyVisibility hides only open windows and re-shows exactly those on the way back
- ApplyVisibility and ApplyMasterChrome build no table literal per call

### test_compat.lua (20)

- Compat.GetItemDetails returns name, quality, type, subtype and vendor price
- Compat.GetItemDetails returns nil for an item the client has not cached
- Compat.ItemNameQuality resolves an id the client knows
- Compat.GetContainerNumSlots reports zero for an unreachable container
- Compat.GetContainerSlot returns a normalized triple for a filled slot
- Compat.GetContainerSlot returns nil for an empty slot
- Compat.GetGuildName returns the player's guild
- Compat.GetMoney reads the carried balance
- Compat.GetStoreMoney reads the guild bank's own balance while the frame is open
- Compat.GetStoreMoney returns nil for the guild bank when the frame is closed
- Compat.GetStoreMoney reads the warband balance by BankType name, not by number
- Compat.GetStoreMoney returns nil for a store that holds no coin of its own
- Compat.GetStoreMoney returns nil when the build exposes no reader
- Compat.PlayerName answers the name and the normalized realm, whitespace stripped
- Compat.PlayerName falls back to GetRealmName, then to 'Unknown'
- Compat.PlayerName on regional names answers the whole 'First Surname' and no realm
- Compat.PlayerName on regional names never reads the realm
- Compat.PlayerName on regional names: no surname answers the name alone, no name 'Unknown'
- Compat.PlayerClass answers the classFile, read at call time
- compat boundary: no player identity read outside core/Compat.lua

### test_compat_client.lua (10)

- compat client: ClientKey, IsForever and IsRetail answer the kit profile on both arms
- compat client: ForClient(nil) is true, a declared client only on that client, an unknown token raises
- compat client: a client that is neither answers nil and serves undeclared features only
- compat client: RegionalNames follows RegionalUniqueNamesEnabled, false where it is absent
- compat client: UnitCharacterName is the whole name with regional names, name and realm without
- compat client: UnitCharacterName never answers a secret name
- compat client: CharacterKey is this client's AceDB character key; nil without the library
- compat client: RealmKey is the realm without regional names, the ruleset with them; nil without the library
- compat client: no shipped file but core/CompatClient.lua reads a project id or the regional-names switch
- compat client: core/CompatClient.lua loads straight after core/Compat.lua and before core/SimSetup.lua

### test_constants.lua (28)

- Constants: every Store enum member the client has appears in the display order
- Constants: every Store enum member the client has has a display label
- Constants: every Store enum value equals its key (the stable stored form)
- Constants: every Direction enum member has a label and a sign
- Constants: a deposit signs positive and a withdrawal negative
- Constants: every Kind has a label
- Constants: the bag id group covers the backpack, four bags and the reagent bag
- Constants: the bank group is exactly the client's character-bank tabs (6 Retail, 9 Forever)
- Constants: the warband bank spans Retail's five account tabs
- Constants: each container group is exactly the client's ids, sorted
- Constants: with no Enum.BagIndex the bags fall back to 0..5 and the banks are empty
- Constants: an Enum.BagIndex naming no bag falls back to 0..5 and keeps the banks it names
- Constants: the patterns are anchored and case-sensitive (look-alike names match nothing)
- Constants: no container id belongs to two stores
- Constants: no group lists the same id twice
- Constants: the enum's type constants are never mistaken for containers
- Constants: every container-backed store resolves to a non-empty group
- Constants: the guild bank is NOT container-id scanned
- Constants: the store mute options exclude BAGS
- Constants: every quality option carries a numeric value and a label
- Constants: a skinned settings page draws each quality name in the skin's q.* color
- Constants: a stock settings page draws each quality name in the client's color
- Constants: the quality labels are read fresh, so a skin switch reaches them
- Constants: the retention presets offer an 'Always' (0) option
- Constants: every store has a display color
- Constants: every direction has a color and a glyph
- Constants: every open-frame context has a Ledger store list
- Constants: C.Context is its own axis, not a subset of C.Store

### test_warband_client.lua (10)

- warband: declared Retail-only, its ForClient answer the running client's
- warband: the store is in the order, labels and container groups on Retail only
- warband: no container group holds an account-bank tab on WoW Forever
- warband: the Banks to record options and the schema row offer it on Retail only
- warband: the bank frame reaches it, and it holds coin, on Retail only
- warband: the capture copy names the warband bank on Retail only
- warband: the Insights gold cards' tooltips name it on Retail only
- warband: the test-mode dataset has Warband Bank rows on Retail only
- warband: the session preview shows the Warband Bank on Retail only
- warband: the simulator registers the warband scenario and step on Retail only

### test_keyring_client.lua (5)

- keyring: the mock's enum names Keyring = -1 on both clients
- keyring: the library's bags patterns are a row per client, the keyring on Forever's only
- keyring: the bags group holds -1 on WoW Forever and not on Retail
- keyring: a key carried from the keyring into the bank is a deposit on WoW Forever only
- keyring: a key moved between the keyring and the backpack writes nothing

### test_testmode_client.lua (15)

- test mode: the seeds are a per-client table picked once by the sample key
- test mode: Retail's seed row has its thirteen classes and the modern capitals (TS-10)
- test mode: WoW Forever's seed row has only the classic classes, no Evoker
- test mode: WoW Forever's zones are the classic capitals, none of Retail's
- test mode: every class in each row has a library character, shared or from the seeded crowd
- test mode: the dataset's classes and zones are this client's own
- test mode: the sample's hours lean to the evening whatever time it is turned on (TS-1)
- test mode: Retail's dataset is pinned, row for row (re-pinned for TS-1, TS-6 and TS-10)
- test mode: WoW Forever's dataset is pinned, row for row (TS-1, TS-6 and TS-10) (skipped: Forever-only: pins WoW Forever's dataset)
- test mode: WoW Forever's dataset is deterministic across runs
- test mode: every row's item id is its client's own, and the export names it (TS-1)
- test mode: the sample item tables carry every quality pool, per client (TS-1)
- test mode: the Retail sample draws an artifact and an heirloom row (TS-1)
- test mode: the sample holds a gold amount wider than the Qty column (TS-6)
- test mode: every class the client has appears (TS-10)

### test_names_client.lua (9)

- names: the Character dropdown width is a per-client table picked once by ClientKey()
- names: the toolbar floor counts the client's Character dropdown width
- names: the built Character dropdown has the client's width
- names: a sample character's closed label fits the Character dropdown on WoW Forever
- names: ShortChar keeps the client's distinguishing part of the key
- names: a per-character bar truncates a long name and its tooltip keeps it whole
- names: a stacked or split character row's tooltip carries the whole WoW Forever name
- names: Truncate never cuts inside a multibyte character
- names: the Character column describes the client's key shape

### test_wowhead_client.lua (6)

- wowhead: the item URL base is a per-client table picked once by ClientKey()
- wowhead: Util.WowheadURL builds on the client's base
- wowhead: the bonus query rides on the client's base
- wowhead: a link with no bonuses gives a plain item URL on the client's base
- wowhead: the CSV export's wowhead column carries the client's base
- wowhead: no gold row gets a URL on either client

### test_clients_shape.lua (8)

- clients: the TOC carries the Retail and the WoW Forever number, and no load-gating line
- clients: the Forever number arms the kit's missing-globals scan for both clients
- clients: the README's H1, badge and closing sentence name both clients
- clients: CLAUDE.md, testing.md and DEPENDENCIES.md name both kit profiles in the gate
- clients: docs/forever-quirks.md carries the vendored Forever catalog and the addon's own section
- clients: ARCHITECTURE.md's doc map and at-a-glance row read Retail · Forever
- clients: every declared feature is present where declared and absent where not
- clients: ARCHITECTURE.md's per-client table has a row for every declared feature

### test_filters.lua (13)

- Filters: an added id reads back as blacklisted
- Filters: adding the same id twice is a no-op the second time
- Filters: adding to one list removes the id from the other
- Filters: removing an id that is not on the list reports no change
- Filters: a removed id is no longer blacklisted
- Filters: a non-numeric id is rejected rather than stored
- Filters: a write never mutates the previously stored table in place
- Filters.SortedIDs returns the ids in ascending order
- Filters.ClearList empties one list and reports how many went
- Filters.ClearList on an empty list reports zero
- Filters.ClearList ignores an unknown list name
- Filters: a list change re-caches the capture gate's upvalues
- Filters: the Clear all confirms report the count as printer arguments

### test_ledger.lua (82)

- Ledger.Diff: stack leaving bags and arriving in the store is a DEPOSIT
- Ledger.Diff: stack leaving the store and arriving in bags is a WITHDRAW
- Ledger.Diff: a partial stack move records only the quantity that actually moved
- Ledger.Diff: quantity is the smaller of the two sides when they disagree
- Ledger.Diff: an item that only appears in bags is not a bank movement
- Ledger.Diff: an item that only appears in the store is not a movement
- Ledger.Diff: identical snapshots produce nothing
- Ledger.Diff: several items in one pass each get their own movement
- Ledger.Diff: movements come back in ascending itemID order (deterministic)
- Ledger.Diff: the store name is carried on every movement
- Ledger.Diff: money leaving the player and arriving at the store is a DEPOSIT
- Ledger.Diff: money leaving the store and arriving at the player is a WITHDRAW
- Ledger.Diff: a purse drop the store's balance does not mirror is NOT a deposit
- Ledger.Diff: a store balance change the purse does not mirror is not a movement
- Ledger.Diff: both balances falling together is not a movement
- Ledger.Diff: the recorded amount is the smaller of the two deltas
- Ledger.Diff: an unreadable store balance produces no money movement
- Ledger.Diff: a balance readable on only one side produces no money movement
- Ledger.Diff: money is ignored at a store that holds no gold
- Ledger.Diff: an unchanged balance produces no money movement
- Ledger.Diff: the money movement sorts after the item movements
- Ledger:ScanStore sums stacks across every container id of a store
- Ledger:ScanStore returns an empty map for a store with no reachable containers
- Ledger:Snapshot captures bags, every reachable store and the money balance
- Ledger:Snapshot carries each money-holding store's own balance
- Ledger:Snapshot omits a store balance this build cannot read
- Ledger:StoresFor: the bank frame reaches the character bank and the warband tabs
- Ledger:StoresFor drops a store this build has no container for
- Ledger:StoresFor: the guild bank frame reaches only itself
- Ledger:StoresFor: an unknown context reaches nothing
- Ledger:Reconcile records a bags-to-character-bank deposit
- Ledger:Reconcile records a warband move with no warband open event at all
- Ledger:Reconcile writes ONE row, not one per store the frame reaches
- Ledger:Reconcile records a withdrawal back out of the bank
- Ledger:Reconcile writes nothing when no frame is open
- Ledger:CloseContext reconciles once more, then disarms
- Ledger:GateReason allows an ordinary item move
- Ledger:GateReason blocks everything while capture is disabled
- Ledger:GateReason blocks an item below the minimum quality
- Ledger:GateReason lets a whitelisted item through the quality gate
- Ledger:GateReason skips an uncached item when a minimum quality is set
- Ledger:GateReason records an uncached item at the default threshold
- Ledger:GateReason lets a whitelisted uncached item through
- Ledger:GateReason asks the client to cache an item it had to skip
- Ledger:GateReason blocks a blacklisted item even when it would otherwise pass
- Ledger:GateReason blocks a muted store
- Ledger:GateReason blocks item moves when item tracking is off
- Ledger:GateReason blocks money moves when gold tracking is off
- Ledger:GateReason ignores the quality gate for a money move
- Ledger:BuildEntry stamps who, where and when onto an item movement
- Ledger:BuildEntry enriches an item movement from the item cache
- Ledger:BuildEntry names a money movement and leaves the item fields empty
- Ledger:BuildEntry stamps the guild name on a guild-bank movement only
- Ledger:Record appends a gated-in movement to the ledger
- Ledger:Record drops a gated-out movement and writes nothing
- Ledger.MoveSummary renders one line per pass, not one per item (debug-logging-§9)
- Ledger.DiffSummary reports both sides and the move count
- Ledger.CountKinds counts distinct ids, not stack sizes
- Ledger:Diagnose reports the open store and the resolved id groups
- Ledger:Diagnose lists the BagIndex members the client exposes
- Ledger:Diagnose probes containers and reports only the ones with slots
- Ledger:Diagnose never raises when no container is reachable
- Ledger:ScanStore hands back the first hyperlink seen for each item
- Ledger:Snapshot carries a links table beside the counts
- Ledger.Diff attaches the observed link to a deposit
- Ledger.Diff attaches the observed link to a withdrawal
- Ledger.Diff leaves the link nil when neither snapshot observed one
- Ledger:BuildEntry keeps the scanned link over the one derived from the id
- Ledger:BuildEntry falls back to the item cache's link when the move carries none
- Ledger:BuildEntry takes the quality from the moved link, not the base item
- Ledger:BuildEntry still enriches from the id when the move carries no link
- Ledger:GateReason judges the quality gate on the moved link
- Ledger:Diagnose characterization: the whole dump, line for line
- Ledger:Diagnose characterization: a raising money reader reads ERROR, an absent one absent
- Ledger:Diagnose characterization: no C_Bank, no BankType, no Account member
- Ledger:Diagnose characterization: no BagIndex, ties sorted by name, unhooked, nothing refused
- Ledger.HANDLERS: every event the Ledger registers maps to a handler and reaches Dispatch
- Ledger.HANDLERS: every client handler is registered, and the pseudo-events are not
- Ledger:Dispatch answers 0 and runs nothing while disabled, 1 after running the handler
- Ledger:Dispatch stops a running simulation on a REAL frame edge, before the handler runs
- Ledger:Dispatch answers 0 for an event with no handler
- Ledger: the guild-bank hooks dispatch their pseudo-events, and return first while stood down

### test_backfill.lua (16)

- backfill: Collect lists distinct incomplete item ids in ledger order, capped, with their rows
- backfill: Apply fills nil fields only, counts the rows it changed, and is idempotent
- backfill: an uncached row gains name, quality, type and sub-type once the client answers
- backfill: a present name or quality is never overwritten
- backfill: a second pass changes nothing and sends nothing
- backfill: at most BACKFILL_MAX_IDS distinct ids are requested per pass
- backfill: gold rows and complete rows are never touched
- backfill: a stored link resolves through the link, not the base id
- backfill: answers arriving one by one still send exactly one LedgerChanged
- backfill: a pass that fills nothing sends nothing
- backfill: a stand-down mid-pass lets go of the event and writes nothing afterwards
- backfill: the timeout ends the pass and leaves unresolved rows untouched
- backfill: the login timer runs it once, right after the retention prune
- backfill: the debug console says what the pass filled, asked for and left
- backfill: a ledger with nothing to fill writes no line (quiet steady state)
- backfill: a login into combat holds the prune and the pass until combat ends

### test_ledger_guildbank.lua (26)

- Ledger:ScanGuildBank sees nothing from a tab that was never queried
- Ledger:QueryGuildBankTabs asks for every tab
- Ledger:ScanGuildBank reads a tab once it has been queried
- Ledger:OpenContext queries the guild bank tabs on open
- Ledger:OpenContext does NOT query guild tabs for the bank frame
- Ledger: a guild-bank deposit is recorded
- Ledger:Diagnose reports the guild-bank API and per-tab contents
- Compat.GetGuildBankSlot survives a build with no guild-bank API
- Ledger: the guild-bank frame showing arms the context
- Ledger: the guild-bank frame showing never steals an open bank context
- Ledger:OnAddonLoaded hooks the frame when Blizzard_GuildBankUI arrives
- Ledger:OnGuildBankData arms when the guild-bank window is explicitly visible
- Ledger:OnGuildBankData does NOT arm when there is no guild-bank window
- Ledger:OnGuildBankData does NOT arm when the guild-bank window is hidden
- Ledger:OnGuildBankData still reconciles a context that is already open
- Ledger:OnGuildBankData queries the tabs when it arms
- Ledger:OnGuildBankData never steals the context from an open bank frame
- Ledger:OnGuildBankData re-arms without churning the baseline once armed
- Ledger: a guild-bank deposit is recorded with no open event at all
- Ledger: the guild bank disarms once its window has gone
- Ledger: hiding the guild-bank frame disarms it there and then, with no event
- Ledger: the guild-bank OnHide hook is installed once, not once per data event
- Ledger:Diagnose reports whether the guild-bank frame hooks are installed
- Ledger: hiding the guild-bank frame leaves an open BANK frame alone
- Ledger: an unknown window state does NOT disarm the guild bank
- Compat.IsGuildBankVisible is three-valued

### test_ledger_settling.lua (35)

- reEnable leaves the addon's own event registrations standing
- Ledger:Enable registers every event on a build that has them all
- Ledger:Enable survives a retired event and still binds the rest
- Ledger:Enable binds the capture events even when several are retired
- Ledger:Enable never lets a rejected open event silence the others
- Ledger:Enable registers no GUILDBANKFRAME_* event
- NS.RegisterEventSafely reports whether the binding took
- Ledger:Diagnose names the events this build rejected
- Ledger:ScheduleReconcile coalesces a burst of events into ONE pass
- Ledger: a movement whose halves arrive in separate events is still recorded
- Ledger: a withdrawal whose halves arrive separately is also recorded
- Ledger: two separate actions stay two separate rows
- Ledger:ScheduleReconcile does nothing when no frame is open
- Ledger:CloseContext runs the pending pass instead of waiting out the debounce
- Ledger.SnapshotsDiffer spots a change on any side
- Ledger.HeldBaseline holds exactly the ids that changed on any side and did not settle
- Ledger: a movement whose halves are SECONDS apart is still recorded
- Ledger: gold spent at the bank window is not recorded as a warband deposit
- Ledger: a real gold deposit still records when the store balance lands a pass later
- Ledger: a character-bank deposit whose halves arrive in separate events is recorded
- Ledger: a character-bank withdrawal whose halves arrive separately is recorded
- Ledger: a character-bank deposit whose halves are SECONDS apart is recorded
- Ledger: a guild-bank gold deposit records when the vault's balance lands a pass later
- Ledger: a one-sided change that never completes re-anchors after the timeout
- Ledger: a completed move does not wipe another item's lagged warband half
- Ledger: a completed move does not wipe another item's lagged character-bank half
- Ledger: a completed item move does not wipe a lagged gold half
- Ledger: a re-anchored loot does not pair with a later unrelated deposit
- Ledger: an unchanged world advances the baseline without waiting
- Ledger: a completed movement clears the settle wait
- Ledger: a movement the capture gate refuses settles without waiting
- Ledger: a deletion writes no row and arms ONE deadline, not a poll
- Ledger: the deadline is armed for the REMAINING window, not a fixed retry
- Ledger: the deadline never schedules a near-zero timer
- Ledger: firing the deadline re-anchors and stops waiting

### test_bank_readiness.lua (29)

- readiness: Compat.CanViewCharacterBank answers C_Bank.CanViewBank(Enum.BankType.Character)
- readiness: Compat.CanViewCharacterBank is nil without Enum.BankType, false for a nil answer
- readiness: ReadableStores drops the character bank only on an explicit false
- readiness: the judgment of visit 2 with a partly loaded bank is 7,8
- readiness: the judgment of visit 2 with every tab ready is nil
- readiness: the judgment of a first visit (no memory) is nil
- readiness: the judgment of an unbought tab (remembered at 0) is nil
- readiness: the judgment of a tab the memory never saw is nil
- readiness: the judgment of a remembered tab the shape does not carry is nil
- readiness: the judgment of a tab that grew is nil
- readiness: the judgment of every tab still loading is 6,9,14
- readiness: without LibKa0s the container reads degrade (bags 0..5, no bank, nothing unready)
- readiness: BAG_CONTAINER_UPDATE and BANK_TABS_CHANGED are capture cues on both clients
- readiness: a cue event with the bank open schedules one debounced re-read
- readiness: a first visit takes its baseline even with tabs at 0 slots (no memory yet)
- readiness: a visit writes the live bank's shape to SavedVariables under the record key
- readiness: the first visit after a reload is guarded by the shape the last session stored
- readiness: visit 2 with a partly loaded bank takes no baseline
- readiness: a tab loading while the bags lose the same item writes no phantom deposit
- readiness: a tab dropping to 0 mid-visit holds the baseline and writes no phantom withdrawal
- readiness: once the loading bank is ready, a real deposit is recorded
- readiness: a movement made while the bank was loading mid-visit is recorded once it is ready
- readiness: a tab that stays at 0 past the deadline is re-anchored, never diffed
- readiness: a tab that never had slots (an unbought tab) never blocks the baseline
- readiness: the bags have no guard (only bank containers are judged)
- readiness: the shape memory is the live world's, never a running simulation's
- readiness: at a warband-only banker the character bank is not read
- readiness: at a warband-only banker the Warband Bank is still recorded
- readiness: a nil CanViewBank answer (cannot tell) still reads the character bank

### test_probe.lua (21)

- probe: the four verbs, and a bare or unknown word prints the usage
- probe: /bl probe is a top-level verb, and /bl debug probe is an alias to the same act
- probe: status with no record says the probe is off, in the debug console
- probe: status is a report: the record goes to the debug console through D:Report
- probe: start stamps the client and the build into db.global.probe and arms
- probe: the start facts carry the money-text readers, the identity and the instance
- probe: the start facts record the keyring's slots and contents
- probe: a bank open records the bank facts at the open, +1 s and +3 s
- probe: a bank read records the -2 socket reads through ItemLocation and GetContainerItemInfo
- probe: a bank read without ItemLocation still records the GetContainerItemInfo read
- probe: the bank cue events are recorded with the seconds since the open
- probe: the banker's interaction type is recorded by number and name
- probe: a guild banker records the guild-vault reads at the open, +1 s and +3 s
- probe: GUILDBANKFRAME_OPENED alone takes the guild-vault reads
- probe: the record is capped; the oldest entries go and the drop is counted
- probe: the newest start entry is never evicted by the cap
- probe: a resumed probe records fresh start facts, and only the newest start is pinned
- probe: stop unarms, stamps the stop and keeps the record
- probe: clear empties the entries and keeps the probe's state
- probe: start is refused while the addon is disabled, and a disable disarms a running probe
- probe: the record is db.global's, and the TOC declares no new SavedVariables global

### test_database.lua (56)

- Database:Add appends and returns the new index
- Database:Add fires EntryAdded on the bus
- Database: two consumers of one message both receive it
- Database:QueryList with no filter returns everything
- Database:QueryList filters on a scalar store
- Database:QueryList filters on a store SET (multi-select)
- Database:QueryList filters on direction
- Database:QueryList filters on kind
- Database:QueryList filters on character
- Database:QueryList filters on item sub-type
- Database:QueryList filters on an item sub-type SET (multi-select)
- Database:QueryList filters gold movements under the type 'Gold'
- Database:QueryList mixes Gold with real item types in one set
- Database:QueryList filters on an exact quality
- Database:QueryList filters on a quality SET
- Database:QueryList filters on a from/to timestamp window, inclusive
- Database:QueryList text search is a case-insensitive substring on the item name
- Database:QueryList combines filters with AND
- Database:QueryList returns nothing when the filters exclude everything
- Database:Export returns plain copies, not the stored tables
- Database:DeleteAt removes one entry and compacts the array
- Database:DeleteAt rejects an out-of-range index
- Database:Delete removes every entry matching the predicate
- Database:Purge empties the ledger and reports the count
- Database:Delete traces one [Data] line naming how many entries it removed
- Database:Delete writes no line while logging is off
- Database:PruneOld drops entries past the retention window
- Database:PruneOld keeps everything when retention is Always (0)
- Database:PruneOld broadcasts LedgerChanged only when a row actually went
- Database:StorageStats reports count, span and an estimated size
- Database:StorageStats reports a zero span for an empty ledger
- Database:ActiveLedger prefers the test dataset when one is published
- Database:Add writes to the session sim log, never the saved ledger, while one is set
- Database:Add stamps nothing while no sim log is set
- Database:ActiveLedger prefers the sim log over the test dataset
- Database:DatasetKind answers sim, test or live in that precedence
- Database:Purge with a sim log set still purges the real ledger only
- RunMigrations stamps a schema version onto a fresh database
- RunMigrations is idempotent — running it twice changes nothing
- NS.MigrationSummary renders a readable one-liner
- NS.InitSummary identifies the build, schema, profile and size
- RunMigrations strips vendorPrice from every stored entry and bumps to v2
- RunMigrations is idempotent on an already-migrated database
- RunMigrations treats a database with no schemaVersion key at all as v1
- RunMigrations announces the v1->v9 pass in one [Migrate] line
- RunMigrations walks a stamp-less EMPTY store to the current version, touching no rows
- RunMigrations stamps a stamp-less store whose ledger is nil, without raising
- RunMigrations walks an AceDB-backfilled 0 with vendorPrice rows to v2 and strips them
- RunMigrations leaves the stamp at the last completed step when a step raises
- ResetEverything leaves the store stamped at NS.SCHEMA_VERSION
- RunMigrations survives a database with no ledger at all
- RunMigrations never downgrades a future schema version
- Database:Export never emits a vendorPrice field
- Database: defaults declare schemaVersion = 0 (savedvariables-§1)
- Database: a fresh database needs no migration
- Database: an older database is migrated up to the current version

### test_stats.lua (58)

- Stats: the entry total counts every movement in scope
- Stats: item quantities split by direction
- Stats: gold in, gold out and the net between them
- Stats: distinct items counts item ids, not movements
- Stats: distinct characters counts the players involved
- Stats: the first and last timestamps bracket the data
- Stats: active days counts distinct calendar days
- Stats: byStore counts movements per store
- Stats: byDirection counts deposits and withdrawals
- Stats: byKind separates item movements from gold movements
- Stats: byChar carries a per-character count
- Stats: charByStore is a per-character by-store matrix
- Stats: byItemType counts item movements only
- Stats: topItems ranks by number of moves, most first
- Stats: the busiest day is the one with the most movements
- Stats: a filter narrows every total, not just the count
- Stats: an empty result set produces zeroed totals rather than nil
- Stats: byItemSubType counts item rows by sub-type
- Stats: byQuality counts item rows by quality id
- Stats: byQuality ignores gold, which has no quality
- Stats: byZone counts movements by where they happened
- Stats: topZones ranks the banking spots, count-desc
- Stats: byHour and byWeekday bucket every movement exactly once
- Stats: byWeekdayHour counts every movement once and agrees with the weekday and hour counts
- Stats: a stepped pass answers the same byWeekdayHour as a pass in one go
- Stats: byWeekday is keyed 0..6 with Sunday as 0
- Stats: moneyByStore totals gross coin per store
- Stats: moneyByDay totals coin per calendar day, items excluded
- Stats: totals.moneyMoved is gross coin, not net
- Stats: totals.netItems signs the item flow like netMoney signs gold
- Stats: charByDirection splits each character's movements in and out
- Stats: storeByDirection splits each store's movements in and out
- Stats: topItemsByQuantity ranks the item index by stack count
- Stats: the two top-item rankings share one record per item
- Stats: topItems still ranks by movement count, unchanged
- Stats: every new breakdown is empty rather than nil on an empty ledger
- Stats: the new breakdowns honor the filter like every other key
- Stats no longer reports any value figure
- Stats: netByStore counts movements, deposits positive
- Stats: itemsMoved totals every stack unit that crossed the line
- Stats: topStore names the store with the most movements
- Stats: topStore is nil on an empty slice
- Stats: qualityByDirection is keyed on the numeric quality id
- Stats: itemTypeByDirection and itemSubTypeByDirection split by direction
- Stats: the direction split always sums back to its parent breakdown
- Stats: item records split their moves and quantities by direction
- Stats: the In and Out item rankings sum back to the combined ranking
- Stats: byZone keeps its plain count-map shape for the CSV
- Stats: topZones records carry the in/out split
- Stats: topTypeSub ranks type and sub-type pairs with a display label
- Stats: topItemsByStore ranks each store's items independently
- Stats: per-store item records split moves by direction
- Stats: the per-store In and Out lists rank independently
- Stats: a store with no withdrawals has an empty per-store Out list
- Stats: the day, hour and weekday buckets match date() under a daylight-saving switch
- Stats: the day, hour and weekday buckets match date() under a half-hour zone
- Stats: one pass asks date() about the days it spans, not once or twice a row
- Util day clock: a local day's key and label are the strings date() gives

### test_ledgertable.lua (70)

- LedgerTable:CellText renders the direction as a human label
- LedgerTable:Column exposes the spec behind a key, and nil for an unknown one
- LedgerTable:PaintCell writes the column's text into the cell
- LedgerTable:PaintCell drives the direction glyph only for the Direction column
- LedgerTable:PaintCell is a safe no-op for a missing cell or column
- LedgerTable:CellText renders the store as a human label
- LedgerTable:CellText labels a Warband Bank row (Retail)
- LedgerTable:CellText falls back to 'Item <id>' for an uncached item
- LedgerTable:CellText shows a gold row's amount as money in the Qty column
- LedgerTable:CellText shows the stack size for an item row
- LedgerTable:CellText renders the quality label, and blank when unknown
- LedgerTable:CellText shows a dash for a gold row's quality
- LedgerTable:CellText renders the item type and sub-type, and blank when unknown
- LedgerTable:CellText types a gold row as Gold on both type columns
- LedgerTable:CellText returns empty for an unknown column key
- LedgerTable:SortEntries orders by the active column
- LedgerTable:SortEntries honors the ascending direction
- LedgerTable:SortEntries is stable across equal keys
- LedgerTable:SortEntries never mutates the array it is given
- LedgerTable:SortEntries sorts the Qty column on what the cell shows
- LedgerTable:GroupEntries with no grouping emits one row item each
- LedgerTable:GroupEntries inserts a header per group, with a count
- LedgerTable:GroupEntries labels a header with its column prefix and value
- LedgerTable:GroupEntries emits only the header for a collapsed group
- LedgerTable:GroupEntries namespaces group keys by mode, so they cannot collide
- LedgerTable:GroupEntries groups gold and items apart under 'kind'
- LedgerTable:GroupEntries groups by item type and sub-type
- LedgerTable:GroupEntries gathers gold under Gold when grouping by type
- LedgerTable:GroupEntries labels an untyped item group Unknown
- LedgerTable:GroupEntries 'typesub' orders by type then sub-type, bare type first
- LedgerTable:GroupEntries 'typesub' reads a missing or blank sub-type as the bare type
- LedgerTable:GroupEntries 'typesub' groups gold as plain Gold, never 'Gold · Gold'
- LedgerTable:GroupEntries 'typesub' keys are namespaced apart from the Type grouping
- LedgerTable:GroupEntries 'typesub' group order flips with groupAsc
- LedgerTable:GroupEntries 'typesub' ascending breaks a sort-key tie on the key
- LedgerTable:GroupEntries 'typesub' descending still breaks a sort-key tie key-ascending
- LedgerTable:GroupEntries orders a column-backed grouping by the column's sortFn
- LedgerTable:GroupEntries orders quality groups Poor to Legendary
- LedgerTable:GroupEntries puts gold in its own quality group
- LedgerTable:GroupEntries emits the exact key and label for every group mode
- LedgerTable:GroupEntries by Day asks date() about the days, not twice a row
- LedgerTable:GroupEntries defaults a missing group value rather than dropping the entry
- LedgerTable:BuildTestData produces a non-trivial sample ledger
- LedgerTable:BuildTestData is deterministic across runs
- LedgerTable:BuildTestData covers every store the client has
- LedgerTable:BuildTestData covers both directions and both kinds
- LedgerTable:BuildTestData only puts gold where gold can live
- LedgerTable:BuildTestData stamps the guild name only on guild-bank rows
- LedgerTable.RenderSummary is one line carrying the render's shape
- LedgerTable:MinFrameWidth is wide enough for every column
- BuildTestData is byte-identical across two builds
- BuildTestData covers every store and both directions
- BuildTestData covers every item quality 0-5
- BuildTestData spans more than 14 days
- BuildTestData spreads across many characters and zones
- BuildTestData never carries vendor value
- LedgerTable:ToggleTestMode publishes and clears the dataset
- LedgerTable:SetTestMode sets a value rather than flipping one, and a stop opens nothing
- LedgerTable:IsTestMode is derived from the published dataset, not a second flag
- LedgerTable row menu offers the mutating actions on a real row
- LedgerTable row menu disables every mutating action in test mode
- LedgerTable row menu disables every mutating action on a simulator dataset
- LedgerTable row menu still disables item actions on a money row
- LedgerTable row menu Delete repaints the History table once, through LedgerChanged
- LedgerTable: the blacklist confirmation names the tab the list actually lives on
- LedgerTable: the whitelist confirmation names the tab the list actually lives on
- LedgerTable: blacklisting from the row menu prints one line naming the item and where to manage it
- LedgerTable:SortEntries builds no table per row
- LedgerTable:SortEntries lowers a text key once per entry until the ledger moves
- LedgerTable:GroupEntries folds a group without grouping the list again

### test_table_settings.lua (17)

- Row height: the default is the 18 px both tables always drew
- Row height: a change reaches both open tables at once, rows already built included
- Row height: the scroll bar stays on the row the table is showing
- Row height: /bl set holds it to 14 to 28, and a hand-edited value is clamped at the read
- Row height: a profile switch, a copy and a reset each refresh the cached height
- Date and Time format: the defaults write exactly what the addon always wrote
- Date and Time format: every choice reaches the cells and the Day heading
- Date format: the open table regroups in the new form, its kept groups dropped
- Date format: the open Insights tab redraws its date range
- Date and Time format: the export never moves
- Time format: the 12-hour clock widens its column and the window's floor, and both come back
- Date and Time format: /bl set refuses an unknown form, and a hand-edited one draws the default
- Date and Time format: a profile switch, a copy and a reset each refresh the cached forms
- Date format: every choice reaches the Insights day axes, their hover texts and the busiest day
- Time format: the 12-hour clock reaches the hour strip and the heatmap, and 24-hour is unchanged
- Date and Time format: the Insights export keeps its own day and hour forms
- Date and Time format: a profile switch, a copy and a reset each refresh the chart forms

### test_browser.lua (56)

- Browser.ResolveCharFilter resolves the Current sentinel to the logged-in character
- Browser.ResolveCharFilter passes ordinary character keys through
- Browser.ResolveCharFilter mixes the sentinel with explicit names
- Browser.ResolveCharFilter collapses the sentinel onto the same name once
- Browser.ResolveCharFilter returns nil for an empty selection (no filter)
- Browser.ResolveCharFilter falls back to the live player key
- Browser.ResolveCharFilter copies the set rather than aliasing it
- Browser:ClearFilters defaults the Character filter to the current character
- Browser:ClearFilters leaves every other filter empty
- Browser:ClearFilters does not scope test data to the real player
- Browser:MinWidth fits every table column and the whole toolbar
- Browser:SaveGeometry writes the live position and size
- Browser:ApplyGeometry restores a saved position and size
- Browser:ApplyGeometry never restores a size below the window floor
- Browser:SaveGeometry refuses to write a point-less table
- the ledger window saves its geometry when it hides
- the Group dropdown offers 'Type & SubType' right after Sub-type
- the Group dropdown is wide enough for its longest closed label, and Search keeps its floor
- the ledger window closes an open dropdown menu when it hides
- the ledger window saves its geometry at logout
- the ledger window's grip sizes from BOTTOMRIGHT and saves geometry on release
- the ledger window is resizable with its floor as the minimum bound
- a size change outside the grip neither saves nor rebuilds the display list
- the footer's size text stays clear of the grip, which sits in the footer's corner
- the footer is the library's W.Footer, FOOTER.HEIGHT tall, and the panes end above it
- one grip implementation per arm: neither window hand-builds a grip
- Browser:ExportWidth leaves the Export button a usable width
- Browser: a burst of search keystrokes costs ONE filter application, on the box's debounce
- Browser: a search typed just before the stand-down applies nothing once stood down
- Browser: a view swap and a picked name each cost ONE filter application
- Browser: the search box carries the library's clear mark, and a click clears the search at once
- Browser: a 20-stack deposit repaints the window once, not twenty times
- Browser hands the table a filter COPY, not its own mutable one
- Browser: MakeDropdown injects this addon's chevron, tick and mono face
- Browser: MakeDropdown still hands back a working dropdown with no LibKa0s art
- Browser: MakeSearchBox forwards to W.SearchBox with a COPY of the caller's opts
- Browser: the filter bar's search box is the library's, with the hint and the magnifier
- Browser: the search box's border goes gold with the keys and back to gray without them
- Browser: the search box's RIGHT edge is pinned to the Character dropdown
- Browser: typing runs the library's hint, then the filter, then the Autocomplete hook
- Browser: the window still opens and the ledger table still populates with no Widgets library
- Browser: both strips are built docked under the title bar (dock = "title")
- Browser: test mode on shows the strip under the title bar and shifts everything under it by 18
- Browser: test mode off hides the strip and the badge and puts both panes back
- Browser: opening the window while test mode is already on reserves the strip's space
- Browser: combat ending test mode hides the strip and restores the panes
- Browser: with no Widgets library there is no strip and no shift, and the badge still shows
- Browser: with no Widgets library the bare footer is 24 tall and carries both lines
- Browser: hovering the strip shows the test-mode tooltip, and leaving hides it
- Browser: a saved filter with no row in today's option list is NAMED, not hidden behind All
- Browser: a selection that DOES have a row still labels from that row
- Browser: the Character filter's selection can never outlive its option list
- Browser: a simulation shows the sim strip with its scenario line, and never the badge
- Browser: the strip's tooltip describes the simulation while one runs
- Browser: a stop repaints the strip through the session listener
- Browser: the title bar reads the bare name, Bank Ledger, never the Ka0s brand

### test_browser_views.lua (21)

- Browser: with nothing saved, the baseline IS the stock view
- Browser: a corrupt saved view degrades to stock rather than erroring
- Browser:SaveView then ClearFilters returns to the SAVED view, not stock
- Browser: a 'typesub' grouping survives SaveView and comes back on Clear
- Browser:ResetView drops the saved view, and Clear then lands on stock
- Browser:CaptureView omits sortAsc entirely when the table module is not loaded
- Browser:CaptureView never captures the character scope
- Browser:ApplyView always scopes to the current character
- Browser:ApplyView with the 'all' scope drops the character filter entirely
- Browser:SaveView stores COPIES, so a later toggle cannot rewrite the saved view
- Browser: a saved date range is stored as the OPTION, not a resolved timestamp
- Browser:ApplyView tolerates a scalar filter value in a stored view
- Slash:CliResetAll (the profile reset) also discards the saved view
- Per-tab views: Save on a tab writes that tab's slot and never the other's
- Per-tab views: Reset on a tab drops only that tab's saved view
- Per-tab views: Clear on a tab returns to that tab's own saved view
- Per-tab views: switching tabs restores each tab's live state exactly
- Per-tab views: a tab's first visit opens on its own saved view
- Per-tab views: a profile event drops every tab's live state onto the new profile's views
- Per-tab views: a tab switch paints the incoming pane once, not twice
- Per-tab views: Save and Reset name the tab as a printer argument, same line as ever

### test_browser_costs.lua (18)

- costs: a switch to Insights runs one Stats pass and leaves the hidden table alone
- costs: a filter change on Insights runs one Stats pass and no History repaint
- costs: Insights' footer counts the Insights slice, not the table's last paint
- costs: History comes back painted under its own filter after Insights filtered
- costs: a dataset swap with Insights up runs one Stats pass, and none while it is hidden
- costs: a reopen with nothing written queries, walks and rebuilds nothing
- costs: Insights again with nothing written reuses its last Stats pass
- costs: a recorded row reaches the next open, the lists and the storage figure
- costs: a delete and a dataset swap each drop the kept views
- costs: StatsCached keys on the filter and on the ledger's revision
- costs: Insights over a large dataset steps its pass behind the loading state
- costs: a new filter restarts the stepped pass, and leaving the tab cancels it
- costs: a kept pass paints at once, whatever the dataset's size
- costs: the search suggestions walk the slice once while only the typed text changes
- costs: the storage walk builds no table per row
- costs: a recorded row, a delete and a prune move the estimate with no walk
- costs: the window opens, tab switches and the export build are timed
- costs: the diagnostics report lists the timing section and the long-frame watch is wanted

### test_autocomplete.lua (17)

- Autocomplete: the seam answers a library handle on a real box, nil on a box it cannot hook
- Autocomplete: the seam copies the caller's opts rather than handing the table over
- Autocomplete: with no Autocomplete in the Widgets library the seam answers nil
- Autocomplete: typing in Search opens the list directly under the box, as wide as it
- Autocomplete: switching tab and closing the window both close the list
- Autocomplete: suggestions are the distinct names containing the text, prefix matches first
- Autocomplete: Gold is offered when a gold movement is in the slice, in the table's pale gold
- Autocomplete: an item suggestion wears its quality color
- Autocomplete: suggestions honor the other filters and set the typed text aside
- Autocomplete: no more than eight suggestions
- Autocomplete: in test mode the suggestions come from the sample, not the live ledger
- Search: a query with stray whitespace filters as the suggestions read it, on every path
- Search: ApplyView applies its search once, leaving no typing debounce to re-run it
- Autocomplete: a pick sets the exact name in Search and applies it once, at once
- Autocomplete: clicking a row in the list picks its name
- Autocomplete: on Insights a pick filters the shared view too
- Autocomplete: disabling the addon closes an open list, and the list asks nothing after

### test_launcher.lua (44)

- Launcher: the seam is published, and it is the library's instance
- Launcher: the icon is the addon's OWN logo, and the same file ## IconTexture names
- Launcher: the hand-rolled launcher is gone from modules/Browser.lua
- Launcher: a host with neither broker library degrades and does NOT raise
- Launcher: the missing-broker notice prints once across two Register calls, without a [LibKa0s] tag
- Launcher: LibDataBroker without LibDBIcon still gets the broker plugin
- Launcher: it registers under the FOLDER name, against db.global.minimap
- Launcher: Register is idempotent, so no second button is built over the first
- Launcher: ONE object, of type launcher, wearing the addon's icon
- Launcher: the broker label is the BRAND NAME in plain text, not the Title and not the folder
- Launcher: the brand literal is spelled at NS.BRAND_NAME and the missing-library clause only
- Launcher: LEFT-click opens the settings panel and nothing else
- Launcher: RIGHT-click opens the options menu: Enabled, Locked, Test mode, Show window
- Launcher: with no MenuUtil the right click falls back to the settings panel
- Launcher: each menu entry runs the SAME handler its slash verb runs
- Launcher: the Locked entry really locks, through the Lock frame row's own seam
- Launcher: each checkmark reads the live state, on every open
- Launcher: a raising menu handler is reported, not thrown at the player
- Launcher: the descriptor passes this addon's state pairs, and none of the retired fields
- Launcher: the tooltip draws the library's block around this addon's one extra line
- Launcher: the tooltip's Locked and Test mode lines read what the panel reads, on every show
- Minimap row: it is composed onto Master controls, stored, and SHOWN by default
- Minimap row: the label says SHOWN and LibDBIcon's key says HIDDEN
- Minimap row: writing it MOVES the button, not just the store
- Minimap row: LibDBIcon's own minimapPos is never trampled
- Minimap row: /bl get minimap.shown answers true while db.global.minimap.hide is false
- Minimap row: /bl set minimap.shown false stores minimap.hide = true, hides the button and writes no shown key
- Minimap row: a targeted /bl reset minimap.shown restores shown
- Minimap row: the old path minimap.hide answers unknown setting
- Minimap row: a legacy store keeps its choice with no migration
- Minimap row: S:Register reports 0 failures with the renamed path
- Minimap row: the defaults ship the table, so nothing has to seed it
- Verbs: /bl enable and /bl disable are registered, and described the same way
- Verbs: they write the Enable row's stored path, through the same write seam
- Verbs: they hold NO state of their own
- Verbs: the dispatcher answers while DISABLED, so the pair is never one-way
- Key binding: Bindings.xml declares ONE click binding, in its own category, with no default key
- Key binding: the TOC does not list Bindings.xml (the client reads it from the root by name)
- Key binding: the button is a plain, named, hidden, NON-secure Button registered AnyDown
- Key binding: the category title is the brand name and the action label comes through L
- Key binding: a press runs the SAME handler /bl toggle and the Show window entry run
- Key binding: one press opens the ledger window, the next closes it
- LibKa0s-Launcher degraded: the stub answers every member the addon reaches
- Launcher: the simulator has a Sim mode menu entry (SG-L1) and no key binding (C.11)

### test_launcher_skin_entry.lua (2)

- launcher descriptor passes openSkinPicker, which runs the skin verb
- mode strips pass sim or onEnd, so the right-click menu has something to end (SF-F1)

### test_sessionwindow.lua (44)

- SessionWindow drops the Date, Time and Character columns
- SessionWindow keeps the seven data columns, in table order
- SessionWindow resolves every column key against the shared LedgerTable spec
- SessionWindow:MinFrameWidth covers every column plus the gutter and margins
- SessionWindow:ColumnLayout lays columns left to right with the Item column flexing
- SessionWindow:StartSession arms the session and clears the previous visit
- SessionWindow:EndSession disarms and drops the rows
- SessionWindow collects movements only while a session is open
- SessionWindow shows newest movement first
- SessionWindow:DisplayList never reorders the session list in place
- SessionChanged from the Ledger opens and closes a session
- Ledger:OpenContext and CloseContext drive the session window
- closing the guild bank closes the session window
- a recorded movement reaches the session window through EntryAdded
- the disable setting suppresses the window without suppressing collection
- the window stays shut while capture itself is off
- settings.showSessionWindow defaults to enabled
- turning the setting off closes an open session window
- SessionWindow:PruneMissing drops rows deleted from the ledger
- a purge empties the session view
- a LedgerChanged under a simulator keeps the session rows that live in the sim log
- under test mode PruneMissing still walks the real ledger
- SessionWindow:TogglePreview shows placeholder rows through the real render path
- SessionWindow: the preview's items are the running client's own (TS-1)
- SessionWindow: the preview overflows the window's default height (TS-7)
- SessionWindow: the preview names the sample you with the real class, never the player (LibKa0s#138)
- SessionWindow:TogglePreview refuses to overwrite a real session
- a preview session is never pruned against the live ledger
- a real session replaces a preview session's rows
- SessionWindow:SaveGeometry writes the live position and size
- SessionWindow:ApplyGeometry restores a saved position and size
- SessionWindow:ApplyGeometry never restores a size below the column minimum
- the session window saves its geometry when it hides
- the session window saves its geometry at logout
- a full save/reload round trip lands the window back where it was
- SessionWindow:ResetWindow clears the persisted geometry carve-out
- the session window's geometry is a separate carve-out from the main window's
- the session window's grip sizes from BOTTOMRIGHT and saves geometry on release
- the session window is resizable with its floor as the minimum bound
- a size change outside the grip writes no geometry
- SessionWindow: a simulation's visit shows the strip under the title bar and moves the rows
- SessionWindow: the preview session carries the amber test strip, and turning it off hides it (TS-5)
- SessionWindow: test mode puts no strip on the session window
- SessionWindow: the title bar reads Bank Ledger · Current Banking Session, never the Ka0s brand

### test_insights.lua (86)

- InsightsWidgets.PaletteColor returns an rgb triple for rank 1
- InsightsWidgets.PaletteColor gives adjacent ranks different colors
- InsightsWidgets.PaletteColor cycles past the end of the palette
- InsightsWidgets.PaletteMap assigns colors by list position
- InsightsWidgets.PaletteMap of an empty list is empty
- InsightsWidgets.Truncate leaves a short label alone
- InsightsWidgets.Truncate cuts a long label to an ellipsis at the limit
- InsightsWidgets.Truncate handles nil as an empty label
- InsightsWidgets.ShortChar drops the realm from a Name-Realm key
- InsightsWidgets.FitFontSize keeps the base size when the string fits
- InsightsWidgets.FitFontSize shrinks proportionally when it overflows
- InsightsWidgets.FitFontSize never shrinks below the floor
- InsightsWidgets.FitFontSize treats a missing measurement as fitting
- InsightsWidgets.SignedMoney colors a gain green and a loss red
- InsightsWidgets.SignedMoney renders zero as a neutral dash
- InsightsWidgets.SignedCount signs a count the same way
- InsightsWidgets.Money renders nothing as a plain zero, not an empty cell
- InsightsWidgets.PeakShares fills the larger side and scales the smaller against it
- InsightsWidgets.PeakShares fills the larger side whichever side it is on
- InsightsWidgets.PeakShares gives an empty split two zero-width halves
- InsightsWidgets.PeakShares treats a negative side as zero
- InsightsWidgets.Percent rounds to a whole percentage
- InsightsWidgets.Percent is zero for an empty total, never a divide by zero
- InsightsWidgets.StripMetrics widens the bars when there are few buckets
- InsightsWidgets.StripMetrics keeps a minimum bar width when buckets are dense
- InsightsWidgets.StripMetrics thins the axis labels as the bars tighten
- InsightsWidgets.StripMetrics survives zero buckets
- InsightsWidgets.DayKeys covers every day inclusive of both ends
- InsightsWidgets.DayKeys includes the quiet days in between
- InsightsWidgets.DayKeys caps a long span to the most recent bars
- InsightsWidgets.DayKeys is empty without both ends, or when they are inverted
- InsightsWidgets.DayKeys lists every day once when the clocks go back, the newest included
- InsightsWidgets.DayKeys lists every day once when the clocks go forward
- Util.ShortDay compacts an ISO day key for the axis
- InsightsWidgets.SortedByCount ranks count-desc then key-asc
- InsightsWidgets.NormalizeFractions makes the largest bar fill its track
- InsightsWidgets.NormalizeFractions leaves an all-zero list alone
- InsightsWidgets.StackSegments orders segments by their global rank
- InsightsWidgets.StackSegments returns the row's total
- InsightsWidgets.StackSegments lumps the overflow into one Other segment, last
- InsightsWidgets.StackSegments drops zero and negative magnitudes
- InsightsWidgets.BuildStackRows scales every row against the biggest row
- InsightsWidgets.BuildStackRows breaks total ties on the label
- InsightsWidgets.BuildBackToBackRows scales both sides against one shared maximum
- InsightsWidgets.BuildBackToBackRows reports each side's raw magnitude and the total
- InsightsWidgets.BuildBackToBackRows gives a one-sided row a zero-width other half
- InsightsWidgets.BuildBackToBackRows breaks total ties on the label
- InsightsWidgets.BuildBackToBackRows survives an all-zero matrix
- InsightsWidgets.BuildBackToBackRows of an empty matrix is empty
- InsightsWidgets.BuildStackRows tips each segment with its category and value
- InsightsWidgets.BuildStackRows of an empty matrix is empty
- InsightsWidgets.BuildStackRows falls back to tostring and the neutral color
- InsightsWidgets pools reuse a released widget instead of building another
- Insights.CardValues renders every declared card
- Insights.CardValues shows a dash where there is genuinely nothing
- Insights.CardValues survives being handed nothing at all
- Insights.CardValues covers every card the panel declares
- Insights.CardValues no longer produces value or biggest-move cards
- Insights.CardValues reports items moved and the top store
- Insights.CardValues em-dashes the top store on an empty slice
- Insights.SummaryLine names the scope and the count
- Insights:Attach and Refresh survive an empty ledger
- Insights:Refresh lays out every section against a populated ledger
- Insights:Refresh renders a slice with no gold at all
- Insights: a negative moneyMoved hides the GOLD section rather than drawing it
- Insights: the four direction-split companions render without raising
- Insights.BarLabel truncates the name and leaves the icon escape intact
- Insights.BarLabel is a plain truncation when there is no icon
- Insights: character bars carry the icon out of band
- InsightsWidgets exports the split bar's two-part height
- InsightsWidgets pools list panels, each carrying its own row pool
- InsightsWidgets.MakeCard builds every headline on one base font template
- Insights: the reorganized list section renders every group
- Insights.ElementTip pairs the full label with the figure the element shows
- Insights.ElementTip falls back to the bare label when there is no value
- Insights: a bar's tip carries its untruncated label AND its value
- Insights: the headline split puts withdrawals left, deposits right, peak-scaled
- Insights: a back-to-back half's tip carries its count and its share of the row
- InsightsWidgets.BuildBackToBackRows characterization: every field, with the defaults
- InsightsWidgets.BuildBackToBackRows characterization: the three opts hooks
- InsightsWidgets.BuildBackToBackRows characterization: nothing in, nothing out
- Insights: the heatmap draws every weekday and hour, Monday first, under the weekday bars
- Insights: the heatmap's day and hour labels answer their sums, and the axis reads every sixth hour
- Insights: the heatmap follows a new slice and builds nothing on a second pass
- Insights: an empty slice hides the heatmap with the rest
- Insights: without LibKa0s-Charts-1.0 the heatmap is skipped and the rest lays out

### test_export.lua (64)

- Export:CSV emits a header row even with no data
- Export:CSV emits one row per entry
- Export:CSV uses CRLF line endings (RFC 4180)
- Export:CSV writes the human direction and store labels
- Export:CSV keeps the raw store token beside its label
- Export:CSV pairs each human column with its raw sibling
- Export:CSV renders a gold row's kind label
- Export:CSV quotes a field containing a comma and doubles embedded quotes
- Export:CSV leaves an absent field empty rather than writing nil
- Export:CSV never emits the item link (a raw link is unusable in a spreadsheet)
- Export:InsightsCSV starts with the four-column header
- Export:InsightsCSV carries the summary card values
- Export:InsightsCSV includes a per-store breakdown
- Export:InsightsCSV includes the signed net-by-store rows
- Export:InsightsCSV includes the direction and kind breakdowns
- Export:InsightsCSV includes the top-items ranking
- Export:InsightsCSV carries the two new summary figures
- Export:InsightsCSV includes the sub-type breakdown
- Export:InsightsCSV includes the quality breakdown, in quality order
- Export:InsightsCSV includes the zone breakdown
- Export:InsightsCSV includes the gross coin per store
- Export:InsightsCSV includes the extra top-item ranking
- Export:InsightsCSV includes a per-day coin section
- Export:InsightsCSV emits a full 24-hour and 7-day grid
- Export:InsightsCSV keeps the original section headers unchanged
- Export:InsightsCSV survives an empty stats result
- Export:InsightsCSV survives being handed nothing at all
- Export: the ledger CSV carries no value columns
- Export: the insights CSV drops the value summary and the value ranking
- Export: net by store is written as a count, not a coin string
- Export:CSV ends with the wowhead column
- Export:CSV writes a wowhead URL carrying the item's bonus ids
- Export:CSV writes a bare item URL when the row has no link
- Export:CSV leaves the wowhead cell empty for a gold row
- Export modal: it is LibKa0s-Export-1.0's ExportWindow, with a real Data set dropdown
- Export modal: the History view offers CSV and TSV, Insights every format
- Export modal: the title reads the bare name and the view, from the ledger window's button
- Export copy window: the title reads the bare name, then how to copy
- Export modal: with no Widgets library it opens nothing instead of raising
- Export modal: hiding the modal closes an open dropdown menu
- Export modal: the titlebar close button closes the menu with the modal
- Export modal: Escape reaches the same close path, because the modal is a UISpecialFrame
- Export: the modal and its copy window come from LibKa0s-Export-1.0
- Export: showing the copy window puts the text in it
- Export: the copy window is built once and reused
- Export:InsightsCSV characterization: the full document, byte for byte
- Export:InsightsCSV characterization: empty and absent stats give the same zero document
- Export:InsightsCSV characterization: a range needs both ends, a busiest day stands alone
- Export: the library's stepped job writes the ledger CSV byte for byte
- Export: a large export builds a step a frame behind Preparing, then shows the copy window
- Export: closing the modal cancels the build, and a small export is written at once
- Export: a click on the Preparing button cancels the build
- Export: the stand-down cancels the build under way
- Export: the Insights data set reuses the kept Stats pass and writes InsightsCSV's text
- Export: an Insights data set whose ledger moved under it does not file its pass as fresh
- Export: reopening the modal for another tab drops the build under way
- Export: a build that lands while the modal fades out shows nothing
- Export modal: its scale is Tool window scale times Master scale, live, through a lock
- Export modal: at a Tool window scale of 1 it opens at the Master scale, as before
- Export modal: a profile change re-reads both scales
- Export modal: test mode puts the amber strip under the title, and its end takes it away
- Export modal: a simulation's rows put the cyan strip up
- Export:RefreshMode builds nothing when no dialog was ever opened
- Export: the CSV of sample rows carries no marker line

### test_debuglog.lua (18)

- DebugLog.FormatPlain renders '<ts> | [<tag>] <msg>' with no color codes
- DebugLog.FormatPlain tolerates a missing tag
- DebugLog.FormatColored uses the mandated timestamp and tag colors
- DebugLog.FormatColored escapes the separator pipe so it renders literally
- DebugLog: the plain and colored lines carry the same tag and message
- NS.Debug writes nothing while logging is off
- NS.Debug appends a line while logging is on
- NS.Debug formats its arguments into the message
- NS.Debug never raises on a value table.concat would reject
- DebugLog:Clear empties the copy buffer
- DebugLog:SetEnabled flips the session-only flag
- DebugLog:SetEnabled acks in chat with a color-coded state word
- DebugLog:SetEnabled brackets BOTH transitions in the console
- DebugLog:SetEnabled emits an [Init] session summary on enable
- DebugLog:SetEnabled emits no [Init] summary on disable
- DebugLog: the enabled state is never written to SavedVariables
- DebugLog: the header toggle flips the same flag as the slash verb
- DebugLog:UpdateScrollBar is a clean no-op under a stub frame

### test_schema.lua (62)

- Schema: every row's path resolves against the defaults table
- Schema: every row declares a label, a widget and a group
- Schema: the stored paths, defaults, types, ranges and CLI order are unchanged
- Schema: changing the window scale broadcasts it so every window rescales
- Schema: every row declares a default
- Schema: dropdown rows carry their option list
- Schema:FindRow finds a declared path and rejects an unknown one
- Schema:Get reads the stored value
- Schema:Set writes through the single seam and reads back
- Schema:Set rejects an unknown path with a reason
- Schema:Set writes a nested path, creating intermediate tables
- Schema:Set fires the row's onChange
- Schema:Set deep-copies a table value so the default can't be aliased
- Schema:Default returns a fresh copy each time
- Schema: a session-only row never touches SavedVariables
- Schema: the session-only row reads through its own getter
- Schema: the debug LOGGING flag is deliberately not a schema row
- COMMANDS: every entry is a { name, description, handler } triple
- COMMANDS: names are unique, so dispatch can never be ambiguous
- COMMANDS: the standard's required verbs are all present
- COMMANDS: a test verb exists (test-mode)
- COMMANDS: /bl test says the module is missing rather than reporting it off
- Schema: the page partitions into the designed tabs, in the designed order
- schema: the live and library-absent row counts, and the composed delta
- Schema: Master controls is the FIRST tab, and holds exactly the canonical rows
- Schema: every row on every tab of the page carries a group
- Schema: each tab's rows are CONTIGUOUS, so no tab is printed twice
- Schema: no tab holds fewer than two controls unless it is exempt by name
- Schema: two tabs draw a strip at all — a single-group page falls back to sections
- Schema: Capture puts the quality gate beside the item toggle, and gold on the line below
- Schema: Capture's three toggles sit under one Items and gold subsection, ahead of the grid
- Schema: the store grid sits under its own subsection heading, Banks to record
- Schema: rest and hover sit on ONE line, so they are read across and not down
- Schema: the Interface tab opens with the control most players reach for
- Schema: the Interface tab heads each KIND of control it mixes
- Schema: every Interface row says its default, and both opacities read in percent
- Schema: the simulator's step delay is a 0.5-10 s slider on Interface, defaulting to 1 s
- Schema: Keep history for says it is account-wide in its opening, and carries no suffix
- Schema: each tint slider defaults to Ka0s Default's own alpha, never fainter
- Schema: each tint opacity follows the skin through a companion defaulting on (SD-SK-BL.1)
- Util.ApplyRowTint draws the skin's alpha while a companion is on, the slider's while it is off
- Util.ReskinRowTint takes each skin's own stripe and hover alpha
- Util.RowTintAlpha clamps what SavedVariables hands it
- Util.ApplyRowTint paints both textures and drives the banding
- Schema: every row carries a tooltip
- Schema: this addon still declares no color row at all
- Schema: a color row is followed by its companion, and never carries disabledIf
- Schema: General visibility is a dropdown over the four canonical answers
- Schema: settings.windowScale declares its own step
- Schema: a row the library cannot draw is marked skipRender, not left to vanish
- Schema: no row uses the pre-library field spellings
- Schema: a numeric row carrying values is an enum the panel must draw as a dropdown
- Test mode: the composed row sits right below Debug console, session-only, on its own line
- Master controls: Lock frame names the three windows it covers, after the composed words
- Test mode: the checkbox is never written to SavedVariables
- Test mode: ticking it loads the sample ledger and opens the ledger window
- Test mode: /bl test and the checkbox are one switch
- Test mode: a start General visibility refuses leaves the box unticked
- Test mode: a start in combat is refused
- Test mode: combat ends it, says so once, and does not open the ledger window
- Test mode: a combat edge with test mode off says nothing and starts nothing
- Test mode: /bl session stays its own verb

### test_schema_runtime.lua (18)

- Schema:Set stores, then logs one [Set] line, then reacts, then repaints -- once each
- Schema:Set answers exactly `true` on success, and `false, reason` on a refusal
- Schema:Set refuses a value its row's validate rejects, and stores and calls nothing
- the live seam takes the row, not writeThrough, when settings.enabled has one
- Schema:Set on an unknown path stores nothing, anywhere
- Schema:Set on a session-only row calls its own set, reacts and repaints, stores nothing
- Minimap row: the seam writes LibDBIcon's hide flag inverted, into the table LibDBIcon holds
- Schema:ApplyDefault restores one row and answers `true`; a pathless row answers `false`
- Schema:ApplyDefault leaves the Minimap row alone inside a bracket, and resets it outside one
- Schema:Default answers a fresh copy of the row's default, and nil for an unknown path
- Schema.SameValue compares tables by content and tells false from absent
- Schema degraded: a write lands, reads back, reacts and answers as the live seam does
- Schema degraded: a table value is stored as a copy, and the default stays whole
- Schema degraded: a bracketed sweep writes every row back and closes its bracket
- Schema runtime: the seam is a LibKa0s-Schema-1.0 instance, and the host names are bound to it
- Schema:Register reports a path missing from the defaults even when the row has a default
- Schema:Register reports a second row declaring a path already taken, and FindRow keeps the first
- Options: the page Defaults act skips the Minimap button row and logs one [Set] line

### test_slash.lua (59)

- Slash: a set renders as a sorted brace list, through the format hook
- Slash: an empty set renders as (none), not as an empty brace pair
- Slash: a number row keeps its declared fmt
- Slash: a boolean row still reads true/false
- Slash: the key = value line carries no trailing colon (house style)
- Slash:BuildListLines opens with the green 'Available settings' header
- Slash:BuildListLines has no trailing colon on any line
- Slash:BuildListLines indents group headers by two and rows by four
- Slash:BuildListLines emits one row for every schema row
- Slash:BuildListLines groups the rows under their declared page order
- Slash:CliGet prints the single-line path = value form
- Slash:CliGet reports an unknown path rather than printing nil
- Slash:CliGet prints a usage line when given nothing
- Slash:CliSet writes a boolean from a human word
- Slash:CliSet writes a number and echoes the STORED value back
- Slash:CliSet rejects a non-numeric value for a number setting
- Slash:CliSet reports an unknown path
- Slash:CliSet refuses a value-less set and says why
- slash: /bl set with a refused value prints INVALID, the reason and the why, and stores nothing
- schema: NS.Schema:Set trims a validate refusal to two values; the instance's Set answers three
- Slash:CliReset restores one setting to its default
- Slash:CliReset echoes a table default through the shared formatter
- Slash:CliReset echoes the colored key = value shape, like get and set
- Slash:CliReset echoes the stored value, not the requested one
- Slash: /bl resetall is the profile reset — the schema and the filter lists, NOT the ledger
- Slash: /bl resetall logs ONE [Set] line counting the rows it CHANGED, and no per-row [Set]
- Slash: /bl set reaches the simulator's step delay, refuses off-grid and clamps out-of-range
- Slash: /bl resetall with every row already at its default logs 0 rows, and nothing per row
- Slash: the library's sweep logs ONE [Set] reset all line counting the rows it CHANGED
- Slash: a reset nested inside another bracket logs ONE line, for the outermost act
- Slash: a bracket reporting profileReset logs nothing, even around a nested reset
- Slash: the library's sweep still runs every row's onChange, and the seam logs again afterwards
- Slash: a row that raises mid-sweep logs ONE line marked as stopped, re-raises, and unmutes the seam
- Slash: a sweep row raising nil logs the line without the marker (the library hands err = nil)
- Slash: a bare /bl runs the config verb and prints nothing
- Slash: whitespace-only input is a bare /bl too
- Slash: a bare /bl opens the settings panel on its landing page, not a sub-page
- Slash: with no config verb, a bare /bl falls back to the help index
- Slash: /bl help prints the help index
- Slash: the help index has one row per COMMANDS entry, plus the header
- Slash: the help header names both the short verb and its alias
- Slash: help rows are gold command, em-dash, white description, indented
- Slash: an unknown verb says so and then prints the help index
- Slash: every registered verb is either a feature verb or on the LIVE list, never neither
- Slash: while disabled, every feature verb refuses on ONE line naming /bl enable, and does not act
- Slash: /bl show while disabled leaves the ledger window shut, and opens it once enabled
- Slash: /bl test while disabled does not start test mode
- Slash: /bl lock and /bl unlock write settings.locked through Sl:CliLocked and echo it
- Slash: Sl:ToggleLock flips settings.locked through Sl:CliLocked
- Slash: an unknown verb is never REFUSED while disabled -- it is still unknown
- Slash: the live verbs keep answering while disabled, and none of them is refused
- Slash: dispatch lower-cases only the verb, preserving the argument's case
- Slash:CliVersion prints a single tagged version line
- Slash: every chat line carries the cyan [BL] tag
- Slash: /bl list groups in schema declaration order, matching the panel
- Slash: /bl version and the help header report the same version
- Slash: the sim row sits just before help, and its description points at /bl sim
- Slash: /bl sim alone prints the status and the usage, and opens the step panel
- Slash: every /bl sim word reaches NS.Sim:RunVerb with the rest of the line

### test_bus.lua (10)

- bus: each module's receiver subscribes to exactly the wire names it always has
- bus: no live registration names an addon message outside the four
- bus: Database:Add sends EntryAdded with the entry and its index
- bus: Database:FireLedgerChanged sends LedgerChanged with no payload
- bus: a settings write and the row-tint refresh send SettingsChanged with their reason
- bus: opening and closing the bank frame sends SessionChanged true, then false
- bus: NS.MSG declares exactly the four wire names
- bus: NS.MSG is LibKa0s-Bus-1.0's strict catalog, so a mistyped key raises
- bus: without LibKa0s, NS.MSG is the same four names as a plain table
- bus: no addon file but core/Constants.lua types a message's wire name

### test_panel.lua (40)

- Panel: every registered canvas frame is handed to the Settings framework
- Panel: each canvas frame defines OnCommit, OnDefault and OnRefresh
- Panel: the landing page's OnDefault is inert — it manages no settings
- Panel: the landing page is drawn by the library's BuildLandingPage, logo and commands
- Panel: OnDefault runs the same action as the header Defaults button
- Panel: the General defaults action only asks, and changes nothing before the confirm
- Panel: OnCommit and OnRefresh are inert — writes land immediately and OnShow refreshes
- Panel: a schema write refreshes an open page
- Panel: a schema write does NOT refresh a hidden page
- Panel: Refresh walks EVERY registered page, not just General
- Panel: a bulk reset coalesces into exactly ONE refresh
- Panel: Batch unwinds its depth on the error path
- Panel: /bl resetall repaints, and only once
- Panel: a refresher that raises does not stop the others
- Panel: every tab of the General page renders without the library reporting a failure
- Panel: the General page draws a tab strip, one button per schema group
- Panel: the strip's FIRST tab is Master controls, and it is not the Filters page's
- Panel:Diagnose says so and stops when no defaults button was ever built
- Panel:Diagnose stops at a button with no frame
- Panel:Diagnose dumps the frame, its parent chain and every scrap of its art
- Slash: ResetEverything resets the WHOLE PROFILE, and nothing account-wide
- Slash: ResetEverything keeps the profile table's IDENTITY, and db.global's
- Slash: the restored store does not ALIAS the defaults table
- Slash: both global resets end test mode, which no profile reset can reach
- Minimap row: the page Defaults button does not un-hide the button
- Minimap row: Reset all settings does not un-hide the button, or move it
- Minimap row: a TARGETED /bl reset minimap.shown is not a sweep, and still works
- Slash: ResetEverything tells the bus ONCE, so the capture gate re-caches now
- Slash: ResetEverything while disabled stands the addon back up
- Slash: ResetEverything announces LedgerChanged exactly once
- Slash: ResetEverything keeps the recorded ledger, and traces no purge
- Panel: Defaults logs ONE [Set] line, and no per-row [Set]
- Panel: Defaults on a page already at its defaults logs 0 rows, and nothing per row
- Slash: ResetEverything logs its profile reset as ONE [Set] line, and no [Data] line
- Slash: every reset route has the SAME blast radius — the ledger survives all of them
- Panel: no settings tab has a note flush on the control below it (LibKa0s#127)
- Panel: the Filters note keeps the row gap above the add box (LibKa0s#127)
- Panel: one row gap, not two, between the id list and Clear all (LibKa0s#127)
- Panel: no settings row draws unheaded after a subsection (OptionsFlow minor 4, options-ui-§7)
- panel: a composed row's tooltip says its default once

### test_panel_filters.lua (45)

- Panel: the Filters tab draws a SECONDARY strip and renders only the selected list
- Filters tab: an item id typed into the box goes through Filters:AddBlacklist
- Filters tab: a shift-clicked item link adds the id inside it
- Filters tab: an item typed by NAME resolves to its id, whatever its case
- Filters tab: input that names no item adds nothing and says why on the tab
- Filters tab: an entry draws an X on the left (removeStyle = "icon", LibKa0s v1.44.0)
- Filters tab: an entry's X goes through Filters:RemoveBlacklist
- Filters tab: adding on Whitelist takes the id off Blacklist (Filters:_move, unchanged)
- Filters tab: an entry reads its item name and id; an empty list reads (none)
- Filters tab: the blurb, then the add box, then Clear all… last on its own line
- Filters tab: an uncached item is asked for, and the list redraws when it lands
- Filters tab: several uncached items cost one load check and one redraw
- Filters tab: one add redraws the page once, not twice
- Filters tab: one X-click redraws the page once, not twice
- Filters tab: the list's own redraw repaints this page, never every rendered page
- Filters tab: a list change from elsewhere still repaints the open tab
- Filters tab: an entry's name is drawn in its item quality color
- Filters tab: typing lists the items the ledger recorded and the other list holds
- Filters tab: a name the client's lookup cannot find resolves through the ledger's ids
- Filters tab: picking a suggestion adds it through the list's own writer, once
- Filters tab: a name three ranks share lists every rank; Enter without a pick adds none
- Filters tab: a name two ranks in the bags share is refused unpicked, with no ledger
- Filters tab: Enter after retyping adds what was typed, not the old highlighted row
- Filters tab: the name candidates walk the ledger once until it changes
- Filters tab: a ledger change reaches the name candidates
- Filters tab: an item recorded after the tab was drawn resolves by name
- Filters tab: a ledger table swapped with no message still reaches the candidates
- Filters tab: a list table swapped with no message still reaches the candidates
- Filters tab: a shared name with one rank known here adds that rank
- Filters tab: a name nothing knows is refused, saying where names come from
- Panel: every renderable schema row reaches the page on ITS OWN tab
- Panel: a boolean row is a CheckBox and a range row is a Slider
- Panel: the Master controls tab closes with the two reset buttons
- Panel: a numeric ENUM row is a Dropdown, not a slider over its indices
- Panel: Minimum quality is grayed while Record items is off, and comes back with it
- Panel: every bank box answers a hover with its own name and what it does
- Panel: a checkbox write goes through the single write seam
- Panel: History draws Purge alone — Reset all left with the Master controls tab
- Panel: the store grid renders as an inverted checkbox set, host-drawn
- Panel: Capture draws two headings, Items and gold then Banks to record
- Panel: the store grid has a Warband Bank box on Retail and none on WoW Forever (BL-05)
- Panel: a tab's only headings are the SUBSECTION ones its rows declare
- Panel: the storage read-out lands on the History tab and nowhere else
- Panel: re-rendering a page releases the previous widgets and their refreshers
- Filters tab: the id list packs two entries to a line, row-major

### test_keybinds.lua (8)

- Keybinds: Bindings.xml files every binding in the addon's own category, labels and brand
- Keybinds: NS.BINDINGS is the one table, Show window first, each with a tooltip
- Keybinds: the General strip ENDS in Keybindings, after every schema tab
- Keybinds: the tab's rows are NS.BINDINGS in order, labeled with the BINDING_NAME_ text
- Keybinds: a key bound through the tab is the client's key (GetBindingKey)
- Keybinds: a key set on the client's page shows in the tab after UPDATE_BINDINGS
- Keybinds: a second key from the client's page is counted on the one key button
- Keybinds: in combat the tab refuses, and no binding is written

### test_reset_routes.lua (6)

- Reset routes: every reset control raises the one confirm popup and changes nothing before accept
- Reset routes: RequestResetAll is the single entry point, and the popup's Yes is ResetEverything
- Reset routes: accepting the popup resets both filter lists, savedView and the settings, keeps the ledger, ends test mode, closes the debug console and keeps db.global.minimap whole
- Reset routes: accepting the popup puts the ledger window's live view back to stock
- Reset routes: the resetall verb and the popup say it is this profile, and the Defaults tooltip is Reset all settings' own
- Reset routes degraded: library-absent /bl resetall raises the same popup

### test_confirm_combat.lua (6)

- Confirm combat: a settings-page confirmation accepted in combat writes nothing, in the library's words
- Confirm combat: out of combat a settings-page confirmation runs its act
- Confirm combat: a confirmation /bl purge or /bl resetall opened keeps the addon's own rule
- Confirm combat: Clear all… refuses on the press in combat, before any confirm opens
- Confirm combat: every settings-page press hands its confirm the panel origin; the slash verbs hand none
- Confirm combat: no confirmation asks InCombatLockdown() itself (options-ui-§2)

### test_harness.lua (8)

- Harness: every suite the runner lists exists on disk
- Harness: every suite on disk is listed in the runner
- Harness: the runner's suite list has no duplicates
- Harness: the suite-list reader takes both entry shapes
- Harness: the TOC is what the headless runner loads, and it is non-empty
- Harness: Compat loads before everything else in core/
- Harness: Filters loads before Ledger — the capture gate reads the lists
- Harness: the settings files load last, and in order

### test_mock.lua (31)

- Mock frame: a stub starts SHOWN, as a real frame does
- Mock frame: Show, Hide and SetShown flip the one piece of state the stub models
- Mock frame: Show and Hide return the frame, so calls chain
- Mock frame: OnHide fires only on a real shown->hidden transition
- Mock frame: OnHide handlers are called with the frame, in hook order
- Mock frame: SetScript RECORDS the handler and GetScript hands it back
- Mock frame: __fire replays a recorded script with the frame and the extra args
- Mock frame: __fire on a script nobody set is a silent no-op
- Mock frame: HookScript chains the PREVIOUS handler before the new one
- Mock frame: HookScript on a bare frame still installs a callable script
- Mock frame: SetPoint records the (point, x, y) form
- Mock frame: SetPoint records the (point, relativeTo, relativePoint, x, y) form
- Mock frame: a bare SetPoint defaults its offsets to zero
- Mock frame: points accumulate, ClearAllPoints drops them, GetPoint misses to nil
- Mock frame: size is real state through SetSize, SetWidth and SetHeight
- Mock frame: CreateFontString answers with its OWN object, not the frame
- Mock frame: sizing a FontString does not resize its parent
- Mock frame: CreateFontString still records the templates it was asked for, in order
- Mock frame: a FontString with NO font raises on SetText, exactly as the client does
- Mock frame: a FontString built FROM A TEMPLATE has a font and accepts SetText
- Mock frame: SetFont is what rescues a bare FontString, and it is recorded
- Mock frame: the FONT rule is a FontString rule, not a frame rule
- Mock frame: a FontString measures its text rather than answering with a frame
- Mock frame: any other PascalCase key is a chainable no-op
- Mock frame: a named method always beats the catch-all
- Mock frame: lowercase and non-string keys miss through to nil
- Mock AceDB: a scalar default reads through; clearing the key does not unset it
- Mock bus: UnregisterAllMessages drops one target and leaves the rest subscribed
- Mock client: Enum.BagIndex is the profile's (Retail 6+5 account tabs at 6..16, Forever 9+9 at 6..23)
- Mock client: regional names and the two-word UnitName follow the profile
- Mock client: CanViewBank answers the character bank on both and the account bank on Retail only

### test_mediasetup.lua (14)

- LibKa0s-Media: the vendored major registered and the seam is published
- LibKa0s-Media: NS.Icon answers the vendored path, EXTENSIONLESS
- LibKa0s-Media: an icon the library does not ship answers nil
- LibKa0s-Media: NS.MediaFont answers the vendored face, and an unknown face answers nil
- LibKa0s-Media: C.FONT_MONO resolves through the seam, not to a literal under media/fonts/
- LibKa0s-Media: the addon's own media/fonts/ is gone from disk
- LibKa0s-Media: the font name this addon stores is a key of the library's FONTS
- LibKa0s-Media: this addon no longer registers the face with LibSharedMedia itself
- LibKa0s-Media: every name this addon draws is declared, and every declared name ships
- LibKa0s-Media: every icon name this addon asks for is one the library ships
- LibKa0s-Media: the seam loads BEFORE core/Constants.lua, which resolves the font from it
- LibKa0s-Media degraded: with no library there is no art, and that is not an error
- LibKa0s-Media degraded: FONT_MONO falls back to a REAL CLIENT FONT, never nil and never a path
- Options: the descriptor hands the library LibSharedMedia, for LSMValues and the font preload

### test_envsetup.lua (10)

- EnvSetup: NS.Meta asks about THIS addon's folder, not its title or its frame prefix
- EnvSetup: NS.Meta degrades to nil when the client exposes no manifest reader
- EnvSetup: NS.Version prefers the TOC over this addon's own constant
- EnvSetup: NS.Version falls back to this addon's own constant
- EnvSetup: NS.Zone answers two strings
- EnvSetup: NS.Zone answers "" rather than nil when the client has no zone text
- EnvSetup: NS.PlayerMapID answers the map id
- EnvSetup degraded: an install with no LibKa0s still reads its TOC and stamps its zone
- EnvSetup degraded: NS.Meta never reads the bare GetAddOnMetadata global
- EnvSetup: the deleted shims are gone from Compat

### test_marks.lua (22)

- marks: the close control on every window this addon draws is the collection's close
- marks: the close path is EXTENSIONLESS, which is the half that fails silently
- marks degraded: with no library the close button is still the × it always was
- marks: the × is DRAWN in exactly one place, so one edit reached the three host title bars
- marks: every filter dropdown wears chevron-down, through the shared factory
- marks degraded: MakeDropdown answers nil rather than a half-built widget, with no library
- marks: a chosen row of a multi-select menu wears the collection's tick
- marks: the column-header sort arrow is the collection's, at the site that draws it
- marks: every inline header mark is TINTED to the gold of the word it sits beside
- marks: the group header's expander is a chevron, at the site that draws it
- marks degraded: every inline mark falls back to the exact art it used to be
- marks: the filter bar is WORDS ONLY — its Export button carries no mark
- marks: the export modal's action button carries its mark BESIDE the words
- marks: BESIDE means beside — the modal's mark rides the label's left edge
- marks: both button factories still draw the label unconditionally
- marks: the search box wears a magnifier, and its words step aside for it
- marks degraded: with no magnifier the search box's inset does not move
- marks: every name this addon draws is spelled in NS.ICON_NAMES
- marks: every icon name reaches NS.Icon as a LITERAL, where the scan above can read it
- marks: no mark carries a tooltip of its own
- marks: nothing under settings/ resolves a mark — that panel is the Options library's
- marks: the art that is NOT a mark was left alone

### test_libka0s.lua (47)

- LibKa0s-Core: the vendored major registered and the addon is running on it
- LibKa0s-Core: NS.MakeResizable is the library's
- LibKa0s-Core: this addon does NOT republish the library's close factory
- LibKa0s-Media: the folder name the seam passes is the FIRST VARARG, not a hand-typed literal
- LibKa0s-Core: the sentinel is the library's, not a hand-copied literal
- LibKa0s-Core: the seam publishes ONE object to NS.Print and NS.Util.print
- LibKa0s-Core: the reclaim in core/BankLedger.lua survives the AceConsole embed
- LibKa0s-Core: a printed line is byte-identical to the pre-library printer
- LibKa0s-Core: a bare NS.Print() emits the tag and its separator
- LibKa0s-Core: the degraded fallback renders the SAME bytes as the library on every input
- LibKa0s-Core: an unconcatenable argument renders as the sentinel, never raising
- LibKa0s-Core: nil and booleans are not masked by the secret guard
- LibKa0s-Core: the prefix is re-read on every call, so a later change lands
- LibKa0s-Core degraded: the addon loads with no library at all
- LibKa0s-Core degraded: the fallback printer renders the same bytes
- LibKa0s-Core degraded: the notice is said exactly ONCE, on the first line printed
- LibKa0s: the shared cause clause is set on BOTH paths, word for word
- LibKa0s-Core tripwire: Core ships no STRINGS and reads no descriptor L
- LibKa0s-Options tripwire: Options reads no descriptor L
- LibKa0s: no seam file hands a descriptor the addon-wide locale table
- LibKa0s: the locale-descriptor matcher catches all three spellings
- LibKa0s-Widgets: the vendored major registered
- LibKa0s: the harness loads every file LibKa0s.xml declares, in XML order
- LibKa0s: the vendored folder carries the license it ships under
- LibKa0s-Core: the seam loads after core/Namespace.lua, which defines NS.PREFIX
- LibKa0s-Core: the seam loads before the AceConsole reclaim in core/BankLedger.lua
- LibKa0s-Core: the seam loads before every file that captures NS.Print at load
- TOC: InsightsWidgets loads before Insights, and Schema before Slash, each annotated LOAD-BEARING
- LibKa0s-DebugLog: the vendored major registered and the console is running on it
- LibKa0s-DebugLog: the module needs the minor that carries the chrome hooks
- LibKa0s-DebugLog: NS.Debug is bound and still gates on the session-only flag
- LibKa0s-DebugLog: the enable seam reads and writes NS.State.debug, never SavedVariables
- LibKa0s-DebugLog: the window title composes to exactly what the old console rendered
- LibKa0s-DebugLog: the console wears THIS addon's chrome, not Core's
- LibKa0s-DebugLog: the console's title bar is the library's, at the pitch the ART gives it
- LibKa0s-DebugLog: every user-visible string resolves to prose, not to its own key
- LibKa0s-DebugLog degraded: the console degrades to an honest stub, not an error
- LibKa0s-DebugLog degraded: the consequence is appended to the SHARED cause clause
- LibKa0s-DebugLog degraded: /bl diagnostics says the library did not load, and writes nothing
- LibKa0s-DebugLog degraded: the session flag still flips, because it gates more than the window
- LibKa0s-DebugLog: the library is told the FOLDER name, not just the frame name
- LibKa0s-DebugLog: the seam loads after Constants (FONT_MONO) and after the Core seam
- LibKa0s-DebugLog: modules/DebugLog.lua is gone from the TOC and from disk
- LibKa0s-DebugLog: the chat acknowledgment still carries the [BL] tag
- LibKa0s-DebugLog: hiding the console repaints the settings panel
- LibKa0s-Options: the descriptor tells the library the FOLDER name (LibKa0s#42)
- LibKa0s-Options: `info` ships for the TestStrip, and no IdList here asks the library for it

### test_libka0s_slash.lua (23)

- LibKa0s-Slash: the vendored major registered and the CLI is running on it
- LibKa0s-Slash: the module needs the minor that carries the format hook
- LibKa0s-Slash: every printed line still carries the [BL] tag
- LibKa0s-Slash: /bl list keeps its section headings
- LibKa0s-Slash: a set-typed row renders as a set, never as the secret sentinel
- LibKa0s-Slash: the format hook defers to the library for every OTHER row type
- LibKa0s-Slash: booleans are settable, because the schema says 'bool'
- LibKa0s-Slash: a numeric dropdown now REFUSES a value outside its list
- LibKa0s-Slash: a slider value out of range CLAMPS rather than storing what was typed
- LibKa0s-Slash: a set-typed row refuses a chat edit, and says where it CAN be edited
- LibKa0s-Slash: CliResetAll is the host's profile reset, not the library's walk
- LibKa0s-Slash: the landing page and the chat help render the SAME rows
- LibKa0s-Slash: reset takes a PATH and resetall takes none — already converged
- LibKa0s-Slash: every user-visible string resolves to prose, not to its own key
- LibKa0s-Slash degraded: the verbs that never needed the library still work
- LibKa0s-Slash degraded: the disabled gate's live set is the library's LIVE_VERBS plus profile and probe
- LibKa0s-Slash degraded: /bl profile says the library is missing, and switches nothing
- LibKa0s-Slash degraded: a bare /bl runs the config verb, as the library does
- LibKa0s-Slash degraded: with no config verb, a bare /bl falls back to help
- LibKa0s-Slash degraded: the CLI explains itself through the SHARED cause clause
- LibKa0s-Slash degraded: resetall still WORKS rather than merely explaining itself
- LibKa0s-Slash degraded: resetall writes every changed row back, and logs its ONE [Set] line
- LibKa0s-Slash: the seam loads after the schema it reads

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_poolsetup.lua (3)

- PoolSetup: the seam is published
- PoolSetup: a released object is reused rather than rebuilt
- PoolSetup: a nested release empties both levels

### test_itemsetup.lua (12)

- ItemSetup: the seam is published
- ItemSetup: BonusIDsFromLink is on the seam
- ItemSetup: the primitives answer what the deleted shims answered
- ItemSetup: ItemIDFromLink pulls the id out of a full item link
- ItemSetup: ItemIDFromLink accepts a bare itemString
- ItemSetup: ItemIDFromLink returns nil for anything that is not a link
- ItemSetup: QualityLabel maps a quality id to its English name
- ItemSetup: this addon now HAS the color fallback it lacked
- ItemSetup: the resolver did NOT move
- ItemSetup: the moved shims are gone from Compat
- ItemSetup degraded: BonusIDsFromLink answers what the library answers
- ItemSetup degraded: the stub carries every member the live Item library exports

### test_lifecycle.lua (13)

- addon:OnDisable releases the _enabled latch on every module OnEnable arms
- a disable then enable cycle leaves all four modules live again
- addon:OnDisable leaves _guildHooked alone — the hook it records is still installed
- a disable then enable cycle does not subscribe the session window twice
- addon:OnDisable clears the PLAYER_LOGOUT the Browser and SessionWindow targets registered
- NS.addon carries the kit's Printf and records its own events
- OnEnterWorld arms the retention prune once per session
- a rejected event name in the stand-up does not stop Ledger:Enable
- C_EventUtils.IsEventValid rejects a name before any RegisterEvent call
- the stand-down clears the event record
- NS.StandDown characterization: every step, in order, on a full set of modules
- NS.StandDown characterization: bare modules and no addon object raise nothing
- NS.StandDown characterization: the postponed line needs logging on

### test_disabled.lua (21)

- disabled: the baseline is non-empty, and the disable empties the registration set
- disabled: no timer, ticker or OnUpdate is left armed
- disabled: a stand-down inside the prune window postpones the prune rather than canceling it
- disabled: a skin notice waiting out combat is canceled by the stand-down
- disabled at the bank: a movement made while disabled is not recorded after re-enable
- disabled at the bank: the stand-down disarms the context and ends the session
- disabled: every frame that was shown is hidden, and the show ladder keeps it shut
- disabled: firing every baseline event writes nothing, prints nothing and shows nothing
- disabled: the CONTROL -- the write and print surveys really would catch a survivor
- disabled: every reserved verb and the bare /bl still answer normally
- disabled: both diagnostics forms reach RunDiagnostics, each once, with no refusal
- disabled: /bl profile lists and switches, with no refusal (a host live verb)
- disabled: every feature verb answers ONE refusal line and reaches no write seam
- disabled: the launcher's LEFT click opens the panel, and the menu grays all but Enabled
- disabled: the Show window KEY answers ONE refusal line, toggles nothing and writes nothing
- disabled: the launcher's tooltip still shows, says Enabled: No, with the fixed hints
- disabled: the launcher carries no host gate and no retired refusal field
- disabled: re-enabling rebuilds the registration set, from the settings as they are NOW
- disabled: releasing one hold does not stand up an addon the other still holds down
- disabled: the `disabled` hold is taken at LOAD from the stored path
- disabled: while stood down a simulation refuses with the disabled line, and Fire answers 0

### test_surface_parity.lua (29)

- LibKa0s-Core degraded: the fallback carries the whole live seam surface
- Core degraded: NS.RegisterEventSafely isolates a raising RegisterEvent
- Core degraded: NS.MakeResizable still builds a working grip
- Core degraded: NS.MakeResizable honors isLocked (hidden and inert while locked, Sync re-reads)
- LibKa0s-Lifecycle degraded: the fallback carries the whole host latch surface
- LibKa0s-DebugLog degraded: the stub carries the live surface the addon reaches
- LibKa0s-Slash degraded: the stub carries the whole live surface
- LibKa0s-Options degraded: the stub carries the live surface the addon reaches
- LibKa0s-Bus degraded: the stub carries the whole live surface
- LibKa0s-Bus degraded: the stub answers as the untracked-target shape names
- LibKa0s-Bus degraded: with AceEvent-3.0 itself absent, NewTarget answers nil
- LibKa0s-Schema degraded: the stub instance carries every member the addon reaches
- LibKa0s-Schema degraded: the stub library carries the whole lib-level surface but STRINGS
- LibKa0s-Schema degraded: the stub SetMany is all-or-nothing
- degraded: /bl disable writes settings.enabled through and stands the addon down, without a Lua error
- degraded: /bl enable reverses it
- degraded: /bl disable with no settings store prints the refusal and acknowledges nothing
- Schema stub: a writeThrough path with no row is stored raw and announced; a path outside the list still answers unknown path
- Slash stub DisabledLine format is the library's bytes
- Slash stub: /bl version prints the live arm's bytes
- Slash stub: an unknown verb is answered in the live arm's words
- LibKa0s-Sim degraded: the session stub carries the whole live instance surface
- LibKa0s-Sim degraded: the seam stub carries the live seam surface
- LibKa0s-Sim degraded: nothing is wrapped and RunVerb prints the absent line once
- parity: the degraded Skin facade answers every name the live facade carries
- parity: the Skin seam publishes the same NS members on both paths
- parity: each host-copy skin token is the live library's Ka0s Default value
- parity: the degraded facade draws today's edge, and answers the owner tokens' defaults
- parity: the degraded S.Escape writes the host copy's escape (LibKa0s v1.129.0, Skin minor 19)

### test_register.lua (1)

- every deviation id the register cites is assigned by a bundle in docs/audits/

### test_docs.lua (4)

- docs/smoke-tests.md carries a non-English-client section
- docs/smoke-tests.md carries a WoW Forever section with its absence and R8 checks
- docs/ARCHITECTURE.md's map files every Tier 2 doc under Conditional, with a status
- docs/ARCHITECTURE.md's map names every frozen store this repo keeps (documentation-§3)

### test_lintconfig.lua (4)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore

### test_diagnostics.lua (30)

- diagnostics: the descriptor names the full brand in both markers
- diagnostics: every DX-BL section runs, in order, without a failure line
- diagnostics: the report stays inside the DX-BL size estimate on the test world
- diagnostics: the state section reports the stored switch, the holds and test mode
- diagnostics: the capture-critical rows print even at their defaults
- diagnostics: a changed setting prints as path = value (default)
- diagnostics: an unchanged, non-critical row is not printed
- diagnostics: the excluded-stores set renders as its members
- diagnostics: a filter list past 40 ids is capped and the truncated line says so
- diagnostics: the ledger section counts by store, direction and kind
- diagnostics: the ledger tail is the last 20 entries, links stripped
- diagnostics: a secret-shaped value in the ledger renders rather than raising
- diagnostics: the capture section reports the engine and the cached gate
- diagnostics: the capture section summarizes an open frame's snapshot
- diagnostics: a stood-down addon says so instead of reporting an empty engine
- diagnostics: the session section reports the live banking session
- diagnostics: the windows section says what the ledger window is showing
- diagnostics: Ledger:Diagnose is folded in as the scan section
- diagnostics: a closed guild-bank frame labels the tab counts as not fact
- diagnostics: the report never queries the guild bank and never clears the console
- diagnostics: the window, launcher and environment sections are present
- diagnostics: a bank-replacing addon that is loaded is named
- diagnostics: a raising section costs exactly one line and the next section runs
- diagnostics: an over-cap report ends in the truncated line, then the end marker
- diagnostics: the report turns logging on for the session and never turns it off
- diagnostics: /bl debug tests `diagnostics` before its other words
- diagnostics: the verb is one COMMANDS row, and no alias of it exists
- diagnostics: idle, the state line says no simulation and the sim section only counts the seam
- diagnostics: running, the sim section reports the scenario, the step, the character and the seam
- diagnostics: /bl debug scan opens with the simulation header while one runs

### test_report_verbs.lua (6)

- report verbs: /bl debug scan writes the report with logging off and leaves it off
- report verbs: /bl debug scan reveals the console and prints exactly one chat pointer
- report verbs: /bl debug panel writes the report with logging off and leaves it off
- report verbs: /bl debug panel reveals the console and prints exactly one chat pointer
- report verbs: /bl debug panel with no settings panel refuses in chat and writes nothing
- report verbs: without LibKa0s the stub streams /bl debug scan to chat with no pointer

### test_profiles.lua (31)

- Profiles: the defaults split — the ledger, its retention window and the minimap table are account-wide, everything else configured is per profile
- Profiles: a schema write lands in the active profile, never in db.global
- Profiles: the filter lists are written into the active profile
- Profiles: a switch re-reads every setting from the new profile
- Profiles: a switch re-caches the capture gate, and leaves the recorded ledger alone
- Profiles: a switch to a disabled profile stands the addon down, and back stands it up
- Profiles: a switch re-applies the master chrome and the stored geometry to a built window
- Profiles: one profile event is one SettingsChanged and one LedgerChanged
- Profiles: a switch logs exactly one [Profile] line naming the profile, and no [Set] line
- Profiles: under the shipped 90-day retention, a switch, a copy and a reset each log their one line and nothing else
- Profiles: a switch, a copy, a profile reset and the global reset never prune recorded history (D6)
- Profiles: a profile reset and the global reset leave the retention window alone
- Retention: a write lands in db.global, never in a profile, and every profile reads the one value
- Retention: a stale per-profile value is never what the prune reads
- Retention: the Settings tooltip says the window is account-wide
- Profiles: a copy logs one [Set] line naming both profiles, and takes the source's values
- Profiles: AceDBOptions' own Reset Profile is the same act, and logs its line without a count
- Profiles: AceDBOptions' own Reset Profile ends test mode and closes the debug console, as Reset all settings does
- Profiles: a switch leaves test mode alone
- Profiles: the global reset's blast radius is the active profile — the list, the other profiles and the ledger survive
- Profiles page: registered after General, with no Defaults button, over AceDBOptions' table for NS.db
- Reset veto: S.VetoedFromResetAll vetoes the Profiles page and every stored row, and passes the session-only rows
- Reset veto: the Options descriptor passes it as skipRestoreAll, and the Profiles page keys itself by it
- Reset veto: the library's global reset over this descriptor ends the session rows, resets the profile, and keeps the window and the history
- Profile verb: one COMMANDS row, after resetall, described through NS.L
- Profile verb: bare /bl profile lists every profile, current marked, then the hint
- Profile verb: /bl profile <name> switches, and the adopt path runs
- Profile verb: quotes are stripped, and case and inner spaces are kept
- Profile verb: an unknown name is refused, suggests the near match, and creates nothing
- Profile verb: the current profile answers already-on, and switches nothing
- Profile verb: a switch in combat is refused

### test_profiles_migrations.lua (24)

- Migrate v3: every stored setting, both lists and the saved view land in the Default profile, and leave db.global
- Migrate v3: the retention window stays in db.global and is not lifted (D6)
- Migrate v3: the recorded ledger and LibDBIcon's table are not touched
- Migrate v3: reads resolve against the lifted profile, and unset rows read their defaults
- Migrate v3: idempotent — a second run moves nothing and changes nothing
- Migrate v3: a store with nothing to lift is stamped and gains no profile keys
- Migrate v3: the [Migrate] line counts each value it moved
- Migrate v4: a profile's retention window goes back to db.global, the Default profile's value winning
- Migrate v4: idempotent — a second run moves nothing, and the runner stamps past v4
- Migrate v4: a 30 in db.global is that build's default, not a player's choice
- Migrate v4: a player choice already in db.global is kept over a profile's copy
- Migrate v4: a Default profile with no stored window keeps its implicit 30 over another profile's shorter one
- Migrate v4: a store with no Default profile resolves to the pre-D6 default, not the first other profile
- Migrate v4: a store with no profile window is left alone
- Migrate v5: a profile's saved view is copied into BOTH tabs' slots and the old key leaves
- Migrate v5: a profile with no saved view gains nothing
- Migrate v5: idempotent, and a slot a later build already wrote is never overwritten
- Migrate v6: a stored Ka0s Friz Quadrata TT moves to Ka0s Ubuntu in every profile, Blizzard's Friz kept
- Migrate v7: a stored row tint pick keeps its slider, every other profile follows the skin
- Migrate v8: the retired vendor buy price setting leaves every stored profile
- Migrate v9: a store with no window reads 90 days
- Migrate v9: a stored 30 becomes a written 90, never an empty key
- Migrate v9: every other stored window stays, Always included
- Migrate v9: a 30 chosen after the step stays, and a second step over a 90 moves nothing

### test_debug_coverage.lua (29)

- debug: a stand-up writes the event record's one [State] line, and a stand-down none
- debug: a stand-down inside the login prune window says the prune was postponed
- debug: a retention window of Always still writes the prune's one line
- debug: a combat edge under a combat-bound visibility rule writes one [Combat] line
- debug: a combat edge the addon does not react to writes nothing
- debug: a refused ledger-window show names the visibility guard
- debug: a session start with the session window switched off says why it did not show
- debug: `/bl session` traces each outcome, naming the guard that holds the window shut
- debug: test mode traces its start, its stop and a refused start
- debug: the guild frame showing over an armed bank frame says the context was kept
- debug: the [Init] summary carries the dependency tail
- debug: a one-sided change writes one hold line, and its settling writes the flush
- debug: a close that drops a held change says so
- debug: with logging off a bank visit builds no text in the capture engine
- debug: an export's log line is built only while logging is on
- debug: a held change names the item, and so does its timeout
- debug: a close names the change it drops
- debug: gold that could not be recorded is named with the reason
- debug: a long held change is cut at ten names
- debug: a guild bank close writes one [Store] line and one [Session] line
- debug: a guild bank window that vanished without a close still says it disarmed
- debug: the [Set] line of the excluded stores names them
- debug: with logging off a store write renders no value
- debug: each filter-list change names the item or the list, once
- debug: reconcile passes that change nothing write nothing after the first
- debug: a pass that records a movement still writes its [Diff] and [Move] lines
- debug: a pass that skips several movements writes one [Skip] line naming each
- debug: the [Diff] gate starts fresh on every open
- debug: a simulation writes [Sim] lines for a refusal, its start, each event, a guarded query and its stop

### test_debug_library.lua (10)

- library lines: an unknown verb's refusal is one [Cmd] line in this console, beside its chat line
- library lines: the disabled gate's refusal is one [Cmd] line naming the verb and the guard
- library lines: a refused /bl set names the path and the guard
- library lines: with logging off a Slash refusal writes nothing
- library lines: each Lifecycle edge is one [Lifecycle] line, and the host writes no second
- library lines: a hold call that changes nothing writes no edge
- library lines: a write the Options combat lock refuses is one [Cfg] line in this console
- library lines: the Launcher's and the login's state lines land once, after [Init], on enable
- library lines: a load in the disabled state says so once logging is on, and no edge line twice
- library lines: the [Diff] change gate is the console's, re-armed by a Clear

### test_sim_seam.lua (12)

- Sim seam: the vendored LibKa0s-Sim-1.0 registered and NS.SimSeam is its seam
- Sim seam: Keys() is the 13 wrapped Compat members, sorted
- Sim seam: the thirteen pure members are not wrapped
- Sim seam: Unwrapped() is EMPTY after the whole addon loads (host contract H2)
- Sim seam: with no session, every wrapped member answers what the bare Compat answers
- Sim seam: SetProvider on a pure key raises
- Sim seam: a second SetProvider on one key raises; release with nil first
- Sim seam: Live(fn) restores bypass when fn raises, and re-raises the same value
- Sim seam: a guarded QueryGuildBankTab never reaches the client during a session
- Sim seam: the guarded query is inert with no sim world and no session
- TOC: core/SimSetup.lua loads immediately after the compat family, annotated LOAD-BEARING
- Sim seam: no file caches a Compat member or the Compat table outside the compat family

### test_sim_world.lua (21)

- SimWorld: a slot answers Compat's { itemID, link, count } triple, and an empty one nil
- SimWorld: slot counts are 20 backpack, the client's bank tabs and warband tab, 0 elsewhere
- SimWorld: the bank tab sizes are a per-client table picked once by the sample key
- SimWorld: a deposit that fills WoW Forever's base tab lands in the next bag-sized tab (skipped: WoW Forever-only: Retail's world has one bank tab)
- SimWorld: a guild tab answers nil until it is queried this visit, then its data
- SimWorld: IsGuildBankVisible is strictly true or false, never nil
- SimWorld: guild money is nil while the guild frame is hidden, set while visible
- SimWorld: warband money answers the world's balance, and Money moves it
- SimWorld: WoW Forever's world seeds no warband coin, and Money refuses the warband store (skipped: WoW Forever-only: Retail seeds the warband's 20,000g)
- SimWorld: the purse follows `current` across Switch
- SimWorld: main is the sample you with the real class; after Switch the identity members answer the alt
- SimWorld: a paladin's alt is the shared sample warrior
- SimWorld: each character's key is the set's fullName and what Util.RecordKey builds
- SimWorld: the pool is drawn from the player's REAL bags, distinct, links kept
- SimWorld: an empty bag falls back to the fixed ids, warmed, and reports it once
- SimWorld: an unguilded player's world invents the guild name
- SimWorld: providers are registered for exactly seam:Keys() minus the guarded key
- SimWorld: Build reads the real world only inside the seam's Live
- SimWorld: Move edits the world only, with the touched ids; a short move changes nothing
- SimWorld: an empty-built world still draws its pool, and no file names NS.db
- SimWorld: during a session the wrapped Compat answers from the world, not the client

### test_sample_characters.lua (15)

- sample characters: NS.SampleCharacters answers the library's rows for this client
- sample characters: the addon keeps no copy of the library's rows (LibKa0s#104)
- sample characters: a crowd character is the library's seeded crowd row of that class
- sample characters: the rows are in this client's shape, Name-Realm on Retail, First Surname on Forever
- sample characters: without the library there is no sample person to draw
- sample characters: every test-mode character follows the convention, none on a real realm
- sample characters: test mode's protagonists are the shared rows, by class
- sample characters: test mode's guild-bank rows carry the sample guild
- sample characters: without the library test mode keys each row by its class, naming nobody
- sample characters: NS.SampleYouAs is the library's sample you with the class it is given
- sample characters: without the library there is no sample you
- sample characters: test mode's sample ledger never names the real player (LibKa0s#138)
- sample characters: test mode's other classes are the library's seeded crowd
- sample characters: no Sample or Mock name literal lives in the shipped source (LibKa0s#104)
- sample characters: the literal scan is falsifiable, a planted name is found

### test_sim_drivers.lua (16)

- SimDrivers: every event list is data, each row an event name and an optional payload token
- SimDrivers: OpenBank and CloseBank fire the bank frame's two events and move nothing
- SimDrivers: a BANK deposit moves bags to the bank tab and fires BAG_UPDATE per touched bag
- SimDrivers: a BANK withdrawal is the deposit's mirror
- SimDrivers: a WARBAND deposit with no lag fires the bag half, then the store half
- SimDrivers: a lagged WARBAND deposit lands its store half on the session timer
- SimDrivers: a WARBAND deposit with lag "never" withholds the store half for good
- SimDrivers: a WARBAND withdrawal mirrors the deposit, lagged or not
- SimDrivers: a GUILD deposit and withdrawal move against tab 1 and end on the guild data event
- SimDrivers: Money moves coin between the purse and a store; Spend takes it from the purse alone
- SimDrivers: Loot adds to the bags alone and fires BAG_UPDATE(0), BAG_UPDATE_DELAYED
- SimDrivers: OpenGuild shows the simulated frame, starts a fresh visit, then fires its pseudo-event
- SimDrivers: GuildDataAway changes a tab with the frame hidden and fires only the data event
- SimDrivers: Switch closes an open frame first and fires no PLAYER_ENTERING_WORLD
- SimDrivers: "bonus" names the pool item whose link carries bonus ids
- SimDrivers: a move the world cannot make fires nothing and says why

### test_sim_session.lua (26)

- Sim session: a real bank frame open refuses, by its context or a live guild frame
- Sim session: test mode, combat and General visibility each refuse with their own line
- Sim session: the refusals apply in order: test mode, combat, a real bank, visibility
- Sim session: a real group or an instance does not refuse (preview-mode's waiver)
- Sim session: the waiver's condition holds: nothing the simulation runs reads group or instance state
- Sim session: stood down, Start refuses with the dispatcher's disabled line before anything else
- Sim session: a second Start while one runs is the library's 'already running'
- Sim session: a start prints the host's no-save line, builds the world and swaps the dataset
- Sim session: the step delay defaults to 1 s, in the row, the defaults and the host
- Sim session: Run waits the stored step delay after a step
- Sim session: a stored step delay the row would refuse falls back to the default
- Sim session: the step delay setting refuses off-grid and out-of-range writes
- Sim session: a step's settle still raises the delay above the setting, never lowers it
- Sim session: the step delay is read at use, so a change lands on the next step
- Sim session: the bank scenario records 2 deposits and 1 withdrawal into the session log
- Sim session: the guarded QueryGuildBankTab never reaches the client during a session
- Sim session: a REAL bank open stops it first, and the real open snapshots the real world
- Sim session: a real guild frame showing stops it too
- Sim session: real change events do not stop it
- Sim session: combat stops it with its own line
- Sim session: the stand-down stops it as its FIRST step, while the simulated context is armed
- Sim session: a profile reset leaves it running (OWNER_SCOPE C.13)
- Sim session: the stop drops the context with the seam on, cancels the debounce and never reconciles
- Sim session: test mode refuses to start while a simulation runs
- Sim session: purge refuses through Database:Purge, the verb and the panel button
- Sim session: a purge confirm accepted after a simulation started refuses and never says purged

### test_sim_scenario.lua (9)

- Sim scenarios: bank, warband (Retail), guild and onesided, in that order, each with a label
- Sim scenarios: every timeline is pure: two builds are equal and fresh, and touch nothing
- Sim scenarios: each scenario's step count, kinds and labels
- Sim scenarios: the warband driver arguments the expected rows rest on (Retail)
- Sim scenarios: the driver arguments the expected rows rest on
- Sim gate: open when settled; closed on a lagged half, a held baseline or a pending pass
- Sim gate: holdOK on the next step opens it over a live hold, never over a lagged half
- Sim gate: a typed step answers 'settling' while it is closed, and plays once it opens
- Sim gate: each played step stamps rowsBefore, and Host.Recorded counts its rows

### test_sim_e2e.lua (10)

- Sim e2e: bank records 3 BANK rows, the bonus link kept, with the saved ledger untouched
- Sim e2e: warband records main's 2 deposits and the alt's 2 withdrawals through a held baseline
- Sim e2e: guild records 3 GUILD_BANK rows stamped with the guild
- Sim e2e: no row, window line or chat line names the real player (LibKa0s#138)
- Sim e2e: guild data while away arms no context and records nothing (issue #12)
- Sim e2e: onesided records 0 rows and the close drops the held change
- Sim e2e: Restart plays every scenario again from the start, to the same end
- Sim pacing: the bank scenario plays every step about one step delay apart
- Sim pacing: a step moving a blacklisted item does not stall the run
- Sim pacing: the flask's late item info under a quality threshold does not stall the run

### test_sim_panel.lua (29)

- sim panel: the descriptor carries Bank Ledger's presentation fields, and no store
- sim panel: pinned while a session runs, closable while idle (TS-3, Sim minor 8)
- sim panel: idle, the rows are Start, one per step and Stop, each beside its typed command
- sim panel: idle, the rows name the same real items the running session then shows (BL-12)
- sim panel: idle, a bag change shows on the next refresh (BL-12)
- sim panel: idle, too few distinct real bag items keep the scenario's letters (BL-12)
- sim panel: running, a move names the REAL item, and the rows take the running states
- sim panel: a step's tooltip says what it moves, the lagged half, and the events it fires
- sim panel: a played move's label and tooltip count the rows the engine recorded
- sim panel: a start opens it beside the ledger window, which the start also opens
- sim panel: with the ledger window shut it floats rather than docking beside a hidden frame
- sim panel: a typed step repaints the shown panel
- sim panel: clicking a done row does nothing; clicking the next row plays it
- sim: a typed /bl sim start bank plays on its own
- sim panel: the controls are Pause, Restart and Stop
- sim panel: clicking the ready row while it plays pauses and plays one step
- sim panel: the host's prepare leaves showing the panel to the library's start (FB2-BL-01)
- sim panel: a host's own Start shows the panel (FB2-BL-01)
- sim panel: a typed /bl sim start <scenario> shows the panel (FB2-BL-01)
- sim panel: a bare /bl sim shows the panel (FB2-BL-01)
- sim panel: the Master controls Sim box and the launcher's Sim mode show the panel (FB2-BL-01)
- sim panel: the panel's own Start row starts a session with the panel up (FB2-BL-01)
- sim panel: a Restart, member or typed, shows the panel again (FB2-BL-01)
- sim panel: a drag moves it for the session and writes NOTHING to NS.db; Reset redocks
- sim panel: no schema row and no default hold its position
- sim panel: a stand-down stop hides it
- sim panel: a move step names its item from the link, else its id, else the scenario's letter
- sim panel: a start during the ledger window's fade-out reverses it and docks the panel beside it (TS-2)
- sim panel: the OpenBank step fades the session window in and CloseBank fades it out (TS-2)

### test_sim_checkbox.lua (11)

- Sim mode: the composed row opens the line below Minimap button and Test mode, session-only
- Sim mode: the box and the launcher carry the same pair, NS.IsSimMode and NS.ToggleSim
- Sim mode: ticking with no sim running runs the bare /bl sim verb, and the open window keeps it ticked
- Sim mode: the window open and idle reads ticked, and closing it unticks the box (R7-SIM)
- Sim mode: a running sim with its window hidden still reads ticked (R7-SIM)
- Sim mode: unticking over an open idle window hides it (R7-SIM)
- Sim mode: each show and each hide of the sim window repaints the settings page once (R7-SIM)
- Sim mode: the host learns the window's shows from the library, not from hooks on its frame (LIB-ABT-13)
- Sim mode: the box reads a running sim, and unticking it stops the sim through /bl sim stop and hides the window
- Sim mode: a sim started or ended from elsewhere repaints the settings page
- Sim mode: Reset all settings leaves a running sim running and its box ticked (OWNER_SCOPE C.13)

### test_layers.lua (13)

- Layers: NS.Constants.LAYERS names the addon's tiers with the standard's keys
- Layers: the ledger window is HIGH, toplevel and clamped
- Layers: the session window is HIGH, toplevel and clamped
- Layers: the export dialog is DIALOG, toplevel and clamped
- Layers: the row menu is FULLSCREEN_DIALOG and builds no full-screen click catcher
- Layers: the row menu is clamped to the screen, as its opener is
- Layers: the row menu listens for GLOBAL_MOUSE_DOWN only while it shows
- Layers: the row menu's GLOBAL_MOUSE_DOWN goes through the isolating helper (BLS-10)
- Layers: a press outside the row menu closes it; a press on it does not
- Layers: hiding the ledger window closes the row menu (BAN-Z09)
- Layers: LedgerTable:HideRowMenu is a no-op before the menu exists
- Layers: the degraded resize grip sits at window + LEVEL.GRIP, as the library's
- Layers: no strata string and no bare level number at any call site

### test_skinsetup.lua (19)

- Skin seam: the owner is the folder name, and NS.Skin is its facade
- Skin seam: the read answers the client's default before the profile store exists
- Skin seam: the profile default is the client's default skin
- Skin seam: each owner token draws its Ka0s Default pixel and follows its role elsewhere
- Skin seam: the gold movement token is today's pale gold, not sem.gold
- Skin seam: the appearance keys default to the client's look, as eight skipRender Appearance rows
- Skin seam: the skin row's values are every registered skin, in the library's order
- Skin seam: /bl set refuses a skin that is not registered and applies one that is
- Skin seam: /bl set reaches an exception, and only its own half
- Skin seam: the Skin tab sits after History and before Keybindings, labeled Skin
- Skin seam: one tab pick is one effective SetChoice, one repaint and no reload
- Skin seam: the tab's Ignore fonts reaches the library and the profile, one repaint
- Skin seam: another addon's copy to every Ka0s addon repaints BankLedger once
- Skin seam: a profile switch applies the new profile's skin, exceptions and overrides
- Skin seam: every Widgets factory this addon calls is handed the owner
- Skin notice: a combat ask arms ONE retry, which asks again and records once out of combat
- Skin notice: NS.CancelSkinNotice puts out the armed retry, and the next ask can arm again
- Skin notice: stood down, an ask records only and arms nothing
- Skin notice: the retry is the library's O.SkinNoticeArm, not a host copy (LIB-PCS-25)

### test_skin_windows.lua (12)

- skin windows: Ka0s Default's table colors are the values the table drew before the skin
- skin windows: a switch re-resolves the table's cached colors and its tinted marks
- skin windows: a group header's count reads the cached escape, never a token per bind
- skin windows: the row tints take the skin's RGB and alpha, and a companion off keeps the slider
- skin windows: the row menu's destructive entry is the skin's danger escape
- skin windows: Ka0s Default's Insights colors are the values Insights drew before the skin
- skin windows: a switch moves the Insights triples in place, the palette and the escapes
- skin windows: the close control is the skin's under Ka0s Default, close.rest at rest and close.hot on hover
- skin windows: the close control follows a switch to another skin and back, at rest and on hover
- skin windows: the close control has no owner token of its own
- skin windows: the close control's fallback glyph takes the skin's font, not only a typed face
- skin windows: a section divider's title stays one size however many times the skin switches

### test_skin_chrome.lua (22)

- skin chrome: the ledger tabs are the skin's Tab, with the active one selected
- skin chrome: selecting a tab moves the skin's selection, and a switch repaints it
- skin chrome: no line is drawn under the tab strip
- skin chrome: the ledger footer is the library's, unfilled, and its hairline and lines follow a switch
- skin chrome: both windows' grips name this addon as the skin owner
- skin chrome: sort arrows take list.header.arrow (SF-L2), not icon.arrow
- skin chrome: every title bar takes title.height and anchors its title on title.align
- skin chrome: the typed title height is title.height in every registered skin
- skin chrome: every window's header is on its band, in every skin (R5-WIN)
- skin chrome: no window draws a line under its title band (R4-SEP)
- skin chrome: an Insights card is a figure box, a muted label over a white figure, in every skin
- skin chrome: an Insights card's label hangs from its top and the figure stands on its bottom
- skin chrome: a net figure keeps its gain or loss color, whatever the box draws a figure in
- skin chrome degraded: an Insights card is the same figure box, from the host copy
- skin chrome degraded: a Tab draws the label pair and a 2px underline, and selection moves them
- skin chrome degraded: MarkText tints with the host copy's token
- skin chrome degraded: HudFont draws, with a client face, the size floor and real flags
- skin chrome degraded: HudFont writes both shadow arms, so a cleared shadow clears
- skin chrome degraded: HudFont with no face anywhere leaves the string alone
- skin chrome degraded: no window draws a line under its title band (R4-SEP)
- skin dropdown: Character: Current paints the selected color, off plain and class rows, on every skin
- skin dropdown: a selected character row trades its class color for the selected color

### test_title_bar.lua (11)

- title bar: every control on each of this addon's windows shows its tooltip above it, in gtip.title
- title bar: every window's close rests in icon.tint and lights close.hot, under Ka0s Default and Obsidian
- title bar: each window's marks are HeaderButtons', settings then close, right-aligned (LibKa0s#86)
- title bar: the ledger window's lock mark draws lock or unlock and says what a click does
- title bar: clicking the lock mark toggles settings.locked through Sl:CliLocked and repaints it
- title bar: the lock mark repaints when the lock moves by a verb or by the Lock frame row
- title bar: the lock mark swaps its face through the mark's own SetArt, so GetArt follows the lock
- title bar: a lock mark without SetArt (WidgetsHeader below 3) still repaints its art and glyph
- title bar: each window's settings mark opens this addon's settings, and the window stays up
- title bar: every window's settings mark rests in icon.tint and lights text.link, under Ka0s Default and Obsidian
- title bar degraded: with no HeaderButtons each window keeps its close alone, 6 px in, no settings mark

### test_minimize.lua (23)

- minimize (characterization): the ledger window opens with its chrome, panes and grip shown
- minimize (characterization): the session window opens with its pane and grip shown
- minimize (characterization): each window saves the size and point it stands at
- minimize (characterization): the session preview's test strip shows under the title bar and goes with the preview
- minimize (characterization): test mode shows the ledger window's amber strip
- minimize: each window carries the stock mark inward of settings; the export modal carries none (D7)
- minimize: a click folds each window to its title bar, and a second click gives it all back
- minimize: a fold never changes the saved size or position
- minimize: a window comes back folded from the profile, at its saved size once expanded
- minimize: a profile switch lays each window out from the new profile's state
- minimize: an existing profile starts expanded (the defaults are false)
- minimize: neither window hosts a secure child, so each folds in combat
- minimize: the ledger window's mode strip hides with the body and the title bar says the mode
- minimize: a tab switch while folded keeps every pane down
- minimize: an expand repaints the Insights pane, which skips its refreshes while folded
- minimize: the session window's preview strip hides with the body and the title bar says SAMPLE
- minimize: a simulation on a folded ledger window says SIM in the title bar, the expand brings its strip back, and the stop clears the word (TS-1)
- minimize: a simulation opens the session window folded when the player left it folded, says SIM, and the stop clears the word (TS-2)
- minimize: test mode turned on and off while the ledger window is folded moves only the title-bar word (TS-3)
- minimize: the session preview opened on a folded profile opens folded and says SAMPLE (TS-3)
- minimize: combat start ends test mode on a folded ledger window and the title-bar word goes with it (TS-4)
- minimize: the folded mode word is the fold's marker, in the strip's color, and no hand-built word is left
- minimize: a secret geometry read never reaches the fold's arithmetic (TS-7)

### test_grip_lock.lua (8)

- grip lock (characterization): unlocked, each window's grip shows and a press sizes
- grip lock: Lock frame hides each window's grip and refuses a press
- grip lock: unlocking gives each window's grip back, and a press sizes again
- grip lock: fold and expand while locked keeps each window's grip hidden
- grip lock: locked while the window is closed, the grip stays hidden when it opens
- grip lock: a window first built while locked has no grip showing
- grip lock: every lock route moves the grip (the mark, the checkbox, a profile switch)
- grip lock: the grip reads the same lock state the drag does

### test_fade.lua (16)

- fade: the General page's Window tab carries the library's rows, after History, before Skin
- fade: the defaults are on, 0.2 s in, 0.2 s out, profile-scoped, and the fader reads them for this owner
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a new Tool window scale reaches the open debug console at once
- fade: addon:OnInitialize registers the config, right after the store exists
- fade: each window shows at its resting alpha (Master alpha) and hides through the fader
- fade: each window fades in from 0 to Master alpha over the fade-in time
- fade: each window fades out and only then hides, its resting alpha put back
- fade: a second press during a fade-out reverses it rather than re-hiding (the toggle reads the logical state)
- fade: 0 s is instant and the switch off is instant, both ways
- fade: a Master alpha change while shown moves the resting alpha the next fade ends at
- fade: General visibility hides a fading window by the logical state and re-shows only what it took
- fade: the library's debug console follows this addon's Window tab (the registered config)
- fade: test mode turned on fades a closed ledger window in, and turned off leaves it up
- fade: the skin picker's preview entered during the ledger window's fade-out treats it as closed and its exit closes it

### test_tooltip_place.lua (18)

- tooltips: a History row's item tooltip opens beside the ledger window, not off its corner
- tooltips: a History column header is a body element, placed beside the ledger window
- tooltips: a session row and a session column header open beside the session window
- tooltips: every Insights widget's tip opens beside the ledger window, never at the cursor
- tooltips: a filter-bar button's tip is attached above the button
- tooltips: both windows' mode strips attach their tip above the strip
- tooltips: Util.TipBeside opens right of the window when it fits, left when it does not, top level with the row
- tooltips: Util.TipAttached centers the tip 2 px above its control
- tooltips: with geometry it cannot read, a helper attaches above the element, never at the cursor
- tooltips: both helpers place through the library's PlaceOr, so Replace re-runs the whole chain
- tooltips: without PlaceOr (Tooltip minor 1) the helpers keep the old placers and the fallback
- tooltips: a leave hides the tooltip only while the element still owns it (HideFor)
- tooltips: without HideFor (Tooltip minor 1) a leave hides the tooltip as before
- tooltips: an item row's tooltip is placed again when it grows after Show (FollowGrowth)
- tooltips: a money row's tooltip, whose lines are all there at Show, does not follow growth
- tooltips: one window-group lookup, the ledger window, serves the table and Insights
- tooltips: the source guard reads the whole repo, XML includes and Bindings.xml too
- tooltips: the addon's own code anchors no tooltip at the cursor or a corner, and reads no cursor

### test_skin_picker.lua (18)

- Skin picker: pickerSeen defaults to false, a skip-render row on the Skin tab
- Skin picker: the spec names this owner, its seams, the Skin tab and the eye
- Skin picker: an unseen profile shows it; a seen one does not
- Skin picker: login arms it once, two seconds in, on a timer the stand-down cancels
- Skin picker: in combat a start waits for PLAYER_REGEN_ENABLED, once
- Skin picker: a held start is dropped by HideSkinPicker
- Skin picker: never while the addon is switched off
- Skin picker: a new profile and a reset profile show it again
- Skin picker: the log says held, shown and closed, each once
- Skin picker: this addon's own hide and /bl skin are in the log too
- Skin picker: the one-time notice held for combat says so once
- Skin picker: the player's close marks it seen; this addon's own hide does not
- Skin picker: a profile that has seen it takes a shown picker down, unmarked
- Skin picker: the title is Choose a skin and this addon is named on its own line
- Skin picker: a pick previews, unsaved; Apply saves it and marks the picker seen
- Skin picker: the close control puts the stored skin back, saves nothing, and marks it seen
- Skin picker: the stand-down with a preview pending puts the old skin back, unsaved, unseen
- Skin picker: degraded, the seam answers nothing and raises nothing

### test_skin_picker_preview.lua (17)

- Skin preview: the spec passes spec.preview in test mode, and no one-shot onPreview
- Skin preview: isActive and isShown read test mode and the ledger window
- Skin preview: enter and exit go through LT:SetTestMode, the write seam
- Skin preview: the picker opened with the window hidden enters test mode
- Skin preview: the eye turns test mode off and on, and the window with it
- Skin preview: closing by the close control puts test mode and the window back
- Skin preview: closing by Apply puts test mode and the window back
- Skin preview: closing by the gear puts test mode and the window back
- Skin preview: closing by Escape puts test mode and the window back
- Skin preview: closing by NS.HideSkinPicker (the stand-down, a profile event) puts test mode and the window back
- Skin preview: closing by O.HideSkinPicker puts test mode and the window back
- Skin preview: an eye that turned it off leaves nothing to undo at the close
- Skin preview: a ledger window already shown is left alone at show and at close
- Skin preview: the eye over a shown window turns test mode on and off, the window stays
- Skin preview: test mode already on stays on; an eye that turned it off is undone at close
- Skin preview: combat ending test mode under the picker; the close still takes the window down
- Skin preview: in combat the enter is refused, said once, and the close undoes nothing

### test_skin_tools.lua (10)

- skin tools: under a non-default skin the panel's own widgets paint, past the proxy
- skin tools: a release hands every painted widget back stock, the pool clean
- skin tools: while the Scope ignores the settings panel nothing is painted
- skin tools: the Filters list's (none) wears the skin's gray, and the page's own while ignored
- skin tools: the Profiles page paints the tree AceConfigDialog drew
- skin tools: degraded, PaintAce and PaintAceTree paint nothing and a release still runs
- skin tools: the debug console's descriptor names the owner and passes no applySkin
- skin tools: the live debug console and its copy window are painted for this owner
- skin tools: the export copy window is painted for this owner
- skin tools: every remaining factory seam passes the owner

### test_skin_outline.lua (12)

- outline: a fresh profile stores HUD text only, the library's default, and applies it
- outline: before the profile store exists the mode is the library's default
- outline: a stored All text stays All text, nothing migrates it
- outline: the schema row offers the library's three modes, in its order, drawn by the tab
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: /bl set applies the mode live, and only the outline
- outline: /bl set refuses a mode the library does not know
- outline: the whole-choice apply (load, profile events) applies the stored mode
- outline: a profile switch applies the incoming profile's mode, and back
- outline: without the skin engine the apply is a quiet no-op
- outline: the degraded facade's FontFlags and HudFontSize answer a value, never nil

### test_skin_verb.lua (7)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /bl skin hands O.SkinVerb this addon's first-run spec
- skin verb: on a profile that closed the picker, /bl skin shows it
- skin verb: the library's reason is passed on, and nothing is printed over it
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and the act never runs
- skin verb: without LibKa0s the verb prints the library-absent line

### test_glyphs.lua (3)

- glyphs: display strings use only characters every shipped skin face draws
- glyphs: the ledger window's footer estimates the size with ~, not ≈
- glyphs: the Direction column's tooltip names the directions without the arrows

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (95)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the window's shell changes
- skin switch: the window's shell changes with the Scope ignored
- skin switch: the ledger's title band changes
- skin switch: the ledger's title band changes with the Scope ignored
- skin switch: the session window's title band changes
- skin switch: the session window's title band changes with the Scope ignored
- skin switch: the export modal's title band changes
- skin switch: the export modal's title band changes with the Scope ignored
- skin switch: the ledger's title changes
- skin switch: the ledger's title changes with the Scope ignored
- skin switch: the ledger's close control changes
- skin switch: the ledger's close control changes with the Scope ignored
- skin switch: the ledger's test badge changes
- skin switch: the ledger's test badge changes with the Scope ignored
- skin switch: the session window's folded mode word changes
- skin switch: the session window's folded mode word changes with the Scope ignored
- skin switch: a ledger tab changes
- skin switch: a ledger tab changes with the Scope ignored
- skin switch: the footer's hairline changes
- skin switch: the footer's hairline changes with the Scope ignored
- skin switch: the footer's text changes
- skin switch: the footer's text changes with the Scope ignored
- skin switch: a filter bar button changes
- skin switch: a filter bar button changes with the Scope ignored
- skin switch: the test strip changes
- skin switch: the test strip changes with the Scope ignored
- skin switch: the History header band changes
- skin switch: the History header band changes with the Scope ignored
- skin switch: a History header label changes
- skin switch: a History header label changes with the Scope ignored
- skin switch: the History empty text changes
- skin switch: the History empty text changes with the Scope ignored
- skin switch: a History row's cell changes
- skin switch: a History row's cell changes with the Scope ignored
- skin switch: a History row's item cell changes
- skin switch: a History row's item cell changes with the Scope ignored
- skin switch: a History row's store cell changes
- skin switch: a History row's stripe changes
- skin switch: a History row's hover wash changes
- skin switch: a History group header changes
- skin switch: a History group header changes with the Scope ignored
- skin switch: the session window's title changes
- skin switch: the session window's title changes with the Scope ignored
- skin switch: the session window's header label changes
- skin switch: the session window's header label changes with the Scope ignored
- skin switch: the session window's close control changes
- skin switch: the session window's close control changes with the Scope ignored
- skin switch: the session window's header band changes
- skin switch: the session window's header band changes with the Scope ignored
- skin switch: the session window's empty text changes
- skin switch: the session window's empty text changes with the Scope ignored
- skin switch: the export modal's title changes
- skin switch: the export modal's title changes with the Scope ignored
- skin switch: the export modal's close control changes
- skin switch: the export modal's close control changes with the Scope ignored
- skin switch: the export modal's dataset picker changes
- skin switch: the export modal's dataset picker changes with the Scope ignored
- skin switch: the export modal's button changes
- skin switch: the export modal's button changes with the Scope ignored
- skin switch: the row menu changes
- skin switch: the row menu changes with the Scope ignored
- skin switch: a KPI card changes
- skin switch: a KPI card changes with the Scope ignored
- skin switch: a list panel changes
- skin switch: a list panel changes with the Scope ignored
- skin switch: a section divider's title changes
- skin switch: a section divider's title changes with the Scope ignored
- skin switch: a bar's face changes
- skin switch: a bar's face changes with the Scope ignored
- skin switch: a bar's track changes
- skin switch: a bar's track changes with the Scope ignored
- skin switch: a ranked bar's fill changes
- skin switch: a ranked bar's fill changes with the Scope ignored
- skin switch: a stacked bar's segment changes
- skin switch: a stacked bar's segment changes with the Scope ignored
- skin switch: a back-to-back bar's side changes
- skin switch: a back-to-back bar's side changes with the Scope ignored
- skin switch: a back-to-back bar's face changes
- skin switch: a back-to-back bar's face changes with the Scope ignored
- skin switch: a split bar's side changes
- skin switch: a split bar's side changes with the Scope ignored
- skin switch: a split bar's caption changes
- skin switch: a split bar's caption changes with the Scope ignored
- skin switch: a legend swatch changes
- skin switch: a legend swatch changes with the Scope ignored
- skin switch: a list row's face changes
- skin switch: a list row's face changes with the Scope ignored
- skin switch: a strip bar's fill changes
- skin switch: a strip bar's fill changes with the Scope ignored
- skin switch: a tooltip's lines changes
- skin switch: a tooltip's lines changes with the Scope ignored
- skin switch: the settings page's empty line changes
- skin switch: a Minimum quality label changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_util.lua | 45 |
| test_compat.lua | 20 |
| test_compat_client.lua | 10 |
| test_constants.lua | 28 |
| test_warband_client.lua | 10 |
| test_keyring_client.lua | 5 |
| test_testmode_client.lua | 14 |
| test_names_client.lua | 9 |
| test_wowhead_client.lua | 6 |
| test_clients_shape.lua | 8 |
| test_filters.lua | 13 |
| test_ledger.lua | 82 |
| test_backfill.lua | 16 |
| test_ledger_guildbank.lua | 26 |
| test_ledger_settling.lua | 35 |
| test_bank_readiness.lua | 29 |
| test_probe.lua | 21 |
| test_database.lua | 56 |
| test_stats.lua | 58 |
| test_ledgertable.lua | 70 |
| test_table_settings.lua | 17 |
| test_browser.lua | 56 |
| test_browser_views.lua | 21 |
| test_browser_costs.lua | 18 |
| test_autocomplete.lua | 17 |
| test_launcher.lua | 44 |
| test_launcher_skin_entry.lua | 2 |
| test_sessionwindow.lua | 44 |
| test_insights.lua | 86 |
| test_export.lua | 64 |
| test_debuglog.lua | 18 |
| test_schema.lua | 62 |
| test_schema_runtime.lua | 18 |
| test_slash.lua | 59 |
| test_bus.lua | 10 |
| test_panel.lua | 40 |
| test_panel_filters.lua | 45 |
| test_keybinds.lua | 8 |
| test_reset_routes.lua | 6 |
| test_confirm_combat.lua | 6 |
| test_harness.lua | 8 |
| test_mock.lua | 31 |
| test_mediasetup.lua | 14 |
| test_envsetup.lua | 10 |
| test_marks.lua | 22 |
| test_libka0s.lua | 47 |
| test_libka0s_slash.lua | 23 |
| test_vendor_sync.lua | 3 |
| test_poolsetup.lua | 3 |
| test_itemsetup.lua | 12 |
| test_lifecycle.lua | 13 |
| test_disabled.lua | 21 |
| test_surface_parity.lua | 29 |
| test_register.lua | 1 |
| test_docs.lua | 4 |
| test_lintconfig.lua | 4 |
| test_diagnostics.lua | 30 |
| test_report_verbs.lua | 6 |
| test_profiles.lua | 31 |
| test_profiles_migrations.lua | 24 |
| test_debug_coverage.lua | 29 |
| test_debug_library.lua | 10 |
| test_sim_seam.lua | 12 |
| test_sim_world.lua | 19 |
| test_sample_characters.lua | 15 |
| test_sim_drivers.lua | 16 |
| test_sim_session.lua | 26 |
| test_sim_scenario.lua | 9 |
| test_sim_e2e.lua | 10 |
| test_sim_panel.lua | 29 |
| test_sim_checkbox.lua | 11 |
| test_layers.lua | 13 |
| test_skinsetup.lua | 19 |
| test_skin_windows.lua | 12 |
| test_skin_chrome.lua | 22 |
| test_title_bar.lua | 11 |
| test_minimize.lua | 23 |
| test_grip_lock.lua | 8 |
| test_fade.lua | 16 |
| test_tooltip_place.lua | 18 |
| test_skin_picker.lua | 18 |
| test_skin_picker_preview.lua | 17 |
| test_skin_tools.lua | 10 |
| test_skin_outline.lua | 12 |
| test_skin_verb.lua | 7 |
| test_glyphs.lua | 3 |
| test_eol.lua | 2 |
| test_prose.lua | 16 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 95 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 4 |
| **Total** | **2087** |
