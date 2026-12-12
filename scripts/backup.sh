#!/bin/bash
# Backup data bersih ke user/VM lain lewat rsync + SSH key
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
DEST_USER=${DEST_USER:-backupuser}
DEST_HOST=${DEST_HOST:-localhost}
DEST_DIR=${DEST_DIR:-/home/backupuser/backup}

rsync -az \
  -e "ssh -i $HOME/.ssh/id_ed25519 -o BatchMode=yes -o StrictHostKeyChecking=accept-new" \
  "$BASE/data/clean/" "$DEST_USER@$DEST_HOST:$DEST_DIR/clean/"
echo "[$(date '+%F %T')] [OK] Backup ke $DEST_USER@$DEST_HOST:$DEST_DIR selesai"
