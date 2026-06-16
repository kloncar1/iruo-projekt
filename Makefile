# =============================================================================
# Makefile — IRUO TechSprint (multi-cloud Terraform)
# Provjere: statika i logika, terraform testovi, procjena troška
# =============================================================================
SHELL := /bin/bash
CSV   ?= data/users.csv
ROOTS := azure openstack

.DEFAULT_GOAL := help
.PHONY: help init fmt validate lint test scan csv-check rbac-check cost verify clean

help: ## Prikaži dostupne ciljeve
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
	  awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-12s\033[0m %s\n",$$1,$$2}'

init: ## terraform init u svim rootovima (bez backenda)
	@for r in $(ROOTS); do echo "== init $$r =="; terraform -chdir=$$r init -backend=false -input=false; done

fmt: ## [A] Provjera formatiranja koda
	terraform fmt -recursive -check -diff

validate: ## [B] terraform validate u svim rootovima
	@for r in $(ROOTS); do echo "== validate $$r =="; terraform -chdir=$$r validate; done

lint: ## [B] tflint (provider rulesetovi)
	@for r in $(ROOTS); do echo "== tflint $$r =="; ( cd $$r && tflint --recursive ); done

test: ## [B] terraform test — glavni dokaz ispravnosti
	@for r in $(ROOTS); do echo "== test $$r =="; terraform -chdir=$$r test -var="users_csv=$(abspath $(CSV))"; done

scan: ## [A] trivy sigurnosno skeniranje IaC-a
	trivy config --quiet .

csv-check: ## [A] Logika CSV->resursi bez Terraforma
	bash scripts/verify_csv_logic.sh $(CSV)

rbac-check: ## [A] Least-privilege provjera RBAC dodjela
	bash scripts/verify_least_privilege.sh azure

cost: ## [C] infracost mjesečni trošak Azure-a
	infracost breakdown --path azure

verify: fmt validate lint test scan csv-check rbac-check ## Cijeli skup provjera

clean: ## Počisti generirane datoteke
	rm -rf $(addsuffix /.terraform,$(ROOTS)) *.plan plan.json
