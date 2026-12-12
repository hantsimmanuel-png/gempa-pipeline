#!/bin/bash
# Membuat halaman status kesehatan pipeline (status.html)
BASE=${BASE:-/opt/pipeline}
WEB=${WEB:-/var/www/html}
MAX_AGE_MIN=${MAX_AGE_MIN:-120}
REFRESH=${REFRESH:-60}          # detik; halaman memuat ulang sendiri di browser

STATUS="UNKNOWN"; WHEN="-"
[ -f "$BASE/logs/last_status" ] && read -r STATUS WHEN < "$BASE/logs/last_status"

LATEST=$(ls -t "$BASE"/data/clean/*/gempa.csv 2>/dev/null | head -1 || true)
if [ -n "${LATEST:-}" ]; then
  AGE=$(( ( $(date +%s) - $(stat -c %Y "$LATEST") ) / 60 ))
  ROWS=$(( $(wc -l < "$LATEST") - 1 ))
else
  AGE=-1; ROWS=0
fi

APACHE=$(systemctl is-active apache2 2>/dev/null || echo unknown)
CRON=$(systemctl is-active cron 2>/dev/null || echo unknown)
DISK=$(df -h "$BASE" | awk 'NR==2{print $5}')
LOAD=$(cut -d' ' -f1-3 /proc/loadavg)

OVERALL=OK
[ "$STATUS" = "SUCCESS" ] || OVERALL=PROBLEM
{ [ "$AGE" -ge 0 ] && [ "$AGE" -le "$MAX_AGE_MIN" ]; } || OVERALL=PROBLEM

TAIL=$(tail -n 10 "$BASE/logs/pipeline.log" 2>/dev/null | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
COLOR=$([ "$OVERALL" = OK ] && echo "#1b7f3b" || echo "#b3261e")

mkdir -p "$WEB"
cat > "$WEB/status.html" <<HTML
<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8">
<meta http-equiv="refresh" content="$REFRESH">
<title>Status Pipeline</title>
<style>
body{font-family:sans-serif;margin:2rem;background:#f4f6f8;color:#222}
.badge{display:inline-block;padding:4px 14px;border-radius:12px;color:#fff;background:$COLOR;font-weight:bold}
table{border-collapse:collapse;background:#fff}
td{border:1px solid #ccc;padding:6px 14px}
pre{background:#fff;padding:1rem;border:1px solid #ccc}
</style></head><body>
<h1>Status Kesehatan Pipeline</h1>
<p><span class="badge">$OVERALL</span> | Dicek: $(date '+%d-%m-%Y %H:%M:%S')</p>
<table>
<tr><td>Eksekusi terakhir</td><td>$STATUS ($WHEN)</td></tr>
<tr><td>Data bersih terbaru</td><td>$AGE menit lalu ($ROWS baris)</td></tr>
<tr><td>Apache</td><td>$APACHE</td></tr>
<tr><td>Cron</td><td>$CRON</td></tr>
<tr><td>Disk terpakai</td><td>$DISK</td></tr>
<tr><td>Load average</td><td>$LOAD</td></tr>
</table>
<h2>10 baris log terakhir</h2><pre>$TAIL</pre>
<p><a href="index.html">Kembali ke dashboard</a></p>
</body></html>
HTML
echo "[OK] Status dibuat: $WEB/status.html ($OVERALL)"
