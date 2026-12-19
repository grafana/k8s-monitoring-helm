<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify values.yaml or description.txt and run `make examples`)
-->
# Database Observability: PostgreSQL

This example demonstrates how to gather [Database Observability](https://grafana.com/docs/grafana-cloud/monitor-applications/database-observability/)
data from [PostgreSQL](https://www.postgresql.org/) using the `databaseObservability` feature.

The Alloy `database_observability.postgres` component is generally available and runs its own exporter, so no
`postgresql` service integration and no stability level is needed. The connection details and credentials are
independent of the `postgresql` integration. To also gather exporter metrics and database logs for the same server,
add an `integrations.postgresql` instance.

## Values

<!-- textlint-disable terminology -->
```yaml
---
cluster:
  name: db-o11y-postgresql-test-cluster

destinations:
  prometheus:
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
  postgresql:
    instances:
      - name: test-database
        connection:
          host: test-database-postgresql.postgresql.svc
          database: postgres
          sslmode: disable
          auth:
            usernameKey: postgres-username
            passwordKey: postgres-password
        secret:
          create: false
          name: test-database-postgresql
          namespace: postgresql

collectors:
  alloy-singleton:
    presets: [singleton]
```
<!-- textlint-enable terminology -->
