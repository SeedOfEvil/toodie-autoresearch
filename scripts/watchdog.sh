#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
STATE_DIR="$ROOT/state"
LOG_DIR="$ROOT/logs"
mkdir -p "$STATE_DIR" "$LOG_DIR"

WORKER_SESSION_FILE="$STATE_DIR/worker_session_key"
LAST_NUDGE_FILE="$STATE_DIR/last_nudge_epoch"
RUN_UNTIL_FILE="$STATE_DIR/run_until_epoch"
OUTBOX_FILE="$STATE_DIR/outbox_message.txt"
LAST_STATUS_FILE="$STATE_DIR/last_tick_status"
HEARTBEAT_LOG="$LOG_DIR/watchdog.log"

NOW_EPOCH="$(date +%s)"
DEFAULT_DURATION_MINUTES="${DURATION_MINUTES:-45}"
NUDGE_INTERVAL_SECONDS="${NUDGE_INTERVAL_SECONDS:-120}"

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$HEARTBEAT_LOG"
}

set_status() {
  printf '%s\n' "$1" > "$LAST_STATUS_FILE"
}

init_run() {
  local duration_minutes="${1:-$DEFAULT_DURATION_MINUTES}"
  local run_until=$((NOW_EPOCH + duration_minutes * 60))
  printf '%s\n' "$run_until" > "$RUN_UNTIL_FILE"
  printf '0\n' > "$LAST_NUDGE_FILE"
  : > "$OUTBOX_FILE"
  set_status ready
  log "Initialized watchdog window for ${duration_minutes}m (until epoch ${run_until})."
}

status() {
  if [[ -f "$RUN_UNTIL_FILE" ]]; then
    local run_until
    run_until="$(cat "$RUN_UNTIL_FILE")"
    log "Run-until epoch: $run_until"
  else
    log "No active run window set."
  fi
  if [[ -f "$WORKER_SESSION_FILE" ]]; then
    log "Worker session key: $(cat "$WORKER_SESSION_FILE")"
  else
    log "No worker session key recorded."
  fi
  if [[ -f "$LAST_NUDGE_FILE" ]]; then
    log "Last nudge epoch: $(cat "$LAST_NUDGE_FILE")"
  fi
  if [[ -f "$LAST_STATUS_FILE" ]]; then
    log "Last tick status: $(cat "$LAST_STATUS_FILE")"
  fi
}

set_worker() {
  local session_key="$1"
  printf '%s\n' "$session_key" > "$WORKER_SESSION_FILE"
  log "Recorded worker session key."
}

clear_outbox() {
  : > "$OUTBOX_FILE"
}

build_nudge() {
  cat > "$OUTBOX_FILE" <<'EOF'
Continue iterating. Do not summarize or stop yet.
Choose the single best safe next improvement for Toodie.
Loop exactly like this:
inspect minimal relevant code -> implement one improvement -> syntax-check game.js -> append DEVLOG note -> continue.
If you hit a regression, fix it first and keep going.
EOF
  log "Wrote fresh nudge message to outbox."
}

build_finalize_request() {
  cat > "$OUTBOX_FILE" <<'EOF'
The run window has ended. Please write a concise final summary and known issues into DEVLOG.md, then stop cleanly now.
EOF
  printf '%s\n' "$NOW_EPOCH" > "$FINALIZE_SENT_FILE"
  log "Wrote finalization request to outbox."
}

next_iteration_id() {
  local tsv="$ROOT/results.tsv"
  if [[ ! -f "$tsv" ]]; then
    printf '001\n'
    return
  fi
  python3 - <<PY
from pathlib import Path
import re
p = Path('$ROOT/results.tsv')
nums = []
for line in p.read_text().splitlines()[1:]:
    if not line.strip():
        continue
    first = line.split('\t',1)[0].strip()
    if re.fullmatch(r'\d+', first):
        nums.append(int(first))
print(f"{(max(nums)+1 if nums else 1):03d}")
PY
}

tick() {
  if [[ ! -f "$RUN_UNTIL_FILE" ]]; then
    set_status no-window
    clear_outbox
    log "No run window set. Use: watchdog.sh init [minutes]"
    exit 1
  fi

  local run_until
  run_until="$(cat "$RUN_UNTIL_FILE")"
  if (( NOW_EPOCH >= run_until )); then
    set_status deadline
    clear_outbox
    log "Deadline reached. No further nudges."
    exit 0
  fi

  local last_nudge=0
  if [[ -f "$LAST_NUDGE_FILE" ]]; then
    last_nudge="$(cat "$LAST_NUDGE_FILE")"
  fi

  if (( NOW_EPOCH - last_nudge < NUDGE_INTERVAL_SECONDS )); then
    set_status waiting
    clear_outbox
    log "Nudge interval not reached yet."
    exit 0
  fi

  build_nudge
  printf '%s\n' "$NOW_EPOCH" > "$LAST_NUDGE_FILE"
  set_status due
  log "Tick complete. Outbox ready."

  if [[ -f "$WORKER_SESSION_FILE" ]]; then
    log "Next step: send outbox contents to worker session $(cat "$WORKER_SESSION_FILE") using OpenClaw sessions_send."
  else
    set_status no-worker
    log "No worker session key set yet."
  fi
}

health() {
  local now="$(date +%s)"
  local run_until="0"
  local last_nudge="0"
  [[ -f "$RUN_UNTIL_FILE" ]] && run_until="$(cat "$RUN_UNTIL_FILE")"
  [[ -f "$LAST_NUDGE_FILE" ]] && last_nudge="$(cat "$LAST_NUDGE_FILE")"
  local status="unknown"
  [[ -f "$LAST_STATUS_FILE" ]] && status="$(cat "$LAST_STATUS_FILE")"
  echo "now=$now"
  echo "run_until=$run_until"
  echo "last_nudge=$last_nudge"
  echo "last_status=$status"
  if (( run_until == 0 )); then
    echo "health=idle"
  elif (( now >= run_until )); then
    echo "health=expired"
  elif (( now - last_nudge <= (NUDGE_INTERVAL_SECONDS + 90) )); then
    echo "health=active"
  else
    echo "health=stale"
  fi
}

usage() {
  cat <<EOF
Usage:
  watchdog.sh init [minutes]      Initialize a timed run window (default 45)
  watchdog.sh set-worker <key>    Record the worker session key
  watchdog.sh tick                If due, generate a new nudge into state/outbox_message.txt
  watchdog.sh status              Show watchdog status
  watchdog.sh health              Show simple health assessment
  watchdog.sh next-id             Print next monotonic results.tsv iteration id
EOF
}

cmd="${1:-}"
case "$cmd" in
  init)
    init_run "${2:-$DEFAULT_DURATION_MINUTES}"
    ;;
  set-worker)
    set_worker "${2:?missing session key}"
    ;;
  tick)
    tick
    ;;
  status)
    status
    ;;
  health)
    health
    ;;
  next-id)
    next_iteration_id
    ;;
  *)
    usage
    exit 1
    ;;
esac
