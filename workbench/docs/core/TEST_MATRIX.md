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

## Historical Sentinel Scenarios

- Client main-menu load when server-only building classes are absent.
- Bare Kahlua globals such as `next` unavailable despite desktop Lua tests.
- Helper containers reaching `ContainerID` serialization.
- Hosted server child with no ZombieBuddy Java exposure.
- Nested Lua tables silently lost through multiplayer commands.
- Repeated build cursor copied with a cyclic CFC back-reference.
- Vehicle link ownership, seat transfer, and persistence across restart.
- Source/install/cache mismatch and stale signature sidecars.
