# PZ Modding Workbench

PZ Modding Workbench is a local Codex engineering environment for Project
Zomboid mod authors. It is intentionally project-agnostic: Lua-only content,
ZombieBuddy Java, multiplayer systems, UI, vehicles, maps, recipes, audio,
localization, server tooling, and Workshop releases all use the same
evidence-first workflow.

The public download is a portable ZIP. It includes the workbench, portable
search and Python runtimes, CFR, a curated documentation set, exact-build
catalog generators, test/release protocols, the core Codex engineering skill,
and an optional interactive game-testing skill. Codex performs the installation
so it can discover and tailor the setup to the author's real game, Steam
libraries, source repositories, servers, dependencies, and existing
instructions.

## Install With Codex

1. Download `PZ-Modding-Workbench-1.3.0.zip` from the latest release.
2. Extract it to a permanent folder.
3. Open that folder in Codex and paste the prompt from `START-HERE.txt`.
4. Review the paths and profiles Codex reports, then restart Codex if requested.

The bundled prompt is short:

```text
Set up and tailor this PZ Modding Workbench for my machine. Read AGENT-SETUP.md first, inspect my actual Project Zomboid, Steam, mod-source, server, ZombieBuddy, and Codex environment, and preserve all existing projects and instructions. Install the bundled Project Zomboid skills, configure the local workbench, add useful machine-specific mod and server profiles, build its private search index, run its validation, and report exactly what you changed and anything you could not verify. Do not modify live game or server files. Do not control the game unless I explicitly approve an interactive test.
```

[`AGENT-SETUP.md`](AGENT-SETUP.md) defines the complete safety, discovery,
configuration, validation, and reporting contract behind that prompt.

## What Agent Setup Changes

- Generates a machine-local `workbench/config/workbench.json` from discovered
  and confirmed paths.
- Installs `project-zomboid-modding` and the optional
  `project-zomboid-game-testing` companion under the user's Codex Home. Existing
  copies are backed up before replacement.
- Preserves an existing source-workspace `AGENTS.md` and adds one idempotent
  managed block between `PZWB:BEGIN` and `PZWB:END` markers.
- Creates useful mod/server profiles only for projects whose identity and source
  ownership can be established.
- Builds a private SQLite FTS index over the bundled documentation, exact game
  build, and selected source workspace.

To remove only the managed integration, have Codex run
`workbench/install/Remove-PZWorkbenchIntegration.ps1`. Deleting the extracted
folder is a separate, explicit action; neither operation deletes mod sources or
unrelated instructions.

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
pz-workbench.ps1 finish `
  -Outcome "Implemented and verified exact-pair detach" `
  -AssumptionWrong "Initial ownership assumption was client-only" `
  -Evidence "Static tests; disposable client; hosted-server matrix" `
  -Feedback "Authoritative topology must persist on the server" `
  -Missing "Dedicated-server soak time was unavailable" `
  -Regression "Added ownership and restart coverage" `
  -Uncertainty "Long-chain physics still needs field testing"
```

`begin` and `finish` create durable task records and retrospectives. Search and
contract commands prefer the exact local game build over remembered APIs.

## Documentation

The ZIP includes:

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
- an optional interactive driver for explicitly approved SP/MP tests, fresh
  Steam framebuffer capture, debug/admin setup, and zombie-aware fixtures. It
  cannot invoke implicitly and always has a manual-test fallback.
- an optional Project Zomboid server MCP for status, logs, RCON, players, and
  configuration. It is restricted to disposable profiles by default and does
  not replace UI or gameplay testing.

Start at [`workbench/docs/INDEX.md`](workbench/docs/INDEX.md) and
[`workbench/README.md`](workbench/README.md).

## Repository Layout

```text
workbench/      Portable payload, skill, tools, docs, schemas, and profiles
packaging/      ZIP build, payload audit, and extracted-package smoke tests
src/            React website and tests
public/         Site icon and security headers
release/        Generated ZIP and checksum (not committed)
```

## Build And Test

Requirements for contributors are Node.js, PowerShell 5.1+, and a local Project
Zomboid installation for exact-build package smoke tests.

```powershell
npm install --legacy-peer-deps
npm run lint
npm test
npm run build
npm run pages:dev

powershell -NoProfile -ExecutionPolicy Bypass -File packaging/test-payload.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File packaging/build-package.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File packaging/test-package.ps1
```

The payload test parses every PowerShell and Python file, audits bundled tools,
checks for machine-specific or private data, and verifies idempotent integration.
The package test extracts the public ZIP into a disposable directory, performs
the same configuration an agent invokes, runs workbench health checks, removes
the managed integration, and verifies the checksum.

## Website

The website is a static Vite/React download page hosted on Cloudflare Pages. It
has no authentication, service worker, Pages Functions, D1 database, or
server-side state. The ZIP is distributed directly as a versioned GitHub release
asset, and its checksum is embedded in the static page at build time.

## License

MIT. Project Zomboid is owned by The Indie Stone. This independent community
project is not affiliated with or endorsed by The Indie Stone.
