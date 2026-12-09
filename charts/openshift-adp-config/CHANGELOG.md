# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-09

### Added

- `veleroVolumeSnapshotClasses`: Kyverno `MutatingPolicy` labels the listed VolumeSnapshotClasses with `velero.io/csi-volumesnapshot-class=true` (existing and newly created ones)

## [1.0.4] - 2026-11-05

- OADP v1.5.8

## [1.0.3] - 2025-11-18

### Fixed

- Formatting openshift.io/oadp label to True in transform-restore-secret kyverno rule

## [1.0.2] - 2025-11-17

### Fixed

- Formatting openshift.io/oadp label to True

## [1.0.1] - 2025-11-07

### Fixed

- Fix ArgoCD sync drift due to auto-generated missing : skipBackgroundRequests: true

## [1.0.0] - 2025-10-31

_Initial release._
