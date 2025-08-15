# Snyk Scripts

This is a collection of scripts for Snyk. Currently it can be used to update properties of a project in Snyk, similar to the existing step for the `.snyk-tags` file.

## Expected structure of `.snyk-tags` file.

The structure of the `.snyk-tags` file can vary. The most widely used structure is like the following.

```yaml
environment: internal
businessCriticality: low
lifecycle: production
tags:
  - division=support-functions
  - department=it
  - team=platform-engineering
  - po=marc.buchardt
  - product=container-platform
```

### Tags

The `tags` property can either be like this:

```yaml
tags:
  - division=support-functions
  - department=it
  - team=platform-engineering
```

Or like this:

```yaml
tags:
  - division: support-functions
  - department: it
  - team: platform-engineering
  - po: marc.buchardt
  - product: container-platform
```

### Environment

The `environment` property can either be like this:

```yaml
environment: internal
```

Or like this:

```yaml
environment: internal,external
```

### New format

By introducing the capability of updating the project owner property with updateSnykProps, we have to extend the structure of the `.snyk-tags` file.

```yaml
projectName: glob_container-platform/platform-directory
snykOrg: sartorius
projectOwner: marc.buchardt@sartorius.com
environment: internal
businessCriticality: low
lifecycle: production
tags:
  # ...
```

To further improve the search for the snyk projects, you can set a list of project names instead of a single `projectName`. If both are present, `projectNames` will be prefered.

```yaml
projectNames:
  - platform-directory
  - glob_container-platform/platform-directory
  - container-platform/rollout.argoproj.io/platform-directory
snykOrg: sartorius
projectOwner: marc.buchardt@sartorius.com
environment: internal
businessCriticality: low
lifecycle: production
tags:
  # ...
```

## Retrieving an API Token

An API token can be retrieved from the Snyk UI at Account > General.

### updateSnykProps

The `updateSnykProps.mjs` script allows teams to update not only basic properties and tags on a Snyk project, but also the project owner for all projects that match the projectName pattern. Works with the regular Developer permission.

The script looks for the `.snyk-tags` file in the same directory it has been called. If the keys `projectName`, `snykOrg` or `projectOwner` are missing, the script will just exit without changes. In addition, the script has also been adapted to the different formats of the `tags` property.

## How to run

```shell
SNYK_API_TOKEN="" npx zx updateSnykProps.mjs
```
