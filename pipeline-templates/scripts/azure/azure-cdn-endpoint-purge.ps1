param (
    $cdn_subscription_id,
    $cdn_rg_name,
    $cdn_profile_name,
    $cdn_endpoint_name,
    $cdn_contentpath_to_purge = "/*"
)

Write-Host "Path $cdn_contentpath_to_purge"
Write-Host "Purge the CDN Endpoint $cdn_endpoint_name in RG $cdn_rg_name and CDN Profile $cdn_profile_name"
az cdn endpoint purge --content-paths "$cdn_contentpath_to_purge" -g $cdn_rg_name --profile-name $cdn_profile_name --subscription $cdn_subscription_id -n $cdn_endpoint_name