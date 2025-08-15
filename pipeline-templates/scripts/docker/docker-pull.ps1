param (
    $docker_full_image_name
)


Write-Host "Pull the following docker image: $docker_full_image_name"
docker pull $docker_full_image_name