# Multiplayer, Networking, and Persistence

## Authority

For every mutation, identify planner, requester, validator, executor, owner, and
rollback authority. The client may present availability; the server decides
authoritative inventory, crafting, building, vehicle, and save outcomes.

## Transport

- Verify supported `sendClientCommand` value shapes against B42.19.
- Flatten unsupported nested structures at the boundary and reconstruct with
  complete server validation.
- Never serialize helper containers without network-addressable parents.
- Use conservative descriptor fallback only when exact source matching fails;
  ambiguous candidates must be rejected.

## Persistence

Document save owner, stable identity, version, migration, delayed object loading,
chunk availability, server restart, mod removal, and partial/corrupt state.
Tests must cover create/save/exit/reload, not merely in-session behavior.
