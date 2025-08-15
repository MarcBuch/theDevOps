param (
    $source_dir,
    $destination,
    # only required of no storage_account_connection_string is passed
    $storage_account_name,
    # only required of no storage_account_connection_string is passed
    $resource_group_name,
    # if no connection string is passed, it is determined based on the storage account/resource group name
    $storage_account_connection_string
)


if (!$storage_account_connection_string) {
    Write-Host "Get connection string from storage account $storage_account_name"
    $storage_account_connection_string = az storage account show-connection-string -g $resource_group_name -n $storage_account_name --query connectionString
}

Write-Host "Upload Batch from $source_dir to $destination"

az storage blob upload-batch -s "$source_dir" -d "$destination" --connection-string="$storage_account_connection_string" --overwrite # TODO: connection string required/other options?
