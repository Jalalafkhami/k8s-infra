TF_DIR := terraform/environments/local-kvm
SSH_KEY := $(HOME)/.ssh/k8s-lab

.DEFAULT_GOAL := help
.PHONY: help prereqs check ssh-key init fmt validate plan apply destroy inventory ssh-master

help: ## Show this help
	awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

prereqs: ## Install host prerequisites (Ubuntu/Debian)
	./scripts/00-install-prereqs.sh

check: ## Verify host prerequisites
	./scripts/01-check-prereqs.sh

ssh-key: ## Generate the project SSH key (~/.ssh/k8s-lab)
	./scripts/02-gen-ssh-key.sh

init: ## terraform init
	terraform -chdir=$(TF_DIR) init

fmt: ## terraform fmt (recursive)
	terraform fmt -recursive terraform

validate: init ## terraform validate
	terraform -chdir=$(TF_DIR) validate

plan: init ## terraform plan
	terraform -chdir=$(TF_DIR) plan

apply: init ## Create network, storage and VMs (+ Ansible inventory)
	terraform -chdir=$(TF_DIR) apply

destroy: ## Destroy everything
	terraform -chdir=$(TF_DIR) destroy

inventory: ## Show generated Ansible inventory
	cat ansible/inventory/hosts.yml

ssh-master: ## SSH into the control-plane node
	ssh -i $(SSH_KEY) -o StrictHostKeyChecking=no ubuntu@$$(terraform -chdir=$(TF_DIR) output -json nodes | jq -r 'to_entries[] | select(.value.role=="master") | .value.ip' | head -1)

.PHONY: ping cluster up
ping: ## Ansible ping all nodes
	cd ansible && ansible all -m ping
cluster: ## Bootstrap Kubernetes with Ansible
	cd ansible && ansible-playbook playbooks/site.yml
up: apply cluster ## Terraform + Ansible end to end
