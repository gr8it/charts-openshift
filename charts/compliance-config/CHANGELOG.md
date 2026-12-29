# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.1.0] - 2026-12-29

_(SPEXAPC-34977)_

### Added

- add metrics Service, ServiceMonitor and PrometheusRule with the `NonCompliant` alert for hosted (spoke) clusters, where the operator doesn't create them. Restart the operator after the upgrade

## [2.0.1] - 2026-12-28

_(SPEXAPC-34977)_

### Changed

- disable the etcd certificate rules in the `apc-<cluster>-hypershift` profiles, they report false positives for hosted clusters since OpenShift 4.20
- bump apc-global-overrides to 2.1.0
- correct the 2.0.0 upgrade note, profiles of removed hosted clusters must be deleted manually

### Added

- disable the audit logging rules if `global.apc.apiServerAuditProfile` is None

## [2.0.0] - 2026-12-28

_(SPEXAPC-34977)_

### Changed

- **Breaking:** configure hosted (spoke) clusters using `hostedClusters` instead of profiles hardcoded for dev01, test01 and prod01. Hub clusters must set the value, otherwise the hosted clusters are no longer scanned. Profiles of clusters not listed must be deleted manually
- derive the hosted cluster namespaces exempted from the NetworkPolicy check in the apc-ocp4-cis profile from `hostedClusters`

### Added

- add values.schema.json

## [1.0.2] - 2026-12-28

_(SPEXAPC-34977)_

### Changed

- exempt namespaces bamoe-licensing, netobserv and xca from the NetworkPolicy check in the apc-ocp4-cis profile
- exempt SCCs ceph-csi-op-scc, restricted-v3, nested-container and insights-runtime-extractor-scc from the allowed capabilities check
- set kubeVersion to >=1.32.0-0 (OpenShift 4.19)

### Fixed

- replace rule ocp4-kubelet-configure-tls-cipher-suites-ingresscontroller, no longer available in Compliance Operator 1.10.1, with ocp4-ingress-controller-tls-cipher-suites
- remove unrestricted-apc-gitlab-runner from the SCC exemption rationale, it was never part of the exemption regex
- correct the etcd encryption rationale in all profiles and reference the documented exception
- remove unsupported scanSettingBinding.profiles value from README

## [1.0.1] - 2025-01-22

## Changed

- update to new version and removed spec: field (its not defined in CRDs)

## [1.0.0] - 2025-12-05

_([SPEXAPC-4733](https://aspecta.atlassian.net/jira/software/c/projects/SPEXAPC/boards/109?issueType=3&selectedIssue=SPEXAPC-4733))_

### Created

- created compliance config templates
