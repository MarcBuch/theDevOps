$ErrorActionPreference = "Stop"

function Set-TerraformVariablesWithSP
{
    # Requires Azure CLI and a logged-in Service Principal
    Write-Host "Detected Azure DevOps SP configuration. Automatically setting Terraform env vars."
    $env:ARM_CLIENT_ID = $env:servicePrincipalId
    $env:ARM_CLIENT_SECRET = $env:servicePrincipalKey
    $env:ARM_TENANT_ID = $env:tenantId
    $env:subscriptionId = (az account show --query "id" -o tsv)
    if ($LastExitCode -gt 0) { throw "az CLI erroxr." }
    $env:ARM_SUBSCRIPTION_ID = $env:subscriptionId

    # Env variables for Azure SDK
    $env:AZURE_CLIENT_ID = $env:ARM_CLIENT_ID
    $env:AZURE_CLIENT_SECRET = $env:ARM_CLIENT_SECRET
    $env:AZURE_TENANT_ID = $env:ARM_TENANT_ID
    $env:AZURE_SUBSCRIPTION_ID = $env:ARM_SUBSCRIPTION_ID
}

function Set-TokenForTerraformGitModules
(
    $Token
)
{
    git config --global url."https://oauth2:$Token@dev.azure.com".insteadOf https://sartorius@dev.azure.com
    if ($IsLinux)
    {
        $env:GIT_CURL_VERBOSE="2"
        $env:GIT_TRACE="/tmp/git.trace"
        if ([String]::IsNullOrEmpty($Token)) {throw "No token provided." }
        $stdinForGitCreds = "protocol=https`nhost=dev.azure.com`nusername=any`npassword=$Token`n`n"
        Write-Output $stdinForGitCreds | git credential-cache store
        if ($LastExitCode -gt 0) { throw "git CLI error." }
        git config --global credential.helper cache
        if ($LastExitCode -gt 0) { throw "git CLI error." }
        Write-Host "We have set git creds in cache, using the provided token."
    }
    else
    {
        Write-Warning "SECURITY ISSUE! 'git config --global credential.helper cache' requires Unix sockets, thus caching does not work on Windows. Storing token unencrypted as file instead. This is insecure and may only be used for testing purposes!"
        $credPath = [System.IO.Path]::Combine([System.IO.Path]::GetTempPath(), "tempgitcred.txt")
        $stdinForGitCreds = "protocol=https`nhost=dev.azure.com`nusername=any`npassword=$Token`n`n"
        Write-Output $stdinForGitCreds | git credential-store --file "$credPath" store
        if ($LastExitCode -gt 0) { throw "git CLI error." }
        git config --global credential.helper "store --file $credPath"
        if ($LastExitCode -gt 0) { throw "git CLI error." }
        Write-Host "Stored creds in $credPath."
        Get-Content $credPath | Write-Host
    }
}

function Initialize-TerraformWithRemoteState
(
    $StorageAccountName,
    $StorageContainerName = "tfstate",
    $StorageAccountKey,
    $Filename
)
{
    terraform init `
        -backend-config="storage_account_name=$StorageAccountName" `
        -backend-config="container_name=$StorageContainerName" `
        -backend-config="access_key=$StorageAccountKey" `
        -backend-config="key=$Filename"
}

function New-TerraformPlan
(
    $PlanDirName = "plan",
    $PlanFileName = "terraform.tfplan",
    $AdditionalTerraformArguments = ""
)
{
    Set-TerraformVariables
    terraform get --update
    terraform init
    if (-not (Test-Path plan)) { New-Item -Path . -Name plan -ItemType Directory }
    Write-Host "Creating the plan"
    terraform plan -out="${PlanDirName}/${PlanFileName}" -refresh=true $AdditionalTerraformArguments
    if ($LastExitCode -gt 0) { throw "terraform CLI error." }
    Write-Host "Additional version of plan as JSON"
    $jsonPlan = $(terraform show -json "${PlanDirName}/${PlanFileName}")
    Write-Host "Prettyfying the json"
    $jsonPlan | ConvertFrom-Json -Depth 100 | ConvertTo-json -Depth 100 | Out-File ${PlanDirName}/${PlanFileName}.json
    Get-Content "/tmp/git.trace" | Write-Host
}

function Invoke-TerraformValidation
(
)
{
    Write-Host "running Set-TerraformVariables func"
    Set-TerraformVariables
    # terraform get --update
    Write-Host "Doing init"
    Write-Host "Git config done"
    terraform init
    terraform validate
    if ($LastExitCode -gt 0) { throw "terraform CLI error." }
}

function Get-TerraformPlanChangesSummaryAsMarkdown($PlanJsonPath)
{
    $ChangesDictionary = @{ }
    $PlanInfo = Get-Content -Path $PlanJsonPath | ConvertFrom-Json -Depth 100
    foreach ($Change in $PlanInfo.resource_changes)
    {
        foreach ($action in $change.change.actions)
        {
            if (-not $ChangesDictionary[$action]) { $ChangesDictionary[$action] = 0 }
            $ChangesDictionary[$action] = $ChangesDictionary[$action] + 1
        }
    }

    $ChangesSummary = "The current plan would cause these actions:`n"
    foreach ($OpCode in $ChangesDictionary.Keys)
    {
        $Count = $ChangesDictionary[$OpCode]
        switch -Regex ($OpCode) 
        {
            "delete" { $ChangesSummary += "* **<span style=`"color:red`">$OpCode</span>**: $Count `n" }
            "create|update" { $ChangesSummary += "* **<span style=`"color:green`">$OpCode</span>**: $Count `n" }
            Default { $ChangesSummary += "* **$OpCode**: $Count `n" }
        }
    }

    $ChangesSummary += "`nPlease make sure to **review all changes in detail** in the build output or the attached json version of the plan.`n"
   
    return $ChangesSummary
}

function Invoke-TerraformDocs(
    $path = "$(pwd)",
    $outputFile = "README.md"
)
{
    Write-Host "Will generate terraform-docs into ${path}/${outputFile}"
    docker run --rm --volume "${path}:/terraform-docs" -u $(id -u) quay.io/terraform-docs/terraform-docs:0.16.0 `
        markdown /terraform-docs --output-file $outputFile
}

Export-ModuleMember -Function *