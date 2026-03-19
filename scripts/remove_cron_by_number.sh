#!/usr/bin/env bash
set -euo pipefail
NUM="${1:?missing cron line number}"
[[ "$NUM" =~ ^[0-9]+$ ]] || { echo "Invalid line number"; exit 1; }
SRC="$(mktemp)"
OUT="$(mktemp)"
crontab -l 2>/dev/null > "$SRC" || true
if [[ ! -s "$SRC" ]]; then
  echo "No user cron jobs found."
  rm -f "$SRC" "$OUT"
  exit 1
fi
TOTAL="$(wc -l < "$SRC" | tr -d ' ')"
if (( NUM < 1 || NUM > TOTAL )); then
  echo "Line number out of range (1-$TOTAL)."
  rm -f "$SRC" "$OUT"
  exit 1
fi
awk -v target="$NUM" 'NR != target { print }' "$SRC" > "$OUT"
crontab "$OUT"
echo "Removed cron line $NUM:"
sed -n "${NUM}p" "$SRC"
rm -f "$SRC" "$OUT"
