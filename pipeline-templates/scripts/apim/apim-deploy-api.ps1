param (
    $auth_token,
    $api_config_file,
    $project_base_path,
    $api_service_url,
    $api_version,
    $deployment_stage,
    $asr_url = "https://api-internal.sartorius.com/api-spec-repository"
)

# Read API config JSON file content
$apiConfig = Get-Content -Raw -Path "$($project_base_path)/$($api_config_file)" | ConvertFrom-Json

$apiName = $apiConfig.apiName

# Construct URLs
$deploymentEndpoint = "$asr_url/deployments/$apiName/"

# Prepare headers
$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = "Bearer $auth_token"
}

# Prepare request body as per API contract
$body = @{
    apiName = $apiName
    apiVersion = $api_version
    apiServiceUrl = $api_service_url
    stage = $deployment_stage
}

$jsonBody = $body | ConvertTo-Json -Depth 5

Write-Output "request body for create deployment: $jsonBody"

try
{
    # Try GET request
    Write-Output "Creating Deployment : $deploymentEndpoint"
    $createResponse = Invoke-RestMethod -Uri $deploymentEndpoint -Headers $headers -Method Post -Body $jsonBody -ContentType 'application/json' -ErrorAction Stop

    Write-Output "Deployment Status : $createResponse"
}
catch
{
    $originalError = $_  # Save the original error to throw later

    Write-Warning "POST failed: $( $originalError.Exception.Message )"

    if ($originalError.Exception.Response)
    {
        $statusCode = [int]$originalError.Exception.Response.StatusCode
        Write-Output "HTTP Status Code: $statusCode"
    }

    Write-Output "Falling back to GET request..."

    try
    {
        $getResponse = Invoke-RestMethod -Uri $deploymentEndpoint -Headers $headers -Method Get -ErrorAction Stop

        if ($getResponse -and $getResponse.Count -gt 0)
        {
            $latestDeployment = $getResponse[-1]  # Select last item
            Write-Output "Latest Deployment:"
            Write-Output "  API Name: $( $latestDeployment.apiName )"
            Write-Output "  Version: $( $latestDeployment.apiVersion )"
            Write-Output "  Stage: $( $latestDeployment.stage )"
            Write-Output "  Status: $( $latestDeployment.status )"
            Write-Output "  Deployment Started At: $( $latestDeployment.deploymentStartedAt )"
            Write-Output "  Deployment Output: $( $latestDeployment.deploymentOutput )"
        }
        else
        {
            Write-Warning "No deployment records found for API '$apiName'."
        }
    }
    catch
    {
        Write-Error "Error during GET fallback: $( $_.Exception.Message )"
    }
    throw $originalError  # Fail the pipeline after fallback

}