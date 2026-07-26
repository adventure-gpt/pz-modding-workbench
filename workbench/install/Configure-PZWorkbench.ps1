[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$WorkbenchRoot,
    [string]$WorkspaceRoot,
    [string]$GameRoot,
    [string]$CodexHome,
    [switch]$SkipIndex
)

$ErrorActionPreference = 'Stop'

function Resolve-FullPath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    return [System.IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($Path))
}

function Get-SteamRoots {
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($candidate in @(
        (Get-ItemPropertyValue 'HKCU:\Software\Valve\Steam' 'SteamPath' -ErrorAction SilentlyContinue),
        (Get-ItemPropertyValue 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' 'InstallPath' -ErrorAction SilentlyContinue),
        "${env:ProgramFiles(x86)}\Steam",
        "$env:ProgramFiles\Steam"
    )) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Container) -and -not $roots.Contains($candidate)) {
            $roots.Add((Resolve-FullPath $candidate))
        }
    }
    foreach ($root in @($roots)) {
        $libraries = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (-not (Test-Path -LiteralPath $libraries -PathType Leaf)) { continue }
        $text = Get-Content -LiteralPath $libraries -Raw
        foreach ($match in [regex]::Matches($text, '"path"\s+"([^"]+)"')) {
            $path = $match.Groups[1].Value -replace '\\\\', '\'
            if ((Test-Path -LiteralPath $path -PathType Container) -and -not $roots.Contains($path)) {
                $roots.Add((Resolve-FullPath $path))
            }
        }
    }
    return @($roots)
}

function Find-PZGameRoot {
    foreach ($steam in Get-SteamRoots) {
        $candidate = Join-Path $steam 'steamapps\common\ProjectZomboid'
        if (Test-Path -LiteralPath (Join-Path $candidate 'projectzomboid.jar') -PathType Leaf) { return $candidate }
    }
    return ''
}

function Find-ZombieBuddy([string]$WorkshopCache) {
    if (-not $WorkshopCache) { return '' }
    $known = Join-Path $WorkshopCache '3619862853\mods\ZombieBuddy'
    if (Test-Path -LiteralPath (Join-Path $known 'libs\ZombieBuddy.jar') -PathType Leaf) { return $known }
    foreach ($info in Get-ChildItem -LiteralPath $WorkshopCache -Filter 'mod.info' -Recurse -File -ErrorAction SilentlyContinue) {
        if ((Get-Content -LiteralPath $info.FullName -Raw) -match '(?m)^id=ZombieBuddy\s*$') {
            $root = Split-Path $info.FullName -Parent
            if (Test-Path -LiteralPath (Join-Path $root 'libs\ZombieBuddy.jar') -PathType Leaf) { return $root }
        }
    }
    return ''
}

function Set-ManagedAgentsBlock([string]$AgentsPath, [string]$Block) {
    $begin = '<!-- PZWB:BEGIN -->'
    $end = '<!-- PZWB:END -->'
    $existing = if (Test-Path -LiteralPath $AgentsPath) { Get-Content -LiteralPath $AgentsPath -Raw } else { '' }
    $pattern = '(?s)<!-- PZWB:BEGIN -->.*?<!-- PZWB:END -->'
    $updated = if ($existing -match $pattern) {
        [regex]::Replace($existing, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $Block }, 1)
    }
    elseif ([string]::IsNullOrWhiteSpace($existing)) { $Block + "`r`n" }
    else { $existing.TrimEnd() + "`r`n`r`n" + $Block + "`r`n" }
    if ($updated -ne $existing) {
        if ($existing) { Copy-Item -LiteralPath $AgentsPath -Destination "$AgentsPath.pzworkbench-backup-$(Get-Date -Format yyyyMMddHHmmss)" }
        $updated | Set-Content -LiteralPath $AgentsPath -Encoding UTF8
    }
}

$WorkbenchRoot = Resolve-FullPath $WorkbenchRoot
$WorkspaceRoot = Resolve-FullPath $(if ($WorkspaceRoot) { $WorkspaceRoot } else { Join-Path $env:USERPROFILE 'Zomboid\Workshop' })
$GameRoot = Resolve-FullPath $(if ($GameRoot) { $GameRoot } else { Find-PZGameRoot })
$CodexHome = Resolve-FullPath $(if ($CodexHome) { $CodexHome } elseif ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' })

if (-not (Test-Path -LiteralPath $WorkbenchRoot -PathType Container)) { throw "Workbench payload is missing: $WorkbenchRoot" }
if (-not $GameRoot -or -not (Test-Path -LiteralPath (Join-Path $GameRoot 'projectzomboid.jar') -PathType Leaf)) {
    throw 'Project Zomboid was not found. Re-run Configure PZ Modding Workbench and select the folder containing projectzomboid.jar.'
}

New-Item -ItemType Directory -Force -Path $WorkspaceRoot, $CodexHome | Out-Null
$zomboidUser = Join-Path $env:USERPROFILE 'Zomboid'
$steamApps = Split-Path (Split-Path $GameRoot -Parent) -Parent
$workshopCache = Join-Path $steamApps 'workshop\content\108600'
$zombieBuddy = Find-ZombieBuddy $workshopCache
$config = [ordered]@{
    schemaVersion = 2
    paths = [ordered]@{
        repoRoot = $WorkspaceRoot
        gameRoot = $GameRoot
        gameJar = Join-Path $GameRoot 'projectzomboid.jar'
        workshopCache = $workshopCache
        localMods = Join-Path $zomboidUser 'mods'
        zomboidUser = $zomboidUser
        projectZomboidJava = Join-Path $GameRoot 'jre64\bin\java.exe'
        zombieBuddy = $zombieBuddy
        zombieBuddyJar = if ($zombieBuddy) { Join-Path $zombieBuddy 'libs\ZombieBuddy.jar' } else { '' }
        cfrJar = Join-Path $WorkbenchRoot 'tools\cfr\cfr-0.152.jar'
    }
    sourceExclusions = @()
    policies = [ordered]@{
        sourceIsTruth = $true
        protectLiveRuntime = $true
        requireTurnRecord = $true
        requireExactBuildEvidence = $true
    }
}
$configDir = Join-Path $WorkbenchRoot 'config'
New-Item -ItemType Directory -Force -Path $configDir | Out-Null
$configPath = Join-Path $configDir 'workbench.json'
if (Test-Path -LiteralPath $configPath) { Copy-Item -LiteralPath $configPath -Destination "$configPath.backup-$(Get-Date -Format yyyyMMddHHmmss)" }
$config | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $configPath -Encoding UTF8

$agentsTemplate = (Get-Content -LiteralPath (Join-Path $WorkbenchRoot 'AGENTS.template.md') -Raw).Replace('{{WORKBENCH_ROOT}}', $WorkbenchRoot)
Set-ManagedAgentsBlock (Join-Path $WorkspaceRoot 'AGENTS.md') $agentsTemplate.Trim()

$skillNames = @('project-zomboid-modding', 'project-zomboid-game-testing')
$installedSkillPaths = New-Object System.Collections.Generic.List[string]
foreach ($skillName in $skillNames) {
    $skillSource = Join-Path $WorkbenchRoot "skill\$skillName"
    $skillTarget = Join-Path $CodexHome "skills\$skillName"
    if (-not (Test-Path -LiteralPath (Join-Path $skillSource 'SKILL.md') -PathType Leaf)) {
        throw "Bundled Codex skill is missing: $skillSource"
    }
    if (Test-Path -LiteralPath $skillTarget) {
        $backupRoot = Join-Path $CodexHome 'skill-backups'
        New-Item -ItemType Directory -Force -Path $backupRoot | Out-Null
        Copy-Item -LiteralPath $skillTarget -Destination (Join-Path $backupRoot "$skillName-$(Get-Date -Format yyyyMMddHHmmss)") -Recurse -Force
        Remove-Item -LiteralPath $skillTarget -Recurse -Force
    }
    Copy-Item -LiteralPath $skillSource -Destination $skillTarget -Recurse -Force
    foreach ($file in Get-ChildItem -LiteralPath $skillTarget -Recurse -File | Where-Object { $_.Extension -in @('.md', '.yaml', '.yml', '.ps1') }) {
        $content = (Get-Content -LiteralPath $file.FullName -Raw).Replace('{{WORKBENCH_ROOT}}', $WorkbenchRoot).Replace('{{WORKSPACE_ROOT}}', $WorkspaceRoot)
        $content | Set-Content -LiteralPath $file.FullName -Encoding UTF8
    }
    "Managed by PZ Modding Workbench at $WorkbenchRoot" | Set-Content -LiteralPath (Join-Path $skillTarget '.pz-workbench-managed') -Encoding UTF8
    $installedSkillPaths.Add($skillTarget)
}

$installState = [ordered]@{
    configuredAt = (Get-Date).ToString('o')
    workbenchRoot = $WorkbenchRoot
    workspaceRoot = $WorkspaceRoot
    gameRoot = $GameRoot
    codexHome = $CodexHome
    zombieBuddyDetected = [bool]$zombieBuddy
    managedSkills = $skillNames
}
New-Item -ItemType Directory -Force -Path (Join-Path $WorkbenchRoot 'state') | Out-Null
$installState | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $WorkbenchRoot 'state\installation.json') -Encoding UTF8

& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $WorkbenchRoot 'pz-workbench.ps1') doctor
if (-not $SkipIndex) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $WorkbenchRoot 'pz-workbench.ps1') index
}

Write-Output "PZ Modding Workbench configured at $WorkbenchRoot"
Write-Output "Codex skills installed: $($installedSkillPaths -join ', ')"
Write-Output "Source workspace: $WorkspaceRoot"
