-- Prose-gate waivers (localization-§5), per file AND per word, each with its reason.
-- Read by tests/_kit/test_prose.lua; nothing loads this file in the client.
return {
  waived = {
    -- `pending.cancelled` reads the kit timer handle's flag field (tests/_kit/mock_base.lua),
    -- which carries AceTimer's own spelling; renaming it is not this repo's English to correct.
    ["tests/test_sim_session.lua"] = { cancelled = true },
    -- The same flag, read by tests/sim_support.lua's time-ordered clock (S.advance).
    ["tests/sim_support.lua"] = { cancelled = true },
    -- The library's icon is `libs/LibKa0s/media/icons/minimise.tga`, cataloged as `minimise`: the
    -- CLAUDE.md `LibKa0s icons:` line must name the catalog key so the prune keeps the file, and the
    -- media suite lists it among the marks the library draws for this addon (the debug console's and,
    -- from MIN-BL, the windows' minimize mark; LibKa0s v1.133.0). The library's spelling, not ours.
    ["CLAUDE.md"] = { minimis = true },
    ["tests/test_mediasetup.lua"] = { minimis = true },
  },
}
