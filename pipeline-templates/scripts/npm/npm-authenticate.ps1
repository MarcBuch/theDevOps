# This script is used to authenticate with the Artifactory npm registry.
# It creates a .npmrc file in the user's home directory.
# The script supports two authentication methods:
# 1. Using _authToken (requires only the token).
# 2. Using _auth (requires both the username and the token).

param (
    $npm_registry = "brm.sartorius.com",
    $npm_repository,
    # for scoped packages, also values such as "@sartorius:registry" are possible
    $npm_scope = "registry",
    $artifactory_user,
    $artifactory_token,
    $npm_registry_auth_url = "https://brm.sartorius.com/artifactory/api/npm/auth",
    $npm_config_registry = "https://brm.sartorius.com/artifactory/api/npm/$npm_repository/",
    $new = $false
)

# Both auth methods require the npm repository to be set.
if (-not $npm_repository) {
    Write-Error "Missing required parameter: npmRepository"
    exit 1
}

$npmrc = @"
always-auth=true
$npm_scope=https://$npm_registry/artifactory/api/npm/$npm_repository/

"@

if ($new) {
    # _authToken method
    # For this auth method, we only need the token. Username is not needed.
    if (-not $artifactory_token) {
        Write-Error "Missing required parameters: npmRepository, artifactoryToken"
        exit 1
    }

    Write-Host "Creating .npmrc file for _authToken authentication method."

    $npmrc += "//$npm_registry/artifactory/api/npm/$npm_repository/:_authToken=`"$artifactory_token`""
} else {
    # _auth method
    # For this auth method, we need both the username and the token.
    if (-not $artifactory_user -or -not $artifactory_token) {
        Write-Error "Missing required parameters: artifactoryUser, artifactoryToken"
        exit 1
    }

    Write-Host "Creating .npmrc file for _auth authentication method."
    $auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(("{0}:{1}" -f $artifactory_user,$artifactory_token)))

    $npmrc += "//$npm_registry/artifactory/api/npm/$npm_repository/:_auth=`"$auth`""
}

Write-Host "Writing .npmrc"
Set-Content -Path "~/.npmrc" -Value $npmrc.Trim()

if (-not $new) {
    $node_version=node -v
    if($node_version.split('.')[0] -gt "v16") {
        Write-Host "Fix the npm config to append _auth line to configured repo (required for >= npm v9)"
        # Compare: https://jfrog.com/help/r/artifactory-changes-to-the-login-behavior-in-npm-v9/users-authenticating-with-the-npm-login-command
        npm config fix
    }
}
if (Test-Path -Path "~/.npmrc") {
    Write-Host "npmrc file was created successfully."
    Write-Host "cat ~/.npmrc"
    Get-Content -Path "~/.npmrc"
} else {
    Write-Error "Failed to create npmrc file."
}