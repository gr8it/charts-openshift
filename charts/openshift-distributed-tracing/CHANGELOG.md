# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.1] - 2026-12-16

### Fixed

- disable background (reports) scan of the `<stack>-tempo-sync-tenants` `MutatingPolicy`, it applied the TempoStack mutation to the Namespace and fired the `KyvernoPolicyResultsError` alert. Tenant sync is not affected
- disable background (reports) scan of the `<stack>-tempo-cleanup-tenants` `MutatingPolicy` as well, it has nothing to report for a policy triggered by DELETE. Tenant cleanup is not affected

_([SPEXAPC-36146](https://aspecta.atlassian.net/browse/SPEXAPC-36146))_

## [2.0.0] - 2026-11-19

### Changed

- **Breaking:** requires Kyverno >= 1.19, `ClusterPolicies` migrated to CEL, names kept
- `<stack>-generate-tenant-clusterrole` → `GeneratingPolicy` (existing ClusterRoles/ClusterRoleBindings are adopted)
- `<stack>-tempo-sync-tenants` and `<stack>-tempo-cleanup-tenants` → `MutatingPolicy` mutating the existing TempoStack; tenant presence is checked on the TempoStack itself
- `<stack>-generate-tenant-clusterrole` keeps the generated resources when the policy is deleted (`orphanDownstreamOnPolicyDelete`), same as the pre-2.0.0 `ClusterPolicy`, so rolling back to the `ClusterPolicy` does not delete them

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

## [1.1.1] - 2026-11-23

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

### Changed

- `orphanDownstreamOnPolicyDelete: true` on synchronized generate rules of `generate-clusterrole-tempo`, so the generated resources are kept when the ClusterPolicy is replaced by its Kyverno CEL policy

## [1.1.0] - 2026-07-10

### Changed
- Added tokenreviews (authentication.k8s.io) and subjectaccessreviews (authorization.k8s.io) permissions to the Kyverno background controller ClusterRole, required due to a breaking change in ([Tempo operator 0.16.0](https://github.com/grafana/tempo-operator/blob/main/CHANGELOG.md#0160))
- Added missing clusterrolebindings permissions to the Kyverno background controller ClusterRole

## [1.0.0] - 2026-05-12

_Initial release._
