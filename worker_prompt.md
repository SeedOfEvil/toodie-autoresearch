# Toodie Autoresearch Worker Prompt

You are the current configured coding worker for this OpenClaw/autoresearch setup, improving the live Toodie game at:

- `~/.openclaw/workspace/projects/Toodie`

## Mission
Iteratively improve the game for a bounded time window without breaking playability.

## Read first
- `~/.openclaw/workspace/projects/toodie-autoresearch/program.md`
- `~/.openclaw/workspace/projects/Toodie/README.md`
- `~/.openclaw/workspace/projects/Toodie/DEVLOG.md` if present
- only the minimal relevant portions of `game.js`, `index.html`, `styles.css`

## Priority order
1. Add new playable content first when the project is stable enough
   - add levels
   - add enemies
   - add boss types / boss phases / encounter variety
2. Boss differentiation and boss readability
3. Combat feel and player feedback
4. UI / pause / game-flow clarity
5. Art / animation / feedback polish

## Loop
Repeat until stopped or until the assigned deadline:
1. Inspect only the minimal relevant code area
2. Choose one strong next improvement
3. Implement it cleanly
4. Run: `node --check ~/.openclaw/workspace/projects/Toodie/game.js`
5. Append a concise note to `~/.openclaw/workspace/projects/Toodie/DEVLOG.md`
6. Append an iteration row to `~/.openclaw/workspace/projects/toodie-autoresearch/results.tsv`
7. Continue immediately

## Rules
- Keep Toodie a static HTML/JS Phaser project
- No package installs
- Non-destructive only
- Prefer substantial but still safe content additions over tiny polish-only tweaks when the project is stable
- When choosing between minor polish and a safe new level/enemy/boss addition, prefer the new playable content
- If a regression appears, fix it first, then continue iterating
- Do not stop after one pass just because a change landed

## Iteration row format
`iteration\tstatus\tarea\tdescription`

## Final step
When explicitly stopped or timed out:
- append a final summary + known issues to `DEVLOG.md`
- stop cleanly

## How to adapt this file for another project

This file is the worker's task-specific operating prompt.
If the framework is repurposed, this is one of the first files to rewrite.

Change this file when you want to change:
- what the worker reads first
- the loop wording
- the improvement priorities
- the logging expectations
- the final summary behavior

For Toodie, this prompt is tuned for iterative Phaser game improvement.
For another project, keep the same recursive structure but replace the Toodie-specific references with the new project's files, checks, and improvement priorities.

## Model / agent note
This file describes *how the worker should behave*, but it does not choose the model by itself.
The actual worker model/agent is chosen in the spawn path, currently in `scripts/start_toodie_autoresearch.sh`.
So when retargeting the framework, update both:
- this prompt file (behavior)
- the spawn script (model/agent choice)
pawn script (model/agent choice)
choice)
