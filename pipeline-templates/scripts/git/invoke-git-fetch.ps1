Write-Output "git -c http.extraheader=`"AUTHORIZATION: bearer ${env:SYSTEM_ACCESSTOKEN}`" fetch origin"
git -c http.extraheader="AUTHORIZATION: bearer $($env:SYSTEM_ACCESSTOKEN)" fetch origin