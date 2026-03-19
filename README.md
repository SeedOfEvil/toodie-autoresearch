# toodie-autoresearch

**Toodie-autoresearch is a small OpenClaw-powered framework for recursive project improvement. It spawns a worker, keeps it moving with a watchdog/cron loop, and gives the operator a local C2 console for starting, inspecting, nudging, restarting, and cleaning up bounded improvement runs.**

This package combines:
- OpenClaw session spawning and nudging
- a Linux watchdog
- cron-based polling
- a command-and-control shell
- project-specific worker instructions

The current default worker driver is GPT-5.4, but the framework itself is intentionally broader than any single model/provider.

---

## What this is

This is **not** a built-in OpenClaw tool.
It is a local orchestration package that uses OpenClaw sessions plus an autoresearch-style loop to keep a worker iterating against a bounded project.

Current target project:
- `~/.openclaw/workspace/projects/Toodie`

Current operator entrypoint:

```bash
bash ~/.openclaw/workspace/projects/toodie-autoresearch/scripts/c2.sh
```

---

## What it does

At a high level, the framework:
1. spawns a worker through OpenClaw sessions
2. records the worker session key
3. polls a watchdog from cron
4. lets the watchdog decide when a nudge is actually due
5. sends nudges through Gateway `/tools/invoke`
6. logs progress into project and framework files

## How the architecture works

The important thing to understand is that the worker alone is **not** the whole system.

This framework works because several small parts cooperate:

- **OpenClaw** provides the session/runtime substrate
- the **worker** does the actual project improvement work
- **cron** wakes the framework up on a schedule
- the **watchdog** decides whether a nudge is actually due
- the **sender** pushes that nudge into the worker session
- the **C2 console** lets the human start, inspect, restart, and clean up runs

In practice, that means:
- if you start only the worker, it may do a burst of work and then sit there
- cron by itself is not the intelligence; it just polls
- the watchdog is what enforces the real timing rules
- the sender is what actually reactivates the worker

So the product is the **combined loop**, not just the spawned agent.

## Architecture diagram

```text
                 ┌──────────────────────┐
                 │        Human         │
                 │   C2 / operator      │
                 └──────────┬───────────┘
                            │
                            ▼
                 ┌──────────────────────┐
                 │     C2 console       │
                 │ start / status /     │
                 │ restart / cleanup    │
                 └──────────┬───────────┘
                            │
                            ▼
                 ┌──────────────────────┐
                 │      OpenClaw        │
                 │ sessions + gateway   │
                 └───────┬───────┬──────┘
                         │       │
               spawn worker      │ send nudge
                         │       │
                         ▼       ▼
                 ┌──────────────────────┐
                 │   Worker session     │
                 │  improves project    │
                 └──────────┬───────────┘
                            │
                            ▼
                 ┌──────────────────────┐
                 │ Target project files │
                 │ + DEVLOG / results   │
                 └──────────────────────┘

Cron loop:

cron (every minute)
   ▼
watchdog.sh  ── decides if nudge is due ──▶ send_nudge_http.sh ──▶ worker session
```

## Why cron exists

Cron is there because the worker does not reliably keep iterating forever on its own.

Without cron:
- the worker often does one burst of work
- then idles / concludes / waits

With cron + watchdog:
- the framework checks every minute
- watchdog enforces the configured `NUDGE_INTERVAL_SECONDS`
- sender only nudges when a nudge is actually due

That is what turns the worker into a more stable recursive loop.

---

## Quick start

If you just want to get it running fast, read:

- **`RUNBOOK.md`**

That file is the step-by-step operator guide.

## Current shutdown note

The framework now tries to finalize and close the worker automatically at the end of a run, but if the worker is still visible/idling after handing over its final report, use the OpenClaw Web UI to close it out manually and use the cleanup/clear path from the main C2 menu.

---

## Main pieces

### Policy / prompt layer
These are the project-specific files you customize when retargeting the framework:
- `program.md`
- `worker_prompt.md`
- `README.md`

### Runtime / orchestration layer
These are the framework mechanics:
- `scripts/c2.sh`
- `scripts/watchdog.sh`
- `scripts/send_nudge_http.sh`
- `scripts/install_cron.sh`
- `scripts/start_toodie_autoresearch.sh`

### Runtime state and logs
- `config.env`
- `results.tsv`
- `state/`
- `logs/`

### Original autoresearch artifacts
Some original upstream-style autoresearch files/artifacts are intentionally still present in this folder.

They are being kept on purpose — partly for lineage, partly for aesthetics, and partly as an emotional reminder that projects like this can spawn other projects.

So no, they are not necessarily all required by the active Toodie/OpenClaw framework path. Some are there to preserve the thread back to the original idea.

---

## Retargeting for another project

If you want to reuse this framework for another project:

1. point it at a different live project
2. rewrite `program.md`
3. rewrite `worker_prompt.md`
4. update the README language
5. update the worker model/agent choice in the spawn scripts if needed
6. keep the watchdog / cron / C2 mechanics mostly the same

### Changing the model / agent implementation
The current configured worker is GPT-5.4.
If another person wants to use a different model/provider/agent stack, the main place to change that is:
- `scripts/start_toodie_autoresearch.sh`
- `scripts/restart_worker.sh`

That is where the worker spawn configuration lives.

### Changing what the worker prioritizes
If you want the framework to focus on larger game-building work instead of mostly polish passes, update:
- `program.md`
- `worker_prompt.md`

For example, the Toodie setup can be shifted toward:
- adding levels
- adding enemies
- adding boss types/phases
- adding broader encounter variety

That policy belongs in the prompt/instruction layer, not in cron/watchdog/C2.

---

## Gateway requirement

This framework assumes the local OpenClaw Gateway is available and configured to allow:
- `sessions_send`
- `sessions_spawn`

over the Gateway HTTP tools path.

See:
- `gateway-tools-allow-example.jsonc`

---

## Recommended reading order

If you are new to the package:
1. `README.md`
2. `RUNBOOK.md`
3. `program.md`
4. `worker_prompt.md`

If you are customizing it:
1. `program.md`
2. `worker_prompt.md`
3. `scripts/start_toodie_autoresearch.sh`
4. `config.env`

---

## Thanks / lineage

This implementation exists because two ideas met each other well:

- **Andrej Karpathy / `autoresearch`** — for the core inspiration that a bounded repo, a clear `program.md`, and a recursive agent loop can become a real working research/improvement system.
- **OpenClaw** — for making the session orchestration, Gateway tooling, and practical local agent control possible on a personal box.

So yes: thank you to **Andrej Karpathy** for the upstream `autoresearch` spark.

And thank you to **Peter Steinberger** (`@steipete`), credited by OpenClaw as the creator, plus the broader **OpenClaw project and contributors** for the runtime/orchestration substrate that makes this implementation practical.
