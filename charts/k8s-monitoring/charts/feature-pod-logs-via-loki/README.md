<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify README.md.gotmpl and run `helm-docs`)
-->

# Feature: Pod Logs

The Pod Logs feature enables the collection of logs from Kubernetes Pods on the cluster.

## Usage

```yaml
podLogsViaLoki:
  enabled: true
```

## Service name and namespace detection

This feature sets the `service_name` and `service_namespace` labels on collected logs. The default detection chain
for `service_name` is, in order: the `resource.opentelemetry.io/service.name` pod annotation, the
`app.kubernetes.io/name` pod label, and the container name.

Set `alignServiceNameWithOTelSemConv: true` to opt in to the
[OpenTelemetry semantic conventions for Kubernetes attributes](https://opentelemetry.io/docs/specs/semconv/non-normative/k8s-attributes/)
instead. These are also what Grafana Beyla uses for application metrics, so enabling this flag makes `service_name`
consistent across metrics, logs, traces, and profiles from the same workload. The chain becomes:

1.  The `resource.opentelemetry.io/service.name` pod annotation
2.  The `app.kubernetes.io/instance` pod label
3.  The `app.kubernetes.io/name` pod label
4.  The name of the workload that owns the pod (Deployment, StatefulSet, DaemonSet, CronJob, Job, ...). For pods owned
    by a Deployment via a ReplicaSet, the Deployment name is used.
5.  The pod name
6.  The container name

In either mode, `service_namespace` is set to the first value found from: the
`resource.opentelemetry.io/service.namespace` pod annotation, then the pod namespace.

To pin a specific service name for a workload, set the `resource.opentelemetry.io/service.name` annotation on the
pod. It takes the highest precedence in every mode.

## Testing

This chart contains unit tests to verify the generated configuration. The hidden value `testing.enabled` will render
the generated configuration into a ConfigMap object. While this ConfigMap is not used during regular operation, you can
use it to show the outcome of a given values file.

The unit tests use this ConfigMap to create an object with the configuration that can be asserted against. To run the
tests, use `helm test`.

Be sure perform actual integration testing in a live environment in the main [k8s-monitoring](../..) chart.

<!-- textlint-disable terminology -->
## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| petewall | <pete.wall@grafana.com> |  |
| TylerHelmuth | <tyler.helmuth@grafana.com> |  |
<!-- textlint-enable terminology -->
<!-- markdownlint-disable no-bare-urls -->
<!-- markdownlint-disable list-marker-space -->
## Source Code

* <https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-pod-logs-via-loki>
<!-- markdownlint-enable list-marker-space -->
<!-- markdownlint-enable no-bare-urls -->

## Values

### Log Processing

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| alignServiceNameWithOTelSemConv | bool | `false` | Align the `service_name` label with the [OpenTelemetry semantic conventions for Kubernetes attributes](https://opentelemetry.io/docs/specs/semconv/non-normative/k8s-attributes/) (which is what Grafana Beyla uses). When enabled, the detection chain becomes: pod annotation `resource.opentelemetry.io/service.name` → pod label `app.kubernetes.io/instance` → pod label `app.kubernetes.io/name` → owner workload name (Deployment, StatefulSet, etc.) → pod name → container name. When disabled, the previous chain is used: annotation → pod label `app.kubernetes.io/name` → container name. |
| annotations | object | `{"job":"k8s.grafana.com/logs.job"}` | Log labels to set with values copied from the Kubernetes Pod annotations. Format: `<log_label>: <kubernetes_annotation>`. |
| cri.maxPartialLineSize | int | `0` | Maximum size, in bytes, of a re-joined partial line. Only applied when `maxPartialLineSizeTruncate` is `true`. Bounds the memory used when re-joining very long log lines that the container runtime split into partial lines. |
| cri.maxPartialLineSizeTruncate | bool | `false` | Truncate re-joined partial lines that are longer than `maxPartialLineSize`. |
| cri.maxPartialLines | int | `100` | Maximum number of partial lines to hold in memory before forcing a merge. Increase this value if logs are being lost due to partial line limits. |
| defaultLogFormat | string | `"cri"` | Default parsing format if it cannot be determined from container UID. Options are `null`, `cri`, or `docker`. |
| labels | object | `{"app_kubernetes_io_name":"app.kubernetes.io/name"}` | Log labels to set with values copied from the Kubernetes Pod labels. Format: `<log_label>: <kubernetes_label>`. |
| staticLabels | object | `{}` | Log labels to set with static values. |
| staticLabelsFrom | object | `{}` | Log labels to set with static values, not quoted so it can reference config components. |

### Discovery Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| annotationSelector | string | `"logs.grafana.com/pods.enabled"` | Pod annotation to use for controlling log discovery. If a pod has this annotation, it will either enable or disable gathering of logs, depending on the value of the discoveryMethod. |
| attachNamespaceMetadata | bool | `false` | Attach namespace metadata to pod discovery targets. When enabled, all namespace labels are available as log labels via `__meta_kubernetes_namespace_label_*`. |
| discoveryMethod | string | `"all"` | Controls the behavior of discovering pods for logs. Possible values: `all`, `annotation`. When set to "all", every pod (filtered by the namespace and label selectors) will have their logs gathered. When set to "annotation", only pods with the annotation selector set to something other than "false", "no" or "skip" will have their logs gathered. |
| excludeNamespaces | list | `[]` | Do not capture logs from any pods in these namespaces. |
| extraDiscoveryRules | string | `""` | Rules to filter pods for log gathering. Only used for "volumes" or "kubernetesApi" gather methods. |
| labelSelectors | object | `{}` | Filter the list of discovered pods and services by labels. Only for the "volumes" gather method. Example: `labelSelectors: { 'app': 'myapp' }` will only discover pods with the label `app=myapp`. Example: `labelSelectors: { 'app': ['myapp', 'myotherapp'] }` will only discover pods with the label `app=myapp` or `app=myotherapp`. |
| namespaces | list | `[]` | Only capture logs from pods in these namespaces (`[]` means all namespaces). Entries may be exact namespace names or regular expressions (e.g. `team-.*`), and the two styles can be mixed. Regexes are fully anchored, so they must match the entire namespace name Note: When every entry is an exact name, the pod discovery is much more efficient. If any entry is a regular expression, the collector must fetch pods from all namespaces, then filter them internally, which can cause performance issues on large clusters. |
| nodeSelectors | object | `{}` | Filter the list of discovered nodes by labels. Only for the "volumes" gather method. Example: `nodeSelectors: { 'kubernetes.io/os': 'linux' }` |

### Processing settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraLogProcessingStages | string | `""` | Stage blocks to be added to the loki.process component for pod logs. ([docs](https://grafana.com/docs/alloy/latest/reference/components/loki/loki.process/#blocks)) This value is templated so that you can refer to other values from this file. |
| structuredMetadata | object | `{"k8s.pod.name":"k8s.pod.name","pod":"pod","service.instance.id":"service.instance.id"}` | The structured metadata mappings to set. Format: `<key>: <extracted_key>`. Example: structuredMetadata:   component: component   kind: kind   name: name |

### Global Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.namespaceOverride | string | `""` | Override the namespace for namespaced resources created by this chart. |

### Node Labels

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| nodeLabels.availabilityZone | bool | `false` | Whether or not to add the availability\_zone label |
| nodeLabels.instanceType | bool | `false` | Whether or not to add the instance\_type label |
| nodeLabels.nodeArchitecture | bool | `false` | Whether or not to add the node architecture label |
| nodeLabels.nodeOS | bool | `false` | Whether or not to add the os label |
| nodeLabels.nodePool | bool | `false` | Whether or not to attach the nodepool label |
| nodeLabels.nodeRole | bool | `false` | Whether or not to add the node\_role label |
| nodeLabels.region | bool | `false` | Whether or not to add the region label |

### Volume Log Gathering

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| onlyGatherNewLogLines | bool | `true` | Only gather new log lines since this was deployed. Do not gather historical log lines. |

### Secret Filtering

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secretFilter.allowlist | list | `[]` | List of regular expressions to allowlist matching secrets. |
| secretFilter.enabled | bool | `false` | Enable secret filtering. |
| secretFilter.gitleaksConfigPath | string | `""` | Path to the custom gitleaks.toml file. |
| secretFilter.gitleaksConfigPathFrom | string | `""` | Raw path to the custom gitleaks.toml file. Use this to reference an Alloy component |
| secretFilter.inclusionSelector | string | `""` | Loki selector to send processed logs to the secret filter. Anything not matching will be excluded. Example: `{app=="payment-processor"}`. If empty, all pod logs will be sent through the secret filter. |
| secretFilter.redactPercent | int | `80` | When redactWith is not set: the percent of the secrets to redact (1–100), where 100 is full redaction. |
| secretFilter.redactWith | string | `nil` | Template for the redaction placeholder. Use $SECRET_NAME and $SECRET_HASH. E.g.: "<$SECRET_NAME:$SECRET_HASH>" |
