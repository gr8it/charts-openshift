# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-11-19

### Changed

- **Breaking:** requires Kyverno >= 1.19, `patch-l2advertisement` `ClusterPolicy` migrated to CEL
- `patch-l2advertisement` adds the whole `spec` to an L2Advertisement without one (JSON Patch cannot add `/spec/interfaces` below a missing parent)
- `apc-global-overrides` 1.5.0 → 2.0.1

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

## [1.1.0] - 2026-02-24

_([SPEXAPC-12700](https://aspecta.atlassian.net/browse/SPEXAPC-12700))_

### Fixed

- spoke clusters IPAddressPool and L2Advertisement rendering
