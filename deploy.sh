#!/bin/bash
# Deploy this repo's docker stack to the NAS.
# Reads NAS connection vars from .env. See .env.example for the full list.
#   ./deploy.sh           sync + tear down old stack + bring up new stack
#   ./deploy.sh --check   show live container status and exit
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/scripts/lib.sh"

load_nas_env

STACK_CONTAINERS=$(get_env_var STACK_CONTAINERS)
if [ -z "$STACK_CONTAINERS" ]; then
  echo "ERROR: STACK_CONTAINERS not set in .env"
  echo "       Set it to a space-separated list, e.g. STACK_CONTAINERS=\"orchestrator report-server\""
  exit 1
fi

SSH=$(nas_ssh_cmd)
SUDO=$(nas_sudo_prefix)

build_ps_filters() {
  local filters=""
  for c in $STACK_CONTAINERS; do
    filters+=" --filter 'name=$c'"
  done
  echo "$filters"
}
PS_FILTERS=$(build_ps_filters)

CHECK_ONLY=false
for arg in "$@"; do
  case "$arg" in
    --check) CHECK_ONLY=true ;;
  esac
done

# ── --check: show live container status and exit ──────────────────────────────
if [ "$CHECK_ONLY" = true ]; then
  echo "Container status on NAS:"
  eval $SSH \"$SUDO docker ps $PS_FILTERS --format \'table {{.Names}}\\t{{.Status}}\'\"
  exit 0
fi

# ── Step 1: Sync ──────────────────────────────────────────────────────────────
echo "Syncing $SCRIPT_DIR → $NAS_USER@$NAS_HOST:$NAS_DEPLOY_PATH"
rsync -avz -e "ssh -p $NAS_PORT" \
  --exclude='.git' \
  --exclude='node_modules' \
  --exclude='.env.example' \
  "$SCRIPT_DIR/" \
  "$NAS_USER@$NAS_HOST:$NAS_DEPLOY_PATH/"

# ── Step 1.5: Ensure data directories exist and sync report ───────────────────
echo "Ensuring data directories on NAS..."
$SSH "$SUDO mkdir -p $NAS_DEPLOY_PATH/data/snapshots $NAS_DEPLOY_PATH/data/report $NAS_DEPLOY_PATH/data/logs"

echo "Syncing report to NAS..."
rsync -avz -e "ssh -p $NAS_PORT" \
  "$SCRIPT_DIR/report/" \
  "$NAS_USER@$NAS_HOST:$NAS_DEPLOY_PATH/data/report/"

# ── Step 2: Take down existing stack ──────────────────────────────────────────
echo "Taking down existing stack on NAS..."
$SSH "$SUDO sh -c 'cd $NAS_DEPLOY_PATH && docker compose down; docker rm -f $STACK_CONTAINERS 2>/dev/null || true'"

# ── Step 3: Poll until all containers are gone ────────────────────────────────
echo "Waiting for containers to stop..."
ELAPSED=0
POLL_INTERVAL=3
TIMEOUT=30
while [ $ELAPSED -lt $TIMEOUT ]; do
  RUNNING=$(eval $SSH \"$SUDO docker ps $PS_FILTERS --format \'{{.Names}}\'\" 2>/dev/null | tr -d '[:space:]')
  if [ -z "$RUNNING" ]; then
    echo "All containers stopped."
    break
  fi
  sleep $POLL_INTERVAL
  ELAPSED=$((ELAPSED + POLL_INTERVAL))
done

if [ $ELAPSED -ge $TIMEOUT ]; then
  echo "WARNING: containers may still be running after ${TIMEOUT}s — check manually."
fi

# ── Step 4: Bring up the stack ────────────────────────────────────────────────
echo "Bringing up the stack..."
$SSH "$SUDO sh -c 'cd $NAS_DEPLOY_PATH && docker compose up -d --build'"

# ── Step 5: Verify stack is up ────────────────────────────────────────────────
echo "Verifying stack..."
sleep 3
CONTAINERS=$(eval $SSH \"$SUDO docker ps $PS_FILTERS --format \'table {{.Names}}\\t{{.Status}}\'\")

if [ -z "$CONTAINERS" ]; then
  echo "ERROR: containers did not start. Check NAS logs with: ./deploy.sh --check"
  exit 1
fi

echo "Stack is up:"
echo "$CONTAINERS"
echo ""
echo "Deployment complete."
