# BankLedger: owed before the release, 2027-01-01

## A command

- B4: the commit gate at HEAD, which this run was told not to run. `/dev-copilot:wow-release-checklist commit` runs it and rewrites this record. The release battery for 2.3.0 still covers the tree and need not run again.
- `/dev-copilot:wow-screenshot-showcase` refreshes the screenshots (W3), if wanted.

## The owner, a decision

- The version: 2.3.0 (minor) and its release notes, in 03_VERSION.md.
- Warnings to read: W1 (26 older smoke checks, below), W2 (enhancement #1), W3 (screenshots older than the look), W7 (two debug rows, both already ruled on).

No question is open in the attempt file.

## The owner, in game (does not block)

26 older checks have no cleared result (W1). If the owner's word of 2027-01-01 covers them too, their Result lines still have to say so.

- **INSTALL-8** (docs/smoke-tests.md:76): The migration ladder runs on a real store
- **INSTALL-9** (docs/smoke-tests.md:85): The walk shows in the file, and the stamp survives a logout
- **SLASH-12** (docs/smoke-tests.md:161): The top-level probe verb and its report (BLS-6, slash-commands-§2)
- **PANEL-5** (docs/smoke-tests.md:192): Master controls rows
- **PANEL-34** (docs/smoke-tests.md:342): An upgrade keeps a moved row slider (SD-SK-BL.1, schema v7)
- **PANEL-35** (docs/smoke-tests.md:349): Each note keeps the row gap under it (LibKa0s#127, RV-BankLedger)
- **PROFILE-14** (docs/smoke-tests.md:474): The schema v3 lift keeps your settings
- **STATE-4** (docs/smoke-tests.md:493): The minimap button while disabled
- **STATE-10** (docs/smoke-tests.md:512): The ledger window's lock mark (AF-HDR-BL; standalone-windows)
- **STATE-11** (docs/smoke-tests.md:524): `/bl lock` and `/bl unlock` (AF-HDR-BL; slash-commands-§8)
- **STATE-12** (docs/smoke-tests.md:534): The lock mark's face swaps through the library (RV124A-BL, WidgetsHeader 3 SetArt)
- **COMBAT-9** (docs/smoke-tests.md:584): The visibility rule acts at the pull, not a beat later (BLS-2)
- **LEDG-20** (docs/smoke-tests.md:719): Test mode
- **LEDG-52** (docs/smoke-tests.md:871): The test-mode strip
- **LEDG-54** (docs/smoke-tests.md:878): Combat ends the strip
- **LEDG-57** (docs/smoke-tests.md:885): One marker in test mode (SM-BL-10)
- **LEDG-86** (docs/smoke-tests.md:1110): Export builds a big CSV behind "Preparing…" (PL-R-BankLedger item 6)
- **LEDG-88** (docs/smoke-tests.md:1127): The Export dialog is the library's (IR-R-BankLedger, LibKa0s#159)
- **LEDG-89** (docs/smoke-tests.md:1140): A big export steps, shows its progress and cancels (IR-R-BankLedger, LibKa0s#159)
- **SESS-14** (docs/smoke-tests.md:1365): The session window's cyan strip (SM-BL-12)
- **DIAG-14** (docs/smoke-tests.md:1499): The report's sections
- **SIM-1** (docs/smoke-tests.md:1633): A bank simulation, start to stop (SM-BL-18)
- **SKIN-9** (docs/smoke-tests.md:1914): Fonts (BL-02)
- **SKIN-35** (docs/smoke-tests.md:2077): The ledger tabs and footer are the skin's (FS-BL-FIX, cause A1)
- **SKIN-40** (docs/smoke-tests.md:2108): A stored Font override of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ, not run)
- **SKIN-43** (docs/smoke-tests.md:2119): No line under any window's title (R4-SEP)

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this record is ready.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply` (releasing-§4 step 6), then this checklist again with `after-bump`.
