#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "USAGE: enable-config-validator.sh <test directory>"
  echo ""
  echo "Turns on the chart's config validator hook (configValidator.enabled=true) for a helm-test test plan, so the"
  echo "test also proves that every collector config it deploys passes \`alloy validate\` in a real cluster."
  echo ""
  echo "Only Helm subjects deployed from a local chart path are changed. Tests that first install a published chart"
  echo "(such as upgrade tests) and helmfile, terraform, or manifest subjects are left as they are."
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" || $# -ne 1 ]]; then
  usage
  exit 0
fi

testPlan="${1}/test-plan.yaml"
if [[ ! -f "${testPlan}" ]]; then
  echo "Test plan not found: ${testPlan}"
  exit 1
fi

subjectType=$(yq eval '.subject.type // "helm"' "${testPlan}")
subjectPath=$(yq eval '.subject.path // ""' "${testPlan}")
if [[ "${subjectType}" != "helm" || -z "${subjectPath}" ]]; then
  echo "Not enabling the config validator for ${1}: the subject is not a Helm chart deployed from a local path."
  exit 0
fi

yq eval --inplace '.subject.set += [{"key": "configValidator.enabled", "value": "true"}]' "${testPlan}"
echo "Enabled the config validator for ${1}."
