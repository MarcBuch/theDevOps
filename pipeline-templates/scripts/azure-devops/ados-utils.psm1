$ErrorActionPreference = "Stop"

function Get-PullRequestIdFromGit
(
    $OrganizationUri,
    $ProjectName,
    $RepositoryName,
    $BranchName = "main"
)
{
    Set-ProjectValues -OrganizationUri $OrganizationUri -ProjectName $ProjectName
    
    $lastCommitId = $(git log -1 --format="%H")
    Write-Host "The current commit is '$lastCommitId'"

    $targetBranch = "refs/heads/$BranchName"
    $listUrl = "_apis/git/repositories/$RepositoryName/pullrequests?searchCriteria.status=completed&searchCriteria.targetRefName=$targetBranch&`$top=10&api-version=5.1"
    $result = Invoke-AzDevOpsRestMethod -RelativeUrl $listUrl
    $ourPullRequest = $result.value | Where-Object { $_.lastMergeCommit.commitId -eq $lastCommitId }
    if (-not $ourPullRequest)
    {
        return $null
    }

    $PrId = $ourPullRequest.pullRequestId
    Write-Host "Our PR has ID $PrId."
    return $PrId
}

function Get-PullRequestIdFromBuild
(
)
{
    if ($env:SYSTEM_PULLREQUEST_PULLREQUESTID)
    {
        return $env:SYSTEM_PULLREQUEST_PULLREQUESTID
    }

    return $null
}

function Get-PullRequestId
(
)
{
    $PrId = Get-PullRequestIdFromBuild
    if ($PrId)
    {
        return $PrId
    }

    $PrId = Get-PullRequestIdFromGit -OrganizationUri $env:SYSTEM_TEAMFOUNDATIONCOLLECTIONURI -ProjectName $env:SYSTEM_TEAMPROJECT -RepositoryName $env:BUILD_REPOSITORY_NAME -BranchName $env:BUILD_SOURCEBRANCHNAME
    if ($PrId)
    {
        return $PrId
    }

    return $null
}

function Add-PathToPullRequest
(
    $OrganizationUri,
    $ProjectName,
    $RepositoryName,
    $PullRequestId,
    $PathToAdd
)
{
    Set-ProjectValues -OrganizationUri $OrganizationUri -ProjectName $ProjectName    
    
    $ZipFileName = "$([System.IO.Path]::GetFileName($PathToAdd)).zip"
    Compress-Archive -Path $PathToAdd -DestinationPath $ZipFileName -Update

    $listUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/attachments?api-version=5.1-preview.1"
    $fileUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/attachments/${ZipFileName}?api-version=5.1-preview.1"
    
    $existingAttachments = Invoke-AzDevOpsRestMethod -RelativeUrl $listUrl 
    $previousZipFileNameAttachment = $existingAttachments.Value | Where-Object { $_.DisplayName -eq $ZipFileName }
    if ($previousZipFileNameAttachment)
    {
        Write-Host "Attachment $ZipFileName already exists. Deleting old version."
        Invoke-AzDevOpsRestMethod -RelativeUrl $fileUrl -Method DELETE | Out-Null
    }

    Invoke-AzDevOpsRestMethod -RelativeUrl $fileUrl -Method POST -InFile $ZipFileName -ContentType "application/octet-stream" | Out-Null
    Remove-Item $ZipFileName
}

function Get-PathFromPullRequest
(
    $OrganizationUri,
    $ProjectName,
    $RepositoryName,
    $PullRequestId,
    $PathToGet
)
{
    Set-ProjectValues -OrganizationUri $OrganizationUri -ProjectName $ProjectName    
    
    $ZipFileName = "$([System.IO.Path]::GetFileName($PathToGet)).zip"
    $fileUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/attachments/${ZipFileName}?api-version=5.1-preview.1"
    Invoke-AzDevOpsRestMethod -RelativeUrl $fileUrl -OutFile $ZipFileName | Out-Null
    Expand-Archive -Path $ZipFileName -DestinationPath . -Force
    Remove-Item $ZipFileName
    Write-Host "Downloaded to $PathToGet."
}

function Invoke-GitCheckout
(
    # TODO: Make this more flexible by simply getting current branch from git for default value, instead of just defaulting to master.
    $BranchToCheckout = "main"
)
{
    Write-Host "Original `$BranchToCheckout is $BranchToCheckout."
    $RefsHeadsMatch = [System.Text.RegularExpressions.Regex]::Match($BranchToCheckout, "^(refs/heads/(?<value>.+)|refs/(?<value>.+))$")
    if ($RefsHeadsMatch.Success) { $BranchToCheckout = $RefsHeadsMatch.Groups["value"].Value }
    Write-Host "Effective `$BranchToCheckout is $BranchToCheckout."
    git checkout $BranchToCheckout
}

function Invoke-GitAddAndCommit
(
    $message = "From build ${env:BUILD_BUILDID}"
)
{
    Write-Output "# This requires a `"git checkout <target-branch>`" being performed before this. Otherwise we get `"error: The following untracked working tree files would be overwritten by checkout`". Reason is that Azure DevOps always checks out the specific commit, leaving this repo in `"detached HEAD`" mode."
    Write-Output "git status"
    git status
    Write-Output "git add ."
    git add .
    Write-Output "git -c user.name=`"release`" -c user.email=`"release@vsts.com`" commit -m `"$message [skip ci]`""
    git -c user.name="build" -c user.email="build@vsts.com" commit -m "$message [skip ci]"
}

function Invoke-GitTag
(
    $tag,
    $message = "A tag from build ${env:BUILD_BUILDID}"
)
{
    # using annotated tags to give a bit more info, see https://git-scm.com/book/en/v2/Git-Basics-Tagging
    Write-Output "git -c user.name=`"release`" -c user.email=`"release@vsts.com`" tag -a $tag -m `"$message`""
    git -c user.name="build" -c user.email="build@vsts.com" tag -a $tag -m "$message"
}

function Invoke-GitDeleteTag
(
    $tag
)
{
    Write-Output "git tag -d $tag"
    git tag -d $tag
    Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" push --delete origin $tag"
    git -c http.extraheader="AUTHORIZATION: bearer $($env:SYSTEM_ACCESSTOKEN)" push --delete origin $tag
}

function Invoke-GitPush()
{
    Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" push origin HEAD:$($env:BUILD_SOURCEBRANCH)"
    git -c http.extraheader="AUTHORIZATION: bearer $($env:SYSTEM_ACCESSTOKEN)" push origin "HEAD:$($env:BUILD_SOURCEBRANCH)"
}

function Invoke-GitPushTags()
{
    Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" push --tags origin HEAD:$($env:BUILD_SOURCEBRANCH)"
    git -c http.extraheader="AUTHORIZATION: bearer $($env:SYSTEM_ACCESSTOKEN)" push --tags origin "HEAD:$($env:BUILD_SOURCEBRANCH)"
}

function Invoke-GitCommitAndPush()
{
    Invoke-GitAddAndCommit
    Invoke-GitPush
}

function Get-PullRequestAttachmentLinksAsMarkdown
(
    $OrganizationUri,
    $ProjectName,
    $RepositoryName,
    $PullRequestId
)
{
    Set-ProjectValues -OrganizationUri $OrganizationUri -ProjectName $ProjectName
    $url = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/attachments?api-version=5.1-preview.1"
    $result = Invoke-AzDevOpsRestMethod -RelativeUrl $url
    if ($result.count -eq 0) { return "There are currently no files attached to the Pull Request." }
    $LinksMarkdown = "These files are currently attached to the Pull Request:`n"
    foreach ($attachment in  $result.value)
    {
        $LinksMarkdown += "* [$($attachment.displayName)]($($attachment.url))`n"
    }
    return $LinksMarkdown
}

function Add-CommentToPullRequest
(
    $OrganizationUri,
    $ProjectName,
    $RepositoryName,
    $PullRequestId,
    $Comment
)
{
    Set-ProjectValues -OrganizationUri $OrganizationUri -ProjectName $ProjectName
    $ourThreadHiddenTag = "<a name=""our-thread""></a>"
    $listUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/threads?api-version=5.1"
    $result = Invoke-AzDevOpsRestMethod -RelativeUrl $listUrl -Method "GET" 
    $ourExistingThreads = $result.value | Where-Object { $_.comments | Where-Object { $_.content.Contains($ourThreadHiddenTag) } }
    foreach ($oldThread in $ourExistingThreads)
    { 
        if ($oldThread.status -eq "active")
        {
            $body = "{""status"":""closed""}"
            $patchUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/threads/$($oldThread.id)?api-version=5.1"
            Invoke-AzDevOpsRestMethod -RelativeUrl $patchUrl -Method "PATCH" -Body $body 
        }
    }
    $commentUrl = "_apis/git/repositories/${RepositoryName}/pullRequests/${PullRequestId}/threads?api-version=5.1"
    $fullComment = $Comment + $ourThreadHiddenTag 
    $sanitizedComment = $fullComment.Replace("""", "\""")
    $body = "{""status"":""active"",""comments"":[{""content"":""$sanitizedComment"",""parentCommentId"":0,""commentType"":1}]}"
    Invoke-AzDevOpsRestMethod -RelativeUrl $commentUrl -Method "POST" -Body $body 
}

Export-ModuleMember -Function Add-PathToPullRequest, Add-CommentToPullRequest, Get-PullRequestId, Get-PathFromPullRequest, Invoke-GitCheckout, Invoke-GitCommitAndPush, Get-PullRequestAttachmentLinksAsMarkdown, Invoke-GitAddAndCommit, Invoke-GitPush, Invoke-GitPushTags, Invoke-GitTag, Invoke-GitDeleteTag

### Private functions below this line ###

function Invoke-AzDevOpsRestMethod($RelativeUrl, $Method = "GET", $Body = $Null, $InFile = $Null, $OutFile = $Null, $ContentType = "application/json")
{
    $url = "https://dev.azure.com/${OrganizationName}/${ProjectName}/${RelativeUrl}"
    Write-Host "Invoking $Method $url"
    $headers = @{"Authorization" = "bearer ${env:SYSTEM_ACCESSTOKEN}" }
    return Invoke-RestMethod -Uri $url -Headers $headers -Method $Method -InFile $InFile -OutFile $OutFile -Body $Body -ContentType $ContentType
}

function Set-ProjectValues($OrganizationUri, $ProjectName)
{
    $OrgUriRegex = "https://dev.azure.com/([^/]+)/?"
    $OrgUriMatch = [System.Text.RegularExpressions.Regex]::Match($OrganizationUri, $OrgUriRegex)
    if (-not $OrgUriMatch.Success) { throw "'$OrganizationUri' is no valid org uri. Must conform to regular expression '$OrgUriRegex'." }
    $script:OrganizationUri = $OrganizationUri
    $script:OrganizationName = $OrgUriMatch.Groups[1].Value
    $script:ProjectName = $ProjectName
}