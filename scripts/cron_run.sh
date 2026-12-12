#!/bin/bash
# Dijalankan cron: menjalankan pipeline, mencatat log eksekusi dan penggunaan resource
umask 027
export TERM=${TERM:-dumb}
BASE=${BASE:-/opt/pipeline}
LOG=$BASE/logs/pipeline.log
RES=$BASE/logs/resource.log
mkdir -p "$BASE/logs"

START=$(date +%s)
echo "[$(date '+%F %T')] START pipeline" >> "$LOG"

if [ -x "$BASE/scripts/run_pipeline.sh" ]; then
  "$BASE/scripts/run_pipeline.sh" >> "$LOG" 2>&1 && RC=0 || RC=$?
else
  ( "$BASE/scripts/ingest.sh" && "$BASE/scripts/clean.sh" \
    && "$BASE/scripts/archive.sh" && "$BASE/scripts/generate_dashboard.sh" ) >> "$LOG" 2>&1 && RC=0 || RC=$?
fi

END=$(date +%s)
if [ "$RC" -eq 0 ]; then STATUS=SUCCESS; else STATUS=FAILED; fi
echo "[$(date '+%F %T')] END status=$STATUS rc=$RC durasi=$((END-START))s" >> "$LOG"
echo "$STATUS $(date '+%F %T')" > "$BASE/logs/last_status"

# Catat penggunaan resource (ps dan top)
{
  echo "=== $(date '+%F %T') ==="
  ps -eo pid,user,pcpu,pmem,etime,comm --sort=-pcpu | head -6
  top -b -n1 | sed -n '1,5p'
  df -h "$BASE" | tail -1
} >> "$RES" 2>&1

# Perbarui halaman status kesehatan
[ -x "$BASE/scripts/health_check.sh" ] && "$BASE/scripts/health_check.sh" >> "$LOG" 2>&1
exit "$RC"
