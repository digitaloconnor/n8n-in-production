.PHONY: help validate lint deploy list pull new

WORKFLOW ?=
ID       ?=
CAT      ?=
NAME     ?=

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*##' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*##"}; {printf "  %-12s %s\n", $$1, $$2}'

validate: ## Validate a single workflow JSON  (WORKFLOW=path/to/file.json)
	@[ -n "$(WORKFLOW)" ] || (echo "Usage: make validate WORKFLOW=path/to/file.json" && exit 1)
	@chmod +x scripts/validate-workflow.sh
	@bash scripts/validate-workflow.sh "$(WORKFLOW)"

lint: ## Validate all workflow JSONs (excluding inbox)
	@chmod +x scripts/validate-workflow.sh
	@PASS=0; FAIL=0; \
	for f in $$(find workflows -name '*.json' ! -path 'workflows/inbox/*'); do \
	  bash scripts/validate-workflow.sh "$$f" && PASS=$$((PASS+1)) || FAIL=$$((FAIL+1)); \
	  echo ""; \
	done; \
	echo "=== Lint complete: $$PASS passed, $$FAIL failed ==="; \
	[ "$$FAIL" -eq 0 ]

deploy: ## Deploy a workflow to n8n  (WORKFLOW=path/to/file.json)
	@[ -n "$(WORKFLOW)" ] || (echo "Usage: make deploy WORKFLOW=path/to/file.json" && exit 1)
	@chmod +x scripts/deploy.sh
	@bash scripts/deploy.sh "$(WORKFLOW)"

list: ## List all workflows on the n8n instance
	@chmod +x scripts/list-workflows.sh
	@bash scripts/list-workflows.sh

pull: ## Pull a workflow from n8n  (ID=<id> CAT=<category> NAME=<name>)
	@[ -n "$(ID)" ] && [ -n "$(CAT)" ] && [ -n "$(NAME)" ] || \
	  (echo "Usage: make pull ID=<workflow-id> CAT=<category> NAME=<name>" && exit 1)
	@chmod +x scripts/pull.sh
	@bash scripts/pull.sh "$(ID)" "$(CAT)" "$(NAME)"

new: ## Scaffold a new workflow folder  (CAT=<category> NAME=<kebab-case-name>)
	@[ -n "$(CAT)" ] && [ -n "$(NAME)" ] || \
	  (echo "Usage: make new CAT=<category> NAME=<kebab-case-name>" && exit 1)
	@mkdir -p "workflows/$(CAT)/$(NAME)"
	@touch "workflows/$(CAT)/$(NAME)/$(NAME).json"
	@echo "# $(NAME)" > "workflows/$(CAT)/$(NAME)/README.md"
	@echo "## Changelog" > "workflows/$(CAT)/$(NAME)/changelog.md"
	@echo "### v0.1 — $$(date +%Y-%m-%d)" >> "workflows/$(CAT)/$(NAME)/changelog.md"
	@echo "- Initial draft" >> "workflows/$(CAT)/$(NAME)/changelog.md"
	@touch "workflows/$(CAT)/$(NAME)/.env.example"
	@touch "workflows/$(CAT)/$(NAME)/test-data.json"
	@echo "Scaffolded workflows/$(CAT)/$(NAME)/"
