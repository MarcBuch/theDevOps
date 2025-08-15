param (
    $source_dir,
    # only required of no storage_account_connection_string is passed
    $storage_account_name,
    # only required of no storage_account_connection_string is passed
    $resource_group_name,
    # if no connection string is passed, it is determined based on the storage account/resource group name
    $storage_account_connection_string,
    $UTCTimeToDeleteBefore
)


if (!$storage_account_connection_string) {
    Write-Host "Get connection string from storage account $storage_account_name"
    $storage_account_connection_string = az storage account show-connection-string -g $resource_group_name -n $storage_account_name --query connectionString
}


Write-Host "Delete all files that were present before this new upload ($current_time)"
az storage blob delete-batch -s $source_dir --if-unmodified-since $UTCTimeToDeleteBefore --connection-string="$storage_account_connection_string"