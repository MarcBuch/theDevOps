param (
    $auth_token,
    $api_config_file,
    $project_base_path,
    $api_version,
    $asr_url = "https://api-internal.sartorius.com/api-spec-repository"
)

function ApiSpecExists(
        [Parameter(Mandatory = $true)]
        $apiSpecUrl,
        [Parameter(Mandatory = $true)]
        $headers
)
{
    try
    {
        Write-Host "Checking if API spec exists at: $apiSpecUrl"
        Invoke-WebRequest -Uri $apiSpecUrl -Headers $headers -Method Get
        return $true
    }
    catch
    {
        if ($null -ne $_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404)
        {
            return $false
        }
        throw $_
    }
}

function AddNewApiSpec(
        [Parameter(Mandatory = $true)]
        $url,
        [Parameter(Mandatory = $true)]
        $body,
        [Parameter(Mandatory = $true)]
        $headers
)
{
    try
    {
        $result = Invoke-WebRequest -Uri $url -Headers $headers -Body $body -Method Post
        return $(if($result.StatusCode -eq 200) { 0 } else { 1 } )
    }
    catch
    {
        Write-Host "Failed to create API spec: $($_.Exception.Response | ConvertTo-Json -Depth 5)"
        Write-Host "Response Body: $(if ($_.Exception.Response) { $stream = $_.Exception.Response.GetResponseStream(); $reader = New-Object System.IO.StreamReader($stream); $reader.ReadToEnd(); $reader.Close() })"
        return 1
    }
}


function UpdateApiSpec(
        [Parameter(Mandatory = $true)]
        $url,
        [Parameter(Mandatory = $true)]
        $body,
        [Parameter(Mandatory = $true)]
        $headers
)
{
    try
    {
        $result = Invoke-WebRequest -Uri $url -Headers $headers -Body $body -Method Put -TimeoutSec 10
        return $(if($result.StatusCode -eq 200) { 0 } else { 1 } )
    }
    catch
    {
        Write-Host "Failed to update API spec: $($_.Exception.Response | ConvertTo-Json -Depth 5)"
        Write-Host "Response Body: $(if ($_.Exception.Response) { $stream = $_.Exception.Response.GetResponseStream(); $reader = New-Object System.IO.StreamReader($stream); $reader.ReadToEnd(); $reader.Close() })"
        return 1
    }
}

# Read API config JSON file content
$apiConfigRaw = Get-Content -Raw -Path "$project_base_path/$api_config_file"
$apiConfig = $apiConfigRaw | ConvertFrom-Json

$apiName = $apiConfig.apiName
$apiVersion = $api_version
$apiSpecPath = "$project_base_path/$($apiConfig.apiSpecPath)"
$documentationPath = "$project_base_path/$($apiConfig.documentationPath)"
$isWithCatalogPublication = $apiConfig.isWithCatalogPublication
$catalogCardDesc = $apiConfig.catalogCardDesc
$catalogCardName = $apiConfig.catalogCardName
$catalogCardLogo = $apiConfig.catalogCardLogo

# Construct URLs
$newApiSpecUrl = "$asr_url/specs/$apiName"
$apiSpecUrl = "$asr_url/specs/$apiName/$apiVersion"

# Read API Spec JSON file content
$apiSpec = (Get-Content -Path $apiSpecPath -Raw -Encoding UTF8 | ForEach-Object { [regex]::Replace($_, '([^\u0000-\u007F])', { param($match) '\u{0:X4}' -f [int][char]$match.Value }) })


$apiDocumentation = (Get-Content -Path $documentationPath -Raw -Encoding UTF8 | ForEach-Object { [regex]::Replace($_, '([^\u0000-\u007F])', { param($match) '\u{0:X4}' -f [int][char]$match.Value }) })

# Prepare headers
$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = "Bearer $auth_token"
}

# Prepare request body as per API contract
$body = @{
    spec = @{
        version = $apiVersion
        spec = $apiSpec
        documentation = $apiDocumentation
        isWithCatalogPublication = [bool]::Parse($isWithCatalogPublication)
        catalogCard = @{
            apiName = $catalogCardName
            shortDescription = $catalogCardDesc
            logoName = $catalogCardLogo
        }
    }
} | ConvertTo-Json -Depth 5


# try to push the API spec
Write-Output "Starting API Spec upload for $apiName version $api_version ($apiVersion) to $newApiSpecUrl or $apiSpecUrl"
$result = 0
if( ApiSpecExists -apiSpecUrl $apiSpecUrl -headers $headers )
{
    Write-Output "API spec already exists. Proceeding to UPDATE."
    $result = UpdateAPISpec -url $apiSpecUrl -body $body -headers $headers
}
else
{
    Write-Output "API spec does not exist. Proceeding to CREATE."
    $result = AddNewApiSpec -url $newApiSpecUrl -body $body -headers $headers
}

if( $result -gt 0 )
{
    Write-Error "Failed to create or update API spec."
    exit 1
}

Write-Output "API spec created or updated successfully."