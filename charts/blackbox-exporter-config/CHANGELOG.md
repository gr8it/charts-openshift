# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.1] - 2026-11-23

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

### Changed

- `orphanDownstreamOnPolicyDelete: true` on synchronized generate rules of `blackbox-exporter-app-probe-promrules`, so the generated resources are kept when the ClusterPolicy is replaced by its Kyverno CEL policy

## [1.0.0] - 2026-01-13

_([SPEXAPC-7741]https://aspecta.atlassian.net/browse/SPEXAPC-7741)_
_Initial release._