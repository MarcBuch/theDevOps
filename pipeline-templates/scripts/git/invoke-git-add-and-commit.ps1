param (
    $message
)

if (!$message) {
    $message = "From build ${env:BUILD_BUILDID}"
}

Write-Output "# This requires a `"git checkout <target-branch>`" being performed before this. Otherwise we get `"error: The following untracked working tree files would be overwritten by checkout`". Reason is that Azure DevOps always checks out the specific commit, leaving this repo in `"detached HEAD`" mode."
Write-Output "git status"
git status
Write-Output "git add ."
git add .
Write-Output "git -c user.name=`"release`" -c user.email=`"release@vsts.com`" commit -m `"$message [skip ci]`""
git -c user.name="build" -c user.email="build@vsts.com" commit -m "$message [skip ci]"