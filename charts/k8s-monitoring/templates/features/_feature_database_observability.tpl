{{- define "features.databaseObservability.enabled" }}{{ .Values.databaseObservability.enabled }}{{- end }}

{{- define "features.databaseObservability.include" }}
{{- if .Values.databaseObservability.enabled -}}
{{- $metricsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "metrics" "ecosystem" "prometheus" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- $logsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "logs" "ecosystem" "loki" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
// Feature: Database Observability
{{- include "feature.databaseObservability.module" (dict "Chart" $.Subcharts.databaseObservability.Chart "Values" $.Values.databaseObservability "Files" $.Subcharts.databaseObservability.Files "Release" $.Release) }}
database_observability "feature" {
  metrics_destinations = [
    {{ include "dataProcessors.pipeline.targets.forFeature" (dict "root" $ "featureKey" "databaseObservability" "destinationNames" $metricsDestinations "type" "metrics" "ecosystem" "prometheus") | indent 4 | trim }}
  ]
  logs_destinations = [
    {{ include "dataProcessors.pipeline.targets.forFeature" (dict "root" $ "featureKey" "databaseObservability" "destinationNames" $logsDestinations "type" "logs" "ecosystem" "loki") | indent 4 | trim }}
  ]
}
{{- include "dataProcessors.pipeline.render.forFeature" (dict "root" $ "featureKey" "databaseObservability" "destinationNames" $metricsDestinations "type" "metrics" "ecosystem" "prometheus") }}
{{- include "dataProcessors.pipeline.render.forFeature" (dict "root" $ "featureKey" "databaseObservability" "destinationNames" $logsDestinations "type" "logs" "ecosystem" "loki") }}
{{- end -}}
{{- end -}}

{{- define "features.databaseObservability.destinations" }}
{{- if .Values.databaseObservability.enabled -}}
{{ include "destinations.get" (dict "destinations" $.Values.destinations "type" "metrics" "ecosystem" "prometheus" "filter" $.Values.databaseObservability.destinations) | nindent 0 }}
{{ include "destinations.get" (dict "destinations" $.Values.destinations "type" "logs" "ecosystem" "loki" "filter" $.Values.databaseObservability.destinations) | nindent 0 }}
{{- end -}}
{{- end -}}

{{- define "features.databaseObservability.destinations.isTranslating" }}false{{- end -}}

{{- define "features.databaseObservability.collector.values" }}{{- end -}}

{{- define "features.databaseObservability.validate" }}
{{- if .Values.databaseObservability.enabled -}}
{{- $featureKey := "databaseObservability" }}
{{- $featureName := "Database Observability" }}
{{- include "feature.databaseObservability.validate" (dict "Values" $.Values.databaseObservability) }}
{{- $metricsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "metrics" "ecosystem" "prometheus" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- $logsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "logs" "ecosystem" "loki" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- include "destinations.validate.destinationListNotEmpty" (dict "destinations" $metricsDestinations "type" "metrics" "ecosystem" "prometheus" "featureName" $featureName "Values" $.Values "featureKey" $featureKey) }}
{{- include "destinations.validate.destinationListNotEmpty" (dict "destinations" $logsDestinations "type" "logs" "ecosystem" "loki" "featureName" $featureName "Values" $.Values "featureKey" $featureKey) }}
{{- include "dataProcessors.validate.feature" (dict "root" $ "featureKey" $featureKey "featureName" $featureName "type" "metrics" "ecosystem" "prometheus") }}
{{- include "dataProcessors.validate.feature" (dict "root" $ "featureKey" $featureKey "featureName" $featureName "type" "logs" "ecosystem" "loki") }}
{{- $collectorName := include "collectors.getCollectorForFeature" (dict "Values" $.Values "Files" $.Files "Subcharts" $.Subcharts "featureKey" $featureKey) | trim }}
{{- include "collectors.validate.collectorIsAssigned" (dict "Values" $.Values "collectorName" $collectorName "featureKey" $featureKey "featureName" $featureName) }}
{{- end -}}
{{- end -}}
