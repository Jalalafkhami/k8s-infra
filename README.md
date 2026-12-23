# k8s-infra

Fully automated, reproducible Kubernetes lab on a single KVM host.
**Terraform** provisions the network, storage and VMs; **Ansible** turns them into a
kubeadm-based cluster with containerd and Calico. One command goes from nothing to a working cluster.

<!-- TODO: add screenshot/GIF of `make up` and `kubectl get nodes -o wide` here -->

## Architecture

```
 Host (KVM / libvirt)
 └─ libvirt network "k8s-lab"  192.168.110.0/24  (NAT, static IPs via cloud-init)
    ├─ k8s-master-1  192.168.110.10   control plane
    ├─ k8s-worker-1  192.168.110.21   worker
    └─ (k8s-worker-2 192.168.110.22   optional, add one line to `nodes`)

 Terraform ──▶ VMs + ansible/inventory/hosts.yml ──▶ Ansible ──▶ kubeadm cluster + Calico
```

Pod network `10.244.0.0/16`, service network `10.96.0.0/12`.

## Stack

| Component | Version | Notes |
|---|---|---|
| Ubuntu cloud image | 24.04 LTS (noble) | downloaded once, VMs are copy-on-write clones |
| Terraform | >= 1.6 | provider `dmacvicar/libvirt` `~> 0.8.3` |
| Ansible | ansible-core | only `ansible.builtin` modules, no extra collections |
| Kubernetes | 1.37.x (kubeadm) | minor version pinned, packages held |
| containerd | Ubuntu package | `SystemdCgroup = true`, pause image synced with kubeadm |
| CNI | Calico v3.32.2 | Tigera operator, VXLAN |

## Prerequisites

Linux host with KVM (VT-x/AMD-V), libvirt, Terraform, Ansible, kubectl, helm and about
8 GiB of free RAM for the default 1 master + 1 worker layout. Details: [docs/phase0-setup.md](docs/phase0-setup.md).

```bash
make prereqs     # Ubuntu/Debian only; installs everything
newgrp libvirt   # apply group membership (or log out/in)
make ssh-key     # creates ~/.ssh/k8s-lab
make check       # verifies the host
```

## Quick start

```bash
make up          # terraform apply + ansible-playbook
```

or step by step:

```bash
make apply       # network, storage pool, VMs, Ansible inventory
make ping        # Ansible connectivity check
make cluster     # bootstrap Kubernetes
```

Use the cluster from your host:

```bash
export KUBECONFIG=$PWD/kubeconfig/admin.conf
kubectl get nodes -o wide
```

Tear everything down with `make destroy`.

## Configuration

| What | Where |
|---|---|
| Node count / size / IPs | `nodes` variable in `terraform/environments/local-kvm/terraform.tfvars` (see `.example`) |
| Network CIDR, image URL, pool path | `terraform/environments/local-kvm/variables.tf` |
| Kubernetes minor version, CIDRs, Calico version | `ansible/inventory/group_vars/all/main.yml` |
| HTTP proxy (optional) | `ansible/inventory/group_vars/all/proxy.yml` (git-ignored) |

Example `tfvars` for a smaller host:

```hcl
nodes = {
  "k8s-master-1" = { role = "master", vcpu = 2, memory = 3072, disk_gb = 25, host_number = 10 }
  "k8s-worker-1" = { role = "worker", vcpu = 2, memory = 2560, disk_gb = 25, host_number = 21 }
}
```

Adding a worker is one more line plus `make apply && make cluster`.

### Restricted networks / HTTP proxy

Some registries (`pkgs.k8s.io`, `registry.k8s.io`, Docker Hub, ghcr.io) are blocked in some regions.
If the VMs cannot reach them directly, run an HTTP proxy on the host that listens on the libvirt bridge
address, then:

```bash
cp ansible/inventory/group_vars/all/proxy.yml.example ansible/inventory/group_vars/all/proxy.yml
# set http_proxy_url: "http://192.168.110.1:<port>"
```

The proxy is applied to apt, containerd (systemd drop-in) and downloads. Cluster-internal traffic is
excluded through `no_proxy`. Without `proxy.yml` everything connects directly.
`scripts/03-check-connectivity.sh [proxy_url]` shows which endpoints are reachable.
See [ADR 0001](docs/adr/0001-optional-http-proxy.md).

## Repository layout

| Path | Purpose |
|---|---|
| `terraform/modules/{network,storage,vm}` | Reusable modules |
| `terraform/environments/local-kvm` | Environment wiring and Ansible inventory generation |
| `ansible/roles/common` | swap, kernel modules, sysctl, base packages, apt proxy |
| `ansible/roles/kubeadm` | pinned kubelet/kubeadm/kubectl, package holds |
| `ansible/roles/containerd` | runtime configuration |
| `ansible/roles/control_plane` | `kubeadm init`, kubeconfig export |
| `ansible/roles/cni` | Calico via Tigera operator |
| `ansible/roles/worker` | `kubeadm join` |
| `ansible/playbooks/site.yml` | End-to-end playbook |
| `scripts/` | Host bootstrap and checks |
| `docs/` | Setup, troubleshooting, ADRs |

## Design notes

- **Idempotent**: re-running `make cluster` on a finished cluster should report `changed=0`.
- **cloud-init stays minimal** (user, SSH key, hostname, network). Package installs are done by Ansible,
  which can retry and reports failures clearly. See [ADR 0002](docs/adr/0002-minimal-cloud-init.md).
- **Pod CIDR `10.244.0.0/16`**: Calico's default `192.168.0.0/16` would overlap the node network.
  See [ADR 0003](docs/adr/0003-pod-cidr.md).
- **Versions are pinned** (Kubernetes minor, Calico, Terraform provider) and Kubernetes packages are held.
- **No secrets in git**: kubeconfig, Terraform state, generated inventory and proxy settings are git-ignored.

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md).

## Roadmap

- [x] Phase 0: host prerequisites
- [x] Phase 1: Terraform (network, storage, VMs, cloud-init, inventory)
- [x] Phase 2: Ansible (containerd, kubeadm, Calico)
- [ ] Phase 3: add-ons (MetalLB, ingress-nginx, metrics-server, cert-manager, monitoring)
- [ ] Phase 4: GitOps (Argo CD) and CI (fmt/validate/lint)
- [ ] Phase 5+: security hardening, backups, docs polish
