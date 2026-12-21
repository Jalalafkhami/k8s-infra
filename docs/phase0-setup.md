# Phase 0 – Host setup

Tested target: Ubuntu 22.04/24.04 host with an x86_64 CPU with VT-x/AMD-V.

```bash
make prereqs     # KVM, libvirt, terraform, ansible, kubectl, helm
newgrp libvirt   # or log out/in
make ssh-key
make check
```

Manual setup on other distros (Fedora/Arch): install `qemu-kvm`, `libvirt`, `virt-install`,
start `libvirtd`, add your user to the `libvirt` group, then install Terraform/Ansible/kubectl/helm
from upstream packages.
