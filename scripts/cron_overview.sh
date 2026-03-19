#!/usr/bin/env bash
set -euo pipefail

echo "=== User crontab ==="
crontab -l 2>/dev/null || echo "(empty)"

echo
echo "=== systemctl user timers (if available) ==="
systemctl --user list-timers --all 2>/dev/null || echo "(unavailable or none)"

echo
echo "=== /etc/crontab (if readable) ==="
if [[ -r /etc/crontab ]]; then
  sed -n '1,200p' /etc/crontab
else
  echo "(not readable)"
fi

echo
echo "=== /etc/cron.d entries (names only) ==="
if [[ -d /etc/cron.d ]]; then
  ls -1 /etc/cron.d 2>/dev/null || true
else
  echo "(missing)"
fi
