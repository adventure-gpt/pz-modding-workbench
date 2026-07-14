# Security Policy

## Supported Version

Security fixes target the latest published release and the current `main`
branch.

## Reporting

Use GitHub private vulnerability reporting for package, website, or
supply-chain vulnerabilities. Do not open a public issue containing exploit
details, credentials, private paths, logs, or personal data.

For ordinary bugs that do not expose sensitive information, use the public
issue tracker.

## Security Boundaries

- The workbench runs local PowerShell, Python, Java inspection, decompilation,
  and indexing tools selected during agent-assisted setup.
- The package and setup workflow must not collect or upload local source, game
  files, logs, decompilation, task records, or search data.
- The website is static and has no account, API, database, telemetry, or
  service worker.
- Release ZIPs are published with SHA-256 checksums and contain no setup
  executable. Bundled portable runtimes are documented separately.
- Third-party binaries and their licenses are documented in
  `workbench/THIRD_PARTY_NOTICES.md`.
