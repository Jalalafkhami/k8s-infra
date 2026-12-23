# ADR 0001: Optional HTTP proxy for the VMs

Status: accepted

## Context
Several upstream endpoints needed for a kubeadm cluster (`pkgs.k8s.io`, `registry.k8s.io`, Docker Hub,
ghcr.io) are unreachable from some networks and return `403` or time out.

## Decision
Add an optional `http_proxy_url` Ansible variable (empty by default). When set, the `common`,
`kubeadm`, `containerd` and `cni` roles apply it to apt, file downloads and a containerd systemd drop-in.
`no_proxy` always contains the node, pod and service CIDRs plus `.svc` and `.cluster.local`, so
in-cluster traffic never goes through the proxy. The override lives in a git-ignored `proxy.yml`.

## Consequences
- The project works unchanged on unrestricted networks.
- The proxy must listen on an address reachable from the libvirt bridge (not only `127.0.0.1`).
- Image pulls through a proxy can be slow; a local pull-through registry cache is a possible follow-up.
