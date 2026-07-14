# Contributing

Contributions are welcome across the workbench tools, documentation, profiles,
tests, agent setup workflow, packaging, and website.

## Ground Rules

- Keep the workbench generic. Do not hardcode one author's mod names, user
  paths, Steam IDs, server names, credentials, private keys, or Workshop state.
- Verify Project Zomboid APIs against an exact game build, official references,
  or a known-working implementation. Clearly label inference.
- Preserve source workspaces and existing `AGENTS.md` content. Agent setup and
  managed-integration removal must remain idempotent and reversible.
- Never commit decompiled proprietary game classes, local logs, generated
  machine configuration, search databases, or signing material.
- Add verification proportional to the change's runtime and authority risk.

## Pull Request Checklist

1. Explain the observed problem and the evidence used.
2. Describe affected runtimes: main menu, single-player, client, hosted server,
   dedicated server, or Workshop packaging.
3. Run `npm run lint`, `npm test`, and `npm run build` for website changes.
4. Run `packaging/test-payload.ps1` for every payload change.
5. Rebuild and run `packaging/test-package.ps1` for packaging or integration
   changes.
6. Confirm the privacy scan and machine-specific config exclusion still pass.
7. Update the relevant docs and include rollback notes for risky changes.

## Documentation Contributions

Prefer small, evidence-backed documents with links into generated catalogs or
upstream references. Separate stable operating rules from exact-build generated
facts. Do not paste copyrighted decompiled implementation bodies into the repo.

## Mod Profiles

Reusable examples belong under `workbench/profiles/examples`. They should use
generic names and demonstrate runtime, authority, dependency, test, Java, and
release policies without exposing a real author's private environment.
