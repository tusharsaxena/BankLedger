# BankLedger: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in 154d649b. The owner confirmed it on 2027-01-02.
- Set by:
  - 1241f8e SC-1: Date format and Time format for the ledger window
  - 56bc286 SC-2: Row height (px) for the ledger and session tables
  - 4ca7550 RV-BL: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - 3ee9fe0 BL-169: Insights shows when the bank is used

The whole proposal is in the ready record: `git show 154d649b^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added **Date format** and **Time format** for the ledger window, with four ways to write a date and a 12-hour clock, and **Row height (px)** for the ledger and session tables. All three are on the settings' **Interface** tab
- Added an Insights chart, When The Bank Is Used, that shows which weekdays and hours you use the bank most
- History is now kept for 90 days by default, up from 30. If yours was set to 30 days, this update moves it to 90 once, and you can pick 30 again
- Added **Tool window scale** to the settings' **Window** tab. It sizes the export, copy, simulator, skin picker and debug windows
- Fixed the per-day Insights charts listing one day twice and leaving out the newest day after the clocks go back
