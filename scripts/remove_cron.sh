#!/usr/bin/env bash
set -euo pipefail
TMP="$(mktemp)"
crontab -l 2>/dev/null | grep -v 'toodie-autoresearch/scripts/watchdog.sh tick' > "$TMP" || true
crontab "$TMP"
rm -f "$TMP"
echo "Removed Toodie autoresearch cron entry (if present)."
