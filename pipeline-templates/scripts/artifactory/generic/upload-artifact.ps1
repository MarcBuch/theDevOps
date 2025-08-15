param(
    $artifactName,
    $artifactRepo
)

Write-Host "Upload $artifactName to $artifactRepo in the Artifactory"
jfrog rt upload $artifactName $artifactRepo
