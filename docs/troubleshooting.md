# Troubleshooting

## libvirt: `Permission denied` opening a disk (AppArmor/SELinux)
Keep the pool under `/var/lib/libvirt/images/` (default). For another path on Ubuntu add it to the
AppArmor abstraction, or for a lab only set `security_driver = "none"` in `/etc/libvirt/qemu.conf`
and restart `libvirtd`.

## libvirt: `Failed to connect socket to '/var/run/libvirt/libvirt-sock'`
`sudo systemctl enable --now libvirtd`, and make sure your user is in the `libvirt` group (re-login).

## VM boots but SSH fails
`virsh -c qemu:///system console <vm>`, then `cloud-init status --long`.
Check the network with `virsh -c qemu:///system net-list --all`.

## `cloud-init status` shows an apt error
Early in boot the NAT network may not be ready, so `apt-get update` fails once. The project keeps
package installs out of cloud-init for this reason. SSH access is unaffected.

## `HTTP Error 403` from `pkgs.k8s.io` / `registry.k8s.io` / Docker Hub
These endpoints are blocked from some networks. Run `scripts/03-check-connectivity.sh` inside a VM.
Configure an HTTP proxy (see README, "Restricted networks"). Note: `403` means blocked, not reachable.

## Proxy variable is ignored by Ansible
Files in `group_vars/all/` load alphabetically and later files win. `main.yml` defines
`http_proxy_url: ""`, so the override must sort after it: the file is called `proxy.yml`, not `local.yml`.
Check with `ansible k8s-master-1 -m debug -a "var=http_proxy_url"`.

## `kubeadm init`: `/proc/sys/net/ipv4/ip_forward ... not set to 1`
The sysctl is applied at runtime by the `common` role (not only written to disk). Re-run `make cluster`.

## Calico takes many minutes / nodes stay `NotReady`
Images are pulled through the proxy and can be slow. Watch with `kubectl get pods -A -w`.
The playbook retries for up to 15 minutes before failing.

## `kubectl` from the host hangs
If `HTTP_PROXY` is set in your shell, kubectl sends API requests through it. Use
`NO_PROXY=192.168.110.10 kubectl ...`.

## Start over
`make destroy && make up`
