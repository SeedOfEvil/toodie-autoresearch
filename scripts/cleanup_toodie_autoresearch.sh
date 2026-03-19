#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"

bash "$ROOT/scripts/stop_toodie_autoresearch.sh" || true
bash "$ROOT/scripts/remove_cron.sh" || true
bash "$ROOT/scripts/finalize_and_close_worker.sh" || true

rm -f "$STATE_DIR/outbox_message.txt"
rm -f "$STATE_DIR/last_tick_status"
rm -f "$STATE_DIR/run_until_epoch"
rm -f "$STATE_DIR/last_nudge_epoch"
rm -f "$STATE_DIR/worker_session_key"
rm -f "$STATE_DIR/last_send_response.json"
rm -f "$STATE_DIR/last_spawn_response.json"
echo "Clean stop requested. Cron removed, run window closed, worker stop message sent, and transient runtime state cleared."
