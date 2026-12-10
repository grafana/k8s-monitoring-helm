<!--
(NOTE: Do not edit README.md directly. It is a generated file!)
(      To make changes, please modify values.yaml or description.txt and run `make examples`)
-->
# Integration: SQL Server

This example demonstrates how to gather metrics and logs from [Microsoft SQL Server](https://www.microsoft.com/sql-server).
It runs the Alloy SQL Server exporter against the server and collects the server's pod logs. It does not enable Database Observability.

## Values

<!-- textlint-disable terminology -->
```yaml
---
cluster:
  name: sqlserver-integration-test-cluster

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

integrations:
  collector: alloy-metrics
  sqlserver:
    instances:
      - name: test-database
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

podLogsViaLoki:
  enabled: true
  collector: alloy-logs

collectors:
  alloy-metrics:
    presets: [clustered, statefulset]
  alloy-logs:
    presets: [filesystem-log-reader, daemonset]
```
<!-- textlint-enable terminology -->
