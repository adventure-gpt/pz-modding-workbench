# PZ Modding Workbench

PZ Modding Workbench is a local research, testing, and release environment for
Project Zomboid mod authors using Codex on Windows. It is designed for any mod:
Lua-only, Java/ZombieBuddy, multiplayer, UI, vehicles, crafting, world content,
assets, localization, or server administration.

The public ZIP is configured by a Codex agent using the root-level
`AGENT-SETUP.md` contract. The agent installs the core Codex engineering skill
and its opt-in game-testing companion, preserves and extends an existing
workspace `AGENTS.md`, builds useful local profiles, and indexes the author's
exact game build and mod sources. The bundled documentation provides an
immediately useful Build 42 baseline while local generation keeps exact-build
evidence current.

## First Run

```powershell
.\pz-workbench.ps1 doctor
.\pz-workbench.ps1 fingerprint -Deep
.\pz-workbench.ps1 decompile -Target game
.\pz-workbench.ps1 document
.\pz-workbench.ps1 index
```

ZombieBuddy is optional. When installed, `decompile -Target all` and the
ZombieBuddy references add its exact JAR, transformer, exposure, and signing
surfaces to the same searchable evidence base.

Interactive game control is also optional. The
`project-zomboid-game-testing` skill cannot invoke implicitly and requires
explicit approval for each test. After opt-in it agrees on SP/MP surfaces,
world configuration, zombie coverage, authority, expected results, and stop
conditions before using the game. It must decline workflows that need more
continuous visual feedback or control than the available tool can provide.

The optional Project Zomboid MCP exposes hosted/dedicated server status, logs,
players, RCON, and configuration to Codex. Its initializer accepts only
disposable acceptance profiles by default. It complements source inspection
and UI testing; it cannot validate player-facing gameplay. See
`docs/core/PROJECT_ZOMBOID_MCP.md`.

## Core Commands

- `begin` / `finish`: mandatory task record and retrospective.
- `search`: full-text search across local mods, vanilla Lua/scripts, docs, and
  generated decompilation.
- `contract`: exact Java signature lookup through `javap`.
- `diagnostics`: copy logs and relevant server mod state into a dated bundle.
- `compatibility`: discover Mod IDs, dependencies, event hooks, wrappers, Java
  packages, and likely collision surfaces across the whole source workspace.
- `test-mod`: run commands declared by a mod profile.
- `release-check`: validate identity, Workshop metadata, profile policy, and
  unfinished work before publishing.

See `docs/INDEX.md` and `profiles/README.md` for the full operating model.
