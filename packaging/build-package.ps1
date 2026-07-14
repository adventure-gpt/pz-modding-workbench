[CmdletBinding()]
param(
    [string]$Version = '1.1.0',
    [switch]$SkipTests
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$release = Join-Path $project 'release'
$staging = Join-Path $env:TEMP ("pz-workbench-package-" + [guid]::NewGuid().ToString('N'))
$packageRoot = Join-Path $staging 'PZ-Modding-Workbench'
$archive = Join-Path $release "PZ-Modding-Workbench-$Version.zip"

if (-not $SkipTests) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'test-payload.ps1')
    if ($LASTEXITCODE -ne 0) { throw 'Payload validation failed.' }
}

try {
    New-Item -ItemType Directory -Force -Path $release, $packageRoot | Out-Null
    Copy-Item -LiteralPath (Join-Path $project 'workbench') -Destination $packageRoot -Recurse -Force
    foreach ($file in @('README.md', 'LICENSE', 'START-HERE.txt', 'AGENT-SETUP.md')) {
        Copy-Item -LiteralPath (Join-Path $project $file) -Destination (Join-Path $packageRoot $file) -Force
    }

    $packedWorkbench = Join-Path $packageRoot 'workbench'
    foreach ($relative in @('config\workbench.json', 'state', 'cache', 'turns\open')) {
        $target = Join-Path $packedWorkbench $relative
        if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Recurse -Force }
    }
    Get-ChildItem -LiteralPath $packedWorkbench -Directory -Filter '__pycache__' -Recurse -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force
    Get-ChildItem -LiteralPath $packedWorkbench -File -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -eq '.pyc' -or $_.Name -like '*.backup-*' } |
        Remove-Item -Force

    if (Test-Path -LiteralPath $archive) { Remove-Item -LiteralPath $archive -Force }
    if (Test-Path -LiteralPath "$archive.sha256") { Remove-Item -LiteralPath "$archive.sha256" -Force }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $staging,
        $archive,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )

    $item = Get-Item -LiteralPath $archive
    $hash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $($item.Name)" | Set-Content -LiteralPath "$archive.sha256" -Encoding ASCII
    [pscustomobject]@{ archive = $archive; bytes = $item.Length; sha256 = $hash } | ConvertTo-Json
}
finally {
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
}
