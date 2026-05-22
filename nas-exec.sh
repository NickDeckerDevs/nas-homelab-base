#!/bin/bash
# Run a command inside the orchestrator container on the NAS.
#   ./nas-exec.sh <command...>
#   ./nas-exec.sh node main.js --manual
#   ./nas-exec.sh sh -c 'ls /data/logs'
#
# Pass -c <container> as the first arg to target a different container:
#   ./nas-exec.sh -c report-server sh -c 'ls /usr/share/nginx/html'
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/scripts/lib.sh"

load_nas_env

CONTAINER="orchestrator"
if [ "$1" = "-c" ]; then
  CONTAINER="$2"
  shift 2
fi

if [ $# -eq 0 ]; then
  echo "Usage: $0 [-c <container>] <command...>"
  exit 1
fi

SSH=$(nas_ssh_cmd)
SUDO=$(nas_sudo_prefix)

# Quote each arg so spaces/special chars survive the remote shell.
REMOTE_CMD=""
for arg in "$@"; do
  REMOTE_CMD+=" $(printf '%q' "$arg")"
done

$SSH "$SUDO docker exec $CONTAINER$REMOTE_CMD"
