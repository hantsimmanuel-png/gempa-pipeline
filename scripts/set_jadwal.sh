#!/bin/bash
# Atur interval cron pipeline.  Pakai: sudo set_jadwal.sh <menit 1-59> [--dry]
#   sudo set_jadwal.sh 1     -> mode demo (tiap 1 menit)
#   sudo set_jadwal.sh 15    -> mode normal (tiap 15 menit)
set -euo pipefail
MENIT=${1:-15}
BASE=${BASE:-/opt/pipeline}
FILE=$BASE/config/crontab.txt
if ! [[ "$MENIT" =~ ^[0-9]+$ ]] || [ "$MENIT" -lt 1 ] || [ "$MENIT" -gt 59 ]; then
  echo "Pakai: $0 <1-59> [--dry]"; exit 1
fi

CONTENT="PATH=/usr/local/bin:/usr/bin:/bin
# Pipeline tiap $MENIT menit
*/$MENIT * * * * $BASE/scripts/cron_run.sh
# Backup tiap 15 menit
5,20,35,50 * * * * $BASE/scripts/backup.sh >> $BASE/logs/backup.log 2>&1"

if [ "${2:-}" = "--dry" ]; then echo "$CONTENT"; exit 0; fi

printf '%s\n' "$CONTENT" > "$FILE"
chown pipeline:pipeline "$FILE"
chmod 640 "$FILE"
crontab -u pipeline "$FILE"
echo "[OK] Jadwal pipeline: tiap $MENIT menit"
crontab -u pipeline -l
