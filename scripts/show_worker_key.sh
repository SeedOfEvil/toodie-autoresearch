#!/usr/bin/env bash
set -euo pipefail
KEY_FILE="$ROOT/state/worker_session_key"
if [[ -f "$KEY_FILE" ]]; then
  echo "Worker session key:"
  cat "$KEY_FILE"
else
  echo "No worker session key recorded."
  exit 1
fi
