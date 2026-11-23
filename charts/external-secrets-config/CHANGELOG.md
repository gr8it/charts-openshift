# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.5.1] - 2026-11-23

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

### Changed

- `orphanDownstreamOnPolicyDelete: true` on synchronized generate rules of `app-project-eso-vault` (`secret-store`, `auth-delegator`), `policy-svc-vie`, so the generated resources are kept when the ClusterPolicy is replaced by its Kyverno CEL policy

## [1.5.0] - 2026-03-11

### Added

- Config map with certificate from globals ([SPEXAPC-13224](https://aspecta.atlassian.net/browse/SPEXAPC-13224))
