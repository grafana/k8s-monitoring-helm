{{- define "integrations.sqlserver.type.logOutput" }}false{{- end }}

{{/* Inputs: . (Values) */}}
{{- define "integrations.sqlserver.type.logRules" }}
{{- $defaultValues := "integrations/sqlserver-values.yaml" | .Files.Get | fromYaml }}
{{- $logsEnabled := false }}
{{- range $instance := .Values.sqlserver.instances }}
  {{- $logsEnabled = or $logsEnabled (dig "logs" "enabled" true $instance) }}
{{- end }}
{{- $logsEnabled -}}
{{- end }}

{{- define "integrations.sqlserver.logs.discoveryRules" }}
  {{- $defaultValues := "integrations/sqlserver-values.yaml" | .Files.Get | fromYaml }}
  {{- range $instance := $.Values.sqlserver.instances }}
    {{- if ne (dig "logs" "enabled" true $instance) false }}
      {{- $merged := mergeOverwrite (deepCopy $defaultValues) $instance }}
      {{- $labelList := list }}
      {{- $valueList := list }}
      {{- if $merged.logs.namespaces }}
        {{- $labelList = append $labelList "__meta_kubernetes_namespace" -}}
        {{- $valueList = append $valueList (printf "(?:%s)" (join "|" $merged.logs.namespaces)) -}}
      {{- end }}
      {{- range $k, $v := $merged.logs.labelSelectors }}
        {{- if kindIs "slice" $v }}
          {{- $labelList = append $labelList (include "pod_label" $k) -}}
          {{- $valueList = append $valueList (printf "(?:%s)" (join "|" $v)) -}}
        {{- else }}
          {{- $labelList = append $labelList (include "pod_label" $k) -}}
          {{- $valueList = append $valueList (printf "(?:%s)" $v) -}}
        {{- end }}
      {{- end }}
rule {
  source_labels = {{ $labelList | toJson }}
  separator = ";"
  regex = {{ $valueList | join ";" | quote }}
  target_label = "integration"
  replacement = "sqlserver"
}
rule {
  source_labels = {{ $labelList | toJson }}
  separator = ";"
  regex = {{ $valueList | join ";" | quote }}
  target_label = "job"
  replacement = {{ $merged.jobLabel | quote }}
}
rule {
  source_labels = {{ $labelList | toJson }}
  separator = ";"
  regex = {{ $valueList | join ";" | quote }}
  target_label = "instance"
  replacement = {{ $merged.name | quote }}
}
    {{- end }}
  {{- end }}
{{- end }}

{{- define "integrations.sqlserver.logs.processingStage" }}
  {{- if eq (include "integrations.sqlserver.type.logRules" .) "true" }}
// Integration: SQL Server
stage.match {
  selector = "{integration=\"sqlserver\"}"

  stage.label_drop {
    values = ["integration"]
  }
}
  {{- end }}
{{- end }}
