[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot),
    [int]$Port = 18080
)

$ErrorActionPreference = 'Stop'

$stateDir = Join-Path $WorkbenchRoot 'state\pz-mcp'
$secretsPath = Join-Path $stateDir 'secrets.json'
$configPath = Join-Path $stateDir 'config.yml'
$binaryPath = Join-Path $WorkbenchRoot 'tools\bin\zed-assistant-mcp-windows-amd64.exe'
$pidPath = Join-Path $stateDir 'pid.txt'
$stdoutPath = Join-Path $stateDir 'stdout.log'
$stderrPath = Join-Path $stateDir 'stderr.log'

foreach ($requiredPath in @($secretsPath, $configPath, $binaryPath)) {
    if (-not (Test-Path -LiteralPath $requiredPath)) {
        throw "Required Project Zomboid MCP file is missing: $requiredPath"
    }
}

if (Test-Path -LiteralPath $pidPath) {
    $existingPid = Get-Content -LiteralPath $pidPath -ErrorAction SilentlyContinue
    if ($existingPid -and (Get-Process -Id $existingPid -ErrorAction SilentlyContinue)) {
        Write-Output "Project Zomboid MCP is already running (PID $existingPid)."
        exit 0
    }
}

$secrets = Get-Content -LiteralPath $secretsPath -Raw | ConvertFrom-Json
$previousAdminPassword = $env:PZWB_MCP_ADMIN_PASSWORD
$previousSigningSecret = $env:PZWB_MCP_SIGNING_SECRET
$previousIdTokenSigningKey = $env:PZWB_MCP_ID_TOKEN_SIGNING_KEY

try {
    $env:PZWB_MCP_ADMIN_PASSWORD = $secrets.admin_password
    $env:PZWB_MCP_SIGNING_SECRET = $secrets.oauth_signing_secret
    $env:PZWB_MCP_ID_TOKEN_SIGNING_KEY = $secrets.id_token_signing_key

    Remove-Item -LiteralPath $stdoutPath, $stderrPath -Force -ErrorAction SilentlyContinue
    $process = Start-Process `
        -FilePath $binaryPath `
        -ArgumentList @('--config', $configPath) `
        -WorkingDirectory $stateDir `
        -WindowStyle Hidden `
        -RedirectStandardOutput $stdoutPath `
        -RedirectStandardError $stderrPath `
        -PassThru
    Set-Content -LiteralPath $pidPath -Value $process.Id -Encoding ascii
}
finally {
    $env:PZWB_MCP_ADMIN_PASSWORD = $previousAdminPassword
    $env:PZWB_MCP_SIGNING_SECRET = $previousSigningSecret
    $env:PZWB_MCP_ID_TOKEN_SIGNING_KEY = $previousIdTokenSigningKey
}

Start-Sleep -Seconds 2
if (-not (Get-Process -Id $process.Id -ErrorAction SilentlyContinue)) {
    $output = @()
    foreach ($path in @($stdoutPath, $stderrPath)) {
        if (Test-Path -LiteralPath $path) {
            $text = Get-Content -LiteralPath $path -Raw
            if ($text) {
                $output += "$([IO.Path]::GetFileName($path)):`n$text"
            }
        }
    }
    $errorText = if ($output.Count -gt 0) {
        $output -join "`n"
    } else { 'No startup log output was created.' }
    throw "Project Zomboid MCP exited during startup.`n$errorText"
}

$discoveryUrl = "http://localhost:$Port/.well-known/oauth-authorization-server"
$response = Invoke-WebRequest -UseBasicParsing -Uri $discoveryUrl -TimeoutSec 5
Write-Output "Project Zomboid MCP is running (PID $($process.Id)); OAuth discovery returned HTTP $($response.StatusCode)."
