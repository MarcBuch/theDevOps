param(
    # TODO: Make this more flexible by simply getting current branch from git for default value, instead of just defaulting to master.
    $BranchToCheckout = "main"
)
Write-Host "Original `$BranchToCheckout is $BranchToCheckout."
$RefsHeadsMatch = [System.Text.RegularExpressions.Regex]::Match($BranchToCheckout, "^(refs/heads/(?<value>.+)|refs/(?<value>.+))$")
if ($RefsHeadsMatch.Success) { $BranchToCheckout = $RefsHeadsMatch.Groups["value"].Value }
Write-Host "Effective `$BranchToCheckout is $BranchToCheckout."
git checkout $BranchToCheckout
