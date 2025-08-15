param (
    $docker_registry = "brm.sartorius.com",
    $docker_repository,
    $docker_image,
    $docker_tag,
    # keep these build-integration parameters here?
    $artifactory_build_name,
    $artifactory_build_number,
    $git_repo_root_dir
)


$docker_full_image_name = "${docker_registry}/${docker_repository}/${docker_image}:${docker_tag}"

Write-Host "Push Docker image $docker_full_image_name"
jfrog rt docker-push $docker_full_image_name $docker_repository --build-name=$artifactory_build_name --build-number=$artifactory_build_number

# Remove this from here, keep in jfrog-build-publish as conditional?
Write-Host "Add Docker Image to Build-Info"
# TODO: '--image-file' should be provided
jfrog rt build-docker-create $docker_repository --build-name $artifactory_build_name --build-number $artifactory_build_number

# TODO: remove these here and use build_integration/jfrog-build-publish.ps1 instead
Write-Host "Collect Environment Variables for build"
jfrog rt build-collect-env $artifactory_build_name $artifactory_build_number

Write-Host "Collect Information from Git Repo $git_repo_root_dir"
jfrog rt build-add-git $artifactory_build_name $artifactory_build_number $git_repo_root_dir

Write-Host "Publish Build-Info"
jfrog rt build-publish $artifactory_build_name $artifactory_build_number