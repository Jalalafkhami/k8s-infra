# ADR 0002: Keep cloud-init minimal

Status: accepted

## Context
Installing packages from cloud-init on first boot failed intermittently because the network was not
fully ready, leaving `cloud-init status` in an error state.

## Decision
cloud-init only configures the user, SSH key, hostname and static network. All package installation
and configuration is done by Ansible.

## Consequences
- Boot does not depend on internet access.
- Ansible tasks can retry and give clear failure output.
- The inventory can be generated from Terraform state and used right away.
