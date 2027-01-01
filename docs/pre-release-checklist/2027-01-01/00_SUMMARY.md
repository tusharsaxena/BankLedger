# BankLedger: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (sibling checkout, clean, its HEAD e0d5927 = `git ls-remote origin master`)
- HEAD: c897570 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 71 commits since (plus 12 merges)

Verdict: blocked by B4 alone, which is not evaluated: this run was told to run no suite, so the commit gate has no result at HEAD. No question is open.

Proposed version: 2.3.0 (minor); the owner confirms it

Next: releasing-§4 step 2. Run the commit gate at HEAD and this checklist again (`/dev-copilot:wow-release-checklist commit`, or `/dev-copilot:wow-pre-release BankLedger`). Nothing else blocks.

Blockers: 14 passed / 0 blocking / 2 owed / 1 n/a / 1 not evaluated. Warnings raised: 4.
