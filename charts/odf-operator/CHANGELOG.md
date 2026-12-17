# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.4.0] - 2026-12-16

### Changed

- ODF `stable-4.19` / `v4.19.28-rhodf` → `stable-4.20` / `v4.20.24-rhodf`.

## [1.3.3] - 2026-12-01

- `odf-operator.v4.19.26-rhodf` → `odf-operator.v4.19.28-rhodf` (current `stable-4.19` channel head); added to `versions`

## [1.3.2] - 2026-11-24

- Added `odf-operator.v4.18.27-rhodf` and `odf-operator.v4.18.29-rhodf` to `versions` so clusters on 4.18.27 can step through 4.18.29 to `v4.19.26-rhodf`

## [1.3.1] - 2026-11-02

- `odf-operator.v4.19.21-rhodf` → `odf-operator.v4.19.26-rhodf` (current `stable-4.19` channel head); added to `versions`

## [1.3.0] - 2026-10-29

### Changed

- ODF `v4.19.20` → `v4.19.21`; matches huba and spokea1.

## [1.2.0] - 2026-08-10

### Changed

- ODF `stable-4.18` / `v4.18.25` → `stable-4.19` / `v4.19.20`.

## [1.1.0] - 2026-08-06

### Changed

- ODF upgrade `odf-operator.v4.17.5-rhodf` → `odf-operator.v4.18.25-rhodf` (catalog head; `v4.18.24` is not reachable from `stable-4.17` via `skipRange`, OLM resolves to head).
- Keep the currently-installed `v4.17.5-rhodf` in the OperatorPolicy allowed `versions` so the policy stays compliant during the upgrade.

## [1.0.0] - 2026-06-24

_Initial release._
