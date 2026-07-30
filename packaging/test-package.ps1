[CmdletBinding()]
param(
    [string]$Package
)

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
if (-not $Package) {
    $Package = (Get-ChildItem -LiteralPath (Join-Path $project 'release') -Filter 'PZ-Modding-Workbench-*.zip' -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
}
if (-not (Test-Path -LiteralPath $Package -PathType Leaf)) { throw 'ZIP package was not found.' }

$root = Join-Path $env:TEMP ("pz-workbench-zip-smoke-" + [guid]::NewGuid().ToString('N'))
$extract = Join-Path $root 'extract'
$workspace = Join-Path $root 'workspace'
$codex = Join-Path $root 'codex'
$passed = $false
try {
    New-Item -ItemType Directory -Force -Path $extract, $workspace, $codex | Out-Null
    Expand-Archive -LiteralPath $Package -DestinationPath $extract -Force
    $bundle = Join-Path $extract 'PZ-Modding-Workbench'
    $workbench = Join-Path $bundle 'workbench'
    foreach ($path in @(
        (Join-Path $bundle 'START-HERE.txt'),
        (Join-Path $bundle 'AGENT-SETUP.md'),
        (Join-Path $workbench 'pz-workbench.ps1'),
        (Join-Path $workbench 'skill\project-zomboid-modding\SKILL.md'),
        (Join-Path $workbench 'skill\project-zomboid-game-testing\SKILL.md'),
        (Join-Path $workbench 'docs\generated\api\lua-symbols.csv'),
        (Join-Path $workbench 'tools\cfr\cfr-0.152.jar'),
        (Join-Path $workbench 'tools\bin\zed-assistant-mcp-windows-amd64.exe'),
        (Join-Path $workbench 'tools\mcp\zed-assistant-codex-rfc7591.patch')
    )) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Packaged file missing: $path" }
    }
    if (Test-Path -LiteralPath (Join-Path $workbench 'config\workbench.json')) { throw 'ZIP contains machine-specific configuration.' }

    $prompt = Get-Content -LiteralPath (Join-Path $bundle 'START-HERE.txt') -Raw
    foreach ($phrase in @('Read AGENT-SETUP.md first', 'preserve all existing projects and instructions', 'Do not modify live game or server files')) {
        if ($prompt -notmatch [regex]::Escape($phrase)) { throw "Agent prompt is missing required guidance: $phrase" }
    }

    'Keep this instruction.' | Set-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Encoding UTF8
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $workbench 'install\Configure-PZWorkbench.ps1') -WorkbenchRoot $workbench -WorkspaceRoot $workspace -CodexHome $codex -SkipIndex
    if ($LASTEXITCODE -ne 0) { throw 'Agent-assisted configuration smoke failed.' }

    $agents = Get-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Raw
    if ($agents -notmatch 'Keep this instruction' -or [regex]::Matches($agents, '<!-- PZWB:BEGIN -->').Count -ne 1) { throw 'Configuration did not preserve and integrate AGENTS.md.' }
    $skill = Get-Content -LiteralPath (Join-Path $codex 'skills\project-zomboid-modding\SKILL.md') -Raw
    if ($skill -match '\{\{WORKBENCH_ROOT\}\}' -or $skill -notmatch [regex]::Escape($workbench)) { throw 'Installed skill was not resolved to the extracted workbench.' }
    if (-not (Test-Path -LiteralPath (Join-Path $codex 'skills\project-zomboid-game-testing\.pz-workbench-managed') -PathType Leaf)) {
        throw 'Optional game-testing skill was not installed.'
    }
    $testingAgent = Get-Content -LiteralPath (Join-Path $codex 'skills\project-zomboid-game-testing\agents\openai.yaml') -Raw
    if ($testingAgent -notmatch 'allow_implicit_invocation:\s*false') {
        throw 'Packaged game-testing skill is not explicitly opt-in.'
    }
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $workbench 'pz-workbench.ps1') doctor | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Configured workbench doctor failed.' }

    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $workbench 'install\Remove-PZWorkbenchIntegration.ps1') -WorkbenchRoot $workbench
    $agentsAfter = Get-Content -LiteralPath (Join-Path $workspace 'AGENTS.md') -Raw
    if ($agentsAfter -match 'PZWB:BEGIN' -or $agentsAfter -notmatch 'Keep this instruction') { throw 'Removal did not preserve existing AGENTS.md content.' }
    foreach ($skillName in @('project-zomboid-modding', 'project-zomboid-game-testing')) {
        if (Test-Path -LiteralPath (Join-Path $codex "skills\$skillName\.pz-workbench-managed")) {
            throw "Removal left a managed skill behind: $skillName"
        }
    }

    $expected = ((Get-Content -LiteralPath "$Package.sha256" -Raw).Trim() -split '\s+')[0]
    $actual = (Get-FileHash -LiteralPath $Package -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($expected -ne $actual) { throw 'ZIP checksum sidecar does not match the package.' }
    $passed = $true
}
finally {
    if ($passed) { Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue }
    else { Write-Warning "ZIP smoke artifacts retained at $root" }
}

Write-Output 'Agent-assisted ZIP extract/configure/doctor/remove smoke passed.'
