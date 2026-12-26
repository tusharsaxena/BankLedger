# BankLedger: pre-release check, 2026-12-26

- Standard: v2.142.0 (sibling checkout at origin master 10ff37b, clean; `curl` of STANDARDS.md byte-identical)
- HEAD: a544f87 on master (0 ahead, 0 behind origin/master after `git fetch`)
- Last tag: 2.1.0-release (2026-12-17), 50 commits since (plus 13 merges)
- Run as releasing-§4 step 7 (the re-run after the bump, the merge and push, and the CurseForge apply), with `interface=120107` (owner-confirmed) and `commit`. The bump a544f87 "Release 2.2.0" (the re-version from 2.1.1 on the owner's ruling) is on master and pushed; nothing is tagged. This record replaces the day's earlier record (c121bff, written for 2.1.1).

Verdict: ready

Proposed version: 2.2.0 (minor), the owner's ruling for every addon ("for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now", 2026-12-26), written by the bump a544f87 "Release 2.2.0". releasing-§3 read from the diffs alone gives patch 2.1.1; see 03_VERSION.md. The owner confirmed 2.2.0.

Next: releasing-§4 step 8: the `2.2.0-release` tag on master's head, on the owner's ask (owner ruling of 2026-12-26 in the release bundle: create it locally, do not push it); this record's commit is pushed on the owner's ask.

Blockers: 14 passed / 0 blocking / 0 owed / 2 n/a / 0 not evaluated. Warnings raised: 3.
