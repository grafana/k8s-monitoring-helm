<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify values.yaml or description.txt and run `make examples`)
-->
# Database Observability: MySQL

This example demonstrates how to gather [Database Observability](https://grafana.com/docs/grafana-cloud/monitor-applications/database-observability/)
data from [MySQL](https://www.mysql.com/) using the `databaseObservability` feature.

The Alloy `database_observability.mysql` component is generally available and runs its own exporter, so no `mysql`
service integration and no stability level is needed. The connection details and credentials are independent of the
`mysql` integration. To also gather exporter metrics and database logs for the same server, add an `integrations.mysql`
instance.

## Values

<!-- textlint-disable terminology -->
```yaml
---
cluster:
  name: db-o11y-mysql-test

destinations:
  prometheus:
    type: prometheus
    url: http://prometheus-server.prometheus.svc:9090/api/v1/write
  loki:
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
  mysql:
    instances:
      - name: test-db
        connection:
          host: test-database-mysql.mysql.svc
          auth:
            usernameKey: mysql-username
            passwordKey: mysql-root-password
        secret:
          create: false
          name: test-database-mysql
          namespace: mysql
        # The test user may change performance_schema, so let the component enable the
        # setup_consumers that query and sample activity need.
        allowUpdatePerformanceSchemaSettings: true
        querySamples:
          autoEnableSetupConsumers: true

collectors:
  alloy-singleton:
    presets: [singleton]
```
<!-- textlint-enable terminology -->
