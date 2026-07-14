# Research Protocol

## Question Decomposition

For a behavior question, identify the user interaction, vanilla Lua entry point,
Java implementation, script data, state owner, network transport, persistence,
UI reflection, and other mod hooks. Search all of those layers before selecting
a fix.

## Exact-Build Procedure

1. Verify environment fingerprints are current.
2. Query the full-text index for symbols and behavior terms.
3. Read surrounding vanilla Lua/scripts and reconstructed Java.
4. Generate a `javap` contract for any Java method being patched or called.
5. Compare installed ZombieBuddy docs, binary, and pinned source.
6. Inspect comparable local Workshop mods.
7. Reproduce and capture diagnostics on every relevant runtime.
8. Record what evidence would disprove the leading explanation.

## Documentation Discipline

Generated catalogs are discovery aids. Curated contracts state behavior only
after source/runtime confirmation. Every durable conclusion includes hashes,
surface, evidence, confidence, and regression coverage. Update diffs invalidate
derived assumptions until regeneration and review are complete.
