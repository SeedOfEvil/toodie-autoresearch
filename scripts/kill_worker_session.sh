#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
KEY_FILE="$STATE_DIR/worker_session_key"
if [[ ! -f "$KEY_FILE" ]]; then
  echo "No worker session key recorded."
  exit 1
fi
SESSION_KEY="$(cat "$KEY_FILE")"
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
PAYLOAD="$(python3 - <<PY
import json
payload = {
  'tool': 'subagents',
  'args': {
    'action': 'kill',
    'target': '''$SESSION_KEY'''
  }
}
print(json.dumps(payload))
PY
)"
HTTP_CODE="$(curl -sS -o "$STATE_DIR/last_kill_worker_response.json" -w '%{http_code}' "${OPENCLAW_GATEWAY_URL:-http://127.0.0.1:18789/tools/invoke}" \
  -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' \
  -d "$PAYLOAD")"
echo "HTTP $HTTP_CODE"
cat "$STATE_DIR/last_kill_worker_response.json"
printf '\n'
rm -f "$KEY_FILE"
