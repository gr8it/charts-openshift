{{/*
Expand the name of the chart.
*/}}
{{- define "apps-ck-kafka.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Expand the name for node pools.
*/}}
{{- define "apps-ck-kafka.nodepool-name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 52 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "apps-ck-kafka.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Topology spread constraints for a node pool: spread its pods evenly across racks (zones) and nodes.
nodeTaintsPolicy Honor leaves nodes with untolerated taints (e.g. cordoned ones) out of the skew calculation. With the
default (Ignore), an empty cordoned node can keep an evicted pod Pending. PDBs apply either way.
Usage: {{ include "apps-ck-kafka.topologySpreadConstraints" (list $ "brokers") }}
*/}}
{{- define "apps-ck-kafka.topologySpreadConstraints" -}}
{{- $root := index . 0 }}
{{- $pool := index . 1 }}
{{- range list $root.Values.kafka.rack.topologyKey "kubernetes.io/hostname" | uniq }}
- maxSkew: 1
  topologyKey: {{ . }}
  whenUnsatisfiable: DoNotSchedule
  nodeTaintsPolicy: Honor
  labelSelector:
    matchLabels:
      strimzi.io/cluster: {{ include "apps-ck-kafka.fullname" $root }}
      strimzi.io/pool-name: {{ include "apps-ck-kafka.fullname" $root }}-{{ $pool }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "apps-ck-kafka.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "apps-ck-kafka.labels" -}}
helm.sh/chart: {{ include "apps-ck-kafka.chart" . }}
{{ include "apps-ck-kafka.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "apps-ck-kafka.selectorLabels" -}}
app.kubernetes.io/name: {{ include "apps-ck-kafka.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
