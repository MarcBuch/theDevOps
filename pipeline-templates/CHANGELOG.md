# Changelog

All notable changes to this project will be documented in this file.

## [1.2.4](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.2.3...v1.2.4) (2025-08-04)


### Bug Fixes

* api linting failure ([e491539](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/e49153966164f71633b679a9b4805de079fd74b9))

## [1.2.3](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.2.2...v1.2.3) (2025-08-04)


### Bug Fixes

* introduce api linting, introduce script for authentication, refactor error handling for apim pipelines ([d47e462](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/d47e4621a34a8eabff7af54cb809672438d70b3d))

## [1.2.2](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.2.1...v1.2.2) (2025-07-28)


### Bug Fixes

* updated readme file ([29e0068](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/29e00680de6b5c27bf556ee40917f7c9825f9514))

## [1.2.1](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.2.0...v1.2.1) (2025-07-25)


### Bug Fixes

* updated template params and readme ([2af471b](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/2af471b863e1198bb6f1cc98852f1bdfd89a246a))

## [1.2.0](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.1.1...v1.2.0) (2024-11-20)


### Features

* **steps/artifactory:** add report telemetry step ([3e05398](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/3e05398f139d3400ef59135a0f685860515b953c))
* **steps/azure:** add report telemetry step ([b26cb36](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/b26cb36060c88edde5e50bd21703497c11d32a22))
* **steps/docker:** add report telemetry step ([e81fd46](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/e81fd46d7cf0d2e5952f5dd2f0096d59ffa06c36))
* **steps/maven:** add report telemetry step ([478cd03](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/478cd03fd0eb88144e5f2a9fc7f2c15ef606007a))
* **steps/npm:** add report telemetry step ([632dd92](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/632dd92f7a67b71ec84ea3406bf40dc75500114c))
* **steps/semantic-release:** add report telemetry step ([f0a8313](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/f0a83132f8a787c366589faf9d22898188975e0d))
* **steps/snyk:** add report telemetry ([e9a6e2e](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/e9a6e2e893840ca1e578c66fed48b1b702262b17))
* **steps/terraform:** add report telemetry step ([4c62fb8](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/4c62fb8c4e197b87d5c18e950617ba29f9319f62))
* **steps:** add report-telemetry template ([75a23d2](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/75a23d205143a4bf0e62b84b158167aff5a91f27))


### Bug Fixes

* **steps/npm:** update call to report-telemetry with stricter path ([126383f](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/126383f6c549488d8ce1022a5685636f957b7c83))
* **steps/semantic-release:** update call to report-telemetry with stricter path ([a15b719](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/a15b7192d8800f3007d121680d074f39e25ea827))
* **steps/telemetry:** add continueOnError to report-telemetry template ([a86ace5](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/a86ace5f59444e695170830ee3d5b4eb81659267))

## [1.1.1](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.1.0...v1.1.1) (2024-10-09)


### Bug Fixes

* **updateSnykProps:** extend validEnvironments ([c9823a1](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/c9823a12e3c0ffd41ce00d25a18e9e3f93e75ecb))
* **updateSnykProps:** fix updateProject to support multiple environments and improve error handling ([6ccc25b](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/6ccc25b0c6b34392128b60d52691d66f2ef4371e))
* **updateSnykProps:** fix validation of environments property ([2dd02cb](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/2dd02cb5292d04b6d20b8758b63ddcd71b36ef9c))
* **updateSnykProps:** improve error handling on getProjectIds ([950a489](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/950a48959c40443cde9b845e1cacb684f36a77aa))

## [1.1.0](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/compare/v1.0.0...v1.1.0) (2024-09-25)


### Features

* PR 15135 add `projectNames` parameter to updateSnykProps script ([6a12fce](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/6a12fce884fee9d106d769ab0fdfdf4621787649))

## 1.0.0 (2024-09-23)


### Features

* add updateSnykTags zx script ([1e9bc51](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/1e9bc518137005f8e02fd91cfdac96a2b2a78a14))
* adjust updateSnykProps to work with different formats of tags ([5984966](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/59849660390cfb1a6bee5e59dd46979a196195bb))
* **PR 14654:** Add Backwards Compatibility to UpdateSnykProps ([81f6b23](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/81f6b23e3d8307aa58b307f76a937b4cc9f0c687))
* PR 15065 add changelog.md and release semantic-release 1.0.0 ([2167189](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/21671891f2f6623f7518bced0607fb978052cf71))


### Bug Fixes

* add snykApiToken parameter to snyk-update-props step ([36ed35e](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/36ed35e526f40e9f2e1962eed988ddcdc9775a19))
* fix name of the zx script ([225b4f6](https://dev.azure.com/sartorius/glob_pipeline-templates/_git/templates/commit/225b4f686dbdb565331f22f87db2a432c209a2f9))
