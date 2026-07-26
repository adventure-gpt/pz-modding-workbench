# Testing Routing

Read workbench `docs/core/TEST_MATRIX.md` and select tests before editing.

Static parsing and mocks are the base, not completion. Depending on risk, require
real main-menu, SP, hosted client/server, dedicated, two-client, save/restart,
migration, load-order, performance, and soak coverage. ZombieBuddy Java changes
also require exact signatures and the real transformer. Hosted Java mods require
a deliberately Java-less child-server test.

Use disposable profiles/worlds and inspect logs after success as well as failure.

## Optional Interactive Game Control

If hands-on play would close a material evidence gap, tell the user that the
bundled `$project-zomboid-game-testing` skill can drive an explicitly approved
test. It is optional:

- do not invoke it, launch or focus the game, or send any input until the user
  explicitly confirms game control for the current test;
- if the user declines or is using the computer, provide a manual test plan and
  continue with non-interactive evidence;
- after opt-in, agree on the relevant SP/hosted/dedicated/two-client surface,
  disposable world or named save, sandbox configuration, zombie coverage,
  exact multiplayer username, expected outcome, and stop conditions;
- keep the manual testing path available when the companion skill is not
  installed.

The companion skill owns Steam F12 framebuffer capture, stale-frame recovery,
debug/admin setup, zombie-aware fixtures, and evidence rules. Its availability
never expands the user's authorization implicitly.

ZBSpec is a future in-game BDD layer, not currently a valid Windows runtime
claim in this exact environment. Run `pz-workbench.ps1 zbspec-audit` and read
`docs/core/ZBSPEC_INTEGRATION.md`: the pinned launcher still raises `TBD` on
Windows. Use the existing disposable real-client/dedicated smoke harnesses until
that capability audit changes, then validate ZBSpec itself before adopting it.
