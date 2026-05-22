#!/bin/bash
# Shared helpers for deploy.sh and the connection scripts.
# Source this from another script: . "$(dirname "$0")/scripts/lib.sh"   (when run from repo root)
#                              or: . "$(dirname "$0")/lib.sh"           (when run from scripts/)

# Resolve repo root regardless of which script sourced us.
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$LIB_DIR/.." && pwd)"
ENV_FILE="$REPO_ROOT/.env"

# Read a single var from .env without sourcing the whole file.
# Strips surrounding quotes, trailing `# comment` (when preceded by whitespace),
# and trailing whitespace. Returns empty string if missing.
get_env_var() {
  [ -f "$ENV_FILE" ] || return 0
  grep "^$1=" "$ENV_FILE" \
    | head -n1 \
    | cut -d'=' -f2- \
    | sed -E 's/[[:space:]]+#.*$//' \
    | sed -E 's/[[:space:]]+$//' \
    | tr -d "'\""
}

# Require .env to exist and abort with a clear message if it doesn't.
require_env_file() {
  if [ ! -f "$ENV_FILE" ]; then
    echo "ERROR: .env not found at $ENV_FILE"
    echo "       Copy .env.example to .env and fill in your NAS connection details."
    exit 1
  fi
}

# Load NAS_HOST, NAS_PORT, NAS_USER, NAS_DEPLOY_PATH, SYSOP_SSH into the current shell.
# Exits with a listing of missing vars if any are blank or still contain placeholder <...> values.
load_nas_env() {
  require_env_file
  NAS_HOST=$(get_env_var NAS_HOST)
  NAS_PORT=$(get_env_var NAS_PORT)
  NAS_USER=$(get_env_var NAS_USER)
  NAS_DEPLOY_PATH=$(get_env_var NAS_DEPLOY_PATH)
  SYSOP_SSH=$(get_env_var SYSOP_SSH)

  local missing=()
  for var in NAS_HOST NAS_PORT NAS_USER NAS_DEPLOY_PATH SYSOP_SSH; do
    local val="${!var}"
    if [ -z "$val" ] || [[ "$val" == *"<"* ]]; then
      missing+=("$var")
    fi
  done

  if [ ${#missing[@]} -gt 0 ]; then
    echo "ERROR: missing or placeholder values in .env:"
    for v in "${missing[@]}"; do echo "  $v"; done
    exit 1
  fi
}

# Echoes the ssh command (with port) for the configured NAS. Use as: $(nas_ssh_cmd) "command"
nas_ssh_cmd() {
  echo "ssh -p $NAS_PORT $NAS_USER@$NAS_HOST"
}

# Echoes a sudo-piped-password prefix for running root commands on the NAS over SSH.
nas_sudo_prefix() {
  echo "echo $(printf '%q' "$SYSOP_SSH") | sudo -S"
}
