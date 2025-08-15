param (
    $source_repository,
    # TODO: where to set default? here or in step template or both..?
    # TODO: how to set default correctly using ternary operator (or some other expression?)
    $target_repository,  # = $(($target_repository -eq "") ? $source_repository : $target_repository),
    $copy_image = $false,

    $artifactory_build_name,
    $artifactory_build_number,
    $promotion_status = "Promotion",
    $promotion_comment = "Promotion Comment"
)

# Set default values for targets if they contain an empty string
$source_repository = ($source_repository -eq "") ? $target_repository : $source_repository

Write-Host "Promote Build information on Artifactory"
jfrog rt build-promote --source-repo=$source_repository --copy=$copy_image --status=$promotion_status --comment=$promotion_comment $artifactory_build_name $artifactory_build_number $target_repository