# Project Zomboid MCP

## Purpose

The workbench uses the open-source Zed Assistant MCP as a second Project
Zomboid test/control surface. It complements Computer Use:

- MCP is authoritative for hosted/dedicated server status, RCON commands,
  connected players, logs, and exact server/sandbox configuration.
- Computer Use is authoritative for visible UI, inventory interaction, player
  movement, timed actions, crafting, building, placement ghosts, and world
  results.
- Source inspection, decompilation, logs, and direct filesystem checks remain
  required when either surface cannot establish the cause.

Do not claim that MCP validated a player-facing workflow. It cannot click the
game UI or inspect arbitrary live world objects.

## Provenance

- Upstream: `https://github.com/zed-assistant/mcp`
- Pinned source commit: `5ea5f3d58f30519a488b980772e9f7d7cb20d59c`
- Pinned upstream release: `v0.0.2`
- Upstream Windows amd64 SHA-256:
  `f02b5ed3e838baec4bfcfbf641577b39f3489d2af3a61fea15ba2e283fd33e0a`

The workbench build adds RFC 7591 dynamic client registration because Codex
does not support the upstream release's CIMD-only registration flow. The local
patch preserves OAuth 2.1, PKCE, per-user instance authorization, and the
upstream tool behavior.

## Safety Model

The default configuration exposes only:

`%USERPROFILE%\Zomboid\PZWorkbenchAcceptance\GeneralMP`

Initialization refuses profiles outside
`%USERPROFILE%\Zomboid\PZWorkbenchAcceptance` unless
`-AllowNonDisposable` is explicit. Never add a live personal or community
server merely to make a test convenient. RCON credentials and OAuth private
material stay under ignored `workbench\state\pz-mcp`.

## Commands

```powershell
PZWorkbench\tools\Initialize-PZWorkbenchMCP.ps1
PZWorkbench\tools\Start-PZWorkbenchMCP.ps1
PZWorkbench\tools\Get-PZWorkbenchMCPStatus.ps1
PZWorkbench\tools\Test-PZWorkbenchMCP.ps1
PZWorkbench\tools\Stop-PZWorkbenchMCP.ps1
```

Register the endpoint once:

```powershell
codex mcp add project-zomboid --url http://localhost:18080/mcp
codex mcp login project-zomboid
```

After adding or authenticating an MCP during an active Codex task, restart or
reload the task before expecting its tools to appear. The protocol validation
script can prove the server immediately without relying on hot tool discovery.

## Validation Gates

Before relying on the MCP:

1. `Get-PZWorkbenchMCPStatus.ps1` reports a running process and HTTP 200 OAuth
   discovery.
2. `Test-PZWorkbenchMCP.ps1` authenticates, lists all tools, sees only the
   disposable instance, reports the expected offline/online state, and reads
   filtered server configuration.
3. With the disposable server running, MCP status and log calls agree with the
   real server process and console logs.
4. Mutating calls are tested only on disposable fixtures. Server quit always
   requires explicit confirmation.

## Bundled Build

The shareable workbench package includes:

- the pinned version/hash and license;
- the Codex dynamic-registration patch under `tools\mcp`;
- reproducible build verification;
- initialize/start/stop/status/test commands;
- persistent local RSA key generation;
- endpoint registration and login guidance;
- disposable-profile defaults and refusal guards;
- a test matrix showing which claims require MCP, Computer Use, or both.

The patched binary is
`tools\bin\zed-assistant-mcp-windows-amd64.exe`. See
`tools\mcp\README.md` for exact source, build, hash, and patch instructions.
