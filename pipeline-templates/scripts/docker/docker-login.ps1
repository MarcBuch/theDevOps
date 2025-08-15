param (
    $docker_registry = "brm.sartorius.com",
    $docker_username,
    $docker_password
)

Write-Host "Installed Docker version:"
docker version

Write-Host "Login to Docker registry $docker_registry"
docker login $docker_registry -u $docker_username -p $docker_password