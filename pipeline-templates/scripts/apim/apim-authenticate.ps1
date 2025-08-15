param (
    $client_id,
    $client_secret,
    $scope = "api://d301254f-534d-48b6-99f4-ccbbd28216aa/.default",
    $token_url = "https://login.microsoftonline.com/8c7a02b0-b409-4a14-8332-6772575f453b/oauth2/v2.0/token",
    $token_variable_name = "ACCESS_TOKEN"
)

Write-Output "Fetching access token..."
Write-Output "Token URL: $token_url"

if (-not $client_id -or -not $client_secret) {
    Write-Error "Missing required parameters: client_id and/or client_secret."
    exit 1
}

$body = @{
    grant_type = 'client_credentials'
    client_id = $client_id
    client_secret = $client_secret
    scope = $scope
}

try
{
    $response = (Invoke-RestMethod -Method Post -Uri $token_url -ContentType 'application/x-www-form-urlencoded' -Body $body)
    $accessToken = $response.access_token

    if ( [string]::IsNullOrEmpty($accessToken))
    {
        Write-Error "Failed to obtain access token. Response: $( $response | ConvertTo-Json -Depth 5 )"
        exit 1
    }

    Write-Output "Access token obtained successfully."

    # Set pipeline variable, mark as secret
    Write-Output "##vso[task.setvariable variable=$token_variable_name;issecret=true]$accessToken"
}
catch
{
    Write-Error "Error obtaining token: $_"
    exit 1
}