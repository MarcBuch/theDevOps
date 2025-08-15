param (
    # Pass various CI arguments. --prefer-offline allows for better caching
    $npm_ci_args = "--prefer-offline",
    $npm_config_timeout = "180000"
)

Write-Host "Increase timeout for npm ci to $npm_config_timeout milliseconds"
echo "timeout=$npm_config_timeout" >> ~/.npmrc
# accelerate npm ci
npm set progress=false


$npm_ci_args_array = $npm_ci_args.Split(" ")
Write-Host "Run npm ci with additional arguments: $npm_ci_args_array"
npm ci $npm_ci_args_array