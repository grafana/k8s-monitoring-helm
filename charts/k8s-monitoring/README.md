<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify README.md.gotmpl and run `helm-docs`)
-->

# k8s-monitoring

![Version: 4.6.4](https://img.shields.io/badge/Version-4.6.4-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 4.6.4](https://img.shields.io/badge/AppVersion-4.6.4-informational?style=flat-square)
Capture all telemetry data from your Kubernetes cluster.

> **Upgrading?** Breaking changes and migration steps for each major version are documented in
> [UPGRADING.md](./UPGRADING.md).

## Usage

### Install from the Helm repository

```shell
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm install k8s-monitoring grafana/k8s-monitoring --values values.yaml
```

### Install from the OCI registry

```shell
helm install k8s-monitoring oci://ghcr.io/grafana/helm-charts/k8s-monitoring --values values.yaml
```

### Build your values

There are some required values that will need to be used with this chart. The basic structure of the values file is:

```yaml
cluster: # Cluster configuration, including the cluster name
  name: my-cluster

destinations: # Map of destinations where telemetry data will be sent
  myPrometheus:
    type: prometheus
    url: https://prometheus.example.com/api/prom/push

# Features to enable, which determines what data to collect
clusterMetrics:
  enabled: true
clusterEvents:
  enabled: true
# etc...

# Telemetry collector definitions
collectors:
  alloy-metrics:
    presets: [clustered, statefulset]
  alloy-singleton: {}
```

Here is more detail about the different sections:

#### Cluster

This section defines the name of your cluster, which will be set as labels to all telemetry data.

```yaml
cluster:
  name: my-cluster
```

#### Destinations

([Documentation](./docs/destinations/README.md))

This section defines the destinations for your telemetry data. You can configure multiple destinations for logs,
metrics, traces, and profiles. Here are the supported destination types:

| Type         | Protocol         | Telemetry Data        | Docs                                      |
|--------------|------------------|-----------------------|-------------------------------------------|
| `prometheus` | Remote Write     | Metrics               | [Docs](./docs/destinations/prometheus.md) |
| `loki`       | Loki             | Logs                  | [Docs](./docs/destinations/loki.md)       |
| `otlp`       | OTLP or OTLPHTTP | Metrics, Logs, Traces | [Docs](./docs/destinations/otlp.md)       |
| `pyroscope`  | Pyroscope        | Profiles              | [Docs](./docs/destinations/pyroscope.md)  |

Here is an example of a destinations section:

```yaml
destinations:
  hostedMetrics:
    type: prometheus
    url: https://prometheus.example.com/api/prom/push
    auth:
      type: basic
      username: "my-username"
      password: "my-password"
  localPrometheus:
    type: prometheus
    url: http://prometheus.monitoring.svc.cluster.local:9090
  hostedLogs:
    type: loki
    url: https://loki.example.com/loki/api/v1/push
    auth:
      type: basic
      username: "my-username"
      password: "my-password"
      tenantIdFrom: sys.env("LOKI_TENANT_ID")
```

#### Collectors

([Documentation](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/kubernetes-monitoring/configuration/helm-chart-config/helm-chart/collector-reference/))

Collectors are workloads that are dedicated to gathering metrics, logs, traces, and profiles from the cluster and
from workloads on the cluster. Collectors are defined as a map under the `collectors` key, where each key is the name
of the collector.

To define collectors, add entries to the `collectors` map in your values file. Example:

```YAML
collectors:
  alloy-metrics:
    presets: [clustered, statefulset]
  alloy-singleton: {}
```

**Specific features require specific collector configuration**. For example, the applicationObservability feature requires a collector with receiver ports open for select protocols. Check [individual feature documentation](./docs/Features.md) to find out about collector requirements.

#### Features

([Documentation](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/kubernetes-monitoring/configuration/helm-chart-config/helm-chart/#features))

This section is where you define which features you want to enable with this chart. Features define what kind of data to collect.

Here is an example of enabling some features:

```yaml
clusterMetrics:
  enabled: true

clusterEvents:
  enabled: true

podLogsViaLoki:
  enabled: true
```

## Compatibility

The Kubernetes Monitoring Helm chart is designed to be compatible with all supported Kubernetes Cluster versions. It
deploys several dependent systems, which may have their own compatibility matrices. See their documentation for more
details:

| System             | Feature in k8s-monitoring | Link to documentation                                                                          |
|--------------------|---------------------------|------------------------------------------------------------------------------------------------|
| Alloy              | all                       | No published compatibility matrix                                                              |
| Alloy Operator     | all                       | No published compatibility matrix                                                              |
| Beyla              | `autoInstrumentation`     | No published compatibility matrix                                                              |
| Kepler             | `clusterMetrics`          | No published compatibility matrix                                                              |
| kube-state-metrics | `clusterMetrics`          | [Compatibility Matrix](https://github.com/kubernetes/kube-state-metrics#compatibility-matrix)] |
| Node Exporter      | `clusterMetrics`          | No published compatibility matrix                                                              |
| OpenCost           | `clusterMetrics`          | No published compatibility matrix                                                              |
| Windows Exporter   | `clusterMetrics`          | No published compatibility matrix                                                              |

<!-- textlint-disable terminology -->
## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| petewall | <pete.wall@grafana.com> |  |
| rlankfo | <robert.lankford@grafana.com> |  |
| TylerHelmuth | <tyler.helmuth@grafana.com> |  |
<!-- textlint-enable terminology -->

<!-- markdownlint-disable no-bare-urls -->
<!-- markdownlint-disable list-marker-space -->
## Source Code

* <https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring>
<!-- markdownlint-enable list-marker-space -->

## Requirements

| Repository | Name | Version |
|------------|------|---------|
|  | annotationAutodiscovery(feature-annotation-autodiscovery) | 1.0.0 |
|  | applicationObservability(feature-application-observability) | 1.0.0 |
|  | autoInstrumentation(feature-auto-instrumentation) | 1.0.0 |
|  | clusterEvents(feature-cluster-events) | 1.0.0 |
|  | clusterMetrics(feature-cluster-metrics) | 1.0.0 |
|  | costMetrics(feature-cost-metrics) | 1.0.0 |
|  | databaseObservability(feature-database-observability) | 1.0.0 |
|  | hostMetrics(feature-host-metrics) | 1.0.0 |
|  | integrations(feature-integrations) | 1.0.0 |
|  | kubernetesManifests(feature-kubernetes-manifests) | 1.0.0 |
|  | lokiLogsReceiver(feature-loki-logs-receiver) | 1.0.0 |
|  | nodeLogs(feature-node-logs) | 1.0.0 |
|  | podLogsObjects(feature-pod-logs-objects) | 1.0.0 |
|  | podLogsViaKubernetesApi(feature-pod-logs-via-kubernetes-api) | 1.0.0 |
|  | podLogsViaLoki(feature-pod-logs-via-loki) | 1.0.0 |
|  | podLogsViaOpenTelemetry(feature-pod-logs-via-opentelemetry) | 1.0.0 |
|  | profilesReceiver(feature-profiles-receiver) | 1.0.0 |
|  | profiling(feature-profiling) | 1.0.0 |
|  | prometheusMetricsReceiver(feature-prometheus-metrics-receiver) | 1.0.0 |
|  | prometheusOperatorObjects(feature-prometheus-operator-objects) | 1.0.0 |
|  | windowsEventLogs(feature-windows-event-logs) | 1.0.0 |
|  | telemetryServices(telemetry-services) | 1.0.0 |
| https://grafana.github.io/helm-charts | alloy-operator | 0.11.0 |
<!-- markdownlint-enable no-bare-urls -->

<!--alex disable host-hostess-->
## Values

### Alloy Operator

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| alloy-operator.conflictCheck | bool | `true` | Check for another Alloy Operator already running in the cluster that would compete to manage the same Alloy instances. |
| alloy-operator.deploy | bool | `true` | Deploy the Alloy Operator. |
| alloy-operator.waitForAlloyRemoval.enabled | bool | `true` | Run Helm hooks that ensure all Alloy instances are cleaned up before the Alloy Operator is removed. This enables two hooks that share the settings in this section: a post-install/post-upgrade hook that adds a finalizer to the Alloy Operator deployment, and a pre-delete hook that removes Alloy instances and the finalizer during uninstall. |
| alloy-operator.waitForAlloyRemoval.image | object | `{"digest":"","pullPolicy":"IfNotPresent","pullSecrets":[],"registry":"registry.k8s.io","repository":"kubectl","tag":"v1.34.13"}` | The image to use for the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). Defaults to the official, distroless kubectl image published by the Kubernetes project. |
| alloy-operator.waitForAlloyRemoval.nodeSelector | object | `{"kubernetes.io/os":"linux"}` | Node selector to use for the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). |
| alloy-operator.waitForAlloyRemoval.podAnnotations | object | `{}` | Annotations to apply to the Pod for the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). |
| alloy-operator.waitForAlloyRemoval.podLabels | object | `{"linkerd.io/inject":"disabled","sidecar.istio.io/inject":"false"}` | Labels to apply to the Pod for the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). |
| alloy-operator.waitForAlloyRemoval.resources | object | `{}` | Set the resource field for the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). |
| alloy-operator.waitForAlloyRemoval.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"runAsNonRoot":true,"runAsUser":4242,"seccompProfile":{"type":"RuntimeDefault"}}` | Default security context to apply to the container. This can also be set to `null` to remove the security context entirely. Also, `runAsUser` can be set to `null` to remove it. |
| alloy-operator.waitForAlloyRemoval.timeoutSeconds | int | `120` | Maximum time in seconds to wait for Alloy instances to be deleted before the pre-delete hook fails. The Job deadline adds 60 seconds for startup and cleanup; set this below the Helm or Flux uninstall timeout. |
| alloy-operator.waitForAlloyRemoval.tolerations | list | `[]` | Tolerations to apply to the Alloy removal Helm Hooks (both the post-install/post-upgrade add-finalizer hook and the pre-delete removal hook). |

### Features - Annotation Autodiscovery

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| annotationAutodiscovery | object | Disabled | Annotation Autodiscovery enables gathering metrics from Kubernetes Pods and Services discovered by special annotations. Requires a destination that supports metrics. To see the valid options, please see the [Annotation Autodiscovery feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-annotation-autodiscovery). |
| annotationAutodiscovery.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| annotationAutodiscovery.destinations | list | `[]` | The destinations where cluster metrics will be sent. If empty, all metrics-capable destinations will be used. |
| annotationAutodiscovery.enabled | bool | `false` | Enable gathering metrics from Kubernetes Pods and Services discovered by special annotations. |

### Features - Application Observability

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| applicationObservability | object | Disabled | Application Observability. Requires destinations that supports metrics, logs, and traces. To see the valid options, please see the [Application Observability feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-application-observability). |
| applicationObservability.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| applicationObservability.destinations | list | `[]` | The destinations where application data will be sent. If empty, all capable destinations will be used. |
| applicationObservability.enabled | bool | `false` | Enable receiving Application Observability. |
| applicationObservability.receivers | object | `{}` | The receivers used for receiving application data. |

### Features - Auto-Instrumentation

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| autoInstrumentation | object | Disabled | Auto-Instrumentation. Requires destinations that supports metrics, logs, and traces. To see the valid options, please see the [Auto-Instrumentation feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-auto-instrumentation). |
| autoInstrumentation.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| autoInstrumentation.destinations | list | `[]` | The destinations where application data will be sent. If empty, all capable destinations will be used. |
| autoInstrumentation.enabled | bool | `false` | Enable automatic instrumentation for applications. |

### Cluster

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cluster.name | string | `""` | The name for this cluster. |
| cluster.nameFrom | string | `""` | A raw Alloy expression for the cluster name. Use this to dynamically set the cluster name, e.g. `sys.env("CLUSTER_NAME")`. If set, this takes precedence over `cluster.name`. |

### Features - Cluster Events

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| clusterEvents | object | Disabled | Cluster events. Requires a destination that supports logs. To see the valid options, please see the [Cluster Events feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-cluster-events). |
| clusterEvents.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| clusterEvents.destinations | list | `[]` | The destinations where cluster events will be sent. If empty, all logs-capable destinations will be used. |
| clusterEvents.enabled | bool | `false` | Enable gathering Kubernetes Cluster events. |

### Features - Cluster Metrics

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| clusterMetrics | object | Disabled | Cluster Monitoring enables observability and monitoring for your Kubernetes Cluster itself. Requires a destination that supports metrics. To see the valid options, please see the [Cluster Monitoring feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-cluster-metrics). |
| clusterMetrics.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| clusterMetrics.destinations | list | `[]` | The destinations where cluster metrics will be sent. If empty, all metrics-capable destinations will be used. |
| clusterMetrics.enabled | bool | `false` | Enable gathering Kubernetes Cluster metrics. |

### Config Validator

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| configValidator.activeDeadlineSeconds | int | `180` | How long, in seconds, the validator pod may run (including pulling its image) before Kubernetes fails it. A pod that cannot pull its image or be scheduled then fails with a clear `DeadlineExceeded` reason, without waiting for Helm's own timeout. Set to `null` to remove the limit. |
| configValidator.enabled | bool | `false` | Run the pre-install/pre-upgrade Alloy config validator. |
| configValidator.extraAnnotations | object | `{}` | Extra annotations added to both the validator pod and its ConfigMap. |
| configValidator.extraArgs | list | `[]` | Extra arguments passed to `alloy validate`. |
| configValidator.extraLabels | object | `{}` | Extra labels added to both the validator pod and its ConfigMap. |
| configValidator.image | object | `{"digest":"","pullPolicy":"","pullSecrets":[],"registry":"","repository":"","tag":""}` | The image used to validate the generated Alloy config. Each field is optional; when empty it falls back to the per-collector Alloy image, and finally to the Alloy version pinned by this chart's Alloy Operator. |
| configValidator.nodeSelector | object | `{"kubernetes.io/os":"linux"}` | Node selector applied to the validator pod. It always runs the Linux Alloy image, even for Windows collectors. |
| configValidator.podAnnotations | object | `{}` | Annotations to apply to the validator pod. |
| configValidator.podLabels | object | `{"linkerd.io/inject":"disabled","sidecar.istio.io/inject":"false"}` | Labels to apply to the validator pod. Service mesh sidecar injection is disabled by default so the short-lived hook pod can run to completion. |
| configValidator.resources | object | `{}` | Resources for the validator pod. |
| configValidator.securityContext | object | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"runAsNonRoot":true,"runAsUser":473,"seccompProfile":{"type":"RuntimeDefault"}}` | Security context to apply to the validator container. The default meets the `restricted` Pod Security Standard; `alloy validate` writes nothing to disk and needs no privileges. Set this to `null` to remove it entirely. Set `runAsUser` to `null` to remove just that field, for platforms that assign their own user IDs, such as OpenShift. Setting it to `{}` does not remove it, because Helm merges maps with the defaults. |
| configValidator.serviceAccount | object | `{"name":""}` | ServiceAccount the validator pod runs as. When empty, the namespace default ServiceAccount is used. |
| configValidator.tolerations | list | `[]` | Tolerations applied to the validator pod. |

### Features - Cost Metrics

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| costMetrics | object | Disabled | Cost Metrics captures cost metrics from the Kubernetes cluster and its workloads. Requires a destination that supports metrics. To see the valid options, please see the [Cost Metrics feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-cost-metrics). |
| costMetrics.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| costMetrics.destinations | list | `[]` | The destinations where cluster metrics will be sent. If empty, all metrics-capable destinations will be used. |
| costMetrics.enabled | bool | `false` | Enable gathering Kubernetes Cost metrics. |

### Data Processors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| dataProcessors | object | `{}` | Optional processors that sit between features and destinations. A feature can opt in by listing a processor under its `dataProcessors:` key. Data from that feature flows through the processor's pipeline before reaching its destinations. See the [data processors documentation](https://github.com/grafana/k8s-monitoring-helm/blob/main/charts/k8s-monitoring/docs/dataProcessors/README.md). |

### Features - Database Observability

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| databaseObservability | object | Disabled | Database Observability gathers query-level observability data from databases, such as SQL Server. **Experimental**: This feature is subject to change and may be altered or removed in a future release. Requires a destination that supports metrics and logs. To see the valid options, please see the [Database Observability documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-database-observability). |
| databaseObservability.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| databaseObservability.destinations | list | `[]` | The destinations where Database Observability metrics and logs will be sent. If empty, all metrics-capable and logs-capable destinations will be used. |
| databaseObservability.enabled | bool | `false` | Enable Database Observability. Requires at least one database to be defined. |

### Destinations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| destinations | object | `{}` | The destinations where telemetry data will be sent. See the [destinations documentation](https://github.com/grafana/k8s-monitoring-helm/blob/main/charts/k8s-monitoring/docs/destinations/README.md) for more information. |

### Extra Objects

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraObjects | list,object | `nil` | Deploy additional manifest objects. Can be a list or a map. If a map, keys are ignored and only values are used, which allows entries to be merged and overridden across values files. Map entries are rendered in alphabetical key order. Set an entry to `null` to remove it. |

### Global Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.cacheTTL | string | `""` | Sets the cache_ttl for every prometheus.relabel component, which switches the relabeling cache from a fixed-size LRU cache to one that expires entries after this duration of inactivity (minimum `1m`, `10m` is a reasonable starting point). Mutually exclusive with `maxCacheSize`, so set `maxCacheSize` to `0` when using this. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)) |
| global.convertClassicHistogramsToNhcb | bool | `false` | Whether to convert classic histograms to native histograms with custom buckets (NHCB) at scrape time. Requires scrapeNativeHistograms to be true, send_native_histograms on the destination, and Remote Write v2 (remoteWriteProtocol: 2). |
| global.image.pullPolicy | string | `""` | Global image pull policy for the Alloy, Alloy Operator, and Alloy removal hook images. |
| global.image.pullSecrets | list | `[]` | Global image pull secrets for the Alloy, Alloy Operator, Beyla, and Alloy removal hook images. |
| global.image.registry | string | `""` | Global image registry to use for the Alloy, Alloy Operator, and Beyla images. |
| global.imagePullPolicy | string | `""` | Global image pull policy for dependent charts that follow the flat `global.imagePullPolicy` convention. Most bundled dependencies do not honor a global pull policy; set `image.pullPolicy` on the individual service instead. |
| global.imagePullSecrets | list | `[]` | Global image pull secrets used by dependent charts that follow the flat `global.imagePullSecrets` convention (kube-state-metrics, Node Exporter, Windows Exporter). |
| global.imageRegistry | string | `""` | Global image registry used by dependent charts that follow the flat `global.imageRegistry` convention (kube-state-metrics, Node Exporter, Windows Exporter). |
| global.kubernetesAPIService | string | `""` | The Kubernetes service. Change this if your cluster DNS is configured differently than the default. |
| global.maxCacheSize | int | `100000` | Sets the max_cache_size for every prometheus.relabel component. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)) This should be at least 2x-5x your largest scrape target or samples appended rate. |
| global.namespaceOverride | string | `""` | Override the namespace for namespaced resources created by this chart and its feature subcharts. |
| global.nativeHistogramBucketLimit | int | `0` | If a native histogram has more buckets than this, buckets will be merged to stay within the limit. Disabled when set to zero. |
| global.nativeHistogramMinBucketFactor | float | `0` | If the growth factor from one native histogram bucket to the next is smaller than this, buckets will be merged. Disabled when set to zero. |
| global.platform | string | `""` | The specific platform for this cluster. Will enable compatibility for some platforms. Supported options: (empty) or "openshift". |
| global.sampleLimit | string | `nil` | The maximum number of samples allowed per scrape target. If a scrape returns more samples than this, the entire scrape is treated as failed (`up == 0`). If unset, no limit is applied. Can be overridden per feature or source with `sampleLimit`. |
| global.scrapeClassicHistograms | bool | `false` | Whether to scrape a classic histogram that’s also exposed as a native histogram. |
| global.scrapeInterval | string | `"60s"` | How frequently to scrape metrics. |
| global.scrapeNativeHistograms | bool | `false` | Whether to scrape native histograms. |
| global.scrapeProtocols | list | `["OpenMetricsText1.0.0","OpenMetricsText0.0.1","PrometheusText0.0.4"]` | The protocols to negotiate during a Prometheus metrics scrape, in order of preference. |
| global.scrapeTimeout | string | `"10s"` | The timeout for scraping metrics. |

### Features - Host Metrics

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| hostMetrics | object | Disabled | Host metrics enables observability and monitoring for your Kubernetes Nodes. Requires a destination that supports metrics. To see the valid options, please see the [Host Metrics feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-host-metrics). |
| hostMetrics.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| hostMetrics.destinations | list | `[]` | The destinations where cluster metrics will be sent. If empty, all metrics-capable destinations will be used. |
| hostMetrics.enabled | bool | `false` | Enable gathering Kubernetes Host metrics. |

### Features - Service Integrations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| integrations | object | No integrations enabled | Service Integrations enables gathering telemetry data for common services and applications deployed to Kubernetes. To see the valid options, please see the [Service Integrations documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-integrations). |
| integrations.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| integrations.destinations | list | `[]` | The destinations where integration metrics will be sent. If empty, all metrics-capable destinations will be used. |
| integrations.logs.logSourceFeature | string | `""` | Which pod logs feature gathers the logs for integrations that parse pod logs (for example, Loki or Grafana with `logs.enabled`). One of `podLogsViaLoki` or `podLogsViaKubernetesApi`. Each integration instance can override this with its own `logs.logSourceFeature`. If empty, the single enabled feature is used. Required when both features are enabled, either here or on each instance. |

### Features - Kubernetes Manifests

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| kubernetesManifests | object | Disabled | Kubernetes Manifests enables collecting Kubernetes resource manifest files and modifications as logs. **Experimental**: This feature is subject to change and may be altered or removed in a future release. Requires a logs destination and k8s-manifest-tail deployed via telemetryServices. |
| kubernetesManifests.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| kubernetesManifests.destinations | list | `[]` | The destinations where Kubernetes manifest logs will be sent. If empty, all logs-capable destinations will be used. |
| kubernetesManifests.enabled | bool | `false` | Enable collecting Kubernetes manifest files and modifications. |

### Features - Loki Logs Receiver

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| lokiLogsReceiver | object | Disabled | Loki Logs Receiver enables receiving logs over the Loki API from applications. Requires a destination that supports logs. To see the valid options, please see the [Loki Logs Receiver feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-loki-logs-receiver). |
| lokiLogsReceiver.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| lokiLogsReceiver.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| lokiLogsReceiver.enabled | bool | `false` | Enable receiving logs over the Loki API. |

### Features - Node Logs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| nodeLogs | object | Disabled | Node logs. Requires a destination that supports logs. To see the valid options, please see the [Node Logs feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-node-logs). |
| nodeLogs.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| nodeLogs.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| nodeLogs.enabled | bool | `false` | Enable gathering Kubernetes Cluster Node logs. |

### Features - PodLogs Objects

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podLogsObjects | object | Disabled | PodLogs Objects Requires a destination that supports logs. To see the valid options, please see the [PodLogs Objects feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-pod-logs-objects). |
| podLogsObjects.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| podLogsObjects.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| podLogsObjects.enabled | bool | `false` | Enable gathering Kubernetes Pod logs via PodLogs objects. |

### Features - Pod Logs via Kubernetes API

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podLogsViaKubernetesApi | object | Disabled | Pod logs via Kubernetes API. Requires a destination that supports logs. To see the valid options, please see the [Pod Logs via Kubernetes API feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-pod-logs-via-kubernetes-api). |
| podLogsViaKubernetesApi.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| podLogsViaKubernetesApi.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| podLogsViaKubernetesApi.enabled | bool | `false` | Enable gathering Kubernetes Pod logs. |

### Features - Pod Logs via Loki

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podLogsViaLoki | object | Disabled | Pod logs in Loki format. Requires a destination that supports logs. To see the valid options, please see the [Pod Logs feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-pod-logs-via-loki). |
| podLogsViaLoki.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| podLogsViaLoki.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| podLogsViaLoki.enabled | bool | `false` | Enable gathering Kubernetes Pod logs. |

### Features - Pod Logs via OpenTelemetry

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| podLogsViaOpenTelemetry | object | Disabled | Pod logs in OpenTelemetry format. Requires a destination that supports logs. To see the valid options, please see the [Pod Logs feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-pod-logs-via-opentelemetry). |
| podLogsViaOpenTelemetry.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| podLogsViaOpenTelemetry.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| podLogsViaOpenTelemetry.enabled | bool | `false` | Enable gathering Kubernetes Pod logs. |

### Features - Profiles Receiver

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| profilesReceiver | object | Disabled | Profiles Receiver enables receiving profiles from applications. Requires a destination that supports profiles. To see the valid options, please see the [Profiles Receiver feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-profiles-receiver). |
| profilesReceiver.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| profilesReceiver.destinations | list | `[]` | The destinations where profiles will be sent. If empty, all profiles-capable destinations will be used. |
| profilesReceiver.enabled | bool | `false` | Enable gathering profiles from applications. |

### Features - Profiling

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| profiling | object | Disabled | Profiling enables gathering profiles from applications. Requires a destination that supports profiles. To see the valid options, please see the [Profiling feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-profiling). |
| profiling.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| profiling.destinations | list | `[]` | The destinations where profiles will be sent. If empty, all profiles-capable destinations will be used. |
| profiling.enabled | bool | `false` | Enable gathering profiles from applications. |

### Features - Prometheus Metrics Receiver

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| prometheusMetricsReceiver | object | Disabled | Prometheus Metrics Receiver enables receiving Prometheus metrics from applications via remote write. Requires a destination that supports metrics. To see the valid options, please see the [Prometheus Metrics Receiver feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-prometheus-metrics-receiver). |
| prometheusMetricsReceiver.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| prometheusMetricsReceiver.destinations | list | `[]` | The destinations where metrics will be sent. If empty, all metrics-capable destinations will be used. |
| prometheusMetricsReceiver.enabled | bool | `false` | Enable receiving Prometheus metrics from applications. |

### Features - Prometheus Operator Objects

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| prometheusOperatorObjects | object | Disabled | Prometheus Operator Objects enables the gathering of metrics from objects like Probes, PodMonitors, and ServiceMonitors. Requires a destination that supports metrics. To see the valid options, please see the [Prometheus Operator Objects feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-prometheus-operator-objects). |
| prometheusOperatorObjects.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| prometheusOperatorObjects.destinations | list | `[]` | The destinations where metrics will be sent. If empty, all metrics-capable destinations will be used. |
| prometheusOperatorObjects.enabled | bool | `false` | Enable gathering metrics from Prometheus Operator Objects. |

### Configuration Management

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| replaceComponent | list | `[]` | *Experimental*: Replace the body of a generated Alloy component with custom content. Each entry must match the `type` and `name` of a component that the chart would otherwise render (e.g. `prometheus.relabel "metricsService"`). The templated component must end with a `} // <type> "<name>"` close tag for replacement to find it. A replacement is applied to every collector whose config contains the component, and the render only fails if no collector contains it, so a component that exists on only some collectors is fine. Set `module: <name>` to scope the replacement to a component inside a `declare "<module>" { ... }` block. Set `optional: true` to skip a replacement that matches no collector instead of failing the render. |

### Features - Self-reporting

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| selfReporting.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| selfReporting.destinations | list | `[]` | The destinations where self-report metrics will be sent. If empty, all metrics-capable destinations will be used. |
| selfReporting.enabled | bool | `true` | Enable Self-reporting. |
| selfReporting.scrapeInterval | string | 60s | How frequently to generate self-report metrics. This does utilize the global scrapeInterval setting. |

### Telemetry Services

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| telemetryServices.beyla.deploy | bool | `false` | Deploy Grafana Beyla's Kubernetes cache. |
| telemetryServices.beyla.k8sCache.replicas | int | `0` | Number of replicas for the Beyla Kubernetes metadata cache. Set to a positive number and set telemetryServices.beyla.deploy=true to deploy the cache. |
| telemetryServices.k8s-manifest-tail.deploy | bool | `false` | Deploy k8s-manifest-tail to watch and log Kubernetes manifest changes. |
| telemetryServices.kepler.deploy | bool | `false` | Deploy [Kepler](https://sustainable-computing.io/) to gather energy usage metrics from the Kubernetes Cluster nodes. |
| telemetryServices.kube-state-metrics.deploy | bool | `false` | Deploy kube-state-metrics to expose Kubernetes object metadata as Prometheus metrics. |
| telemetryServices.node-exporter.deploy | bool | `false` | Deploy Node Exporter to gather Linux node hardware and OS metrics. |
| telemetryServices.opencost.deploy | bool | `false` | Deploy OpenCost to calculate and expose Kubernetes cost allocation metrics. |
| telemetryServices.sdkInjector.deploy | bool | `false` | Deploy the SDK Injector. |
| telemetryServices.windows-exporter.deploy | bool | `false` | Deploy Windows Exporter to gather Windows node hardware and OS metrics. |

### Features - Windows Event Logs

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| windowsEventLogs | object | Disabled | Windows event logs. Requires a destination that supports logs and a collector using the `windows` preset. To see the valid options, please see the [Windows Event Logs feature documentation](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-windows-event-logs). |
| windowsEventLogs.dataProcessors | list | `[]` | Optional chain of processors to run before delivering data to destinations. Each entry is a key from the top-level `dataProcessors:` map. |
| windowsEventLogs.destinations | list | `[]` | The destinations where logs will be sent. If empty, all logs-capable destinations will be used. |
| windowsEventLogs.enabled | bool | `false` | Enable gathering event logs from Windows Kubernetes Cluster Nodes. |

### Other Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| collectorCommon.alloy | object | `{}` |  |
| collectors | object | `{}` |  |
| configValidator.image.digest | string | `""` | Config validator image digest. When set, takes precedence over the tag. |
| configValidator.image.pullPolicy | string | `""` | Config validator image pull policy. When empty, uses `global.image.pullPolicy`, then `IfNotPresent`. |
| configValidator.image.pullSecrets | list | `[]` | Config validator image pull secrets. When empty, uses `global.image.pullSecrets`, then the collector's. |
| configValidator.image.registry | string | `""` | Config validator image registry. When empty, uses `global.image.registry`, then the collector's Alloy registry. |
| configValidator.image.repository | string | `""` | Config validator image repository. When empty, uses the collector's Alloy image repository (`grafana/alloy`). |
| configValidator.image.tag | string | `""` | Config validator image tag. When empty, uses the collector's Alloy image tag, then the Alloy version pinned by this chart. |
<!--alex enable host-hostess-->
