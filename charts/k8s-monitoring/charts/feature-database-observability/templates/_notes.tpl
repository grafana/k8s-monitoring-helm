{{- define "feature.databaseObservability.notes.deployments" }}{{- end }}

{{- define "feature.databaseObservability.notes.task" }}
{{- $engines := list }}
{{- if .Values.sqlServer.instances }}{{- $engines = append $engines "SQL Server" }}{{- end }}
Gather Database Observability data from {{ include "english_list" $engines }}
{{- end }}

{{- define "feature.databaseObservability.notes.actions" }}{{- end }}

{{- define "feature.databaseObservability.summary" -}}
{{- $engines := list }}
{{- if .Values.sqlServer.instances }}{{- $engines = append $engines "sqlServer" }}{{- end }}
version: {{ .Chart.Version }}
engines: {{ $engines | join "," }}
{{- end }}
