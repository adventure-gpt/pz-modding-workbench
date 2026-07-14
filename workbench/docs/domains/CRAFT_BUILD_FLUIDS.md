# Crafting, Building, Fluids, and Appliances

## Crafting

Trace selection from UI intent through recipe roles, manual/default choices,
local preference, staging, action creation, authoritative completion, output,
commit, and rollback. A normal `stop()` callback may represent successful
terminal behavior in B42.19; cancellation must be distinguished by evidence.

## Building

`BuildLogic` is not `HandcraftLogic`. Construct and inspect it using the exact
vanilla API. Repeated placement requires a fresh build action per click. Do not
reuse completed actions or serialize synthetic helper containers.

## Fluids and Food

Treat a fluid container as an item plus mutable fluid state, not as an item type
substitute. Preserve amount, capacity, fluid identity, mixture, temperature,
food state, and transformations. Verify original and repoured containers through
the exact vanilla recipe path.

## Appliances

Document power, activation controls, heat, refrigeration/freezing, container
classification, and world-object identity. CFC-style enable/disable controls
belong on the physical container inventory surface, not an aggregate browser.
