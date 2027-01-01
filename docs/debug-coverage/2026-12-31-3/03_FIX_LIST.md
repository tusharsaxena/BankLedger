# Bank Ledger: debug coverage, fix list, 2026-12-31, third pass

Nothing to fix. The code changed since `docs/debug-coverage/2026-12-31-2/` is title text and adds no flow, and the seven addon rows of
`docs/debug-coverage/2026-12-30/` are still built. The newest audit (`docs/audits/2026-12-31`) lists nothing under
debug-logging.

## Left for a later release

### DC-1: Say in the log when the skin picker waits behind another Ka0s addon's picker?

- **Id:** `DEBUG:missing:core/SkinSetup.lua:MaybeShowSkinPicker:queued`
- **Where:** `core/SkinSetup.lua:586`. **Rule:** debug-logging-§8, deferred work. **Blocks the release:** no.
- **Ruling:** leave, 2026-12-31. The code has not changed since, so it is not asked again. The before and after are in
  `docs/debug-coverage/2026-12-31/03_FIX_LIST.md`.

## For LibKa0s

### DC-2: The open timer builds its log text while logging is off (carried over)

- **Id:** `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`
- **Where:** `libs/LibKa0s/DebugLogTiming.lua:121`, `:126`, `:137`. **Rule:** debug-logging-§4. **Blocks the release:** no.
- **Ruling:** the owner said yes on 2026-12-31. It is reported as LibKa0s#184, which is open. The file is unchanged in
  v1.152.0. Not asked again.

## Side findings

Bugs seen while playing the flows, carried over from 2026-12-30. The capture code has not changed since. Not fixed here, and not asked. All three were reproduced from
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
