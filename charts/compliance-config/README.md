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
  - On spoke clusters, only ScanSetting and ScanSettingBinding render (no TailoredProfiles).
- Namespace is created by ArgoCD with labels: `openshift.io/cluster-monitoring=true` and `pod-security.kubernetes.io/enforce=privileged`.
