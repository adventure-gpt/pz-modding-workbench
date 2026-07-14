# Exact-Build Runtime Surface Inventory

Generated: 2026-07-14T10:59:30.171878+00:00

- Client Lua files: 733
- Server Lua files: 268
- Shared Lua files: 371
- Java/Lua bridge clues: 5,066

## Guard occurrences

- `isClient()`: 599
- `isServer()`: 279
- `isCoopHost()`: 2

## Authority map

```mermaid
flowchart LR
  UI["Client UI and intent"] --> CC["Client command / timed action"]
  CC --> HS["Hosted or dedicated server authority"]
  HS --> WORLD["World, inventory, vehicle, and save mutation"]
  WORLD --> SYNC["Authoritative synchronization"]
  SYNC --> UI
```

This diagram is a required analysis frame, not a claim that every feature uses every edge. Each mod documents which edges it actually owns and which vanilla transport it preserves.
