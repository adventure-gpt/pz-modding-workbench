[CmdletBinding()]
param(
    [string]$Installer
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
if (-not $Installer) {
    $Installer = (Get-ChildItem -LiteralPath (Join-Path $project 'release') -Filter 'PZ-Modding-Workbench-Setup-*.exe' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
}
if (-not (Test-Path -LiteralPath $Installer -PathType Leaf)) { throw 'Installer was not found.' }

$root = Join-Path $env:TEMP ("pz-workbench-installer-" + [guid]::NewGuid().ToString('N'))
$app = Join-Path $root 'app'
$workspace = Join-Path $root 'workspace'
$codex = Join-Path $root 'codex'
$log = Join-Path $root 'setup.log'
$game = 'C:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid'
$passed = $false
try {
    New-Item -ItemType Directory -Force -Path $root, $workspace, $codex | Out-Null
    'Keep this line.' | Set-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Encoding UTF8
    $arguments = @(
        '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART',
        "/DIR=`"$app`"", "/WORKSPACE=`"$workspace`"", "/GAME=`"$game`"", "/CODEX=`"$codex`"", "/LOG=`"$log`""
    )
    $process = Start-Process -FilePath $Installer -ArgumentList $arguments -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw "Installer exited $($process.ExitCode). See $log" }
    foreach ($path in @(
        (Join-Path $app 'pz-workbench.ps1'),
        (Join-Path $app 'docs\generated\api\lua-symbols.csv'),
        (Join-Path $app 'tools\cfr\cfr-0.152.jar'),
        (Join-Path $app 'state\search.db'),
        (Join-Path $codex 'skills\project-zomboid-modding\SKILL.md')
    )) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Installed file missing: $path" }
    }
    $agents = Get-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Raw
    if ($agents -notmatch 'Keep this line' -or $agents -notmatch 'PZWB:BEGIN') { throw 'Installer did not preserve and integrate AGENTS.md.' }
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $app 'pz-workbench.ps1') search -Query 'ISBuildAction'
    if ($LASTEXITCODE -ne 0) { throw 'Installed search command failed.' }
    $uninstaller = Join-Path $app 'unins000.exe'
    $uninstall = Start-Process -FilePath $uninstaller -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART') -Wait -PassThru
    if ($uninstall.ExitCode -ne 0) { throw "Uninstaller exited $($uninstall.ExitCode)." }
    $agentsAfter = Get-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Raw
    if ($agentsAfter -match 'PZWB:BEGIN' -or $agentsAfter -notmatch 'Keep this line') { throw 'Uninstaller did not cleanly remove its managed AGENTS.md block.' }
    if (Test-Path -LiteralPath (Join-Path $codex 'skills\project-zomboid-modding\.pz-workbench-managed')) { throw 'Uninstaller left the managed Codex skill behind.' }
    $passed = $true
}
finally {
    if ($passed) { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue }
    else { Write-Warning "Installer smoke artifacts retained at $root" }
}

Write-Output 'One-file installer install/search/uninstall smoke passed.'
