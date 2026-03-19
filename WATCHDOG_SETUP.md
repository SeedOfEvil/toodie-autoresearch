# Toodie Autoresearch Watchdog Setup

This package adds a Linux-side watchdog layer so an OpenClaw-managed worker does not stop after only a few passes.

## Main control surface
Use the C2 console:

```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/c2.sh
```

From there you can start runs, inspect status, change duration, change nudge interval, install/remove cron, restart the worker, and clean up the whole run.

## Core files
- `scripts/watchdog.sh` — due/deadline/health logic
- `scripts/send_nudge_http.sh` — Gateway sender that only sends when a nudge is actually due
- `scripts/start_toodie_autoresearch.sh` — spawns the worker and records the worker key
- `scripts/install_cron.sh` — installs the Bash-safe cron nudge loop
- `scripts/c2.sh` — command-and-control console
- `results.tsv` — iteration ledger
- `state/` — runtime state files
- `logs/` — watchdog, sender, cron, and start logs

## Important behavior
The framework now avoids one of the earlier bugs:
- when the deadline is reached, the watchdog clears the outbox and marks status so the sender will skip stale sends

## Gateway requirement
OpenClaw's Gateway HTTP tools API denies `sessions_send` and `sessions_spawn` over `/tools/invoke` by default.

For full automation, your local gateway config must allow them over HTTP.
See:
- `gateway-tools-allow-example.jsonc`

## Typical flow
1. Start a run from `c2.sh`
2. Install cron nudge loop from `c2.sh`
3. Watch `DEVLOG.md`, `results.tsv`, and logs
4. Use health/status options to confirm the loop is active
5. Stop or clean up from `c2.sh` when done

## Changing the model / agent implementation
If someone wants to reuse the framework with a different model or agent stack, the main place to change that is the worker spawn path.

In this package, that means reviewing:
- `scripts/start_toodie_autoresearch.sh`
- `scripts/restart_worker.sh`

These control the spawned worker configuration.
The watchdog/cron/C2 parts are mostly model-agnostic as long as the worker can still be spawned and nudged through OpenClaw sessions.

## Direct commands
### Start a run
```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/start_toodie_autoresearch.sh
```

### Status summary
```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/status_toodie_autoresearch.sh
```

### Install/update cron nudges
```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/install_cron.sh
```

This installs a once-per-minute cron poll. The exact nudge cadence is still controlled by `NUDGE_INTERVAL_SECONDS` in `config.env`.

### Health check
```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/health_check.sh
```

### Full cleanup
```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/cleanup_toodie_autoresearch.sh
```
