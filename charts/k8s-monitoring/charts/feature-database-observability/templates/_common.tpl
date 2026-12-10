{{/* Renders the optional cloud_provider block. Inputs: cloudProvider values */}}
{{- define "databaseObservability.cloudProvider" }}
{{- $cp := . }}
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
{{- end }}
