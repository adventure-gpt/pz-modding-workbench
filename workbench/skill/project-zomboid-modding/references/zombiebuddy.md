# ZombieBuddy Routing

Read workbench `docs/zombiebuddy/INDEX.md`, mirrored official documentation,
`docs/generated/ZOMBIEBUDDY_CLASSES.md`, and the exact decompiled/searchable
installed binary.

Every Java change must record exact target class/method/descriptor, patch type,
bindings, side, load phase, warm-up/strict-match choices, compile classpath,
transformer result, runtime exposure, fallback, and collision analysis.

Use only status APIs confirmed by `javap` on the exact installed binary. The
installed 2.3.2 docs advertise `getPolicy` and `getJavaModStatus`, but that JAR's
public `ZombieBuddy` class does not expose them. Use verified
`getActiveJavaMods`, logs, verbosity, and inspection until the binary changes.
Test hosted child servers separately. Signing proves identity/integrity, not
safety; follow the per-mod signing profile.
