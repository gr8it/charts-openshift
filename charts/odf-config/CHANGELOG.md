# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-21

### Added

- `reclaimSpace`: optional extra `ReclaimSpaceCronJob` (fstrim) per listed RBD PVC with its own schedule. ODF 4.20 overwrites per-PVC schedule annotations with the StorageClass `@weekly`, so high-churn PVCs need their own cron job. The default (empty list) renders nothing.

## [1.0.1] - 2026-12-09

### Changed

- Set kube-rbac-proxy resource requests and limits for ocs-metrics-exporter.

## [1.0.0] - 2026-08-17

_Initial release._

- `NetworkAttachmentDefinition`, `StorageCluster`, `LocalVolumeDiscovery` and `LocalVolumeSet` rendering.
- Dedicated `odf-network` `NodeNetworkConfigurationPolicy` for ODF host interfaces.
- Optional promiscuous-mode `MachineConfig`; on hub clusters (`apc-global-overrides.clusterIsHub`) it is rendered as a ConfigMap for hosted clusters.
