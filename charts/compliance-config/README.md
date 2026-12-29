# Compliance Config

This chart delivers ScanSetting, ScanSettingBinding, and optional TailoredProfile resources for the OpenShift Compliance Operator. Use it together with the `compliance-operator` chart, which installs the operator via ACM OperatorPolicy.

The namespace `openshift-compliance` is managed by ArgoCD through `managedNamespaceMetadata` in the gitops configuration.

## Templates

1. **ScanSetting** – Configures storage, tolerations, and scheduling of CIS scans.
2. **ScanSettingBinding** – Binds the ScanSetting to the built-in `ocp4-cis-node` profile.
3. **TailoredProfiles** (hub only) – Rendered only on hub clusters (when `apc-global-overrides.clusterIsHub=true`):
   - `apc-ocp4-cis` – custom CIS profile for the APC hub cluster
   - `apc-<cluster>-hypershift` – profile for a HyperShift hosted (spoke) cluster, one for each item of `hostedClusters`

## Hosted Clusters

List the hosted clusters in the values of the hub cluster:

```yaml
hostedClusters:
  - dev01
  - test01
```

For each cluster, the chart:

- renders the TailoredProfile `apc-<cluster>-hypershift` and adds it to the ScanSettingBinding
- exempts the namespaces `<cluster>`, `<cluster>-<cluster>`, `infrastructure-<cluster>` and `klusterlet-<cluster>` from the NetworkPolicy check of the hub profile

The HostedCluster must be in a namespace with the same name as the cluster. An empty list renders only the hub profile.

When a cluster is removed from the list, it is no longer scanned, but its TailoredProfile may stay on the hub, because the Compliance Operator sets an owner reference on it. Delete it manually.

The etcd certificate rules (`ocp4-etcd-cert-file`, `ocp4-etcd-peer-cert-file`, etc.) are disabled in the hosted cluster profiles. Since OpenShift 4.20, etcd of a hosted control plane is configured using environment variables, which the rules do not check.

## Audit Logging

The rules `ocp4-audit-logging-enabled` and `ocp4-openshift-api-server-audit-log-path` are disabled in the hub profile and all hosted cluster profiles if the audit profile is intentionally `None`, e.g. in a QA environment:

```yaml
global:
  apc:
    apiServerAuditProfile: None
```

The value applies to the hub and all its hosted clusters. It does not change the audit configuration of the clusters.

## Alerting

The Compliance Operator creates the `metrics` Service, the ServiceMonitor and the PrometheusRule with the `NonCompliant` alert itself, but not if it is installed with `PLATFORM=HyperShift`, which is used on hosted clusters. The chart therefore renders them on clusters with `global.apc.cluster.type: hcp`.

The operator waits for the serving certificate of the Service only 5 minutes after its start. Restart it after the Service is created for the first time:

```bash
oc rollout restart deployment/compliance-operator -n openshift-compliance
```

On hub clusters, install the operator with `PLATFORM=OpenShift`, otherwise the alert is missing.

## Key Values

```yaml
scanSetting:
  name: cis-scan-settings
  schedule: "0 1 * * *"

scanSettingBinding:
  name: cis-compliance
```

Except for the hosted cluster profiles, the bound profiles are defined by the chart and cannot be changed through values.

## Usage

- Install `compliance-operator` chart first to ensure the operator exists. On hub clusters, the TailoredProfiles are verified with operator v1.10.1.
- Install `compliance-config` in the same namespace.
  - On hub clusters, TailoredProfiles automatically render via `clusterIsHub` detection from `apc-global-overrides`.
  - On spoke clusters, ScanSetting, ScanSettingBinding and the [alerting](#alerting) resources render (no TailoredProfiles).
- Namespace is created by ArgoCD with labels: `openshift.io/cluster-monitoring=true` and `pod-security.kubernetes.io/enforce=privileged`.
