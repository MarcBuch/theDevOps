param (
    $docker_full_image_name
)

Write-Host "Run Trivy Scans for severity HIGH"
trivy image --severity HIGH --exit-code 0  --format table $docker_full_image_name
Write-Host "Run Trivy Scans for severity CRITICAL"
# TODO: CRITICAL severity exit-code temporarily changed to 0
trivy image --severity CRITICAL --exit-code 0 --format table $docker_full_image_name