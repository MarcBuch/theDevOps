# This script runs mvn clean package in a Docker container 
# as the Azure DevOps JavaInstallerTask doesnt offer support for Java 18.
#
# To see how the settings.xml should look like, please checkout:
# Please also make sure that you use 'artifactory.user' and 'artifactory.password' as the variable names in the settings.xml
# https://sartorius.sharepoint.com/sites/O365_DevOps/SitePages/BRM-Server---How-to--Use-Maven-with-the-Artifactory.aspx

param (
    $mvnImageVersion = "3.8.6-openjdk-18",
    $settingsPath = "settings.xml",
    $artifactory_user,
    $artifactory_token
)

Write-Host "docker run mvn clean package"
# Please also make sure that you use 'artifactory.user' and 'artifactory.password' as the variable names in the settings.xml
docker run --rm --name my-maven-project -v "$(pwd)":/usr/src/mymaven -w /usr/src/mymaven maven:$mvnImageVersion mvn clean package -B -q -s $settingsPath -Dartifactory.user=$artifactory_user -Dartifactory.password=$artifactory_token -Dgit_commit=$(Build.SourceVersion) 