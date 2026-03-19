#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
WATCHDOG="$ROOT/scripts/watchdog.sh"
SENDER="$ROOT/scripts/send_nudge_http.sh"
TOKEN="$(python3 - <<'PY'
import json
from pathlib import Path
p = Path.home() / '.openclaw' / 'openclaw.json'
with open(p) as f:
    cfg=json.load(f)
print(cfg.get('gateway',{}).get('auth',{}).get('token',''))
PY
)"
if [[ -z "$TOKEN" ]]; then
  echo "No gateway token found in config."
  exit 1
fi
readarray -t CFG < <(python3 - <<PY
from pathlib import Path
cfg={}
for line in Path(r'''$CONFIG''').read_text().splitlines():
    line=line.strip()
    if not line or line.startswith('#') or '=' not in line:
        continue
    k,v=line.split('=',1)
    cfg[k]=v
print(cfg.get('OPENCLAW_GATEWAY_URL','http://127.0.0.1:18789/tools/invoke'))
print(max(1, int(cfg.get('NUDGE_INTERVAL_SECONDS','120'))))
PY
)
GATEWAY_URL="${CFG[0]}"
INTERVAL_SECONDS="${CFG[1]}"
SCHEDULE="* * * * *"
LINE="$SCHEDULE /bin/bash -lc 'source $CONFIG && bash $WATCHDOG tick && OPENCLAW_GATEWAY_TOKEN=\"$TOKEN\" OPENCLAW_GATEWAY_URL=\"$GATEWAY_URL\" bash $SENDER >> $ROOT/logs/cron.log 2>&1'"
TMP="$(mktemp)"
crontab -l 2>/dev/null | grep -v 'toodie-autoresearch/scripts/watchdog.sh tick' > "$TMP" || true
printf '%s\n' "$LINE" >> "$TMP"
crontab "$TMP"
rm -f "$TMP"
echo "Installed/updated cron nudge entry."
echo "Cron now polls once per minute; watchdog enforces NUDGE_INTERVAL_SECONDS=${INTERVAL_SECONDS}."
crontab -l | grep 'toodie-autoresearch/scripts/watchdog.sh tick' || true
