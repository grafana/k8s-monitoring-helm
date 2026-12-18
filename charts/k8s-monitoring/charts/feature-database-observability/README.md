<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify README.md.gotmpl and run `helm-docs`)
-->

# Feature: Database Observability

The Database Observability feature gathers query-level observability data from databases using the Alloy
`database_observability.*` components. Each database is an _instance_ in a per-engine list, and each instance gets its
own Alloy component. The connection details and credentials are independent of any service integration for the same
database, so a database can be observed with this feature, with an integration, or with both.

Supported engines:

| Engine     | Values key          | Reference                                             |
|------------|---------------------|-------------------------------------------------------|
| SQL Server | `sqlServer`         | [SQL Server instance reference](docs/databases/sqlserver.md) |
| PostgreSQL | `postgresql`          | [PostgreSQL instance reference](docs/databases/postgresql.md) |
| MySQL      | `mysql`             | [MySQL instance reference](docs/databases/mysql.md) |

## Usage

```yaml
databaseObservability:
  enabled: true
  sqlServer:
    instances:
      - name: orders-db
        connection:
          host: orders-db.default.svc
          auth:
            username: db-o11y
            password: my-password
```

Enabling the feature without defining any database fails with a message asking for one.

### Collector requirements

*   The `database_observability.sql_server` component is experimental. The collector that runs SQL Server instances
    must set `alloy.stabilityLevel: experimental`. The chart does not set this for you. PostgreSQL and MySQL are generally available.
*   Each instance is observed by one Alloy component. The components join Alloy clustering, so when the collector runs
    more than one replica (or as a DaemonSet), enable clustering on it (for example with the `clustered` preset) and
    exactly one replica collects from each database. A single-replica collector, such as one using the `singleton`
    preset, needs no clustering. Clustering support needs Alloy v1.19 (MySQL), v1.20 (PostgreSQL), or v1.21
    (SQL Server) or later.
    Only the replica that owns a database exports its scrape target, so the metrics scrape itself does not use clustering.

### Labels

Metrics are labeled `job="integrations/db-o11y"` and `instance=<instance name>`. Logs carry `instance=<instance name>`.
The component sets `job="integrations/db-o11y"` on its logs itself, so the chart does not set `job` on logs.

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

* <https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/charts/feature-database-observability>
<!-- markdownlint-enable list-marker-space -->
<!-- markdownlint-enable no-bare-urls -->

## Values

### Global Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| global.cacheTTL | string | `""` | Sets the cache_ttl for every prometheus.relabel component, which switches the relabeling cache from a fixed-size LRU cache to one that expires entries after this duration of inactivity (minimum `1m`, `10m` is a reasonable starting point). Mutually exclusive with `maxCacheSize`, so set `maxCacheSize` to `0` when using this. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)) |
| global.convertClassicHistogramsToNhcb | bool | `false` | Whether to convert classic histograms to native histograms with custom buckets (NHCB) at scrape time. |
| global.maxCacheSize | int | `100000` | Sets the max_cache_size for every prometheus.relabel component. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)) This should be at least 2x-5x your largest scrape target or samples appended rate. |
| global.namespaceOverride | string | `""` | Override the namespace for namespaced resources created by this chart. |
| global.scrapeClassicHistograms | bool | `false` | Whether to scrape a classic histogram that’s also exposed as a native histogram. |
| global.scrapeInterval | string | `"60s"` | How frequently to scrape metrics. |
| global.scrapeNativeHistograms | bool | `false` | Whether to scrape native histograms. |
| global.scrapeProtocols | list | `["OpenMetricsText1.0.0","OpenMetricsText0.0.1","PrometheusText0.0.4"]` | The protocols to negotiate during a Prometheus metrics scrape, in order of preference. |
| global.scrapeTimeout | string | `"10s"` | The timeout for scraping metrics. |

### MySQL

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| mysql.instances | list | `[]` | MySQL instances to observe. This component is generally available, so no stability level is required. |

### PostgreSQL

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| postgresql.instances | list | `[]` | PostgreSQL instances to observe. This component is generally available, so no stability level is required. |

### SQL Server

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| sqlServer.instances | list | `[]` | SQL Server instances to observe. Requires the collector to run with `alloy.stabilityLevel: experimental`, because the `database_observability.sql_server` component is experimental. |

### Other Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| sqlServer | object | `{"instances":[]}` | Databases to observe with Grafana Database Observability. Each engine has its own list of instances, and each instance gets its own Alloy `database_observability.*` component. The connection details and credentials are independent of any [service integration](../feature-integrations) for the same database. To see the options for an instance, see the [SQL Server instance reference](docs/databases/sqlserver.md). |
