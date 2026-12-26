# BankLedger: pre-release check, 2026-12-26

- Standard: v2.142.0 (sibling checkout at origin master 10ff37b, clean)
- HEAD: 157caf0 on master (1 ahead of origin/master: the B13 doc-drift commit; 0 behind)
- Last tag: 2.1.0-release (2026-12-17), 47 commits since
- Run as `/dev-copilot:bump-version` Step 0b with `interface=120107` (owner-confirmed); B4 owed to Step 2, B12 to Step 4, B15 to Step 1b, B14 after the bump

Verdict: ready (B4 bump half, B12, B14, B15 owed)

Proposed version: 2.1.1 (patch, set by 6dd32ff "WT-BL: window titles read "Bank Ledger", without the Ka0s brand", 1552630 "IR-R-BankLedger: #159: export onto the library ExportWindow and stepped job", 0ecf632 "PL-R-BankLedger: COMBAT (item 9): the login retention pass waits for combat to end"); the helper's minor (15a605b, a README restructure) lowered to patch, see 03_VERSION.md. The owner confirms it (go-ahead given, 2026-12-26).

Next: releasing-§4 step 4: `/dev-copilot:bump-version 2.1.1`

Blockers: 10 passed / 0 blocking / 4 owed / 2 n/a / 0 not evaluated. Warnings raised: 3.
