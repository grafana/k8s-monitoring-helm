{{- define "feature.clusterMetrics.kubeControllerManager.alloy" }}
{{- if or .Values.kubeControllerManager.enabled (and .Values.controlPlane.enabled (not (eq .Values.kubeControllerManager.enabled false))) }}
{{- $metricAllowList := .Values.kubeControllerManager.metricsTuning.includeMetrics }}
{{- $metricDenyList := .Values.kubeControllerManager.metricsTuning.excludeMetrics }}
{{- if eq .Values.kubeControllerManager.discoveryMode "eks-proxy" }}
{{- if .Values.global.kubernetesAPIService }}

discovery.relabel "kube_controller_manager" {
  // On Amazon EKS the control plane is managed by AWS and the Kube Controller Manager has no discoverable Pod, so
  // its metrics are scraped from the EKS Control Plane Metrics API served on the Kubernetes API server.
  targets = [{
    __address__      = {{ .Values.global.kubernetesAPIService | quote }},
    __metrics_path__ = "/apis/metrics.eks.amazonaws.com/v1/kcm/container/metrics",
  }]
{{- else }}

// The EKS control plane runs several API server instances, and each serves the Control Plane Metrics API from its
// own kube-controller-manager. Only the instance running the active (leader) controller manager returns the full set
// of metrics, so every API server is scraped individually instead of through the load-balanced `kubernetes` Service.
discovery.kubernetes "kube_controller_manager_api_servers" {
  role = "endpointslice"

  selectors {
    role = "endpointslice"
    label = "kubernetes.io/service-name=kubernetes"
  }

  namespaces {
    names = ["default"]
  }
} // discovery.kubernetes "kube_controller_manager_api_servers"

discovery.relabel "kube_controller_manager" {
  targets = discovery.kubernetes.kube_controller_manager_api_servers.targets
  rule {
    source_labels = ["__meta_kubernetes_endpointslice_port_name"]
    regex = "https"
    action = "keep"
  }
  rule {
    target_label = "__metrics_path__"
    replacement  = "/apis/metrics.eks.amazonaws.com/v1/kcm/container/metrics"
  }
{{- end }}
{{- if .Values.kubeControllerManager.extraDiscoveryRules }}
{{ .Values.kubeControllerManager.extraDiscoveryRules | indent 2 }}
{{- end }}
} // discovery.relabel "kube_controller_manager"
{{- else }}

discovery.kubernetes "kube_controller_manager" {
  role = "pod"
  namespaces {
    names = ["kube-system"]
  }
  selectors {
    role = "pod"
    label = {{ .Values.kubeControllerManager.selectorLabel | quote }}
  }
} // discovery.kubernetes "kube_controller_manager"

discovery.relabel "kube_controller_manager" {
  targets = discovery.kubernetes.kube_controller_manager.targets
  rule {
    source_labels = ["__meta_kubernetes_pod_ip"]
    regex = "(([A-Fa-f0-9]{1,4}::?){1,7}[A-Fa-f0-9]{1,4})"
    replacement = "[$1]:{{ .Values.kubeControllerManager.port }}" // IPv6
    target_label = "__address__"
  }
  rule {
    source_labels = ["__meta_kubernetes_pod_ip"]
    regex = "((([0-9]+?)(\\.|$)){4})" // IPv4, takes priority over IPv6 when both exist
    replacement = "$1:{{ .Values.kubeControllerManager.port }}"
    target_label = "__address__"
  }
{{- if .Values.kubeControllerManager.extraDiscoveryRules }}
{{ .Values.kubeControllerManager.extraDiscoveryRules | indent 2 }}
{{- end }}
} // discovery.relabel "kube_controller_manager"
{{- end }}

prometheus.scrape "kube_controller_manager" {
  targets           = discovery.relabel.kube_controller_manager.output
  job_name          = {{ .Values.kubeControllerManager.jobLabel | quote }}
  scheme            = "https"
  scrape_interval   = {{ .Values.kubeControllerManager.scrapeInterval | default .Values.global.scrapeInterval | quote }}
  scrape_timeout = {{ .Values.kubeControllerManager.scrapeTimeout | default .Values.global.scrapeTimeout | quote }}
  {{- with (include "helper.sampleLimit" (dict "source" .Values.kubeControllerManager.sampleLimit "global" .Values.global.sampleLimit)) }}
  sample_limit = {{ . }}
  {{- end }}
  scrape_protocols = {{ include "helper.scrapeProtocols" . }}
  scrape_classic_histograms = {{ .Values.global.scrapeClassicHistograms }}
  scrape_native_histograms = {{ .Values.global.scrapeNativeHistograms }}
  convert_classic_histograms_to_nhcb = {{ .Values.global.convertClassicHistogramsToNhcb }}
  bearer_token_file = "/var/run/secrets/kubernetes.io/serviceaccount/token"
  tls_config {
    insecure_skip_verify = true
  }
  clustering {
    enabled = true
  }
{{- if or $metricAllowList $metricDenyList .Values.kubeControllerManager.extraMetricProcessingRules }}
  forward_to = [prometheus.relabel.kube_controller_manager.receiver]
} // prometheus.scrape "kube_controller_manager"

prometheus.relabel "kube_controller_manager" {
  {{- include "helper.relabelCacheArguments" (dict "maxCacheSize" .Values.kubeControllerManager.maxCacheSize "cacheTTL" .Values.kubeControllerManager.cacheTTL "global" .Values.global) | nindent 2 }}
{{- if $metricAllowList }}
  rule {
    source_labels = ["__name__"]
    regex = "up|scrape_samples_scraped|{{ $metricAllowList | join "|" }}"
    action = "keep"
  }
{{- end }}
{{- if $metricDenyList }}
  rule {
    source_labels = ["__name__"]
    regex = {{ $metricDenyList | join "|" | quote }}
    action = "drop"
  }
{{- end }}
{{- if .Values.kubeControllerManager.extraMetricProcessingRules }}
{{ .Values.kubeControllerManager.extraMetricProcessingRules | indent 2 }}
{{- end }}
  forward_to = argument.metrics_destinations.value
} // prometheus.relabel "kube_controller_manager"
{{- else }}
  forward_to = argument.metrics_destinations.value
} // prometheus.scrape "kube_controller_manager"
{{- end }}
{{- end }}
{{- end }}
