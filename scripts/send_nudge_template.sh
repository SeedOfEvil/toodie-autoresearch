#!/usr/bin/env bash
set -euo pipefail

# Template helper. Customize this to your local OpenClaw CLI/API invocation if available.
# Reads the prepared nudge from the watchdog outbox and prints the exact payload you'd send.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STATE_DIR="$ROOT/state"
OUTBOX_FILE="$STATE_DIR/outbox_message.txt"
WORKER_SESSION_FILE="$STATE_DIR/worker_session_key"

if [[ ! -f "$WORKER_SESSION_FILE" ]]; then
  echo "No worker session key recorded."
  exit 1
fi

if [[ ! -s "$OUTBOX_FILE" ]]; then
  echo "No outbox message ready. Run watchdog.sh tick first."
  exit 1
fi

SESSION_KEY="$(cat "$WORKER_SESSION_FILE")"
MESSAGE="$(cat "$OUTBOX_FILE")"

echo "Send this to the worker session:"
echo
echo "sessionKey: $SESSION_KEY"
echo "message:"
printf '%s\n' "$MESSAGE"

echo
echo "If using OpenClaw tools manually, this corresponds to a sessions_send call to the worker session."
