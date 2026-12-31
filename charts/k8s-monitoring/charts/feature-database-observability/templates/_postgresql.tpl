{{/* Inputs: instance (merged instance values) */}}
{{- define "databaseObservability.postgresql.datasource" }}
  {{- $c := .connection }}
  {{- if $c.dataSourceNameFrom }}
{{ $c.dataSourceNameFrom }}
  {{- else if $c.dataSourceName }}
{{ $c.dataSourceName | quote }}
  {{- else }}
    {{- $params := "" }}
    {{- if $c.sslmode }}{{- $params = printf "?sslmode=%s" (urlquery $c.sslmode) }}{{- end }}
    {{- $path := printf "/%s%s" (urlquery $c.database | replace "+" "%20") $params | replace "%" "%%" }}
    {{- $hasUsername := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.username")) "true" }}
    {{- $hasPassword := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.password")) "true" }}
    {{- if and $hasUsername $hasPassword }}
string.format("postgres://%s:%s@%s:%d{{ $path }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }}),
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.password" "nonsensitive" true) }}),
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else if $hasUsername }}
string.format("postgres://%s@%s:%d{{ $path }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }}),
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else }}
string.format("postgres://%s:%d{{ $path }}",
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- end }}
  {{- end }}
{{- end }}

{{/* Inputs: . (Values, Chart, Release, Files), instance (this PostgreSQL instance, user-provided) */}}
{{- define "databaseObservability.postgresql.include" }}
{{- $defaults := "databases/postgresql-values.yaml" | .Files.Get | fromYaml }}
{{- with mergeOverwrite $defaults .instance (dict "type" "databaseObservability.postgresql") }}
{{- $name := include "helper.alloy_name" (printf "postgresql_%s" .name) }}
{{- $component := include "helper.alloy_name" .name }}
{{- if eq (include "secrets.usesKubernetesSecret" .) "true" }}
  {{- include "secret.alloy" (deepCopy $ | merge (dict "object" .)) | indent 0 }}
{{- end }}
database_observability.postgres {{ $component | quote }} {
  data_source_name = {{ include "databaseObservability.postgresql.datasource" . | indent 2 | trim }}
  forward_to = [loki.relabel.{{ $name }}.receiver]
  clustering {
    enabled = true
  }
{{- include "databaseObservability.cloudProvider" .cloudProvider }}
{{- include "databaseObservability.attr" (dict "name" "enable_collectors" "value" .enableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "disable_collectors" "value" .disableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_databases" "value" .excludeDatabases) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_databases" "value" .includeDatabases) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_users" "value" .excludeUsers) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_users" "value" .includeUsers) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_current_user" "value" .excludeCurrentUser "kind" "raw") | indent 2 }}
{{- range $block := list (list "explain_plans" .explainPlans) (list "health_check" .healthCheck) (list "query_details" .queryDetails) (list "query_samples" .querySamples) (list "schema_details" .schemaDetails) }}
  {{- $attrs := list }}
  {{- $v := index $block 1 }}
  {{- range $alloyName, $key := dict "collect_interval" "collectInterval" "per_collect_ratio" "perCollectRatio" "statements_limit" "statementsLimit" "disable_query_redaction" "disableQueryRedaction" "enable_pre_classified_wait_events" "enablePreClassifiedWaitEvents" }}
    {{- if hasKey $v $key }}
      {{- $val := index $v $key }}
      {{- if not (or (kindIs "invalid" $val) (eq (toString $val) "")) }}
        {{- $attrs = append $attrs (printf "%s = %s" $alloyName (ternary ($val | toString | quote) ($val | toString) (hasSuffix "interval" $alloyName))) }}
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
{{- if $e.enabledCollectors }}{{- $exporterAttrs = append $exporterAttrs (printf "enabled_collectors = %s" ($e.enabledCollectors | toJson)) }}{{- end }}
{{- if not (kindIs "invalid" $e.disableDefaultMetrics) }}{{- $exporterAttrs = append $exporterAttrs (printf "disable_default_metrics = %v" $e.disableDefaultMetrics) }}{{- end }}
{{- if not (kindIs "invalid" $e.disableSettingsMetrics) }}{{- $exporterAttrs = append $exporterAttrs (printf "disable_settings_metrics = %v" $e.disableSettingsMetrics) }}{{- end }}
{{- if $e.customQueriesConfigPath }}{{- $exporterAttrs = append $exporterAttrs (printf "custom_queries_config_path = %s" ($e.customQueriesConfigPath | quote)) }}{{- end }}
{{- $stat := list }}
{{- if not (kindIs "invalid" $e.statStatementsLimit) }}{{- $stat = append $stat (printf "limit = %v" ($e.statStatementsLimit | int)) }}{{- end }}
{{- if not (kindIs "invalid" $e.statStatementsQueryLength) }}{{- $stat = append $stat (printf "query_length = %v" ($e.statStatementsQueryLength | int)) }}{{- end }}
{{- if or $exporterAttrs $stat }}
  prometheus_exporter {
  {{- range $attr := $exporterAttrs }}
    {{ $attr }}
  {{- end }}
  {{- if $stat }}
    stat_statements {
    {{- range $attr := $stat }}
      {{ $attr }}
    {{- end }}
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
  targets = database_observability.postgres.{{ $component }}.targets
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

{{- define "secrets.list.databaseObservability.postgresql" }}
- connection.auth.username
- connection.auth.password
{{- end }}
