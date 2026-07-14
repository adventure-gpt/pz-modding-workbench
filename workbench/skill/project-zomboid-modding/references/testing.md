# Testing Routing

Read workbench `docs/core/TEST_MATRIX.md` and select tests before editing.

Static parsing and mocks are the base, not completion. Depending on risk, require
real main-menu, SP, hosted client/server, dedicated, two-client, save/restart,
migration, load-order, performance, and soak coverage. ZombieBuddy Java changes
also require exact signatures and the real transformer. Hosted Java mods require
a deliberately Java-less child-server test.

Use disposable profiles/worlds and inspect logs after success as well as failure.

ZBSpec is a future in-game BDD layer, not currently a valid Windows runtime
claim in this exact environment. Run `pz-workbench.ps1 zbspec-audit` and read
`docs/core/ZBSPEC_INTEGRATION.md`: the pinned launcher still raises `TBD` on
Windows. Use the existing disposable real-client/dedicated smoke harnesses until
that capability audit changes, then validate ZBSpec itself before adopting it.
