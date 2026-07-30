[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [uri]$AuthorizationUrl,
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http

$secretsPath = Join-Path $WorkbenchRoot 'state\pz-mcp\secrets.json'
if (-not (Test-Path -LiteralPath $secretsPath)) {
    throw "Project Zomboid MCP secrets are missing: $secretsPath"
}

$secrets = Get-Content -LiteralPath $secretsPath -Raw | ConvertFrom-Json
$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$handler.CookieContainer = [System.Net.CookieContainer]::new()
$client = [System.Net.Http.HttpClient]::new($handler)

try {
    $current = $AuthorizationUrl
    for ($step = 0; $step -lt 8; $step++) {
        $request = [System.Net.Http.HttpRequestMessage]::new(
            [System.Net.Http.HttpMethod]::Get,
            $current
        )
        if ($current.Host -eq 'localhost' -and $current.AbsolutePath -eq '/auth/local') {
            $credentialBytes = [Text.Encoding]::UTF8.GetBytes(
                "workbench@localhost.test:$($secrets.admin_password)"
            )
            $request.Headers.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new(
                'Basic',
                [Convert]::ToBase64String($credentialBytes)
            )
        }

        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        if ([int]$response.StatusCode -ge 300 -and [int]$response.StatusCode -lt 400) {
            $location = $response.Headers.Location
            if (-not $location) {
                throw "OAuth redirect step $step did not include a Location header."
            }
            $current = if ($location.IsAbsoluteUri) {
                $location
            }
            else {
                [uri]::new($current, $location)
            }
            continue
        }

        if (-not $response.IsSuccessStatusCode) {
            $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
            throw "OAuth request failed with HTTP $([int]$response.StatusCode): $body"
        }

        Write-Output 'Project Zomboid MCP OAuth authorization completed.'
        exit 0
    }

    throw 'OAuth authorization exceeded the redirect limit.'
}
finally {
    $client.Dispose()
    $handler.Dispose()
}
