<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify values.yaml or description.txt and run `make examples`)
-->
# Grafana Cloud: Database Observability

This is a feature test rather than a platform variation. It verifies Database Observability for MySQL, PostgreSQL, and
SQL Server against Grafana Cloud. MySQL and PostgreSQL use the service integrations with their built-in Database
Observability. SQL Server uses the `databaseObservability` feature for Database Observability, alongside the `sqlserver`
service integration for exporter metrics and logs. Both ship their metrics and logs to the Grafana Cloud metrics and
logs destinations.

## Values

<!-- textlint-disable terminology -->
```yaml
---
cluster:
  name: database-observability-gc-feature-test

destinations:
  grafana-cloud-metrics:
    type: prometheus
    url: https://prometheus-prod-13-prod-us-east-0.grafana.net/api/prom/push
    remoteWriteProtocol: 2
    auth:
      type: basic
      usernameKey: metricsUser
      passwordKey: grafanaCloudAccessPolicyToken
    secret:
      create: false
      name: grafana-cloud-credentials
  grafana-cloud-logs:
    type: loki
    url: https://logs-prod-006.grafana.net/loki/api/v1/push
    auth:
      type: basic
      usernameKey: logsUser
      passwordKey: grafanaCloudAccessPolicyToken
    secret:
      create: false
      name: grafana-cloud-credentials

integrations:
  # The legacy MySQL and PostgreSQL Database Observability blocks inside the integrations do not support clustering,
  # so the integrations run on a single replica.
  collector: alloy-singleton
  mysql:
    instances:
      - name: test-mysql-db
        exporter:
          collectors:
            perfSchemaEventsStatements:
              enabled: true
          dataSource:
            host: test-mysql-db.mysql.svc
            auth:
              usernameKey: mysql-username
              passwordKey: mysql-root-password
        databaseObservability:
          enabled: true
          allowUpdatePerformanceSchemaSettings: true
          collectors:
            querySamples:
              autoEnableSetupConsumers: true
        secret:
          create: false
          name: test-mysql-db
          namespace: mysql
        logs:
          enabled: true
          labelSelectors:
            app.kubernetes.io/instance: test-mysql-db

  postgresql:
    instances:
      - name: test-pg-db
        exporter:
          dataSource:
            host: test-postgresql-db.postgresql.svc
            database: postgres
            auth:
              usernameKey: postgres-username
              passwordKey: postgres-password
            sslmode: disable
          autoDiscovery:
            enabled: true
          collectors:
            statStatements:
              enabled: true
        databaseObservability:
          enabled: true
        secret:
          create: false
          name: test-postgresql-db
          namespace: postgresql
        logs:
          enabled: true
          labelSelectors:
            app.kubernetes.io/instance: test-pg-db

  sqlserver:
    instances:
      - name: test-sqlserver-db
        exporter:
          dataSource:
            host: sqlserver.sqlserver.svc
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
        logs:
          enabled: true
          labelSelectors:
            app.kubernetes.io/name: sqlserver

databaseObservability:
  enabled: true
  collector: alloy-clustered
  sqlServer:
    instances:
      - name: test-sqlserver-db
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

podLogsViaLoki:
  enabled: true
  collector: alloy-logs

collectors:
  alloy-singleton:
    presets: [singleton]
    alloy:
      stabilityLevel: experimental

  # Several replicas with clustering, so each database instance is collected by exactly one of them.
  alloy-clustered:
    presets: [clustered]
    controller:
      type: deployment
      replicas: 2
    alloy:
      stabilityLevel: experimental

  alloy-logs:
    presets: [filesystem-log-reader, daemonset]
```
<!-- textlint-enable terminology -->
