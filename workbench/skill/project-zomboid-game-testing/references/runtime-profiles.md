# Runtime Profiles

Choose the smallest profile that can answer the mod question. Do not turn every
test into a full matrix, and do not collapse distinct runtime surfaces into one
claim.

## Single-player

Prefer a disposable world launched in debug mode for engineering tests. The
user reports that this normally starts the player in God mode, which reduces the
chance of an unrelated zombie ending setup. Verify the behavior on the installed
build instead of treating it as a permanent engine guarantee.

Keep zombies enabled when the feature needs them. A debug character being safe
does not make zombie behavior irrelevant.

## Hosted and dedicated multiplayer

Debug launch does not by itself establish the player authority needed for every
admin or debug action. Set the access level through the appropriate server
command using the exact, case-sensitive Steam username:

```text
/setaccesslevel "<exact connected-player username>" admin
```

The placeholder is not a literal command argument. Confirm the canonical active
participant before sending the command and preserve capitalization exactly. The
user reports that creating or targeting a wrong-case identity may poison later
access-level operations; that consequence is not confirmed, so never test a
wrong-case variant on a valued profile.

For hosted multiplayer, distinguish the main-menu client, gameplay client, and
hosted child server. For dedicated testing, record which process owns each
mutation and which client observes the result.

## Zombie setting

Do not default blindly to either zero zombies or normal populations.

Zombies off can make early multiplayer setup safer while access levels and test
fixtures are prepared. Before choosing that shortcut, audit whether the feature
depends directly or indirectly on:

- zombie or corpse loot and outfit distributions;
- zombie zones, migration, population, AI, targeting, hearing, or noise;
- thumping or attacks against buildables and world objects;
- death, reanimation, cleanup, or corpse persistence;
- server commands, events, or compatibility hooks that only run for zombies.

When dependency is uncertain, use phased coverage: a no-zombie setup/smoke pass
followed by a representative zombie-enabled pass. State clearly which phase
supports each conclusion.

## World and save policy

Prefer disposable worlds, characters, and server profiles. Never load a valued
save merely because it is the most recent menu entry. Before opening any named
save, confirm it is within the approved test profile and that the intended mod
set matches it.

Capture these profile fields:

```text
surface:
world/save:
sandbox preset and overrides:
enabled mods and load order:
debug mode:
admin username and authority:
zombie phase:
feature under test:
expected observation:
stop conditions:
```
