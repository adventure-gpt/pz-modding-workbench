# ZombieBuddy Engineering Reference

## Source of Truth

1. Installed `ZombieBuddy.jar` and its SHA-256.
2. Installed documentation under the Workshop item.
3. Pinned upstream source commit and documentation snapshot.
4. Real transformer/runtime output.

Official documentation is mirrored under `../upstream/zombiebuddy/` and checked
against the installed 2.3.2 binary.

## Required Java-Mod Record

Each Java mod records:

- Mod ID, JAR path, package, dependency range, preload policy, and signing policy.
- Exact target class, method name, descriptor/overloads, side, and lifecycle.
- Patch technique, bindings, `warmUp`, `strictMatch`, and fallback path.
- Compile classpath and Java level.
- Transformer result and real client/server exposure result.
- Interactions with other patches targeting the same class or method.

## Runtime Diagnostics

Use ZombieBuddy verbosity and APIs verified on the exact installed binary to
distinguish approval, signature, package, classpath, transformer, and exposure
failures. The installed 2.3.2 `LuaAPI.md` advertises `getPolicy()` and
`getJavaModStatus(modId)`, but `javap` shows neither method on its public
`ZombieBuddy` class. Until the binary changes, use verified APIs such as
`getActiveJavaMods()` plus logs/inspection and treat those two documented calls
as unavailable. Do not collapse Steam lookup/rate-limit failures into
cryptographic conclusions.

## Hosted Servers

A hosting client exposing Java does not prove the child server does. Java mods
that need server authority must either establish the child-server classpath or
provide a deliberately tested server-Lua fallback.

## Security and Signing

ZombieBuddy approval is authorization to execute unrestricted Java. Signing
provides integrity and author identity, not safety. Per-mod profiles decide
signed versus intentionally unsigned distribution; release gates enforce that
decision and reject stale sidecars.
