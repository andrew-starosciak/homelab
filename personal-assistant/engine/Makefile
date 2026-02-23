.PHONY: help init plan apply provision deploy ssh destroy clean

TERRAFORM_DIR := terraform
ANSIBLE_DIR := ansible

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

init: ## Initialize Terraform and Ansible
	terraform -chdir=$(TERRAFORM_DIR) init
	@if [ -f $(ANSIBLE_DIR)/requirements.yml ]; then \
		ansible-galaxy install -r $(ANSIBLE_DIR)/requirements.yml; \
	fi

plan: ## Preview Terraform changes
	terraform -chdir=$(TERRAFORM_DIR) plan

apply: ## Apply Terraform (creates infra + generates Ansible inventory)
	terraform -chdir=$(TERRAFORM_DIR) apply

provision: ## Run Ansible playbook to configure the instance
	ANSIBLE_CONFIG=$(ANSIBLE_DIR)/ansible.cfg ansible-playbook $(ANSIBLE_DIR)/playbook.yml

deploy: apply provision ## Apply infra then provision (full deploy)

ssh: ## SSH into the NanoClaw instance
	@IP=$$(terraform -chdir=$(TERRAFORM_DIR) output -raw public_ip 2>/dev/null); \
	KEY=$$(terraform -chdir=$(TERRAFORM_DIR) output -raw key_name 2>/dev/null || echo "nanoclaw-key"); \
	if [ -z "$$IP" ]; then echo "Error: no instance found. Run 'make apply' first."; exit 1; fi; \
	ssh -i "$$HOME/.ssh/$$KEY.pem" ubuntu@$$IP

destroy: ## Destroy all infrastructure (with confirmation)
	@echo "WARNING: This will destroy all NanoClaw infrastructure."
	@read -p "Type 'yes' to confirm: " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		terraform -chdir=$(TERRAFORM_DIR) destroy; \
	else \
		echo "Aborted."; \
	fi

clean: ## Remove local generated files
	rm -f $(ANSIBLE_DIR)/inventory/hosts.yml
	@echo "Cleaned generated inventory."
