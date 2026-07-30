[CmdletBinding()]
param(
    [string]$WorkbenchRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$BaseUrl = 'http://localhost:18080',
    [string]$RawCommand
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
Add-Type -AssemblyName System.Web

function ConvertTo-Base64Url {
    param([byte[]]$Bytes)
    return [Convert]::ToBase64String($Bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}

function Read-JsonResponse {
    param([System.Net.Http.HttpResponseMessage]$Response)
    $body = $Response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    if (-not $Response.IsSuccessStatusCode) {
        throw "HTTP $([int]$Response.StatusCode): $body"
    }
    return $body | ConvertFrom-Json
}

function Read-McpResponse {
    param([string]$Body)
    $trimmed = $Body.Trim()
    if (-not $trimmed) {
        return $null
    }
    if ($trimmed.StartsWith('{')) {
        return $trimmed | ConvertFrom-Json
    }
    $dataLine = $trimmed -split "`r?`n" |
        Where-Object { $_.StartsWith('data:') } |
        Select-Object -First 1
    if (-not $dataLine) {
        throw "MCP response did not contain JSON data: $trimmed"
    }
    return $dataLine.Substring(5).Trim() | ConvertFrom-Json
}

$secretsPath = Join-Path $WorkbenchRoot 'state\pz-mcp\secrets.json'
$secrets = Get-Content -LiteralPath $secretsPath -Raw | ConvertFrom-Json
$redirectUri = 'http://127.0.0.1:49152/callback'

$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$handler.CookieContainer = [System.Net.CookieContainer]::new()
$client = [System.Net.Http.HttpClient]::new($handler)

try {
    $registrationPayload = @{
        redirect_uris = @($redirectUri)
        token_endpoint_auth_method = 'none'
        grant_types = @('authorization_code', 'refresh_token')
        response_types = @('code')
        client_name = 'PZ Workbench MCP Validation'
        scope = 'mcp:tools offline_access'
    } | ConvertTo-Json -Depth 4
    $registrationContent = [System.Net.Http.StringContent]::new(
        $registrationPayload,
        [Text.Encoding]::UTF8,
        'application/json'
    )
    $registrationResponse = $client.PostAsync(
        "$BaseUrl/auth/register",
        $registrationContent
    ).GetAwaiter().GetResult()
    $registration = Read-JsonResponse $registrationResponse

    $verifierBytes = New-Object byte[] 32
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($verifierBytes)
    $verifier = ConvertTo-Base64Url $verifierBytes
    $challengeBytes = [Security.Cryptography.SHA256]::Create().ComputeHash(
        [Text.Encoding]::ASCII.GetBytes($verifier)
    )
    $challenge = ConvertTo-Base64Url $challengeBytes
    $stateBytes = New-Object byte[] 16
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($stateBytes)
    $state = ConvertTo-Base64Url $stateBytes

    $authorizationUrl = "$BaseUrl/auth/authorize?" + (
        @(
            'response_type=code'
            'client_id=' + [uri]::EscapeDataString($registration.client_id)
            'state=' + [uri]::EscapeDataString($state)
            'code_challenge=' + [uri]::EscapeDataString($challenge)
            'code_challenge_method=S256'
            'redirect_uri=' + [uri]::EscapeDataString($redirectUri)
            'scope=' + [uri]::EscapeDataString('mcp:tools offline_access')
            'resource=' + [uri]::EscapeDataString("$BaseUrl/mcp")
        ) -join '&'
    )

    $current = [uri]$authorizationUrl
    $authorizationCode = $null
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
        if ([int]$response.StatusCode -lt 300 -or [int]$response.StatusCode -ge 400) {
            throw "OAuth authorization stopped at HTTP $([int]$response.StatusCode)."
        }
        $location = $response.Headers.Location
        $current = if ($location.IsAbsoluteUri) {
            $location
        }
        else {
            [uri]::new($current, $location)
        }
        if ($current.Host -eq '127.0.0.1') {
            $query = [System.Web.HttpUtility]::ParseQueryString($current.Query)
            if ($query['state'] -ne $state) {
                throw 'OAuth state did not match.'
            }
            $authorizationCode = $query['code']
            break
        }
    }
    if (-not $authorizationCode) {
        throw 'OAuth authorization did not return a code.'
    }

    $tokenFields = [System.Collections.Generic.Dictionary[string, string]]::new()
    $tokenFields['grant_type'] = 'authorization_code'
    $tokenFields['client_id'] = $registration.client_id
    $tokenFields['redirect_uri'] = $redirectUri
    $tokenFields['code'] = $authorizationCode
    $tokenFields['code_verifier'] = $verifier
    $tokenFields['resource'] = "$BaseUrl/mcp"
    $tokenContent = [System.Net.Http.FormUrlEncodedContent]::new($tokenFields)
    $tokenResponse = $client.PostAsync(
        "$BaseUrl/auth/token",
        $tokenContent
    ).GetAwaiter().GetResult()
    $token = Read-JsonResponse $tokenResponse

    $mcpHandler = [System.Net.Http.HttpClientHandler]::new()
    $mcpClient = [System.Net.Http.HttpClient]::new($mcpHandler)
    $mcpClient.DefaultRequestHeaders.Authorization = [System.Net.Http.Headers.AuthenticationHeaderValue]::new(
        'Bearer',
        $token.access_token
    )
    $null = $mcpClient.DefaultRequestHeaders.TryAddWithoutValidation(
        'Accept',
        'application/json, text/event-stream'
    )

    function Invoke-Mcp {
        param(
            [hashtable]$Payload,
            [string]$SessionId
        )
        $request = [System.Net.Http.HttpRequestMessage]::new(
            [System.Net.Http.HttpMethod]::Post,
            "$BaseUrl/mcp"
        )
        if ($SessionId) {
            $null = $request.Headers.TryAddWithoutValidation('Mcp-Session-Id', $SessionId)
        }
        $request.Content = [System.Net.Http.StringContent]::new(
            ($Payload | ConvertTo-Json -Depth 12),
            [Text.Encoding]::UTF8,
            'application/json'
        )
        $response = $mcpClient.SendAsync($request).GetAwaiter().GetResult()
        $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        if (-not $response.IsSuccessStatusCode) {
            throw "MCP HTTP $([int]$response.StatusCode): $body"
        }
        return @{
            response = Read-McpResponse $body
            session = if ($response.Headers.Contains('Mcp-Session-Id')) {
                ($response.Headers.GetValues('Mcp-Session-Id') | Select-Object -First 1)
            }
            else {
                $SessionId
            }
        }
    }

    $initialized = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 1
        method = 'initialize'
        params = @{
            protocolVersion = '2025-06-18'
            capabilities = @{}
            clientInfo = @{ name = 'PZWorkbenchValidation'; version = '1.0' }
        }
    }
    $sessionId = $initialized.session

    $null = Invoke-Mcp @{
        jsonrpc = '2.0'
        method = 'notifications/initialized'
        params = @{}
    } $sessionId

    $toolsResult = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 2
        method = 'tools/list'
        params = @{}
    } $sessionId

    $instancesResult = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 3
        method = 'tools/call'
        params = @{
            name = 'list-zomboid-instances'
            arguments = @{}
        }
    } $sessionId

    $statusResult = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 4
        method = 'tools/call'
        params = @{
            name = 'get-server-status'
            arguments = @{
                instanceId = 'general-mp'
            }
        }
    } $sessionId

    $configResult = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 5
        method = 'tools/call'
        params = @{
            name = 'read-zomboid-config'
            arguments = @{
                instanceId = 'general-mp'
                configType = 'server'
                keys = @('MaxPlayers', 'Mods', 'WorkshopItems', 'RCONPort')
            }
        }
    } $sessionId

    $logsResult = Invoke-Mcp @{
        jsonrpc = '2.0'
        id = 6
        method = 'tools/call'
        params = @{
            name = 'get-zomboid-game-logs'
            arguments = @{
                instanceId = 'general-mp'
                lines = 20
            }
        }
    } $sessionId

    $rawCommandResult = $null
    if ($RawCommand) {
        $rawCommandResult = Invoke-Mcp @{
            jsonrpc = '2.0'
            id = 7
            method = 'tools/call'
            params = @{
                name = 'execute-raw-admin-command'
                arguments = @{
                    instanceId = 'general-mp'
                    command = $RawCommand
                }
            }
        } $sessionId
    }

    [pscustomobject]@{
        Authenticated = $true
        ToolCount = @($toolsResult.response.result.tools).Count
        Tools = @($toolsResult.response.result.tools.name) -join ', '
        Instances = (
            @($instancesResult.response.result.content) |
                ForEach-Object { $_.text }
        ) -join "`n"
        ServerStatus = (
            @($statusResult.response.result.content) |
                ForEach-Object { $_.text }
        ) -join "`n"
        ConfigRead = (
            @($configResult.response.result.content) |
                ForEach-Object { $_.text }
        ) -join "`n"
        RecentServerLogs = (
            @($logsResult.response.result.content) |
                ForEach-Object { $_.text }
        ) -join "`n"
        RawCommandResult = if ($rawCommandResult) {
            (
                @($rawCommandResult.response.result.content) |
                    ForEach-Object { $_.text }
            ) -join "`n"
        }
        else {
            $null
        }
    } | Format-List
}
finally {
    if ($mcpClient) {
        $mcpClient.Dispose()
    }
    if ($mcpHandler) {
        $mcpHandler.Dispose()
    }
    $client.Dispose()
    $handler.Dispose()
}
