# BankLedger: release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0 (sibling checkout, clean, its HEAD e0d5927 = `git ls-remote origin master`)
- HEAD: 51d886b on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 67 commits since (plus 12 merges)

Verdict: blocked by B7, B8, B13. No question is open.

Proposed version: 2.3.0 (minor); the owner confirms it

Next: releasing-§4 step 2. First `/dev-copilot:sync-docs` for the three smoke rows of B13, then the owner runs the smoke rows of B7 and B8, then `/dev-copilot:wow-pre-release BankLedger` again.

Blockers: 12 passed / 3 blocking / 2 owed / 1 n/a / 0 not evaluated. Warnings raised: 4.
