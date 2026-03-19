#!/usr/bin/env bash
set -euo pipefail
TMP="$(mktemp)"
crontab -l 2>/dev/null > "$TMP" || true
if [[ ! -s "$TMP" ]]; then
  echo "No user cron jobs found."
  rm -f "$TMP"
  exit 0
fi
nl -ba "$TMP"
rm -f "$TMP"
