# Changelog

## [2.1.1] - 2026-12-10

### Removed

- `cluster_policy_governance_info` from the hub metrics allowlist again: the governance alerts are evaluated by each cluster's own monitoring (`monitoring` chart), not by the observability Thanos Ruler

_([SPEXAPC-35735](https://aspecta.atlassian.net/browse/SPEXAPC-35735))_

## [2.1.0] - 2026-12-10

### Added

- `cluster_policy_governance_info` (ACM governance policy compliance) added to the hub metrics allowlist
- `kubeVersion: ">=1.32.0-0"` (OpenShift 4.19+) in `Chart.yaml`
- `values.schema.json` validating chart values (unknown keys are rejected)
- `values.example.yaml`; snapshot test now renders it, including proxy settings

### Changed

- `apc-global-overrides` dependency bumped from 1.8.0 to 2.0.1 (no rendered output change)

_([SPEXAPC-35735](https://aspecta.atlassian.net/browse/SPEXAPC-35735))_

## [2.0.0] - 2026-11-19

### Changed

- **Breaking:** requires Kyverno >= 1.19, `generate-thanos-object-storage-secret` and `generate-thanos-tls-ca-secret` `Policies` migrated to CEL, names kept so existing Secrets are adopted
- `thanos-object-storage` Secret carries `cluster.open-cluster-management.io/backup: ""` (set by the MCO operator for ACM hub backups), so the synchronized `GeneratingPolicy` does not strip it

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

## [1.2.0] - 2026-10-20

### Added

- Kyverno `Policy` generating the `thanos-tls-ca` Secret from the `openshift-service-ca.crt` ConfigMap on hub clusters

## [1.1.1] - 2026-09-23

### Removed

- Gitlab, CICD availability dashboards, report and panels

## [1.1.0] - 2026-08-27

_([SPEXAPC-3367](https://aspecta.atlassian.net/browse/SPEXAPC-3367))_

### Added

- MongoDB instance report metrics added to the UWL allowlist
- MongoDB instances per namespace panel to the "MongoDB service availability" dashboard

## [1.0.0] - 2026-04-25

Initial version.
