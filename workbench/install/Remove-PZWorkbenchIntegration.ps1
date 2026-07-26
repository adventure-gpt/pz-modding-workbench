[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$WorkbenchRoot
)

$ErrorActionPreference = 'SilentlyContinue'
$configPath = Join-Path $WorkbenchRoot 'config\workbench.json'
if (-not (Test-Path -LiteralPath $configPath)) { exit 0 }
$config = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json
$repo = [string]$config.paths.repoRoot
$agents = Join-Path $repo 'AGENTS.md'
if (Test-Path -LiteralPath $agents) {
    $text = Get-Content -LiteralPath $agents -Raw
    $updated = [regex]::Replace($text, '(?s)\s*<!-- PZWB:BEGIN -->.*?<!-- PZWB:END -->\s*', "`r`n").Trim()
    if ($updated) { $updated + "`r`n" | Set-Content -LiteralPath $agents -Encoding UTF8 }
    else { Remove-Item -LiteralPath $agents -Force }
}

$installationPath = Join-Path $WorkbenchRoot 'state\installation.json'
$installation = if (Test-Path -LiteralPath $installationPath) { Get-Content -LiteralPath $installationPath -Raw | ConvertFrom-Json } else { $null }
$codexHome = if ($installation -and $installation.codexHome) { [string]$installation.codexHome } elseif ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
foreach ($skillName in @('project-zomboid-modding', 'project-zomboid-game-testing')) {
    $skill = Join-Path $codexHome "skills\$skillName"
    if (Test-Path -LiteralPath (Join-Path $skill '.pz-workbench-managed')) {
        Remove-Item -LiteralPath $skill -Recurse -Force
    }
}
