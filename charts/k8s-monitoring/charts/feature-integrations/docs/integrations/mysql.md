# MySQL Integration

This integration captures the metrics and logs to collect stats from a MySQL server. This deploys the
[MySQL Exporter Alloy component](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.exporter.mysql/)
which connects to the database to generate metrics.

This integration is also compatible with [Grafana Database Observability](https://grafana.com/docs/grafana-cloud/monitor-applications/database-observability/).

## Enabling

To enable this integration, create an instance :

```yaml
integrations:
  mysql:
    instances:
      - name: test-db
        exporter:
          dataSource:
            host: test-db.default.svc
            protocol: tcp
            port: 3306
            auth:
              username: mysql-admin
              password: mysql-root-password
        logs:
          enabled: true
          labelSelectors:
            app: mysql-test-db
```

To enable with Database Observability, enable the `databaseObservability` flag:

```yaml
integrations:
  mysql:
    instances:
      - name: test-db
        databaseObservability:
          enabled: true
        exporter:
          collectors:
            perfSchemaEventsStatements:
              enabled: true
          dataSource:
            host: test-db.default.svc
            protocol: tcp
            port: 3306
            auth:
              username: mysql-admin
              password: mysql-root-password
        logs:
          enabled: true
          labelSelectors:
            app.kubernetes.io/instance: test-mysql-db
```

To enable with Database Observability and AWS cloud provider, specify the `cloudProvider` field:

```yaml
integrations:
  mysql:
    instances:
      - name: test-db
        databaseObservability:
          enabled: true
          cloudProvider:
            aws:
              arn: "arn:aws:rds:us-east-1:123456789012:db:my-mysql-instance"
        exporter:
          collectors:
            perfSchemaEventsStatements:
              enabled: true
          dataSource:
            host: test-db.default.svc
            protocol: tcp
            port: 3306
            auth:
              username: mysql-admin
              password: mysql-root-password
        logs:
          enabled: true
          labelSelectors:
            app.kubernetes.io/instance: test-mysql-db
```

## Values

### General Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| collector | string | `""` | The collector to assign this instance to. When empty, the feature-level `integrations.collector` is used. |
| jobLabel | string | `"integration/mysql"` | The value of the job label for scraped metrics and logs |
| name | string | `""` | Name for this MySQL instance. |

### Database Observability

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| databaseObservability.allowUpdatePerformanceSchemaSettings | bool | `false` | Whether to allow updates to performance_schema settings in any collector. |
| databaseObservability.enabled | bool | `false` | Whether to gather table, schema, and query information from the database. Requires exporter to be enabled. |
| databaseObservability.excludeSchemas | list | `[]` | A list of schemas to exclude from monitoring. |
| databaseObservability.labels | object | `{}` | Additional static labels to add to both metrics and logs produced by Database Observability for this instance. Keys are label names, values are label values. The reserved labels `job`, `instance`, and `dsn` cannot be overridden. |

### Database Observability - Cloud Provider

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| databaseObservability.cloudProvider.aws.arn | string | `""` | ARN of the AWS RDS instance. |
| databaseObservability.cloudProvider.azure.resourceGroup | string | `""` | The Resource Group that holds the database resource. |
| databaseObservability.cloudProvider.azure.serverName | string | `""` | The database server name. |
| databaseObservability.cloudProvider.azure.subscriptionId | string | `""` | The Subscription ID for your Azure account. |
| databaseObservability.cloudProvider.gcp.connectionName | string | `""` | The Cloud SQL instance connection name in the format `project:region:instance`, for example `my-project:us-central1:my-db`. |

### Database Observability - Collectors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| databaseObservability.collectors.explainPlans.collectInterval | string | `"1m"` | How frequently to collect explain plans information from the database. |
| databaseObservability.collectors.explainPlans.enabled | bool | `true` | Enable collection of explain plans information. |
| databaseObservability.collectors.explainPlans.initialLookback | string | `"24h"` | How far back to look for explain plan queries on the first collection interval. |
| databaseObservability.collectors.explainPlans.perCollectRatio | float | `1` | Ratio of explain plan queries to collect per collect interval. |
| databaseObservability.collectors.locks.collectInterval | string | `"1m"` | How frequently to collect lock information from the database. |
| databaseObservability.collectors.locks.enabled | bool | `false` | Enable collection of lock information. |
| databaseObservability.collectors.locks.threshold | string | `"1s"` | Threshold for locks to be considered slow. Locks that exceed this duration are logged. |
| databaseObservability.collectors.queryDetails.collectInterval | string | `"1m"` | How frequently to collect query information from the database. |
| databaseObservability.collectors.queryDetails.enabled | bool | `true` | Enable collection of query information. |
| databaseObservability.collectors.queryDetails.statementsLimit | number | `250` | Max number of recent queries to collect details for. |
| databaseObservability.collectors.querySamples.autoEnableSetupConsumers | bool | `false` | Whether to enable some specific performance_schema.setup_consumers settings. |
| databaseObservability.collectors.querySamples.collectInterval | string | `"10s"` | How frequently to collect query samples from the database. |
| databaseObservability.collectors.querySamples.disableQueryRedaction | bool | `false` | Collect unredacted SQL query text including parameters. |
| databaseObservability.collectors.querySamples.enablePreClassifiedWaitEvents | bool | `true` | Emit telemetry data with pre-classified wait event information. |
| databaseObservability.collectors.querySamples.enabled | bool | `true` | Enable collection of query samples. |
| databaseObservability.collectors.querySamples.sampleMinDuration | string | `"0s"` | Minimum duration for query samples to be collected. Set to "0s" to disable filtering and collect all samples regardless of their duration. |
| databaseObservability.collectors.querySamples.setupConsumersCheckInterval | string | `"1h"` | How frequently to check if setup_consumers are correctly enabled. |
| databaseObservability.collectors.querySamples.waitEventMinDuration | string | `"1us"` | Minimum duration for a wait event to be collected. Set to "0s" to disable filtering and collect all wait events regardless of their duration. |
| databaseObservability.collectors.schemaDetails.cacheEnabled | bool | `true` | Deprecated. Kept for backwards compatibility. |
| databaseObservability.collectors.schemaDetails.cacheSize | int | `256` | Deprecated. Kept for backwards compatibility. |
| databaseObservability.collectors.schemaDetails.cacheTTL | string | `"10m"` | Deprecated. Kept for backwards compatibility. |
| databaseObservability.collectors.schemaDetails.collectInterval | string | `"1m"` | How frequently to collect schemas and tables from information_schema. |
| databaseObservability.collectors.schemaDetails.enabled | bool | `true` | Enable collection of schemas and tables from information_schema. |
| databaseObservability.collectors.setupActors.autoUpdateSetupActors | bool | `false` | Whether to enable updates to performance_schema.setup_actors settings. Requires allowUpdatePerformanceSchemaSettings to also be enabled. |
| databaseObservability.collectors.setupActors.collectInterval | string | `"1h"` | How frequently to check if setup_actors are configured correctly. |
| databaseObservability.collectors.setupActors.enabled | bool | `true` | Enable the setup_actors collector. |
| databaseObservability.collectors.setupConsumers.collectInterval | string | `"1h"` | How frequently to collect performance_schema.setup_consumers information from the database. |
| databaseObservability.collectors.setupConsumers.enabled | bool | `true` | Enable collection of performance_schema.setup_consumers information. |

### Exporter Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| exporter.collectors | object | `{"heartbeat":{"database":"","enabled":true,"table":""},"mysqlUser":{"enabled":true,"privileges":false},"perfSchemaEventsStatements":{"enabled":false,"limit":null,"textLimit":null,"timeLimit":null}}` | The list of collectors to enable for the MySQL Exporter ([Documentation](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.exporter.mysql/#supported-collectors)). This used to be a list of collector names. This format is still supported, but the new format will allow for customization. collectors: ["heartbeat", "mysql.user"] |
| exporter.dataSource.allowFallbackToPlaintext | bool | `false` | The TLS setting to use. Options are none, "true", "false", "skip-verify", "preferred". See the [driver documentation](https://github.com/go-sql-driver/mysql#tls) for details. |
| exporter.dataSource.auth.password | string | `""` | The password to use for the MySQL connection. |
| exporter.dataSource.auth.passwordFrom | string | `""` | Raw config for accessing the password. |
| exporter.dataSource.auth.passwordKey | string | `"password"` | The key for storing the password in the secret. |
| exporter.dataSource.auth.username | string | `""` | The username to use for the MySQL connection. |
| exporter.dataSource.auth.usernameFrom | string | `""` | Raw config for accessing the username. |
| exporter.dataSource.auth.usernameKey | string | `"username"` | The key for storing the username in the secret. |
| exporter.dataSource.host | string | `""` | The MySQL host to connect to. |
| exporter.dataSource.port | int | `3306` | The MySQL port to connect to. |
| exporter.dataSource.protocol | string | `""` | The MySQL protocol type. |
| exporter.dataSource.tls | string | `""` | The TLS setting to use. Options are none, "true", "false", "skip-verify", "preferred". See the [driver documentation](https://github.com/go-sql-driver/mysql#tls) for details. |
| exporter.dataSourceName | string | `""` | The data source string to use for the MySQL Exporter. |
| exporter.dataSourceNameFrom | string | `""` | The raw access for the data source string to use for the MySQL Exporter. Use this to get the data source from other Alloy components. |

### Exporter Collectors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| exporter.collectors.heartbeat.database | string | `heartbeat` | Database to collect heartbeat data from. |
| exporter.collectors.heartbeat.enabled | bool | `true` | Enable heartbeat collector. |
| exporter.collectors.heartbeat.table | string | `heartbeat` | Table to collect heartbeat data from. |
| exporter.collectors.mysqlUser.enabled | bool | `true` | Enable mysql.user collector. |
| exporter.collectors.mysqlUser.privileges | bool | `false` | Enable collecting user privileges from mysql.user. |
| exporter.collectors.perfSchemaEventsStatements.enabled | bool | `false` | Enable perf_schema.eventsstatements collector. |
| exporter.collectors.perfSchemaEventsStatements.limit | number | `250` | Limit the number of events statements digests, in descending order by last_seen. |
| exporter.collectors.perfSchemaEventsStatements.textLimit | number | `120` (`0` when databaseObservability is enabled) | Maximum length of the normalized statement text. |
| exporter.collectors.perfSchemaEventsStatements.timeLimit | number | `86400` | Limit how old, in seconds, the last_seen events statements can be. |

### Logs Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logs.enabled | bool | `true` | Whether to enable special processing of MySQL pod logs. |
| logs.logSourceFeature | string | `""` | Which pod logs feature gathers these logs: `podLogsViaLoki` or `podLogsViaKubernetesApi`. If empty, uses `integrations.logs.logSourceFeature`, or the single enabled feature. Required if both are enabled. |

### Discovery Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logs.labelSelectors | object | `{}` | Discover MySQL instances based on label selectors. At least one is required. |
| logs.namespaces | list | `[]` | The namespaces to look for MySQL instances in. Will automatically look for MySQL instances in all namespaces unless specified here |

### Metric Processing Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.cacheTTL | string | `""` | Sets the cache_ttl for the prometheus.relabel component, which switches its relabeling cache to TTL mode. Mutually exclusive with `maxCacheSize`. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)). Overrides `global.cacheTTL`. |
| metrics.extraMetricProcessingRules | string | `""` | Rule blocks to be added to the prometheus.relabel component for MySQL metrics. These relabeling rules are applied post-scrape against the metrics returned from the scraped target, no `__meta*` labels are present. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#rule-block)) |
| metrics.maxCacheSize | number | `100000` | Sets the max_cache_size for prometheus.relabel component. This should be at least 2x-5x your largest scrape target or samples appended rate. ([docs](https://grafana.com/docs/alloy/latest/reference/components/prometheus/prometheus.relabel/#arguments)). Overrides `global.maxCacheSize`. |
| metrics.tuning.excludeMetrics | list | `[]` | Metrics to drop. Can use regular expressions. |
| metrics.tuning.includeMetrics | list | `[]` | Metrics to keep. Can use regular expressions. |

### Metrics Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.enabled | bool | `true` | Whether to enable metrics collection from MySQL Exporter. |

### Scrape Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics.scrapeInterval | string | `60s` | How frequently to scrape metrics from MySQL Exporter. |
| metrics.scrapeTimeout | string | `10s` | The timeout for scraping metrics from MySQL Exporter. |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Whether to create a secret to store credentials for this MySQL integration instance. |
| secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| secret.name | string | `""` | The name of the secret to create. |
| secret.namespace | string | `""` | The namespace for the secret. |
