#!/usr/bin/env bash
# Verifies the host is ready for the project.
set -uo pipefail
fail=0
ok()  { printf '  [ OK ] %s\n' "$1"; }
bad() { printf '  [FAIL] %s\n' "$1"; fail=1; }

echo "Hardware / KVM"
grep -Eq '(vmx|svm)' /proc/cpuinfo && ok "CPU virtualization flags" || bad "no vmx/svm flag (enable VT-x/AMD-V in BIOS)"
[ -e /dev/kvm ] && ok "/dev/kvm exists" || bad "/dev/kvm missing"

echo "Libvirt"
if virsh -c qemu:///system list >/dev/null 2>&1; then ok "virsh can talk to qemu:///system"
else bad "virsh cannot connect (is libvirtd running? are you in the libvirt group? re-login needed?)"; fi

echo "Tools"
declare -A VCMD=(
  [terraform]="terraform version"
  [ansible]="ansible --version"
  [kubectl]="kubectl version --client"
  [helm]="helm version --short"
  [jq]="jq --version"
  [git]="git --version"
  [make]="make --version"
)
for t in terraform ansible kubectl helm jq git make; do
  if command -v "$t" >/dev/null; then ok "$t: $(${VCMD[$t]} 2>/dev/null | head -1)"
  else bad "$t not installed"; fi
done

echo "SSH key"
[ -f "$HOME/.ssh/k8s-lab" ] && [ -f "$HOME/.ssh/k8s-lab.pub" ] && ok "~/.ssh/k8s-lab(.pub)" || bad "missing, run: make ssh-key"

echo "Resources"
mem_gb=$(awk '/MemAvailable/ {printf "%d", $2/1024/1024}' /proc/meminfo)
echo "  Available RAM: ${mem_gb} GiB (default cluster needs ~10 GiB)"
df -h /var/lib/libvirt 2>/dev/null | tail -1 | awk '{print "  Free disk on /var/lib/libvirt: " $4}'

exit $fail
