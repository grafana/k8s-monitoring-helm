# PostgreSQL

Database Observability for PostgreSQL runs the
[`database_observability.postgres` Alloy component](https://grafana.com/docs/alloy/latest/reference/components/database_observability/database_observability.postgres/)
against the database. The component is generally available, so no collector stability level is required.

This is independent of the `postgresql` service integration: it has its own connection details and credentials, and no
separate exporter is deployed. The component runs the exporter itself. To tune it, set the `exporter` values.

## Enabling

```yaml
databaseObservability:
  enabled: true
  postgresql:
    instances:
      - name: orders-db
        connection:
          host: orders-db.default.svc
          database: orders
          auth:
            username: db-o11y
            password: my-password

collectors:
  alloy-singleton:
    presets: [singleton]
```

Run the collector as a single replica, because each instance is observed by one Alloy component.

## Permissions

The database user needs the grants and the `pg_stat_statements` extension described in the
[Database Observability setup guide](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/database-observability/set-up/postgresql/).

## Values

### Cloud Provider

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cloudProvider.aws.arn | string | `""` | The ARN of the database. |
| cloudProvider.azure.resourceGroup | string | `""` | The Azure resource group. |
| cloudProvider.azure.serverName | string | `""` | The database server name, for example `orders-db` for `orders-db.postgres.database.azure.com`. |
| cloudProvider.azure.subscriptionId | string | `""` | The Azure subscription ID. |
| cloudProvider.gcp.connectionName | string | `""` | The Cloud SQL connection name, in the format `project:region:instance`. |

### Connection

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| connection.auth.password | string | `""` | The password to use for the connection. |
| connection.auth.passwordFrom | string | `""` | Raw Alloy config for accessing the password. |
| connection.auth.passwordKey | string | `"password"` | The key for storing the password in the secret. |
| connection.auth.username | string | `""` | The username to use for the connection. |
| connection.auth.usernameFrom | string | `""` | Raw Alloy config for accessing the username. |
| connection.auth.usernameKey | string | `"username"` | The key for storing the username in the secret. |
| connection.dataSourceName | string | `""` | The full connection string (`postgres://` URL). Takes precedence over `host`, `port`, and `auth`. |
| connection.dataSourceNameFrom | string | `""` | Raw Alloy config for accessing the connection string. Takes precedence over `dataSourceName`. |
| connection.database | string | `"postgres"` | The database to connect to. |
| connection.host | string | `""` | The hostname of the PostgreSQL server. |
| connection.port | int | `5432` | The port of the PostgreSQL server. |
| connection.sslmode | string | `""` | The SSL mode for the connection (for example `disable`, `require`, `verify-full`). |

### Collectors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| disableCollectors | list | `[]` | Collectors to disable from the default set. |
| enableCollectors | list | `[]` | Collectors to enable on top of the default set. Valid: `explain_plans`, `table_stats`, `index_stats`, `query_details`, `query_samples`, `schema_details`. |

### Filtering

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| excludeCurrentUser | bool | `nil` | Whether to exclude activity from the user Alloy connects as. When unset, the component default (`true`) is used. |
| excludeDatabases | list | `[]` | Databases to exclude, on top of the component defaults. |
| excludeUsers | list | `[]` | Users to exclude, on top of the component defaults. |
| includeDatabases | list | `[]` | Databases to monitor. When empty, all non-excluded databases are monitored. |
| includeUsers | list | `[]` | Users to monitor. When empty, all non-excluded users are monitored. |

### Collector Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| explainPlans.collectInterval | string | `""` | How frequently to collect explain plans. |
| explainPlans.perCollectRatio | float | `nil` | The ratio of queries to collect explain plans for. |
| healthCheck.collectInterval | string | `""` | How frequently to run health checks. |
| logs.enableErrorLogsProcessing | bool | `nil` | Emit per-query error telemetry by pairing error and statement log lines. Requires PostgreSQL logs to be forwarded to the component. |
| queryDetails.collectInterval | string | `""` | How frequently to collect query details. |
| queryDetails.statementsLimit | int | `nil` | The maximum number of recent queries to collect details for. |
| querySamples.collectInterval | string | `""` | How frequently to collect query samples. |
| querySamples.disableQueryRedaction | bool | `nil` | Collect unredacted SQL text, which may include parameters. |
| querySamples.enablePreClassifiedWaitEvents | bool | `nil` | Emit telemetry with pre-classified wait event information. |
| schemaDetails.collectInterval | string | `""` | How frequently to collect schema details. |

### Embedded Exporter

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| exporter.customQueriesConfigPath | string | `""` | Path to a file of custom queries for the exporter. |
| exporter.disableDefaultMetrics | bool | `nil` | Disable the exporter's default metrics. |
| exporter.disableSettingsMetrics | bool | `nil` | Disable the exporter's settings metrics. |
| exporter.enabledCollectors | list | `[]` | Exporter collectors to enable. When empty, the component default (`stat_statements`) is used. |
| exporter.statStatementsLimit | int | `nil` | The maximum number of statements reported by the `stat_statements` collector. |
| exporter.statStatementsQueryLength | int | `nil` | The maximum length of query text reported by the `stat_statements` collector. |

### General Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| name | string | `""` | Name for this PostgreSQL instance. Used as the `instance` label and to name the Alloy components. |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Whether to create a secret to store credentials for this instance. |
| secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| secret.name | string | `""` | The name of the secret to create. |
| secret.namespace | string | `""` | The namespace for the secret. |
