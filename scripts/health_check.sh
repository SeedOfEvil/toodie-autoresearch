#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
WATCHDOG="$ROOT/scripts/watchdog.sh"
LOG_DIR="$ROOT/logs"

bash "$WATCHDOG" health

echo
echo "Configured nudge interval seconds:"
python3 - <<PY
from pathlib import Path
cfg={}
for line in Path(r'''$CONFIG''').read_text().splitlines():
    line=line.strip()
    if not line or line.startswith('#') or '=' not in line:
        continue
    k,v=line.split('=',1)
    cfg[k]=v
print(cfg.get('NUDGE_INTERVAL_SECONDS','120'))
PY

echo
echo "Recent sender log:"
tail -n 5 "$LOG_DIR/send_nudge_http.log" 2>/dev/null || true

echo
echo "Recent cron log:"
tail -n 5 "$LOG_DIR/cron.log" 2>/dev/null || true
