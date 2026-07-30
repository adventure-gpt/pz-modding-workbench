# Agent Setup Contract

This file is for the Codex agent configuring an extracted PZ Modding Workbench.
The human-facing prompt is intentionally short; this contract defines the full
installation behavior.

## Invariants

- Treat the extracted `workbench` directory as the payload root.
- Keep all configuration local to this machine.
- Preserve existing source projects, Codex skills, `AGENTS.md` content, server
  settings, game files, local mods, Workshop cache, and signing material.
- Never edit Steam Workshop cache as source and never copy private keys, tokens,
  logs, saves, or machine configuration into this package or a Git repository.
- If Project Zomboid or a server is running, do not modify live runtime files.
- Discover actual paths and APIs instead of relying on examples in the bundle.

## Discover The Machine

Inspect before configuring:

1. Codex Home from `CODEX_HOME` or the current Codex installation.
2. Project Zomboid installations across every Steam library and the exact game
   JAR/build fingerprint.
3. The user's Project Zomboid home, local mods, Workshop cache, server INI files,
   saves, logs, and likely authored source repositories.
4. Existing `AGENTS.md` files and any installed `project-zomboid-modding` or
   `project-zomboid-game-testing` skills.
5. ZombieBuddy, Java/JDK tools, Git, GitHub CLI, PowerShell, Python, ripgrep,
   asset tools, locally installed comparable mods, and existing Project
   Zomboid MCP registrations.
6. Mod and server projects that deserve reusable profiles. Do not create a
   profile from a guess when identity or source ownership is ambiguous.

Ask the user only when multiple plausible source workspaces or game installs
cannot be resolved safely from evidence.

## Configure

Run the bundled configuration script with explicit, resolved paths:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\workbench\install\Configure-PZWorkbench.ps1 `
  -WorkbenchRoot (Resolve-Path .\workbench) `
  -WorkspaceRoot "<AUTHORITATIVE MOD SOURCE ROOT>" `
  -GameRoot "<PROJECT ZOMBOID GAME ROOT>" `
  -CodexHome "<CODEX HOME>"
```

The script must preserve existing instructions, back up existing copies of both
bundled skills, add only the managed `PZWB` block to the selected workspace
`AGENTS.md`, write the machine-local `workbench/config/workbench.json`, install
the core and optional companion skills, and build the local index.

After the base configuration:

1. Create or refine profiles under `workbench/profiles/mods` and
   `workbench/profiles/servers` for confirmed projects on this machine. Use the
   schemas and examples; include real source/install/upload identities,
   runtimes, dependencies, test commands, release policy, and live-file safety.
2. Record durable machine-specific operating notes in the managed workspace
   block or local profiles, not in the generic bundled documentation.
3. Run `workbench\pz-workbench.ps1 doctor` and resolve failed required checks.
4. Run `fingerprint -Deep`, `document`, and `index` when their prerequisites are
   available. Decompile exact game or ZombieBuddy classes only into workbench
   cache/output, never into a public source repository.
5. Run at least one representative `search` query, confirm the installed core
   Codex skill contains the resolved workbench path rather than placeholders,
   and confirm the game-testing skill has `allow_implicit_invocation: false`.
6. Validate the bundled Project Zomboid MCP binary and scripts. Offer to
   initialize it only against a disposable profile under
   `%USERPROFILE%\Zomboid\PZWorkbenchAcceptance`; do not expose a live server or
   bypass the refusal guard without explicit user approval.
7. Confirm the installed testing guidance separates deterministic/boot/log
   automation from human-owned continuous movement, timing, physics,
   multiplayer coordination, and subjective checks.
8. Restart Codex if necessary for skill or MCP discovery.

## Report

Tell the user:

- the workbench root, source workspace, game root, Codex Home, and installed
  skill paths;
- which mod/server profiles were created or updated;
- which validation and indexing commands passed;
- any ambiguity, missing optional tool, stale dependency, or untested runtime;
- whether the optional Project Zomboid MCP was configured, validated, or left
  disabled, and which disposable profile it can access;
- how to remove the managed integration with
  `workbench\install\Remove-PZWorkbenchIntegration.ps1` without deleting the
  extracted documentation or the user's projects.
