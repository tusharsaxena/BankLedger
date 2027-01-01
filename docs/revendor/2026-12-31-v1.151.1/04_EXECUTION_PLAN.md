# Execution plan

One commit, because the suite is red on the payload alone (the stub parity case).

1. The case first, in `tests/test_profiles.lua`: a switch, a copy and a reset each drop all unsaved text before the skin and the
   panel redraw. Seen red on the new payload without the call (`skin,draw` three times).
2. `core/Database.lua`: the call at the head of `NS.OnProfileEvent`.
3. `settings/OptionsSetup.lua`: the three members on the library-absent stub.
4. `docs/profiles.md`, `docs/settings-panel.md` and `docs/skins.md`: the order of a profile event.
5. The provenance line, `docs/test-cases.md` and this bundle.
