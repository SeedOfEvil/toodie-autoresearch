#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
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
  echo "No gateway token found."
  exit 1
fi
bash "$WATCHDOG" tick
OPENCLAW_GATEWAY_TOKEN="$TOKEN" OPENCLAW_GATEWAY_URL="${OPENCLAW_GATEWAY_URL:-http://127.0.0.1:18789/tools/invoke}" bash "$SENDER"
