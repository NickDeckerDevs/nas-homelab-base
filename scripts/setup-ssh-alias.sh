#!/bin/bash
# Idempotently add a `Host nas` block to ~/.ssh/config so `ssh nas` works.
# Reads NAS_HOST / NAS_PORT / NAS_USER from .env.
#
# Run once per workstation:
#   ./scripts/setup-ssh-alias.sh
#
# Skips silently if a `Host nas` block already exists.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/lib.sh"

load_nas_env

SSH_CONFIG="$HOME/.ssh/config"
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
touch "$SSH_CONFIG"
chmod 600 "$SSH_CONFIG"

if grep -qE '^[[:space:]]*Host[[:space:]]+nas([[:space:]]|$)' "$SSH_CONFIG"; then
  echo "✓ Host nas already present in $SSH_CONFIG — nothing to do."
  echo "  Test it: ssh nas"
  exit 0
fi

cat >> "$SSH_CONFIG" <<EOF

# Added by nas-homelab-base/scripts/setup-ssh-alias.sh
Host nas
    HostName $NAS_HOST
    Port $NAS_PORT
    User $NAS_USER
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
EOF

echo "✓ Appended Host nas block to $SSH_CONFIG"
echo ""
echo "Next steps:"
echo "  1. Generate an SSH key if you don't have one:"
echo "       ssh-keygen -t ed25519 -C \"$(whoami)@$(hostname)\""
echo "  2. Upload ~/.ssh/id_ed25519.pub to the NAS via ADM: Account → SSH Keys → paste."
echo "  3. Test passwordless login: ssh nas"
