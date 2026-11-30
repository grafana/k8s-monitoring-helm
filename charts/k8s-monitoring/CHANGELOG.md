# Changelog

## 3.8.14

*   Fix the incorrect `job` label on nodeLogs journal logs by re-asserting it in the `loki.process` static labels stage, working around an Alloy `loki.source.journal` regression that ignores the explicitly-set `job` label. Backport of #3019. (@petewall)
*   Use `sys.env()` instead of the deprecated `env()` for the service graph collector's `collector_id` label, so `alloy validate` accepts the config. Backport of #3223. (#3222) (@nobbs)
*   Fix the OTLP destination rendering an invalid Alloy config when `processors.batch.enabled` is `false`. Backport of #3221. (#3220) (@nobbs)
*   Fix the memory limiter processor for OTLP destinations and Application Observability failing to load when enabled without a `limit`. It now defaults to `limitPercentage: 80` and `spikeLimitPercentage: 20`, a fixed `limit` takes precedence when set, and the chart fails with guidance if neither is valid. Backport of #3234. (@TylerHelmuth)
*   Add dimensions to the span events piece of spanmetrics in the Application Observability feature, fixing a crash when span events are enabled. Backport of #3233. (#3233) (@petewall)
*   Fix the collector `extraService` ignoring `service.externalTrafficPolicy`, `service.trafficDistribution`, and `alloy.extraPorts[].nodePort`. Backport of #3125. (#3125) (@at-blacknight)
*   Fix `k8s_cluster_name` label values being joined with `;` on Beyla metrics sent through OTLP destinations, by dropping the flat per-series copy when it equals the `k8s.cluster.name` set by the chart. Backport of #3095. (@mbaykara)
*   Add the missing `loki_canary_*` metrics to the Loki integration default allow list. Backport of #3081. (#3080) (@julian-waibel)
*   Convert the `span.metrics.skip` resource attribute from a string to a boolean in OTLP destinations, so injected SDK values (`"true"`/`"false"`) are honored. Backport of #3147. (@petewall)
*   Update Alloy Operator to 0.9.4, Beyla to 1.16.21, kube-state-metrics to 9.1.0, Node Exporter to 6.0.0, Windows Exporter to 0.14.0, OpenCost to 2.5.35, and Prometheus Operator CRDs to 33.0.2. (@petewall)
*   Remove Node Exporter's `defaultArgs` (added in Node Exporter chart 6.0.0) and disable its `prometheusScrape` annotation, preserving existing behavior. Without this, `--collector.filesystem.fs-types-exclude` was passed twice and the Node Exporter pods failed to start. (@petewall)

## 3.8.13

*   Fix the alloy-singleton `self-reporting-metric.prom` file missing its trailing newline, which caused Alloy's textfile collector to fail parsing it (`unexpected end of input stream`). Backport of #2486. (#2930) (@petewall)
*   Fix control-plane (Kube Proxy, Kube Controller Manager, Kube Scheduler) and etcd integration scraping on IPv6/dual-stack clusters by using bracket notation for IPv6 pod addresses. (#2999) (@petewall)
*   Update Alloy Operator to 0.7.1, Beyla to 1.16.11, kube-state-metrics to 8.4.2, Prometheus Operator CRDs to 32.0.0, OpenCost to 2.5.30, and Node Exporter to 4.56.3 (@petewall)

## 3.8.12

*   Fix chart schemas where the only valid type was `null`. (#2926) (@petewall)
*   Update Alloy Operator to 0.6.2, kube-state-metrics to 8.0.0, Prometheus Operator CRDs to 31.0.0, OpenCost to 2.5.28, and Windows Exporter to 0.12.8 (@petewall)

## 3.8.11

*   Add the ability to set the resolver and timeout for `processors.serviceGraphMetrics` in OTLP destinations, choosing how the load balancing exporter routes traces to the service graph Alloy instances. (@petewall)
*   Add missing extra metric processing rules for Istio metrics integration (@1azunna)
*   Add `openTelemetryConversion.keepIdentifyingResourceAttributes` option to Prometheus destinations to optionally preserve `service.name`, `service.namespace`, and `service.instance.id` as labels on `target_info` during OTLP to Prometheus conversion. (#2723) (@jereenv)
*   Update Alloy Operator to 0.6.1, Beyla to 1.16.10, kube-state-metrics to 7.8.1, Node Exporter to 4.56.1, OpenCost to 2.5.26, Prometheus Operator CRDs to 30.0.1 (@petewall)

## 3.8.10

*   Fix the deployment notes printing an empty "It will:" section when no local features are enabled (e.g. when only using remote configuration or only deploying telemetry services) (#2711) (@petewall)
*   Fix the OTLP destination `timeout` setting rendering `timeout` at the top level of the `otelcol.exporter.otlp`/`otelcol.exporter.otlphttp` component instead of inside the `client` block. Alloy 1.16.3+ rejects the misplaced attribute (`unrecognized attribute name "timeout"`), causing the collector to fail to start. (#2710) (@petewall)
*   Bump Alloy Operator to 0.5.10, Beyla to 1.16.8, kube-state-metrics to 7.5.1, and OpenCost to 2.5.23 (@petewall)
*   Fix OpenCost failing to deploy with `duplicate entries for key [name="CONFIG_PATH"]` when `customPricing` is enabled. The GKE GCP-provider workaround no longer sets `CONFIG_PATH` via `extraEnv` (which collided with the `CONFIG_PATH` the OpenCost chart sets for custom pricing); instead it mounts a writable `emptyDir` at OpenCost's default config path (`/var/configs`). (#2692) (@petewall)

## 3.8.9

*   Bump Alloy Operator to 0.5.8, OpenCost to 2.5.22, Windows Exporter to 0.12.7 (@petewall)
*   Add `timeout` setting on the OTLP destination (@petewall)
*   Fail rendering with a clear error when `profiling.enabled: true` is set but none of `profiling.ebpf.enabled`, `profiling.java.enabled`, or `profiling.pprof.enabled` are enabled, instead of silently producing a profiling feature that collects no data (#2620) (@petewall)
*   Add support for the write-ahead log (WAL) setting on the Loki destination (@nooboo)
*   Fix `spanMetrics.excludeDimensions` rendering: list values are now properly quoted as strings instead of unquoted bareword identifiers, which caused Alloy to fail to parse the rendered config. (#2596) (@savannahostrowski)
*   Automatically prepend the `PrometheusProto` scrape protocol to `global.scrapeProtocols` when `global.scrapeNativeHistograms` is enabled, so native histograms are actually negotiated and collected. (@petewall)
*   Remove the unsupported `scrape_protocols` attribute from the Prometheus Operator Objects feature (PodMonitors, Probes, ScrapeConfigs, ServiceMonitors), which is not accepted by the `prometheus.operator.*` components. (@petewall)

## 3.8.8

*   Fix the pre-delete and post-install Alloy-finalizer hook templates failing to render when `alloy-operator.waitForAlloyRemoval.securityContext` is set to `null` (#2569) (@petewall)
*   Set Prometheus destination cluster labels via `external_labels` instead of `write_relabel_config` blocks, matching the Loki destination pattern (@petewall)
*   Fix Loki, Mimir, and Grafana integrations spamming `failed to decode logfmt` errors for non-logfmt components like the Loki/Mimir gateway (nginx) and canary, by gating the logfmt parser on lines that look like logfmt (#1726) (@petewall)
*   Set `appProtocol` on the OTLP, Zipkin, and Jaeger HTTP/gRPC ports registered by the Application Observability feature, and pass `appProtocol` from `collectors.<name>.alloy.extraPorts` through to the optional receiver Service, so Istio sidecars reliably pick the right L7 filter instead of falling back to protocol sniffing (@petewall)
*   Change Alloy collector `labels` and `annotations` defaults from arrays to maps, and accept either type in the schema for backwards compatibility (@petewall)
*   Update Alloy Operator, Beyla, KSM, OpenCost, Node Exporter, and Prom Operator CRDs (@petewall)

## 3.8.7

*   Warn in NOTES.txt when installing into an Istio-enabled namespace with Alloy clustering using the default "http" port name, which breaks clustering peer discovery and causes duplicate metrics (@petewall)
*   PostgreSQL: Add `statementsLimit` option to the Database Observability `queryDetails` collector (@petewall)
*   Fix pre-delete hook failing when the finalizer is not present (@petewall)
*   Remove extra `/var/configs` volume mount from OpenCost (@petewall)

## 3.8.6

*   Update Alloy Operator, Beyla, Node Exporter, Windows Exporter, OpenCost, kube-state-metrics, and Prometheus Operator CRDs. (@petewall)

## 3.8.5

*   Update Beyla, Node Exporter, OpenCost, and Prometheus Operator CRDs. (@petewall)
*   Fix Application Observability failing to start when only traces are enabled and metrics are disabled. (@petewall)

## 3.8.4

*   Update Alloy Operator to 1.5.2 (@petewall)
*   Update options for secretFilters in Pod logs features to match changes in Alloy (@petewall)
*   Fix `tls_config` block name to `tls` in `otelcol.auth.oauth2` for OTLP destinations (@petewall)

## 3.8.3

*   Disable the OpenCost MCP server (@petewall)
*   Update Alloy Operator to 1.5.1 (@petewall)
*   PostgreSQL: stat_statements exclude_databases/exclude_users/limit options (@cristiangreco)
*   Add more settings for profiling features (@petewall)

## 3.8.2

*   Find Pod logs for static pods using the config.mirror annotation (@sebastian-de)
*   Add label selectors plus a completed Job filter to the Istio integration sidecar scraper and wire namespace/label selectors for Istiod discovery (@petewall)
*   Fix cAdvisor `includeNamespaces` filter dropping non-namespaced metrics like `machine_*` (@petewall)
*   Update Beyla auto-instrumentation config to use `instrument`/`exclude_instrument`, replacing the deprecated `services`/`exclude_services` (@petewall)
*   Update Beyla to 1.13.0 (@petewall)
*   MySQL: Add perf_schema.eventsstatements collector options (@cristiangreco)
*   Fix: preserve user extraEnv in service graph collector (@rafix)
*   Updated Node Exporter, OpenCost, and Alloy Operator (@petewall)
*   Add TLS configuration support for OAuth2 token endpoints across all destinations (@petewall)
*   Update database_observability setup for Alloy 1.13.x features (@cristiangreco)

## 3.8.1

*   Add an option to set the semantic convention version for Application Observability span names (@petewall)
*   Fix Java profiling so annotation targeting no longer scrapes unannotated pods (@petewall)
*   Fix PSQL integration includeQuery config camel_case (@Dissonant-Tech)

## 3.8.0

*   Add the ability to enrich metrics with pod or namespace labels (@petewall)
*   Set CRI as default logs processor if runtime is unset (@aleksanderaleksic)
*   Add the ability to set protobufMessage and a shortcut for the remote_write protocol (@petewall)
*   Automatically set required environment variables when enabling remote config (@petewall)
*   Add a feature for gathering logs using PodLogs objects (@petewall)
*   Update Windows Exporter to 0.12.3 (@petewall)
*   Update Beyla to 1.11.0 (@petewall)
*   Update Prometheus Operator Object CRDs to 26.0.1 (@petewall)

## 3.7.5

*   Add Configuration to specify the `overrides` Section of the Span Logs Connector Component for the Application Observability Chart (@SeamusGrafana)
*   Update Alloy Operator to 0.4.1 (@petewall)

## 3.7.4

*   Improve OTLP destination protocol validation (@petewall)
*   Update Prometheus Operator Object CRDs (@petewall)
*   Fix Indentation Issues for Beyla Relabel (@SeamusGrafana)
*   Add erofs to node-exporter filesystem exclusions (@tyuchx)

## 3.7.3

*   Update Node Exporter (@petewall)
*   Make the loki.process CRI stage maxPartialLines configurable (@ptodev)
*   Add eBPF sample rate for profiling (@jo030225)
*   Add the ability to skip cluster metrics ServiceMonitor checks (@petewall)

## 3.7.2

*   Update Node Exporter and Alloy Operator (@petewall)
*   Add cloudProvider configuration support to MySQL and Postgresql databaseObservability (@matthewnolf)

## 3.7.1

*   Update Node Exporter and kube-state-metrics (@petewall)
*   Fix MySQL and PostgreSQL integrations for missing log destinations and secrets. (@petewall)

## 3.7.0

*   Deploy beyla-k8s-cache with 1 replica by default in auto-instrumentation feature chart (@skl)
*   Update Alloy Operator and Beyla (@petewall)
*   Add an integration for Istio sidecar and service metrics (@petewall)
*   Add an integration for PostgreSQL, including support for Database Observability (@petewall)
*   Add the ability to set otel_annotations flag for the k8sattributes processor (@petewall)
*   Add more options to the secretFilter component in the pod logs features (@petewall)
*   Check for the presence of kube-state-metrics or Node Exporter ServiceMonitors if clusterMetrics and
    prometheusOperatorObjects features are enabled (@petewall)

## 3.6.2

*   Fix extra quotes for the sending queue storage in OTLP destinations (@petewall)
*   Fix the inclusion of the destination secret for Service Graph instance (@petewall)
*   Update Alloy Operator to 0.3.14 (@petewall)

## 3.6.1

*   Add the ability to override the security context for the waitForAlloyRemoval Helm Hook (@petewall)
*   Add the ability to define the sending queue for OTLP destinations (@petewall)
*   Add the ability to define the remote timeout for Loki destinations (@petewall)

## 3.6.0

*   Add Pod Init container metrics to the kube-state-metrics allow list (@petewall)
*   Add Database Observability to the MySQL integration (@petewall)
*   Add the ability to disable sending traces from Beyla to the Application Observability feature (@marctc & @mbaykara)
*   Add the ability to use ScrapeConfig objects with the Prometheus Operator Objects feature (@petewall)
*   Update opencost to include an emptydir volume mount for its config path (@petewall)

## 3.5.7

*   Update kube-state-metrics and prometheus-operator-crds (@petewall)
*   Add the ability to set `scrape_native_histograms` for Prometheus scrape configs (@SeamusGrafana)
*   Fix port assignment on the etcd integration and several cluster metrics control plane services (@petewall)
*   Fix MySQL integration (@petewall)

## 3.5.6

*   Add the ability to set resources for the Helm hooks (@petewall)
*   Add the ability to set K8s Attribute Processor filters (@petewall)
*   Bump Alloy Operator and Node Exporter (@petewall)

## 3.5.5

*   Set node label for Tempo service integration (@petewall)
*   Update Beyla chart to 1.9.9 (@petewall)

## 3.5.4

*   Update Alloy Operator and Prometheus Operator CRDs (@petewall)
*   Update Beyla and OpenCost (@petewall)
*   Ensure Jaeger Compact and Jeager Thrift protocols use UDP (@simonswine)
*   Ensure Service Graph utilizes destination defaults (@petewall)
*   Update default Service Graph dimensions (@rlankfo)
*   Properly check for integration scrape intervals and timeouts inside the metrics object (@petewall)
*   Set node label for certain service integrations (@petewall)

## 3.5.3

*   Update Alloy Operator, Beyla, OpenCost, and Prometheus Operator CRDs (@petewall)
*   Make Alloy Profiles deployable on all nodes (@petewall)
*   Add label selectors for the Pod Logs feature (@petewall)
*   Add Labels and Annotations to Alloy CR instances (@petewall)

## 3.5.2

*   Add the ability to change pod associations (@petewall)

## 3.5.1

*   Bump prometheus-node-exporter from 4.47.3 to 4.48.0 (@petewall)
*   Add the ability to set the mysql protocol (@petewall)
*   Fix OpenCost validation when using destinationsMap (@petewall)

## 3.5.0

*   Create a separate feature for Pod Logs via Kubernetes API (@petewall)
*   Update default resource attributes remove list (@rlankfo)
*   Span metrics: spans prefilter for internal (@rlankfo)
*   Update the labels set for profiling feature (@petewall)
*   Add Custom type destinations (@petewall)
*   Add the ability to set scrape timeout everywhere (@petewall)

## 3.4.1

*   Update kube-state-metrics and OpenCost (@petewall)
*   Fix the `excludeNamespaces` option in the Prometheus Operator Object feature (@petewall)
*   Add the ability to set labels and annotations on the hook pod (@petewall)
*   Update Node Exporter filesystem exclusion list (@petewall)

## 3.4.0

*   Properly truncate tail sampling and service grapher Alloy instances (@petewall)
*   Remove the "wait for alloy operator" hook (@petewall)
*   Add default attribute remove list support for otlp dest (@mbaykara)
*   Add the ability to override attributes and set tls settings for remote config (@petewall)

## 3.3.2

*   Properly truncate tail sampling and service grapher Alloy instances (@petewall)
*   Add the ability to set the default scrape timeout for Prometheus Operator Objects feature (@petewall)
*   Update OpenCost to 2.2.2 and Prom Operator CRDs to 23.0.0 (@petewall)
*   Adding sys.env functions to remoteConfig collector (@AzgadAGZ)

## 3.3.1

*   Update OpenCost to 2.2 (@petewall)
*   Add Image pull secrets and pull policy to Helm hooks (@petewall)
*   Fix "scrapeProcotols" typo (@SeamusGrafana)
*   Add transform support for spanmetrics (@mbaykara)
*   Fix hook arm64 compatibility and don't fail if Alloy instance already deleted (@petewall)

## 3.3

*   Add passthrough for k8sattributes processor (@patst)
*   Improve Windows Exporter discovery rules (@petewall)
*   Add a pair of hooks to add finalizers and Alloy instance cleanup to prevent orphaned resources (@petewall)
*   Fix timing issues where Alloy custom resources could be created before the Alloy Operator is ready to process them (@AzgadAGZ)
*   Add pre-install hook to wait for Alloy Operator readiness before creating Alloy resources (@AzgadAGZ)
*   Add `alloy-operator.waitForReadiness` configuration option to control the timing behavior (@AzgadAGZ)
*   Allow passing destinations as a map (@thandleman-r7)
*   Allow for modifying alloy settings in one place. (@petewall)
*   add span attribute support for skip metrics generation (@mbaykara)
*   Add kube_cronjob.* to kube-state-metrics default allow lest (@sleepyfoodie)

## 3.2.6

*   Add the ability to set error mode for filter and transform processors (@petewall)
*   Skip beyla generated traces in span metrics (@rlankfo)
*   Upgrade beyla helm chart to 1.9.2 in auto-instrumentation feature chart (@rlankfo)

## 3.2.5

*   Bump kube-state-metrics to 6.1.4 (@petewall)
*   Allow for destination and remoteconfig usernames to be numbers (@petewall)

## 3.2.4

*   Bump beyla, alloy, alloy operator, ksm, prom-operator crds (@petewall)

## 3.2.3

*   Include collector.id in span metrics transform (@rlankfo)
*   Update annotation handling for profilng targets. (@petewall)
*   Bump Windows Exporter to 0.12.1 (@petewall)
*   crd-validation: 🐛 remove bad double quote in crd validation (@jmapro)

## 3.2.2

*   Bump Alloy Operator to 0.3.7 (@petewall)
*   Improve how integration logs and metrics are enabled so they can be properly disabled (@petewall)

## 3.2.1

*   Try a new method for ensuring that there is a newline at the end of the prom file (@petewall)
*   Remove check to prevent deploying if /var/log or /var/lib/docker/containers are set when they may not be needed. (@petewall)
*   Bump Node Exporter to 4.47.3 (@petewall)

## 3.2.0

*   Prevent Node Exporter from even generating metrics about ramfs and tmpfs (@petewall)
*   New feature: Profiles Receiver (@petewall)
*   Set the `job` label on sources from the Annotation Autodiscovery feature to more reasonable values (@petewall)
*   Set `service.namespace` and `service.instance.id` labels from typical sources when using the Pod Logs feature (@petewall)
