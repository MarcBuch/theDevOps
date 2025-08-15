param (
    $application_id,
    $application_secret,
    $azure_subscription,
    $azure_tenant = "8c7a02b0-b409-4a14-8332-6772575f453b"
)

Write-Host "Login in to Azure subscription $azure_subscription within tenant $azure_tenant using Service Principal $application_id"
az login --service-principal -u $application_id -p $application_secret --tenant $azure_tenant
az account set --subscription $azure_subscription