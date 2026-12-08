# APC Quay Registry

## High-level design

```mermaid
%%{init: {"layout": "elk"}}%%

flowchart LR

  subgraph 1[Quay]
    quay-registry[(APC Quay<br>Registry)]
  end

  subgraph 2[Jobs]
    job-admin[[init-admin]]
    job-org[[init-organizations]]
    job-prune[[prune-organizations]]
    job-robot[[init-robots]]
  end

  subgraph 3[Artifacts]
    quay-config("[Secret]<br>quay-config")
    quayadmin-secret("[Secret]<br>quayadmin")
    robot-accounts-secret("[Secret]<br>robot-accounts")
    postinstall-scripts("[ConfigMap]<br>postinstall-scripts")
    managed-orgs("[ConfigMap]<br>managed-orgs")
  end

  subgraph 4[Vault]
    ref-pull-secret
    cluster-pull-secrets@{ shape: procs, label: "cluster pull secret(s)"}
    quayadmin
    robot-accounts
  end

quay-config -.- quay-registry
postinstall-scripts -.- job-admin
postinstall-scripts -.- job-org
postinstall-scripts -.- job-prune
postinstall-scripts -.- job-robot

job-prune <-- read/update state --> managed-orgs

job-admin -- create quayadmin -->  quay-registry
job-admin -- store admin credentials --> quayadmin-secret -- pushsecret --> quayadmin

job-robot -- create robot account --> quay-registry
job-robot -- store/update robot account credentials --> cluster-pull-secrets
job-robot -- store/update robot account credentials --> robot-accounts-secret -- pushsecret --> robot-accounts

job-org -- create organizations --> quay-registry
ref-pull-secret -- get registry credentials --> job-org
job-org -- update registry credentials --> quay-registry
job-org -- update state --> managed-orgs
```

## Prerequisites

- Quay operator (min v3.17)
- ODF Storage with noobaa
- External Secrets Operator (min. v0.11.0)
- Crossplane with Vault provider (optional - required for automatic updates of clsuter pull-secrets)
- Kyverno (optional - required for automatic sync on pull-secret update)

> [!IMPORTANT]  
> Due to the way proxy registries are bootstrapped - only "host level" proxy registries is currently supported: i.e.: `quay.io`.
> Specifying a port, path or both will break the bootstrap process.

## Features

### Automatic credentials updates of quay proxy registries

If enabled (via `argocd.syncOnPullSecretUpdate`), this deployment will install a kyverno policy that will trigger argocd sync on each update of refSecret (`vault.refPullSecretPath`).  
If a credential in refSecret is updated or a new one is added, kyverno triggers an argocd sync which will re-run all postinstall jobs and will update the proxy registry configuration/credentials automatically.

### Automatic Vault Secret Updates

If enabled (via `vault.clusterPullSecretPath` dictionary), this deployment will automatically update cluster-config secrets on vault with robot account credentials for accessing this quay registry.

### Quay Credentials store

Quay will always generate new admin account on initial bootsrap. These credentials will be stored in vault under `apc-platform/<env>/<quay-namespace>/<Values.quayConfig.localAdminUser>`.  
Quay will generate a new robot account for each individual ocp cluster. Credentials for these robot account are stored in vault under `apc-platform/<env>/<quay-namespace>/robot-accounts`.

## Values

| Variable                        | Default                                                                                           | Description                                                                                                                                                                                                                                                                                                                                                                                            |
| :------------------------------ | :------------------------------------------------------------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `nameOverride`                  | `apc-registry`                                                                                    | Overrides the default (chart) name. Most manifest names use this as prefix.                                                                                                                                                                                                                                                                                                                            |
| `dbVolumeSize`                  | `200Gi`                                                                                           | Size of the quay database instance. 200Gi is the minimum.                                                                                                                                                                                                                                                                                                                                              |
| `dbVolumeUsageAlertGi`          | `30`                                                                                              | Database PVC usage in GiB above which the `QuayDatabasePVCUsageHigh` alert fires.                                                                                                                                                                                                                                                                                                                      |
| `quayConfig.tagExpiration`      | `2w`                                                                                              | How long to wait before expiring image tags.                                                                                                                                                                                                                                                                                                                                                           |
| `quayConfig.actionLogRetention` | `30d`                                                                                             | How long to keep audit logs in the database. These logs are never deleted but are moved to an archive on the preconfigured S3 bucket.                                                                                                                                                                                                                                                                  |
| `quayConfig.registryTitle`      | `APC Quay Registry`                                                                               | Cosmetics: Registry Title                                                                                                                                                                                                                                                                                                                                                                              |
| `quayConfig.registryTitleShort` | `APC Quay`                                                                                        | Cosmetics: Registry Short Title                                                                                                                                                                                                                                                                                                                                                                        |
| `quayConfig.localAdminUser`     | `quayadmin`                                                                                       | Name of the quay admin user - will be automatically created on during initial bootstrap.                                                                                                                                                                                                                                                                                                               |
| `imageProxyRegistries`          | `["docker.io", "quay.io", "ghcr.io", "registry.connect.redhat.com", "registry.redhat.io"]`        | List of registries to be used for image proxying.                                                                                                                                                                                                                                                                                                                                                      |
| `vault.refPullSecretPath`       | `null`                                                                                            | Path to a vault secret containing registry credentials. The secret key name should be `pull-secret` and the value is a dockerconfig.json format. Registry credentials found in here will be used for authenticating to the registries listed in `imageProxyRegistries`.                                                                                                                                |
| `vault.clusterPullSecretPath`   | `null`                                                                                            | Map of cluster names to Vault secret configuration. Each cluster must specify both `path` and `key`; use a `null` path to create its robot account without updating a Vault secret. Example:<pre>clusterPullSecretPath:<br> spokea1:<br> path: apc-platform/hcp/spokea1/pullSecret<br> key: pull-secret<br> spokea2:<br> path: apc-platform/hcp/spokea2/cluster-config<br> key: dockerconfigjson</pre> |
| `ocImage`                       | `<output of "oc adm release info --image-for=cli">`                                               | Image used by the postinstall jobs to perform various operations. The image must include `bash`, `oc-cli`, `curl` and `python3`. Get the image url for the cluster with `oc adm release info --image-for=cli`.                                                                                                                                                                                         |
| `argocd.syncOnPullSecretUpdate` | `true`                                                                                            | Forces an ArgoCD application sync each time the pull-secret (defined in `refPullSecretPath`) gets updated. This also re-creates all init jobs which in turn updates quay configuration if needed.                                                                                                                                                                                                      |
| `argocd.appName`                | `<Chart.name>`                                                                                    | ArgoCD application name for this quay deployment. This application will be set to sync on each pull-secret (`refPullSecretPath`) update if `argocd.syncOnPullSecretUpdate` is set to true.                                                                                                                                                                                                             |
| `argocd.appNamespace`           | `apc-gitops`                                                                                      | ArgoCD application for this quay deployment is created in this namespace.                                                                                                                                                                                                                                                                                                                              |
| `resourcesOverride.mirror`      | <pre>limits:<br> cpu: 1200m<br> memory: 2048Mi<br>requests:<br> cpu: 600m<br> memory: 512Mi</pre> | Requests/Limits override for the quay `mirror` component.                                                                                                                                                                                                                                                                                                                                              |
| `resourcesOverride.quay`        | <pre>limits:<br> cpu: 6000m<br> memory: 10Gi<br>requests:<br> cpu: 2000m<br> memory: 8Gi</pre>    | Requests/Limits override for the main `quay` component.                                                                                                                                                                                                                                                                                                                                                |
| `resourcesOverride.postinstall` | <pre>limits:<br> cpu: 500m<br> memory: 1Gi<br>requests:<br> cpu: 200m<br> memory: 512Mi</pre>     | Requests/Limits override for postinstall jobs.                                                                                                                                                                                                                                                                                                                                                         |
| `hpa.enabled`                   | `false`                                                                                           | Replace the operator-managed HPAs (fixed 90 % CPU/memory targets) with chart-owned HPAs for `quay-app` and `quay-mirror`. Sets the QuayRegistry `horizontalpodautoscaler` component to unmanaged. Requires Quay operator >= 3.12.5 / 3.13.1. See [Custom HorizontalPodAutoscaler](#custom-horizontalpodautoscaler).                                                                                    |
| `hpa.quay`                      | <pre>minReplicas: 2<br>maxReplicas: 20<br>targetCPUUtilization: 60</pre>                          | `quay-app` HPA, used when `hpa.enabled`. `minReplicas` must be <= `maxReplicas`. CPU target is a percentage of `resourcesOverride.quay.requests.cpu`; memory target is fixed at 90 %.                                                                                                                                                                                                                  |
| `hpa.mirror`                    | <pre>minReplicas: 2<br>maxReplicas: 20<br>targetCPUUtilization: 90</pre>                          | `quay-mirror` HPA, used when `hpa.enabled`. `minReplicas` must be <= `maxReplicas`. CPU target is a percentage of `resourcesOverride.mirror.requests.cpu`; memory target is fixed at 90 %.                                                                                                                                                                                                             |

## Custom HorizontalPodAutoscaler

With `hpa.enabled: true` the chart owns the `quay-app` and `quay-mirror` HPAs:

- The chart HPAs use the same names as the operator-managed ones (`<registry>-quay-app`, `<registry>-quay-mirror`). The operator does not delete its HPAs when the component becomes unmanaged, so ArgoCD takes over the existing objects instead of leaving two HPAs targeting one Deployment.
- `overrides.replicas: null` is set on the `quay` and `mirror` components, so the operator leaves the Deployment replica count to the HPA, as required by the [Red Hat custom HPA procedure](https://docs.redhat.com/en/documentation/red_hat_quay/3.17/html/deploying_the_red_hat_quay_operator_on_openshift_container_platform/advanced-configuration).
- Switching back to `false`: ArgoCD prunes the chart HPAs and the operator re-creates its own on the next reconcile.

## Quay Monitoring

### Exposing metrics

Metrics are exposed, when `PROMETHEUS_PUSHGATEWAY_URL` is set in Quay config, configurable via `quayConfig.prometheusPushgatewayUrl` (default `http://localhost:9091`), see as well [Red Hat KB 7149670](https://access.redhat.com/kb/7149670).

### Alerts

| Alert                      | Severity  | Condition                                                                                                         |
| -------------------------- | --------- | ----------------------------------------------------------------------------------------------------------------- |
| `QuayDatabasePVCUsageHigh` | `warning` | Quay database PVC (`<registry>-quay-postgres-*`) uses over `dbVolumeUsageAlertGi` GiB (default 30) for 15 minutes |

The database PVC (`dbVolumeSize`) is deliberately oversized, so the generic `KubePersistentVolumeFillingUp` alerts fire far too late. The growth is usually caused by action logs, see the [ops-quay runbook](https://github.com/gr8it/privatecloud/blob/develop/docs/other/ops-quay.md).

## TODO

- setup LDAP for user auth (<https://docs.redhat.com/en/documentation/red_hat_quay/3.17/html/manage_red_hat_quay/ldap-authentication-setup-for-quay-enterprise>)
- allow for custom ports and paths for proxy registries
