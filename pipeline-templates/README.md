# Central Azure Pipeline Templates

[[_TOC_]]

TODO: Introduction in 1-2 sentences

## Usage of the central templates

- explain using an example
- explain tagging concept
- explain documentation of individual READMEs

### Create a Service Connection

To use the templates from this repository, you need to add a service connection to your project that is allowed to read this repo.

**Prerequisite: Create a PAT (Personal Access Token)** that has read access to this repo.

- Ensure that you are in the 'sartorius' organization (url starting with )
- Click [this link](https://dev.azure.com/sartorius/_usersSettings/tokens) or click the user icon on the top right and select 'Personal Access Tokens'
- Create a 'New Token', give it a name of your choice, select 'sartorius' as organization and ensure to select 'Code: Read'
  ![PAT Creation](./.assets/pat-creation.png)

> At the moment, the expiration cannot be extended to more than 30 days due to security reasons. We are working on a solution.

- Click 'Create' and save the output; you won't be able to display it again.

Now, **create the service connection** as following:

> CAUTION: You might require elevated permissions to perform this task. Please ask the project lead if you do not have sufficient rights for this.

- Select 'Project Settings' on the bottom left
- Under 'Pipelines', select 'Service Connections'
- Click 'New service connection' on the top right and select 'Azure Repos/Team Foundation Server' as connection type
- Add "https://dev.azure.com/sartorius" as Connection URL
- Paste your PAT from the prerequisites and click 'Verify'
- Add the name of the service connection, e.g. "sc-ados-sartorius-glob_pipeline-templates-git-read" and, if you want, a description text
- if you want to grant all pipelines the permission to use this service connection, tick the corresponding box.
- Click 'Verify and save' when you're done
  ![Service Connection Creation](./.assets/sc-creation.png)

### Import the templates into your pipeline

Once we have the service connection, we can use it to access the templates repo in all our pipelines.
For this, add the following snippet to your pipeline yaml file; if your service connection has a different name, please replace the 'endpoint' name:

```resources:
  # check out the templates repository from the https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates
  repositories:
    # name for referencing this resource later on
    - repository: templates
      type: git
      # Service connection that will be used to access the ADOS organization
      endpoint: sc-ados-sartorius-glob_pipeline-templates-git-read
      # The name of the repository we want to use
      name: glob_pipeline-templates/templates
      # The reference to a commit of the repo we want to check out. Ideally, use a tag (as below) or - not recommended! - a branch name like 'main' or 'feature/fancy-script'
      ref: "refs/tags/0.2"

```

Then, the templates repo can be checked out and used like this:

```text

[...]
# make sure to include checkout: self otherwise your git repo won't be checked out.
- checkout: self
# checkout templates repo as defined above
- checkout: templates
# use file from within the templates repo, path starting from the root of the repo if you use @templates
- template: steps/docker/docker-build.step-template.yml@templates
  # Pass all required parameters to the template as key-value-pairs
  parameters:
    someKey: someValue
    anotherKey: anotherValue
[...]

```

### Usage of different versions/tags

In order to determine which version to use or when to increase it, read the following section for further information.

#### Versioning Mechanism

For versioning, we use git tags created by semantic-release that consist of `major`.`minor`.`patch`.

#### Breaking/Major Changes

Eventually, we will need to introduce 'breaking/major changes' like renaming files or variables, changing the behavior of some scripts or something similar.
Changes like that will **never** be implicit and will only be applied to your pipelines if you increase the major or minor version numbers for the templates repo resource.

You can keep using your references to older versions as long as they work well; however, we currently do not plan to patch older versions due to limited resources for that.

In order to inform you about the changes that led to releasing a new minor or major version, we will provide some release notes.
We are still in the process to determine how to do this best.

## Development of/Contribution to the central templates

Please refer to [CONTRIBUTING.md](./.azuredevops/CONTRIBUTING.md).

#### Testing

- later on: testing of new features/scripts
  - check if steps are valid/compile
  - check if output/functionality is correct

## Open Questions

- how to test things? Put this into the pre-pr pipeline
- where to put additional README.mds
- having one vs multiple repos
- interview users of this repo from different departments -> requirements engineering
- add additional processes, e.g. for Bug reporting, feature requests, ...
  -> Usage of Work Items or similar
- Coding Guidelines
