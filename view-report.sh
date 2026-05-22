#!/bin/bash
# Sync the report directory from the NAS and open it in the default browser.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/scripts/lib.sh"

load_nas_env

LOCAL_REPORT="$SCRIPT_DIR/report/index.html"

echo "Pulling latest report from NAS..."
rsync -avz -e "ssh -p $NAS_PORT" \
  --delete \
  "$NAS_USER@$NAS_HOST:$NAS_DEPLOY_PATH/data/report/" \
  "$SCRIPT_DIR/report/"

echo "Report synced to: $LOCAL_REPORT"

if command -v open >/dev/null 2>&1; then
  open "$LOCAL_REPORT"
elif command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$LOCAL_REPORT"
else
  echo "Open this file in your browser: $LOCAL_REPORT"
fi
