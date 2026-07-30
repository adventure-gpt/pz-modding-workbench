[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$payload = Join-Path $project 'workbench'
$failures = New-Object System.Collections.Generic.List[string]

foreach ($file in Get-ChildItem -LiteralPath $payload -Recurse -File | Where-Object { $_.Extension -in @('.ps1', '.psm1') }) {
    $tokens = $null
    $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count -gt 0) { $failures.Add("PowerShell syntax: $($file.FullName): $($errors[0].Message)") }
}

$python = Join-Path $payload 'tools\runtime\python\python.exe'
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $payload 'tools') -Filter '*.py' -File) {
    & $python -c "import ast,pathlib; ast.parse(pathlib.Path(r'$($file.FullName)').read_text(encoding='utf-8-sig'))"
    if ($LASTEXITCODE -ne 0) { $failures.Add("Python syntax: $($file.FullName)") }
}

$rg = Join-Path $payload 'tools\runtime\rg.exe'
$leakPattern = 'C:\\Users\\[A-Za-z0-9._-]+\\|private[_ -]?(key|token)[ \t]*[:=]|secret[_ -]?(key|token)[ \t]*[:=]|\.signing[\\/][A-Za-z0-9._-]+[\\/]'
$leaks = & $rg -n -i --glob '!*.jar' --glob '!docs/upstream/**' $leakPattern $payload 2>$null
if ($LASTEXITCODE -gt 1) { $failures.Add('Privacy leak scan failed to execute.') }
if ($leaks) { $failures.Add("Private environment data found:`n$($leaks -join "`n")") }
if (Test-Path -LiteralPath (Join-Path $payload 'config\workbench.json')) { $failures.Add('Payload contains a machine-specific config/workbench.json.') }
if (-not (Test-Path -LiteralPath (Join-Path $payload 'docs\generated\api\lua-symbols.csv'))) { $failures.Add('Large exact-build API documentation is missing.') }
if (-not (Test-Path -LiteralPath (Join-Path $payload 'tools\cfr\cfr-0.152.jar'))) { $failures.Add('Bundled CFR is missing.') }
if (-not (Test-Path -LiteralPath (Join-Path $payload 'tools\bin\zed-assistant-mcp-windows-amd64.exe'))) { $failures.Add('Bundled Project Zomboid MCP is missing.') }
if (-not (Test-Path -LiteralPath (Join-Path $payload 'tools\mcp\zed-assistant-codex-rfc7591.patch'))) { $failures.Add('Reproducible Project Zomboid MCP patch is missing.') }
foreach ($skillName in @('project-zomboid-modding', 'project-zomboid-game-testing')) {
    if (-not (Test-Path -LiteralPath (Join-Path $payload "skill\$skillName\SKILL.md") -PathType Leaf)) {
        $failures.Add("Bundled Codex skill is missing: $skillName")
    }
}

if ($failures.Count -gt 0) { throw ($failures -join "`n`n") }

$smoke = Join-Path $env:TEMP ("pz-workbench-smoke-" + [guid]::NewGuid().ToString('N'))
$smokeApp = Join-Path $smoke 'app'
$smokeWorkspace = Join-Path $smoke 'workspace'
$smokeCodex = Join-Path $smoke 'codex'
try {
    New-Item -ItemType Directory -Force -Path $smoke, $smokeWorkspace, $smokeCodex | Out-Null
    'Existing author instructions must survive.' | Set-Content -LiteralPath (Join-Path $smokeWorkspace 'AGENTS.md') -Encoding UTF8
    Copy-Item -LiteralPath $payload -Destination $smokeApp -Recurse -Force
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $smokeApp 'install\Configure-PZWorkbench.ps1') -WorkbenchRoot $smokeApp -WorkspaceRoot $smokeWorkspace -CodexHome $smokeCodex -SkipIndex
    if ($LASTEXITCODE -ne 0) { throw 'Disposable configuration smoke failed.' }
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $smokeApp 'install\Configure-PZWorkbench.ps1') -WorkbenchRoot $smokeApp -WorkspaceRoot $smokeWorkspace -CodexHome $smokeCodex -SkipIndex
    if ($LASTEXITCODE -ne 0) { throw 'Idempotent configuration smoke failed.' }
    $agents = Get-Content -LiteralPath (Join-Path $smokeWorkspace 'AGENTS.md') -Raw
    if ($agents -notmatch 'Existing author instructions must survive') { throw 'Configuration replaced existing AGENTS.md content.' }
    if ([regex]::Matches($agents, '<!-- PZWB:BEGIN -->').Count -ne 1) { throw 'Managed AGENTS.md block is not idempotent.' }
    $skill = Get-Content -LiteralPath (Join-Path $smokeCodex 'skills\project-zomboid-modding\SKILL.md') -Raw
    if ($skill -match '\{\{WORKBENCH_ROOT\}\}') { throw 'Installed skill still contains a path placeholder.' }
    if ($skill -notmatch [regex]::Escape($smokeApp)) { throw 'Installed skill does not route to the installed workbench.' }
    foreach ($skillName in @('project-zomboid-modding', 'project-zomboid-game-testing')) {
        if (-not (Test-Path -LiteralPath (Join-Path $smokeCodex "skills\$skillName\.pz-workbench-managed") -PathType Leaf)) {
            throw "Managed skill marker is missing after setup: $skillName"
        }
    }
    $testingAgent = Get-Content -LiteralPath (Join-Path $smokeCodex 'skills\project-zomboid-game-testing\agents\openai.yaml') -Raw
    if ($testingAgent -notmatch 'allow_implicit_invocation:\s*false') {
        throw 'Optional game-testing skill is not explicitly opt-in.'
    }
    $config = Get-Content -LiteralPath (Join-Path $smokeApp 'config\workbench.json') -Raw | ConvertFrom-Json
    if ([string]$config.paths.repoRoot -ne $smokeWorkspace) { throw 'Configured workspace root is incorrect.' }
}
finally {
    Remove-Item -LiteralPath $smoke -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Output 'PZ Modding Workbench payload tests passed.'
