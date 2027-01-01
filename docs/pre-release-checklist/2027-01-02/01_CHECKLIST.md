# BankLedger: release checklist, 2027-01-02

HEAD 15be97d7 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 154d649b^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 15be97d7 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:51 v1.152.0 = newest tag v1.152.0 (`git ls-remote`). The byte-identity test passed in the gate at 625e10b (B4) |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: All three places present; both quirks stamps v2.154.0 = current v2.154.0 |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (154d649b, the same tree as HEAD): Total: 0 warnings / 0 errors in 147 files; 2087 passed, 0 failed, 4 skipped, 2091 total (4 shards); 2065 passed, 0 failed, 26 skipped, 2091 total (4 shards). The battery docs/automated-tests/20270101-031041 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: BankLedger.toc:1 `120107, 16001`, the shape for Retail and Forever; Retail 120107 = `retail=120107`, passed by the chain (worked out by the command, no owner confirmation on file); Forever 16001 = clients.md:18; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, expected and stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md REL-LOAD-1, :2805 `Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)`; both on or after the tag's date, 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 23 checks new since the tag are cleared, 17 of them on the owner's word of 2027-01-01 (list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/BankLedger --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | pass | carried from the ready record of 2027-01-02: NS.SCHEMA_VERSION 8 at the tag, 9 at HEAD (core/Namespace.lua:13). tests/test_profiles_migrations.lua:465 seeds a store stamped 8 holding `settings.retentionDays`, runs the migrations and asserts the stored value; its four `Migrate v9` cases passed on both clients in the gate at 625e10b |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | carried from the ready record of 2027-01-02: The addon holds the performance-§12 exemption (docs/ARCHITECTURE.md:536) and its trigger has not fired: the diff of core/, modules/, settings/ and libs/ since the tag adds no OnUpdate, ticker or event registration. The scripts it adds are clicks, hovers and edit-box handlers |
| releasing-§2.B12 | Version named everywhere | pass | `BankLedger.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:7` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 4 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 15be97d7: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-031041/ANALYSIS.md, *Preview and simulation data*: Deferred, for one P2 the owner left (SIM:2026-12-09:TS-8). docs/test-sim/2026-12-31-3/03_FIX_LIST.md has no P1; `holds --step sim` prints `holds` |
| releasing-§2.B16 | README passes its check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 235 lines, Usage 1246 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation, Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31 (standard v2.154.0): 0 High, 0 Medium, 2 Low, both closed since: BL-45 by 2077511 (read at docs/testing.md:420), BL-63 by a11278f (read at modules/SessionWindow.lua:32 and modules/Export.lua:289) |
| releasing-§2.B18 | The log can explain a bug, no unsafe line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-3 covers the tree (`holds`), status closed, no blocking row open |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 26 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: 0 medium and 0 low bugs; 1 enhancement, #1 Capture store-to-store transfers (bank → warband tab) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: Newest commit under media/screenshots/ 2026-12-27. Visible changes since: 3ee9fe0 (a new Insights chart), 4ca7550 (a Window tab row), 43de216 (a marker on sample exports), 56bc286 and 1241f8e (three Interface rows), 07b584e (chart dates), a11278f (window titles). Showcase: captured at 9136e7d (2026-12-12), 57 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists against the current build | n/a | carried from the ready record of 2027-01-02: No docs/validate-seeds.md, so no seed contract |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: None: both Low rows of the newest audit are closed (B17) |
| releasing-§2.W7 | Noisy debug output and small gaps | warn | carried from the ready record of 2027-01-02: 2 rows left, neither blocking (list below). Lines, Retail and Forever: normal session 90 and 78, steady state 2 and 1, report 131 and 136 |

## B13: the files changed since the ready record

- `BankLedger.toc`
- `README.md`
- `core/Database.lua`
- `core/Namespace.lua`
