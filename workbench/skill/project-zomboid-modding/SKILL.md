---
name: project-zomboid-modding
description: Use for any Project Zomboid mod, server, Workshop, ZombieBuddy, Lua, Java, Kahlua, item, recipe, crafting, building, inventory, vehicle, towing, animal, world, save, UI, tile, sprite, model, audio, localization, compatibility, debugging, testing, installation, or release task in the local author's environment. Enforces exact-build research, decompilation-backed API verification, multiplayer authority analysis, live-file safety, real-runtime testing, and mandatory turn retrospectives.
---

# Project Zomboid Mod Engineering

Use the bespoke workbench at `{{WORKBENCH_ROOT}}`.
The source repository, not Steam's downloaded cache, is authoritative.

## Mandatory Workflow

1. Run `pz-workbench.ps1 begin` before substantive work. If a turn is already
   open, read and continue that record rather than creating another.
2. Read `docs/core/OPERATING_PROTOCOL.md`, `docs/core/EVIDENCE_MODEL.md`, and the
   domain/mod references routed by `docs/INDEX.md`.
3. Inspect the generated environment document and search exact local sources
   with `pz-workbench.ps1 search` before relying on remembered APIs.
4. Separate observations, user constraints, hypotheses, and confirmed causes.
5. Trace the relevant vanilla path, existing mod hooks, runtime surfaces, and
   client/server authority before editing.
6. Select test coverage from `docs/core/TEST_MATRIX.md` before implementation.
7. Classify runtime checks by observability and control fit before launching.
   Automate deterministic/decisive checks; hand continuous-vision, timing,
   movement, physics, multiplayer coordination, and subjective checks to a
   human with exact steps.
8. Stop after one non-decisive UI automation approach. Never turn sparse
   screenshots into a repeated input loop or report unobserved behavior passed.
9. Keep installed/live files untouched while Project Zomboid is running unless
   the user explicitly requests installation at that moment.
10. Finish with the required retrospective fields. Convert recurring struggles
   into instructions, tools, tests, or release gates.

## Exact-Build Research

Evidence precedence is: exact runtime and bytecode/source, exact dependency
binary/source/docs, reproducible logs/tests, comparable local mods, current
documentation, user reports, then labeled inference.

Use generated decompilation catalogs and SQLite search. Confirm ambiguous CFR
output with `javap` and runtime behavior. Do not hide an unverified method behind
a nil guard and call that a fix.

## Runtime Model

Always classify main-menu client, single-player, multiplayer client, hosted
child server, and dedicated server separately. A hosting client loading
ZombieBuddy Java does not prove its server child exposes the same Java package.

For multiplayer mutations identify planner, requester, validator, executor,
owner, commit authority, and rollback authority. Test transport shape and save
persistence rather than assuming ordinary Lua table or item-ID behavior.

## Progressive References

- Read `references/routing.md` for domain selection and commands.
- Read `references/zombiebuddy.md` for Java patches, exposure, signing, and
  transformer verification.
- Read `references/testing.md` for risk gates and real-runtime coverage.
- When interactive play would close an evidence gap, offer the optional
  `$project-zomboid-game-testing` capability. Do not invoke it or control the
  game until the user explicitly confirms game control for that test.
- Never save ZombieBuddy approval decisions to disk in disposable profiles.
- Read `references/release.md` for installation, Workshop, versioning, and
  rollback policy.

Detailed, generated, and per-mod knowledge remains in the workbench so it can be
updated independently without bloating this always-loaded skill.
