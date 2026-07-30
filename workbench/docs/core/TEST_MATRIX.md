# Risk-Selected Test Matrix

| Change class | Minimum required coverage |
| --- | --- |
| Metadata/text/image | structure audit, artifact comparison |
| Item/recipe/script | script parse, clean single-player boot, recipe behavior |
| Client Lua/UI | Lua compile, main-menu boot, single-player interaction |
| Shared Lua | client boot, SP, hosted client/server, dedicated server |
| Network command | hosted two-process test, two-client or equivalent, rejection cases |
| Save/persistence | create, save, exit, reload, migration, missing-mod behavior |
| ZombieBuddy Java | Java compile, exact target signatures, real transformer, client boot |
| Hosted Java mod | client Java path plus deliberately Java-less child-server path |
| Vehicle/physics | SP physics, hosted authority, seat/control transfer, save/restart |
| High-frequency hook | idle and active profiling, soak, bounded diagnostics |
| Broad architecture rewrite | all applicable rows plus compatibility/load-order tests |

Mocks are useful only after their APIs are checked against exact classes. Passing
a mock does not replace a real Kahlua or Project Zomboid runtime test.

## Automation And Observation Fitness Gate

Classify each proposed runtime check before launching the game:

1. **Deterministic and headless**: compilation, exact API contracts, fixtures,
   network simulations, package audits, client/server boot markers, and log
   assertions belong to automation.
2. **Immediately observable**: a single menu opening, context option, or fixed
   state change may be automated only when one short interaction produces
   decisive evidence.
3. **Continuous-control or subjective**: movement, pathing, build cursors,
   repeated timed actions, towing and vehicle physics, driver transfer,
   multiplayer coordination, sound quality, and contextual writing quality
   belong to a human tester.

Sparse screenshots are not real-time vision. Do not infer a continuous workflow
from isolated frames. After one automation approach fails to produce decisive
evidence, stop. Record the unverified behavior and provide a step-by-step human
test with expected results and relevant log paths. Do not call it passed.

Starting a clean client, reaching the main menu, loading a disposable world up
to the engine's click-to-enter boundary, starting a dedicated server, waiting
for explicit fixture markers, and scanning logs remain valid automated checks.
ZombieBuddy approval choices in these environments must be ephemeral and must
not be saved to disk.

## Debug-Mode Test Hygiene

Debug mode can alter the same behavior a test is intended to prove. Before
accepting interactive evidence, record the exact cheat flags relevant to the
test.

- On Build 42.20, `-debug` enables `ISBuildMenu.cheat` by default. Disable
  `Debug Menu` -> `Main` -> `Cheats` -> `Build Cheat mode` before testing
  walking, ingredient validation, timed construction, cancellation, or repeat
  placement.
- Disable `Timed Action Instant` before testing action duration or lifecycle.
- Disable God, No Clip, and Fast Move when damage, collision, pathing, or
  interruption is relevant.
- The 42.20 `Cheats` panel does not apply checkbox edits until `Save` is
  pressed; `Close` discards them. Reopen the panel after saving to confirm the
  runtime state. In single player, Save also writes
  `<profile>/Lua/CheatPanel.ini`, so use a disposable profile and remove that
  file after the test unless persistence was explicitly requested.
- Teleportation and safe setup cheats may prepare a fixture. Clear any cheat
  that can affect the behavior under test before the representative
  interaction; safety-only God/Invisible may remain enabled when damage,
  targeting, and visibility are outside the test surface and their state is
  recorded.
- Reapply and verify fixture state after creating a replacement survivor. A
  one-time world/global fixture marker is not evidence that the new character
  inherited the intended flags.
- Capture the checkbox/runtime state with the same evidence bundle as the test.

## Historical Sentinel Scenarios

- Client main-menu load when server-only building classes are absent.
- Bare Kahlua globals such as `next` unavailable despite desktop Lua tests.
- Helper containers reaching `ContainerID` serialization.
- Hosted server child with no ZombieBuddy Java exposure.
- Nested Lua tables silently lost through multiplayer commands.
- Repeated build cursor copied with a cyclic CFC back-reference.
- CFC launcher split: character-info/Health `Craft` tab in single-player only;
  claimed-safehouse `Craft container zones` UI in multiplayer, with safehouses
  explicitly enabled in the disposable server fixture.
- Vehicle link ownership, seat transfer, and persistence across restart.
- Source/install/cache mismatch and stale signature sidecars.
- Debug-mode Build Cheat producing a false instant-placement pass.
