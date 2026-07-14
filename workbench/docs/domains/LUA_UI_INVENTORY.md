# Lua, UI, Context Menus, and Inventories

Project Zomboid uses a modified Kahlua/Lua 5.1 runtime. Desktop Lua behavior is
not sufficient evidence. Compile shipped Lua and test critical globals inside
the game runtime.

## UI Contracts

- Preserve vanilla aggregate-row shapes when invoking inventory context menus.
- Treat inventory ownership as exclusive: one item ID must not be inserted into
  multiple physical containers, even temporarily.
- Inspect the actual `ISInventoryPane`, `ISInventoryPage`, loot-window, tooltip,
  selection, drag, keyboard, and context-menu implementations before copying UI.
- Wrappers must be idempotent and coexist with later third-party wrappers.
- View-only search, sort, category, and expand operations should use cached data;
  mutation refreshes should be bounded and non-starving.

## Inventory Evidence

Document source container identity, containing item, world object, square,
vehicle/part, nested depth, item descriptor, and authority. Client item IDs are
not assumed to match hosted-server IDs.
