{{- define "features.databaseObservability.enabled" }}{{ .Values.databaseObservability.enabled }}{{- end }}

{{- define "features.databaseObservability.include" }}
{{- if .Values.databaseObservability.enabled -}}
{{- $metricsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "metrics" "ecosystem" "prometheus" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- $logsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "logs" "ecosystem" "loki" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
// Feature: Database Observability
{{- include "feature.databaseObservability.module" (dict "Chart" $.Subcharts.databaseObservability.Chart "Values" $.Values.databaseObservability "Files" $.Subcharts.databaseObservability.Files "Release" $.Release) }}
db_observability "feature" {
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
{{- include "features.databaseObservability.validate.integrationOverlap" $ }}
{{- $metricsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "metrics" "ecosystem" "prometheus" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- $logsDestinations := include "destinations.get" (dict "destinations" $.Values.destinations "type" "logs" "ecosystem" "loki" "filter" $.Values.databaseObservability.destinations) | fromYamlArray }}
{{- include "destinations.validate.destinationListNotEmpty" (dict "destinations" $metricsDestinations "type" "metrics" "ecosystem" "prometheus" "featureName" $featureName "Values" $.Values "featureKey" $featureKey) }}
{{- include "destinations.validate.destinationListNotEmpty" (dict "destinations" $logsDestinations "type" "logs" "ecosystem" "loki" "featureName" $featureName "Values" $.Values "featureKey" $featureKey) }}
{{- include "dataProcessors.validate.feature" (dict "root" $ "featureKey" $featureKey "featureName" $featureName "type" "metrics" "ecosystem" "prometheus") }}
{{- include "dataProcessors.validate.feature" (dict "root" $ "featureKey" $featureKey "featureName" $featureName "type" "logs" "ecosystem" "loki") }}
{{- $collectorName := include "collectors.getCollectorForFeature" (dict "Values" $.Values "Files" $.Files "Subcharts" $.Subcharts "featureKey" $featureKey) | trim }}
{{- include "collectors.validate.collectorIsAssigned" (dict "Values" $.Values "collectorName" $collectorName "featureKey" $featureKey "featureName" $featureName) }}
{{- include "collectors.validate.clusteringEnabled" (dict "Values" $.Values "Files" $.Files "collectorName" $collectorName "featureName" $featureName) }}
{{- end -}}
{{- end -}}

{{/* Normalizes a host for comparison. Inputs: host string */}}
{{- define "features.databaseObservability.normalizeHost" -}}
{{- . | lower | trimSuffix "." | trimSuffix ".cluster.local" -}}
{{- end }}

{{/*
Best-effort check that the same database is not observed by both the Database Observability feature and the Database
Observability settings of a service integration. Connection strings given as raw `dataSourceName` / `*From` values are
not compared.
Inputs: . (root context)
*/}}
{{- define "features.databaseObservability.validate.integrationOverlap" }}
{{- if eq (include "features.integrations.enabled" . | trim) "true" }}
  {{- range $engine := list (dict "feature" "postgresql" "integration" "postgresql" "port" 5432) (dict "feature" "mysql" "integration" "mysql" "port" 3306) }}
    {{- $integrationDefaults := fromYaml ($.Subcharts.integrations.Files.Get (printf "integrations/%s-values.yaml" $engine.integration)) }}
    {{- range $featureInstance := (dig "instances" list (index $.Values.databaseObservability $engine.feature)) }}
      {{- $fc := dig "connection" dict $featureInstance }}
      {{- if and $fc.host (not $fc.dataSourceName) (not $fc.dataSourceNameFrom) }}
        {{- $featureKey := printf "%s:%v" (include "features.databaseObservability.normalizeHost" $fc.host) (default $engine.port $fc.port) }}
        {{- range $i := (dig "instances" list (index $.Values.integrations $engine.integration)) }}
          {{- $instance := mergeOverwrite (deepCopy $integrationDefaults) (deepCopy $i) }}
          {{- $ds := $instance.exporter.dataSource }}
          {{- if and $instance.databaseObservability.enabled $ds.host (not $instance.exporter.dataSourceName) (not $instance.exporter.dataSourceNameFrom) }}
            {{- $integrationKey := printf "%s:%v" (include "features.databaseObservability.normalizeHost" $ds.host) (default $engine.port $ds.port) }}
            {{- $sameDatabase := true }}
            {{- if and (eq $engine.feature "postgresql") $ds.database $fc.database }}{{- $sameDatabase = eq $ds.database $fc.database }}{{- end }}
            {{- if and (eq $featureKey $integrationKey) $sameDatabase }}
              {{- $msg := list "" (printf "The database at %s is observed twice:" $featureKey) }}
              {{- $msg = append $msg (printf "  databaseObservability.%s.instances: %s" $engine.feature $featureInstance.name) }}
              {{- $msg = append $msg (printf "  integrations.%s.instances: %s (databaseObservability.enabled)" $engine.integration $i.name) }}
              {{- $msg = append $msg "Observing one database from both would collect and send the same data twice." }}
              {{- $msg = append $msg "Please keep one: remove the instance from the databaseObservability feature, or set" }}
              {{- $msg = append $msg (printf "integrations.%s.instances[].databaseObservability.enabled to false." $engine.integration) }}
              {{- fail (join "\n" $msg) }}
            {{- end }}
          {{- end }}
        {{- end }}
      {{- end }}
    {{- end }}
  {{- end }}
{{- end }}
{{- end }}
