# Optional Interactive Game-Testing Skill

## Status

Implemented on 2026-07-26 as `project-zomboid-game-testing`. It is bundled with
the workbench and referenced by `project-zomboid-modding`, but its agent policy
disables implicit invocation. The skill must not launch, focus, click, type
into, or screenshot the game until the user explicitly approves game control
for the current test.

This document preserves the observations, unresolved verification work, and
design rationale behind the skill. It is not a mandatory test gate.

## Intended Scope

The optional skill should be able to:

- Launch and control Project Zomboid through the Windows Computer Use plugin.
- Start disposable single-player and multiplayer test worlds.
- Use debug/admin facilities to keep setup safe and deterministic.
- Capture visual evidence from the actual game framebuffer.
- Perform mod-specific interaction checklists without replacing static,
  transformer, hosted-server, dedicated-server, save/reload, or log tests.

## Current Runtime Observations

These observations were made on Project Zomboid Build 42.19 with ZombieBuddy
2.3.2 on 2026-07-26:

- The game was already configured borderless (`borderless=true`,
  `fullScreen=false`), but Windows Graphics Capture still returned old
  Java/OpenGL frames after the ZombieBuddy approval dialog and during world
  loading.
- An Alt-Tab focus cycle refreshed Windows capture once, but repeated focus
  cycling is not a reliable primary workflow.
- Pressing `F12` through Computer Use produced fresh Steam framebuffer images
  under the Steam app `108600` screenshot directory. Those images correctly
  showed menu, loading, and in-world states when Windows capture did not.
- Computer Use remained useful for window-relative mouse and keyboard input
  even while its screenshot channel was stale.
- Instantaneous `press_key` taps did not visibly walk the character. A sequence
  of direction taps must never be reported as movement without fresh visual or
  coordinate evidence of displacement.
- Exact local Build 42.19 Lua confirms a client capability gate for the debug
  context menu and an `Add Zombie` option under its Zombies submenu. That option
  sends a one-zombie `/createhorde2` server command at the player. Because the
  nested hover path and authority still require runtime proof, the skill treats
  this as an optional fixture rather than a default step.

The future skill should discover the active Steam `108600` screenshot directory
instead of assuming a hard-coded userdata number. Every authoritative image
must be the newest file created after the requested `F12` action, with its
timestamp checked.

## Single-Player Setup

### User requirement

Start disposable single-player test worlds in debug mode by default. The user
reports that this begins single-player testing in God mode, preventing zombies
from killing the tester during setup.

### Verification gate

Before the future skill treats that behavior as guaranteed, confirm it on the
exact game build and record evidence that:

- The process actually started with the intended debug option.
- The player is in God mode before hazardous testing begins.
- Debug or God mode does not invalidate the behavior being tested.

Debug/God mode is a setup aid, not proof of ordinary-player behavior. Tests
affected by damage, infection, death, targeting, survival state, or normal
permissions need an additional representative pass without the relevant debug
advantage.

## Multiplayer Setup

### User requirement

The user reports that multiplayer debug mode does not automatically grant the
player the required admin capabilities. The intended command shape is:

```text
/setaccesslevel "<exact username>" admin
```

```text
/setaccesslevel "<exact connected-player username>" admin
```

Never lowercase, title-case, trim, or otherwise normalize a username. Obtain
the canonical connected-player/server username before issuing the command and
preserve its exact casing.

### Unverified casing hazard

The user reports a possible failure mode where using the wrong capitalization
creates or mutates the wrong identity and may prevent the canonical account from
later receiving admin access. The user explicitly marked this mechanism as
uncertain.

Treat it as a high-cost hypothesis:

- Do not experiment with wrong-case variants on a valued profile or server.
- Verify exact Build 42.19 command parsing, player lookup, and database effects
  in a disposable server/profile before automating the command.
- Require positive confirmation of the resulting access level. Command
  submission alone is not success.
- Record a recovery procedure before running any casing experiment.

## Zombie-Presence Decision

Starting a multiplayer test world with zombies disabled can create a safe window
for joining, setting access level, and arranging fixtures. It is permitted only
after a dependency audit shows that zombies are outside the test surface.

Before disabling zombies, check whether the mod directly or indirectly depends
on:

- Zombie targeting, pathfinding, collision, attacks, damage, or death.
- Thumping or destroying player-built objects.
- Items, notes, clothing, IDs, or other content spawning on zombies or corpses.
- Zombie inventories, outfits, zones, distributions, or corpse context.
- World population, respawn, migration, attraction, sounds, events, or hooks.
- Cleanup, persistence, networking, or authority behavior involving zombies.
- Any feature whose dependency is not obvious from its headline behavior.

Examples:

- A buildables mod may need zombies enabled to prove that a structure is
  thumpable and takes the intended damage.
- A world-content mod may need zombies enabled because its items can spawn in
  zombie or corpse inventories.

Use phased coverage when appropriate:

1. A safe setup/control pass with zombies disabled.
2. A representative pass with zombies enabled for every zombie-relevant
   behavior.

A no-zombie pass never substitutes for required zombie coverage. Conversely,
zombies should not be enabled merely by habit when they add danger and no
relevant evidence.

## Visual Interaction Protocol

The future skill should:

1. Use Computer Use for all Windows UI input.
2. Capture a fresh state before every coordinate action.
3. Reject a Windows capture that fails to advance or disagrees with the user's
   visible screen.
4. Use `F12` and the newest timestamped Steam framebuffer image as the
   authoritative visual channel during stale-capture periods.
5. Collect before, intermediate, and after evidence for movement or stateful
   interactions; an endpoint still alone does not prove a path.
6. Establish a supported sustained-key mechanism before claiming walking,
   driving, aiming, or any action requiring held input.
7. Inspect client, hosted-server, and dedicated-server logs after apparent
   success as well as failure.

## Workbench Integration

When implemented, reference the optional skill from
`project-zomboid-modding/references/testing.md` as an available real-runtime UI
driver. Keep these boundaries:

- The main workbench chooses required coverage from `TEST_MATRIX.md`.
- The optional skill drives only the interactive portions it can prove.
- It must use disposable profiles/worlds unless the user explicitly selects an
  existing save.
- It must not modify installed/live mod files while the game is running.
- It must label main-menu client, single-player, multiplayer client, hosted
  child server, and dedicated server evidence separately.
- It must never upgrade a visual impression or a submitted admin command into a
  pass without observable confirmation.

## Remaining Verification Work

- Confirm the exact debug launch route and single-player God-mode behavior on
  the current build.
- Confirm `/setaccesslevel` syntax, canonical username source, case matching,
  database mutation, and recovery behavior on disposable hosted and dedicated
  servers.
- Establish and test a sustained keyboard-input method compatible with the
  Computer Use approval/interruption model.
- Forward-test Steam screenshot discovery after a newly triggered F12 capture
  across more than one Steam userdata/library layout.
- Define disposable single-player, hosted multiplayer, dedicated-server, and
  two-client profiles with reproducible zombie settings.
- Design evidence bundles that pair framebuffer images, logs, timestamps, and
  mode/access-level assertions with each test step.
