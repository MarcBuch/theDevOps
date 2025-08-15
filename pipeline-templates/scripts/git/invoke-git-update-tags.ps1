param (
    # Servicing tag is by default the first part of the uniqueTag, e.g. 1.0 if uniqueTag = 1.0.10-123
    $servicingTag,
    # Full tag to be pushed to a Git repository
    $uniqueTag,
    $systemAccesstoken,
    $sourceBranch
)

if(!$servicingTag) {
    $servicingTag = $uniqueTag.split(".")[0] + "." + $uniqueTag.split(".")[1]
}

# Invoke-GitDeleteTag
Write-Output "git tag -d $servicingTag"
git tag -d $servicingTag
Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" push --delete origin $servicingTag"
git -c http.extraheader="AUTHORIZATION: bearer $($systemAccesstoken)" push --delete origin $servicingTag || true

# Invoke-GitTag 
$message = "A release tag from build ${env:BUILD_BUILDID}"
Write-Output "git -c user.name=`"release`" -c user.email=`"release@vsts.com`" tag -a $servicingTag -m `"$message`""
git -c user.name="build" -c user.email="build@vsts.com" tag -a $servicingTag -m "$message"

Write-Output "git -c user.name=`"release`" -c user.email=`"release@vsts.com`" tag -a $uniqueTag -m `"$message`""
git -c user.name="build" -c user.email="build@vsts.com" tag -a $uniqueTag -m "$message"

# Invoke-GitPushTags
Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" push --tags origin HEAD:$($sourceBranch)"
git -c http.extraheader="AUTHORIZATION: bearer $($systemAccesstoken)" push --tags origin "HEAD:$($sourceBranch)"
