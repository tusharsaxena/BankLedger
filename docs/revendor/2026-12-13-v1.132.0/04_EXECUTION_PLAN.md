# 04 Execution plan

One adopted candidate, one commit (after the re-vendor commit).

**Sim 9 sample "you" (LibKa0s#138).**
- Tests first, red before the code: `tests/test_sim_world.lua` (main is `Sampleself` / `Sampleself Mockmirror` with the real class, key `Sampleself-Samplerealm` / `Sampleself Mockmirror`), `tests/test_sim_e2e.lua` (every scenario's main rows keyed to `Sim.SampleYou(NS.SAMPLE_CLIENT).fullName`; a new case runs the bank and guild scenarios under `T.assertNoRealName`, noting every row, session-window entry and debug line), `tests/test_sessionwindow.lua` (the preview's rows are the sample "you" with the real class, under the guard), `tests/test_sample_characters.lua` (`NS.SampleYouAs` is the library row plus the given class; nil without the library; test mode's ledger under the guard).
- Code: `core/SimSetup.lua` `NS.SampleYouAs(classFile)`; `modules/SimWorld.lua` `buildChars` reads only the real class live and names main from the sample "you" (class token without the library); `modules/SessionWindow.lua` `previewChar`.
- Proof: the guard's sentinel reached the simulated rows and the preview rows before the change (red, recorded in the commit) and reaches nothing after it; Retail and WoW Forever suites green, luacheck 0/0.
- Docs: `docs/module-map.md` (SimSetup, SimWorld rows), smoke SESS-21 and SIM-19, `docs/test-cases.md` regenerated. LibKa0s#135 BL-LG-1 rides in the same commit.
