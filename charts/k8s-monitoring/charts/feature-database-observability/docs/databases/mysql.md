# MySQL

Database Observability for MySQL runs the
[`database_observability.mysql` Alloy component](https://grafana.com/docs/alloy/latest/reference/components/database_observability/database_observability.mysql/)
against the database. The component is generally available, so no collector stability level is required.

This is independent of the `mysql` service integration: it has its own connection details and credentials, and no
separate exporter is deployed. The component runs the exporter itself. To tune it, set the `exporter` values.

## Enabling

```yaml
databaseObservability:
  enabled: true
  mysql:
    instances:
      - name: orders-db
        connection:
          host: orders-db.default.svc
                    auth:
            username: db-o11y
            password: my-password

collectors:
  alloy-singleton:
    presets: [singleton]
```

Run the collector as a single replica, because each instance is observed by one Alloy component.

## Permissions

The database user needs the grants and `performance_schema` settings described in the
[Database Observability setup guide](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/database-observability/set-up/mysql/).

## Values

### Filtering

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| allowUpdatePerformanceSchemaSettings | bool | `nil` | Whether to allow the component to update `performance_schema` settings. Required by the `autoEnableSetupConsumers` and `autoUpdateSetupActors` settings. When unset, the component default (`false`) is used. |
| excludeSchemas | list | `[]` | Schemas to exclude, on top of the component defaults. |
| includeSchemas | list | `[]` | Schemas to monitor. When empty, all non-excluded schemas are monitored. |

### Cloud Provider

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cloudProvider.aws.arn | string | `""` | The ARN of the database. |
| cloudProvider.azure.resourceGroup | string | `""` | The Azure resource group. |
| cloudProvider.azure.serverName | string | `""` | The database server name, for example `orders-db` for `orders-db.mysql.database.azure.com`. |
| cloudProvider.azure.subscriptionId | string | `""` | The Azure subscription ID. |
| cloudProvider.gcp.connectionName | string | `""` | The Cloud SQL instance connection name, in the format `project:region:instance`. |

### Connection

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| connection.allowFallbackToPlaintext | bool | `false` | Allow falling back to an unencrypted connection when the server does not support TLS. |
| connection.auth.password | string | `""` | The password to use for the connection. |
| connection.auth.passwordFrom | string | `""` | Raw Alloy config for accessing the password. |
| connection.auth.passwordKey | string | `"password"` | The key for storing the password in the secret. |
| connection.auth.username | string | `""` | The username to use for the connection. |
| connection.auth.usernameFrom | string | `""` | Raw Alloy config for accessing the username. |
| connection.auth.usernameKey | string | `"username"` | The key for storing the username in the secret. |
| connection.dataSourceName | string | `""` | The full data source name (`user:password@tcp(host:3306)/`). Takes precedence over `host`, `port`, and `auth`. |
| connection.dataSourceNameFrom | string | `""` | Raw Alloy config for accessing the data source name. Takes precedence over `dataSourceName`. |
| connection.host | string | `""` | The hostname of the MySQL server. |
| connection.port | int | `3306` | The port of the MySQL server. |
| connection.protocol | string | `"tcp"` | The network protocol used to connect. |
| connection.tls | string | `""` | The TLS setting for the connection (for example `true`, `skip-verify`, or `preferred`). |

### Collectors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| disableCollectors | list | `[]` | Collectors to disable from the default set. |
| enableCollectors | list | `[]` | Collectors to enable on top of the default set. Valid: `explain_plans`, `locks`, `query_details`, `query_samples`, `schema_details`, `setup_actors`, `setup_consumers`. |

### Collector Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| explainPlans.collectInterval | string | `""` | How frequently to collect explain plans. |
| explainPlans.initialLookback | string | `""` | How far back to look for explain plan queries on the first collection. |
| explainPlans.perCollectRatio | float | `nil` | The ratio of explain plan queries to collect per collect interval. |
| healthCheck.collectInterval | string | `""` | How frequently to run health checks. |
| locks.collectInterval | string | `""` | How frequently to collect locks. |
| locks.threshold | string | `""` | Locks that exceed this duration are logged. |
| queryDetails.collectInterval | string | `""` | How frequently to collect query details. |
| queryDetails.statementsLimit | int | `nil` | The maximum number of recent queries to collect details for. |
| querySamples.autoEnableSetupConsumers | bool | `nil` | Automatically enable the needed `performance_schema.setup_consumers`. Requires `allowUpdatePerformanceSchemaSettings`. |
| querySamples.collectInterval | string | `""` | How frequently to collect query samples. |
| querySamples.disableQueryRedaction | bool | `nil` | Collect unredacted SQL text, which may include parameters. |
| querySamples.enablePreClassifiedWaitEvents | bool | `nil` | Emit telemetry with pre-classified wait event information. |
| querySamples.sampleMinDuration | string | `""` | Minimum duration for a query to be sampled. |
| querySamples.setupConsumersCheckInterval | string | `""` | How frequently to check that `setup_consumers` are enabled. |
| querySamples.waitEventMinDuration | string | `""` | Minimum duration for a wait event to be recorded. |
| schemaDetails.collectInterval | string | `""` | How frequently to collect schema details. |
| setupActors.autoUpdateSetupActors | bool | `nil` | Automatically update `performance_schema.setup_actors`. Requires `allowUpdatePerformanceSchemaSettings`. |
| setupActors.collectInterval | string | `""` | How frequently to check that `setup_actors` are configured correctly. |
| setupConsumers.collectInterval | string | `""` | How frequently to collect `performance_schema.setup_consumers`. |

### Embedded Exporter

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| exporter.disableCollectors | list | `[]` | Exporter collectors to disable from the default set. |
| exporter.enableCollectors | list | `[]` | Exporter collectors to enable on top of the default set. |
| exporter.eventsStatementsLimit | int | `nil` | The maximum number of statements reported by the `perf_schema.eventsstatements` collector. |
| exporter.setCollectors | list | `[]` | Exporter collectors that replace the default set. |

### General Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| name | string | `""` | Name for this MySQL instance. Used as the `instance` label and to name the Alloy components. |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Whether to create a secret to store credentials for this instance. |
| secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| secret.name | string | `""` | The name of the secret to create. |
| secret.namespace | string | `""` | The namespace for the secret. |
