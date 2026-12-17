{{- define "integrations.sqlserver.validate" }}
  {{- $alloyNames := dict }}
  {{- range $instance := $.Values.sqlserver.instances }}
    {{- $name := dig "name" "" $instance }}
    {{- if not $name }}
      {{- fail "\nEvery integrations.sqlserver.instances entry requires a name." }}
    {{- end }}
    {{- if not (regexMatch "^[A-Za-z0-9]" $name) }}
      {{- fail (printf "\nThe integrations.sqlserver.instances name %q must start with a letter or a digit, because it is used to build the Kubernetes Secret name." $name) }}
    {{- end }}
    {{- $alloyName := include "helper.alloy_name" $name }}
    {{- if not (regexMatch "^[a-z_][a-z0-9_]*$" $alloyName) }}
      {{- fail (printf "\nThe integrations.sqlserver.instances name %q becomes the Alloy name %q, which is not a valid Alloy identifier. Names may only contain letters, digits, \"-\", \"_\" and spaces, and must not start with a digit." $name $alloyName) }}
    {{- end }}
    {{- if hasKey $alloyNames $alloyName }}
      {{- fail (printf "\nThe integrations.sqlserver.instances name %q conflicts with %q: both become the Alloy name %q. Please give each instance a name that stays distinct once \"-\" and spaces become \"_\" and letters are lowercased." $name (get $alloyNames $alloyName) $alloyName) }}
    {{- end }}
    {{- $_ := set $alloyNames $alloyName $name }}
    {{- $defaultValues := fromYaml ($.Files.Get "integrations/sqlserver-values.yaml") }}
    {{- include "integrations.sqlserver.instance.validate" (dict "instance" (mergeOverwrite $defaultValues $instance (dict "type" "integration.sqlserver"))) | nindent 2 }}
  {{- end }}
{{- end }}

{{- define "integrations.sqlserver.instance.validate" }}
{{- $metricsEnabled := (dig "metrics" "enabled" true .instance) }}
{{- if $metricsEnabled }}
  {{- $missingExporterDetails := false }}
  {{- if not .instance.exporter }}
    {{ $missingExporterDetails = true }}
  {{- else if and (not .instance.exporter.dataSourceName) (not .instance.exporter.dataSourceNameFrom) (not (dig "exporter" "dataSource" "host" "" .instance)) }}
    {{ $missingExporterDetails = true }}
  {{- end }}
  {{- if $missingExporterDetails }}
    {{- $msg := list "" "Missing data source details for SQL Server exporter." }}
    {{- $msg = append $msg "Please set:" }}
    {{- $msg = append $msg "integrations:" }}
    {{- $msg = append $msg "  sqlserver:" }}
    {{- $msg = append $msg "    instances:" }}
    {{- $msg = append $msg (printf "      - name: %s" .instance.name) }}
    {{- $msg = append $msg "        exporter:" }}
    {{- $msg = append $msg "          dataSourceName: \"sqlserver://user:pass@database.namespace.svc:1433\"" }}
    {{- $msg = append $msg "OR" }}
    {{- $msg = append $msg "        exporter:" }}
    {{- $msg = append $msg "          dataSource:" }}
    {{- $msg = append $msg "            host: database.namespace.svc" }}
    {{- $msg = append $msg "            port: 1433" }}
    {{- fail (join "\n" $msg) }}
  {{- end }}
{{- end }}
{{- if and .instance.logs.enabled (not .instance.logs.labelSelectors) }}
  {{- $msg := list "" "The SQL Server integration requires a label selector" }}
  {{- $msg = append $msg "For example, please set:" }}
  {{- $msg = append $msg "integrations:" }}
  {{- $msg = append $msg "  sqlserver:" }}
  {{- $msg = append $msg "    instances:" }}
  {{- $msg = append $msg (printf "      - name: %s" .instance.name) }}
  {{- $msg = append $msg "        logs:" }}
  {{- $msg = append $msg "          labelSelectors:" }}
  {{- $msg = append $msg (printf "            app.kubernetes.io/name: %s" .instance.name) }}
  {{- $msg = append $msg "OR" }}
  {{- $msg = append $msg "          labelSelectors:" }}
  {{- $msg = append $msg "            app.kubernetes.io/name: [sqlserver-one, sqlserver-two]" }}
  {{- fail (join "\n" $msg) }}
{{- end }}
{{- end }}

{{- define "secrets.list.integration.sqlserver" }}
- exporter.dataSource.auth.username
- exporter.dataSource.auth.password
{{- end }}
