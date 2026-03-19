#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"
mkdir -p "$STATE_DIR" "$LOG_DIR"

WATCHDOG="$ROOT/scripts/watchdog.sh"
SENDER="$ROOT/scripts/send_nudge_http.sh"
WORKER_PROMPT="$ROOT/worker_prompt.md"
RUN_LOG="$LOG_DIR/start_run.log"
DURATION_MINUTES="${1:-${DURATION_MINUTES:-45}}"
GATEWAY_URL="${OPENCLAW_GATEWAY_URL:-http://127.0.0.1:18789/tools/invoke}"
CONFIG_PATH="$HOME/.openclaw/openclaw.json"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$RUN_LOG"
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "Missing required command: $1"; exit 1; }
}

need_cmd python3
need_cmd curl
need_cmd bash

if [[ ! -f "$CONFIG_PATH" ]]; then
  echo "Missing config: $CONFIG_PATH"
  exit 1
fi

readarray -t CFG < <(python3 - <<'PY'
import json
from pathlib import Path
p=str(Path.home() / '.openclaw' / 'openclaw.json')
with open(p) as f:
    cfg=json.load(f)
print(cfg.get('gateway',{}).get('auth',{}).get('token',''))
print('sessions_send' in cfg.get('gateway',{}).get('tools',{}).get('allow',[]))
print('sessions_spawn' in cfg.get('gateway',{}).get('tools',{}).get('allow',[]))
PY
)
GATEWAY_TOKEN="${CFG[0]}"
ALLOW_SEND="${CFG[1]}"
ALLOW_SPAWN="${CFG[2]}"

if [[ -z "$GATEWAY_TOKEN" ]]; then
  echo "Gateway token not found in config."
  exit 1
fi
if [[ "$ALLOW_SEND" != "True" && "$ALLOW_SEND" != "true" ]]; then
  echo "gateway.tools.allow is missing sessions_send"
  exit 1
fi
if [[ "$ALLOW_SPAWN" != "True" && "$ALLOW_SPAWN" != "true" ]]; then
  echo "gateway.tools.allow is missing sessions_spawn"
  exit 1
fi

log "Initializing ${DURATION_MINUTES}-minute watchdog window"
bash "$WATCHDOG" init "$DURATION_MINUTES"

TASK_PROMPT="$(cat "$WORKER_PROMPT")"
SPAWN_TASK="Use the Toodie autoresearch worker instructions below and begin iterative GPT-5.4 improvement work against the live Toodie project immediately. Keep iterating until stopped or timeout. When writing results.tsv rows, use the next id from watchdog.sh next-id so iteration ids stay monotonic.\n\n$TASK_PROMPT"

SPAWN_PAYLOAD="$(python3 - <<PY
import json
from pathlib import Path
payload = {
  'tool': 'sessions_spawn',
  'args': {
    'task': '''$SPAWN_TASK''',
    'label': 'toodie-gpt54-watchdog-worker',
    'runtime': 'subagent',
    'model': 'openai-codex/gpt-5.4',
    'mode': 'run',
    'thread': False,
    'cwd': str(Path.home() / '.openclaw' / 'workspace'),
    'runTimeoutSeconds': int($DURATION_MINUTES) * 60,
    'timeoutSeconds': int($DURATION_MINUTES) * 60 + 10,
    'cleanup': 'delete',
    'sandbox': 'inherit'
  }
}
print(json.dumps(payload))
PY
)"

log "Spawning GPT-5.4 worker via Gateway tools API"
HTTP_CODE="$(curl -sS -o "$STATE_DIR/last_spawn_response.json" -w '%{http_code}' "$GATEWAY_URL" \
  -H "Authorization: Bearer $GATEWAY_TOKEN" \
  -H 'Content-Type: application/json' \
  -d "$SPAWN_PAYLOAD")"

if [[ "$HTTP_CODE" != "200" ]]; then
  log "Spawn failed with HTTP $HTTP_CODE"
  cat "$STATE_DIR/last_spawn_response.json"
  exit 1
fi

WORKER_SESSION_KEY="$(python3 - <<PY
import json
from pathlib import Path
p = Path(r'''$STATE_DIR''') / 'last_spawn_response.json'
with open(p) as f:
    data = json.load(f)
result = data.get('result', {})
key = result.get('childSessionKey', '')
if not key:
    key = result.get('details', {}).get('childSessionKey', '')
print(key)
PY
)"

if [[ -z "$WORKER_SESSION_KEY" ]]; then
  log "Spawn response missing childSessionKey"
  cat "$STATE_DIR/last_spawn_response.json"
  exit 1
fi

bash "$WATCHDOG" set-worker "$WORKER_SESSION_KEY"
log "Worker session key recorded: $WORKER_SESSION_KEY"

log "Generating initial nudge and attempting first delivery"
bash "$WATCHDOG" tick || true
OPENCLAW_GATEWAY_TOKEN="$GATEWAY_TOKEN" OPENCLAW_GATEWAY_URL="$GATEWAY_URL" bash "$SENDER" || true

cat <<EOF

Toodie autoresearch run started.

Worker session key:
  $WORKER_SESSION_KEY

Useful files:
  Worker state:     $ROOT/state/
  Watchdog log:     $ROOT/logs/watchdog.log
  Sender log:       $ROOT/logs/send_nudge_http.log
  Cron log:         $ROOT/logs/cron.log
  DEVLOG:           $ROOT/../Toodie/DEVLOG.md
  Results TSV:      $ROOT/results.tsv

Install/update cron from C2 or directly with:
  bash $ROOT/scripts/install_cron.sh

Quick status:
  bash $ROOT/scripts/status_toodie_autoresearch.sh

EOF
