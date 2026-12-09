# Changelog

All notable changes to this component will be documented in this file.

The format is based on [Common Changelog](https://common-changelog.org/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.5.0] - 2026-12-09

_([SPEXAPC-33925](https://aspecta.atlassian.net/browse/SPEXAPC-33925))_

### Added

- topology spread constraints on broker and controller node pools: pods of each pool are spread evenly across zones (`kafka.rack.topologyKey`) and nodes, `whenUnsatisfiable: DoNotSchedule`

## [1.4.1] - 2026-11-23

_([SPEXAPC-32527](https://aspecta.atlassian.net/browse/SPEXAPC-32527))_

### Changed

- `orphanDownstreamOnPolicyDelete: true` on synchronized generate rules of `<namespace>-kuser-sync`, so the generated resources are kept when the ClusterPolicy is replaced by its Kyverno CEL policy

## [1.4.0] - 2026-07-14

### Added

- possibility to copy the kafka user secret to application namespace

### Fixed

- path in vault for kafka user secret in case kafka mirror is not enabled

## [1.3.0] - 2026-06-15

### Added

- kafka mirror support

## [1.2.4] - 2026-04-14

### Fixed

- fixing prometheusRule KafkaKRaftQuorumUnhealthy
- setting up correct jvm options for kafka controllers

## [1.2.3] - 2026-03-31

### Fixed

- disallow communication to port 9093 from the whole cluster and allow port 9093 only from specified namespaces
- allow communication to port 9092 from release namespace only

## [1.2.2] - 2026-03-18

### Added

- added optional KafkaTopic.spec.topicName

## [1.2.1] - 2026-01-28

### Changed

- change helm templating internal variable name

## [1.2.0] - 2026-01-22

### Added

- added Kafka UI auth using openshift oauth proxy with SAR for Kafka CR read privilege

### Changed

- creates KafkaTopics and KafkaUsers implicitly

## [1.1.0] - 2026-01-09

### Added

- added standard alert labels

## [1.0.0] - 2025-12-17

_Initial release._
