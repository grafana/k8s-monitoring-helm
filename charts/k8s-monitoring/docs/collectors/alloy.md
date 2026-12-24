# Grafana Alloy

Grafana Alloy combines the strengths of the leading collectors into one place. Whether observing applications,
infrastructure, or both, Grafana Alloy can collect, process, and export telemetry signals to scale and future-proof your
observability approach.

The Kubernetes Monitoring Helm chart uses the Alloy Operator to deploy Grafana Alloy in your cluster. Each instance is
defined in its own section in the Kubernetes Monitoring Helm chart values file. Here is an example of the general format
to enable and configure a collector:

```yaml
collectors:
  <collector name>:
    presets: [...]  # Configuration presets
    alloy:  # Settings related to the Alloy instance
      ...
    controller:  # Settings related to the Alloy controller
      ...
```

This creates a Kubernetes workload as either a DaemonSet, StatefulSet, or Deployment, with its own set of Pods running
Alloy containers.

## Alloy settings

Settings for each primary Alloy instance come from several potential sources, in order of precedence:

1.  The settings for each Alloy instance in the values.yaml file.
2.  The settings in the `collectorCommon.alloy` section of the values.yaml file, which apply to all Alloy instances.
3.  The settings from any [presets](https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/docs/collectors/presets/) applied to the collector. When multiple presets are set, later ones overwrite earlier ones.
4.  The settings common for all Alloy instances deployed by this chart, defined in [alloy-values.yaml](https://github.com/grafana/k8s-monitoring-helm/blob/main/charts/k8s-monitoring/collectors/alloy-values.yaml).
5.  The default settings defined by the Alloy project, defined in [alloy-values.yaml](https://github.com/grafana/k8s-monitoring-helm/blob/main/charts/k8s-monitoring/collectors/upstream/alloy-values.yaml).

<!-- textlint-disable terminology -->
<!-- markdownlint-disable no-bare-urls -->
## Values

### General

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| annotations | object | `{}` | Annotations to add to the Alloy Custom Resource. These annotations are not added to the workload or Pod. |
| enabled | bool | `true` | Deploy this collector. Set to `false` to skip creating the collector's resources without removing the collector from the values file. |
| extraConfig | string | `""` | Extra Alloy configuration to be added to the configuration file. |
| includeDestinations | list | `[]` | Include the configuration components for these destinations. Configuration is already added for destinations used By enabled features on this collector. This is useful when referencing destinations in the extraConfig. |
| labels | object | `{}` | Labels to add to the Alloy Custom Resource. These labels are not added to the workload or Pod. |
| liveDebugging.enabled | bool | `false` | Enable live debugging for the Alloy instance. Requires stability level to be set to "experimental". |
| presets | list | `[]` | The list of Alloy configuration presets, which sets common Alloy configurations. Multiple presets can be set, with the latter ones overwriting former ones. See https://github.com/grafana/k8s-monitoring-helm/tree/main/charts/k8s-monitoring/docs/collectors/presets/ for the list of available presets. |

### Extra Service

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| extraService.enabled | bool | `false` | Deploy an additional Kubernetes Service that points at this collector's Pods. |
| extraService.fullname | string | `""` | The exact name for the Service. When set, this value is used verbatim instead of `<release name>-<name>`. |
| extraService.name | string | `"alloy"` | The suffix used to build the Service name, which is rendered as `<release name>-<name>`. Ignored when `fullname` is set. |

### Logging

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| logging.format | string | `"logfmt"` | Format to use for writing Alloy log lines. |
| logging.level | string | `"info"` | Level at which Alloy log lines should be written. |

### Remote Configuration: Authentication

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| remoteConfig.auth.password | string | `""` | The password to use for the remote config server. |
| remoteConfig.auth.passwordFrom | string | `""` | Raw config for accessing the password. |
| remoteConfig.auth.passwordKey | string | `"password"` | The key for storing the password in the secret. |
| remoteConfig.auth.type | string | `""` | The type of authentication to use for the remote config server. When unset, defaults to `basic` if a username and password are provided, otherwise `none`. |
| remoteConfig.auth.username | string | `""` | The username to use for the remote config server. |
| remoteConfig.auth.usernameFrom | string | `""` | Raw config for accessing the password. |
| remoteConfig.auth.usernameKey | string | `"username"` | The key for storing the username in the secret. |
| remoteConfig.secret.create | bool | `true` | Whether to create a secret for the remote config server. |
| remoteConfig.secret.embed | bool | `false` | If true, skip secret creation and embed the credentials directly into the configuration. |
| remoteConfig.secret.name | string | `""` | The name of the secret to create. |
| remoteConfig.secret.namespace | string | `""` | The namespace for the secret. |

### Remote Configuration

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| remoteConfig.collectorId | string | `""` | The collector ID to use when connecting to the remote config server. If not set, a default ID is generated based on the release name, cluster name, namespace, collector name, and node name or hostname. |
| remoteConfig.collectorIdFrom | string | `""` | Raw config for accessing the collector ID. Lets you insert raw Alloy references so you can load the collector ID from any number of places, such as loading values from environment variables. For example: `collectorIdFrom: sys.env("GCLOUD_FM_COLLECTOR_ID")` |
| remoteConfig.enabled | bool | `false` | Enable fetching configuration from a remote config server. |
| remoteConfig.extraAttributes | object | `{}` | Attributes to be added to this collector when requesting configuration. |
| remoteConfig.name | string | `""` | A human-readable name for this collector when using remote configuration. If not set, defaults to an empty string. Fleet Management limits collector names to 64 characters; the chart fails if this value is longer. |
| remoteConfig.nameFrom | string | `""` | Raw config for accessing the collector name. Lets you insert raw Alloy references so you can load the name from any number of places, such as loading values from environment variables. Fleet Management limits collector names to 64 characters, and rejects registration if the evaluated name is longer. The chart cannot check this at render time, so keep the expression's output short. For example: `nameFrom: string.format("%s / %s", "metrics", sys.env("K8S_NODE_NAME"))` |
| remoteConfig.noProxy | string | `""` | Comma-separated list of IP addresses, CIDR notations, and domain names to exclude from proxying. |
| remoteConfig.pollFrequency | string | `"30s"` | The frequency at which to poll the remote config server for updates. |
| remoteConfig.presetsAttribute | bool | `true` | Sent a `presets` attribute which is a comma-separated list of this Alloy instance's presets. Fleet Management uses this attribute to match collectors. For example, a collector with the `otel-receiver` preset has a Grafana-managed OTLP receiver pipeline created for its cluster when it checks in. That pipeline is created enabled and listens on 0.0.0.0:4317 and 0.0.0.0:4318. Set to `false` to stop sending all presets, which also stops that pipeline from being created or matched for this collector. |
| remoteConfig.proxyConnectHeader | object | `{}` | Specifies headers to send to proxies during CONNECT requests. |
| remoteConfig.proxyFromEnvironment | bool | `false` | Use the proxy URL indicated by environment variables. |
| remoteConfig.proxyURL | string | `""` | The proxy URL to use of the remote config server. |
| remoteConfig.tls.ca | string | `""` | The CA certificate for the server (as a string). |
| remoteConfig.tls.caFile | string | `""` | The CA certificate for the server (as a path to a file). |
| remoteConfig.tls.caFrom | string | `""` | Raw config for accessing the server CA certificate. |
| remoteConfig.tls.cert | string | `""` | The client certificate for the server (as a string). |
| remoteConfig.tls.certFile | string | `""` | The client certificate for the server (as a path to a file). |
| remoteConfig.tls.certFrom | string | `""` | Raw config for accessing the client certificate. |
| remoteConfig.tls.insecureSkipVerify | bool | `false` | Disables validation of the server certificate. |
| remoteConfig.tls.key | string | `""` | The client key for the server (as a string). |
| remoteConfig.tls.keyFile | string | `""` | The client key for the server (as a path to a file). |
| remoteConfig.tls.keyFrom | string | `""` | Raw config for accessing the client key. |
| remoteConfig.url | string | `""` | The URL of the remote config server. |
| remoteConfig.urlFrom | string | `""` | Raw config for accessing the URL. Lets you insert raw Alloy references so you can load the URL from any number of places, such as loading values from environment variables or config maps. For example: `urlFrom: sys.env("ALLOY_REMOTE_CONFIG_URL")` |
<!-- markdownlint-enable no-bare-urls -->
<!-- textlint-enable terminology -->
