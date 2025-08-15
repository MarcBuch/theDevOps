[Back](../README.md)

# Pipeline

This part of the documentation focuses around the `.azure-pipelines` folder and the configured pipelines for this demo.

## Global Variables

Within the `.azure-pipelines/variables/vars.yml` you can specify variables that are the same across environments such as the project name.

## Environment specific variables

Some variables only apply to a certain environment. Those can be defined in `.azure-pipelines/variables/<Environment Name>.yml`. This is used for example for the tfstate storage account.

## Pipeline Workflow

**On the main branch**, the CI pipeline runs the following steps:

- Execute Terraform Deployment

**On feature branches**, the CI pipeline runs the following steps:

- Run Pester tests from `_tests`.

**On pull request**, the following steps are run:

- `terraform fmt` & `terraform-docs`.
- **Will make an additional git commit, if pre-commit hooks are not used.**

### In Detail

Plan stage:

1. Initialize Terraform
2. Create a new plan
3. Store the plan in an pipeline artifact

Apply stage:

1. Initialize Terraform
2. Apply the plan from the pipeline artifact

## How do I add an approval step before deploying to production?

To configure this navigate to:

1. [Azure DevOps Webpage](https://dev.azure.com)
2. Your project
3. Pipelines -> Environments
4. Select your environment and click on the 3 dots
5. Click on Approvals and checks
6. Create a new approval

---
[Back](../README.md)