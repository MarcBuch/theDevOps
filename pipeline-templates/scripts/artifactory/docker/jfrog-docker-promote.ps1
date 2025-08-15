param (
    $docker_source_repository,
    $docker_source_image,
    $docker_source_tag,
    # TODO: where to set default? here or in step template or both..?
    # TODO: how to set default correctly using ternary operator (or some other expression?)
    $docker_target_repository,  # = $(($docker_target_repository -eq "") ? $docker_source_repository : $docker_target_repository),
    $docker_target_image, # = $docker_source_image,
    $docker_target_tag, # = $docker_source_tag,
    $copy_image = $false
)

# Set default values for targets if they contain an empty string
$docker_source_repository = ($docker_source_repository -eq "") ? $docker_target_repository : $docker_source_repository
$docker_target_image = ($docker_target_image -eq "") ? $docker_source_image : $docker_target_image
$docker_target_tag = ($docker_target_tag -eq "") ? $docker_source_tag : $docker_target_tag

# TODO: which promotion strategy to use? build or docker?
Write-Host "Promote Docker image $docker_source_image from $docker_source_repository to $docker_target_repository."
Write-Host "jfrog rt docker-promote $docker_source_image $docker_source_repository $docker_target_repository --source-tag $docker_source_tag --target-docker-image $docker_target_image --target-tag $docker_target_tag --copy $copy_image"
jfrog rt docker-promote $docker_source_image $docker_source_repository $docker_target_repository --source-tag=$docker_source_tag --target-docker-image=$docker_target_image --target-tag=$docker_target_tag --copy=$copy_image

#Write-Host "jfrog rt build-promote --source-repository=$docker_source_repository --copy=$copy_image --status=$promotion_status --comment=$promotion_comment $artifactory_build_name $artifactory_build_number #$docker_target_repository"
