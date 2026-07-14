# Release Protocol

1. Confirm the source folder and intended Workshop/Mod IDs.
2. Refuse release from Steam cache or an untracked draft directory.
3. Require a completed workbench turn and risk-selected test evidence.
4. Align metadata, code constants, `VERSIONS.md`, changelog, and package identity.
5. Build reproducibly and record artifact SHA-256 values.
6. Audit secrets, debug payloads, stale JARs/signatures, backups, caches, and logs.
7. Sync to a disposable install first and perform the clean runtime test.
8. Compare source, tested install, and upload tree by manifest.
9. Archive a rollback snapshot and tag the coherent Git state.
10. Prepare Workshop text/image constraints, Discord notes, and player test notes.

The gate must encode each mod's signing policy. A profile may require, allow, or
reject `.jar.zbs` sidecars; enforce the declared policy instead of assuming all
Java mods are signed or unsigned.
