param (
    $npm_registry_url = "brm.sartorius.com",
    $npm_repository,
    # This URL should be passed if different registry than artifactory is used
    $npm_publish_url = "https://$npm_registry_url/artifactory/api/npm/$npm_repository/",
    $npm_package_version,
    # additional arguments to be passed to npm version command
    $npm_version_args = "--no-git-tag-version --allow-same-version",
    # for scoped packages, also values such as "@sartorius:registry" are possible
    $npm_scope = "registry"
)

$newVersion = $npm_package_version
if (!$new_version) {
    $base_version = node -p -e "require('./package.json').version"
    Write-Host "Set version to version defined in package.json: $base_version"

    $new_version = $base_version
}


Write-Host "Set version of package to $newVersion using args $npm_version_args"
$npm_version_args_array = $npm_version_args.Split(" ")
npm $npm_version_args_array version $newVersion


Write-Host "Set npm config for scope $npm_scope to $npm_publish_url"
#npm config set $npm_scope $npm_publish_url
echo "$npm_scope=$npm_publish_url" >> ~/.npmrc

Write-Host "Publish npm package(s)"
npm publish