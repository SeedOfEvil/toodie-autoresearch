# Toodie Autoresearch Runbook

This is the **fastest path** to getting the framework running on an OpenClaw box.

If someone extracts this folder onto their machine, the goal is:
- read this file
- do the steps in order
- have a worker running in ~5 minutes

---

## What this package is

This is an **OpenClaw + autoresearch-style orchestration package**.

It gives you:
- a worker launcher
- a watchdog
- cron nudges
- a C2 menu
- logs/state files
- docs explaining how to retarget it for another project

The current example target is the Toodie game project, but the framework pattern is reusable.

---

# 5-minute quick start

## 1) Put the folder on your OpenClaw machine
You should end up with something like:

```bash
~/.openclaw/workspace/projects/toodie-autoresearch
```

If your path differs, update the scripts/docs accordingly.

---

## 2) Make sure OpenClaw Gateway is running
Check it:

```bash
openclaw gateway status
```

If needed:

```bash
openclaw gateway start
```

---

## 3) Allow the required OpenClaw HTTP tools
This framework needs the Gateway HTTP tools path to allow:
- `sessions_send`
- `sessions_spawn`

Check your OpenClaw config and make sure your `gateway.tools.allow` includes both.

Example shape:

```json
"gateway": {
  "tools": {
    "allow": ["sessions_send", "sessions_spawn"]
  }
}
```

If you change this, restart the gateway:

```bash
openclaw gateway restart
```

---

## 4) Open the command center
Run:

```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/c2.sh
```

This is the main control surface.

---

## 5) Set your timing if you want
Inside C2, you can set:
- **duration minutes**
- **nudge interval seconds**

Important:
- cron polls once per minute
- the watchdog enforces the real nudge interval in seconds

So if you set `NUDGE_INTERVAL_SECONDS=120`, the framework aims for nudges about every 2 minutes.

---

## 6) Start the run
In C2:
- choose **Start run**

This should:
- initialize the run window
- spawn the worker
- record the worker session key
- generate the first nudge

---

## 7) Install cron nudges
In C2:
- choose **Install/update cron nudge**

This installs the cron poller.

Important:
- cron itself runs once per minute
- watchdog decides if a nudge is actually due
- sender only sends when the watchdog says the nudge is due

---

## 8) Check health/status
In C2 you can use:
- **Status**
- **Watchdog status**
- **Cron / loop health check**
- **Show recent logs**

If things are healthy, you should see:
- worker session key recorded
- recent watchdog entries
- recent sender entries
- successful HTTP 200 deliveries
- project logs changing over time

---

# What to do if it works

Watch these files:

- target project `DEVLOG.md`
- local `results.tsv`
- `logs/watchdog.log`
- `logs/send_nudge_http.log`
- `logs/cron.log`

That’s enough to tell whether the loop is alive.

---

# What to do if it does NOT work

## If the worker does not spawn
Check:
- gateway is up
- `sessions_spawn` is allowed over Gateway HTTP tools
- the target project path exists

## If nudges are not sending
Check:
- `sessions_send` is allowed over Gateway HTTP tools
- cron is installed
- sender log shows HTTP 200

## If cron exists but nothing happens
Use C2:
- **List current user cron jobs**
- **Full cron/timer overview**
- **Cron / loop health check**

Also inspect:

```bash
tail -n 50 ~/.openclaw/workspace/projects/toodie-autoresearch/logs/cron.log
```

---

# Clean shutdown

Inside C2, use one of these:

## Soft stop
- **Stop run window**

This stops future nudges.

## Worker stop
- **Stop worker session (send stop+summary)**

This tells the worker to finalize and stop.

## Full cleanup
- **Full cleanup**

This:
- closes the run window
- removes cron
- finalizes and closes the worker
- clears transient runtime state

## If the worker still appears after the final report
In current real-world use, the worker may occasionally still appear in OpenClaw even after handing over its last report.

If that happens:
1. use the OpenClaw Web UI to close the worker session
2. use the C2 cleanup/clear path so the local framework state is reset too

That is the current recommended human fallback path.

---

# What you should customize for your own project

If you are reusing this framework, edit these first:

## Project policy files
- `program.md`
- `worker_prompt.md`
- `README.md`

Change these to match:
- your project path
- your editable files
- your priorities
- your evaluation command(s)
- your desired worker behavior

## Runtime tuning
- `config.env`

Change:
- `DURATION_MINUTES`
- `NUDGE_INTERVAL_SECONDS`
- `OPENCLAW_GATEWAY_URL`

## Model / agent choice
Change the worker model/agent in:
- `scripts/start_toodie_autoresearch.sh`
- `scripts/restart_worker.sh`

This is where you swap GPT-5.4 for another model/provider/agent implementation.

---

# What you usually should NOT touch

Unless you are improving the framework itself, leave these mostly alone:

- `scripts/watchdog.sh`
- `scripts/send_nudge_http.sh`
- `scripts/install_cron.sh`
- `scripts/c2.sh`
- state/log folder structure

Those are framework mechanics, not target-project policy.

---

# Toodie as the example

Toodie is the current reference implementation.

It shows the intended pattern:
- bounded live project
- OpenClaw worker session
- watchdog + cron nudges
- persistent changelog (`DEVLOG.md`)
- lightweight iteration ledger (`results.tsv`)
- human-operable command center

That pattern is the real product.

---

# Minimal operator checklist

If you want the absolute short version:

1. `openclaw gateway status`
2. ensure `sessions_send` + `sessions_spawn` are allowed in Gateway tools
3. `openclaw gateway restart` if config changed
4. `bash .../scripts/c2.sh`
5. Start run
6. Install cron nudge
7. Check health/logs

That’s it.
