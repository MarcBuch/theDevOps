# APIM API Template:

**Please refer to the official API guidelines:**  [🔗 API Guidelines](https://developer.sartorius.com/docs/api_guidelines)


## APIM API Publish API Spec Template:

This template is responsible for Publishing API Spec over APIM API Gateway.

### Usage:

```yaml
steps:
  - template: steps/apim/publish-api-spec.yaml@templates
    parameters:
      projectBasePath: '$(Build.Repository.LocalPath)/$(Build.Repository.Name)' # Base path for the project, used to resolve relative paths in the API configuration file.
      apiConfigPath: 'api/api-details.json' # Path to the API configuration JSON file used to update or create the API specification. 
      apiVersion: 'x.x.x' # Specifies the version of API being deployed.
      clientId: 'ARM_CLIENT_ID' # Azure Resource Manager (ARM) Client ID for authentication.
      clientSecret: 'ARM_CLIENT_SECRET' # ARM Client Secret corresponding to the Client ID.
```

## Parameters

| Parameter        | Description                                                                           | REQUIRED |
|------------------|---------------------------------------------------------------------------------------|----------|
| projectBasePath  | Base path for the project, used to resolve relative paths in the API configuration file. | TRUE     |
| apiConfigPath    | Path for API Configurations ([Example of ApiConfig File](#example-of-apiconfig-file)) | TRUE     |
| apiVersion       | Specifies the version of API being deployed                                           | TRUE     |
| clientId         | Used to obtain an access token to authorize API requests.                             | TRUE     |
| clientSecret     | Path for API Configurations                                                           | TRUE     |



## APIM API Deploy API Template:

This template is responsible for Deploying API over APIM API Gateway.

### Usage:

```yaml
steps:
- template: steps/apim/deploy-api.yaml@templates
  parameters:
    projectBasePath: '$(Build.Repository.LocalPath)/$(Build.Repository.Name)' # Base path for the project, used to resolve relative paths in the API configuration file.
    apiConfigPath: 'api/api-details.json' # Path to the API configuration JSON file used to update or create the API specification.
    apiVersion: 'x.x.x' # Specifies the version of API being deployed.
    clientId: 'ARM_CLIENT_ID' # Azure Resource Manager (ARM) Client ID for authentication.
    clientSecret: 'ARM_CLIENT_SECRET' # ARM Client Secret corresponding to the Client ID.
    apiServiceUrl : "http://nonexistent.anywhere.but.here/" #Service URl for API to be deployed on APIM
    deploymentStage : "dev" #Stage of APIM to deploy API
```

## Parameters

| Parameter       | Description                 | REQUIRED |
|-----------------|-----------------------------|----------|
| projectBasePath  | Base path for the project, used to resolve relative paths in the API configuration file. | TRUE     |
| apiConfigPath   | Path for API Configurations | TRUE     |
| apiVersion      | Specifies the version of API being deployed | TRUE     |
| apiServiceUrl   | Service URl for API to be deployed on APIM | TRUE     |
| deploymentStage | Stage of APIM to deploy API | TRUE     |
| clientId        | Used to obtain an access token to authorize API requests               | TRUE     |
| clientSecret    | Path for API Configurations | TRUE     |


## Example of ApiConfig File

```json
{
  "apiName": "example-api",
  "apiSpecPath": "api/example-api-spec.json",
  "documentationPath": "api/example_api.md",
  "isWithCatalogPublication": true,
  "catalogCardName": "Example API",
  "catalogCardDesc": "Provides developers with a set of structured functionalities, serving as a reliable source of information or tools for integration into applications",
  "catalogCardLogo": "rocket"
}
```