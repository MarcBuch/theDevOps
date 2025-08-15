[Back](../../README.md)

# Job Templates - Terraform

## check-version

The check-version job template can be used to validate a `version.json` file. A valid file looks like the following:

```JSON
{
    "major": "0",
    "minor": "0"
}
```

## git-tag

The git-tag job template uses the following workflow to set a git tag on the Terraform repository. **Will make a git commit!**

1. Read the README for the provider version.
2. Set the major property in the `version.json` with the provider version.
3. Set the minor property in the `version.json` with the build ID.
4. Commit the `version.json` file.
5. Set a new git tag with `(version.major).(version.minor)`.

### Requires

- glob_pipeline-templates/templates repository

## pester-testing

The pester-testing job template can be used to execute Pester tests for Terraform on Azure.

### Requires

- ADOS PAT Token for the Terraform modules
- ARM Env variables for Terraform
- A test folder with Pester tests
- glob_pipeline-templates/templates repository

## terraform-docs

The terraform-docs job template can be used to execute `terraform fmt` and generate `terraform-docs` into a README. **Will make a git commit!**

### Requires

- glob_pipeline-templates/templates repository

## terraform-plan

The terraform plan job template can be used to execute a new Terraform plan and store it as an pipeline artifact.

## terraform-apply

The terraform apply job template can be used to apply a Terraform plan stored in a pipeline artifact.

---

[Back](../../README.md)