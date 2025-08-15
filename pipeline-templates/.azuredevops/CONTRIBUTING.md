# Contributing to our pipeline templates

Thank you for considering contributing to our global pipeline templates! We welcome contributions from the community and are excited to collaborate with you. Please take a moment to review this document to make the contribution process easy and effective for everyone involved.

## Table of Contents

1. [How to Contribute](#how-to-contribute)
2. [Semantic Commit Messages](#semantic-commit-messages)
3. [Versioning with Semantic Release](#versioning-with-semantic-release)

## How to Contribute

- **Bug Reports & Feature Requests**: Please contact the IT Platform Engineering team at devops@sartorius.com or other channels.
- **Pull Requests**: We welcome pull requests. Please ensure your changes are well-documented and include tests where applicable.

## Coding Style

- policy: prefer using locally testable scripts instead of having functionality directly in the templates
- file names
- variable name
- ...

## Documentation

- all RegEx needs to be documented and explained.
- everything that is not 'obvious' needs to be explained in a comment.
- when adding a new script, please add a comment at the top explaining the purpose of the script.
- parameters require a comment explaining what they are for. displayName can be used for that purpose.

## Semantic Commit Messages

We use **semantic commit messages** to streamline the process of versioning and changelog generation. Please follow the conventions below:

- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation changes
- `chore`: Other changes

**Example**: `feat: add snyk-scan template`

## Versioning with Semantic Release

We use **semantic-release** to automate versioning and package publishing. The version consists of the following `major`.`minor`.`patch`. The version is determined by the types of commits in the codebase:

- **fix:** will trigger a patch (fix) release.
- **feat:** will trigger a minor (feature) release.
- **BREAKING CHANGE:** or **perf:** will trigger a major (breaking) release.

### How It Works

1. **Commit Messages**: Ensure your commit messages follow the semantic format.
2. **Create a PR**: By creating a PR, semantic-release will already try to determine the next version and post it as a comment on your PR.
3. **Automated Release**: On merging to the `main` branch, semantic-release will automatically determine the new version, update the changelog, and publish the release.

For more information, refer to the [semantic-release documentation](https://semantic-release.gitbook.io/semantic-release/).

## Thank You!

Your contributions are greatly appreciated. Thank you for helping to improve our pipelines!
