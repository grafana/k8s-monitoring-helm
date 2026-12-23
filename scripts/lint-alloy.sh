#!/usr/bin/env bash

usage() {
  echo "USAGE: lint-alloy.sh config.alloy [config2.alloy...]"
  echo ""
  echo "Uses `alloy validate` to lint the generated configuration"
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

# check to see if alloy is installed
if [[ "$(command -v alloy || true)" = "" ]]; then
  echo "Error: alloy is required if running lint locally, see: (https://grafana.com/docs/alloy/latest/) or run: brew install grafana-alloy";
  exit 1
fi

# Resolve the directory holding the stability-level component lists, relative to this script so
# it works regardless of the current working directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COLLECTORS_DIR="${SCRIPT_DIR}/../charts/k8s-monitoring/collectors"

# Read a YAML list of component names ("- component.name") and emit them, one per line. The "---"
# document separator and any blank lines are ignored (component names always start with a letter).
read_component_list() {
  local file="$1"
  [[ -f "${file}" ]] || return 0
  sed -n 's/^[[:space:]]*-[[:space:]]*//p' "${file}"
}

# Build the grep argument arrays for each stability level from the collector definitions, so the
# component lists live in one place instead of being hardcoded here.
EXPERIMENTAL_GREP_ARGS=()
while IFS= read -r component; do
  [[ "${component}" =~ ^[a-z] ]] && EXPERIMENTAL_GREP_ARGS+=(-e "${component}")
done < <(read_component_list "${COLLECTORS_DIR}/alloy-experimental.yaml")

PUBLIC_PREVIEW_GREP_ARGS=()
while IFS= read -r component; do
  [[ "${component}" =~ ^[a-z] ]] && PUBLIC_PREVIEW_GREP_ARGS+=(-e "${component}")
done < <(read_component_list "${COLLECTORS_DIR}/alloy-public-preview.yaml")

lint_alloy_file() {
  local file="$1"

  # if the file doesn't exist skip it
  if [[ ! -f "${file}" ]]; then
    return 0
  fi

  # Raise the stability level to match the least stable component used in the config. The component
  # lists come from charts/k8s-monitoring/collectors/alloy-{experimental,public-preview}.yaml.
  local stability_level=generally-available
  if [[ "${#EXPERIMENTAL_GREP_ARGS[@]}" -gt 0 ]] && grep -qF "${EXPERIMENTAL_GREP_ARGS[@]}" "${file}"; then
    stability_level=experimental
  elif [[ "${#PUBLIC_PREVIEW_GREP_ARGS[@]}" -gt 0 ]] && grep -qF "${PUBLIC_PREVIEW_GREP_ARGS[@]}" "${file}"; then
    stability_level=public-preview
  fi

  # `alloy validate` parses and loads the config without running it. Unlike `alloy run`, it also fails on
  # deprecated stdlib functions (e.g. env() and nonsensitive()), which is what the config validator hook uses.
  local validate_code=0
  local validate_output=""
  # make sure the file is not empty, otherwise there is nothing to validate
  if grep -qve '^\s*$' "${file}"; then
    validate_output=$(alloy validate --stability.level "${stability_level}" "${file}" 2>&1)
    validate_code="$?"
  fi

  # if the current code is 0, output the file name for logging purposes
  if [[ "${validate_code}" == 0 ]]; then
    printf '\x1b[32m%s\x1b[0m: no issues found\n' "${file}"
    return 0
  fi

  # Buffer the failure report so parallel output does not interleave.
  printf '\x1b[31m%s\x1b[0m: issues found\n%s\n' "${file}" "$(printf '%s\n' "${validate_output}" | sed 's/^/  - /')"
  return 1
}

# Internal entrypoint used by the parallel dispatcher below to lint a single file.
if [[ "${1:-}" == "--lint-one" ]]; then
  lint_alloy_file "$2"
  exit "$?"
fi

if [[ "$#" -eq 0 ]]; then
  exit 0
fi

PARALLELISM="${LINT_ALLOY_PARALLELISM:-$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4)}"

# Lint each file in parallel. xargs exits non-zero if any invocation reports issues.
if ! printf '%s\0' "$@" | xargs -0 -P "${PARALLELISM}" -I{} "$0" --lint-one {}; then
  exit 1
fi
exit 0
