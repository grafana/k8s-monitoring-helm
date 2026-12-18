{{/* Inputs: . (Values) */}}
{{- define "integrations.sqlserver.type.metrics" }}
{{- $defaultValues := "integrations/sqlserver-values.yaml" | .Files.Get | fromYaml }}
{{- $metricsEnabled := false }}
{{- range $instance := .Values.sqlserver.instances }}
  {{- $metricsEnabled = or $metricsEnabled (dig "metrics" "enabled" true $instance) }}
{{- end }}
{{- $metricsEnabled -}}
{{- end }}

{{/* Inputs: . (Values), instance (this SQL Server instance) */}}
{{- define "integrations.sqlserver.datasource" }}
  {{- if .exporter.dataSourceNameFrom }}
{{ .exporter.dataSourceNameFrom }}
  {{- else if .exporter.dataSourceName }}
{{ .exporter.dataSourceName | quote }}
  {{- else }}
    {{- $dataSourceParamList := list }}
    {{- if .exporter.dataSource.database }}
      {{- $dataSourceParamList = append $dataSourceParamList (printf "database=%s" (urlquery .exporter.dataSource.database)) }}
    {{- end }}
    {{- with .exporter.dataSource.params }}
      {{- if .encrypt }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "encrypt=%s" (urlquery .encrypt)) }}
      {{- end }}
      {{- if .trustServerCertificate }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "TrustServerCertificate=%s" (urlquery .trustServerCertificate)) }}
      {{- end }}
      {{- if .hostNameInCertificate }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "hostNameInCertificate=%s" (urlquery .hostNameInCertificate)) }}
      {{- end }}
      {{- if .authenticator }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "authenticator=%s" (urlquery .authenticator)) }}
      {{- end }}
      {{- if .appName }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "app%%20name=%s" (urlquery .appName)) }}
      {{- end }}
      {{- range $k, $v := .extra }}
        {{- $dataSourceParamList = append $dataSourceParamList (printf "%s=%s" (urlquery ($k | toString)) (urlquery ($v | toString))) }}
      {{- end }}
    {{- end }}
    {{- $dataSourceParams := "" }}
    {{- if $dataSourceParamList }}
      {{- $dataSourceParams = printf "?%s" ($dataSourceParamList | join "&") }}
    {{- end }}
    {{- $hasUsername := eq (include "secrets.usesSecret" (dict "object" . "key" "exporter.dataSource.auth.username")) "true" }}
    {{- $hasPassword := eq (include "secrets.usesSecret" (dict "object" . "key" "exporter.dataSource.auth.password")) "true" }}
    {{- if and $hasUsername $hasPassword }}
string.format("sqlserver://%s:%s@%s:%d{{ $dataSourceParams | replace "%" "%%" }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" . "key" "exporter.dataSource.auth.username" "nonsensitive" true) }}),
  encoding.url_encode({{ include "secrets.read" (dict "object" . "key" "exporter.dataSource.auth.password" "nonsensitive" true) }}),
  {{ .exporter.dataSource.host | quote }},
  {{ .exporter.dataSource.port | int }},
)
    {{- else if $hasUsername }}
string.format("sqlserver://%s@%s:%d{{ $dataSourceParams | replace "%" "%%" }}",
  encoding.url_encode({{ include "secrets.read" (dict "object" . "key" "exporter.dataSource.auth.username" "nonsensitive" true) }}),
  {{ .exporter.dataSource.host | quote }},
  {{ .exporter.dataSource.port | int }},
)
    {{- else }}
string.format("sqlserver://%s:%d{{ $dataSourceParams | replace "%" "%%" }}",
  {{ .exporter.dataSource.host | quote }},
  {{ .exporter.dataSource.port | int }},
)
    {{- end }}
  {{- end }}
{{- end }}

{{- define "integrations.sqlserver.module.metrics" }}
declare "sqlserver_integration" {
  argument "metrics_destinations" {
    comment = "Must be a list of metric destinations where collected metrics should be forwarded to"
  }
  {{- range $instance := $.Values.sqlserver.instances }}
    {{- include "integrations.sqlserver.include.metrics" (deepCopy $ | merge (dict "instance" $instance)) | nindent 2 }}
  {{- end }}
}
{{- end }}

{{/* Inputs: . (Values), instance (this SQL Server instance) */}}
{{- define "integrations.sqlserver.include.metrics" }}
{{- $defaultValues := "integrations/sqlserver-values.yaml" | .Files.Get | fromYaml }}
{{- with mergeOverwrite $defaultValues .instance (dict "type" "integration.sqlserver") }}
{{- $alloyName := include "helper.alloy_name" .name }}
{{- if eq (include "secrets.usesKubernetesSecret" .) "true" }}
  {{- include "secret.alloy" (deepCopy $ | merge (dict "object" .)) | indent 0 }}
{{- end }}
{{- if .metrics.enabled }}
prometheus.exporter.mssql {{ $alloyName | quote }} {
  connection_string = {{ include "integrations.sqlserver.datasource" . | indent 2 | trim }}
  {{- if .exporter.connectionName }}
  connection_name = {{ .exporter.connectionName | quote }}
  {{- end }}
  {{- if not (kindIs "invalid" .exporter.maxIdleConnections) }}
  max_idle_connections = {{ .exporter.maxIdleConnections | int }}
  {{- end }}
  {{- if not (kindIs "invalid" .exporter.maxOpenConnections) }}
  max_open_connections = {{ .exporter.maxOpenConnections | int }}
  {{- end }}
  {{- if .exporter.maxConnectionLifetime }}
  max_connection_lifetime = {{ .exporter.maxConnectionLifetime | quote }}
  {{- end }}
  {{- if .exporter.timeout }}
  timeout = {{ .exporter.timeout | quote }}
  {{- end }}
  {{- if .exporter.queryConfigFrom }}
  query_config = {{ .exporter.queryConfigFrom }}
  {{- else if .exporter.queryConfig }}
  query_config = {{ .exporter.queryConfig | quote }}
  {{- end }}
}

prometheus.scrape {{ $alloyName | quote }} {
  targets = prometheus.exporter.mssql.{{ $alloyName }}.targets
  clustering {
    enabled = true
  }

  scrape_interval = {{ .metrics.scrapeInterval | default $.Values.global.scrapeInterval | quote }}
  scrape_timeout = {{ .metrics.scrapeTimeout | default $.Values.global.scrapeTimeout | quote }}
  scrape_protocols = {{ include "helper.scrapeProtocols" $ }}
  scrape_classic_histograms = {{ $.Values.global.scrapeClassicHistograms }}
  scrape_native_histograms = {{ $.Values.global.scrapeNativeHistograms }}
  convert_classic_histograms_to_nhcb = {{ $.Values.global.convertClassicHistogramsToNhcb }}
  forward_to = [prometheus.relabel.{{ $alloyName }}.receiver]
}

prometheus.relabel {{ $alloyName | quote }} {
  {{- include "helper.relabelCacheArguments" (dict "maxCacheSize" .metrics.maxCacheSize "cacheTTL" .metrics.cacheTTL "global" $.Values.global) | nindent 2 }}
  rule {
    target_label = "instance"
    replacement = {{ .name | quote }}
  }
  rule {
    target_label = "job"
    replacement = {{ .jobLabel | quote }}
  }
{{- if .metrics.tuning.includeMetrics }}
  rule {
    source_labels = ["__name__"]
    regex = {{ printf "up|scrape_samples_scraped|%s" (.metrics.tuning.includeMetrics | join "|") | quote }}
    action = "keep"
  }
{{- end }}
{{- if .metrics.tuning.excludeMetrics }}
  rule {
    source_labels = ["__name__"]
    regex = {{ .metrics.tuning.excludeMetrics | join "|" | quote }}
    action = "drop"
  }
{{- end }}
{{- if .metrics.extraMetricProcessingRules }}
{{ .metrics.extraMetricProcessingRules | indent 2 }}
{{- end }}
  forward_to = argument.metrics_destinations.value
}
{{- end }}
{{- end }}
{{- end }}
