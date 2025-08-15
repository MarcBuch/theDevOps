param(
    $artifactName,
    $artifactRepo
)

Write-Host "Downloading the artifact $artifactName from Artifactory repo $artifactRepo"
jfrog rt download $artifactRepo/$artifactName