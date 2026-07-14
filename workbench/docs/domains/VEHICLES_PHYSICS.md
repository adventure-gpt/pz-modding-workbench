# Vehicles, Towing, and Physics

Vehicle changes require exact inspection of `BaseVehicle`, `CarController`,
attachment data, Bullet integration, network authority, save serialization, and
seat/driver transitions.

## Required Invariants

- Every towing edge has stable endpoints and attachment-point identity.
- Adding one edge does not silently replace another.
- Exact-pair detach preserves unrelated links.
- Physics ownership follows an explicit deterministic control policy.
- Entering a middle/rear vehicle cannot corrupt topology or create an impulse.
- Link state survives save and server restart.
- Assistance/torque scales from whole-chain mass/topology without overriding
  ordinary one-link behavior unnecessarily.

Real Bullet and multiplayer tests are mandatory. Menu correctness alone does not
prove topology, controller, or persistence correctness.
