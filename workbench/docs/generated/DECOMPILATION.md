# Decompilation and Documentation Baseline

Generated: 2026-07-29T15:55:11.661764+00:00

## Exact Inputs

- Project Zomboid JAR: `C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\projectzomboid.jar`
- SHA-256: `e4661ca9cb168abc995d3cf59994fa17f66ba8a4e2c2899cbfa48f7eacea54b8`
- Decompiled cache: `%WORKBENCH_ROOT%\cache\decompiled\projectzomboid-e4661ca9cb168abc`

- ZombieBuddy JAR: `C:\Program Files (x86)\Steam\steamapps\workshop\content\108600\3619862853\mods\ZombieBuddy\libs\ZombieBuddy.jar`
- SHA-256: `6dd95cedce60f03bf8b8cefd0d19eb156230e0d54bffa07de9da5212a06c7be6`
- Decompiled cache: `%WORKBENCH_ROOT%\cache\decompiled\zombiebuddy-6dd95cedce60f03b`

## Method

CFR produces navigable reconstructed Java in a cache keyed by JAR hash. Generated class and method catalogs preserve source paths and lines. Public or ambiguous signatures should be confirmed with `javap`; behavior claims are confirmed against vanilla Lua/scripts or a real runtime.

The complete decompiled trees are intentionally untracked cache artifacts. Their hashes, package/class/method catalogs, bridge references, and derived lifecycle/API documentation are reproducible and retained separately.

## Coverage

- Project Zomboid reconstructed Java files: 13,793
- Project Zomboid indexed method-like declarations: 222,411
- ZombieBuddy reconstructed Java files: 3,149
- ZombieBuddy indexed method-like declarations: 37,997
- Vanilla Lua files: 1,398
- Vanilla Lua functions: 18,141
- Script definitions: 23,816

## Reproduction

```powershell
.\PZWorkbench\pz-workbench.ps1 fingerprint -Deep
.\PZWorkbench\pz-workbench.ps1 decompile -Target all
.\PZWorkbench\pz-workbench.ps1 document
.\PZWorkbench\pz-workbench.ps1 index
```
