param (
    $docker_full_source_image_name,
    $docker_full_target_image_name
)


Write-Host "Pull the docker source image"
scripts/docker/docker-pull.ps1 -docker_full_image_name $docker_full_source_image_name

Write-Host "Add the new tag $docker_full_target_image_name to the source image"
docker tag $docker_full_source_image_name $docker_full_target_image_name

Write-Host "Push the newly tagged image"
scripts/docker/docker-push.ps1 -docker_full_image_name $docker_full_target_image_name