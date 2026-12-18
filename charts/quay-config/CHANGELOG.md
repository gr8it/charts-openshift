# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.1] - 2026-12-16

### Fixed

- disable background (reports) scan of the Argo CD sync trigger `MutatingPolicy`, it has nothing to report for a policy mutating another object on UPDATE.

_([SPEXAPC-36146](https://aspecta.atlassian.net/browse/SPEXAPC-36146))_

## [2.0.0] - 2026-12-09

### Changed

- **Breaking:** requires Kyverno >= 1.19, Argo CD sync trigger `ClusterPolicy` migrated to CEL, mutating the existing Application; it ignores the re-evaluation Kyverno runs on policy create/update, so deploying the policy does not trigger a sync

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

## [1.0.4] - 2026-12-08

### Added

- `PrometheusRule` with alert `QuayDatabasePVCUsageHigh` raised when the Quay database PVC uses more than `dbVolumeUsageAlertGi` GiB (default `30`), pointing to the [ops-quay runbook](https://github.com/gr8it/privatecloud/blob/develop/docs/other/ops-quay.md).

## [1.0.3] - 2026-12-01

### Changed

- Raise default `quay` component CPU limit from 3 to 6 cores to reduce CPU throttling of `quay-app` pods.

### Added

- Optional chart-owned HorizontalPodAutoscalers for `quay-app` and `quay-mirror` replacing the operator-managed ones, enabled via `hpa.enabled` (default `false`). Replicas and CPU target are configurable per component via `hpa.quay` (default CPU target 60 %) and `hpa.mirror` (default CPU target 90 %).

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
