$jfrog_config_name = "jfrog-config"

Write-Host "Removing JFrog config for $artifactory_registry"
jfrog config remove $jfrog_config_name --quiet || true