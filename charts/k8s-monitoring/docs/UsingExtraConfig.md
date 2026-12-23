# Additional Configuration with `extraConfig`

This content has moved to [Extra config](https://grafana.com/docs/grafana-cloud/monitor-infrastructure/kubernetes-monitoring/configuration/helm-chart-config/helm-chart/customize-helm-chart/#extra-config).

## Avoid deprecated Alloy functions

Alloy has deprecated some standard library functions. `alloy run` only logs a warning for them, but `alloy validate` fails,
so configuration that uses them is rejected by config validation. This applies to `extraConfig` and to any field that
accepts a raw Alloy expression (such as the `*From` fields). This includes, but not limited to:

| Deprecated | Use instead |
|---|---|
| `env("NAME")` | `sys.env("NAME")` |
| `nonsensitive(value)` | `convert.nonsensitive(value)` |
| `concat` | `array.concat` |
| `json_decode`, `yaml_decode`, `base64_decode` | `encoding.from_json`, `encoding.from_yaml`, `encoding.from_base64` |
| `format`, `join`, `replace`, `split`, `to_lower`, `to_upper`, `trim`, `trim_prefix`, `trim_suffix`, `trim_space` | The same name under `string.`, such as `string.format` |
