[CmdletBinding()]
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments
)

$entry = '{{WORKBENCH_ROOT}}\pz-workbench.ps1'
if (-not (Test-Path -LiteralPath $entry)) { throw "Missing PZ workbench: $entry" }
& $entry @Arguments
exit $LASTEXITCODE
