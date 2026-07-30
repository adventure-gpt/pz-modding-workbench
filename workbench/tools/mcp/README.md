# Project Zomboid MCP Build

The bundled server is based on Zed Assistant MCP:

- Repository: `https://github.com/zed-assistant/mcp`
- Commit: `5ea5f3d58f30519a488b980772e9f7d7cb20d59c`
- Upstream release: `v0.0.2`
- License: MIT, copied as `LICENSE-zed-assistant-mcp`
- Bundled Windows amd64 SHA-256:
  `e5a0d572bb2f5c10ec0bda1d80c97f7f77d405a11c927cebf3a69237384363b3`

The upstream release supports Client ID Metadata Documents. Codex needs RFC
7591 dynamic client registration for this local HTTP connection, so the
workbench applies `zed-assistant-codex-rfc7591.patch`. The patch adds a
standards-constrained public-client registration endpoint while preserving
OAuth 2.1, PKCE, and per-instance authorization.

## Rebuild

Install Go 1.26 or newer, then run:

```powershell
git clone https://github.com/zed-assistant/mcp.git
Set-Location mcp
git checkout 5ea5f3d58f30519a488b980772e9f7d7cb20d59c
git apply C:\path\to\zed-assistant-codex-rfc7591.patch
go test ./...
go build -trimpath -o zed-assistant-mcp-windows-amd64.exe ./cmd/server
Get-FileHash .\zed-assistant-mcp-windows-amd64.exe -Algorithm SHA256
```

Go build IDs can make independently built executable hashes differ even when
the source is identical. The source commit, patch, tests, and behavior gates in
`docs/core/PROJECT_ZOMBOID_MCP.md` are the reproducible trust basis.

The initialize/start/status/test/stop scripts keep credentials under ignored
workbench state and reject non-disposable Project Zomboid profiles unless the
caller explicitly opts out of that guard.
