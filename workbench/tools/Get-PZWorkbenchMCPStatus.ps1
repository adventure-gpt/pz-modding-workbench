[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot),
    [int]$Port = 18080
)

$ErrorActionPreference = 'Stop'
$pidPath = Join-Path $WorkbenchRoot 'state\pz-mcp\pid.txt'
$processId = if (Test-Path -LiteralPath $pidPath) {
    Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
}
$process = if ($processId) {
    Get-Process -Id $processId -ErrorAction SilentlyContinue
}

$discoveryStatus = $null
try {
    $response = Invoke-WebRequest `
        -UseBasicParsing `
        -Uri "http://localhost:$Port/.well-known/oauth-authorization-server" `
        -TimeoutSec 3
    $discoveryStatus = [int]$response.StatusCode
}
catch {
    $discoveryStatus = 'unreachable'
}

[pscustomobject]@{
    Running = [bool]$process
    ProcessId = if ($process) { $process.Id } else { $null }
    OAuthDiscovery = $discoveryStatus
    CodexRegistration = (
        (& codex mcp get project-zomboid 2>$null) -join "`n"
    )
} | Format-List
