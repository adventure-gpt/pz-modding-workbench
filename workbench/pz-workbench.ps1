[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet('doctor', 'begin', 'finish', 'fingerprint', 'diff', 'upstream', 'decompile', 'document', 'index', 'search', 'contract', 'diagnostics', 'compatibility', 'regressions', 'zbspec-audit', 'test-mod', 'refresh', 'release-check')]
    [string]$Command = 'doctor',
    [string]$Task,
    [string]$Mod,
    [string[]]$Domains = @(),
    [switch]$Deep,
    [ValidateSet('game', 'zombiebuddy', 'all')]
    [string]$Target = 'all',
    [switch]$Force,
    [string]$Query,
    [string]$ClassName,
    [ValidateSet('game', 'zombiebuddy')]
    [string]$Source = 'game',
    [string]$Server,
    [string]$Outcome,
    [string]$AssumptionWrong,
    [string]$Evidence,
    [string]$Feedback,
    [string]$Missing,
    [string]$Regression,
    [string]$Uncertainty
)

$ErrorActionPreference = 'Stop'
$module = Join-Path $PSScriptRoot 'tools\PZWorkbench.psm1'
Import-Module $module -Force

switch ($Command) {
    'doctor' { Invoke-PZDoctor }
    'begin' {
        if ([string]::IsNullOrWhiteSpace($Task)) { throw 'begin requires -Task.' }
        Start-PZWorkbenchTurn -Task $Task -Mod $Mod -Domains $Domains
    }
    'finish' {
        Complete-PZWorkbenchTurn -Outcome $Outcome -AssumptionWrong $AssumptionWrong `
            -Evidence $Evidence -Feedback $Feedback -Missing $Missing `
            -Regression $Regression -Uncertainty $Uncertainty
    }
    'fingerprint' { Invoke-PZFingerprint -Deep:$Deep }
    'diff' { Compare-PZFingerprints }
    'upstream' { Update-PZUpstreamReferences }
    'decompile' { Invoke-PZDecompile -Target $Target -Force:$Force }
    'document' { Invoke-PZDocumentation }
    'index' { Invoke-PZSearchIndex }
    'search' {
        if ([string]::IsNullOrWhiteSpace($Query)) { throw 'search requires -Query.' }
        Search-PZWorkbench -Query $Query
    }
    'contract' {
        if ([string]::IsNullOrWhiteSpace($ClassName)) { throw 'contract requires -ClassName.' }
        Get-PZJavaContract -ClassName $ClassName -Source $Source
    }
    'diagnostics' { New-PZDiagnosticBundle -Mod $Mod -Server $Server }
    'compatibility' { Invoke-PZCompatibility }
    'regressions' { Invoke-PZRegressionAudit }
    'zbspec-audit' { Invoke-PZZBSpecAudit }
    'test-mod' {
        if ([string]::IsNullOrWhiteSpace($Mod)) { throw 'test-mod requires -Mod.' }
        Invoke-PZModTests -Mod $Mod
    }
    'refresh' {
        Invoke-PZFingerprint -Deep
        Update-PZUpstreamReferences
        Invoke-PZDecompile -Target all -Force:$Force
        Invoke-PZDocumentation
        Invoke-PZSearchIndex
        Invoke-PZCompatibility
        Invoke-PZRegressionAudit
        Invoke-PZZBSpecAudit
    }
    'release-check' {
        if ([string]::IsNullOrWhiteSpace($Mod)) { throw 'release-check requires -Mod.' }
        Invoke-PZReleaseCheck -Mod $Mod
    }
}
