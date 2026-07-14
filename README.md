# PZ Modding Workbench

PZ Modding Workbench is a local Codex engineering environment for Project
Zomboid mod authors. It is intentionally project-agnostic: Lua-only content,
ZombieBuddy Java, multiplayer systems, UI, vehicles, maps, recipes, audio,
localization, server tooling, and Workshop releases all use the same
evidence-first workflow.

The public download is one Windows installer. It includes the workbench,
portable search and Python runtimes, CFR, a large curated documentation set,
exact-build catalog generators, test/release protocols, and a Codex skill.

## Install

1. Download `PZ-Modding-Workbench-Setup-1.0.0.exe` from the latest release.
2. Run the installer and confirm the detected mod source workspace, Project
   Zomboid game folder, and Codex Home.
3. Restart Codex so the `project-zomboid-modding` skill is discovered.
4. Run `pz-workbench.ps1 doctor` from the installed workbench if a path changes.

The installer is per-user and does not require administrator access. It is not
currently code-signed, so Windows SmartScreen may show an unrecognized-app
warning. Verify the published SHA-256 checksum before running it.

## What It Changes

- Installs under `%LOCALAPPDATA%\Programs\PZModdingWorkbench` by default.
- Generates a machine-local `config/workbench.json` from the paths selected in
  the wizard.
- Installs the `project-zomboid-modding` Codex skill under the selected Codex
  Home. An existing skill is backed up before replacement.
- Preserves an existing workspace `AGENTS.md` and adds one idempotent managed
  block between `PZWB:BEGIN` and `PZWB:END` markers.
- Builds a private SQLite FTS index over the installed documentation, game
  build, and selected source workspace.

Uninstall removes only the managed skill and managed `AGENTS.md` block. It does
not delete mod sources or unrelated instructions.

## Privacy

Game files, source code, logs, diagnostics, decompilation, fingerprints, task
records, and the search database remain on the author's PC. The website is a
static download and documentation page. It has no accounts, database, API, or
application telemetry.

## Core Workflow

```powershell
pz-workbench.ps1 doctor
pz-workbench.ps1 begin -Task "Fix hosted-server desync" -Mod MyMod
pz-workbench.ps1 search -Query "sendClientCommand vehicle"
pz-workbench.ps1 contract -ClassName zombie.vehicles.BaseVehicle
pz-workbench.ps1 diagnostics -Mod MyMod
pz-workbench.ps1 test-mod -Mod MyMod
pz-workbench.ps1 release-check -Mod MyMod
pz-workbench.ps1 finish -Summary "Implemented and verified exact-pair detach" `
  -Evidence "Static tests; disposable client; hosted-server matrix" `
  -Failures "Initial ownership assumption was client-only" `
  -Lessons "Authoritative topology must persist on the server" `
  -FollowUps "Run dedicated-server soak before Workshop upload"
```

`begin` and `finish` create durable task records and retrospectives. Search and
contract commands prefer the exact local game build over remembered APIs.

## Documentation

The installer includes:

- core protocols for research, evidence, testing, releases, servers, and
  continuous improvement;
- domain playbooks for crafting, building, inventories, fluids, UI, vehicles,
  physics, persistence, content, and localization;
- generated Build 42 catalogs for Lua symbols, events, script definitions,
  Java packages, class signatures, and runtime surfaces;
- optional ZombieBuddy architecture, transformation, exposure, signing, and
  test references;
- profiles and schemas for defining each mod's identities, runtimes, authority,
  Java policy, commands, release rules, and rollback points.

Start at [`workbench/docs/INDEX.md`](workbench/docs/INDEX.md) and
[`workbench/README.md`](workbench/README.md).

## Repository Layout

```text
workbench/     Installer payload, skill, tools, docs, schemas, and profiles
installer/     Inno Setup definition plus payload and install smoke tests
src/           React website and tests
public/        Site icon and security headers
release/       Generated installer and checksum (not committed)
```

## Build And Test

Requirements for contributors are Node.js, PowerShell 5.1+, Inno Setup 6, and a
local Project Zomboid installation for exact-build installer smoke tests.

```powershell
npm install --legacy-peer-deps
npm run lint
npm test
npm run build
npm run pages:dev

powershell -NoProfile -ExecutionPolicy Bypass -File installer/test-payload.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File installer/build-installer.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File installer/test-installer.ps1
```

The payload test parses every PowerShell and Python file, audits bundled tools,
checks for machine-specific or private data, and verifies idempotent integration.
The installer test runs the compiled EXE silently in a disposable workspace,
executes an indexed search, uninstalls it, and verifies cleanup.

## Website

The website is a static Vite/React download page hosted on Cloudflare Pages.
It has no authentication, service worker, Pages Functions, D1 database, or
server-side state. The installer is distributed directly as a versioned GitHub
release asset, and its checksum is embedded in the static page at build time.

## License

MIT. Project Zomboid is owned by The Indie Stone. This independent community
project is not affiliated with or endorsed by The Indie Stone.
