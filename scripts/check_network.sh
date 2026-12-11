#!/bin/bash
HOST="data.bmkg.go.id"
ping -c 2 -W 3 8.8.8.8 >/dev/null 2>&1 || { echo "[ERROR] Tidak ada koneksi internet"; exit 1; }
ping -c 2 -W 3 "$HOST" >/dev/null 2>&1 || { echo "[ERROR] DNS/host $HOST tidak terjangkau"; exit 2; }
nc -z -w 5 "$HOST" 443 || { echo "[ERROR] Port 443 $HOST tertutup"; exit 3; }
echo "[OK] Jaringan siap"
