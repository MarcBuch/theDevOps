param (
    $npm_build_command = "run build"
)

$npm_build_command_array = $npm_build_command.Split(" ")
Write-Host "Run npm build command '$npm_build_command_array'. Caution: Does not include authentication or npm install/ci"

npm $npm_build_command_array