param (
    $artifactory_registry = "brm.sartorius.com",
    $artifactory_user,
    $artifactory_access_token
)

$jfrog_config_name = "jfrog-config"

jfrog config remove $jfrog_config_name --quiet || true

Write-Host "Adding JFrog config for $artifactory_registry"
jfrog config add $jfrog_config_name --interactive=false --url="https://${artifactory_registry}" --user=${artifactory_user} --access-token=${artifactory_access_token}
jfrog config use $jfrog_config_name

Write-Host "Ping newly configured JFrog Artifactory:"
jfrog rt ping