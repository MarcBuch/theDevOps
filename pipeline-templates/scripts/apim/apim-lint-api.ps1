param (
    $auth_token,
    $api_config_file,
    $project_base_path,
    $fail_on_error = $true,
    $asr_url = "https://api-internal.sartorius.com/api-spec-repository",
    $output_file = "api-linting-results.xml"
)
Write-Host "Starting API linting..."

$lintingUrl = "$asr_url/lintings"
# Read API config JSON file content
$apiConfig = Get-Content -Raw -Path "$($project_base_path)/$($api_config_file)" | ConvertFrom-Json

# Read API Spec JSON file content
$apiSpecPath = "$($project_base_path)/$($apiConfig.apiSpecPath)"
$apiSpec = (Get-Content -Path $apiSpecPath -Raw -Encoding UTF8 | ForEach-Object { [regex]::Replace($_, '([^\u0000-\u007F])', { param($match) '\u{0:X4}' -f [int][char]$match.Value }) })


# Prepare headers
$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = "Bearer $auth_token"
}

# Prepare request body as per API contract
$body = @{
    spec = "$apiSpec"
}

# Do the web request for linting
try
{
#            -Headers $headers -Body ($body) `
    $response = Invoke-WebRequest -Uri $lintingUrl `
            -Headers $headers -Body ($body | ConvertTo-Json -Depth 100) `
            -Method Post

    $responseContent = $response.Content | ConvertFrom-Json
    Write-Host "Linting was performed successful with result: $($responseContent.passed)"
    Write-Host "Response content: $responseContent"
if ($responseContent.passed) {
    Write-Host "content passed"
}
elseif( -not $responseContent.passed)
{
    Write-Host "content did not pass"
}
else
{
    Write-Host "content is null"
}

Write-Host "preparing result"
    # call apim-prepare-linting-result.ps1 to prepare the linting result
    & "$PSScriptRoot\apim-prepare-linting-result.ps1" -Response $responseContent -TestResultsPath $output_file
Write-Host "done preparing result"

    if (-not $responseContent.passed -and $fail_on_error) {
        Write-Error "Linting failed. Check the 'Tests' tab for details."
        exit 1
    }


    Write-Host "Linting results saved to $output_file"
    exit 0
}
catch [System.Net.WebException]
{
    Write-Host "Linting was not successful!"
    # Handle WebException to access the response body
    $errorResponse = $_.Exception.Response
    if ($null -ne $errorResponse)
    {
        $reader = New-Object System.IO.StreamReader($errorResponse.GetResponseStream())
        $body = $reader.ReadToEnd()
        Write-Host "HTTP-Status: $([int]$errorResponse.StatusCode)"
        Write-Host "Error response body: $body"
    }
    else
    {
        Write-Host "No response body available."
    }
}
catch
{
    Write-Host "Linting was not successful: $_"
}



