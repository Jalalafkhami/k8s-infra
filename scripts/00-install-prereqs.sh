#!/usr/bin/env bash
# Installs KVM/libvirt, Terraform, Ansible, kubectl, helm on Ubuntu/Debian.
set -euo pipefail

# Kubernetes client repo minor version (kubectl). Check kubernetes.io for supported releases.
K8S_MINOR="${K8S_MINOR:-v1.34}"

if ! command -v apt-get >/dev/null; then
  echo "This script supports Ubuntu/Debian only. See docs/phase0-setup.md for manual steps." >&2
  exit 1
fi

echo ">>> Base packages + KVM/libvirt"
sudo apt-get update
sudo apt-get install -y qemu-kvm libvirt-daemon-system libvirt-clients virtinst \
  bridge-utils genisoimage cpu-checker curl gnupg lsb-release jq git make \
  apt-transport-https ca-certificates ansible
sudo systemctl enable --now libvirtd
sudo usermod -aG libvirt,kvm "$USER"

if ! command -v terraform >/dev/null; then
  echo ">>> Terraform (HashiCorp apt repo)"
  curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
    | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null
  sudo apt-get update && sudo apt-get install -y terraform
fi

if ! command -v kubectl >/dev/null; then
  echo ">>> kubectl ${K8S_MINOR}"
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/Release.key" | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
  echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/ /" \
    | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
  sudo apt-get update && sudo apt-get install -y kubectl
fi

if ! command -v helm >/dev/null; then
  echo ">>> helm"
  curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

echo
echo "Done. Log out and back in (or run: newgrp libvirt) so group changes apply."
echo "Then run: make check"
