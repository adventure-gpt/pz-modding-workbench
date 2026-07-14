# Mod and Server Profiles

Profiles make project-specific behavior explicit without hardcoding any mod into
the workbench. Put mod profiles in `profiles/mods/*.json` and server profiles in
`profiles/servers/*.json`.

Copy the examples in this directory, then record only paths relative to the
configured source workspace. A mod profile can define:

- source folder, Workshop ID, and one or more Mod IDs;
- Java package and whether a `.jar.zbs` sidecar is required or forbidden;
- test commands and arguments;
- project-specific regex audits;
- release notes and runtime matrix requirements.

Server profiles should point to the server INI, sandbox variables, save, and
backup destination. Do not commit passwords, private keys, access tokens, or
other secrets into profiles.
