param (
    $docker_full_image_name,
    $docker_build_context = ".",
    $dockerfile_path = "$docker_build_context/Dockerfile",
    $docker_build_args
)
$docker_build_args_array = $docker_build_args
if($docker_build_args_array) {
    $docker_build_args_array = $docker_build_args.Split(" ")
    Write-Host "Split Docker Build Arguments ($docker_build_args) from String into Array ($docker_build_args_array)"
}

Write-Host "Build Docker Image $docker_full_image_name"
docker image build -t $docker_full_image_name -f $dockerfile_path $docker_build_args_array $docker_build_context