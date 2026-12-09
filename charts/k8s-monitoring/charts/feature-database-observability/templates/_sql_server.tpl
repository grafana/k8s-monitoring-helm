{{/* Inputs: instance (merged instance values) */}}
{{- define "databaseObservability.sqlServer.datasource" }}
  {{- $c := .connection }}
  {{- if $c.dataSourceNameFrom }}
{{ $c.dataSourceNameFrom }}
  {{- else if $c.dataSourceName }}
{{ $c.dataSourceName | quote }}
  {{- else }}
    {{- $paramList := list }}
    {{- if $c.database }}
      {{- $paramList = append $paramList (printf "database=%s" (urlquery $c.database)) }}
    {{- end }}
    {{- with $c.params }}
      {{- if .encrypt }}{{- $paramList = append $paramList (printf "encrypt=%s" (urlquery .encrypt)) }}{{- end }}
      {{- if .trustServerCertificate }}{{- $paramList = append $paramList (printf "TrustServerCertificate=%s" (urlquery .trustServerCertificate)) }}{{- end }}
      {{- if .hostNameInCertificate }}{{- $paramList = append $paramList (printf "hostNameInCertificate=%s" (urlquery .hostNameInCertificate)) }}{{- end }}
      {{- if .authenticator }}{{- $paramList = append $paramList (printf "authenticator=%s" (urlquery .authenticator)) }}{{- end }}
      {{- if .appName }}{{- $paramList = append $paramList (printf "app%%20name=%s" (urlquery .appName)) }}{{- end }}
      {{- range $k, $v := .extra }}
        {{- $paramList = append $paramList (printf "%s=%s" (urlquery ($k | toString)) (urlquery ($v | toString))) }}
      {{- end }}
    {{- end }}
    {{- $params := "" }}
    {{- if $paramList }}{{- $params = printf "?%s" ($paramList | join "&") }}{{- end }}
    {{- $hasUsername := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.username")) "true" }}
    {{- $hasPassword := eq (include "secrets.usesSecret" (dict "object" $ "key" "connection.auth.password")) "true" }}
    {{- if and $hasUsername $hasPassword }}
string.format("sqlserver://%s:%s@%s:%d{{ $params | replace "%" "%%" }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }}),
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.password" "nonsensitive" true) }}),
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else if $hasUsername }}
string.format("sqlserver://%s@%s:%d{{ $params | replace "%" "%%" }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" $ "key" "connection.auth.username" "nonsensitive" true) }}),
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- else }}
string.format("sqlserver://%s:%d{{ $params | replace "%" "%%" }}",
  {{ $c.host | quote }},
  {{ $c.port | int }},
)
    {{- end }}
  {{- end }}
{{- end }}

{{/* Renders an optional attribute when the value is set. Inputs: name, value, kind ("string"|"raw"|"list") */}}
{{- define "databaseObservability.attr" -}}
{{- if kindIs "slice" .value }}
  {{- if .value }}
{{ .name }} = {{ .value | toJson }}
  {{- end }}
{{- else if not (kindIs "invalid" .value) }}
  {{- if not (eq (toString .value) "") }}
    {{- if eq .kind "string" }}
{{ .name }} = {{ .value | toString | quote }}
    {{- else }}
{{ .name }} = {{ .value }}
    {{- end }}
  {{- end }}
{{- end }}
{{- end }}

{{/* Inputs: . (Values, Chart, Release, Files), instance (this SQL Server instance, user-provided) */}}
{{- define "databaseObservability.sqlServer.include" }}
{{- $defaults := "databases/sql-server-values.yaml" | .Files.Get | fromYaml }}
{{- with mergeOverwrite $defaults .instance (dict "type" "databaseObservability.sqlServer") }}
{{- $name := include "helper.alloy_name" (printf "sql_server_%s" .name) }}
{{- $component := include "helper.alloy_name" .name }}
{{- if eq (include "secrets.usesKubernetesSecret" .) "true" }}
  {{- include "secret.alloy" (deepCopy $ | merge (dict "object" .)) | indent 0 }}
{{- end }}
database_observability.sql_server {{ $component | quote }} {
  data_source_name = {{ include "databaseObservability.sqlServer.datasource" . | indent 2 | trim }}
  forward_to = [loki.relabel.{{ $name }}.receiver]
{{- $cp := .cloudProvider }}
{{- if or $cp.aws.arn $cp.azure.subscriptionId $cp.gcp.connectionName }}
  cloud_provider {
  {{- if $cp.aws.arn }}
    aws {
      arn = {{ $cp.aws.arn | quote }}
    }
  {{- else if $cp.azure.subscriptionId }}
    azure {
      subscription_id = {{ $cp.azure.subscriptionId | quote }}
      resource_group = {{ $cp.azure.resourceGroup | quote }}
    {{- if $cp.azure.serverName }}
      server_name = {{ $cp.azure.serverName | quote }}
    {{- end }}
    }
  {{- else }}
    gcp {
      connection_name = {{ $cp.gcp.connectionName | quote }}
    }
  {{- end }}
  }
{{- end }}
{{- include "databaseObservability.attr" (dict "name" "enable_collectors" "value" .enableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "disable_collectors" "value" .disableCollectors) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_databases" "value" .excludeDatabases) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_databases" "value" .includeDatabases) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_schemas" "value" .excludeSchemas) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_schemas" "value" .includeSchemas) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_users" "value" .excludeUsers) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "include_users" "value" .includeUsers) | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "exclude_current_user" "value" .excludeCurrentUser "kind" "raw") | indent 2 }}
{{- include "databaseObservability.attr" (dict "name" "query_timeout" "value" .queryTimeout "kind" "string") | indent 2 }}
{{- range $block := list (list "explain_plans" .explainPlans) (list "health_check" .healthCheck) (list "query_details" .queryDetails) (list "query_metrics" .queryMetrics) (list "query_samples" .querySamples) (list "schema_details" .schemaDetails) (list "server_configuration" .serverConfiguration) }}
  {{- $attrs := list }}
  {{- $v := index $block 1 }}
  {{- range $alloyName, $key := dict "collect_interval" "collectInterval" "statements_limit" "statementsLimit" "statements_lookback" "statementsLookback" "disable_query_redaction" "disableQueryRedaction" "sample_min_duration" "sampleMinDuration" "wait_event_min_duration" "waitEventMinDuration" "max_samples_per_query" "maxSamplesPerQuery" "max_samples_per_collect" "maxSamplesPerCollect" }}
    {{- if hasKey $v $key }}
      {{- $val := index $v $key }}
      {{- if not (or (kindIs "invalid" $val) (eq (toString $val) "")) }}
        {{- $isString := or (hasSuffix "interval" $alloyName) (hasSuffix "lookback" $alloyName) (hasSuffix "duration" $alloyName) }}
        {{- $attrs = append $attrs (printf "%s = %s" $alloyName (ternary ($val | toString | quote) ($val | toString) $isString)) }}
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
}

loki.relabel {{ $name | quote }} {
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
  targets = database_observability.sql_server.{{ $component }}.targets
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
  forward_to = argument.metrics_destinations.value
}
{{- end }}
{{- end }}

{{- define "secrets.list.databaseObservability.sqlServer" }}
- connection.auth.username
- connection.auth.password
{{- end }}
