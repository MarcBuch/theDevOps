# npm Steps

This is a collection of steps for npm.

## npm auth

> Deprecated, does not include the new auth flow used in the npm ci template.

This step handles the login to Artifactory.

## npm ci

This step automatically handles the login to Artifactory and runs `npm ci` with optional caching.

### Example Usage

> Example does not include the `resource` declaration of in pipeline YAMLs. Make sure to add it!

```YAML
- template: steps/npm/npm-ci.yml@templates
  parameters:
    workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/frontend
    artifactoryUser: $(ARTIFACTORY-USER)
    artifactoryToken: $(ARTIFACTORY-TOKEN)
    npmRepository: 'it_configurator-tools-npm'
    npmScope: registry
    enableCaching: true
```

## npm build

Executes `npm run build` with an optional build commmand.

### Example Usage

> Example does not include the `resource` declaration of in pipeline YAMLs. Make sure to add it!

```YAML
- template: steps/npm/npm-build.yml@templates
  parameters:
    workingDirectory: $(Build.Repository.LocalPath)/$(Build.Repository.Name)/frontend
    npmBuildCommand: run build
```

## npm publish

> Deprecated, due to npm auth template being deprecated.

Runs the npm auth template and executes `npm publish`.
