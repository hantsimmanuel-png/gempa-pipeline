#!/bin/bash
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
WEB=${WEB:-/var/www/html}
DATE=$(date +%F)
CLEAN=$BASE/data/clean/$DATE

mkdir -p "$WEB/data"
cp "$CLEAN/gempa.csv" "$WEB/data/gempa.csv"

esc() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }

ROWS=$(tail -n +2 "$CLEAN/gempa.csv" | sort -t',' -k1,1r | awk -F',' '{printf "<tr><td>%s</td><td>%s</td><td>%s km</td><td>%s</td><td>%s</td><td>%s</td></tr>\n",$1,$2,$3,$4,$5,$6}' | esc | sed 's/&lt;\(\/\?t[rd]\)&gt;/<\1>/g')
SUMMARY=$(esc < "$CLEAN/ringkasan.txt")
UPDATED=$(date '+%d-%m-%Y %H:%M:%S WIB')

cat > "$WEB/index.html" <<HTML
<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8"><title>Dashboard Gempa BMKG</title>
<style>
body{font-family:sans-serif;margin:2rem;background:#f4f6f8;color:#222}
table{border-collapse:collapse;width:100%;background:#fff}
th,td{border:1px solid #ccc;padding:6px 10px;text-align:left}
th{background:#1f4e79;color:#fff}
pre{background:#fff;padding:1rem;border:1px solid #ccc}
</style></head><body>
<h1>Dashboard Gempa Terkini</h1>
<p>Diperbarui: $UPDATED | Sumber data: BMKG</p>
<h2>Ringkasan</h2><pre>$SUMMARY</pre>
<p><a href="data/gempa.csv">Unduh CSV</a></p>
<h2>Daftar Gempa</h2>
<table><tr><th>Waktu</th><th>Magnitudo</th><th>Kedalaman</th><th>Lintang</th><th>Bujur</th><th>Wilayah</th></tr>
$ROWS
</table></body></html>
HTML
echo "[OK] Dashboard dibuat: $WEB/index.html"
