#!/usr/bin/env bash
set -euo pipefail
KEY="$HOME/.ssh/k8s-lab"
if [ -f "$KEY" ]; then echo "Key already exists: $KEY"; exit 0; fi
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
ssh-keygen -t ed25519 -f "$KEY" -N "" -C "k8s-lab"
echo "Created $KEY and $KEY.pub"
