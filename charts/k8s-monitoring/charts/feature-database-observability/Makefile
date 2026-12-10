HELM_VERSION ?=
ifeq ($(HELM_VERSION),)
HELM = helm
else
HELM = ../../../../scripts/helm-with-version $(HELM_VERSION)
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

SCHEMA_MODS_JSON_FILES = $(shell find schema-mods -name "*.json" 2>/dev/null)
SCHEMA_MODS_JQ_FILES = $(shell find schema-mods -name "*.jq" 2>/dev/null)

DATABASE_VALUES_FILES = $(shell find databases -name "*-values.yaml" | sort -u)
DATABASE_DOCS_FILES = $(DATABASE_VALUES_FILES:databases/%-values.yaml=./docs/databases/%.md)

templates/secrets/_helpers.tpl: ../../templates/secrets/_helpers.tpl
	@mkdir -p $(shell dirname $@)
	cp $< $@

templates/secrets/_secret.alloy.tpl: ../../templates/secrets/_secret.alloy.tpl
	@mkdir -p $(shell dirname $@)
	cp $< $@

Chart.lock: Chart.yaml
	$(HELM) dependency update .
	touch Chart.lock # Ensure the timestamp is updated

.SECONDEXPANSION:
docs/databases/%.md: databases/%-values.yaml $$(wildcard docs/databases/.doc_templates/%.gotmpl)
	docker run --platform linux/amd64 --rm --volume $(shell pwd):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) --file /chart/$< --template /chart/docs/databases/.doc_templates/$(patsubst %-values.yaml,%,$(notdir $<)).gotmpl > $@

values.schema.json: values.yaml $(SCHEMA_MODS_JSON_FILES) $(SCHEMA_MODS_JQ_FILES)
	docker run --rm --platform linux/amd64 --volume $(shell pwd):/chart ghcr.io/grafana/helm-chart-toolbox-schema-generator:$(SCHEMA_GENERATOR_IMAGE_VERSION) --chart /chart > $@

README.md: values.yaml Chart.yaml $$(wildcard README.md.gotmpl)
	docker run --rm --platform linux/amd64 --volume $(shell pwd):/chart ghcr.io/grafana/helm-chart-toolbox-doc-generator:$(DOC_GENERATOR_IMAGE_VERSION) --chart /chart > $@

.PHONY: clean
clean:
	rm -f README.md values.schema.json templates/secrets/_helpers.tpl templates/secrets/_secret.alloy.tpl
	rm -f $(DATABASE_DOCS_FILES)

.PHONY: build
build: README.md $(DATABASE_DOCS_FILES) Chart.lock values.schema.json templates/secrets/_helpers.tpl templates/secrets/_secret.alloy.tpl

.PHONY: test
test: build
	$(HELM) lint .
	ct lint --lint-conf ../../.lintconf.yaml --helm-dependency-extra-args=--skip-refresh --charts .
ifdef HAS_HELM_UNITTEST
	$(HELM) unittest .
else
	docker run --rm --volume $(shell pwd):/apps helmunittest/helm-unittest:$(HELM_UNITTEST_IMAGE_VERSION) .
endif

.PHONY: update-test-snapshots
update-test-snapshots:
ifdef HAS_HELM_UNITTEST
	$(HELM) unittest . --update-snapshot
else
	docker run --rm --volume $(shell pwd):/apps helmunittest/helm-unittest:$(HELM_UNITTEST_IMAGE_VERSION) . --update-snapshot
endif
