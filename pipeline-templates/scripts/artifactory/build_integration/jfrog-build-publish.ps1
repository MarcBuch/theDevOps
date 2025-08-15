param (
    $docker_registry = "brm.sartorius.com",
    $docker_repository,
    $docker_image,
    $docker_tag,
    $artifactory_build_name,
    $artifactory_build_number,
    $git_repo_root_dir
)


# TODO: ? conditional execution if docker_repository is set?
# Write-Host "Add Docker Image to Build-Info"
# $docker_repository = "$some_value/$some_other_value"
#jfrog rt build-docker-create $docker_repository --build-name $artifactory_build_name --build-number $artifactory_build_number

# Collect Environment Variables for build
jfrog rt build-collect-env $artifactory_build_name $artifactory_build_number
# Collect Information from Git
# TODO: check if Build.Repository.Name is correct git-checkout-dir
jfrog rt build-add-git $artifactory_build_name $artifactory_build_number $git_repo_root_dir

# Publish Build-Info
jfrog rt build-publish $artifactory_build_name $artifactory_build_number