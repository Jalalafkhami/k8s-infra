# k8s-infra

Fully automated Kubernetes lab on a local KVM host: **Terraform** provisions the network, storage
and VMs; **Ansible** (next phases) bootstraps a kubeadm cluster and add-ons.

> Status: Phase 0 (host setup) and Phase 1 (Terraform infrastructure) – see roadmap below.

## Architecture

```
 Laptop (KVM / libvirt)
 └─ network k8s-lab 192.168.100.0/24 (NAT, static IPs via cloud-init)
    ├─ k8s-master-1  192.168.100.10   control plane
    ├─ k8s-worker-1  192.168.100.21
    └─ k8s-worker-2  192.168.100.22
 Terraform ──▶ VMs + ansible/inventory/hosts.yml ──▶ Ansible ──▶ kubeadm cluster
```

## Prerequisites
Linux host with KVM, libvirt, Terraform >= 1.6, Ansible, kubectl, helm, ~10 GiB free RAM
(shrink the cluster via `terraform.tfvars`). See [docs/phase0-setup.md](docs/phase0-setup.md).

## Quick start

```bash
make prereqs && newgrp libvirt   # once (Ubuntu/Debian)
make ssh-key
make check
make apply                       # creates network, pool, 3 VMs and the Ansible inventory
make inventory
make ssh-master
```

Customize with `terraform/environments/local-kvm/terraform.tfvars` (see the `.example` file).

## Repository layout

| Path | Purpose |
|---|---|
| `terraform/modules/{network,storage,vm}` | Reusable modules |
| `terraform/environments/local-kvm` | Environment wiring + inventory generation |
| `ansible/` | Roles/playbooks (Phase 2+) |
| `scripts/` | Host bootstrap and checks |
| `docs/` | Setup, troubleshooting, ADRs |

## Roadmap
- [x] Phase 0 – host prerequisites
- [x] Phase 1 – Terraform: network, storage, VMs, cloud-init, inventory
- [ ] Phase 2 – Ansible: containerd, kubeadm, CNI
- [ ] Phase 3 – Add-ons: MetalLB, ingress, cert-manager, monitoring
- [ ] Phase 4 – GitOps + CI
- [ ] Phase 5+ – Security, docs, polish
