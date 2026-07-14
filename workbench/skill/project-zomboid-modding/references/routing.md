# Reference Routing

Workbench: `{{WORKBENCH_ROOT}}`

Read `docs/INDEX.md` first. Load only relevant domain and mod files, then search
generated/local sources.

```powershell
& '{{WORKBENCH_ROOT}}\pz-workbench.ps1' doctor
& '{{WORKBENCH_ROOT}}\pz-workbench.ps1' search -Query 'ISBuildAction start containers'
& '{{WORKBENCH_ROOT}}\pz-workbench.ps1' compatibility
& '{{WORKBENCH_ROOT}}\pz-workbench.ps1' regressions
```

Use `domains/LIFECYCLE_RUNTIME.md` for load order; `LUA_UI_INVENTORY.md` for
context menus and ownership; `CRAFT_BUILD_FLUIDS.md` for recipes/building;
`MULTIPLAYER_PERSISTENCE.md` for authority/network/save; `VEHICLES_PHYSICS.md`
for towing; and `CONTENT_PIPELINES.md` for world/assets/text/localization.
