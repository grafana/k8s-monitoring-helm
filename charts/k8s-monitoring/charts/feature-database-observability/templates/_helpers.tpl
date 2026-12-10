{{ define "helper.kubernetesName" }}
{{- . | lower | replace " " "-" | replace "_" "-" -}}
{{ end }}

{{ define "helper.alloy_name" }}
{{- . | lower | replace " " "_" | replace "-" "_" -}}
{{ end }}

{{- define "helper.namespace" -}}
{{- .Values.global.namespaceOverride | default .Release.Namespace -}}
{{- end -}}

{{- define "english_list" }}
{{- if eq (len .) 0 }}
{{- else if eq (len .) 1 }}
{{- index . 0 }}
{{- else if eq (len .) 2 }}
{{- index . 0 }} and {{ index . 1 }}
{{- else }}
{{- $last := index . (sub (len .) 1) }}
{{- $rest := slice . 0 (sub (len .) 1) }}
{{- join ", " $rest }}, and {{ $last }}
{{- end }}
{{- end }}

{{/* The instance lists, keyed by engine. Inputs: . (feature values) */}}
{{- define "feature.databaseObservability.engines" }}
- sqlServer
- postgresql
- mysql
{{- end }}

{{/* Returns "true" when any engine has at least one instance. Inputs: . (feature values) */}}
{{- define "feature.databaseObservability.hasInstances" }}
{{- $has := false }}
{{- range $engine := include "feature.databaseObservability.engines" . | fromYamlArray }}
  {{- if dig "instances" list (index $ $engine) }}{{- $has = true }}{{- end }}
{{- end }}
{{- $has -}}
{{- end }}

{{- define "helper.scrapeProtocols" -}}
{{- $protocols := .Values.global.scrapeProtocols -}}
{{- if and .Values.global.scrapeNativeHistograms (not (has "PrometheusProto" $protocols)) -}}
{{- $protocols = prepend $protocols "PrometheusProto" -}}
{{- end -}}
{{ $protocols | toJson }}
{{- end -}}
