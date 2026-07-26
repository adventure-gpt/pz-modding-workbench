[CmdletBinding()]
param(
    [datetime]$AfterUtc,
    [ValidateRange(0, 60)]
    [int]$WaitSeconds = 10,
    [ValidateRange(50, 5000)]
    [int]$PollMilliseconds = 250
)

$ErrorActionPreference = 'Stop'

function Resolve-FullPath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return '' }
    return [System.IO.Path]::GetFullPath(
        [Environment]::ExpandEnvironmentVariables($Path)
    )
}

function Get-SteamRoots {
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($candidate in @(
        (Get-ItemPropertyValue 'HKCU:\Software\Valve\Steam' 'SteamPath' -ErrorAction SilentlyContinue),
        (Get-ItemPropertyValue 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' 'InstallPath' -ErrorAction SilentlyContinue),
        "${env:ProgramFiles(x86)}\Steam",
        "$env:ProgramFiles\Steam"
    )) {
        if (-not $candidate) { continue }
        $resolved = Resolve-FullPath $candidate
        if ((Test-Path -LiteralPath $resolved -PathType Container) -and -not $roots.Contains($resolved)) {
            $roots.Add($resolved)
        }
    }

    foreach ($root in @($roots)) {
        $libraryFile = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (-not (Test-Path -LiteralPath $libraryFile -PathType Leaf)) { continue }
        $text = Get-Content -LiteralPath $libraryFile -Raw
        foreach ($match in [regex]::Matches($text, '"path"\s+"([^"]+)"')) {
            $resolved = Resolve-FullPath ($match.Groups[1].Value -replace '\\\\', '\')
            if ((Test-Path -LiteralPath $resolved -PathType Container) -and -not $roots.Contains($resolved)) {
                $roots.Add($resolved)
            }
        }
    }

    return @($roots)
}

function Get-PZScreenshots {
    $files = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    foreach ($root in Get-SteamRoots) {
        $userdata = Join-Path $root 'userdata'
        if (-not (Test-Path -LiteralPath $userdata -PathType Container)) { continue }
        foreach ($account in Get-ChildItem -LiteralPath $userdata -Directory -ErrorAction SilentlyContinue) {
            $screenshotDir = Join-Path $account.FullName '760\remote\108600\screenshots'
            if (-not (Test-Path -LiteralPath $screenshotDir -PathType Container)) { continue }
            foreach ($file in Get-ChildItem -LiteralPath $screenshotDir -File -ErrorAction SilentlyContinue) {
                if ($file.Extension -in @('.jpg', '.jpeg', '.png')) {
                    $files.Add($file)
                }
            }
        }
    }
    return @($files)
}

$requiresFreshFile = $PSBoundParameters.ContainsKey('AfterUtc')
$threshold = if ($requiresFreshFile) { $AfterUtc.ToUniversalTime() } else { [datetime]::MinValue }
$deadline = [datetime]::UtcNow.AddSeconds($WaitSeconds)

do {
    $candidate = Get-PZScreenshots |
        Where-Object { $_.LastWriteTimeUtc -gt $threshold } |
        Sort-Object LastWriteTimeUtc -Descending |
        Select-Object -First 1

    if ($candidate) {
        [ordered]@{
            path = $candidate.FullName
            lastWriteTimeUtc = $candidate.LastWriteTimeUtc.ToString('o')
            bytes = $candidate.Length
            fresh = $requiresFreshFile
        } | ConvertTo-Json
        exit 0
    }

    if ([datetime]::UtcNow -ge $deadline) { break }
    Start-Sleep -Milliseconds $PollMilliseconds
} while ($true)

if ($requiresFreshFile) {
    throw "No Project Zomboid Steam screenshot newer than $($threshold.ToString('o')) appeared within $WaitSeconds seconds."
}
throw 'No Project Zomboid Steam screenshot was found in any discovered Steam userdata directory.'
