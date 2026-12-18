<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify values.yaml or description.txt and run `make examples`)
-->
# Database Observability: SQL Server

This example demonstrates how to gather [Database Observability](https://grafana.com/docs/grafana-cloud/monitor-applications/database-observability/)
data from [Microsoft SQL Server](https://www.microsoft.com/sql-server) using the `databaseObservability` feature.

The Alloy `database_observability.sql_server` component is experimental, so the collector sets
`alloy.stabilityLevel: experimental`. The connection details and credentials are independent of the `sqlserver`
service integration. To also gather exporter metrics and logs for the same server, add an `integrations.sqlserver` instance.

## Values

<!-- textlint-disable terminology -->
```yaml
---
cluster:
  name: sqlserver-dbo11y-test-cluster

destinations:
  localPrometheus:
    type: prometheus
    url: http://prometheus-server.prometheus.svc:9090/api/v1/write
  localLoki:
    type: loki
    url: http://loki.loki.svc:3100/loki/api/v1/push
    tenantId: "1"
    auth:
      type: basic
      username: loki
      password: lokipassword

databaseObservability:
  enabled: true
  collector: alloy-singleton
  sqlServer:
    instances:
      - name: test-database
        connection:
          host: sqlserver.sqlserver.svc
          database: integration
          auth:
            usernameKey: username
            passwordKey: password
          params:
            encrypt: "true"
            trustServerCertificate: "true"
        secret:
          create: false
          name: sqlserver-credentials
          namespace: sqlserver
        # The test workload logs in as the same user as the collector, so include that user's queries.
        excludeCurrentUser: false

collectors:
  alloy-singleton:
    presets: [singleton]
    alloy:
      stabilityLevel: experimental
```
<!-- textlint-enable terminology -->
