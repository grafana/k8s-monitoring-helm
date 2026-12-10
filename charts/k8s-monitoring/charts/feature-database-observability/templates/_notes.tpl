{{- define "feature.databaseObservability.notes.deployments" }}{{- end }}

{{- define "feature.databaseObservability.notes.task" }}
{{- $engines := list }}
{{- if .Values.sqlServer.instances }}{{- $engines = append $engines "SQL Server" }}{{- end }}
{{- if .Values.postgresql.instances }}{{- $engines = append $engines "PostgreSQL" }}{{- end }}
{{- if .Values.mysql.instances }}{{- $engines = append $engines "MySQL" }}{{- end }}
Gather Database Observability data from {{ include "english_list" $engines }}
{{- end }}

{{- define "feature.databaseObservability.notes.actions" }}{{- end }}

{{- define "feature.databaseObservability.summary" -}}
{{- $engines := list }}
{{- if .Values.sqlServer.instances }}{{- $engines = append $engines "sqlServer" }}{{- end }}
{{- if .Values.postgresql.instances }}{{- $engines = append $engines "postgresql" }}{{- end }}
{{- if .Values.mysql.instances }}{{- $engines = append $engines "mysql" }}{{- end }}
version: {{ .Chart.Version }}
engines: {{ $engines | join "," }}
{{- end }}
