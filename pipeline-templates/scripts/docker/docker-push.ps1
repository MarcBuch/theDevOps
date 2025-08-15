param (
    $docker_full_image_name
)


Write-Host "Push the following docker image: $docker_full_image_name"
docker push $docker_full_image_name