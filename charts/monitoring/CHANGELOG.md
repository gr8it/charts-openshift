# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.1.0] - 2026-12-10

### Added

- `acm-governance` `PrometheusRule` in `openshift-monitoring` alerting on ACM governance policies: non-compliant policy (15m) and unknown / pending compliance (1h)
  - every cluster (hub and spokes): `cluster_policy_governance_info` (`ACMClusterPolicyNonCompliant`, `ACMClusterPolicyStatusUnknown`)
  - hub only: `policy_governance_info` of propagated policies (`ACMPolicyNonCompliant`, `ACMPolicyStatusUnknown`)
- `kubeVersion: ">=1.32.0-0"` (OpenShift 4.19+) in `Chart.yaml`
- `values.lint.yaml` with the required global values, so `helm lint` runs without missing value warnings

### Changed

- `apc-global-overrides` dependency bumped from 1.9.0 to 2.0.1 (no rendered output change)

_([SPEXAPC-35735](https://aspecta.atlassian.net/browse/SPEXAPC-35735))_

## [2.0.0] - 2026-11-19

### Changed

- **Breaking:** requires Kyverno >= 1.19, `cluster-policy-application`, `cluster-policy-non-application` and `cluster-policy-cluster-monitoring` `ClusterPolicies` migrated to CEL, names kept so existing PrometheusRules are adopted
- `files/namespace-rules.yaml` uses the Kyverno CEL placeholder `(( object.metadata.name ))` instead of JMESPath `{{ request.object.metadata.name }}` and no longer escapes `{{ $labels }}`
- the three `GeneratingPolicies` keep the generated resources when the policy is deleted (`orphanDownstreamOnPolicyDelete`), same as the pre-2.0.0 `ClusterPolicy`, so rolling back to the `ClusterPolicy` does not delete them

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

## [1.3.3] - 2026-11-23

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

### Changed

- `orphanDownstreamOnPolicyDelete: true` on synchronized generate rules of `cluster-policy-application`, `cluster-policy-cluster-monitoring`, `cluster-policy-non-application`, so the generated resources are kept when the ClusterPolicy is replaced by its Kyverno CEL policy

## [1.3.2] - 2026-10-28

_([SPEXAPC-28123](https://aspecta.atlassian.net/browse/SPEXAPC-28123))_

### Changed

- disable backup creation to avoid duplication with OADP backup definition

### Added

- unit tests asserting Velero backup Schedules are not rendered by default and are rendered when `backups.enabled=true`

## [1.3.1] - 2026-10-08

_([SPEXAPC-20059](https://aspecta.atlassian.net/browse/SPEXAPC-20059))_

### Changed

- `vendor`/`team` labels of application namespace rules are taken from the `vendor`/`team` labels of the namespace, falling back to `platformAlertLabels`
- `cluster-policy-application` processes namespace updates made by the Kyverno background controller (`skipBackgroundRequests: false`), so labels set from the `project-metadata` ConfigMap reach the generated PrometheusRule

## [1.3.0] - 2026-10-01

_([SPEXAPC-20059](https://aspecta.atlassian.net/browse/SPEXAPC-20059))_

### Added

- Kyverno ClusterPolicies `cluster-policy-application` and `cluster-policy-non-application` generating PrometheusRules for user workload monitoring namespaces were moved from the `user-workload-monitoring-policy` chart

### Changed

- Alert rules moved from the `monitoring-prometheusrules` library chart into `namespace-rules.yaml` file
- Dependency on `monitoring-prometheusrules` removed
- `vendor`/`team` labels of all Kyverno-generated namespace rules, including application rules, are now read from `platformAlertLabels` values instead of using separate hardcoded labels

## [1.2.1] - 2026-09-11

### Fixed

- Render Microsoft Teams webhook URLs through External Secrets using the supported `webhook_url` field for both cluster and user-workload Alertmanager configurations, while preserving Alertmanager's nested templates through ESO escaping.

## [1.2.0] - 2026-09-03

_([SPEXAPC-8225](https://aspecta.atlassian.net/browse/SPEXAPC-8225))_

### Removed

- `allow-proxy` NetworkPolicies in `openshift-monitoring` and `openshift-user-workload-monitoring` (added in 1.1.0, not wanted)

### Changed

- Made alerts more readable.

## [1.1.8] - 2026-08-26

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Added

- `customerNameShort` and `customerName` external labels (via `apc-global-overrides.customerName`/`apc-global-overrides.require-customer` helpers) on ClusterMonitoring and UserWorkloadMonitoring Prometheus, per Labeling Rules decision

### Fixed

- User Workload Monitoring `remoteWrite` was enabled on all clusters regardless of hub/spoke status due to a Go-template truthiness bug in the `clusterIsHub` check; now correctly gated to hub only
- Remove redundant `managed_cluster` external label (duplicate of `clusterName`)

### Changed

- Bump `apc-global-overrides` dependency to 1.9.0

## [1.1.7] - 2026-08-11

_([SPEXAPC-20772](https://aspecta.atlassian.net/browse/SPEXAPC-20772))_

### Changed

- Bump dependency on `monitoring-prometheusrules` to 1.0.7 (adds `KubePodEvicted` alert)

## [1.1.6] - 2026-04-23

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Changed

- Add note to ceph.rules silence: fixed in OCP 4.17.6, remove after cluster upgrade

## [1.1.5] - 2026-04-23

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Changed

- Add KB reference comment to ceph.rules PrometheusRuleFailures silence

## [1.1.4] - 2026-04-23

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Changed

- Extend certificate expiration silence matcher with `result-client-cert-ocp4-cis-1-5` and `root-ca-ocp4-cis-1-5` to avoid false alerts on periodic cert rotation

## [1.1.3] - 2026-07-29

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Fixed

- conditional `prometheusrule-ldap-monitoring.yaml` behind `vaultBastionMonitoring.bastionIP`, matching the other vault-bastion templates — was rendering unconditionally into the `apc-monitoring-bastion` namespace, which doesn't exist on clusters without bastion monitoring enabled

## [1.1.2] - 2026-07-29

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Fixed

- `clusterMonitoring.prometheus.retention` default corrected from `7d` to `14d`, matching the actual standard on spoke clusters (dev01, test01) — mirrors the same fix already applied to `userWorkloadMonitoring.prometheus.retention`

## [1.1.1] - 2026-07-29

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Fixed

- Restored `PrometheusRuleFailures`/`ceph.rules` silence route in Alertmanager config, dropped during the raw-manifest-to-chart migration

## [1.1.0] - 2026-05-05

_([SPEXAPC-7744](https://aspecta.atlassian.net/browse/SPEXAPC-7744))_

### Changed

- Merged `cluster-monitoring` and `user-workload-monitoring` charts into this chart
- Added `ClusterMonitoringConfig`, `UserWorkloadMonitoringConfig`, AlertManager secrets and ExternalSecrets, AlertingRule, PrometheusRule, and NetworkPolicy templates
- Added `openshift-adp-backups` subchart dependency for Velero backup schedules
- Updated `apc-global-overrides` dependency to 1.8.0
- Hub detection via `global.apc.cluster.isHub` (replaces manual `hub.enabled` flag)

## [1.0.9] - 2026-02-27

_([ASPELAB-87](https://aspecta.atlassian.net/browse/ASPELAB-87))_

### Changed

- Added standard `monitoring.labels` to `clusterrole-admission-controller.yaml` for consistent resource tracking

## [1.0.8] - 2026-02-25

_([SPEXAPC-12860](https://aspecta.atlassian.net/browse/SPEXAPC-12860))_

### Changed

- Bump dependency on `monitoring-prometheusrules` to 1.0.6
- Added missing labels to Prometheus rules

## [1.0.7] - 2026-02-13

_([SPEXAPC-8954](https://aspecta.atlassian.net/browse/SPEXAPC-8954))_

### Changed

- Bump dependency on `monitoring-prometheusrules` to 1.0.5

## [1.0.6] - 2026-02-02

_([SPEXAPC-8954](https://aspecta.atlassian.net/browse/SPEXAPC-8954))_

### Changed

- Bump dependency on `monitoring-prometheusrules` to 1.0.4

## [1.0.5] - 2025-11-14

### Changed

- added verbs into prometheusrules resource

## [1.0.4] - 2025-11-12

### Changed

- added skipBackgroundRequests

## [1.0.3] - 2025-11-07

_chart type and clusterole_

### Changed

- added chart type: application
- added clusterrole-admission-controller.yaml
- bump version of dependency chart monitoring-prometheusrules

## [1.0.2] - 2025-10-30

_([SPEXAPC-7193](https://aspecta.atlassian.net/jira/software/c/projects/SPEXAPC/boards/109?selectedIssue=SPEXAPC-7193))_

### Changed

- Bump dependency on `monitoring-prometheusrules` from 1.0.0 to 1.0.3
- Bump dependency on `apc-global-overrides` from 1.3.0 to 1.4.0
