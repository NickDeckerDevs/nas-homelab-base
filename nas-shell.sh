#!/bin/bash
# Open an interactive SSH session on the NAS using the values from .env.
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/scripts/lib.sh"

load_nas_env

exec ssh -p "$NAS_PORT" "$NAS_USER@$NAS_HOST"
