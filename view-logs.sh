#!/bin/bash
# View orchestrator logs from the NAS.
#   ./view-logs.sh              print today's log file
#   ./view-logs.sh --follow     follow live stdout from the orchestrator container
#   ./view-logs.sh YYYY-MM-DD   print a specific day's log file
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/scripts/lib.sh"

load_nas_env

SSH=$(nas_ssh_cmd)
SUDO=$(nas_sudo_prefix)

if [ "$1" = "--follow" ] || [ "$1" = "-f" ]; then
  exec $SSH "$SUDO docker logs -f orchestrator"
fi

DATE="${1:-$(date +%F)}"
LOG_PATH="$NAS_DEPLOY_PATH/data/logs/$DATE.log"

echo "Log: $LOG_PATH"
echo "──────────────────────────────────────────────────────────"
$SSH "$SUDO cat $LOG_PATH 2>/dev/null || echo '(no log for $DATE)'"
