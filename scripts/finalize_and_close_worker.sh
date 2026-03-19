#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STOP_MSG="$ROOT/scripts/stop_worker_session.sh"
KILL="$ROOT/scripts/kill_worker_session.sh"
WAIT_SECONDS="${1:-8}"

bash "$STOP_MSG" || true
sleep "$WAIT_SECONDS"
bash "$KILL" || true
