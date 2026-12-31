# SQL Server

Database Observability for Microsoft SQL Server runs the
[`database_observability.sql_server` Alloy component](https://grafana.com/docs/alloy/latest/reference/components/database_observability/database_observability.sql_server/)
against the database. The component is **experimental**, so the collector that runs it must set
`alloy.stabilityLevel: experimental`.

This is independent of the `sqlserver` service integration: it has its own connection details and credentials.

## Enabling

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

collectors:
  alloy-singleton:
    presets: [singleton]
    alloy:
      stabilityLevel: experimental
```

Run the collector as a single replica, because each instance is observed by one Alloy component.

## Permissions

See the [component documentation](https://grafana.com/docs/alloy/latest/reference/components/database_observability/database_observability.sql_server/)
for the grants each collector requires (for example `VIEW DATABASE STATE`, `VIEW SERVER STATE` and `VIEW DEFINITION`).

## Values

### Cloud Provider

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| cloudProvider.aws.arn | string | `""` | The ARN of the database. |
| cloudProvider.azure.resourceGroup | string | `""` | The Azure resource group. |
| cloudProvider.azure.serverName | string | `""` | The Azure SQL server name, for example `orders-db` for `orders-db.database.windows.net`. |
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
| connection.dataSourceName | string | `""` | The full connection string (`sqlserver://` URL). Takes precedence over `host`, `port`, and `auth`. |
| connection.dataSourceNameFrom | string | `""` | Raw Alloy config for accessing the connection string. Takes precedence over `dataSourceName`. |
| connection.database | string | `""` | The database to connect to. Query details and metrics are read from this database only. |
| connection.host | string | `""` | The hostname of the SQL Server. |
| connection.params.appName | string | `""` | The application name sent to SQL Server. When empty, Alloy uses `grafana:alloy:database_observability`. |
| connection.params.authenticator | string | `""` | The authenticator to use. |
| connection.params.encrypt | string | `""` | Encrypt the connection (`true`/`false`/`disable`). |
| connection.params.extra | object | `{}` | Additional connection string query parameters as key-value pairs. |
| connection.params.hostNameInCertificate | string | `""` | Expected hostname in the server certificate. |
| connection.params.trustServerCertificate | string | `""` | Trust the server certificate (`true`/`false`). |
| connection.port | int | `1433` | The port of the SQL Server. |

### Collectors

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| disableCollectors | list | `[]` | Collectors to disable. |
| enableCollectors | list | `[]` | Collectors to enable. When empty, the component defaults are used (all collectors). Valid: `explain_plans`, `query_details`, `query_metrics`, `query_samples`, `schema_details`, `server_configuration`, `server_metrics`. |
| queryTimeout | string | `""` | The timeout for each SQL statement. When empty, the component default (`10s`) is used. |

### Filtering

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| excludeCurrentUser | bool | `nil` | Whether to exclude SQL run by the Alloy login itself. When unset, the component default (`true`) is used. |
| excludeDatabases | list | `[]` | Databases to exclude. When empty, the component default is used. |
| excludeSchemas | list | `[]` | Schemas to exclude. When empty, the component default is used. |
| excludeUsers | list | `[]` | Users to exclude. When empty, the component default is used. |
| includeDatabases | list | `[]` | Databases to include. When empty, all accessible databases are included. |
| includeSchemas | list | `[]` | Schemas to include. When empty, all schemas are included. |
| includeUsers | list | `[]` | Users to include. When empty, all users are included. |

### Collector Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| explainPlans.collectInterval | string | `""` | How frequently to collect explain plans. |
| healthCheck.collectInterval | string | `""` | How frequently to run health checks. |
| queryDetails.collectInterval | string | `""` | How frequently to collect query details. |
| queryMetrics.collectInterval | string | `""` | How frequently to collect query metrics. |
| queryMetrics.statementsLimit | int | `nil` | The number of statements to track, ranked by recent duration. |
| queryMetrics.statementsLookback | string | `""` | How far back to look for statements. |
| querySamples.collectInterval | string | `""` | How frequently to collect query samples. |
| querySamples.disableQueryRedaction | bool | `nil` | Collect unredacted SQL text, which may include parameters. |
| querySamples.maxSamplesPerCollect | int | `nil` | Maximum samples per collection. `0` means no limit. |
| querySamples.maxSamplesPerQuery | int | `nil` | Maximum samples kept per query. `0` means no limit. |
| querySamples.sampleMinDuration | string | `""` | Minimum duration for a query to be sampled. |
| querySamples.waitEventMinDuration | string | `""` | Minimum duration for a wait event to be recorded. |
| schemaDetails.collectInterval | string | `""` | How frequently to collect schema details. |
| serverConfiguration.collectInterval | string | `""` | How frequently to collect server configuration. |

### General Settings

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| name | string | `""` | Name for this SQL Server instance. Used as the `instance` label and to name the Alloy components. |

### Secret

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| secret.create | bool | `true` | Whether to create a secret to store credentials for this instance. |
| secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| secret.name | string | `""` | The name of the secret to create. |
| secret.namespace | string | `""` | The namespace for the secret. |
