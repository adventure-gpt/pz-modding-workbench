# ZBSpec Integration and Capability Boundary

ZBSpec is the preferred future in-game BDD layer because it executes Lua in a
real Project Zomboid runtime. It does not replace clean main-menu boot tests,
two-process multiplayer tests, persistence reloads, or vehicle physics tests.

## Exact Current Status

- Pinned upstream is recorded in `docs/upstream/UPSTREAM_MANIFEST.json`.
- Ruby 3.4 and the pinned bundle are installed locally.
- `pz-workbench.ps1 zbspec-audit` runs the upstream framework audit and records
  its result under ignored local state.
- The pinned upstream `GameLauncher` still raises `TBD` for Windows launch.
  Several upstream RSpec cases are also macOS-specific. Therefore a Windows
  Project Zomboid run must not be reported as ZBSpec coverage yet.
- Existing disposable real-client and dedicated-server smoke scripts remain the
  authoritative automated runtime path on this machine.

## Promotion Rule

When upstream implements a Windows launcher, the audit should change state and
force review. Before adopting it:

1. Pin and record the tested commit.
2. Run an empty disposable B42.19 profile first so `reset-mods-42_00.txt` exists.
3. Run the workbench runtime spec in SP, hosted server/client, and dedicated
   server modes.
4. Confirm no live save, server profile, or installed mod tree is reused.
5. Add each mod's behavioral specs and test command to its profile.

## Spec Design

Specs must assert exact runtime surfaces, not reimplement behavior in mocks.
Keep client, server, and shared specs separate. Every reported regression should
become the smallest test that would have caught it: boot/load order, API shape,
transport, authority, persistence, UI composition, or physics.
