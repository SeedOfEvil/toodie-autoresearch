#!/usr/bin/env bash
set -uo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG="$ROOT/config.env"
START="$ROOT/scripts/start_toodie_autoresearch.sh"
STATUS="$ROOT/scripts/status_toodie_autoresearch.sh"
STOP="$ROOT/scripts/stop_toodie_autoresearch.sh"
INSTALL_CRON="$ROOT/scripts/install_cron.sh"
REMOVE_CRON="$ROOT/scripts/remove_cron.sh"
SETCFG="$ROOT/scripts/set_config.sh"
WATCHDOG="$ROOT/scripts/watchdog.sh"
NUDGE_NOW="$ROOT/scripts/nudge_now.sh"
SHOW_KEY="$ROOT/scripts/show_worker_key.sh"
STOP_WORKER="$ROOT/scripts/stop_worker_session.sh"
FINALIZE_CLOSE="$ROOT/scripts/finalize_and_close_worker.sh"
KILL_WORKER="$ROOT/scripts/kill_worker_session.sh"
LIST_CRON="$ROOT/scripts/list_cron.sh"
REMOVE_CRON_NUM="$ROOT/scripts/remove_cron_by_number.sh"
CRON_OVERVIEW="$ROOT/scripts/cron_overview.sh"
RESTART_WORKER="$ROOT/scripts/restart_worker.sh"
CLEANUP="$ROOT/scripts/cleanup_toodie_autoresearch.sh"
HEALTH="$ROOT/scripts/health_check.sh"

show_config() {
  echo
  echo "QUICKSTART: START RUN + INSTALL/UPDATE CRON NUDGE"
  echo "END OF RUN: if worker still lingers after final report, close it in Web UI and use FULL CLEANUP here"
  echo
  echo "Current config:"
  cat "$CONFIG"
  echo
}

pause_return() {
  echo
  read -r -p "Press Enter to continue..." _
}

run_action() {
  set +e
  "$@"
  local rc=$?
  set -e
  if [[ $rc -ne 0 ]]; then
    echo
    echo "Action returned non-zero exit code: $rc"
  fi
  return 0
}

set -e
while true; do
  clear
  echo "===================================="
  echo "   TOODIE AUTORESEARCH C2 CONSOLE"
  echo "===================================="
  show_config
  echo "1)  Start run"
  echo "2)  Status"
  echo "3)  Stop run window"
  echo "4)  Set duration minutes"
  echo "5)  Set nudge interval seconds"
  echo "6)  Install/update cron nudge (cron polls minutely; watchdog enforces seconds)"
  echo "7)  Remove cron nudge"
  echo "8)  Watchdog status"
  echo "9)  Show recent logs"
  echo "10) Nudge worker now"
  echo "11) Show worker session key"
  echo "12) Stop worker session (send stop+summary only)"
  echo "13) Finalize + close worker session"
  echo "14) Hard-kill worker session"
  echo "15) List current user cron jobs"
  echo "16) Remove a user cron job by number"
  echo "17) Full cron/timer overview"
  echo "18) Cron / loop health check"
  echo "19) Restart worker cleanly"
  echo "20) Full cleanup (stop window, remove cron, finalize+close worker)"
  echo "0)  Exit"
  echo
  read -r -p "Choose an option: " choice
  case "$choice" in
    1)
      read -r -p "Duration minutes (blank = config default): " mins
      echo
      if [[ -n "${mins}" ]]; then
        run_action bash "$START" "$mins"
      else
        run_action bash "$START"
      fi
      pause_return ;;
    2)
      echo
      run_action bash "$STATUS"
      pause_return ;;
    3)
      echo
      run_action bash "$STOP"
      pause_return ;;
    4)
      read -r -p "Enter duration minutes: " mins
      [[ "$mins" =~ ^[0-9]+$ ]] || { echo "Invalid number"; pause_return; continue; }
      run_action bash "$SETCFG" DURATION_MINUTES "$mins"
      pause_return ;;
    5)
      read -r -p "Enter nudge interval seconds: " secs
      [[ "$secs" =~ ^[0-9]+$ ]] || { echo "Invalid number"; pause_return; continue; }
      run_action bash "$SETCFG" NUDGE_INTERVAL_SECONDS "$secs"
      pause_return ;;
    6)
      echo
      run_action bash "$INSTALL_CRON"
      pause_return ;;
    7)
      echo
      run_action bash "$REMOVE_CRON"
      pause_return ;;
    8)
      echo
      run_action bash "$WATCHDOG" status
      pause_return ;;
    9)
      echo
      tail -n 40 "$ROOT/logs/watchdog.log" 2>/dev/null || true
      echo
      tail -n 40 "$ROOT/logs/send_nudge_http.log" 2>/dev/null || true
      echo
      tail -n 40 "$ROOT/logs/cron.log" 2>/dev/null || true
      echo
      tail -n 20 "$ROOT/../Toodie/DEVLOG.md" 2>/dev/null || true
      pause_return ;;
    10)
      echo
      run_action bash "$NUDGE_NOW"
      pause_return ;;
    11)
      echo
      run_action bash "$SHOW_KEY"
      pause_return ;;
    12)
      echo
      run_action bash "$STOP_WORKER"
      pause_return ;;
    13)
      echo
      run_action bash "$FINALIZE_CLOSE"
      pause_return ;;
    14)
      echo
      run_action bash "$KILL_WORKER"
      pause_return ;;
    15)
      echo
      run_action bash "$LIST_CRON"
      pause_return ;;
    16)
      echo
      run_action bash "$LIST_CRON"
      echo
      read -r -p "Enter cron line number to remove: " cron_num
      [[ "$cron_num" =~ ^[0-9]+$ ]] || { echo "Invalid number"; pause_return; continue; }
      read -r -p "Really remove cron line $cron_num? (y/N): " confirm
      if [[ "$confirm" =~ ^[Yy]$ ]]; then
        run_action bash "$REMOVE_CRON_NUM" "$cron_num"
      else
        echo "Cancelled."
      fi
      pause_return ;;
    17)
      echo
      run_action bash "$CRON_OVERVIEW"
      pause_return ;;
    18)
      echo
      run_action bash "$HEALTH"
      pause_return ;;
    19)
      echo
      read -r -p "Restart worker using current/default duration? (y/N): " confirm
      if [[ "$confirm" =~ ^[Yy]$ ]]; then
        run_action bash "$RESTART_WORKER"
      else
        echo "Cancelled."
      fi
      pause_return ;;
    20)
      echo
      read -r -p "Full cleanup will stop the run window, remove cron, finalize the worker, and hard-close it. Continue? (y/N): " confirm
      if [[ "$confirm" =~ ^[Yy]$ ]]; then
        run_action bash "$CLEANUP"
      else
        echo "Cancelled."
      fi
      pause_return ;;
    0)
      exit 0 ;;
    *)
      echo "Invalid option"
      pause_return ;;
  esac
done
