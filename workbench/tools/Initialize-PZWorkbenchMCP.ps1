[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$InstanceId = 'general-mp',
    [string]$InstanceName = 'PZ Workbench 42.20 Hosted Acceptance',
    [string]$ZomboidHome = (Join-Path $env:USERPROFILE 'Zomboid\PZWorkbenchAcceptance\GeneralMP'),
    [string]$ServerName = 'PZWorkbenchMP',
    [int]$HttpPort = 18080,
    [int]$RconPort = 27015,
    [switch]$AllowNonDisposable
)

$ErrorActionPreference = 'Stop'

function New-RandomBase64Url {
    param([int]$ByteCount = 32)
    $bytes = New-Object byte[] $ByteCount
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    }
    finally {
        $rng.Dispose()
    }
    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

function New-RandomBase64 {
    param([int]$ByteCount = 32)
    $bytes = New-Object byte[] $ByteCount
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try {
        $rng.GetBytes($bytes)
    }
    finally {
        $rng.Dispose()
    }
    return [Convert]::ToBase64String($bytes)
}

function Test-OAuthSigningSecret {
    param([string]$Value)
    if (-not $Value) { return $false }
    try {
        return ([Convert]::FromBase64String($Value).Length -eq 32)
    }
    catch {
        return $false
    }
}

function New-IdTokenSigningKey {
    $rsa = New-Object System.Security.Cryptography.RSACng 2048
    try {
        $der = $rsa.Key.Export([System.Security.Cryptography.CngKeyBlobFormat]::Pkcs8PrivateBlob)
    }
    finally {
        $rsa.Dispose()
    }

    $base64 = [Convert]::ToBase64String($der)
    $lines = [regex]::Matches($base64, '.{1,64}') | ForEach-Object { $_.Value }
    $pem = "-----BEGIN PRIVATE KEY-----`n$($lines -join "`n")`n-----END PRIVATE KEY-----`n"
    return [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pem))
}

function Test-IdTokenSigningKey {
    param([string]$Value)
    if (-not $Value) {
        return $false
    }

    try {
        $pem = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($Value))
        $body = $pem `
            -replace '-----BEGIN (RSA )?PRIVATE KEY-----', '' `
            -replace '-----END (RSA )?PRIVATE KEY-----', '' `
            -replace '\s', ''
        $der = [Convert]::FromBase64String($body)
        $key = [Security.Cryptography.CngKey]::Import(
            $der,
            [Security.Cryptography.CngKeyBlobFormat]::Pkcs8PrivateBlob
        )
        $key.Dispose()
        return $true
    }
    catch {
        return $false
    }
}

$resolvedHome = [IO.Path]::GetFullPath($ZomboidHome)
$requiredRoot = [IO.Path]::GetFullPath(
    (Join-Path $env:USERPROFILE 'Zomboid\PZWorkbenchAcceptance')
)
if (
    -not $AllowNonDisposable -and
    -not $resolvedHome.StartsWith($requiredRoot, [StringComparison]::OrdinalIgnoreCase)
) {
    throw "Refusing to expose a non-acceptance profile. Use -AllowNonDisposable only after reviewing the target: $resolvedHome"
}

$stateDir = Join-Path $WorkbenchRoot 'state\pz-mcp'
$secretsPath = Join-Path $stateDir 'secrets.json'
$configPath = Join-Path $stateDir 'config.yml'
$serverDir = Join-Path $resolvedHome 'Server'
$serverConfigPath = Join-Path $serverDir "$ServerName.ini"

New-Item -ItemType Directory -Path $stateDir, $serverDir -Force | Out-Null

$existing = if (Test-Path -LiteralPath $secretsPath) {
    Get-Content -LiteralPath $secretsPath -Raw | ConvertFrom-Json
}
else {
    $null
}

$adminPassword = if ($existing.admin_password) {
    $existing.admin_password
}
else {
    New-RandomBase64Url
}
$oauthSigningSecret = if (Test-OAuthSigningSecret $existing.oauth_signing_secret) {
    $existing.oauth_signing_secret
}
else {
    New-RandomBase64 -ByteCount 32
}
$rconPassword = if ($existing.rcon_password) {
    $existing.rcon_password
}
else {
    New-RandomBase64Url
}
$idTokenSigningKey = if (Test-IdTokenSigningKey $existing.id_token_signing_key) {
    $existing.id_token_signing_key
}
else {
    New-IdTokenSigningKey
}

[ordered]@{
    admin_password = $adminPassword
    oauth_signing_secret = $oauthSigningSecret
    id_token_signing_key = $idTokenSigningKey
    rcon_password = $rconPassword
} | ConvertTo-Json | Set-Content -LiteralPath $secretsPath -Encoding utf8

$yamlHome = $resolvedHome.Replace('\', '/').Replace('"', '\"')
$config = @"
logger:
  json_format: false
  disable_color: true
server:
  port: $HttpPort
  external_url: "http://localhost:$HttpPort"
oauth2:
  signing_secret: "`${PZWB_MCP_SIGNING_SECRET}"
  id_token_signing_key: "`${PZWB_MCP_ID_TOKEN_SIGNING_KEY}"
  idp:
    type: "local"
    secure_cookie: false
    local:
      users:
        - username: "workbench@localhost.test"
          password: "`${PZWB_MCP_ADMIN_PASSWORD}"
zomboid:
  instances:
    "$InstanceId":
      name: "$InstanceName"
      home_dir: "$yamlHome"
      server_name: "$ServerName"
      rcon_host: "localhost"
      users:
        - "workbench@localhost.test"
"@
$config | Set-Content -LiteralPath $configPath -Encoding utf8

if (Test-Path -LiteralPath $serverConfigPath) {
    $serverConfig = Get-Content -LiteralPath $serverConfigPath
    $sawPort = $false
    $sawPassword = $false
    for ($index = 0; $index -lt $serverConfig.Count; $index++) {
        if ($serverConfig[$index] -match '^RCONPort=') {
            $serverConfig[$index] = "RCONPort=$RconPort"
            $sawPort = $true
        }
        elseif ($serverConfig[$index] -match '^RCONPassword=') {
            $serverConfig[$index] = "RCONPassword=$rconPassword"
            $sawPassword = $true
        }
    }
    if (-not $sawPort) {
        $serverConfig += "RCONPort=$RconPort"
    }
    if (-not $sawPassword) {
        $serverConfig += "RCONPassword=$rconPassword"
    }
    $serverConfig | Set-Content -LiteralPath $serverConfigPath -Encoding utf8
}
else {
    @(
        "RCONPort=$RconPort"
        "RCONPassword=$rconPassword"
    ) | Set-Content -LiteralPath $serverConfigPath -Encoding utf8
}

Write-Output "Initialized Project Zomboid MCP for disposable instance '$InstanceId'."
Write-Output "Profile: $resolvedHome"
Write-Output 'Secrets were written under ignored workbench state and were not printed.'
