---
name: project-zomboid-game-testing
description: Run explicitly approved, interactive Project Zomboid mod tests through Windows game control. Use only after the user opts in to game control and a test profile has been agreed. Covers single-player debug sessions, hosted or dedicated multiplayer authority setup, Steam F12 framebuffer capture, zombie-aware sandbox choices, debug fixtures, evidence collection, and honest reporting of observed behavior.
---

# Project Zomboid Game Testing

This is the optional interactive-testing companion to
`$project-zomboid-modding`. It controls the real game only when that closes an
evidence gap and the user has explicitly approved game control for the current
test.

## Authorization Gate

Do not launch, focus, click, type into, screenshot, or otherwise control Project
Zomboid merely because this skill is available, installed, or mentioned.

1. Offer interactive testing as an optional capability.
2. Obtain an explicit confirmation that game control may be used now.
3. If the user says they are using the computer, playing another game, or asks
   not to use Computer Use, stop before invoking it. A later test requires a
   fresh, explicit approval.
4. Never treat approval to inspect or edit mod files as approval to control the
   game.

If approval is absent or withdrawn, provide a manual test plan and continue with
non-interactive evidence instead.

## Required Workbench Context

Use this skill together with `$project-zomboid-modding`; the engineering
workbench remains authoritative.

- Continue the current `pz-workbench.ps1 begin` turn, or begin one if none is
  open.
- Read `docs/core/TEST_MATRIX.md` and select the runtime surfaces needed to
  answer the actual mod question.
- Verify the installed build, mod files, dependencies, and relevant vanilla
  paths before deciding how to exercise the game.
- Do not edit live or installed mod files while Project Zomboid is running
  unless the user explicitly requests that exact live-file action.

## Agree on a Test Profile

After opt-in, ask only the unanswered questions that materially affect safety or
coverage. Record the answers and state any low-risk assumptions:

- Which surfaces matter: single-player, hosted multiplayer, dedicated server,
  two-client multiplayer, or a targeted combination?
- May a disposable world and character be created, or must a named save,
  server, preset, or configuration be used?
- What mod behavior and failure condition are being tested?
- Does the feature need zombies, corpses, migration, loot, thumping, AI, noise,
  or zombie-carried distributions?
- For multiplayer, which exact Steam username must receive admin access?
- What should stop the run immediately: unexpected dialogs, a valued save,
  another foreground application, destructive world changes, or an unverified
  command?

Read [runtime-profiles.md](references/runtime-profiles.md) before choosing
debug/admin and zombie settings.

## Execute Through Observable Checkpoints

1. State the selected runtime surface, save/world, sandbox choices, mods, and
   expected outcome.
2. Invoke `$computer-use` only after the authorization gate passes.
3. Work in short checkpoints: perform one meaningful action, capture a fresh
   frame or log result, and confirm the state before continuing.
4. Treat Steam F12 screenshots as the preferred Project Zomboid framebuffer
   evidence when ordinary Windows capture is stale. Read
   [visual-control.md](references/visual-control.md) and use
   `scripts/Get-PZSteamScreenshot.ps1` to locate the new file.
5. Use debug fixtures, including a context-menu zombie spawn, only when the
   test profile calls for them and the exact runtime grants the required
   capability.
6. Inspect logs after successful paths as well as failures.

Pause if the visible state conflicts with the planned checkpoint, if a fresh
Steam frame cannot be obtained, or if focus may belong to another application.
Ask the user only when the safe next action cannot be established from current
evidence.

## Evidence and Claims

Report only what the run proves.

- A key tap is not proof of movement; require before/after visual state, player
  coordinates, or another observable result.
- A final still cannot prove a continuous gesture such as walking in a circle.
  Use sustained-input capability plus intermediate observations, or report that
  the gesture was not verified.
- A hosting client loading a Java class does not prove the hosted child server
  loaded it.
- A no-zombie setup pass does not cover zombie-dependent behavior.
- A stale window capture is not evidence of the current game state.

End with the runtime surfaces tested, exact configuration, observed results,
logs or screenshots used, untested surfaces, and remaining risks. Complete the
workbench retrospective.
