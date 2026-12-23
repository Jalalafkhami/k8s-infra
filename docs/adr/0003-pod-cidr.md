# ADR 0003: Pod CIDR 10.244.0.0/16

Status: accepted

## Context
Calico's example manifests use `192.168.0.0/16` for pods. The lab node network is
`192.168.110.0/24`, which falls inside that range and would cause routing conflicts.

## Decision
Use `10.244.0.0/16` for pods (`pod_cidr`) and the kubeadm default `10.96.0.0/12` for services.
The Calico `Installation` resource is rendered from `pod_cidr`.

## Consequences
Pod and node networks are disjoint. Changing `network_cidr` in Terraform requires updating
`node_cidr` in `ansible/inventory/group_vars/all/main.yml`.
