# Exact-Build Runtime Surface Inventory

Generated: 2026-07-29T15:55:11.661764+00:00

- Client Lua files: 730
- Server Lua files: 295
- Shared Lua files: 373
- Java/Lua bridge clues: 5,145

## Guard occurrences

- `isClient()`: 615
- `isServer()`: 283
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
