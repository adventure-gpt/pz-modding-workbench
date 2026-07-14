Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:WorkbenchRoot = Split-Path $PSScriptRoot -Parent
$script:ConfigPath = Join-Path $script:WorkbenchRoot 'config\workbench.json'

function Get-PZConfig {
    if (-not (Test-Path -LiteralPath $script:ConfigPath)) {
        throw "Missing workbench config: $script:ConfigPath"
    }
    return Get-Content -LiteralPath $script:ConfigPath -Raw | ConvertFrom-Json
}

function Get-PZSha256([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $null }
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Get-TextSha256([string]$Text) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
        return ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant()
    }
    finally { $sha.Dispose() }
}

function Write-PZJson([string]$Path, $Value) {
    $parent = Split-Path $Path -Parent
    if ($parent) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    $temp = "$Path.tmp"
    $Value | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath $temp -Encoding UTF8
    Move-Item -LiteralPath $temp -Destination $Path -Force
}

function Get-PZTool([string]$Name) {
    $command = Get-Command $Name -ErrorAction SilentlyContinue
    if ($null -ne $command) { return $command.Source }
    $bundled = switch ($Name) {
        'python' { Join-Path $script:WorkbenchRoot 'tools\runtime\python\python.exe' }
        'rg' { Join-Path $script:WorkbenchRoot 'tools\runtime\rg.exe' }
        default { $null }
    }
    if ($bundled -and (Test-Path -LiteralPath $bundled -PathType Leaf)) { return $bundled }
    return $null
}

function Get-PZOptionalString($Value) {
    if ($null -eq $Value) { return '' }
    return [string]$Value
}

function Get-PZProfileFiles {
    $root = Join-Path $script:WorkbenchRoot 'profiles\mods'
    if (-not (Test-Path -LiteralPath $root -PathType Container)) { return @() }
    return @(Get-ChildItem -LiteralPath $root -Filter '*.json' -File)
}

function Get-PZProperty($Object, [string]$Name, $Default = $null) {
    if ($null -ne $Object -and $Object.PSObject.Properties.Name -contains $Name) { return $Object.$Name }
    return $Default
}

function Get-PZProcessState {
    $names = @('ProjectZomboid64', 'ProjectZomboid32', 'ProjectZomboidServer', 'java', 'javaw')
    $rows = @()
    foreach ($process in Get-Process -ErrorAction SilentlyContinue) {
        if ($names -contains $process.ProcessName) {
            $rows += [ordered]@{
                name = $process.ProcessName
                id = $process.Id
                started = if ($process.StartTime) { $process.StartTime.ToString('o') } else { $null }
                path = try { $process.Path } catch { $null }
            }
        }
    }
    return $rows
}

function Get-PZGitState([string]$RepoRoot) {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    try { $inside = & git -C $RepoRoot rev-parse --is-inside-work-tree 2>$null }
    finally { $ErrorActionPreference = $previousPreference }
    if ($LASTEXITCODE -ne 0) { return @{ available = $false } }
    return [ordered]@{
        available = $true
        branch = (& git -C $RepoRoot branch --show-current).Trim()
        head = (& git -C $RepoRoot rev-parse HEAD).Trim()
        status = @(& git -C $RepoRoot status --short)
    }
}

function Get-PZJarManifestVersion([string]$JarPath) {
    if (-not (Test-Path -LiteralPath $JarPath)) { return $null }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($JarPath)
    try {
        $entry = $archive.GetEntry('META-INF/MANIFEST.MF')
        if ($null -eq $entry) { return $null }
        $reader = New-Object System.IO.StreamReader($entry.Open())
        try { $text = $reader.ReadToEnd() } finally { $reader.Dispose() }
        $match = [regex]::Match($text, '(?m)^Implementation-Version:\s*(.+)$')
        if ($match.Success) { return $match.Groups[1].Value.Trim() }
        return $null
    }
    finally { $archive.Dispose() }
}

function Get-PZEnvironmentSnapshot {
    $config = Get-PZConfig
    $gameRoot = [string]$config.paths.gameRoot
    $gameJar = [string]$config.paths.gameJar
    $zbJar = Get-PZOptionalString $config.paths.zombieBuddyJar
    $revisionPath = Join-Path $gameRoot 'SVNRevision.txt'
    return [ordered]@{
        capturedAt = (Get-Date).ToString('o')
        machine = $env:COMPUTERNAME
        game = [ordered]@{
            root = $gameRoot
            revision = if (Test-Path $revisionPath) { (Get-Content $revisionPath -Raw).Trim() } else { $null }
            jar = $gameJar
            sha256 = Get-PZSha256 $gameJar
            size = if (Test-Path $gameJar) { (Get-Item $gameJar).Length } else { $null }
        }
        zombieBuddy = [ordered]@{
            root = Get-PZOptionalString $config.paths.zombieBuddy
            jar = $zbJar
            version = Get-PZJarManifestVersion $zbJar
            sha256 = Get-PZSha256 $zbJar
            size = if (Test-Path $zbJar) { (Get-Item $zbJar).Length } else { $null }
        }
        tools = [ordered]@{
            projectZomboidJava = Get-PZOptionalString $config.paths.projectZomboidJava
            java = Get-PZTool 'java'
            javac = Get-PZTool 'javac'
            javap = Get-PZTool 'javap'
            jar = Get-PZTool 'jar'
            python = Get-PZTool 'python'
            rg = Get-PZTool 'rg'
            git = Get-PZTool 'git'
            node = Get-PZTool 'node'
            npm = Get-PZTool 'npm'
            gh = Get-PZTool 'gh'
            ruby = Get-PZTool 'ruby'
            rspec = Get-PZTool 'rspec'
            blender = Get-PZTool 'blender'
            ffmpeg = Get-PZTool 'ffmpeg'
            magick = Get-PZTool 'magick'
            cfr = [string]$config.paths.cfrJar
        }
        processes = @(Get-PZProcessState)
        git = Get-PZGitState ([string]$config.paths.repoRoot)
    }
}

function Invoke-PZDoctor {
    $config = Get-PZConfig
    $snapshot = Get-PZEnvironmentSnapshot
    $checks = @()
    foreach ($entry in @(
        @{ name = 'repoRoot'; path = [string]$config.paths.repoRoot; type = 'dir' },
        @{ name = 'gameRoot'; path = [string]$config.paths.gameRoot; type = 'dir' },
        @{ name = 'gameJar'; path = [string]$config.paths.gameJar; type = 'file' },
        @{ name = 'cfrJar'; path = [string]$config.paths.cfrJar; type = 'file' }
    )) {
        $ok = if ($entry.type -eq 'dir') { Test-Path -LiteralPath $entry.path -PathType Container } else { Test-Path -LiteralPath $entry.path -PathType Leaf }
        $checks += [ordered]@{ name = $entry.name; ok = [bool]$ok; path = $entry.path }
    }
    foreach ($tool in 'python', 'rg', 'git') {
        $path = Get-PZTool $tool
        $checks += [ordered]@{ name = "tool:$tool"; ok = [bool]$path; path = $path }
    }
    $java = @((Get-PZTool 'java'), (Get-PZOptionalString $config.paths.projectZomboidJava)) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
    $checks += [ordered]@{ name = 'tool:java'; ok = [bool]$java; path = $java }
    $zbJar = Get-PZOptionalString $config.paths.zombieBuddyJar
    $checks += [ordered]@{ name = 'optional:zombieBuddyJar'; ok = $true; path = if ($zbJar -and (Test-Path -LiteralPath $zbJar)) { $zbJar } else { 'not configured' } }
    $sourceAgents = Join-Path ([string]$config.paths.repoRoot) 'AGENTS.md'
    $checks += [ordered]@{
        name = 'agents-integration'
        ok = ((Test-Path -LiteralPath $sourceAgents) -and ((Get-Content -LiteralPath $sourceAgents -Raw) -match 'PZWB:BEGIN'))
        path = $sourceAgents
    }
    $checks += [ordered]@{ name = 'project-zomboid-java'; ok = (Test-Path -LiteralPath (Get-PZOptionalString $config.paths.projectZomboidJava) -PathType Leaf); path = Get-PZOptionalString $config.paths.projectZomboidJava }
    $result = [ordered]@{ snapshot = $snapshot; checks = $checks; healthy = -not ($checks.ok -contains $false) }
    $result | ConvertTo-Json -Depth 20
    if (-not $result.healthy) { throw 'Workbench doctor found failed checks.' }
}

function Start-PZWorkbenchTurn {
    param([Parameter(Mandatory)][string]$Task, [string]$Mod, [string[]]$Domains = @())
    $openDir = Join-Path $script:WorkbenchRoot 'turns\open'
    New-Item -ItemType Directory -Force -Path $openDir | Out-Null
    $current = Join-Path $openDir 'current.json'
    if (Test-Path $current) {
        $existing = Get-Content $current -Raw | ConvertFrom-Json
        throw "An open workbench turn already exists: $($existing.id) - $($existing.task)"
    }
    $id = (Get-Date).ToString('yyyyMMdd-HHmmss') + '-' + ([guid]::NewGuid().ToString('N').Substring(0, 8))
    $record = [ordered]@{
        id = $id
        task = $Task
        mod = if ([string]::IsNullOrWhiteSpace($Mod)) { $null } else { $Mod }
        domains = @($Domains)
        startedAt = (Get-Date).ToString('o')
        finishedAt = $null
        status = 'open'
        environment = Get-PZEnvironmentSnapshot
        retrospective = [ordered]@{
            outcome = ''
            assumptionWrong = ''
            evidence = ''
            feedback = ''
            missing = ''
            regression = ''
            uncertainty = ''
        }
    }
    Write-PZJson $current $record
    $report = Join-Path (Join-Path $script:WorkbenchRoot 'state') 'CURRENT_TURN.md'
    $refs = @('docs/core/OPERATING_PROTOCOL.md', 'docs/core/EVIDENCE_MODEL.md', 'docs/core/TEST_MATRIX.md')
    if ($Mod) { $refs += "docs/mods/$Mod.md" }
    $processNote = if ($record.environment.processes.Count -gt 0) { 'Project Zomboid/Java processes are active. Do not install or modify live runtime files without explicit permission.' } else { 'No Project Zomboid/Java runtime process was detected.' }
    @(
        '# Current PZ Workbench Turn', '',
        "- ID: $id", "- Task: $Task", "- Mod: $Mod", "- Started: $($record.startedAt)",
        "- Game revision: $($record.environment.game.revision)", "- Game JAR: $($record.environment.game.sha256)",
        "- ZombieBuddy: $($record.environment.zombieBuddy.version) / $($record.environment.zombieBuddy.sha256)",
        "- Runtime safety: $processNote", '', '## Required References',
        ($refs | ForEach-Object { "- $_" }), '',
        '## Before Editing', '- Record observable outcome and invariants.', '- Trace vanilla and existing mod paths.', '- Identify runtimes and authority.', '- Select tests now.'
    ) | Set-Content -LiteralPath $report -Encoding UTF8
    Write-Output "Started workbench turn $id"
    Write-Output $report
}

function Complete-PZWorkbenchTurn {
    param(
        [string]$Outcome, [string]$AssumptionWrong, [string]$Evidence,
        [string]$Feedback, [string]$Missing, [string]$Regression, [string]$Uncertainty
    )
    $required = [ordered]@{
        Outcome = $Outcome; AssumptionWrong = $AssumptionWrong; Evidence = $Evidence;
        Feedback = $Feedback; Missing = $Missing; Regression = $Regression; Uncertainty = $Uncertainty
    }
    $empty = @($required.GetEnumerator() | Where-Object { [string]::IsNullOrWhiteSpace([string]$_.Value) } | ForEach-Object Key)
    if ($empty.Count -gt 0) { throw ('finish requires non-empty: ' + ($empty -join ', ')) }
    $current = Join-Path $script:WorkbenchRoot 'turns\open\current.json'
    if (-not (Test-Path $current)) { throw 'No open workbench turn exists.' }
    $record = Get-Content $current -Raw | ConvertFrom-Json
    $record.status = 'complete'
    $record.finishedAt = (Get-Date).ToString('o')
    $record.retrospective.outcome = $Outcome
    $record.retrospective.assumptionWrong = $AssumptionWrong
    $record.retrospective.evidence = $Evidence
    $record.retrospective.feedback = $Feedback
    $record.retrospective.missing = $Missing
    $record.retrospective.regression = $Regression
    $record.retrospective.uncertainty = $Uncertainty
    $month = (Get-Date).ToString('yyyy-MM')
    $destDir = Join-Path $script:WorkbenchRoot "turns\$month"
    New-Item -ItemType Directory -Force -Path $destDir | Out-Null
    $jsonPath = Join-Path $destDir ($record.id + '.json')
    Write-PZJson $jsonPath $record
    $mdPath = Join-Path $destDir ($record.id + '.md')
    @(
        "# $($record.task)", '', "- Turn: $($record.id)", "- Mod: $($record.mod)",
        "- Started: $($record.startedAt)", "- Finished: $($record.finishedAt)", '',
        '## Outcome', $Outcome, '', '## Disproven Assumption', $AssumptionWrong, '',
        '## Decisive Evidence', $Evidence, '', '## Generalized Feedback', $Feedback, '',
        '## Missing Resources or Struggles', $Missing, '', '## Regression Coverage', $Regression, '',
        '## Remaining Uncertainty', $Uncertainty
    ) | Set-Content -LiteralPath $mdPath -Encoding UTF8
    Remove-Item -LiteralPath $current -Force
    Remove-Item -LiteralPath (Join-Path $script:WorkbenchRoot 'state\CURRENT_TURN.md') -Force -ErrorAction SilentlyContinue
    Write-Output "Completed workbench turn $($record.id)"
    Write-Output $mdPath
}

function Get-PZTreeFingerprint {
    param([string]$Path, [string]$ManifestPath, [switch]$Deep)
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return $null }
    $files = @(Get-ChildItem -LiteralPath $Path -Recurse -File | Sort-Object FullName)
    $lines = New-Object System.Collections.Generic.List[string]
    $rows = New-Object System.Collections.Generic.List[object]
    foreach ($file in $files) {
        $relative = $file.FullName.Substring($Path.Length).TrimStart('\').Replace('\', '/')
        $hash = if ($Deep) { Get-PZSha256 $file.FullName } else { $null }
        $line = "$relative|$($file.Length)|$($file.LastWriteTimeUtc.Ticks)|$hash"
        $lines.Add($line)
        if ($Deep) { $rows.Add([ordered]@{ path = $relative; size = $file.Length; sha256 = $hash }) }
    }
    if ($Deep -and $ManifestPath) { Write-PZJson $ManifestPath $rows }
    return [ordered]@{
        path = $Path
        files = $files.Count
        bytes = [long](($files | Measure-Object Length -Sum).Sum)
        mode = if ($Deep) { 'content' } else { 'metadata' }
        sha256 = Get-TextSha256 ($lines -join "`n")
        manifest = if ($Deep) { $ManifestPath } else { $null }
    }
}

function Invoke-PZFingerprint {
    param([switch]$Deep)
    $config = Get-PZConfig
    $stateDir = Join-Path $script:WorkbenchRoot 'state\manifests'
    New-Item -ItemType Directory -Force -Path $stateDir | Out-Null
    $snapshot = Get-PZEnvironmentSnapshot
    $zbRoot = Get-PZOptionalString $config.paths.zombieBuddy
    $zbDocs = if ($zbRoot) { Join-Path $zbRoot 'doc' } else { Join-Path $script:WorkbenchRoot 'state\optional-zombiebuddy-not-installed' }
    $snapshot.media = [ordered]@{
        lua = Get-PZTreeFingerprint (Join-Path ([string]$config.paths.gameRoot) 'media\lua') (Join-Path $stateDir 'vanilla-lua.json') -Deep:$Deep
        scripts = Get-PZTreeFingerprint (Join-Path ([string]$config.paths.gameRoot) 'media\scripts') (Join-Path $stateDir 'vanilla-scripts.json') -Deep:$Deep
        zombieBuddyDocs = Get-PZTreeFingerprint $zbDocs (Join-Path $stateDir 'zombiebuddy-docs.json') -Deep:$Deep
    }
    $path = Join-Path $script:WorkbenchRoot 'state\environment.json'
    Write-PZJson $path $snapshot
    $snapshotDir = Join-Path $script:WorkbenchRoot 'state\snapshots'
    New-Item -ItemType Directory -Force -Path $snapshotDir | Out-Null
    $pzShort = if ($snapshot.game.sha256) { $snapshot.game.sha256.Substring(0, 12) } else { 'missing' }
    $zbShort = if ($snapshot.zombieBuddy.sha256) { $snapshot.zombieBuddy.sha256.Substring(0, 12) } else { 'none' }
    $snapshotName = '{0}-pz-{1}-zb-{2}.json' -f (Get-Date).ToString('yyyyMMdd-HHmmss'), $pzShort, $zbShort
    Write-PZJson (Join-Path $snapshotDir $snapshotName) $snapshot
    $doc = Join-Path $script:WorkbenchRoot 'docs\generated\ENVIRONMENT.md'
    @(
        '# Exact Local Environment', '', "Generated: $($snapshot.capturedAt)", '',
        "- Project Zomboid revision: $($snapshot.game.revision)",
        "- Project Zomboid JAR SHA-256: $($snapshot.game.sha256)",
        "- ZombieBuddy version: $(if ($snapshot.zombieBuddy.version) { $snapshot.zombieBuddy.version } else { 'not installed' })",
        "- ZombieBuddy JAR SHA-256: $(if ($snapshot.zombieBuddy.sha256) { $snapshot.zombieBuddy.sha256 } else { 'not available' })",
        "- Vanilla Lua files: $($snapshot.media.lua.files); tree fingerprint: $($snapshot.media.lua.sha256)",
        "- Vanilla script files: $($snapshot.media.scripts.files); tree fingerprint: $($snapshot.media.scripts.sha256)",
        "- ZombieBuddy docs fingerprint: $(if ($snapshot.media.zombieBuddyDocs) { $snapshot.media.zombieBuddyDocs.sha256 } else { 'not available' })", '',
        'This file describes the exact artifacts used by generated documentation. Regenerate it after game or dependency updates.'
    ) | Set-Content -LiteralPath $doc -Encoding UTF8
    $toolDoc = Join-Path $script:WorkbenchRoot 'docs\generated\TOOLCHAIN.md'
    $toolLines = @('# Local Toolchain Inventory', '', "Generated: $($snapshot.capturedAt)", '', '| Tool | Resolved path | Required |', '| --- | --- | --- |')
    foreach ($entry in $snapshot.tools.GetEnumerator()) {
        $name = [string]$entry.Key
        $required = $name -in @('projectZomboidJava', 'java', 'javac', 'javap', 'jar', 'python', 'rg', 'git', 'cfr')
        $toolLines += "| $name | $($entry.Value) | $required |"
    }
    $toolLines += @('', 'Use the bundled Project Zomboid Java runtime for game-compatible smoke harnesses. Use the resolved development JDK for compilation, `javap`, and JAR tooling. Optional content tools are recorded when available but do not fail the core doctor.')
    $toolLines | Set-Content -LiteralPath $toolDoc -Encoding UTF8
    Write-Output $path
    Write-Output $doc
    Write-Output $toolDoc
}

function Compare-PZFingerprints {
    $snapshots = @(Get-ChildItem -LiteralPath (Join-Path $script:WorkbenchRoot 'state\snapshots') -Filter '*.json' -File | Sort-Object LastWriteTime)
    if ($snapshots.Count -lt 2) { throw 'At least two fingerprint snapshots are required.' }
    $before = Get-Content $snapshots[-2].FullName -Raw | ConvertFrom-Json
    $after = Get-Content $snapshots[-1].FullName -Raw | ConvertFrom-Json
    $rows = @(
        [ordered]@{ artifact = 'Project Zomboid JAR'; before = $before.game.sha256; after = $after.game.sha256; changed = ($before.game.sha256 -ne $after.game.sha256) },
        [ordered]@{ artifact = 'ZombieBuddy JAR'; before = $before.zombieBuddy.sha256; after = $after.zombieBuddy.sha256; changed = ($before.zombieBuddy.sha256 -ne $after.zombieBuddy.sha256) },
        [ordered]@{ artifact = 'Vanilla Lua tree'; before = $before.media.lua.sha256; after = $after.media.lua.sha256; changed = ($before.media.lua.sha256 -ne $after.media.lua.sha256) },
        [ordered]@{ artifact = 'Vanilla scripts tree'; before = $before.media.scripts.sha256; after = $after.media.scripts.sha256; changed = ($before.media.scripts.sha256 -ne $after.media.scripts.sha256) },
        [ordered]@{ artifact = 'ZombieBuddy docs tree'; before = $before.media.zombieBuddyDocs.sha256; after = $after.media.zombieBuddyDocs.sha256; changed = ($before.media.zombieBuddyDocs.sha256 -ne $after.media.zombieBuddyDocs.sha256) }
    )
    $doc = Join-Path $script:WorkbenchRoot 'docs\generated\UPDATE_DIFF.md'
    $lines = @('# Exact Artifact Update Diff', '', "Before: $($snapshots[-2].Name)", "After: $($snapshots[-1].Name)", '', '| Artifact | Changed | Before | After |', '| --- | --- | --- | --- |')
    foreach ($row in $rows) { $lines += "| $($row.artifact) | $($row.changed) | $($row.before) | $($row.after) |" }
    $lines += @('', 'Any changed artifact invalidates derived documentation and applicable API assumptions until fingerprinting, decompilation, documentation, indexing, and regression tests are rerun.')
    $lines | Set-Content -LiteralPath $doc -Encoding UTF8
    $rows | ConvertTo-Json -Depth 5
}

function Update-PZUpstreamReferences {
    $config = Get-PZConfig
    $cache = Join-Path $script:WorkbenchRoot 'cache\upstream'
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    $sources = @(
        [ordered]@{ name = 'ZombieBuddy'; url = 'https://github.com/zed-0xff/ZombieBuddy.git' },
        [ordered]@{ name = 'ZBSpec'; url = 'https://github.com/zed-0xff/ZBSpec.git' }
    )
    $commits = [ordered]@{}
    foreach ($source in $sources) {
        $path = Join-Path $cache $source.name
        if (-not (Test-Path (Join-Path $path '.git'))) {
            & git clone --depth 1 $source.url $path
            if ($LASTEXITCODE -ne 0) { throw "Failed to clone $($source.name)." }
        }
        else {
            & git -C $path pull --ff-only
            if ($LASTEXITCODE -ne 0) { throw "Failed to update $($source.name)." }
        }
        $commits[$source.name] = (& git -C $path rev-parse HEAD).Trim()
    }
    $zbDest = Join-Path $script:WorkbenchRoot 'docs\upstream\zombiebuddy'
    $specDest = Join-Path $script:WorkbenchRoot 'docs\upstream\zbspec'
    New-Item -ItemType Directory -Force -Path $zbDest, $specDest | Out-Null
    $installedDocs = Join-Path (Get-PZOptionalString $config.paths.zombieBuddy) 'doc'
    if (Test-Path -LiteralPath $installedDocs -PathType Container) {
        Copy-Item -Path (Join-Path $installedDocs '*') -Destination $zbDest -Force
    }
    elseif (Test-Path -LiteralPath (Join-Path $cache 'ZombieBuddy\doc') -PathType Container) {
        Copy-Item -Path (Join-Path $cache 'ZombieBuddy\doc\*') -Destination $zbDest -Force
    }
    Copy-Item -LiteralPath (Join-Path $cache 'ZombieBuddy\README.md') -Destination (Join-Path $zbDest 'UPSTREAM_README.md') -Force
    Copy-Item -LiteralPath (Join-Path $cache 'ZBSpec\README.md') -Destination (Join-Path $specDest 'README.md') -Force
    $manifest = [ordered]@{
        capturedAt = (Get-Date).ToString('o')
        installedZombieBuddyVersion = (Get-PZEnvironmentSnapshot).zombieBuddy.version
        installedZombieBuddySha256 = Get-PZSha256 (Get-PZOptionalString $config.paths.zombieBuddyJar)
        zombieBuddyUpstreamCommit = $commits.ZombieBuddy
        zbSpecUpstreamCommit = $commits.ZBSpec
        sources = @('https://github.com/zed-0xff/ZombieBuddy', 'https://github.com/zed-0xff/ZBSpec')
    }
    Write-PZJson (Join-Path $script:WorkbenchRoot 'docs\upstream\UPSTREAM_MANIFEST.json') $manifest
    $manifest | ConvertTo-Json -Depth 10
}

function Invoke-CfrDecompile {
    param([string]$Name, [string]$JarPath, [string]$OutputRoot, [switch]$Force)
    $config = Get-PZConfig
    $hash = Get-PZSha256 $JarPath
    if (-not $hash) { throw "Missing JAR: $JarPath" }
    $target = Join-Path $OutputRoot "$Name-$($hash.Substring(0, 16))"
    $marker = Join-Path $target '.complete.json'
    if ((Test-Path $marker) -and -not $Force) {
        Write-Output "Using cached decompilation: $target"
        return $target
    }
    if ($Force -and (Test-Path $target)) { Remove-Item -LiteralPath $target -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    $log = Join-Path $target 'cfr.log'
    $java = @((Get-PZTool 'java'), (Get-PZOptionalString $config.paths.projectZomboidJava)) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
    if (-not $java) { throw 'java is unavailable.' }
    $argumentLine = '-Xmx6g -jar "{0}" "{1}" --outputdir "{2}" --silent true' -f `
        ([string]$config.paths.cfrJar), $JarPath, $target
    $process = Start-Process -FilePath $java -ArgumentList $argumentLine -NoNewWindow -Wait -PassThru -RedirectStandardOutput $log -RedirectStandardError ($log + '.err')
    if ($process.ExitCode -ne 0) { throw "CFR failed for $Name with exit code $($process.ExitCode). See $log.err" }
    $javaCount = @(Get-ChildItem -LiteralPath $target -Recurse -Filter '*.java' -File -ErrorAction SilentlyContinue).Count
    if ($javaCount -eq 0) { throw "CFR produced no Java files for $Name. See $log.err" }
    Write-PZJson $marker ([ordered]@{ name = $Name; jar = $JarPath; sha256 = $hash; javaFiles = $javaCount; completedAt = (Get-Date).ToString('o'); cfr = [string]$config.paths.cfrJar })
    Write-Output "Decompiled $Name to $target"
    return $target
}

function Invoke-PZDecompile {
    param([ValidateSet('game', 'zombiebuddy', 'all')][string]$Target = 'all', [switch]$Force)
    $config = Get-PZConfig
    $cache = Join-Path $script:WorkbenchRoot 'cache\decompiled'
    New-Item -ItemType Directory -Force -Path $cache | Out-Null
    if ($Target -in @('game', 'all')) { Invoke-CfrDecompile 'projectzomboid' ([string]$config.paths.gameJar) $cache -Force:$Force | Out-Null }
    if ($Target -in @('zombiebuddy', 'all')) {
        $zbJar = Get-PZOptionalString $config.paths.zombieBuddyJar
        if ($zbJar -and (Test-Path -LiteralPath $zbJar -PathType Leaf)) {
            Invoke-CfrDecompile 'zombiebuddy' $zbJar $cache -Force:$Force | Out-Null
        }
        elseif ($Target -eq 'zombiebuddy') { throw 'ZombieBuddy is not installed or configured.' }
        else { Write-Warning 'ZombieBuddy is not installed; skipped its optional decompilation.' }
    }
}

function Invoke-PZDocumentation {
    $python = Get-PZTool 'python'
    if (-not $python) { throw 'python is unavailable.' }
    & $python (Join-Path $PSScriptRoot 'generate_docs.py') --workbench $script:WorkbenchRoot
    if ($LASTEXITCODE -ne 0) { throw 'Documentation generation failed.' }
}

function Invoke-PZSearchIndex {
    $python = Get-PZTool 'python'
    & $python (Join-Path $PSScriptRoot 'build_index.py') --workbench $script:WorkbenchRoot
    if ($LASTEXITCODE -ne 0) { throw 'Search index generation failed.' }
}

function Search-PZWorkbench {
    param([Parameter(Mandatory)][string]$Query)
    $python = Get-PZTool 'python'
    & $python (Join-Path $PSScriptRoot 'build_index.py') --workbench $script:WorkbenchRoot --query $Query
    if ($LASTEXITCODE -ne 0) { throw 'Search failed.' }
}

function Get-PZJavaContract {
    param([Parameter(Mandatory)][string]$ClassName, [ValidateSet('game', 'zombiebuddy')][string]$Source = 'game')
    $config = Get-PZConfig
    $jar = if ($Source -eq 'game') { [string]$config.paths.gameJar } else { [string]$config.paths.zombieBuddyJar }
    $javap = Get-PZTool 'javap'
    if (-not $javap) { throw 'javap is unavailable.' }
    $output = & $javap -classpath $jar -public -s $ClassName 2>&1
    if ($LASTEXITCODE -ne 0) { throw "javap failed for $ClassName`: $($output -join ' ')" }
    $dir = Join-Path $script:WorkbenchRoot 'docs\generated\contracts'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $safe = ($ClassName -replace '[^A-Za-z0-9_.-]', '_')
    $path = Join-Path $dir "$Source-$safe.txt"
    @("# Source JAR: $jar", "# SHA-256: $(Get-PZSha256 $jar)", "# Generated: $((Get-Date).ToString('o'))", '') + $output | Set-Content -LiteralPath $path -Encoding UTF8
    Get-Content $path
}

function New-PZDiagnosticBundle {
    param([string]$Mod, [string]$Server)
    $config = Get-PZConfig
    $id = (Get-Date).ToString('yyyyMMdd-HHmmss')
    $dir = Join-Path $script:WorkbenchRoot "state\diagnostics\$id"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $userRoot = [string]$config.paths.zomboidUser
    foreach ($name in 'console.txt', 'coop-console.txt') {
        $source = Join-Path $userRoot $name
        if (Test-Path $source) { Copy-Item -LiteralPath $source -Destination (Join-Path $dir $name) }
    }
    $logs = Join-Path $userRoot 'Logs'
    if (Test-Path $logs) {
        foreach ($file in Get-ChildItem -LiteralPath $logs -File | Sort-Object LastWriteTime -Descending | Select-Object -First 10) {
            Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $dir $file.Name)
        }
    }
    if ($Server) {
        $ini = Join-Path $userRoot "Server\$Server.ini"
        if (Test-Path $ini) {
            Select-String -LiteralPath $ini -Pattern '^(Mods|WorkshopItems|Map|LuaChecksum|DoLuaChecksum)=' | ForEach-Object Line | Set-Content -LiteralPath (Join-Path $dir "$Server-mod-state.txt") -Encoding UTF8
        }
    }
    $meta = [ordered]@{ capturedAt = (Get-Date).ToString('o'); mod = $Mod; server = $Server; environment = Get-PZEnvironmentSnapshot }
    Write-PZJson (Join-Path $dir 'diagnostic-metadata.json') $meta
    Write-Output $dir
}

function Invoke-PZCompatibility {
    $python = Get-PZTool 'python'
    & $python (Join-Path $PSScriptRoot 'analyze_mods.py') --workbench $script:WorkbenchRoot
    if ($LASTEXITCODE -ne 0) { throw 'Compatibility analysis failed.' }
}

function Invoke-PZZBSpecAudit {
    $upstream = Join-Path $script:WorkbenchRoot 'cache\upstream\ZBSpec'
    if (-not (Test-Path (Join-Path $upstream 'lib\zbspec\game_launcher.rb'))) {
        throw 'ZBSpec upstream checkout is missing. Run the upstream command first.'
    }
    $ruby = Get-PZTool 'ruby'
    $rspec = Get-PZTool 'rspec'
    $launcher = Get-Content (Join-Path $upstream 'lib\zbspec\game_launcher.rb') -Raw
    $windowsLaunchImplemented = ($launcher -notmatch 'def find_executable[\s\S]*?else\s*# Windows/Linux\s*raise "TBD"')
    $unitExit = $null
    $unitLog = Join-Path $script:WorkbenchRoot 'state\zbspec-rspec.log'
    if ($ruby -and $rspec) {
        Push-Location $upstream
        try {
            & $rspec --format progress *> $unitLog
            $unitExit = $LASTEXITCODE
        }
        finally { Pop-Location }
    }
    $result = [ordered]@{
        checkedAt = (Get-Date).ToString('o')
        upstreamCommit = if (Test-Path (Join-Path $upstream '.git')) { (& git -C $upstream rev-parse HEAD).Trim() } else { $null }
        ruby = $ruby
        rspec = $rspec
        unitExitCode = $unitExit
        unitLog = $unitLog
        windowsRuntimeLaunchImplemented = $windowsLaunchImplemented
        realRuntimeReady = [bool]($ruby -and $windowsLaunchImplemented)
        note = if (-not $windowsLaunchImplemented) { 'The pinned upstream launcher still raises TBD on Windows. Use the repository real-client/dedicated smoke harnesses; do not claim ZBSpec runtime coverage.' } else { 'Windows launcher path is present; perform a disposable runtime smoke before relying on it.' }
    }
    Write-PZJson (Join-Path $script:WorkbenchRoot 'state\zbspec-audit.json') $result
    $result | ConvertTo-Json -Depth 10
}

function Invoke-PZModTests {
    param([Parameter(Mandatory)][string]$Mod)
    $config = Get-PZConfig
    $profile = Get-ProfileByName $Mod
    $repo = [string]$config.paths.repoRoot
    $commands = @(Get-PZProperty $profile 'tests' @())
    if ($commands.Count -eq 0) { throw "$($profile.name) has no test commands recorded in its profile." }
    $results = @()
    foreach ($entry in $commands) {
        $path = Join-Path $repo ([string]$entry.path)
        if (-not (Test-Path -LiteralPath $path)) { throw "Missing test command: $path" }
        $started = Get-Date
        if ($path.EndsWith('.ps1', [StringComparison]::OrdinalIgnoreCase)) {
            & powershell -NoProfile -ExecutionPolicy Bypass -File $path @($entry.arguments)
        }
        else {
            & $path @($entry.arguments)
        }
        $exit = $LASTEXITCODE
        $results += [ordered]@{ name = $entry.name; path = $path; exitCode = $exit; elapsedSeconds = [math]::Round(((Get-Date) - $started).TotalSeconds, 2) }
        if ($exit -ne 0) { throw "$($profile.name) test failed: $($entry.name) (exit $exit)" }
    }
    $record = [ordered]@{ mod = $profile.name; testedAt = (Get-Date).ToString('o'); results = $results }
    $safe = ([string]$profile.name -replace '[^A-Za-z0-9.-]', '-')
    Write-PZJson (Join-Path $script:WorkbenchRoot "state\mod-tests\$safe.json") $record
    $record | ConvertTo-Json -Depth 10
}

function Get-ProfileByName([string]$Mod) {
    $profiles = Get-PZProfileFiles
    foreach ($file in $profiles) {
        $profile = Get-Content $file.FullName -Raw | ConvertFrom-Json
        $name = Get-PZProperty $profile 'name' ''
        $source = Get-PZProperty $profile 'source' ''
        $modIds = @(Get-PZProperty $profile 'modIds' @())
        if ($file.BaseName -ieq $Mod -or $name -ieq $Mod -or $source -ieq $Mod -or ($modIds -contains $Mod)) { return $profile }
    }
    throw "Unknown mod profile: $Mod"
}

function Invoke-PZRegressionAudit {
    $config = Get-PZConfig
    $repo = [string]$config.paths.repoRoot
    $failures = @()
    $warnings = @()
    foreach ($file in Get-PZProfileFiles) {
        $profile = Get-Content $file.FullName -Raw | ConvertFrom-Json
        $name = Get-PZProperty $profile 'name' $file.BaseName
        $source = Get-PZProperty $profile 'source' ''
        if (-not $source) { continue }
        $root = Join-Path $repo ([string]$source)
        if (-not (Test-Path -LiteralPath $root -PathType Container)) { continue }
        $java = Get-PZProperty $profile 'java' $null
        if ($java -and (Get-PZProperty $java 'rejectSidecar' $false)) {
            $sidecars = @(Get-ChildItem -LiteralPath $root -Recurse -Filter '*.jar.zbs' -File -ErrorAction SilentlyContinue)
            if ($sidecars.Count -gt 0) { $failures += "$name contains forbidden signature sidecar(s): $($sidecars.FullName -join ', ')" }
        }
        foreach ($audit in @(Get-PZProperty $profile 'audits' @())) {
            $pattern = Get-PZProperty $audit 'pattern' ''
            $glob = Get-PZProperty $audit 'glob' '*.lua'
            if (-not $pattern) { continue }
            foreach ($sourceFile in Get-ChildItem -LiteralPath $root -Recurse -File -Filter $glob -ErrorAction SilentlyContinue) {
                $matches = Select-String -LiteralPath $sourceFile.FullName -Pattern $pattern -ErrorAction SilentlyContinue
                if ($matches) { $failures += "$name audit '$((Get-PZProperty $audit 'name' 'custom'))' failed: $($sourceFile.FullName):$($matches[0].LineNumber)" }
            }
        }
    }
    foreach ($source in Get-ChildItem -LiteralPath $repo -Directory) {
        if ($source.Name -match '^(PZWorkbench|_.*|CFC-|DCT-|dist$)') { continue }
        foreach ($file in Get-ChildItem -LiteralPath $source.FullName -Recurse -File -Filter '*.lua' -ErrorAction SilentlyContinue) {
            $matches = Select-String -LiteralPath $file.FullName -Pattern '(?<![A-Za-z0-9_\.])next\s*\(' -ErrorAction SilentlyContinue
            if ($matches) { $warnings += "Bare next() may be unavailable in B42 Kahlua: $($file.FullName):$($matches[0].LineNumber)" }
        }
    }
    $rg = Get-PZTool 'rg'
    if (-not $rg) { throw 'ripgrep is unavailable.' }
    $secretMatches = & $rg -n --hidden --glob '!PZWorkbench/archive/**' --glob '!PZWorkbench/cache/**' --glob '!*.jar' '(BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|zbsPrivateKey|PRIVATE_KEY\s*=|\.signing[\\/].*private)' $repo 2>$null
    $rgExit = $LASTEXITCODE
    if ($rgExit -gt 1) { $failures += "Secret scan failed with rg exit code $rgExit." }
    if ($secretMatches) { $failures += @($secretMatches | ForEach-Object { "Potential private key material: $_" }) }
    $result = [ordered]@{ generatedAt = (Get-Date).ToString('o'); failures = $failures; warnings = $warnings; passed = ($failures.Count -eq 0) }
    Write-PZJson (Join-Path $script:WorkbenchRoot 'state\regressions.json') $result
    $result | ConvertTo-Json -Depth 10
    if (-not $result.passed) { throw 'Historical regression audit failed.' }
    $global:LASTEXITCODE = 0
}

function Invoke-PZReleaseCheck {
    param([Parameter(Mandatory)][string]$Mod)
    $config = Get-PZConfig
    $profile = Get-ProfileByName $Mod
    $source = Get-PZProperty $profile 'source' ''
    if (-not $source) { throw "$Mod has no source folder in its profile." }
    $root = Join-Path ([string]$config.paths.repoRoot) ([string]$source)
    if (-not (Test-Path $root)) { throw "Missing source folder: $root" }
    $issues = @()
    $infos = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'mod.info')
    if ($infos.Count -eq 0) { $issues += 'No mod.info found.' }
    $workshop = Join-Path $root 'workshop.txt'
    if (-not (Test-Path $workshop)) { $issues += 'No workshop.txt found.' }
    $java = Get-PZProperty $profile 'java' $null
    if ($java -and (Get-PZProperty $java 'rejectSidecar' $false)) {
        $sidecars = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.jar.zbs')
        if ($sidecars.Count -gt 0) { $issues += 'Unsigned release profile contains .jar.zbs.' }
    }
    if (Test-Path $workshop) {
        $description = Get-Content $workshop -Raw
        if ($description -match '(?m)^Workshop ID:' -or $description -match '(?m)^Mod ID:') { $issues += 'workshop.txt manually includes Workshop/Mod ID lines.' }
    }
    $open = Join-Path $script:WorkbenchRoot 'turns\open\current.json'
    if (Test-Path $open) { $issues += 'A workbench turn is still open; finish it before release.' }
    $result = [ordered]@{ mod = (Get-PZProperty $profile 'name' $Mod); source = $root; checkedAt = (Get-Date).ToString('o'); issues = $issues; passed = ($issues.Count -eq 0) }
    $result | ConvertTo-Json -Depth 10
    if (-not $result.passed) { throw 'Release check failed.' }
}

Export-ModuleMember -Function Invoke-PZDoctor, Start-PZWorkbenchTurn, Complete-PZWorkbenchTurn, Invoke-PZFingerprint, Compare-PZFingerprints, Update-PZUpstreamReferences, Invoke-PZDecompile, Invoke-PZDocumentation, Invoke-PZSearchIndex, Search-PZWorkbench, Get-PZJavaContract, New-PZDiagnosticBundle, Invoke-PZCompatibility, Invoke-PZRegressionAudit, Invoke-PZZBSpecAudit, Invoke-PZModTests, Invoke-PZReleaseCheck
