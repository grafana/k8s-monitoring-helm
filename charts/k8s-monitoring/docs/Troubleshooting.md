# Troubleshooting

Most of this content has moved to [Troubleshoot the Kubernetes Monitoring Helm chart configuration](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/kubernetes-monitoring/configuration/troubleshooting/).

## Multiple Alloy Operators managing the same Alloy instances

This chart deploys the [Alloy Operator](https://github.com/grafana/alloy-operator), which reconciles the `Alloy`
custom resources (`collectors.grafana.com/v1alpha1`) this chart creates. Internally, the operator manages each `Alloy`
instance as its own Helm release.

If more than one Alloy Operator watches the same namespace, both operators try to manage the same `Alloy` instances and
their Helm releases. They continually overwrite each other's work, and the Helm release history is left in an
inconsistent state. An operator watches every namespace when it runs at **cluster scope** (no `WATCH_NAMESPACE`
restriction), and only its configured namespaces when it runs **namespace-scoped**
(`alloy-operator.ownNamespaceOnly: true` or `alloy-operator.namespaces`).

The chart detects this at install/upgrade time. If it finds another Alloy Operator that would compete with the bundled
one, it fails with guidance. See the `alloy-operator.conflictCheck` value to understand or disable the check.

### Symptoms

**Two cluster-scoped operators.** Because both operators watch every namespace, they both try to reconcile every `Alloy`
instance. The Alloy Pods are continually redeployed and restarted, and both operator Pods log a constant churn of
failing install/upgrade/rollback attempts, such as:

```text
"msg":"Release failed" ... "error":"upgrade failed; rollback required"
"msg":"Error rolling back release" ... "error":"rollback failed: release has no 0 version"
"error":"failed to install release: release: already exists"
"error":"failed to install release: cannot re-use a name that is still in use"
"error":"Operation cannot be fulfilled on alloys.collectors.grafana.com \"...\": the object has been modified; please apply your changes to the latest version and try again"
"error":"failed to install release: Unable to continue with install: ServiceAccount \"...\" ... exists and cannot be imported into the current release: invalid ownership metadata"
```

**One cluster-scoped operator and one namespace-scoped operator.** The two only overlap in the namespace the
namespace-scoped operator watches. The cluster-scoped operator "wins" that namespace, so the Alloy Pods stop being
restarted, but the losing operator keeps logging reconcile errors because the resources are already owned by the other
operator's releases:

```text
"error":"failed to install release: Unable to continue with install: ClusterRole \"...\" in namespace \"\" exists and cannot be imported into the current release: invalid ownership metadata"
"error":"Operation cannot be fulfilled on alloys.collectors.grafana.com \"...\": the object has been modified; please apply your changes to the latest version and try again"
"error":"failed to get candidate release: another operation (install/upgrade/rollback) is in progress"
```

### Resolution

Make sure only one Alloy Operator manages a given `Alloy` instance:

*   If your cluster already has an Alloy Operator, don't deploy the bundled one:

    ```yaml
    alloy-operator:
      deploy: false
    ```

    When `deploy` is `false`, this chart pins the Alloy image tag on its Alloy instances so the existing operator
    doesn't substitute its own, possibly older, default Alloy image. Set `image.tag` on a collector to override.

*   Otherwise, scope the operators so they don't overlap. Restrict this chart's operator to its own namespace:

    ```yaml
    alloy-operator:
      ownNamespaceOnly: true
    ```

    or to an explicit, non-overlapping set of namespaces:

    ```yaml
    alloy-operator:
      namespaces:
        - my-namespace
    ```

Two operators that are each namespace-scoped to different namespaces do not conflict.

## Helm 4.2+ and null overrides for telemetry services in a wrapper chart

Helm 4.2 introduced a regression where `null` overrides in a parent chart's bundled `values.yaml` are ignored for
always-enabled subcharts ([helm/helm#32132](https://github.com/helm/helm/issues/32132)). In this chart, the affected
case is the `telemetryServices` subchart when you wrap `k8s-monitoring` as a dependency of your own (umbrella) chart.

### Symptoms

When a wrapper chart's bundled `values.yaml` tries to clear default subchart values by setting them to `null`, for
example:

```yaml
# Wrapper chart values.yaml
k8s-monitoring:
  telemetryServices:
    node-exporter:
      deploy: true
      securityContext:
        runAsUser: null
        runAsGroup: null
        fsGroup: null
```

`helm template` / `helm upgrade --install` (Helm >= 4.2) may keep the `telemetryServices` subchart defaults instead of
applying the `null` overrides (so fields like `securityContext.runAsUser` remain at their default values).

### Workaround

Re-declare the affected telemetry service deployment flag at install/upgrade time so Helm applies the overrides. For
example, pass it with `--set`:

```bash
helm upgrade --install monitoring ./wrapper-chart \
  --set k8s-monitoring.telemetryServices.node-exporter.deploy=true
```

Or include it in a values file used at deploy time:

```yaml
# enable-node-exporter-again.yaml
k8s-monitoring:
  telemetryServices:
    node-exporter:
      deploy: true
```

```bash
helm upgrade --install monitoring ./wrapper-chart -f enable-node-exporter-again.yaml
```

Keep the rest of your intended `telemetryServices.*` overrides in the same deploy-time values if needed.

### References

*   [grafana/k8s-monitoring-helm#3200](https://github.com/grafana/k8s-monitoring-helm/issues/3200)
*   [helm/helm#32132](https://github.com/helm/helm/issues/32132)
*   [helm/helm#32565](https://github.com/helm/helm/issues/32565)

## Duplicate `up` and `scrape_*` series for the Kube Scheduler on EKS (`eks-proxy`)

When `clusterMetrics.kubeScheduler.discoveryMode` is `eks-proxy`, the chart scrapes the EKS Control Plane Metrics API on
every endpoint in the `kubernetes` Service's EndpointSlice, which is one per EKS API server instance. Scraping all of
them is intentional: each API server instance serves the API from its own control plane components, so the endpoints do
not all return the same list of metrics. For example, only the instance running the active scheduler returns
`kube_pod_resource_request` and `kube_pod_resource_limit`. Scraping through the load-balanced `kubernetes` Service, or
only one endpoint, can leave metrics missing.

Each endpoint is scraped on two paths: `.../ksh/container/metrics` (the `scheduler_*` metrics) and
`.../ksh/container/resourcemetrics` (the resource metrics, which AWS serves from their own endpoint). Prometheus drops
`__metrics_path__` from the final labels, so both scrapes of one API server get the same `job` and `instance` labels.

### Symptoms

*   The series Prometheus generates for each scrape, such as `up`, `scrape_samples_scraped`, and
    `scrape_duration_seconds`, receive two samples per scrape interval for `job="kube-scheduler"`, one from each path.
    For example, `count_over_time(scrape_samples_scraped{job="kube-scheduler"}[1m])` returns 2 instead of 1.
*   A failing scrape of one path can be hidden by the other path succeeding, because both write to the same `up` series.
*   Queries that assume one sample per scrape interval, such as a data points per minute (DPM) check, are above 1.

The `scheduler_*`, `kube_pod_resource_request`, and `kube_pod_resource_limit` metrics themselves are not affected, because
each path returns different metric names.

### Workaround

Add a label that is different for each path with `extraDiscoveryRules`:

```yaml
clusterMetrics:
  kubeScheduler:
    discoveryMode: eks-proxy
    extraDiscoveryRules: |-
      rule {
        source_labels = ["__metrics_path__"]
        target_label  = "metrics_path"
      }
```

This adds a `metrics_path` label to every Kube Scheduler series, including the existing `scheduler_*` metrics, so update
any alerts or dashboards that match on the exact label set.

### References

*   [grafana/k8s-monitoring-helm#3272](https://github.com/grafana/k8s-monitoring-helm/issues/3272)
*   [grafana/k8s-monitoring-helm#3286](https://github.com/grafana/k8s-monitoring-helm/issues/3286)
