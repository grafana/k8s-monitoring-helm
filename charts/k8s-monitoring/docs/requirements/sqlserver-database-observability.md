# Requirements: SQL Server integration and standalone Database Observability

Covers SQL Server, Postgres and MySQL.

Status: IN PROGRESS. Plan steps 1-4 complete (SQL Server, PostgreSQL, MySQL, overlap validator, reworked old examples); steps 5-7 and Q10 remain.
Branch: `petewall/mssql-decoupled-dbo11y` (from `main`)
Supersedes (does not replace yet): PR #3202 `petewall/mssql-integration`

## 1. Background

PR #3202 adds a `mssql` integration that bundles two things into one instance:

1.  `prometheus.exporter.mssql` + `prometheus.scrape` + pod-log processing (a classic exporter integration).
2.  `database_observability.sql_server`, enabled with `databaseObservability.enabled`, which requires the exporter,
   consumes `prometheus.exporter.mssql.<name>.targets`, and reuses the exporter's connection string.

The Database Observability (DBO11y) team (Cristian Greco) has asked that these be decoupled:

-   Customers should think of them as two separate features and configure them separately.
-   The direction of travel is that the `database_observability.*` components no longer need a user-configured
    Prometheus exporter. SQL Server is already there (no exporter at all). MySQL and Postgres will follow, with the
    exporter spun up inside the component, configured through an optional `prometheus_exporter {}` block.

Reference Alloy configs supplied (grafana/kube-manifests, `ConfigMap-alloy.yaml`):

-   Minimal SQL Server: `database_observability.sql_server` with only `data_source_name` and `forward_to`
    (plus an optional `cloud_provider` block). No `targets`, no exporter component.
-   Postgres (kube-manifests L1752-1779): `database_observability.postgres` with `cloud_provider {}`,
    `logs { enable_error_logs_processing }`, an optional embedded `prometheus_exporter { stat_statements { limit },
    enabled_collectors }`, `query_details { statements_limit }`, `query_samples { collect_interval,
    disable_query_redaction, enable_pre_classified_wait_events }`, `enable_collectors`, `exclude_databases`. No
    `targets`, no separate exporter component. Cristian: `prometheus_exporter` should be absent unless the user needs
    to tune the exporter.
-   MySQL: no reference config has been provided yet (see Q6).

## 2. Goals

-   G1. A user can monitor SQL Server with exporter metrics and pod logs **without** any DBO11y component.
-   G2. A user can enable SQL Server DBO11y, through its own feature, **without** configuring or deploying `prometheus.exporter.mssql`.
-   G3. The two are configured in separate places in `values.yaml`, with separate connection details, and neither
    references or requires the other. Using both on the same server is allowed and is two separate configs.
-   G4. The generated Alloy for DBO11y matches the shape of the minimal SQL Server config above.
-   G5. The new feature covers SQL Server, PostgreSQL and MySQL, each configured as its own instance list with the same
    conventions (connection, secrets, collector, labels).
-   G6. The existing `integrations.mysql` and `integrations.postgresql` integrations, including their current
    `databaseObservability` blocks, are left in place and keep working unchanged.

## 3. Non-goals

-   Removing or changing the existing `databaseObservability` blocks on the `mysql` and `postgresql` integrations, and
    deprecating them. Both paths coexist; deprecation is a later decision (Q1).
-   Adding engines other than SQL Server, PostgreSQL and MySQL.
-   Anything from PR #3202 that exists only to couple the two (exporter `targets` into DBO11y, the `databaseObservability`
    requires-exporter validation, and job label switching to `integrations/db-o11y` when DBO11y is on).

## 4. Requirements

### 4.1 SQL Server integration (exporter + logs only)

-   R1. New integration type `sqlserver` under `integrations`, following the existing integration layout
    (`integrations/sqlserver-values.yaml`, `_integration_sqlserver*.tpl`, secret template, schema-mod definition, docs
    template, generated README, unit tests, example, and an entry in `integration-list.json` / `AGENTS.md`).
-   R2. Values: `name`, `collector`, `jobLabel` (default `integration/sqlserver`), `metrics.*` (scrape, cache, tuning,
    `extraMetricProcessingRules`), `logs.*` (namespaces, `labelSelectors`), `exporter.*` (connection via
    `dataSourceName` / `dataSourceNameFrom` / `dataSource.{host,port,database,auth,params}`, pool and timeout
    settings, `queryConfig`), and `secret.*`. These come from #3202 minus all `databaseObservability` values.
-   R3. Validation: metrics enabled requires exporter connection details; logs enabled requires `labelSelectors`.
    No DBO11y validations.
-   R4. Credentials follow the repo's secret conventions (`create`/`embed`/`name`/`namespace`,
    `usernameKey`/`usernameFrom`, `passwordKey`/`passwordFrom`).
-   R5. Generated Alloy contains no `database_observability.*` component and no DBO11y `loki.relabel` /
    `discovery.relabel`.

### 4.2 SQL Server Database Observability (new `feature-database-observability`)

-   R6. A new feature subchart, `charts/feature-database-observability`, with top-level values key
    `databaseObservability`, fully independent of `integrations.sqlserver` and the `integrations` feature. Reasons: DBO11y is
    not an integration of a service, it spans engines (SQL Server, Postgres, MySQL), and it should get its own collector
    assignment, validation and docs like other features. Proposed shape (final names are open question Q2):

    ```yaml
    databaseObservability:
      enabled: true
      collector: alloy-singleton
      sqlServer:
        instances:
          - name: orders-db
            dataSource:            # own connection details, own credentials
              host: mssql.default.svc
              port: 1433
              database: books_store
              auth: { username: dbo11y, password: ... }
              params: { encrypt: disable, trustServerCertificate: "true" }
            cloudProvider: { aws: { arn: ... } }
            collectors: { ... }    # explainPlans, queryDetails, queryMetrics, querySamples, schemaDetails
      postgres:
        instances: []            # same conventions; optional `exporter:` block maps to prometheus_exporter {}
      mysql:
        instances: []
    ```

-   R7. Connection settings are the DBO11y feature's own (`dataSourceName`, `dataSourceNameFrom`, or `dataSource`
    pieces, plus secret handling per R4). They never read from `integrations.sqlserver`. DBO11y typically needs a
    different, more-privileged login than the exporter.
-   R8a. Postgres and MySQL instances generate `database_observability.postgres` / `database_observability.mysql` using
    the embedded-exporter style: the exporter is configured only through an optional `exporter` values block that
    renders `prometheus_exporter {}`; no `prometheus.exporter.*` component and no `targets` wiring. Postgres also
    supports `logs.enableErrorLogsProcessing`. Exact argument sets come from the component docs (step 3).
-   R8. For SQL Server, generated Alloy is `database_observability.sql_server "<name>"` with `data_source_name`, optional
    `cloud_provider {}`, per-collector blocks / `enable_collectors` / `disable_collectors`, exclusion lists
    (`exclude_schemas`, `exclude_databases`, `exclude_users`, `exclude_current_user`), `query_timeout`, and
    `forward_to`. No `targets = prometheus.exporter.mssql...` argument.
-   R9. Labels, following Cristian's kube-manifests configs: the `loki.relabel` for logs sets `dsn` (from the
    component's `instance` label), `instance` (= `name`), and user-supplied static `labels`, and does **not** set `job`
    (the component sets it for logs). The `discovery.relabel` for metrics additionally sets `job` to
    `integrations/db-o11y` (configurable via `jobLabel`, applies to metrics only). Reserved-label validation stays for
    `job`, `instance`, `dsn`. Verify the log `job` behavior in the live test (#3202 set it explicitly on logs).
-   R9a. Stability levels: no new validator and no auto-setting. The chart already has
    `collectors.validate.stabilityLevel` (`templates/collectors/_collector_validations.tpl`, called from
    `templates/alloy-config.yaml`). It scans each collector's rendered config for components listed in
    `collectors/alloy-experimental.yaml` / `alloy-public-preview.yaml` and fails with the exact `stabilityLevel` to set.
    `database_observability.sql_server` is already in the experimental list, so enabling SQL Server instances on a
    collector below `experimental` fails automatically. Work items: add `database_observability.postgres` / `.mysql` to
    the lists only if the pinned Alloy marks them non-GA (docs are silent, verify against Alloy source); add unit tests
    for fail (GA collector) and pass (experimental); examples and test values set `alloy.stabilityLevel: experimental`
    on the DBO11y collector, as `tests/platform/grafana-cloud/database-observability` already does.
-   R10. Output: logs go to log destinations; the component's exported `targets` go through `discovery.relabel` to a
    `prometheus.scrape` and on to metric destinations (Q4 resolved).
-   R11. Collector assignment: the feature is assigned to a collector like other features and gets the
    `collectorIsAssigned` validation so it cannot be silently dropped. It defaults to a single-replica collector (the
    `alloy-singleton` in the existing DB O11y examples) so queries are not duplicated across replicas.
-   R12. The feature follows `docs/Structure.md` and `docs/create-a-new-feature/`: `feature.databaseObservability.module`,
    notes templates, `values.yaml`, schema, README, entries in `docs/Features.md` and `AGENTS.md`, and parent-chart
    wiring (values key mapping, destinations, collector selection). It must coexist with the existing
    `integrations.{mysql,postgresql}.instances[].databaseObservability` blocks, and the docs should say which to use.

### 4.3 Cross-cutting

-   R12a. Best-effort overlap validator (DECIDED, Q7). A validation template in the new feature fails the render when the
    same database is configured for DBO11y in both `integrations.{mysql,postgresql}.instances[]` (with
    `databaseObservability.enabled: true`) and `databaseObservability.{mysql,postgres}.instances[]`.
    -   Match key: normalized `host` + `port` (default port when unset), plus `database` for Postgres when both sides set it.
    -   Only structured `dataSource` fields are compared. If either side uses a raw `dataSourceName` or a `*From`
        reference, the check is skipped for that pair (it cannot be parsed reliably), and the docs say so.
    -   The error names both config paths and tells the user to keep one of them.
    -   The same address and port repeated within the new feature's own instance lists for the same engine is flagged the same way.
    -   Unit tests cover: match (fail), different address or port (pass), different Postgres database (pass), raw DSN
        (skipped), integration DBO11y turned off (pass).
-   R12b. Empty-feature validator (DECIDED, Q9). If `databaseObservability.enabled` is true and no engine has any instance
    (`sqlServer`, `postgres`, `mysql` all empty), fail the render with a message that prompts the user to define a database,
    including a minimal example for each engine. Unit tests cover fail (no instances) and pass (one instance).
-   R13. JSON schema, `values.yaml`, helm-docs README, integration docs (SQL Server), feature docs, and `AGENTS.md` are updated.
-   R14. Tests: helm-unittest for each piece (exporter-only, DBO11y-only, both together, secret variants, validation
    errors), plus snapshots. Regenerate with the current local Helm; `make examples` outputs are hand-regenerated per the
    known local docker schema limitation.
-   R15. Examples under `docs/examples/features/`: one for SQL Server exporter + logs, one for SQL Server DBO11y alone,
    and optionally one running both. Each with `values.yaml`, generated Alloy, README. A `test/` plan for at least the
    DBO11y-only example against a real SQL Server.
-   R15a. The existing examples `docs/examples/features/database-observability/{mysql,postgresql}` (and their integration
    tests) date from when the integration and DBO11y were coupled: they enable `integrations.<engine>.databaseObservability`.
    This change unrolls that coupling, so these examples are reworked to use the new `databaseObservability` feature
    (plus a plain exporter integration where metrics are wanted). Whether the integrations' own `databaseObservability`
    blocks are deprecated or removed is still open (see section 9).
-   R16. CHANGELOG entry under `## Unreleased`. No chart version bump.
-   R17. Commits carry an `Assisted-by:` trailer. PR description is written by the author, not generated.

## 5. Proposed plan

1.  **Branch** (DONE): `petewall/mssql-decoupled-dbo11y` from `main`. #3202 stays open and untouched.
2.  **Port exporter-only SQL Server** from #3202 (DONE): values, templates, secret, schema, docs, tests, with every
    DBO11y bit removed (R1-R5). Schema, README and snapshots regenerated. feature-integrations: 153 tests pass;
    parent chart: 445 tests pass; `helm lint` clean; `make build` is a no-op. The MSSQL doc does not yet point to the
    new feature (added in step 6, once it exists).
3.  **Verify the DBO11y component contract** (DONE, see section 8) against Alloy docs / Cristian's examples: arguments, whether `targets`
    is exported and needs scraping, `cloud_provider`, collector blocks, required SQL Server grants. Resolve Q4.
4.  **Add `feature-database-observability`** (DONE for SQL Server, PostgreSQL and MySQL: parent wiring, the empty-feature
    validator R12b, stability tests R9a, the best-effort overlap validator R12a, unique instance names across engines, and
    examples with live integration tests. The old `database-observability/{mysql,postgresql}` examples were reworked to
    use the new feature, R15a). Each engine has its own values, templates, secret handling, schema and tests (R6-R12).
5.  **Tests and examples** (R14, R15), including a live test against SQL Server.
6.  **Docs, AGENTS.md, CHANGELOG** (R13, R16).
7.  Open the PR with a description written by Pete. Ask Cristian to review the DBO11y feature specifically.

## 6. Decisions

-   D1 (Q1). The new feature includes SQL Server, PostgreSQL and MySQL. Existing integration `databaseObservability` blocks stay.
-   D2 (Q2). Shape as proposed: feature `feature-database-observability`, values key `databaseObservability`, per-engine
    `instances` lists, behaving like `integrations` (and like `hostMetrics`): enabling it with no instances configured does nothing useful.
-   D3 (Q3). DBO11y connection details and credentials are fully independent of the integrations.
-   D4 (Q4). Components export `targets`; the feature scrapes them (see R10).
-   D5 (Q5). Metrics `job` defaults to `integrations/db-o11y`; logs do not override `job` (see R9).
-   D6 (Q7). Overlap validator fails the render (see R12a).
-   D7 (Q8). One Alloy component per chart instance.
-   D9 (Q9). Enabling the feature with no instances fails validation with a prompt to define a database (see R12b).
-   D8. Stability levels are validated by the existing collector validator, never auto-set (see R9a).

## 7. To explore later

-   E1. Advantages and drawbacks of one component per instance (current choice, D7) versus repeatable `database_instance {}` blocks
    (one component, many databases, metrics at `/db/<label>/metrics`; mutually exclusive with top-level
    `data_source_name`, `targets`, `cloud_provider`). Revisit before MySQL/Postgres land.

## 8. Verified facts (Alloy v1.22.0)

This is the version bundled by chart 4.6.3 via alloy-operator 0.10.0 and Alloy chart 1.16.0.

-   F1 (Q6a). All three components exist in Alloy v1.22.0: `database_observability.{sql_server,postgres,mysql}`.
-   F2 (Q6c). Stability at v1.22.0 (component source and docs agree): `sql_server` is **experimental**; `postgres` and
    `mysql` are **generally available**. So `collectors/alloy-experimental.yaml` already needs no change, and Postgres/MySQL
    instances need no stability level. Only SQL Server instances require `alloy.stabilityLevel: experimental` (R9a).
-   F3 (Q6b). `prometheus_exporter` (Postgres and MySQL only) reuses the standalone exporter's arguments. The data source is
    inherited from the parent block.
    -   Postgres: `enabled_collectors`, `disable_default_metrics`, `disable_settings_metrics`,
        `custom_queries_config_path`, `autodiscovery {enabled, database_allowlist, database_denylist}`,
        `stat_statements {limit (100), query_length (120), include_query, exclude_databases, exclude_users}`. Only
        `stat_statements` is enabled by default. The docs discourage setting the nested database/user filter lists; use the
        component's top-level `exclude_databases`, `include_databases`, `exclude_users` instead.
    -   MySQL: `enable_collectors`, `disable_collectors`, `set_collectors`, `lock_wait_timeout`,
        `enable_lock_wait_timeout`, `log_slow_filter`, plus per-collector blocks (`perf_schema.eventsstatements`
        {limit, text_limit, time_limit, exclude_schemas}, `info_schema.processlist`, `info_schema.tables`, `heartbeat`,
        `mysql.user`, ...). Default embedded collectors: `perf_schema.eventsstatements`, `global_status`,
        `global_variables`, `slave_status`, with `limit` 100 and `text_limit` 0 (differs from the standalone exporter).
-   F4. For Postgres and MySQL in the single-DSN form, `prometheus_exporter` and `targets` are mutually exclusive
    (component validation). The new feature never sets `targets`, so this only matters if a user supplies an external exporter
    later. `targets` and `database_instance` blocks are also mutually exclusive.
-   F5. The values `exporter:` block for Postgres/MySQL should expose the commonly tuned subset first (Postgres:
    `statStatements.limit`, `enabledCollectors`; MySQL: `enableCollectors`/`disableCollectors`/`setCollectors`,
    `eventsStatements.limit`) and an escape hatch for the rest. Exact surface is a design choice for implementation.
-   F6. Verified live (SQL Server 2022 in kind, Alloy v1.22.0): the component sets `job="integrations/db-o11y"` on its own logs, along
    with `engine`, `op`, `server_id` and `dsn`, so the chart's `loki.relabel` does not need to set `job` (R9).

## 9. Remaining open items

-   Q10. D1 says the integrations' `databaseObservability` blocks stay. Since the coupling is being unrolled, should they be
    deprecated (kept, with a notice and the overlap validator R12a) or removed in this change or a later one?

-   None blocking. Design details left to implementation: the exact `exporter:` values surface (F5). The log `job` behavior is now verified (F6).

-   D2. Naming (decided): the integration is `sqlserver` (lowercase like `mysql` and `postgresql`), the feature values key is `sqlServer`, files and directories use `sqlserver`, and prose says "SQL Server". The feature's PostgreSQL key is `postgresql`, not `postgres`. Alloy component names (`database_observability.sql_server`, `prometheus.exporter.mssql`) are unchanged.
