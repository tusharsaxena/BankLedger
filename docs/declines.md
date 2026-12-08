# Adoption declines

What this addon was offered and declined to take, and why: library surfaces from LibKa0s, plus two
scope and process proposals the same issue sweep closed. One row per decline. This page exists so a
reader can review the whole set in one place without opening each GitHub issue.

None of these is a deviation from the standard. A decline that departs from a rule of the standard is
a row in `ARCHITECTURE.md` → `## Documented deviations`, and only there. Two such rows exist, and
both are linked under *Declines ratified elsewhere* below.

From the 2026-12-08 collection sweep on, a decline is recorded **here** and is never filed as a
GitHub issue (the owner's direction for that sweep). The rows sourced to an issue predate that
direction. Each issue is closed `state:will-not-do` and holds the full argument. Reopening a row needs
new evidence that its reasoning no longer holds, which is what its re-check column describes.

## Register

| Surface (major, member, tag) | Decided | Why declined | Source | Re-check |
|---|---|---|---|---|
| A `CURRENCY` ledger entry kind (scope, not a library surface) | 2026-07-31 | Currencies are permanently out of scope. The reserved `Kind.CURRENCY` member, its label, the ARCHITECTURE field note and the README FAQ answer were removed so nothing implies the feature is coming. | [#4](https://github.com/tusharsaxena/BankLedger/issues/4) (ledger row `DOC-02`) | An owner decision to bring currencies into scope |
| `LibKa0s-Debug-1.0` `D:ConsoleCheckbox()` (tag not recorded; decided in the 2026-08-01 adoption sweep) | 2026-08-01 | Its label matches this addon's but its tooltip does not, so adopting it rewrites a player-visible string nobody asked to change. It also bypasses the `state.debugConsole` schema row (`sessionOnly = true`), which is what makes the checkbox visible to `/bl list`, `/bl get` and the panel's Defaults button. The schema row stays. | [#6](https://github.com/tusharsaxena/BankLedger/issues/6) (ledger row `LIBKA0S-08`) | The library's checkbox learns to bind to a host schema row |
| `LibKa0s-Slash-1.0` `/bl list` grouping: port the host's `LIST_GROUP_ORDER` constant across (tag not recorded) | 2026-08-01 | Deleted rather than ported. The constant was itself the F-007 defect: it named a group that no longer existed and omitted `Master Controls`, so it was inert. The library groups in `allRows()` declaration order, which is the panel's order, so there is no second list to rot. | [#7](https://github.com/tusharsaxena/BankLedger/issues/7) (ledger row `LIBKA0S-14`) | None: the library has no equivalent and needs none |
| An upstream change to the standard or to `LibKa0s-Options-1.0` over the panel-refresh write seam (tag not recorded) | 2026-08-01 | No gap upstream. options-ui already states the rule (a slash `set` and a panel write take the single write seam, which owns the refresh), and the library's Options and Slash descriptors already ship and document the mechanism. This addon was not conforming, and it was fixed here. | [#8](https://github.com/tusharsaxena/BankLedger/issues/8) (ledger row `LIBKA0S-16`) | Evidence that the standard or the library text is actually ambiguous |
| `LibKa0s-Options-1.0` `RestoreAllDefaults`, `InlineButtonPair`, and the internal `runRefreshers` loop (tag not recorded) | 2026-08-01 | (1) This addon's global reset also clears the filter lists and the saved ledger view, which are not schema rows, and it is one implementation shared with `/bl resetall`. (2) `InlineButtonPair` lays out two action buttons. Here the partner is a schema slider, which is the library's `pairWith`. (3) The library's refresher loop does not report a failing refresher. That loss of diagnosability is accepted rather than forking the loop into a host copy (anti-pattern #47). | [#10](https://github.com/tusharsaxena/BankLedger/issues/10) (ledger row `LIBKA0S-22`) | `RestoreAllDefaults` gains a host hook for non-schema state, or the refresher loop starts reporting failures |
| Withdrawing the ratified `performance-§12` exemption (process, not a library surface) | 2026-09-08 | The exemption page's citations had drifted. The argument had not, and it was re-checked against the source and still held. The citations were repaired (`M4-24` of the 2026-09-07 remediation plan) and nothing else changed. | [#15](https://github.com/tusharsaxena/BankLedger/issues/15) (that plan's `M5-07`) | A re-run of `docs/performance.md`'s own sweep that contradicts the argument: an event or timer on a hot path that criterion (a) cannot absorb |
| `LibKa0s-Compat-1.0` (Compat minor 1, LibKa0s v1.55.0) in place of `core/Compat.lua` members | 2026-09-23 | A structural misfit. The major carries the secret seam and six spell and specialization readers. None of this addon's Compat members (guild name, money, store money, the container and guild-bank readers, the item resolver) is among them, and no call site would reach a member of the major. The major's own design spec says so. | [#20](https://github.com/tusharsaxena/BankLedger/issues/20) (`docs/revendor/2026-09-23-v1.55.0/03_DECISIONS.md`, C3) | The first spell, specialization or secret-value reader this addon needs, or a Compat minor that adds a container, guild-bank or money reader |

## Declines ratified elsewhere

Two declines depart from a rule of the standard. Each is therefore a `## Documented deviations` row in
`ARCHITECTURE.md`, which is the only place a deviation is ratified, and is not repeated here:

- `LibKa0s-Perf-1.0` and the performance harness: the `performance-§12` row, argued in
  [#9](https://github.com/tusharsaxena/BankLedger/issues/9).
- `LibKa0s-Core-1.0` window chrome (`MakeCloseButton`): the `standalone-windows` row, argued in
  [#5](https://github.com/tusharsaxena/BankLedger/issues/5).
