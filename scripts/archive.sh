#!/bin/bash
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
DAYS=${DAYS:-3}          # arsipkan data berumur 3 hari atau lebih
for TYPE in raw clean; do
  find $BASE/data/$TYPE -mindepth 1 -maxdepth 1 -type d -mtime +$((DAYS-1)) | while read -r D; do
    tar -czf "$BASE/data/archive/${TYPE}_$(basename "$D").tar.gz" -C "$(dirname "$D")" "$(basename "$D")" && rm -rf "$D"
  done
done
echo "[OK] Arsip selesai"
