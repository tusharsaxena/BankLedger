# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing visible. The four moved majors are carried in the payload but Bank Ledger
draws none of them, and every new setting defaults to the old literal.

**Class B (host change), deferred:** v1.142.0 adds player settings to four library surfaces:

- the call-out's opacity, tag line scale and fade-out duration (Callout 9, CalloutSettings 8);
- the waypoint arrow's opacity (WaypointArrow 6, WaypointArrowSettings 4);
- the toast's opacity and sound channel (Toast 6);
- the feed's opacity (Feed 6).

Bank Ledger uses none of these surfaces (01_DELTA.md 3e), so none is adoptable today. They are listed here and deferred
to the addon's next settings coverage pass (`/dev-copilot:wow-settings-coverage`): if a later change brings in one of
these surfaces, that pass picks up its settings with it. By this run's instruction, nothing is adopted and no GitHub
issue is filed.

**Class C:** none. The release adds no major.
