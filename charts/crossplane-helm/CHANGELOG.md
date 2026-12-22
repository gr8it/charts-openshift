# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

_If you are upgrading: please see [`UPGRADING.md`](UPGRADING.md)._

## [2.6.1] - 2026-12-22

### Changed

- Raise Crossplane core CPU limit from `250m` to `1` (`values.yaml`, `values-sno.yaml`)


## [2.6.0] - 2026-11-10

_([SPEXAPC-26333](https://aspecta.atlassian.net/browse/SPEXAPC-26333))_

_Upgrade from 2.5.0 only. Crossplane must be upgraded one minor version at a time._

### Changed

- Bump `Crossplane` to 2.4.3
  - every installed provider and function gets a new package revision on upgrade, so their pods restart

## [2.5.0] - 2026-11-10

_([SPEXAPC-26333](https://aspecta.atlassian.net/browse/SPEXAPC-26333))_

_Upgrade from 2.4.0 only. Crossplane must be upgraded one minor version at a time._

### Changed

- Bump `Crossplane` to 2.3.7

## [2.4.0] - 2026-11-10

_([SPEXAPC-26333](https://aspecta.atlassian.net/browse/SPEXAPC-26333))_

_Upgrade from 2.3.0 only. Crossplane must be upgraded one minor version at a time._

### Changed

- Bump `Crossplane` to 2.2.7

## [2.3.0] - 2026-10-05

_([SPEXAPC-26333](https://aspecta.atlassian.net/browse/SPEXAPC-26333))_

### Added

- Added `monitoring-reminder` dependency to support configuring a `CrossplaneVaultTokenExpirySoon` reminder for the static Vault token used by the Crossplane vault provider
- Added PodMonitor for Crossplane provider pods
- Added `CrossplaneProviderDown`, `CrossplaneProviderMetricsDown`, `CrossplaneManagedResourcesNotSynced` and `CrossplaneManagedResourcesNotReady` alerts

### Changed

- Bumped `apc-global-overrides` to 1.10.0

### Fixed

- `CrossplaneControllerDown` and `CrossplaneRBACManagerDown` alerts fire also when the pod is running but its metrics cannot be scraped

## [2.2.2] - 2026-08-03

_([SPEXAPC-21171](https://aspecta.atlassian.net/browse/SPEXAPC-21171))_

### Changed

- Changed memory limit for Crossplane resources

## [2.2.1] - 2026-03-11

_([SPEXAPC-12529](https://aspecta.atlassian.net/browse/SPEXAPC-12529))_

### Fixed

- Added PodMonitor for Crossplane RBAC manager to fix `CrossplaneRBACManagerDown` alert (missing job label caused alert to fire permanently)

## [2.2.0] - 2026-02-15

_([SPEXAPC-12529](https://aspecta.atlassian.net/browse/SPEXAPC-12529))_

### Added

- Added PodMonitor for Crossplane controller metrics scraping
- Added PrometheusRule with alerts: `CrossplaneControllerDown`, `CrossplaneReconciliationErrors`, `CrossplaneRBACManagerDown`

## [2.1.0] - 2026-02-02

_([SPEXAPC-12155](https://aspecta.atlassian.net/browse/SPEXAPC-12155))_

### Changed

- Bump `Crossplane` to 2.1.3

## [2.0.0] - 2026-02-02

_([SPEXAPC-12155](https://aspecta.atlassian.net/browse/SPEXAPC-12155))_

### Changed

- Bump `Crossplane` to 2.0.6

## [1.6.0] - 2026-02-02

_([SPEXAPC-12155](https://aspecta.atlassian.net/browse/SPEXAPC-12155))_

### Changed

- Bump `Crossplane` to 1.20.4
- Bump `apc-global-overrides` to 1.5.0

## [1.5.0] - 2025-10-14

..

## [1.0.0] - 2025-06-27

_Initial release._
