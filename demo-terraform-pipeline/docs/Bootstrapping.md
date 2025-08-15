[Back](../README.md)

# Bootstrapping

To get a Terraform pipeline running, the following resources are required:

## Azure Resources

### App Registration

Used to authenticate against Azure as a Service Principal.

- Needs subscription level contributor rights.
- Attributes need to be copied into the Key Vault:
    - client_id as ARMCLIENTID
    - key as ARMCLIENTSECRET
    - subscription_id as ARMSUBSCRIPTIONID
    - tenant_id as ARMTENANTID

### Storage Account for Terraform state

- A container called `tfstate` needs to be created.
- Access Kkey has to be copied into the Key Vault.

### Key Vault for pipeline secrets

All secrets used in the pipeline are stored in a Key Vault and referenced through a Variable Group in Azure DevOps.

- ARMCLIENTID, client_id of the app registration.
- ARMCLIENTSECRET, client_secret of the app registration.
- ARMSUBSCRIPTIONID, subscription id to deploy to.
- ARMTENANTID, tenant id of the subscription.
- BACKENDSTORAGEKEY, access key to the storage account for Terraform state.
- PATTOKEN, access token to the Azure DevOps organization.
- ARTIFACTORYTOKEN, access token to the Artifactory.

## Azure DevOps Settings

- A Service Connection to AzureRM is required to read the Key Vault secrets.
- Variable Group which links to the Key Vault.

---
[Back](../README.md)