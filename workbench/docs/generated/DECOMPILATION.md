# Decompilation and Documentation Baseline

Generated: 2026-07-14T10:59:30.171878+00:00

## Exact Inputs

- Project Zomboid JAR: `C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\projectzomboid.jar`
- SHA-256: `901a12e3e2e4f3de841c17d9a30d0e2fe97115d390e8af577fdcdcb98c5d7d76`
- Decompiled cache: `%LOCALAPPDATA%\Programs\PZModdingWorkbench\cache\decompiled\projectzomboid-901a12e3e2e4f3de`

- ZombieBuddy JAR: `C:\Program Files (x86)\Steam\steamapps\workshop\content\108600\3619862853\mods\ZombieBuddy\libs\ZombieBuddy.jar`
- SHA-256: `6dd95cedce60f03bf8b8cefd0d19eb156230e0d54bffa07de9da5212a06c7be6`
- Decompiled cache: `%LOCALAPPDATA%\Programs\PZModdingWorkbench\cache\decompiled\zombiebuddy-6dd95cedce60f03b`

## Method

CFR produces navigable reconstructed Java in a cache keyed by JAR hash. Generated class and method catalogs preserve source paths and lines. Public or ambiguous signatures should be confirmed with `javap`; behavior claims are confirmed against vanilla Lua/scripts or a real runtime.

The complete decompiled trees are intentionally untracked cache artifacts. Their hashes, package/class/method catalogs, bridge references, and derived lifecycle/API documentation are reproducible and retained separately.

## Coverage

- Project Zomboid reconstructed Java files: 13,678
- Project Zomboid indexed method-like declarations: 216,964
- ZombieBuddy reconstructed Java files: 3,149
- ZombieBuddy indexed method-like declarations: 37,997
- Vanilla Lua files: 1,372
- Vanilla Lua functions: 18,101
- Script definitions: 23,809

## Reproduction

```powershell
.\PZWorkbench\pz-workbench.ps1 fingerprint -Deep
.\PZWorkbench\pz-workbench.ps1 decompile -Target all
.\PZWorkbench\pz-workbench.ps1 document
.\PZWorkbench\pz-workbench.ps1 index
```
