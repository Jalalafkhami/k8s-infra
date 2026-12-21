# Troubleshooting

## `Permission denied` when libvirt opens the disk (AppArmor/SELinux)
Keep the pool under `/var/lib/libvirt/images/` (default). If you use another path on Ubuntu,
either add it to the AppArmor abstraction or, for a lab only, set `security_driver = "none"`
in `/etc/libvirt/qemu.conf` and restart `libvirtd`.

## `Failed to connect socket to '/var/run/libvirt/libvirt-sock'`
`sudo systemctl enable --now libvirtd` and make sure you are in the `libvirt` group (re-login).

## VM boots but SSH does not work
`virsh -c qemu:///system console <vm>` and check `cloud-init status --long`.
Check the network with `virsh -c qemu:///system net-list --all`.

## Re-run from scratch
`make destroy && make apply`
