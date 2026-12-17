{{/* Validates the feature's own settings. Inputs: . (feature chart: Values) */}}
{{- define "feature.databaseObservability.validate" }}
{{- $featureName := "Database Observability" }}
{{- if ne (include "feature.databaseObservability.hasInstances" .Values) "true" }}
  {{- $msg := list "" (printf "The %s feature is enabled, but no databases are defined." $featureName) }}
  {{- $msg = append $msg "Please define at least one database, for example:" }}
  {{- $msg = append $msg "databaseObservability:" }}
  {{- $msg = append $msg "  postgresql:" }}
  {{- $msg = append $msg "    instances:" }}
  {{- $msg = append $msg "      - name: my-database" }}
  {{- $msg = append $msg "        connection:" }}
  {{- $msg = append $msg "          host: my-database.default.svc" }}
  {{- $msg = append $msg "          auth: {username: <user>, password: <password>}" }}
  {{- fail (join "\n" $msg) }}
{{- end }}

{{- $names := list }}
{{- $alloyNames := dict }}
{{- range $engine := include "feature.databaseObservability.engines" .Values | fromYamlArray }}
  {{- range $instance := (index $.Values $engine).instances }}
    {{- $name := dig "name" "" $instance }}
    {{- if not $name }}
      {{- fail (printf "\nEvery %s.%s instance requires a name." "databaseObservability" $engine) }}
    {{- end }}
    {{- if has $name $names }}
      {{- fail (printf "\nThe %s.instances name %q is used more than once. Instance names must be unique across all engines." $engine $name) }}
    {{- end }}
    {{- if not (regexMatch "^[A-Za-z0-9]" $name) }}
      {{- fail (printf "\nThe %s.instances name %q must start with a letter or a digit, because it is used to build the Kubernetes Secret name." $engine $name) }}
    {{- end }}
    {{- $alloyName := include "helper.alloy_name" $name }}
    {{- if not (regexMatch "^[a-z_][a-z0-9_]*$" $alloyName) }}
      {{- fail (printf "\nThe %s.instances name %q becomes the Alloy name %q, which is not a valid Alloy identifier. Names may only contain letters, digits, \"-\", \"_\" and spaces, and must not start with a digit." $engine $name $alloyName) }}
    {{- end }}
    {{- if hasKey $alloyNames $alloyName }}
      {{- fail (printf "\nThe %s.instances name %q conflicts with %q: both become the Alloy name %q. Please give each instance a name that stays distinct once \"-\" and spaces become \"_\" and letters are lowercased." $engine $name (get $alloyNames $alloyName) $alloyName) }}
    {{- end }}
    {{- $_ := set $alloyNames $alloyName $name }}
    {{- $names = append $names $name }}
    {{- $connection := dig "connection" dict $instance }}
    {{- if not (or $connection.dataSourceName $connection.dataSourceNameFrom $connection.host) }}
      {{- $msg := list "" (printf "The %s instance %q has no connection details." $engine $name) }}
      {{- $msg = append $msg "Please set connection.host, connection.dataSourceName, or connection.dataSourceNameFrom." }}
      {{- fail (join "\n" $msg) }}
    {{- end }}
  {{- end }}
{{- end }}
{{- end }}
