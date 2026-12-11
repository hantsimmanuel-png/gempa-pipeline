#!/bin/bash
# Membuat dashboard HTML dari data bersih terbaru
set -euo pipefail
BASE=${BASE:-/opt/pipeline}
WEB=${WEB:-/var/www/html}
REFRESH=${REFRESH:-60}          # detik; halaman memuat ulang sendiri di browser
DATE=$(date +%F)
CLEAN=$BASE/data/clean/$DATE

mkdir -p "$WEB/data"
cp "$CLEAN/gempa.csv" "$WEB/data/gempa.csv"

esc() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }

# Kartu ringkasan (dihitung dari CSV)
read -r N AVG MAX DEPTH < <(awk -F',' 'NR>1 {n++; s+=$2; if($2+0>m+0)m=$2; d+=$3}
  END {if(n==0){print 0,0,0,0} else printf "%d %.2f %s %.1f\n", n, s/n, m, d/n}' "$CLEAN/gempa.csv")
STRONGEST=$(awk -F',' 'NR>1 && $2+0>m+0 {m=$2; w=$6} END{print w}' "$CLEAN/gempa.csv" | esc)

# Baris tabel: waktu WIB, badge warna per magnitudo
ROWS=""
while IFS=, read -r DT MAG DEP LAT LON WIL; do
  WAKTU=$(TZ=Asia/Jakarta date -d "$DT" '+%d-%m-%Y %H:%M' 2>/dev/null || echo "$DT")
  CLS=$(awk -v m="$MAG" 'BEGIN{ if(m>=6) print "hi"; else if(m>=5.5) print "mid"; else print "lo" }')
  WIL=$(printf '%s' "$WIL" | esc)
  ROWS+="<tr><td>$WAKTU WIB</td><td><span class=\"mag $CLS\">$MAG</span></td><td>$DEP km</td><td>$LAT</td><td>$LON</td><td>$WIL</td></tr>"$'\n'
done < <(tail -n +2 "$CLEAN/gempa.csv" | sort -t',' -k1,1r)

UPDATED=$(TZ=Asia/Jakarta date '+%d-%m-%Y %H:%M:%S')

cat > "$WEB/index.html" <<HTML
<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="$REFRESH">
<title>Dashboard Gempa BMKG</title>
<style>
:root{--ink:#1b2733;--muted:#5d6b78;--line:#dfe5ea;--bg:#f3f6f9;--brand:#12355b;--accent:#d9480f}
*{box-sizing:border-box}
body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;background:var(--bg);color:var(--ink)}
header{background:var(--brand);color:#fff;padding:1.4rem 1.5rem}
header h1{margin:0;font-size:1.5rem}
header p{margin:.3rem 0 0;color:#c9d6e4;font-size:.9rem}
main{max-width:1100px;margin:0 auto;padding:1.5rem}
nav{margin-bottom:1.2rem;display:flex;gap:.6rem;flex-wrap:wrap}
nav a{background:#fff;border:1px solid var(--line);color:var(--brand);text-decoration:none;padding:.45rem .9rem;border-radius:6px;font-size:.9rem}
nav a:hover{background:var(--brand);color:#fff}
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:1rem;margin-bottom:1.5rem}
.card{background:#fff;border:1px solid var(--line);border-radius:10px;padding:1rem 1.1rem;border-top:4px solid var(--brand)}
.card.alert{border-top-color:var(--accent)}
.card .label{color:var(--muted);font-size:.8rem;text-transform:uppercase;letter-spacing:.04em}
.card .value{font-size:1.9rem;font-weight:700;margin-top:.2rem}
.card .sub{color:var(--muted);font-size:.8rem;margin-top:.2rem}
h2{font-size:1.1rem;margin:0 0 .7rem}
.wrap{overflow-x:auto;background:#fff;border:1px solid var(--line);border-radius:10px}
table{border-collapse:collapse;width:100%;min-width:720px}
th,td{padding:.6rem .8rem;text-align:left;border-bottom:1px solid var(--line);font-size:.9rem}
th{background:#eaf0f6;color:var(--brand);position:sticky;top:0}
tr:nth-child(even) td{background:#fafcfd}
tr:hover td{background:#eef4fa}
.mag{display:inline-block;min-width:2.6rem;text-align:center;padding:.15rem .5rem;border-radius:999px;font-weight:700;color:#fff}
.mag.lo{background:#d29a00}.mag.mid{background:#e8590c}.mag.hi{background:#c92a2a}
footer{color:var(--muted);font-size:.8rem;padding:1.2rem 0}
</style></head><body>
<header><h1>Dashboard Gempa Terkini Indonesia</h1>
<p>Diperbarui $UPDATED WIB &middot; halaman memuat ulang otomatis tiap $REFRESH detik</p></header>
<main>
<nav><a href="data/gempa.csv" download>Unduh CSV</a><a href="status.html">Status Pipeline</a></nav>
<section class="cards">
<div class="card"><div class="label">Jumlah gempa</div><div class="value">$N</div><div class="sub">M 5.0+ terbaru</div></div>
<div class="card"><div class="label">Magnitudo rata-rata</div><div class="value">$AVG</div></div>
<div class="card alert"><div class="label">Magnitudo tertinggi</div><div class="value">$MAX</div><div class="sub">$STRONGEST</div></div>
<div class="card"><div class="label">Kedalaman rata-rata</div><div class="value">$DEPTH km</div></div>
</section>
<h2>Daftar gempa</h2>
<div class="wrap"><table>
<tr><th>Waktu</th><th>Magnitudo</th><th>Kedalaman</th><th>Lintang</th><th>Bujur</th><th>Wilayah</th></tr>
$ROWS</table></div>
<footer>Sumber data: BMKG (data.bmkg.go.id) &middot; Dibuat otomatis oleh pipeline Bash</footer>
</main></body></html>
HTML
echo "[OK] Dashboard dibuat: $WEB/index.html"
