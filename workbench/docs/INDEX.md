# Documentation Router

Read `core/OPERATING_PROTOCOL.md` for every substantive task, then load only the
references that match the work.

| Work | Required references |
| --- | --- |
| Any bug or behavior question | `core/EVIDENCE_MODEL.md`, `generated/DECOMPILATION.md` |
| Lua/UI/context menus | `domains/LUA_UI_INVENTORY.md`, generated Lua/event indexes |
| Crafting/building/fluids | `domains/CRAFT_BUILD_FLUIDS.md` |
| Multiplayer/network/save | `domains/MULTIPLAYER_PERSISTENCE.md` |
| Vehicles/towing/physics | `domains/VEHICLES_PHYSICS.md` |
| Java/ZombieBuddy | `zombiebuddy/INDEX.md`, `core/ZBSPEC_INTEGRATION.md`, `core/TEST_MATRIX.md` |
| Hosted/dedicated server control | `core/PROJECT_ZOMBOID_MCP.md`, `domains/MULTIPLAYER_PERSISTENCE.md` |
| Assets/maps/audio/localization | `domains/CONTENT_PIPELINES.md` |
| Existing mod | matching file under `mods/` plus legacy archive search |
| Install/publish/release | `core/RELEASE_PROTOCOL.md` |

Generated indexes live under `generated/`. Use the SQLite FTS index through
`pz-workbench.ps1 search -Query "..."` instead of relying on memory.

The optional `project-zomboid-game-testing` skill is described in
`core/COMPUTER_USE_TESTING_SKILL_PLAN.md`. It is bundled but never implicit:
game control requires the user's explicit approval for the current test and is
not suitable for workflows needing continuous visual feedback. The optional
server MCP is documented in `core/PROJECT_ZOMBOID_MCP.md`.
