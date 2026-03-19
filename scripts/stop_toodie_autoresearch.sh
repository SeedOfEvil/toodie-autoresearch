#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
if [[ -f "$STATE_DIR/run_until_epoch" ]]; then
  NOW="$(date +%s)"
  printf '%s\n' "$NOW" > "$STATE_DIR/run_until_epoch"
  echo "Run window closed. Watchdog will stop nudging."
else
  echo "No run window file found."
fi
if [[ -f "$STATE_DIR/worker_session_key" ]]; then
  echo "Worker session key remains recorded at: $STATE_DIR/worker_session_key"
  echo "If desired, send a final stop/summary message to that worker manually."
fi
