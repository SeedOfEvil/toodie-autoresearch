#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"

bash "$ROOT/scripts/watchdog.sh" status || true

echo
echo "Last results.tsv rows:"
tail -n 10 "$ROOT/results.tsv" 2>/dev/null || true

echo
echo "Last DEVLOG lines:"
tail -n 20 "$ROOT/../Toodie/DEVLOG.md" 2>/dev/null || true

echo
echo "Recent watchdog log:"
tail -n 20 "$LOG_DIR/watchdog.log" 2>/dev/null || true

echo
echo "Recent sender log:"
tail -n 20 "$LOG_DIR/send_nudge_http.log" 2>/dev/null || true
