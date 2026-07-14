# Lifecycle and Runtime Surfaces

## Required Model

Every feature is mapped across five distinct surfaces:

1. Main-menu client Lua.
2. In-world single-player client/server runtime.
3. Multiplayer client.
4. Hosted/co-op child server.
5. Dedicated server.

Record where each Lua module loads, where each Java class is exposed, which side
owns state, and which side validates mutations. Never infer hosted-child Java
availability from the hosting client's ZombieBuddy state.

## Generated Evidence

The documentation pipeline indexes vanilla `require` relationships, event
registrations, Java event triggers, client/server guards, command handlers, and
startup classes. Consult generated lifecycle and event indexes before changing
load timing.

## Main-Menu Rule

Client modules loaded at the main menu must not eagerly require server-tree
classes. Install runtime-specific wrappers atomically when their classes exist,
and keep a real clean-client boot test because server or desktop Lua tests do
not reproduce main-menu class availability.
