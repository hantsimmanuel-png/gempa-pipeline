#!/bin/bash
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
DATE=$(date +%F)
RAW=$BASE/data/raw/$DATE
mkdir -p "$RAW"

bash $BASE/scripts/check_network.sh

curl -fsS --retry 3 --max-time 30 \
  https://data.bmkg.go.id/DataMKG/TEWS/gempaterkini.json \
  -o "$RAW/gempa_$(date +%H%M%S).json"

cp /var/log/apache2/access.log "$RAW/access.log" 2>/dev/null \
  || echo "[WARN] access.log tidak bisa dibaca"
echo "[OK] Ingest selesai: $RAW"
