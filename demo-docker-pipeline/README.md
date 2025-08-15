# Template Repo for Azure Pipelines for Docker

This repo contains the base setup to use Azure Pipelines to build a Docker image (with some functionality to support Maven builds in the container), upload it to both the [Artifactory](https://brm.sartorius.com) and an Azure App service and create a release tag.

[[_TOC_]]

## The pipelines - High Level Overview
All resources for the pipelines reside within the .azure-pipelines folder.
Additional resources such as the [central template repo](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates) are used.

### CI
- build the docker image; in this demo, the version tag is determined by the pom.xml file
- run certain tests (provided by team)
- if on main branch: push Image to an Artifactory repo (in this case a generic one is used)
- write the used Docker tag of newly build artifact into a file and store it as pipeline artifact

### CD
- triggered by CI pipeline or manually
- download the correct Docker image to deploy from the Artifactory; either get the version from the CI pipeline or from the UI variable
- optional: adjust configuration if environment specific settings need to be added
- deploy the image to the App Service on Azure
- update deployedVersions file for the current environment and push the changes
- optional: push a new git tag containing the newly released version

## Underlying Workflow
This setup with 2 different pipelines, namely a CI and a CD pipeline, makes use of an underlying trunk-based workflow.
The CI pipeline builds, tests and optionally pushes the artifact to the Artifactory (or another location). The CD pipeline deploys the previously built artifact to the specified environment and, optionally, runs further tests there.
The workflow can either use feature branches to be merged into main with PRs or can be solely using the trunk to be committed to directly.
Releases are also done directly on the trunk by adding Git tags.

### Feature Branch Workflow
1. Create feature/* branch from main
2. Implement new feature and commit code
3. Create PR
4. CI pipeline is triggered and runs all required tests
5. After successful CI run: manual PR review
6. PR is merged
7. CI pipeline is triggered automatically and deploys artifact to Artifactory (or elsewhere)
8. CD pipeline is triggered by CI pipeline, downloads the newly built artifact and deploys it to the first environment (usually dev/test)
9. After each deployment to a specific environment, the currently deployed version is stored in the .azure-pipelines/deployedVersion/\<env>.txt file
10. After manual approval/full automatic testing, deployment to other stages is performed (QA/Prod/...)
11. After release to production: a new git tag with the current version is created

> Option for rollbacks/manual deployment of a specific version: The CD pipelines are designed to take the a specific version as input parameter and deploy that artifact onto the selected stage.
    
### Main-Branch-only Workflow
In case no feature branches are used but everyone commits pre-tested, stable code directly to main, the above mentioned workflow will be reduced to the steps 7-11. 
This requires excessive testing on the local dev environments to avoid causing an unstable trunk.
The yaml pipeline files do support both workflows without additional adjustments.

## Usage
In order to use these files as a foundation for creating a new Docker deployment, please perform the following steps.

### Prerequisites
The following prerequisites are required before this whole setup can work.
- Azure: One or more Azure subscriptions (one for each environment) and an App Service to which the Docker image will be deployed. Ideally, the setup is done with Terraform using [this repo](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/demo-terraform-pipeline)
- Artifactory: Repositories for storing the docker images and resolving the dependencies (e.g. for Maven) as well as a service user + an access token with the correct read/write permissions
- Optional: SonarQube project + credentials to use for scanning this repo accordingly

### Configuration
Once you ensured that the prerequisites are in place, we can focus on setting up this project.

1. Copy the .azure-pipelines folder into your repository. It contains the following components
    - deployedVersions: a \<env>.txt file that contains the currently deployed tag name for that environment. The value and the history of these files can be used for rollbacks
    - stages: stage-templates that are used for the CI- and the CD-pipeline
    - variables: template files that contain non-secret variables to be used within the pipelines
        - an environment-agnostic vars.yml file used within both the CI and CD pipeline
        - one specific file with values for each environment
    - cd.yml/ci.yml: the main pipeline files
2. Configure the required pipeline environments:
    - Create the required environments on Azure DevOps, e.g. dev and prod
    ![](/.assets/create-env.png)
    - Add manual approvals/checks if required
    ![](/.assets/configure-env.png)
3. Make necessary adjustments to the code in .azure-pipelines; further instructions as comments in the code
    - variables: Add/adjust the variables and their values in the variables folder, ideally the file names are identical to the environment names.
    - CI Pipeline: determine how to get the correct version that should be used for the Docker tag. Currently, the step PrepEnv in ci.stage-template.yml uses the pom.xml to do so but this behaviour can easily be adjusted.
    - CD Pipeline: 
        - cd.yml: set the correct name/path of the CI pipeline to trigger this pipeline in the resources > pipelines section

            ```
            [...]
              # The pipeline resource that triggers this pipeline
              pipelines:
                - pipeline: ci
                  # The name of the CI pipeline, including the path
                  source: demo-docker-pipeline/ci
            [...]

            ```
        - cd.yml: add the stages you want to run and pass their name as parameter
        - cd.stage-template.yml: adjust the IDs of the 'DownloadPipelineArtifact' step as described in the code
    > In case you have a mono repo with front- and backend in one repo, you need to adjust the 'workingDirectory' to point to the correct folders. In this setup, $(Build.Repository.LocalPath) is set to the directory to which both your project repo and the templates repo is checked out. $(Build.Repository.Path) contains the name of the project repo, in this case 'demo-docker-pipeline'.
4. Create the CI pipeline 
    1. Click on 'Pipelines' in the menu on the left and then select 'New Pipeline' on the top right
    2. Select 'Azure Repos Git' as the code location and choose your repo in the next step
    3. In the 'Configure' step, select the bottom option 'Existing Azure Pipelines YAML file' and select the '/.azure-pipelines/ci.yml' file from the correct branch you're working on
    4. In the 'Review' step, the file is displayed. Leave it as is for now and select 'Save' via the dropdown next to 'Run'
    5. By default, the pipeline is called like the repo. You can rename it now by clicking the three dots and select 'Rename/move'; select an apropriate name like 'ci'. Optionally, you can also create folders and move pipelines in there to group them
5. Create the CD pipeline
    1. Follow the same steps for the CD pipeline until step 4. Before saving the pipeline, click 'Variables' on the top right and add a variable called 'DockerTagFromUI' as following:
    ![](/.assets/add-pipeline-var.png)
    Please note that the default value is set to 'none' and that the tickbox 'Let users override this value when running this pipeline' is selected. This allows to pass another value when manually triggering the pipeline for rollback. Click 'Save' when you're done configuring the variable.
     2. Save the whole pipeline by clicking 'Save' as for the CI pipeline and rename it if you want.
6. Create a service connection that is allowed to access the templates repo. Please follow the instructions [here](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates?anchor=usage-of-the-central-templates).
7. Create another service connection of the type 'Azure Resource Manager' called 'sc-azure-\<project-name>-\<env>' and grant it permissions to your Subscription + Resource group on Azure containing the App Service you want to deploy to. Ensure that this one is used in the pipelines.
8. If you use PRs, add a trigger of the CI pipeline to the project by selecting your repo in the settings, go to 'Policies' and select 'main' at the bottom of the page below 'Branch Policies'. You can select your CI pipeline as Build Validation.
    ![](/.assets/build-policy.png)
    You can also add additional branch policies there.
9. Create a variable group containing necessary secrets and import it via referencing the name in the vars.yml. If you have environment-specific secrets, add the corresponding variable groups to the \<env>.yml files respectively. For this default setup, only an Artifactory user and token are required which has read/write permissions to the corresponding repositories.
    ![](/.assets/variable-group.png)
    ```
    variables:
    - group: demo-pipelines
    [...]
    ```
10. Ensure that the permissions of the User '\<project-name> Build Service' have 'Contribute', 'Force push' set to allowed.
![](/.assets/build-service-user.png)
11. Test your pipelines :)
12. Let us know if you have any improvements! PRs are always welcome.

### Trigger CD Pipeline Manually
In order to do rollbacks or just deploy specific versions on specific environment, you can trigger the CD pipeline manually instead of having it triggered by the CI pipeline.
For this, you need to set the variable 'DockerTagFromUI' to a specific value via the UI.

The full workflow for a rollback is as follows:
1. Copy the tag you want to deploy. Ideally, copy one from the deployedVersions files
2. Go to your CD pipeline and click 'Run Pipeline'
3. In the 'Advanced Options', click on 'Variables' and 'DockerTagFromUI'. Paste the tag you copied before and click 'Update', then go back (left arrow on the top)
4. Click 'Stages to run' and select the stage(s) you want to deploy the specified version to. Confirm your choice on the bottom.
5. Click 'Run' and wait for your deployment.

> If you don't adjust the value for 'DockerTagFromUI', the pipeline will fail.

## Useful Links
- [Azure Pipelines YAML Schema reference](https://docs.microsoft.com/en-us/azure/devops/pipelines/yaml-schema/?view=azure-pipelines)
- TODO: Add link for Best Practices for ADOS Pipelines