#!/bin/bash
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
DATE=$(date +%F)
RAW=$BASE/data/raw/$DATE
OUT=$BASE/data/clean/$DATE
mkdir -p "$OUT"

LATEST=$(ls -t "$RAW"/gempa_*.json | head -1)

# CSV bersih: koma dalam wilayah dibuang, spasi ganda dirapikan (sed)
echo "datetime,magnitude,kedalaman_km,lintang,bujur,wilayah" > "$OUT/gempa.csv"
jq -r '[.Infogempa.gempa] | flatten | .[] |
  [.DateTime, .Magnitude, (.Kedalaman|gsub(" km";"")), .Lintang, .Bujur, (.Wilayah|gsub(",";" "))]
  | join(",")' "$LATEST" | sed 's/  */ /g' | sort -u >> "$OUT/gempa.csv"

# Ringkasan statistik
awk -F',' 'NR>1 {n++; s+=$2; if($2+0>max+0){max=$2; w=$6}; d+=$3}
  END {printf "Jumlah gempa       : %d\nMagnitudo rata-rata: %.2f\nMagnitudo tertinggi: %s (%s)\nKedalaman rata-rata: %.1f km\n", n, s/n, max, w, d/n}' \
  "$OUT/gempa.csv" > "$OUT/ringkasan.txt"

# Statistik access log
if [ -f "$RAW/access.log" ]; then
  { echo "== Top 5 IP =="
    { grep -v '^$' "$RAW/access.log" || true; } | awk '{print $1}' | sort | uniq -c | sort -rn | head -5 | sed 's/^ *//'
    echo "== Status HTTP =="
    awk '{print $9}' "$RAW/access.log" | { grep -E '^[0-9]{3}$' || true; } | sort | uniq -c | sort -rn | sed 's/^ *//'
  } > "$OUT/log_summary.txt"
fi
echo "[OK] Clean selesai: $OUT"
