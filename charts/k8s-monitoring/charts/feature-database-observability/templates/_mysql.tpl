{{/* Inputs: instance (merged instance values) */}}
{{- define "databaseObservability.mysql.datasource" }}
  {{- $c := .connection }}
  {{- $params := list }}
  {{- if $c.allowFallbackToPlaintext }}{{- $params = append $params "allowFallbackToPlaintext=true" }}{{- end }}
  {{- if $c.tls }}{{- $params = append $params (printf "tls=%s" (urlquery $c.tls)) }}{{- end }}
  {{- $query := "" }}
  {{- if $params }}{{- $query = printf "?%s" ($params | join "&") }}{{- end }}
  {{- if $c.dataSourceNameFrom }}
{{ $c.dataSourceNameFrom }}
  {{- else if $c.dataSourceName }}
{{ $c.dataSourceName | quote }}
  {{- else }}
    {{- $hasUsername := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.username")) "true" }}
    {{- $hasPassword := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.password")) "true" }}
    {{- if and $hasUsername $hasPassword }}
string.format("%s:%s@{{ $c.protocol }}(%s:%d)/{{ $query | replace "%" "%%" }}",
  {{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }},
  {{ include "secrets.read" (dict "object" $ "key" "connection.auth.password" "nonsensitive" true) }},
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else if $hasUsername }}
string.format("%s@{{ $c.protocol }}(%s:%d)/{{ $query | replace "%" "%%" }}",
  {{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }},
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else }}
string.format("{{ $c.protocol }}(%s:%d)/{{ $query | replace "%" "%%" }}",
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- end }}
  {{- end }}
{{- end }}

{{/* Inputs: . (Values, Chart, Release, Files), instance (this MySQL instance, user-provided) */}}
{{- define "databaseObservability.mysql.include" }}
{{- $defaults := "databases/mysql-values.yaml" | .Files.Get | fromYaml }}
{{- with mergeOverwrite $defaults .instance (dict "type" "databaseObservability.mysql") }}
{{- $name := include "helper.alloy_name" (printf "mysql_%s" .name) }}
{{- $component := include "helper.alloy_name" .name }}
{{- if eq (include "secrets.usesKubernetesSecret" .) "true" }}
  {{- include "secret.alloy" (deepCopy $ | merge (dict "object" .)) | indent 0 }}
{{- end }}
database_observability.mysql {{ $component | quote }} {
  data_source_name = {{ include "databaseObservability.mysql.datasource" . | indent 2 | trim }}
  forward_to = [loki.relabel.{{ $name }}.receiver]
  clustering {
    enabled = true
  }
{{- include "databaseObservability.cloudProvider" .cloudProvider }}
{{- include "databaseObservability.attr" (dict "name" "enable_collectors" "value" .enableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "disable_collectors" "value" .disableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_schemas" "value" .excludeSchemas) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_schemas" "value" .includeSchemas) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "allow_update_performance_schema_settings" "value" .allowUpdatePerformanceSchemaSettings "kind" "raw") | indent 2 }}
{{- range $block := list (list "explain_plans" .explainPlans) (list "health_check" .healthCheck) (list "locks" .locks) (list "query_details" .queryDetails) (list "query_samples" .querySamples) (list "schema_details" .schemaDetails) (list "setup_actors" .setupActors) (list "setup_consumers" .setupConsumers) }}
  {{- $attrs := list }}
  {{- $v := index $block 1 }}
  {{- range $alloyName, $key := dict "collect_interval" "collectInterval" "initial_lookback" "initialLookback" "per_collect_ratio" "perCollectRatio" "threshold" "threshold" "statements_limit" "statementsLimit" "disable_query_redaction" "disableQueryRedaction" "enable_pre_classified_wait_events" "enablePreClassifiedWaitEvents" "auto_enable_setup_consumers" "autoEnableSetupConsumers" "setup_consumers_check_interval" "setupConsumersCheckInterval" "sample_min_duration" "sampleMinDuration" "wait_event_min_duration" "waitEventMinDuration" "auto_update_setup_actors" "autoUpdateSetupActors" }}
    {{- if hasKey $v $key }}
      {{- $val := index $v $key }}
      {{- if not (or (kindIs "invalid" $val) (eq (toString $val) "")) }}
        {{- $attrs = append $attrs (printf "%s = %s" $alloyName (ternary ($val | toString | quote) ($val | toString) (or (hasSuffix "interval" $alloyName) (hasSuffix "lookback" $alloyName) (hasSuffix "duration" $alloyName) (eq $alloyName "threshold")))) }}
      {{- end }}
    {{- end }}
  {{- end }}
  {{- if $attrs }}
  {{ index $block 0 }} {
    {{- range $attr := $attrs | sortAlpha }}
    {{ $attr }}
    {{- end }}
  }
  {{- end }}
{{- end }}
{{- $e := .exporter }}
{{- $exporterAttrs := list }}
{{- if $e.enableCollectors }}{{- $exporterAttrs = append $exporterAttrs (printf "enable_collectors = %s" ($e.enableCollectors | toJson)) }}{{- end }}
{{- if $e.disableCollectors }}{{- $exporterAttrs = append $exporterAttrs (printf "disable_collectors = %s" ($e.disableCollectors | toJson)) }}{{- end }}
{{- if $e.setCollectors }}{{- $exporterAttrs = append $exporterAttrs (printf "set_collectors = %s" ($e.setCollectors | toJson)) }}{{- end }}
{{- if or $exporterAttrs (not (kindIs "invalid" $e.eventsStatementsLimit)) }}
  prometheus_exporter {
  {{- range $attr := $exporterAttrs }}
    {{ $attr }}
  {{- end }}
  {{- if not (kindIs "invalid" $e.eventsStatementsLimit) }}
    perf_schema.eventsstatements {
      limit = {{ $e.eventsStatementsLimit | int }}
    }
  {{- end }}
  }
{{- end }}
}

loki.relabel {{ $name | quote }} {
  rule {
    target_label = "job"
    replacement = "integrations/db-o11y"
  }
  rule {
    source_labels = ["instance"]
    target_label = "dsn"
  }
  rule {
    target_label = "instance"
    replacement = {{ .name | quote }}
  }
  forward_to = argument.logs_destinations.value
}

discovery.relabel {{ $name | quote }} {
  targets = database_observability.mysql.{{ $component }}.targets
  rule {
    target_label = "job"
    replacement = "integrations/db-o11y"
  }
  rule {
    source_labels = ["instance"]
    target_label = "dsn"
  }
  rule {
    target_label = "instance"
    replacement = {{ .name | quote }}
  }
}

prometheus.scrape {{ $name | quote }} {
  targets = discovery.relabel.{{ $name }}.output
  job_name = "integrations/db-o11y"
  scrape_interval = {{ $.Values.global.scrapeInterval | quote }}
  scrape_timeout = {{ $.Values.global.scrapeTimeout | quote }}
  scrape_protocols = {{ include "helper.scrapeProtocols" $ }}
  scrape_classic_histograms = {{ $.Values.global.scrapeClassicHistograms }}
  scrape_native_histograms = {{ $.Values.global.scrapeNativeHistograms }}
  convert_classic_histograms_to_nhcb = {{ $.Values.global.convertClassicHistogramsToNhcb }}
  forward_to = argument.metrics_destinations.value
}
{{- end }}
{{- end }}

{{- define "secrets.list.databaseObservability.mysql" }}
- connection.auth.username
- connection.auth.password
{{- end }}
