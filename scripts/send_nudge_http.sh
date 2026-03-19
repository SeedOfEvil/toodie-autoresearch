#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"

OUTBOX_FILE="$STATE_DIR/outbox_message.txt"
WORKER_SESSION_FILE="$STATE_DIR/worker_session_key"
STATUS_FILE="$STATE_DIR/last_tick_status"
SEND_LOG="$LOG_DIR/send_nudge_http.log"
GATEWAY_URL="${OPENCLAW_GATEWAY_URL:-http://127.0.0.1:18789/tools/invoke}"
GATEWAY_TOKEN="${OPENCLAW_GATEWAY_TOKEN:-}"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$SEND_LOG"
}

if [[ -z "$GATEWAY_TOKEN" ]]; then
  log "OPENCLAW_GATEWAY_TOKEN is not set."
  exit 1
fi

if [[ ! -f "$WORKER_SESSION_FILE" ]]; then
  log "No worker session key recorded."
  exit 1
fi

if [[ -f "$STATUS_FILE" ]]; then
  case "$(cat "$STATUS_FILE")" in
    due|finalize_due) ;;
    *)
      log "No send due (last_tick_status=$(cat "$STATUS_FILE")). Skipping sender run."
      exit 0
      ;;
  esac
fi

if [[ ! -s "$OUTBOX_FILE" ]]; then
  log "No outbox message ready. Skipping sender run."
  exit 0
fi

SESSION_KEY="$(cat "$WORKER_SESSION_FILE")"
MESSAGE="$(cat "$OUTBOX_FILE")"
JSON_PAYLOAD="$(python3 - <<PY
import json
payload = {
  'tool': 'sessions_send',
  'args': {
    'sessionKey': '''$SESSION_KEY''',
    'message': '''$MESSAGE''',
    'timeoutSeconds': 0
  }
}
print(json.dumps(payload))
PY
)"

HTTP_CODE="$(curl -sS -o "$STATE_DIR/last_send_response.json" -w '%{http_code}' "$GATEWAY_URL" \
  -H "Authorization: Bearer $GATEWAY_TOKEN" \
  -H 'Content-Type: application/json' \
  -d "$JSON_PAYLOAD")"

log "Gateway responded with HTTP $HTTP_CODE"
cat "$STATE_DIR/last_send_response.json"
printf '\n' >> "$STATE_DIR/last_send_response.json"

if [[ "$HTTP_CODE" != "200" ]]; then
  log "Send failed. Check response file and gateway policy."
  exit 1
fi

CURRENT_STATUS="sent"
if [[ -f "$STATUS_FILE" && "$(cat "$STATUS_FILE")" == "finalize_due" ]]; then
  CURRENT_STATUS="finalize_sent"
fi
printf '%s\n' "$CURRENT_STATUS" > "$STATUS_FILE"
log "Nudge delivered successfully to worker session."
if [[ "$CURRENT_STATUS" == "finalize_sent" ]]; then
  sleep 8
  if [[ -f "$ROOT/scripts/kill_worker_session.sh" ]]; then
    bash "$ROOT/scripts/kill_worker_session.sh" || true
    log "Finalize path invoked hard-close on worker session."
  fi
fi
