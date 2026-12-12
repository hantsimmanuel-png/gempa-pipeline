#!/bin/bash
# Menjalankan seluruh tahap pipeline secara berurutan; berhenti di tahap yang gagal
set -uo pipefail
BASE=${BASE:-/opt/pipeline}
for S in ingest clean archive generate_dashboard; do
  echo "[$(date '+%F %T')] >> $S"
  if ! "$BASE/scripts/$S.sh"; then
    echo "[$(date '+%F %T')] [GAGAL] tahap $S"
    exit 1
  fi
done
echo "[$(date '+%F %T')] [OK] pipeline selesai"
