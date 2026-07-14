[CmdletBinding()]
param(
    [switch]$SkipTests
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$iscc = Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'
if (-not (Test-Path -LiteralPath $iscc -PathType Leaf)) { throw 'Inno Setup 6 compiler was not found.' }

if (-not $SkipTests) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $project 'installer\test-payload.ps1')
}

Get-ChildItem -LiteralPath (Join-Path $project 'workbench') -Directory -Filter '__pycache__' -Recurse -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force

New-Item -ItemType Directory -Force -Path (Join-Path $project 'release') | Out-Null
& $iscc (Join-Path $project 'installer\PZModdingWorkbench.iss')
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }

$installer = Get-ChildItem -LiteralPath (Join-Path $project 'release') -Filter 'PZ-Modding-Workbench-Setup-*.exe' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
$hash = (Get-FileHash -LiteralPath $installer.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $($installer.Name)" | Set-Content -LiteralPath "$($installer.FullName).sha256" -Encoding ASCII
[pscustomobject]@{ installer = $installer.FullName; bytes = $installer.Length; sha256 = $hash } | ConvertTo-Json
