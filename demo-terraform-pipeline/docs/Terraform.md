[Back](../README.md)

# Terraform

## Can I split my large Terraform configuration into multiple files?

Yes! If you think that the `main.tf` has become too big, you can simply split it into multiple files as long as it is in the same folder.

## Which Terraform version is used by the pipeline agent?

Microsoft offers multiple [available agent images](https://docs.microsoft.com/en-us/azure/devops/pipelines/agents/hosted?view=azure-devops&tabs=yaml). We're mostly using [ubuntu-20.04](https://github.com/actions/virtual-environments/blob/main/images/linux/Ubuntu2004-Readme.md) which comes with **terraform version 1.1.9** as of this date (12.05.2022).

To install a different Terraform version, we're working on the `.terraform-version` file which should hold the alternative version you want to use. **This is not yet implemented**.

## How do I tell Terraform to download modules over HTTPS?

We offer a Powershell module called `Set-TokenForTerraformGitModules` from the [Azure DevOps - glob_pipeline-templates](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates?path=/scripts/terraform/terraform-utils.psm1). This module requires an Azure DevOps PAT token which has read access on the glob_terraform repository. An implementation would look like this:

```YAML
- powershell: |
    Import-Module -Name "$(Build.Repository.LocalPath)/templates/scripts/terraform/terraform-utils.psm1"
        
    # Configure the HTTPS token for Terraform modules
    Set-TokenForTerraformGitModules -token $(PATTOKEN)
```

## Terraform Plan

Each pipeline stage requires an terraform init.

### How do I Initialize Terraform with remote state?

You can either use a Powershell module called `Initialize-TerraformWithRemoteState` that can be found [here](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates?path=/scripts/terraform/terraform-utils.psm1). An implementation would look like this:

```YAML
- powershell: |
    Import-Module -Name "$(Build.Repository.LocalPath)/templates/scripts/terraform/terraform-utils.psm1"

    # Terraform Init      
    Initialize-TerraformWithRemoteState `
        -StorageAccountName ${{ variables.tfStateAccountName }} `
        -StorageAccountKey $(BACKENDSTORAGEKEY) `
        -Filename "${{ parameters.environmentName }}.${{ variables.projectName }}.tfstate"
  env:
    ARM_CLIENT_ID: $(ARMCLIENTID)
    ARM_CLIENT_SECRET: $(ARMCLIENTSECRET)
    ARM_TENANT_ID: $(ARMTENANTID)
    ARM_SUBSCRIPTION_ID: $(ARMSUBSCRIPTIONID)
  name: TerraformInit
  displayName: "Initialize Terraform"
  workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/main
```

Or you can implement a classic `terraform init` without the Powershell module:

```YAML
- powershell: |
    # Terraform Init      
    terraform init `
        -backend-config="storage_account_name=${{ variables.tfStateAccountName }}" `
        -backend-config="container_name=tfstate" `
        -backend-config="access_key=$(BACKENDSTORAGEKEY)" `
        -backend-config="key=${{ parameters.environmentName }}.${{ variables.projectName }}.tfstate"
  env:
    ARM_CLIENT_ID: $(ARMCLIENTID)
    ARM_CLIENT_SECRET: $(ARMCLIENTSECRET)
    ARM_TENANT_ID: $(ARMTENANTID)
    ARM_SUBSCRIPTION_ID: $(ARMSUBSCRIPTIONID)
  name: TerraformInit
  displayName: "Initialize Terraform"
  workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/main
```

### How do I initialize Terraform without remote state?

You can simply use the following Powershell snippet:

```YAML
- powershell: |
    # Terraform Init      
    terraform init
  env:
    ARM_CLIENT_ID: $(ARMCLIENTID)
    ARM_CLIENT_SECRET: $(ARMCLIENTSECRET)
    ARM_TENANT_ID: $(ARMTENANTID)
    ARM_SUBSCRIPTION_ID: $(ARMSUBSCRIPTIONID)
  name: TerraformInit
  displayName: "Initialize Terraform"
  workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/main
```

# Terraform Plan

A Terraform init is required.

### How do I create a new Terraform plan?

The following Powershell task will create a Terraform plan and places it inside the pipline artifacts directory. The plan can then be retrieved in a different stage for the deployment.

```YAML
- powershell: |
    terraform plan `
      -var-file="$(Build.Repository.LocalPath)/$(Build.Repository.Name)/environments/${{ parameters.environmentName }}.tfvars" `
      -out="$(Build.ArtifactStagingDirectory)/${{ parameters.environmentName }}.plan"
  env:
    ARM_CLIENT_ID: $(ARMCLIENTID)
    ARM_CLIENT_SECRET: $(ARMCLIENTSECRET)
    ARM_TENANT_ID: $(ARMTENANTID)
    ARM_SUBSCRIPTION_ID: $(ARMSUBSCRIPTIONID)
    TF_VAR_artifactory_token: $(ARTIFACTORYTOKEN)
    TF_VAR_artifactory_user: $(artifactoryUser)
  name: TerraformPlan
  displayName: "Terraform Plan"
  workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/main

- task: PublishPipelineArtifact@1
  inputs:
    targetPath: '$(Build.ArtifactStagingDirectory)'
    artifact: '${{ parameters.environmentName }}-plan'
    publishLocation: 'pipeline'
```

### How do I apply my Terraform plan?

If you stick to this guide, you can use this Powershell task to apply the plan located in the pipelines artifact directory:

```YAML
- powershell: |
    Write-Host "Apply the plan from the pipeline artifact located in $(Pipeline.Workspace)"
    
    terraform apply $(Pipeline.Workspace)/${{ parameters.environmentName }}-plan/${{ parameters.environmentName }}.plan
  env:
    ARM_CLIENT_ID: $(ARMCLIENTID)
    ARM_CLIENT_SECRET: $(ARMCLIENTSECRET)
    ARM_TENANT_ID: $(ARMTENANTID)
    ARM_SUBSCRIPTION_ID: $(ARMSUBSCRIPTIONID)
    TF_VAR_artifactory_token: $(ARTIFACTORYTOKEN)
    TF_VAR_artifactory_user: $(artifactoryUser)
  name: TerraformApply
  displayName: "Terraform Apply"
  workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/main
```

---
[Back](../README.md)