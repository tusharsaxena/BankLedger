# Bank Ledger: debug coverage, fix list, 2026-12-31

One finding, and it does not block the release. The seven addon rows of `docs/debug-coverage/2026-12-30/` are built and
none of them is left. The newest audit (`docs/audits/2026-12-30`) lists nothing under debug-logging.

## Blocking

None.

## Not blocking

### DC-1: Say in the log when the skin picker waits behind another Ka0s addon's picker?

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued`
- **Where:** `core/SkinSetup.lua:586`. **Rule:** debug-logging-§8, deferred work. **Blocks the release:** no. **Clients:** both.
- **Before:** Nothing. The start waits in the shared queue, and if the player presses Apply to all on the other picker it never shows; only the setting write that marks it seen is logged.
- **After:** "[UI] skin picker held: another addon's picker is open", once, when the start is queued.
- **How often:** At most once a login, and only while another Ka0s addon's picker is up. 0 in the measured session.
- **Test:** Another owner's picker up, ask twice: one line, and none with logging off.
- **Recommendation:** Leave it for a later release. It needs two Ka0s addons on a first run, and the picker's own line follows when it shows.

## For LibKa0s

### DC-2: The open timer builds its log text while logging is off (carried over, was DC-8)

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:121`, `:126`, `:137`. **Rule:** debug-logging-§4. **Blocks the release:** no.
- **Before:** Every timed window open or tab switch formats its parts, heap and total before the library checks whether logging is on.
- **After:** The timer keeps its counts for the report, which need no text, and formats the line only while logging is on.
- **How often:** Once per window open or tab switch.
- **Ruling:** the owner said yes on 2026-12-31, so the main session reports it on LibKa0s. Still there in v1.151.1. Not asked
  again.

## Side findings

Bugs seen while playing the flows, carried over from 2026-12-30. Not fixed here, and not asked. All three were reproduced from
fakes, not in the game.

- **Two stacks of one item can be recorded as one.** Two stacks of 5 left the bags together and the bank showed the
  second 0.4 s after the first. Only 5 were recorded. A first movement of an item settles that item
  (`modules/Ledger.lua:535`), so its late half is then dropped as one-sided. The capture code says halves can
  arrive seconds apart, so a slow Warband Bank could do this.
- **Gold put in the guild bank just before closing it is not recorded.** The pass waits 0.35 s, and closing the window
  runs it at once, but the guild balance is unreadable once the window is hidden (`core/Compat.lua:90`). The same gold
  with the window left open was recorded. The close line now says so: `held change dropped: gold -5000 (GUILD_BANK balance
  unreadable)`.
- **A guild bank close ends the session twice.** The final pass ends it (`modules/Ledger.lua:697`) and the close ends it
  again (`modules/Ledger.lua:1042`). The second message finds an empty session, so the player sees nothing, and the log now writes one end.
