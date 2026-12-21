local _, NS = ...
NS.State = NS.State or {}
local State = NS.State

-- Runtime-only state. Nothing here is ever persisted to SavedVariables — every field resets on a
-- /reload or a fresh login.

-- Which storage FRAME is currently open — a C.Context value (BANK_FRAME or GUILD_BANK) — or nil. A
-- movement is only attributed while one is open: that is what tells a deposit apart from a loot or
-- a vendor buy.
--
-- This is a frame, not a store, and the distinction is the whole point: the retail bank frame hosts
-- the character bank AND the warband tabs behind a single BANKFRAME_OPENED, and
-- switching between those tabs fires no event at all. So the addon can never know "which store is
-- open" — it knows which frame is open, and reconciles every store that frame can reach.
State.openContext = nil

-- The last inventory snapshot taken while a frame was open, in the shape Ledger:Snapshot returns:
-- { bags = { [itemID] = count }, stores = { [store] = { [itemID] = count } }, money = <copper> }.
-- The next snapshot is diffed against it, per store, to produce ledger entries.
State.lastSnapshot = nil

-- Session flags.
State.cleanupDone = false   -- retention prune runs once per session
State.cleanupPending = nil  -- session-only AceTimer handle for the deferred prune; set while it
                            -- is armed, dropped by NS.StandDown so the next PEW re-arms it.
State.pickerDone = false    -- the login's first-run skin picker check ran this session
State.pickerPending = nil   -- its AceTimer handle while armed; dropped by NS.StandDown, like the
                            -- prune's (core/SkinSetup.lua NS.MaybeShowSkinPicker).
State.cleanupCombat = nil   -- true while the login's prune waits for combat to end (the timer
                            -- fell due in combat, PL-R-BankLedger item 9); PLAYER_REGEN_ENABLED
                            -- re-arms it, and NS.StandDown drops it with the handle.
State.debug = false         -- session-only logging flag, independent of the console window's
                            -- visibility. /bl debug on|off; default off, never in SavedVariables.
State.testRecords = nil     -- session-only synthetic dataset published by /bl test; when set,
                            -- every read-path query (table + Insights) resolves against it instead
                            -- of the live ledger.
State.simLog = nil          -- session-only simulator sink, NEVER saved: while set, Database:Add
                            -- writes here instead of db.global.ledger (stamping `sim = true`) and
                            -- the read path resolves against it ahead of testRecords (BankLedger#24).

-- Which windows the General visibility rule (`settings.visibility`, options-ui-§15) took off
-- screen, keyed by module name. Written only by NS.Util.ApplyVisibility, and the reason that rule
-- can put a window BACK without ever opening one the player had closed themselves.
State.hiddenByVisibility = {}

-- The current BANKING SESSION's movements: references to the ledger entries recorded between a
-- storage frame opening and closing. Deliberately NOT a second copy of the data and never persisted
-- — the session window reads it live and it is dropped the moment the frame closes. Owned and
-- mutated only by modules/SessionWindow.lua.
State.sessionEntries = {}
State.sessionActive = false   -- is a banking session open right now?
