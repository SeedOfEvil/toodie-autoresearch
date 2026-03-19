#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
STOP_WORKER="$ROOT/scripts/stop_worker_session.sh"
START="$ROOT/scripts/start_toodie_autoresearch.sh"
CONFIG="$ROOT/config.env"
[[ -f "$CONFIG" ]] && source "$CONFIG"
DURATION="${1:-${DURATION_MINUTES:-45}}"

bash "$STOP_WORKER" || true
sleep 1
bash "$START" "$DURATION"
