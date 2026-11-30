# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.2] - 2026-11-30

### Changed

- Bump `apc-global-overrides` dependency to 2.0.1.
- Set `kubeVersion` to `>=1.32.0-0` (OpenShift 4.19).

### Added

- Set `PROMETHEUS_PUSHGATEWAY_URL` in Quay config, configurable via `quayConfig.prometheusPushgatewayUrl` (default `http://localhost:9091`), see [Red Hat KB 7149670](https://access.redhat.com/kb/7149670).
- Add `values.example.yaml` and a snapshot test.

## [1.0.1] - 2026-11-20

### Added

- Require per-cluster Vault paths and keys to use the object format.
- Allow configuring a Vault path and secret field key for each cluster.

## [1.0.0] - 2026-08-23

_Initial release._
