[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$pidPath = Join-Path $WorkbenchRoot 'state\pz-mcp\pid.txt'
if (-not (Test-Path -LiteralPath $pidPath)) {
    Write-Output 'Project Zomboid MCP is not running.'
    exit 0
}

$processId = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
$process = if ($processId) {
    Get-Process -Id $processId -ErrorAction SilentlyContinue
}
if ($process) {
    Stop-Process -Id $process.Id
    $null = $process.WaitForExit(5000)
    Write-Output "Stopped Project Zomboid MCP (PID $($process.Id))."
}
else {
    Write-Output 'Removed a stale Project Zomboid MCP PID file.'
}
Remove-Item -LiteralPath $pidPath -Force -ErrorAction SilentlyContinue
