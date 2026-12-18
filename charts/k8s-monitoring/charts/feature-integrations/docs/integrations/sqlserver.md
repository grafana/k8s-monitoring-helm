# SQL Server Integration

This integration captures metrics and logs from a Microsoft SQL Server instance. This deploys the
[SQL Server Exporter Alloy component](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.exporter.mssql/)
which connects to the database to generate metrics.

## Enabling

To enable this integration, create an instance:

```yaml
integrations:
  sqlserver:
    instances:
      - name: test-db
        exporter:
          dataSource:
            host: test-db.default.svc
            port: 1433
            auth:
              username: sa
              password: sqlserver-password
        logs:
          enabled: true
          labelSelectors:
            app: sqlserver-test-db
```

## Values

### General Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| collector | string | `""` | The collector to assign this instance to. When empty, the feature-level `integrations.collector` is used. |
| jobLabel | string | `"integration/sqlserver"` | The value of the job label for scraped metrics and logs |
| name | string | `""` | Name for this SQL Server instance. |

### Exporter Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| exporter.connectionName | string | `""` | A name for the connection. When set, the exporter emits `up` and `scrape_duration_seconds` metrics for the connection. |
| exporter.dataSource.auth.password | string | `""` | The password to use for the SQL Server connection. |
| exporter.dataSource.auth.passwordFrom | string | `""` | Raw Alloy config for accessing the password. |
| exporter.dataSource.auth.passwordKey | string | `"password"` | The key for storing the password in the secret. |
| exporter.dataSource.auth.username | string | `""` | The username to use for the SQL Server connection. |
| exporter.dataSource.auth.usernameFrom | string | `""` | Raw Alloy config for accessing the username. |
| exporter.dataSource.auth.usernameKey | string | `"username"` | The key for storing the username in the secret. |
| exporter.dataSource.database | string | `""` | The SQL Server database to connect to. When empty, the server default database is used. |
| exporter.dataSource.host | string | `""` | The SQL Server host to connect to. |
| exporter.dataSource.params.appName | string | `""` | Application name reported to SQL Server. |
| exporter.dataSource.params.authenticator | string | `""` | Authentication mode (for example `ntlm` or `winsspi`). |
| exporter.dataSource.params.encrypt | string | `""` | Encrypt the connection (`true`/`false`/`disable`). |
| exporter.dataSource.params.extra | object | `{}` | Additional connection string query parameters as key-value pairs. |
| exporter.dataSource.params.hostNameInCertificate | string | `""` | Expected hostname in the server certificate. |
| exporter.dataSource.params.trustServerCertificate | string | `""` | Trust the server certificate (`true`/`false`). |
| exporter.dataSource.port | int | `1433` | The SQL Server port to connect to. |
| exporter.dataSourceName | string | `""` | The connection string to use for the SQL Server Exporter (`sqlserver://` URL). Takes precedence over `dataSource` when set. |
| exporter.dataSourceNameFrom | string | `""` | Raw Alloy config for the exporter `connection_string` argument. Use this to get the value from other Alloy components. |
| exporter.maxConnectionLifetime | string | `""` | Maximum lifetime of a connection. `0s` keeps connections forever. |
| exporter.maxIdleConnections | number | `3` | Maximum number of idle connections in the connection pool. |
| exporter.maxOpenConnections | number | `3` | Maximum number of open connections in the connection pool. |
| exporter.queryConfig | string | `""` | Collector configuration YAML that maps SQL Server queries to custom Prometheus metrics. |
| exporter.queryConfigFrom | string | `""` | Raw Alloy config for the exporter `query_config` argument (for example from another component export). |
| exporter.timeout | string | `10s` | Query timeout for each scrape. |

### Logs Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logs.enabled | bool | `true` | Whether to enable special processing of SQL Server pod logs. |
| logs.logSourceFeature | string | `""` | Which pod logs feature gathers these logs: `podLogsViaLoki` or `podLogsViaKubernetesApi`. If empty, uses `integrations.logs.logSourceFeature`, or the single enabled feature. Required if both are enabled. |

### Discovery Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logs.labelSelectors | object | `{}` | Discover SQL Server instances based on label selectors. At least one is required. |
| logs.namespaces | list | `[]` | The namespaces to look for SQL Server instances in. Will automatically look for SQL Server instances in all namespaces unless specified here |

### Metric Processing Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.cacheTTL | string | `""` | Sets the cache_ttl for the prometheus.relabel component, which switches its relabeling cache to TTL mode. Mutually exclusive with `maxCacheSize`. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)). Overrides `global.cacheTTL`. |
| metrics.extraMetricProcessingRules | string | `""` | Rule blocks to be added to the prometheus.relabel component for SQL Server metrics. These relabeling rules are applied post-scrape against the metrics returned from the scraped target, no `__meta*` labels are present. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#rule-block)) |
| metrics.maxCacheSize | number | `100000` | Sets the max_cache_size for prometheus.relabel component. This should be at least 2x-5x your largest scrape target or samples appended rate. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)). Overrides `global.maxCacheSize`. |
| metrics.tuning.excludeMetrics | list | `[]` | Metrics to drop. Can use regular expressions. |
| metrics.tuning.includeMetrics | list | `[]` | Metrics to keep. Can use regular expressions. |

### Metrics Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.enabled | bool | `true` | Whether to enable metrics collection from SQL Server Exporter. |

### Scrape Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.scrapeInterval | string | `60s` | How frequently to scrape metrics from SQL Server Exporter. |
| metrics.scrapeTimeout | string | `10s` | The timeout for scraping metrics from SQL Server Exporter. |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Whether to create a secret to store credentials for this SQL Server integration instance. |
| secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| secret.name | string | `""` | The name of the secret to create. |
| secret.namespace | string | `""` | The namespace for the secret. |
