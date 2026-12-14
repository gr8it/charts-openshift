---
name: review-chart
description: Review a Helm chart change in charts-openshift (a PR, branch diff, or chart folder) against the repo's conventions and Definition of Done, then report actionable findings. Use when asked to "review this chart", "review PR #N", "check chart X against conventions", or similar — not for writing a chart (use new-chart or migrate-chart for that).
---

# Review chart

Review a chart change against `.github/copilot-instructions.md` (symlinked as `CLAUDE.md`) and `.github/instructions/helm.instructions.md`. The bar is the repo's Definition of Done, not "it renders". This skill is **read-only**: it reports, it does not fix, commit, or comment on the PR unless the user explicitly asks.

## 1. Establish scope

- **Target:** PR number (`gh pr diff <N>`, `gh pr view <N>`), current branch (`git diff main...HEAD`), or a chart folder. If unclear, ask.
- **Changed charts:** list `charts/<name>/` folders touched by the diff. Review each separately.
- **New vs. modified vs. migrated chart:** a new chart must meet every convention; a modified legacy chart is reviewed on what the diff touches. Many existing charts predate current conventions (e.g. most lack `values.schema.json`) — report such gaps as `pre-existing`, not as blockers, unless the diff adds the kind of value/template the missing piece would cover.
- **Migration?** If the PR replaces static manifests from a conf repo (`ocp-<env>/<component>/`), resolve which `conf-*` repo applies (session grants or task context; ask if ambiguous) and read — never edit — the source manifests for the equivalence check in step 3.

## 2. Run the gates

Only these commands — never anything that touches a cluster (`helm install/upgrade`, `oc/kubectl apply`, `helmfile apply/sync`):

```bash
CHARTFOLDER=<name> make lint
CHARTFOLDER=<name> make unittest
helm template <name> charts/<name> -f charts/<name>/values.example.yaml   # repeat per values.example.*.yaml
git diff main...HEAD -- charts/<name>/Chart.yaml                          # version bumped?
```

A failing gate is always an `important` finding — quote the error output.

## 3. Check — in this order

### Definition of Done

- [ ] `version` bumped in `Chart.yaml` (SemVer; bump size matches change — breaking values change ⇒ major)
- [ ] `kubeVersion` set in `Chart.yaml`, derived from the OpenShift release(s) the author selected for the use case, `-0` suffix present, upper bound only if tied to specific OpenShift minors, consistent with APIs used; legacy `'>=1.16-0'` style values flagged. Don't prescribe a specific version — if missing, suggest e.g. `kubeVersion: ">=1.32.0-0"` (OpenShift 4.19) as an example only, the author picks the version that fits
- [ ] `CHANGELOG.md` updated (Common Changelog format)
- [ ] `values.yaml` minimal, documented; globals only as commented `## uses following global values => do not set here` block
- [ ] `values.example.yaml` realistic, non-secret, sets all used `apc-global-overrides` (incl. optional: proxy, CA certs), exercises every optional feature path
- [ ] `values.lint.yaml` present only if needed, contains nothing already defaulted in `values.yaml`
- [ ] `values.schema.json` present, `additionalProperties: false`, covers every new structured value, validates `values.example.yaml`
- [ ] `tests/snapshot_test.yaml` + cases for each conditional (toggle on/off, optional resource rendered/not rendered, `require-` helpers failing)
- [ ] Branch/PR name contains Jira ID (`SPEXAPC-NNNN`)

### Values conventions

- No knob that isn't a genuine per-environment difference (image tag, replicas, resources, feature toggle). Flag URLs/hostnames/names that should be built from convention + `apc-global-overrides` helpers.
- No value unused by templates; no `| default` duplicating a `values.yaml` default.
- lowerCamelCase keys, flat over nested, empty optional sections typed (`{}` / `[]`).
- Secure defaults: admin APIs off, `insecureSkipTLSVerify: false`; defaults reflect production, not QA.
- `image.pullPolicy`: `IfNotPresent` for pinned tag, `Always` for `latest`. Image refs are FQDNs; prefer digest over tag.

### Templates

- `namespace: {{ .Release.Namespace }}` on every namespaced resource — check the rendered output, not just the source.
- No hardcoded cluster/environment values; `apc-global-overrides` helpers used, `require-` variant for mandatory ones. New shared config belongs in `apc-global-overrides` (with README entry + unittests in `library-charts-unittests/`).
- One resource per template file; standard labels via `_helpers.tpl`; Service selectors match pod labels.
- **Forbidden:** `lookup`, `extraObjects`/`extraManifests`, hardcoded `fullnameOverride`, code duplicated from another repo instead of a dependency, committed secrets (must be ExternalSecret / PushSecret), real/private URLs in docs (use `example.com`).
- Component naming: `<component>`, `-operator`/`-helm` (install only), `-config`/`-instance`/`-policies`.
- Operators installed via ACM `OperatorPolicy`; on version bump the **currently installed CSV stays** in `versions` next to the target.
- Dependencies pinned; `apc-global-overrides` at a current version (check `charts/apc-global-overrides/Chart.yaml`).

### Security & reliability (rendered manifests)

- `runAsNonRoot: true`, no fixed UID (OpenShift `restricted` SCC), `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, `capabilities.drop: [ALL]`; no privileged/host namespaces/hostPorts without justification.
- Requests/limits, readiness/liveness (startup where relevant) probes.
- Least-privilege RBAC — flag wildcard verbs/resources and cluster-scoped roles that could be namespaced.
- Deprecated/alpha APIs; immutable-field changes (StatefulSet `volumeClaimTemplates`, selectors) that break upgrades.

### PrometheusRule (if present)

- Chart labels via `<chart>.labels`; `severity`, `vendor: aspecta`, `team: platform` (other values need justification).
- Alert names prefixed with component; selectors scoped to the release; no hardcoded configurable namespace.
- CrashLoopBackOff via `max_over_time(kube_pod_container_status_waiting_reason{…,reason="CrashLoopBackOff"}[5m]) > 0`.
- `== 0` paired with `absent(...)`; no `for:` on `rate()`/`increase()`.
- Metric names/labels must be verified against real metrics — if you can't verify, say so explicitly rather than approving.

### Migration equivalence (migrations only)

Diff `helm template` output against the static manifest for at least one environment (prefer dev01). Every difference must be intentional and explained in the PR; anything else is a finding. Each per-environment difference must be either an `apc-global-overrides` helper or a genuine business value — not copy-paste drift promoted to a value.

### Scope discipline

Flag changes not traceable to the PR's stated purpose (drive-by refactors, reformatting, speculative configurability).

## 4. Report

- **Summary:** 2–3 bullets on overall health + verdict (ready / changes needed).
- **Gates:** lint / unittest / template — ✅ or ❌ with output excerpt.
- **Findings,** most severe first. Each one has:
  - severity: `important` (introduced by this change / DoD violation) · `pre_existing` · `nit`
  - location as `charts/<name>/<file>:<line>`
  - (a) rationale — which rule, (b) suggested change as a short snippet/diff, (c) a quick check to verify the fix (a command or rendered-output grep)
- When several fixes are valid, recommended one first, trade-offs in one line.
- Don't pad: if a section has no findings, omit it.

## 5. Boundaries

- Don't edit files unless the user asks to apply fixes; then apply only the reported findings and re-run the gates.
- Post PR comments only on explicit request (`gh pr review` / `gh pr comment`).
- Never approve or merge the PR, never `make publish`, never force-push, never touch the conf repo.
