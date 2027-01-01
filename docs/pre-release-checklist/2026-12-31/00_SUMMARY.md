# BankLedger: release checklist, 2026-12-31

- Moment: check
- Standard: v2.153.1 (sibling checkout, clean, its HEAD 2a41941 = `git ls-remote origin master`)
- HEAD: 7d61242 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 24 commits since (plus 12 merges).
- The chain started on 2026-12-30; this step ran after midnight, so the folder carries the 31st.

Verdict: blocked by B4, B7, B8, B13, B15, B16, B18, and by 27 open questions that change files (2 of them block the release on their own)

Proposed version: 2.3.0 (minor); the owner confirms it

Next: releasing-§4 step 2: the owner answers the open questions and runs the four smoke rows, then `/dev-copilot:wow-pre-release BankLedger` again

Blockers: 8 passed / 7 blocking / 2 owed / 1 n/a / 0 not evaluated. Warnings raised: 5.
