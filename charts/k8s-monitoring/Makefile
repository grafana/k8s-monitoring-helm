HELM_VERSION ?=
ifeq ($(HELM_VERSION),)
HELM = helm
else
HELM = ../../scripts/helm-with-version $(HELM_VERSION)
endif

# renovate: datasource=docker depName=ghcr.io/grafana/helm-chart-toolbox-doc-generator
DOC_GENERATOR_IMAGE_VERSION = 0.2.4
# renovate: datasource=docker depName=ghcr.io/grafana/helm-chart-toolbox-schema-generator
SCHEMA_GENERATOR_IMAGE_VERSION = 0.2.4

# Pinned manually and intentionally NOT tracked by Renovate: the tag is
# <helm-version>-<helm-unittest-version>, so an automated bump would also change
# the bundled Helm version. Update it deliberately.
HELM_UNITTEST_IMAGE_VERSION = 3.18.4-1.0.0

HAS_HELM_UNITTEST := $(shell $(HELM) plugin list | grep unittest 2> /dev/null)
HAS_SHELLSPEC := $(shell command -v shellspec;)
# renovate: datasource=docker depName=shellspec/shellspec
SHELLSPEC_IMAGE_VERSION = 0.28.1

CHART_TEMPLATE_FILES = $(shell find templates -name "*.tpl")
CHART_YAML_FILES = $(shell find templates -name "*.yaml")

FEATURE_CHARTS = $(shell find charts -name Chart.yaml -mindepth 2 -maxdepth 2 -exec dirname {} \; | sort)

SCHEMA_MODS_JSON_FILES = $(shell find schema-mods -name "*.json")
SCHEMA_MODS_JQ_FILES = $(shell find schema-mods -name "*.jq")

ALLOY_OPERATOR_VERSION := $(shell yq '.dependencies[] | select(.name == "alloy-operator") | .version' Chart.yaml)
GRAFANA_HELM_CHARTS_KEYRING := ../../keys/grafana-helm-charts-pubkey.gpg
charts/alloy-operator-$(ALLOY_OPERATOR_VERSION).tgz: Chart.lock
collectors/upstream/alloy-values.yaml: charts/alloy-operator-$(ALLOY_OPERATOR_VERSION).tgz
	@tar xzf $< -C collectors/upstream/ --strip-components=1 alloy-operator/alloy-values.yaml
	@touch $@

COLLECTOR_VALUES_FILES = $(shell find collectors -maxdepth 1 -name "*-values.yaml" | sort -u)
COLLECTOR_DOCS_FILES = $(COLLECTOR_VALUES_FILES:collectors/%-values.yaml=./docs/collectors/%.md)
COLLECTOR_PRESET_FILES = $(shell find collectors/presets -maxdepth 1 -name "*.yaml" | sort -u)
COLLECTOR_PRESET_DOCS_FILES = $(COLLECTOR_PRESET_FILES:collectors/presets/%.yaml=./docs/collectors/presets/%.md)
COLLECTOR_SCHEMA_FILES = $(COLLECTOR_VALUES_FILES:collectors/%-values.yaml=./schema-mods/definitions/%-collector.schema.json)

DESTINATION_VALUES_FILES = $(shell find destinations -name "*-values.yaml" | sort -u)
DESTINATION_DOCS_FILES = $(DESTINATION_VALUES_FILES:destinations/%-values.yaml=./docs/destinations/%.md)
DESTINATION_SCHEMA_FILES = $(DESTINATION_VALUES_FILES:destinations/%-values.yaml=./schema-mods/definitions/%-destination.schema.json)

DATA_PROCESSOR_VALUES_FILES = $(shell find dataProcessors -name "*-values.yaml" 2>/dev/null | sort -u)
DATA_PROCESSOR_DOCS_FILES = $(DATA_PROCESSOR_VALUES_FILES:dataProcessors/%-values.yaml=./docs/dataProcessors/%.md)
DATA_PROCESSOR_SCHEMA_FILES = $(DATA_PROCESSOR_VALUES_FILES:dataProcessors/%-values.yaml=./schema-mods/definitions/%-dataProcessor.schema.json)

INTEGRATION_VALUES_FILES = $(shell find charts/feature-integrations/integrations -name "*-values.yaml" 2>/dev/null | sort -u)

# Nearly every rule here generates a file with `command > $@`, which truncates
# the target before the command runs. Without this, a failed/interrupted recipe
# (e.g. a transient `helm template` failure under `make -j`) leaves behind an
# empty-but-newer-than-source target that make treats as up to date on the next
# run, silently poisoning downstream steps (e.g. the .alloy extraction). This
# tells make to delete the target when its recipe fails so it is rebuilt cleanly.
.DELETE_ON_ERROR:

.SECONDEXPANSION:
docs/collectors/%.md: collectors/%-values.yaml $$(wildcard docs/collectors/.doc_templates/%.gotmpl)
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< --template /chart/docs/collectors/.doc_templates/$(patsubst %-values.yaml,%,$(notdir $<)).gotmpl > $@

docs/collectors/presets/%.md: collectors/presets/%.yaml
	@echo '<!--' > $@
	@echo '(NOTE: Do not edit README.md directly. It is a generated file!)' >> $@
	@echo '(      To make changes, please modify values.yaml or description.txt and run `make examples`)' >> $@
	@echo '-->' >> $@
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< --template /chart/docs/collectors/presets/.doc_templates/$(shell basename -s .yaml $<).gotmpl >> $@

	@echo '' >> $@
	@echo '<!-- textlint-disable terminology -->' >> $@
	@echo '```yaml' >> $@
	@cat $< >> $@
	@echo '```' >> $@
	@echo '<!-- textlint-enable terminology -->' >> $@


docs/destinations/%.md: destinations/%-values.yaml $$(wildcard docs/destinations/.doc_templates/%.gotmpl)
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< --template /chart/docs/destinations/.doc_templates/$(patsubst %-values.yaml,%,$(notdir $<)).gotmpl > $@

docs/dataProcessors/%.md: dataProcessors/%-values.yaml $$(wildcard docs/dataProcessors/.doc_templates/%.gotmpl)
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< --template /chart/docs/dataProcessors/.doc_templates/$(patsubst %-values.yaml,%,$(notdir $<)).gotmpl > $@

schema-mods/definitions/%-collector.schema.json: collectors/%-values.yaml
	docker run --rm --platform linux/amd64 --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-schema-generator:$(SCHEMA_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< > $@

schema-mods/definitions/%-destination.schema.json: destinations/%-values.yaml
	docker run --rm --platform linux/amd64 --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-schema-generator:$(SCHEMA_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< > $@

schema-mods/definitions/%-dataProcessor.schema.json: dataProcessors/%-values.yaml
	docker run --rm --platform linux/amd64 --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-schema-generator:$(SCHEMA_GENERATOR_IMAGE_VERSION) \
		--file /chart/$< > $@

NUMBER_OF_DESTINATION_VALUES_FILES := $(words $(DESTINATION_VALUES_FILES))
schema-mods/destination.json: $(DESTINATION_SCHEMA_FILES)
	@echo '{' > $@
	@echo '  "definitions": {' >> $@
	@echo '    "destination": {' >> $@
	@echo '      "type": "object",' >> $@
	@echo '      "anyOf": [' >> $@
	@echo '        { "$$ref": "#/definitions/invalid-destination"},' >> $@
	@count=0; \
	for file in $(DESTINATION_VALUES_FILES); do \
		count=$$((count + 1)); \
		if [ $$count -eq $(NUMBER_OF_DESTINATION_VALUES_FILES) ]; then \
			echo '        { "$$ref": "#/definitions/'$$(echo $${file} | sed 's/destinations\/\([-a-z]*\)-values.yaml/\1/')'-destination"}' >> $@; \
		else \
			echo '        { "$$ref": "#/definitions/'$$(echo $${file} | sed 's/destinations\/\([-a-z]*\)-values.yaml/\1/')'-destination"},' >> $@; \
		fi; \
	done
	@echo '      ]' >> $@
	@echo '    },' >> $@
	@echo '    "destination-list": {' >> $@
	@echo '      "type": "array",' >> $@
	@echo '      "items": {' >> $@
	@echo '        "$$ref": "#/definitions/destination"' >> $@
	@echo '      }' >> $@
	@echo '    },' >> $@
	@echo '    "destination-map": {' >> $@
	@echo '      "type": "object",' >> $@
	@echo '      "additionalProperties": {' >> $@
	@echo '        "$$ref": "#/definitions/destination"' >> $@
	@echo '      }' >> $@
	@echo '    },' >> $@
	@count=0; \
	for file in $(DESTINATION_VALUES_FILES); do \
		count=$$((count + 1)); \
		name=$$(echo $${file} | sed 's/destinations\/\([-a-z]*\)-values.yaml/\1/'); \
		if [ $$count -eq $(NUMBER_OF_DESTINATION_VALUES_FILES) ]; then \
			echo '    "'$${name}'-destination": {"properties": {"type": {"type": "string", "const": "'$${name}'"}}}' >> $@; \
		else \
			echo '    "'$${name}'-destination": {"properties": {"type": {"type": "string", "const": "'$${name}'"}}},' >> $@; \
		fi; \
	done
	@echo '  }' >> $@
	@echo '}' >> $@

templates/destinations/_destination_types.tpl: $(DESTINATION_VALUES_FILES)
	echo '{{/* Do not edit this file. It is generated by the Makefile */}}' > $@
	echo '{{- define "destinations.types" }}' >> $@
	for file in $(DESTINATION_VALUES_FILES); do \
		echo - $$(echo $${file} | sed 's/destinations\/\([-a-z]*\)-values.yaml/\1/') >> $@; \
	done
	echo '{{- end -}}' >> $@

NUMBER_OF_DATA_PROCESSOR_VALUES_FILES := $(words $(DATA_PROCESSOR_VALUES_FILES))
schema-mods/dataProcessor.json: $(DATA_PROCESSOR_SCHEMA_FILES)
	@echo '{' > $@
	@echo '  "definitions": {' >> $@
	@echo '    "dataProcessor": {' >> $@
	@echo '      "type": "object",' >> $@
	@echo '      "anyOf": [' >> $@
	@count=0; \
	for file in $(DATA_PROCESSOR_VALUES_FILES); do \
		count=$$((count + 1)); \
		if [ $$count -eq $(NUMBER_OF_DATA_PROCESSOR_VALUES_FILES) ]; then \
			echo '        { "$$ref": "#/definitions/'$$(echo $${file} | sed 's/dataProcessors\/\([-_a-zA-Z0-9]*\)-values.yaml/\1/')'-dataProcessor"}' >> $@; \
		else \
			echo '        { "$$ref": "#/definitions/'$$(echo $${file} | sed 's/dataProcessors\/\([-_a-zA-Z0-9]*\)-values.yaml/\1/')'-dataProcessor"},' >> $@; \
		fi; \
	done
	@echo '      ]' >> $@
	@echo '    },' >> $@
	@echo '    "dataProcessor-map": {' >> $@
	@echo '      "type": "object",' >> $@
	@echo '      "additionalProperties": {' >> $@
	@echo '        "$$ref": "#/definitions/dataProcessor"' >> $@
	@echo '      }' >> $@
	@echo '    },' >> $@
	@count=0; \
	for file in $(DATA_PROCESSOR_VALUES_FILES); do \
		count=$$((count + 1)); \
		name=$$(echo $${file} | sed 's/dataProcessors\/\([-_a-zA-Z0-9]*\)-values.yaml/\1/'); \
		if [ $$count -eq $(NUMBER_OF_DATA_PROCESSOR_VALUES_FILES) ]; then \
			echo '    "'$${name}'-dataProcessor": {"properties": {"type": {"type": "string", "const": "'$${name}'"}}}' >> $@; \
		else \
			echo '    "'$${name}'-dataProcessor": {"properties": {"type": {"type": "string", "const": "'$${name}'"}}},' >> $@; \
		fi; \
	done
	@echo '  }' >> $@
	@echo '}' >> $@

templates/dataProcessors/_dataProcessor_types.tpl: $(DATA_PROCESSOR_VALUES_FILES)
	echo '{{/* Do not edit this file. It is generated by the Makefile */}}' > $@
	echo '{{- define "dataProcessors.types" }}' >> $@
	for file in $(DATA_PROCESSOR_VALUES_FILES); do \
		echo - $$(echo $${file} | sed 's/dataProcessors\/\([-_a-zA-Z0-9]*\)-values.yaml/\1/') >> $@; \
	done
	echo '{{- end -}}' >> $@

Chart.lock: Chart.yaml
	$(HELM) dependency update .
	@touch Chart.lock # Ensure the timestamp is updated

values.schema.json: values.yaml $(COLLECTOR_SCHEMA_FILES) $(DESTINATION_SCHEMA_FILES) $(DATA_PROCESSOR_SCHEMA_FILES) $(SCHEMA_MODS_JSON_FILES) $(SCHEMA_MODS_JQ_FILES) schema-mods/destination.json schema-mods/dataProcessor.json
	docker run --rm --platform linux/amd64 --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-schema-generator:$(SCHEMA_GENERATOR_IMAGE_VERSION) --chart /chart > $@

README.md: README.md.gotmpl values.yaml Chart.yaml
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) --chart /chart > $@

# AGENTS.md generation - auto-discovers features, destinations, and integrations
AGENTS.md: AGENTS.md.gotmpl $(FEATURE_CHARTS) $(DESTINATION_VALUES_FILES) $(INTEGRATION_VALUES_FILES)
	@cp AGENTS.md.gotmpl $@.tmp
	@# Generate features list
	@FEATURES_LIST=""; \
	for chart in $(FEATURE_CHARTS); do \
		name=$$(basename $$chart); \
		desc=$$(yq '.description // "No description"' $$chart/Chart.yaml 2>/dev/null || echo "No description"); \
		FEATURES_LIST="$$FEATURES_LIST\n-   \`$$name\` - $$desc"; \
	done; \
	awk -v features="$$FEATURES_LIST" '{ \
		if (/<!-- BEGIN FEATURES -->/) { print; printf "%s\n", features; skip=1 } \
		else if (/<!-- END FEATURES -->/) { skip=0; print } \
		else if (!skip) print \
	}' $@.tmp > $@.tmp2 && mv $@.tmp2 $@.tmp
	@# Generate destinations list
	@DEST_LIST=""; \
	for file in $(DESTINATION_VALUES_FILES); do \
		name=$$(basename $$file -values.yaml); \
		case $$name in \
			prometheus) desc="Remote write to Prometheus-compatible endpoint";; \
			loki) desc="Send logs to Loki";; \
			loki-stdout) desc="Send logs to stdout (debugging)";; \
			nop) desc="Drop all telemetry (no storage; for measuring volume before choosing real destinations)";; \
			otlp) desc="Send to any OTLP endpoint (Tempo, Grafana Cloud, etc.)";; \
			pyroscope) desc="Send profiles to Pyroscope";; \
			router) desc="Route telemetry to other destinations based on an attribute value";; \
			custom) desc="Custom destination configuration";; \
			*) desc="Send data to $$name";; \
		esac; \
		DEST_LIST="$$DEST_LIST\n-   \`$$name\` - $$desc"; \
	done; \
	awk -v destinations="$$DEST_LIST" '{ \
		if (/<!-- BEGIN DESTINATIONS -->/) { print; printf "%s\n", destinations; skip=1 } \
		else if (/<!-- END DESTINATIONS -->/) { skip=0; print } \
		else if (!skip) print \
	}' $@.tmp > $@.tmp2 && mv $@.tmp2 $@.tmp
	@# Generate integrations list
	@INT_LIST=""; \
	for file in $(INTEGRATION_VALUES_FILES); do \
		name=$$(basename $$file -values.yaml); \
		INT_LIST="$$INT_LIST\n-   \`$$name\` - Monitor $$name"; \
	done; \
	awk -v integrations="$$INT_LIST" '{ \
		if (/<!-- BEGIN INTEGRATIONS -->/) { print; printf "%s\n", integrations; skip=1 } \
		else if (/<!-- END INTEGRATIONS -->/) { skip=0; print } \
		else if (!skip) print \
	}' $@.tmp > $@.tmp2 && mv $@.tmp2 $@.tmp
	@mv $@.tmp $@

# Example targets
EXAMPLE_RELEASE_NAME=k8smon

alloy_files = $(if $(1),$(shell yq e '(filename | sub("[^/]*$$"; "")) as $$dir | .collectors // {} | keys | .[] | $$dir + . + "$(2)"' $(1)))
alloy_rendered_files = $(if $(1),$(shell yq e '(filename | sub("[^/]*$$"; ".rendered/")) as $$dir | .collectors // {} | keys | .[] | $$dir + . + "$(2)"' $(1)))

NON_RENDERED_EXAMPLE_VALUES_FILES = $(shell find docs/examples -name .no-render | sed 's/.no-render/values.yaml/')
EXAMPLE_VALUES_FILES := $(filter-out $(NON_RENDERED_EXAMPLE_VALUES_FILES),$(shell find docs/examples -name values.yaml))
EXAMPLE_OUTPUT_FILES := $(EXAMPLE_VALUES_FILES:values.yaml=output.yaml)
EXAMPLE_ALLOY_FILES := $(call alloy_files,$(EXAMPLE_VALUES_FILES),.alloy)
EXAMPLE_README_FILES := $(EXAMPLE_VALUES_FILES:values.yaml=README.md)

NON_RENDERED_INTEGRATION_TEST_VALUES_FILES = $(shell find tests/integration -name .no-render | sed 's/.no-render/values.yaml/')
INTEGRATION_TEST_VALUES_FILES = $(filter-out $(NON_RENDERED_INTEGRATION_TEST_VALUES_FILES),$(shell find tests/integration -name values.yaml))
INTEGRATION_TEST_OUTPUT_FILES = $(INTEGRATION_TEST_VALUES_FILES:values.yaml=.rendered/output.yaml)
INTEGRATION_TEST_ALLOY_FILES := $(call alloy_rendered_files,$(INTEGRATION_TEST_VALUES_FILES),.alloy)

NON_RENDERED_PLATFORM_TEST_VALUES_FILES := $(shell find tests/platform -name .no-render | sed 's/.no-render/values.yaml/')
PLATFORM_TEST_VALUES_FILES := $(filter-out $(NON_RENDERED_PLATFORM_TEST_VALUES_FILES),$(shell find tests/platform -name values.yaml))
PLATFORM_TEST_OUTPUT_FILES := $(PLATFORM_TEST_VALUES_FILES:values.yaml=.rendered/output.yaml)
PLATFORM_TEST_ALLOY_FILES := $(call alloy_rendered_files,$(PLATFORM_TEST_VALUES_FILES),.alloy)

# README generation is pure shell (no helm render), so it covers every platform test values.yaml, including the
# non-rendered add-on tests that are excluded from PLATFORM_TEST_VALUES_FILES.
PLATFORM_TEST_README_FILES := $(patsubst %/values.yaml,%/README.md,$(shell find tests/platform -name values.yaml))

# Everything `helm template` reads while rendering the parent chart, so editing any of these re-renders the outputs.
# Files pulled in with .Files.Get (the collector values, the extracted upstream alloy values, the collector presets, and
# the OTLP resource-attributes remove-list) and the generated *.tpl files must be listed explicitly: the
# $(CHART_TEMPLATE_FILES)/$(CHART_YAML_FILES) wildcards only cover templates/ and are evaluated (by find, at parse time)
# before generated files exist.
HELM_TEMPLATE_DEPS := Chart.yaml Chart.lock values.yaml values.schema.json \
	templates/collectors/_collector_version.tpl \
	templates/destinations/_destination_types.tpl \
	templates/dataProcessors/_dataProcessor_types.tpl \
	$(COLLECTOR_PRESET_FILES) \
	$(COLLECTOR_VALUES_FILES) \
	collectors/upstream/alloy-values.yaml \
	default-remove-lists/resource-attributes.yaml \
	$(DESTINATION_VALUES_FILES) $(CHART_TEMPLATE_FILES) $(CHART_YAML_FILES)

%/output.yaml: %/values.yaml $(HELM_TEMPLATE_DEPS) | build-features
	$(HELM) template $(EXAMPLE_RELEASE_NAME) . -f $< > $@

%/.rendered/output.yaml: %/values.yaml $(HELM_TEMPLATE_DEPS) | build-features
	mkdir -p $(dir $@)
	$(HELM) template $(EXAMPLE_RELEASE_NAME) . -f $< > $@

%.alloy: $$(dir $$@)output.yaml
	yq 'select(.kind=="ConfigMap" and .metadata.name=="$(EXAMPLE_RELEASE_NAME)-$(notdir $(basename $@))") | .data["config.alloy"]' $< > $@

%/README.md: %/values.yaml $$(wildcard $$(dir $$@)description.txt)
	@echo '<!--' > $@
	@echo '(NOTE: Do not edit README.md directly. It is a generated file!)' >> $@
	@echo '(      To make changes, please modify values.yaml or description.txt and run `make examples`)' >> $@
	@echo '-->' >> $@

	@if [ -f $$(dirname $@)/description.txt ]; then \
		cat $$(dirname $@)/description.txt >> $@; \
	else \
		echo $< | sed -e "s/docs\/examples\//# Example: /" >> $@; \
	fi
	@echo '' >> $@
	@echo '## Values' >> $@
	@echo '' >> $@
	@echo '<!-- textlint-disable terminology -->' >> $@
	@echo '```yaml' >> $@
	@cat $< >> $@
	@echo '```' >> $@
	@echo '<!-- textlint-enable terminology -->' >> $@

.PHONY: examples
examples: $(EXAMPLE_OUTPUT_FILES) $(EXAMPLE_ALLOY_FILES) $(EXAMPLE_README_FILES) $(INTEGRATION_TEST_OUTPUT_FILES) $(INTEGRATION_TEST_ALLOY_FILES) $(PLATFORM_TEST_OUTPUT_FILES) $(PLATFORM_TEST_ALLOY_FILES) $(PLATFORM_TEST_README_FILES)

# Verify that the comment on every Alloy config component's closing brace matches
# the component that opened the block (e.g. `} // prometheus.relabel "foo"`).
.PHONY: check-alloy-closures
check-alloy-closures: $(EXAMPLE_ALLOY_FILES) $(INTEGRATION_TEST_ALLOY_FILES) $(PLATFORM_TEST_ALLOY_FILES)
	awk -f ../../scripts/check-alloy-closures.awk $(EXAMPLE_ALLOY_FILES) $(INTEGRATION_TEST_ALLOY_FILES) $(PLATFORM_TEST_ALLOY_FILES)

.PHONY: example-checks
example-checks: $(EXAMPLE_OUTPUT_FILES)
ifdef HAS_SHELLSPEC
	shellspec -c tests/example-checks
else
	docker run --platform linux/amd64 --rm --volume $(CURDIR):/src shellspec/shellspec:$(SHELLSPEC_IMAGE_VERSION) -c /src/tests/example-checks -s /bin/sh
endif


.PHONY: misc-checks
misc-checks: Chart.yaml
ifdef HAS_SHELLSPEC
	ALLOY_OPERATOR_VERSION=$(ALLOY_OPERATOR_VERSION) shellspec -c tests/misc-checks
else
	docker run --platform linux/amd64 --rm --env ALLOY_OPERATOR_VERSION=$(ALLOY_OPERATOR_VERSION) --volume $(CURDIR):/src shellspec/shellspec:$(SHELLSPEC_IMAGE_VERSION) -c /src/tests/misc-checks -s /bin/sh
endif

.PHONY: integration-test-checks
integration-test-checks: $(INTEGRATION_TEST_OUTPUT_FILES)
.PHONY: platform-test-checks
platform-test-checks: $(PLATFORM_TEST_OUTPUT_FILES)

.PHONY: clean
clean: clean-examples
	rm -f README.md AGENTS.md values.schema.json templates/destinations/_destination_types.tpl templates/dataProcessors/_dataProcessor_types.tpl schema-mods/destination.json schema-mods/dataProcessor.json
	rm -f collectors/upstream/alloy-values.yaml $(COLLECTOR_SCHEMA_FILES) $(COLLECTOR_DOCS_FILES) $(COLLECTOR_PRESET_DOCS_FILES)
	rm -f $(DESTINATION_SCHEMA_FILES) $(DESTINATION_DOCS_FILES)
	rm -f $(DATA_PROCESSOR_SCHEMA_FILES) $(DATA_PROCESSOR_DOCS_FILES)
	set -e && \
	for chart in $(FEATURE_CHARTS); do \
		$(MAKE) -C $$chart clean; \
	done

.PHONY: clean-examples
clean-examples:
	rm -f $(EXAMPLE_OUTPUT_FILES) $(EXAMPLE_ALLOY_FILES) $(EXAMPLE_README_FILES) $(INTEGRATION_TEST_OUTPUT_FILES) $(INTEGRATION_TEST_ALLOY_FILES) $(PLATFORM_TEST_OUTPUT_FILES) $(PLATFORM_TEST_ALLOY_FILES) $(PLATFORM_TEST_README_FILES)

.PHONY: build-features
build-features:
	@set -e && \
	for chart in $(FEATURE_CHARTS); do \
		$(MAKE) -C $$chart build; \
	done

# Verify the signatures of signed Grafana chart dependencies.
.PHONY: verify-signatures
verify-signatures:
	$(HELM) pull alloy-operator \
		--repo https://grafana.github.io/helm-charts \
		--version $(ALLOY_OPERATOR_VERSION) \
		--verify --keyring $(GRAFANA_HELM_CHARTS_KEYRING) \
		--destination "$$(mktemp -d)"
	$(MAKE) -C charts/telemetry-services verify-signatures

# Build targets
.PHONY: build
build: build-features values.schema.json templates/collectors/_collector_version.tpl templates/destinations/_destination_types.tpl templates/dataProcessors/_dataProcessor_types.tpl collectors/presets/windows.yaml collectors/presets/windows-scrapeable.yaml collectors/upstream/alloy-values.yaml build-docs examples integration-test-checks platform-test-checks

# The Alloy image tag is derived from the pinned Alloy Operator: its appVersion is the matching Alloy Helm chart
# version, and that chart's appVersion is the Alloy image tag.
#
# These are lazily evaluated (and memoized) so they run only when a recipe needs them, after the Alloy Operator
# archive has been fetched, rather than on every `make` invocation. They look at the exact archive for the version
# pinned in Chart.yaml, not a glob, so a stale archive can't be picked up. If either lookup yields nothing (or
# `null`), the build fails instead of writing `null` into generated files.
ALLOY_OPERATOR_ARCHIVE := charts/alloy-operator-$(ALLOY_OPERATOR_VERSION).tgz
ALLOY_IMAGE_REPOSITORY := docker.io/grafana/alloy

# $(call require-value,<value>,<error message>)
define require-value
$(if $(filter-out null,$(strip $(1))),$(strip $(1)),$(error $(2)))
endef

ALLOY_HELM_VERSION = $(or $(_ALLOY_HELM_VERSION),$(eval _ALLOY_HELM_VERSION := $(call require-value,$(shell $(HELM) show chart $(ALLOY_OPERATOR_ARCHIVE) 2>/dev/null | yq '.appVersion // ""' 2>/dev/null),Could not read the Alloy chart version (appVersion) from $(ALLOY_OPERATOR_ARCHIVE)))$(_ALLOY_HELM_VERSION))
ALLOY_IMAGE_VERSION = $(or $(_ALLOY_IMAGE_VERSION),$(eval _ALLOY_IMAGE_VERSION := $(call require-value,$(shell $(HELM) show chart alloy --repo https://grafana.github.io/helm-charts --version $(ALLOY_HELM_VERSION) 2>/dev/null | yq '.appVersion // ""' 2>/dev/null),Could not look up the Alloy image version for Alloy chart $(ALLOY_HELM_VERSION)))$(_ALLOY_IMAGE_VERSION))

templates/collectors/_collector_version.tpl: Chart.yaml $(ALLOY_OPERATOR_ARCHIVE)
	@echo "{{/* Do not edit this file. It is generated by the Makefile */}}" > $@.new
	@echo "{{- define \"collector.alloy.pinnedImageTag\" -}}$(ALLOY_IMAGE_VERSION){{- end }}" >> $@.new
	@mv $@.new $@

ALLOY_WINDOWS_IMAGE_SUFFIX := windowsservercore-ltsc2022
collectors/presets/windows.yaml: Chart.yaml $(ALLOY_OPERATOR_ARCHIVE)
	yq eval '.image.tag = "$(ALLOY_IMAGE_VERSION)-$(ALLOY_WINDOWS_IMAGE_SUFFIX)"' --output-format yaml $@ > $@.new
	@mv $@.new $@

collectors/presets/windows-scrapeable.yaml: Chart.yaml $(ALLOY_OPERATOR_ARCHIVE)
	yq eval '(.controller.initContainers[] | select(.name == "configure-firewall")).image = "$(ALLOY_IMAGE_REPOSITORY):$(ALLOY_IMAGE_VERSION)-$(ALLOY_WINDOWS_IMAGE_SUFFIX)"' --output-format yaml $@ > $@.new
	@mv $@.new $@


docs/Versions.md: Chart.yaml
	scripts/versions-doc.sh > $@

docs/collectors/presets/README.md: $(COLLECTOR_PRESET_FILES)
	scripts/presets-readme.sh > $@

.PHONY: build-docs
build-docs: README.md AGENTS.md docs/Versions.md docs/collectors/presets/README.md $(COLLECTOR_DOCS_FILES) $(COLLECTOR_PRESET_DOCS_FILES) $(DESTINATION_DOCS_FILES) $(DATA_PROCESSOR_DOCS_FILES)

# Test targets
.PHONY: test unittest lint-helm lint-configs
test: unittest lint-helm lint-configs check-alloy-closures example-checks misc-checks test-features

test-features:
	set -e && \
	for chart in $(FEATURE_CHARTS); do \
		$(MAKE) -C $$chart test; \
	done

lint-configs: $(EXAMPLE_ALLOY_FILES)
	../../scripts/lint-alloy.sh $(EXAMPLE_ALLOY_FILES)
	rm -rf data-alloy  # Clean up the data-alloy directory, which is created by lint-alloy.sh when it runs Alloy.

lint-helm: build
	$(HELM) repo add grafana https://grafana.github.io/helm-charts
	$(HELM) lint .
	ct lint --config .ct.yaml --lint-conf .lintconf.yaml --check-version-increment=false --charts .

unittest: values.schema.json templates/destinations/_destination_types.tpl templates/dataProcessors/_dataProcessor_types.tpl
ifdef HAS_HELM_UNITTEST
	$(HELM) unittest --failfast --with-subchart=false .
else
	docker run --rm --volume $(CURDIR):/apps helmunittest/helm-unittest:$(HELM_UNITTEST_IMAGE_VERSION) --failfast --with-subchart=false .
endif

.PHONY: update-test-snapshots
update-test-snapshots:
ifdef HAS_HELM_UNITTEST
	$(HELM) unittest --with-subchart=false . --update-snapshot
else
	docker run --rm --volume $(CURDIR):/apps helmunittest/helm-unittest:$(HELM_UNITTEST_IMAGE_VERSION) --with-subchart=false . --update-snapshot
endif
	set -e && \
	for chart in $(FEATURE_CHARTS); do \
		$(MAKE) -C $$chart update-test-snapshots; \
	done
